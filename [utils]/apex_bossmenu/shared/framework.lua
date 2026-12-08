--[[
    Apex Boss Menu: Framework bridge
    ────────────────────────────────────────────────────────────
    Single multi-framework adapter for ESX Legacy / QBCore / QBox.
    Everything boss-menu-related reads through this layer so the
    business modules don't have to care which framework is
    running on the server.

    Public surface:
        Framework.Name                                    string
        Framework.IsESX | IsQB | IsQBX                    boolean
        Framework.GetSharedJobs()                          table   job → grades
        Framework.GetPlayerJob(playerId)                   { job, grade, isBoss, label, gradeLabel, gradeName }
        Framework.GradeIsBoss(job, grade, gradeName, top)   boolean the ONE boss rule
        Framework.JobTopGrade(job)                          number | nil (server only)
        Framework.GetPlayerName(playerId)                  string
        Framework.GetPlayerCash(playerId)                  number
        Framework.AddPlayerCash(playerId, amount)
        Framework.RemovePlayerCash(playerId, amount)       boolean
        Framework.AccountKey(account)                      'cash' | 'bank' | custom name
        Framework.GetPlayerMoney(playerId, account)        number
        Framework.AddPlayerMoney(playerId, account, amount, reason)     boolean
        Framework.RemovePlayerMoney(playerId, account, amount, reason)  boolean
        Framework.GetSocietyMoney(job)                     number
        Framework.AddSocietyMoney(job, amount)
        Framework.RemoveSocietyMoney(job, amount)          boolean
        Framework.SetPlayerJob(playerId, job, grade)       boolean
        Framework.GetOfflinePlayerByIdentifier(id)         table | nil
        Framework.GetOfflineCharacters(identifier)         array
        Framework.PlayerIdentifier(playerId)               string
        Framework.NotifyClient(playerId, msg, type, title, duration)
]]

Framework = Framework or {}

local detected = (Config and Config.framework) or 'auto'
local function present(name) return GetResourceState(name) == 'started' end

-- Monotonic clock every cache in this file measures with. It has to be
-- GetGameTimer() and not os.time(): this is a shared_script, and the client
-- Lua runtime has no `os` table at all.
local function nowMs() return GetGameTimer() end

-- Returns the framework name if one can be determined RIGHT NOW, or nil
-- when nothing is started yet (so callers can keep retrying instead of
-- locking in a wrong guess).
local function detectFramework()
    if detected ~= 'auto' then return detected end
    if present('qbx_core') then return 'qbx'
    elseif present('qb-core') then return 'qb'
    elseif present('es_extended') then return 'esx'
    end
    return nil
end

local function applyFramework(name)
    Framework.Name  = name
    Framework.IsESX = name == 'esx'
    Framework.IsQB  = name == 'qb'
    Framework.IsQBX = name == 'qbx'
end

-- Best-effort detection at load time. If NOTHING is started yet we
-- tentatively assume ESX (safe default), but the self-healing thread
-- further down rebinds the adapter the moment the real framework comes
-- up, so a boss menu that booted before the framework no longer needs
-- a manual resource restart.
applyFramework(detectFramework() or 'esx')

-- ─── Safe export invocation ──────────────────────────────────
-- CRITICAL FiveM footgun: INDEXING `exports.<resource>.<method>` runs the
-- export resolver and RAISES a hard Lua error
--     "No such export <method> in resource <resource>"
-- whenever that resource is stopped OR simply doesn't expose the export.
-- That means a bare truthiness test like
--     if exports.qbx_core and exports.qbx_core.GetCoreObject then ...
-- CRASHES with a SCRIPT ERROR on any server where the export is absent:
-- e.g. modern QBox builds dropped GetCoreObject(), and es_extended isn't
-- even started on a QB/QBox box. (This is exactly the
-- "No such export getSharedObject in resource es_extended" error.)
--
-- Every framework export MUST go through this helper: it confirms the
-- resource is started, then resolves AND invokes the export inside a
-- pcall, so a missing/renamed/stopped export degrades to `nil` instead of
-- blowing up the whole resource. Works on both client and server.
function Framework.CallExport(resource, method, ...)
    if GetResourceState(resource) ~= 'started' then return nil end
    local n, packed = select('#', ...), { ... }
    local ok, res = pcall(function()
        local r = exports[resource]
        local fn = r and r[method]              -- this index itself may raise
        if type(fn) ~= 'function' then return nil end
        return fn(r, table.unpack(packed, 1, n))  -- mirrors exports.r:method(...)
    end)
    if ok then return res end
    return nil
end

-- Is this resource started AND does it actually expose this export?
--
-- "The resource is running" is NOT the same as "the resource can do this".
-- Modern qb-management, for example, dropped GetAccount/AddMoney/RemoveMoney
-- entirely and delegates society banking to qb-banking, so picking a
-- provider by resource state alone sent every society call into an export
-- that does not exist. CallExport swallows that (by design: a missing export
-- must never crash the resource), which means the failure was completely
-- silent: balances read 0 and deposits never reached the account.
--
-- MEMOISED, and that is not a micro-optimisation. A miss costs a
-- GetResourceState plus an export-resolver error that is raised and then
-- swallowed by the pcall, and every society read/write probes two or three
-- of these. On the payroll tick that ran once per employee. The answer only
-- changes when a resource starts or stops, so a hit is remembered for a
-- minute and a miss for fifteen seconds (a resource that starts later must
-- still be picked up without a restart).
local probeCache = {}
function Framework.HasExport(resource, method)
    local key = resource .. '\0' .. method
    local t   = nowMs()
    local c   = probeCache[key]
    if c and t < c.exp then return c.v end
    local v = false
    if GetResourceState(resource) == 'started' then
        local ok, isFn = pcall(function()
            local r = exports[resource]
            return type(r and r[method]) == 'function'   -- this index itself may raise
        end)
        v = ok and isFn == true
    end
    probeCache[key] = { v = v, exp = t + (v and 60000 or 15000) }
    return v
end

-- Drops every memoised export probe. Called when a resource state changes so
-- a freshly started inventory / banking script is picked up at once.
function Framework.InvalidateExports() probeCache = {} end

if IsDuplicityVersion() then
    AddEventHandler('onResourceStart', function() Framework.InvalidateExports() end)
    AddEventHandler('onResourceStop',  function() Framework.InvalidateExports() end)
end

-- ─── Lazy framework handle (server side) ─────────────────────
-- QBox (qbx_core) keeps the qb-core compatibility surface:
--   exports.qbx_core:GetCoreObject() → core.Functions.GetPlayer(src)
--   player.PlayerData / player.Functions.AddMoney / RemoveMoney / SetJob
--   core.Shared.Jobs
-- so we resolve a SINGLE `QBCore` handle for both QB and QBX and let
-- every downstream branch treat them identically. Newer QBox builds drop
-- GetCoreObject() entirely: in that case QBCore legitimately stays nil
-- and every branch falls back to the canonical qbx_core:* exports. All
-- lookups go through Framework.CallExport so a missing export never errors.
local ESX, QBCore
-- A core that CANNOT be resolved is the normal state on modern QBox, which
-- dropped GetCoreObject() entirely, so this used to re-run two failed
-- CallExports (each one an export-resolver error raised and swallowed) on
-- every single player read. Backed off instead: a failed resolve is retried
-- on a slow clock, and `force` skips the backoff for the callers that know
-- the framework has just come up.
local coreNextTry = 0
local function resolveCore(force)
    if not IsDuplicityVersion() then return end
    if Framework.IsESX then
        if ESX then return end
        if not force and nowMs() < coreNextTry then return end
        coreNextTry = nowMs() + 5000
        ESX = Framework.CallExport('es_extended', 'getSharedObject') or _G.ESX
        -- very old ESX builds only deliver the shared object via event
        if not ESX then
            pcall(function()
                TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
            end)
        end
        return
    end
    -- QB or QBX → unified QBCore handle (nil-safe on builds without it)
    if QBCore then return end
    if not force and nowMs() < coreNextTry then return end
    coreNextTry = nowMs() + 5000
    QBCore = Framework.CallExport('qbx_core', 'GetCoreObject')
        or Framework.CallExport('qb-core', 'GetCoreObject')
        or _G.QBCore
end
resolveCore(true)

-- ─── Self-healing framework detection (server) ───────────────
-- Resource start order is NOT guaranteed: if apex_bossmenu starts before
-- es_extended / qb-core / qbx_core has finished starting, the detection at
-- the top falls back to the default and every downstream lookup targets the
-- wrong adapter (the classic "only works after I restart the resource on
-- every server boot" bug). Re-detect until a real framework resource is up,
-- then rebind the adapter and re-resolve the core handle. Runs server-side
-- only and stops as soon as things are ready.
if IsDuplicityVersion() and detected == 'auto' then
    CreateThread(function()
        local tries = 0
        while tries < 120 do
            local real = detectFramework()
            if real then
                if real ~= Framework.Name then
                    applyFramework(real)
                    ESX, QBCore = nil, nil
                    if Framework.InvalidateJobs then Framework.InvalidateJobs() end
                    if Framework.InvalidatePlayer then Framework.InvalidatePlayer() end
                end
                resolveCore(true)
                -- ESX serves everything through its shared object, so keep
                -- retrying until that actually resolves. QB/QBX are ready as
                -- soon as the resource is started (modern QBox has no core
                -- object at all, and that's fine).
                if not Framework.IsESX or ESX then return end
            end
            tries = tries + 1
            Wait(500)
        end
    end)
end

-- ============================================================
-- WHO COUNTS AS A BOSS
-- ────────────────────────────────────────────────────────────
-- QB and QBox answer this themselves: every grade carries an `isboss`
-- flag. ESX does NOT have one. On ESX the boss is the grade whose
-- job_grades.name is 'boss': the number it happens to sit on means
-- nothing.
--
-- Deciding it from the grade NUMBER alone (grade >= defaultBossGradeMin,
-- default 4) is right for the jobs ESX SHIPS: police, ambulance and
-- mechanic all top out at grade 4, and wrong for every job created
-- afterwards: a dealership built with four grades has its boss sitting on
-- grade 3, so NOBODY on that job was ever a boss. Nothing errors, nothing
-- is logged: the 3D marker is simply never drawn and `bootstrap` answers
-- 'not_boss', which is exactly the "works for the admin and for base jobs,
-- dead for my own job" report.
--
-- ONE rule, shared by the server gate (Apex.isBoss), the in-world marker
-- (build/client/zones.lua → jobIsBoss) and the discovered job table, so
-- the three can never disagree again:
--   1. Config.jobs.overrides[job].bossGrades: explicit, wins BOTH ways
--   2. the grade's own NAME ('boss', plus Config.jobs.bossGradeNames)
--   3. the HIGHEST grade the job actually has (Config.jobs.topGradeIsBoss)
--     : this is what makes a brand-new custom job work with no config
--   4. the legacy numeric floor (Config.jobs.defaultBossGradeMin)
-- ============================================================
local DEFAULT_BOSS_GRADE_NAMES = {
    boss = true, owner = true, ceo = true, chief = true, manager = true,
    patrao = true, ['patrão'] = true, dono = true, chefe = true,
    jefe = true, patron = true, capo = true,
}

function Framework.GradeIsBoss(jobName, grade, gradeName, topGrade)
    local cfg = (Config and Config.jobs) or {}
    grade = tonumber(grade) or 0

    -- 1) Explicit per-job override. Authoritative in BOTH directions, so
    --    `bossGrades = {}` is also how you say "this job has no boss".
    local ov = jobName and cfg.overrides and cfg.overrides[jobName]
    if ov and type(ov.bossGrades) == 'table' then
        for _, g in ipairs(ov.bossGrades) do
            if tonumber(g) == grade then return true end
        end
        return false
    end

    -- 2) The grade's own name. On ESX this is the ONLY thing that actually
    --    marks a boss, so it must be checked before any number is.
    if type(gradeName) == 'string' and gradeName ~= '' then
        local n = gradeName:lower()
        if DEFAULT_BOSS_GRADE_NAMES[n] then return true end
        for _, alias in ipairs(cfg.bossGradeNames or {}) do
            if n == tostring(alias):lower() then return true end
        end
    end

    -- 3) The top grade of the job is its boss, whatever number that is.
    --    `topGrade > 0` on purpose: a job with a SINGLE grade (ESX's own
    --    'unemployed') would otherwise turn every jobless player into a boss.
    topGrade = tonumber(topGrade)
    if cfg.topGradeIsBoss ~= false and topGrade and topGrade > 0 and grade >= topGrade then
        return true
    end

    -- 4) Legacy numeric floor.
    return grade >= (tonumber(cfg.defaultBossGradeMin) or 4)
end

-- Highest grade number a job actually HAS. Read LIVE from the framework
-- (cached for 30s) so a job created while the server is running answers
-- correctly without restarting anything: State.jobs is only refreshed at
-- boot and by `apex_bossmenu_reload`, and a job made after that would
-- otherwise have no boss until someone noticed.
--
-- Server-side only: the client has no job table of its own, so it skips
-- rule 3 and is told the verdict instead (server/modules/zones.lua →
-- Zones_pushStatus). Nothing here calls GradeIsBoss, so there is no loop
-- back into GetSharedJobs.
local topGrades, topGradesAt = nil, 0
local TOP_GRADE_TTL       = 30    -- seconds
local TOP_GRADE_EMPTY_TTL = 5     -- while the framework is still booting
function Framework.JobTopGrade(jobName)
    if not jobName or jobName == '' then return nil end
    if not IsDuplicityVersion() then return nil end
    local now = os.time()
    -- An EMPTY read means the framework has not finished starting, not that
    -- the server has no jobs: caching that for the full TTL would leave
    -- every boss unrecognised for half a minute after a restart.
    local ttl = (topGrades and next(topGrades) ~= nil) and TOP_GRADE_TTL or TOP_GRADE_EMPTY_TTL
    if not topGrades or (now - topGradesAt) >= ttl then
        local map = {}
        for name, j in pairs(Framework.GetSharedJobs() or {}) do
            local top
            for _, g in ipairs(j.grades or {}) do
                local n = tonumber(g.grade)
                if n and (not top or n > top) then top = n end
            end
            map[name] = top
        end
        topGrades, topGradesAt = map, now
    end
    return topGrades[jobName]
end

-- ============================================================
-- JOB DISCOVERY
-- ============================================================
local function buildSharedJobs()
    resolveCore()
    local out = {}
    if Framework.IsESX and ESX then
        local jobs = ESX.GetJobs and ESX.GetJobs() or {}
        for name, j in pairs(jobs) do
            local grades = {}
            -- The job's own top grade, resolved from THIS job's grade list
            -- (not from JobTopGrade, that would call straight back in here).
            local top
            for gid in pairs(j.grades or {}) do
                local n = tonumber(gid)
                if n and (not top or n > top) then top = n end
            end
            for gid, g in pairs(j.grades or {}) do
                grades[#grades + 1] = {
                    grade        = tonumber(gid) or 0,
                    label        = g.label or g.name or ('Grade ' .. tostring(gid)),
                    wage         = tonumber(g.salary) or 0,
                    payInterval  = Config and Config.payroll and Config.payroll.defaultPayInterval or 60,
                    -- g.name is job_grades.name: 'boss' on every stock ESX
                    -- job and on anything a job creator makes.
                    isBoss       = Framework.GradeIsBoss(name, gid, g.name, top),
                }
            end
            table.sort(grades, function(a, b) return a.grade < b.grade end)
            out[name] = { name = name, label = j.label or name, grades = grades }
        end
    elseif Framework.IsQB or Framework.IsQBX then
        -- QB stores shared jobs on QBCore.Shared.Jobs. QBox keeps the
        -- same table for backward compat, but also exposes GetJobs():
        -- fall back to it if Shared.Jobs is empty (some qbx_core builds
        -- lazily populate Shared.Jobs).
        --
        -- IMPORTANT: this branch must NOT require the QBCore handle to be
        -- resolved. Modern QBox builds drop GetCoreObject(), so QBCore can
        -- legitimately be nil here: in that case Shared.Jobs is simply
        -- unavailable and we read the canonical exports.qbx_core:GetJobs()
        -- instead. Gating the whole branch behind `and QBCore` used to
        -- return an EMPTY job table on those QBox builds (no ranks, no
        -- payroll grades, empty hire-grade list) with no error.
        -- Prefer a LIVE read. The QBCore handle is a copy taken when the
        -- export was first called, so QBCore.Shared.Jobs is frozen at that
        -- moment: a job added or edited in qb-core afterwards would be
        -- missing here (empty rank list, nothing to hire into) until this
        -- resource restarted. qb-core 1.3+ exposes GetShared for exactly
        -- this; the cached table stays as the fallback for older builds.
        local jobs
        if Framework.HasExport('qb-core', 'GetShared') then
            local gs = Framework.CallExport('qb-core', 'GetShared', 'Jobs')
            if type(gs) == 'table' and next(gs) ~= nil then jobs = gs end
        end
        jobs = jobs or (QBCore and QBCore.Shared and QBCore.Shared.Jobs)
        if (not jobs or next(jobs) == nil) and Framework.IsQBX then
            local gj = Framework.CallExport('qbx_core', 'GetJobs')
            if type(gj) == 'table' then jobs = gj end
        end
        for name, j in pairs(jobs or {}) do
            local grades = {}
            for gid, g in pairs(j.grades or {}) do
                grades[#grades + 1] = {
                    grade       = tonumber(gid) or 0,
                    label       = g.name or g.label or ('Grade ' .. tostring(gid)),
                    wage        = tonumber(g.payment or g.salary) or 0,
                    payInterval = Config and Config.payroll and Config.payroll.defaultPayInterval or 60,
                    isBoss      = g.isboss == true,
                }
            end
            table.sort(grades, function(a, b) return a.grade < b.grade end)
            out[name] = { name = name, label = j.label or name, grades = grades }
        end
    end
    return out
end

-- Rebuilding this walks every job and every grade of the framework's shared
-- table, sorts each grade list and (on ESX) re-evaluates the boss rule for
-- each one, and it is read from JobTopGrade, from SetJobOffline and from
-- the boot refresh. Held for a few seconds so a burst of reads inside one
-- action pays for it once.
--
-- An EMPTY result is never cached: it means the framework has not finished
-- starting, and freezing that would leave every boss unrecognised for the
-- whole TTL right after a restart.
local jobsCache, jobsCacheAt = nil, 0
local JOBS_TTL = 8000

function Framework.InvalidateJobs() jobsCache = nil end

function Framework.GetSharedJobs()
    local t = nowMs()
    if jobsCache and (t - jobsCacheAt) < JOBS_TTL then return jobsCache end
    local out = buildSharedJobs()
    if next(out) ~= nil then jobsCache, jobsCacheAt = out, t end
    return out
end

-- ============================================================
-- PLAYER OBJECT
-- ============================================================
local function GetESXPlayer(src)
    resolveCore(); return ESX and ESX.GetPlayerFromId(src)
end
-- QB and QBX share the exact same accessor. QBox's qbx_core exposes the
-- qb-core compatibility layer so core.Functions.GetPlayer(src) returns a
-- player object with .PlayerData and .Functions just like QBCore. As an
-- extra safety net we also try the standalone export some qbx builds add.
local function GetQBPlayer(src)
    resolveCore()
    if QBCore and QBCore.Functions and QBCore.Functions.GetPlayer then
        local p = QBCore.Functions.GetPlayer(src)
        if p then return p end
    end
    if Framework.IsQBX then
        local p = Framework.CallExport('qbx_core', 'GetPlayer', src)
        if p then return p end
    end
    return nil
end

-- ============================================================
-- PER-PLAYER READ CACHE  (server only)
-- ────────────────────────────────────────────────────────────
-- job, name and identifier all come out of the SAME framework player object,
-- and fetching that object is a cross-resource call: the whole PlayerData
-- table (charinfo, money, metadata, job…) is msgpack-encoded in the framework
-- and decoded again in this VM, every time.
--
-- The live Players list asked for all three per player and then ran an admin
-- check that fetched a fourth. At 170 players that is well over a thousand of
-- those round-trips inside ONE non-yielding loop, repeated every 2.5 seconds
-- for every open panel, which is precisely what the svMain watchdog kills a
-- server for ("Loop svMain seems hung", stack pointing at an apex_bossmenu
-- event). It never showed up in testing because the cost is per PLAYER, not
-- per boss: the same code is instant on a 30-slot server.
--
-- So one fetch now answers all three, and the answer is held for a beat so
-- everything building the same list shares it. Two rules keep it honest:
--   • money is NEVER read from here (GetPlayerCash always goes live), and
--   • every job change, hire, fire, promote and drop invalidates the entry
--     immediately, so no gate can be passed on a stale job.
local snapCache = {}
local identIndex = {}          -- identifier → src, so a fire/bonus need not scan
local SNAP_TTL = 1500          -- ms

function Framework.InvalidatePlayer(src)
    if src == nil then
        snapCache, identIndex = {}, {}
        return
    end
    src = tonumber(src) or src
    local c = snapCache[src]
    if c and c.identifier and identIndex[c.identifier] == src then
        identIndex[c.identifier] = nil
    end
    snapCache[src] = nil
end

-- The first real boolean among the candidates (forks spell the duty flag
-- onDuty or onduty); anything else (missing field, 0/1) reads as "unknown".
-- Written out on purpose: the one-liner `type(v) == 'boolean' and v or nil`
-- turns FALSE into nil, which would make an off-duty employee look like one
-- whose framework has no duty flag at all.
local function boolOrNil(...)
    for i = 1, select('#', ...) do
        local v = select(i, ...)
        if type(v) == 'boolean' then return v end
    end
    return nil
end

-- Derives the job block from an ALREADY-FETCHED framework player object.
-- It takes the object rather than a source id on purpose: the caller has
-- just paid for that fetch, and asking for it a second time here is how the
-- old code turned one player into three cross-resource round-trips.
local function rawJob(p)
    if Framework.IsESX then
        if not p then return nil end
        local job = p.job or {}
        local g   = tonumber(job.grade) or 0
        return {
            job        = job.name or 'unemployed',
            label      = job.label or 'Unemployed',
            grade      = g,
            -- job_grades.name ('boss', 'recruit', …). ESX has no per-grade
            -- boss FLAG, so this name is the only thing that identifies a
            -- boss: it used to be dropped here, which is why a custom job
            -- whose boss sits below defaultBossGradeMin had no boss at all.
            gradeName  = job.grade_name,
            gradeLabel = job.grade_label or ('Grade ' .. tostring(g)),
            isBoss     = Framework.GradeIsBoss(job.name, g, job.grade_name,
                             Framework.JobTopGrade(job.name)),
            -- ESX Legacy 1.10+ carries a duty flag on the job; older builds do
            -- not, and nil means "this framework cannot tell" (payroll then
            -- treats the employee as on duty instead of never paying them).
            onDuty     = boolOrNil(job.onDuty, job.onduty),
        }
    elseif Framework.IsQB or Framework.IsQBX then
        if not p or not p.PlayerData then return nil end
        local j = p.PlayerData.job or {}
        local grade = j.grade or {}
        return {
            job        = j.name,
            label      = j.label,
            grade      = tonumber(grade.level) or 0,
            gradeName  = grade.name,
            gradeLabel = grade.name or '',
            -- isboss can live on the job (QB) or on the grade (some QBox builds)
            isBoss     = (j.isboss == true) or (grade.isboss == true),
            onDuty     = boolOrNil(j.onduty),
        }
    end
end

-- ONE cross-resource fetch → job + name + identifier.
local function buildSnapshot(src)
    local p, name, identifier
    if Framework.IsESX then
        p = GetESXPlayer(src)
        if p then
            name = (p.getName and p.getName()) or p.name
            identifier = p.identifier
        end
    elseif Framework.IsQB or Framework.IsQBX then
        p = GetQBPlayer(src)
        local pd = p and p.PlayerData
        if pd then
            if pd.charinfo then
                -- trimmed inline, not through Utils: shared/utils.lua is
                -- loaded AFTER this file
                name = (('%s %s'):format(pd.charinfo.firstname or '', pd.charinfo.lastname or '')
                    :gsub('^%s+', ''):gsub('%s+$', ''))
                if name == '' then name = nil end
            end
            identifier = pd.citizenid
        end
    end
    return {
        jobInfo    = rawJob(p),
        name       = name or GetPlayerName(src) or ('Player ' .. tostring(src)),
        identifier = identifier,
    }
end

-- Nothing outside this file should need the raw snapshot, but a module that
-- wants all three fields at once (the players list, the employee directory)
-- can take it in a single call instead of three.
function Framework.Snapshot(src)
    src = tonumber(src); if not src then return nil end
    local t = nowMs()
    local c = snapCache[src]
    if c and t < c.exp then return c end
    -- The player left between the GetPlayers() call and this read.
    if not GetPlayerName(src) then
        Framework.InvalidatePlayer(src)
        return nil
    end
    local s = buildSnapshot(src)
    s.exp = t + SNAP_TTL
    snapCache[src] = s
    if s.identifier then identIndex[s.identifier] = src end
    return s
end

function Framework.GetPlayerJob(src)
    local s = Framework.Snapshot(src)
    return s and s.jobInfo or nil
end

function Framework.GetPlayerName(src)
    local s = Framework.Snapshot(src)
    if s then return s.name end
    return GetPlayerName(src) or ('Player ' .. tostring(src))
end

function Framework.PlayerIdentifier(src)
    local s = Framework.Snapshot(src)
    return s and s.identifier or nil
end

-- Which connected player holds this identifier?
--
-- Fire, bonus and promote used to answer that by walking every player on the
-- server and fetching each one's framework object just to compare a string:
-- 170 cross-resource calls to find one person. The index is kept warm by the
-- join / job-change tracking, so this is normally a table lookup; the scan
-- survives only as the fallback and it now reads through the same cache.
function Framework.SrcForIdentifier(identifier)
    if type(identifier) ~= 'string' or identifier == '' then return nil end
    local hit = identIndex[identifier]
    if hit then
        local s = Framework.Snapshot(hit)
        if s and s.identifier == identifier then return hit end
        identIndex[identifier] = nil
    end
    for _, id in ipairs(GetPlayers()) do
        local pid = tonumber(id)
        local s = pid and Framework.Snapshot(pid)
        if s and s.identifier == identifier then return pid end
    end
    return nil
end

-- ============================================================
-- CASH OPERATIONS (player wallet)
-- ============================================================
function Framework.GetPlayerCash(src)
    if Framework.IsESX then
        local p = GetESXPlayer(src); if not p then return 0 end
        -- ESX Legacy: prefer getMoney() (cash). Fall back to scanning accounts.
        if p.getMoney then
            local ok, v = pcall(function() return p.getMoney() end)
            if ok and type(v) == 'number' then return v end
        end
        if p.getAccount then
            local ok, acc = pcall(function() return p.getAccount('money') end)
            if ok and type(acc) == 'table' and tonumber(acc.money) then return tonumber(acc.money) or 0 end
        end
        if type(p.accounts) == 'table' then
            for _, acc in pairs(p.accounts) do
                if acc.name == 'money' then return tonumber(acc.money) or 0 end
            end
        end
        return 0
    elseif Framework.IsQB or Framework.IsQBX then
        local p = GetQBPlayer(src); if not p or not p.PlayerData then return 0 end
        return (p.PlayerData.money and p.PlayerData.money.cash) or 0
    end
    return 0
end

function Framework.AddPlayerCash(src, amount, reason)
    amount = math.floor(tonumber(amount) or 0)
    if amount <= 0 then return false end
    reason = reason or 'apex_bossmenu'
    if Framework.IsESX then
        local p = GetESXPlayer(src); if not p then return false end
        if p.getMoney and p.setMoney then
            local ok = pcall(function()
                p.setMoney((tonumber(p.getMoney()) or 0) + amount)
            end)
            if ok then return true end
        end
        if p.addMoney then
            local ok = pcall(function() p.addMoney(amount, reason) end); if ok then return true end
        end
        if p.addAccountMoney then
            local ok = pcall(function() p.addAccountMoney('money', amount, reason) end); if ok then return true end
        end
        return false
    elseif Framework.IsQB or Framework.IsQBX then
        local p = GetQBPlayer(src); if not p then return false end
        if p.Functions and p.Functions.AddMoney then
            return p.Functions.AddMoney('cash', amount, reason) and true or false
        end
        -- QBox standalone fallback
        if Framework.IsQBX then
            local res = Framework.CallExport('qbx_core', 'AddMoney', src, 'cash', amount, reason)
            if res ~= nil then return res ~= false end
        end
        return false
    end
    return false
end

function Framework.RemovePlayerCash(src, amount, reason)
    amount = math.floor(tonumber(amount) or 0)
    if amount <= 0 then return false end
    reason = reason or 'apex_bossmenu'
    if Framework.IsESX then
        local p = GetESXPlayer(src); if not p then return false end
        if p.getMoney and p.setMoney then
            local ok, removed = pcall(function()
                local cur = tonumber(p.getMoney()) or 0
                if cur < amount then return false end
                p.setMoney(cur - amount)
                return true
            end)
            if ok and removed then return true end
        end
        if p.removeMoney then
            local ok = pcall(function() p.removeMoney(amount, reason) end); if ok then return true end
        end
        if p.removeAccountMoney then
            local ok = pcall(function() p.removeAccountMoney('money', amount, reason) end); if ok then return true end
        end
        return false
    elseif Framework.IsQB or Framework.IsQBX then
        local p = GetQBPlayer(src); if not p then return false end
        if p.Functions and p.Functions.RemoveMoney then
            return p.Functions.RemoveMoney('cash', amount, reason) and true or false
        end
        -- QBox standalone fallback
        if Framework.IsQBX then
            local res = Framework.CallExport('qbx_core', 'RemoveMoney', src, 'cash', amount, reason)
            if res ~= nil then return res ~= false end
        end
        return false
    end
    return false
end

-- ============================================================
-- ANY ACCOUNT (cash, bank or a custom framework account)
-- ────────────────────────────────────────────────────────────
-- 'cash' and 'bank' mean the same thing on every framework and are
-- translated here (ESX calls cash 'money'). Any other name goes to the
-- framework untouched, so a server with its own accounts ('black_money',
-- 'crypto', ...) can point payroll, bonuses or the treasury at them too.
--
-- 'cash' always runs through the original cash functions above, so a server
-- that keeps every setting on 'cash' behaves exactly as it did before.
-- ============================================================
function Framework.AccountKey(account)
    if type(account) ~= 'string' then return 'cash' end
    local a = account:gsub('%s+', '')
    local low = a:lower()
    if low == '' or low == 'cash' or low == 'money' or low == 'wallet' then return 'cash' end
    if low == 'bank' then return 'bank' end
    return a
end

local function esxAccountName(key)
    if key == 'cash' then return 'money' end
    return key
end

-- Live balance of one ESX account, or nil when the character has no such
-- account. getAccount() is a call INTO es_extended and answers fresh; the
-- `accounts` field is the copy taken when the player object was fetched, so
-- it is only the fallback for builds without getAccount.
local function esxAccountBalance(p, name)
    if p.getAccount then
        local ok, acc = pcall(function() return p.getAccount(name) end)
        if ok then
            if type(acc) == 'table' then return tonumber(acc.money) or 0 end
            return nil
        end
    end
    if type(p.accounts) == 'table' then
        for _, acc in pairs(p.accounts) do
            if type(acc) == 'table' and acc.name == name then return tonumber(acc.money) or 0 end
        end
    end
    return nil
end

local function qbAccountBalance(src, key)
    local p = GetQBPlayer(src)
    if p and p.PlayerData and type(p.PlayerData.money) == 'table' then
        local v = p.PlayerData.money[key]
        if v ~= nil then return tonumber(v) or 0 end
    end
    if Framework.IsQBX then
        local v = Framework.CallExport('qbx_core', 'GetMoney', src, key)
        if v ~= nil then return tonumber(v) or 0 end
    end
    return nil
end

function Framework.GetPlayerMoney(src, account)
    local key = Framework.AccountKey(account)
    if key == 'cash' then return Framework.GetPlayerCash(src) end
    if Framework.IsESX then
        local p = GetESXPlayer(src); if not p then return 0 end
        return esxAccountBalance(p, esxAccountName(key)) or 0
    elseif Framework.IsQB or Framework.IsQBX then
        return qbAccountBalance(src, key) or 0
    end
    return 0
end

function Framework.AddPlayerMoney(src, account, amount, reason)
    amount = math.floor(tonumber(amount) or 0)
    if amount <= 0 then return false end
    local key = Framework.AccountKey(account)
    reason = reason or 'apex_bossmenu'
    if key == 'cash' then return Framework.AddPlayerCash(src, amount, reason) end

    if Framework.IsESX then
        local p = GetESXPlayer(src); if not p or not p.addAccountMoney then return false end
        local name = esxAccountName(key)
        local canVerify = p.getAccount ~= nil
        local before = esxAccountBalance(p, name)
        -- getAccount answered and the account does not exist on this
        -- character: addAccountMoney would silently do nothing, so say so.
        if canVerify and before == nil then return false end
        local ok = pcall(function() p.addAccountMoney(name, amount, reason) end)
        if not ok then return false end
        if not canVerify then return true end
        local after = esxAccountBalance(p, name)
        return after ~= nil and after >= (before or 0) + amount
    elseif Framework.IsQB or Framework.IsQBX then
        local p = GetQBPlayer(src)
        if p and p.Functions and p.Functions.AddMoney then
            -- QBCore answers false for a money type the player does not have
            return p.Functions.AddMoney(key, amount, reason) and true or false
        end
        if Framework.IsQBX then
            local res = Framework.CallExport('qbx_core', 'AddMoney', src, key, amount, reason)
            if res ~= nil then return res ~= false end
        end
        return false
    end
    return false
end

function Framework.RemovePlayerMoney(src, account, amount, reason)
    amount = math.floor(tonumber(amount) or 0)
    if amount <= 0 then return false end
    local key = Framework.AccountKey(account)
    reason = reason or 'apex_bossmenu'
    if key == 'cash' then return Framework.RemovePlayerCash(src, amount, reason) end

    -- The balance is checked HERE instead of being left to the framework.
    -- Stock QBCore lets the bank go negative (DontAllowMinus only lists cash
    -- and crypto), so RemoveMoney('bank') "succeeds" on an empty account and a
    -- deposit would create company money out of an overdraft.
    if Framework.GetPlayerMoney(src, key) < amount then return false end

    if Framework.IsESX then
        local p = GetESXPlayer(src); if not p or not p.removeAccountMoney then return false end
        local name = esxAccountName(key)
        local canVerify = p.getAccount ~= nil
        local before = esxAccountBalance(p, name)
        if canVerify and before == nil then return false end
        local ok = pcall(function() p.removeAccountMoney(name, amount, reason) end)
        if not ok then return false end
        if not canVerify then return true end
        local after = esxAccountBalance(p, name)
        return after ~= nil and after <= (before or 0) - amount
    elseif Framework.IsQB or Framework.IsQBX then
        local p = GetQBPlayer(src)
        if p and p.Functions and p.Functions.RemoveMoney then
            return p.Functions.RemoveMoney(key, amount, reason) and true or false
        end
        if Framework.IsQBX then
            local res = Framework.CallExport('qbx_core', 'RemoveMoney', src, key, amount, reason)
            if res ~= nil then return res ~= false end
        end
        return false
    end
    return false
end

-- ============================================================
-- SOCIETY MONEY (framework society accounts)
-- ============================================================

-- qb-banking answers GetAccountBalance out of an in-memory table it fills
-- ONCE when it starts, and only its own AddMoney / RemoveMoney keep that copy
-- in step with the database. A script that credits a company by writing
-- `bank_accounts` with raw SQL -- plenty of job scripts do exactly that -- is
-- therefore invisible to qb-banking's own export until that resource
-- restarts, which reads here as a treasury frozen at 0 while the row holds
-- real money. Nothing errors, so there is nothing in the console either.
--
-- The table is never LESS fresh than the cache (every export write updates
-- both), so read the row itself and keep the export as the fallback for forks
-- whose schema differs. Probed once: a server whose qb-banking predates the
-- table, or renamed it, degrades to the export instead of erroring per call.
-- Server-side only -- this file is a shared_script and MySQL does not exist
-- on the client.
local bankAccountsTable   -- nil = untested, true = usable, false = unusable
local function qbBankAccountsBalance(job)
    if bankAccountsTable == false then return nil end
    if not IsDuplicityVersion() then return nil end
    local scalar = MySQL and MySQL.scalar
    if not scalar or not scalar.await then return nil end
    local ok, v = pcall(scalar.await,
        'SELECT account_balance FROM bank_accounts WHERE account_name = ? LIMIT 1', { job })
    if not ok then
        bankAccountsTable = false
        return nil
    end
    bankAccountsTable = true
    return tonumber(v)   -- nil when the job has no account row yet
end

function Framework.GetSocietyMoney(job)
    if not job then return 0 end
    if Framework.IsESX and present('esx_society') then
        local ok, money = pcall(function()
            local p = promise.new()
            TriggerEvent('esx_society:getSociety', job, function(s)
                if s and s.getMoney then p:resolve(s:getMoney()) else p:resolve(0) end
            end)
            return Citizen.Await(p)
        end)
        if ok then return tonumber(money) or 0 end
    elseif Framework.IsESX and present('esx_addonaccount') then
        local ok, money = pcall(function()
            local p = promise.new()
            TriggerEvent('esx_addonaccount:getSharedAccount', 'society_' .. job, function(acc)
                if acc and acc.money then p:resolve(acc.money) else p:resolve(0) end
            end)
            return Citizen.Await(p)
        end)
        if ok then return tonumber(money) or 0 end
    elseif Framework.IsQB or Framework.IsQBX then
        -- Picked by the export that actually EXISTS, not by which resource
        -- happens to be running (see Framework.HasExport). On a stock QBCore
        -- server both qb-management and qb-banking are installed, but only
        -- qb-banking still holds the society accounts.
        if Framework.HasExport('qb-management', 'GetAccount') then
            return tonumber(Framework.CallExport('qb-management', 'GetAccount', job)) or 0
        end
        if Framework.HasExport('qb-banking', 'GetAccountBalance') then
            -- Table first, export second -- see qbBankAccountsBalance above.
            local fromTable = qbBankAccountsBalance(job)
            if fromTable then return fromTable end
            return tonumber(Framework.CallExport('qb-banking', 'GetAccountBalance', job)) or 0
        end
        if Framework.HasExport('Renewed-Banking', 'getAccountMoney') then
            return tonumber(Framework.CallExport('Renewed-Banking', 'getAccountMoney', job)) or 0
        end
    end
    return 0
end

-- Is there ANY society account provider on this server, and which one?
-- Mirrors the branch order in GetSocietyMoney exactly, so the two can never
-- disagree. Read-through treasuries must not engage without a provider:
-- reporting a live 0 from something that does not exist would hide the
-- local pool entirely.
function Framework.SocietyProvider()
    if Framework.IsESX then
        if present('esx_society')      then return 'esx_society' end
        if present('esx_addonaccount') then return 'esx_addonaccount' end
        return nil
    end
    if Framework.IsQB or Framework.IsQBX then
        if Framework.HasExport('qb-management',   'GetAccount')        then return 'qb-management'   end
        if Framework.HasExport('qb-banking',      'GetAccountBalance') then return 'qb-banking'      end
        if Framework.HasExport('Renewed-Banking', 'getAccountMoney')   then return 'Renewed-Banking' end
    end
    return nil
end

function Framework.AddSocietyMoney(job, amount)
    amount = tonumber(amount) or 0
    if amount <= 0 then return end
    if Framework.IsESX and present('esx_addonaccount') then
        TriggerEvent('esx_addonaccount:getSharedAccount', 'society_' .. job, function(acc)
            -- esx_addonaccount builds these as plain closures ON the account
            -- table (self.addMoney = function(amount) ... end), so the amount
            -- is their FIRST argument. A `:` call would pass the account
            -- itself as the amount and corrupt the balance.
            if acc and acc.addMoney then acc.addMoney(amount) end
        end)
    elseif Framework.IsQB or Framework.IsQBX then
        if Framework.HasExport('qb-management', 'AddMoney') then
            Framework.CallExport('qb-management', 'AddMoney', job, amount)
        elseif Framework.HasExport('qb-banking', 'AddMoney') then
            -- qb-banking credits accounts it already knows about and returns
            -- false for anything else, so a job whose business account was
            -- never opened would swallow the deposit without a word. Open it
            -- on first use.
            if Framework.HasExport('qb-banking', 'GetAccount')
                and Framework.HasExport('qb-banking', 'CreateJobAccount')
                and Framework.CallExport('qb-banking', 'GetAccount', job) == nil then
                Framework.CallExport('qb-banking', 'CreateJobAccount', job, 0)
            end
            Framework.CallExport('qb-banking', 'AddMoney', job, amount, 'Apex Boss Menu')
        elseif Framework.HasExport('Renewed-Banking', 'addAccountMoney') then
            Framework.CallExport('Renewed-Banking', 'addAccountMoney', job, amount)
        end
    end
end

function Framework.RemoveSocietyMoney(job, amount)
    amount = tonumber(amount) or 0
    if amount <= 0 then return false end
    if Framework.IsESX and present('esx_addonaccount') then
        local ok, _ = pcall(function()
            TriggerEvent('esx_addonaccount:getSharedAccount', 'society_' .. job, function(acc)
                if acc and acc.removeMoney then acc.removeMoney(amount) end
            end)
        end)
        return ok
    elseif Framework.IsQB or Framework.IsQBX then
        if Framework.HasExport('qb-management', 'RemoveMoney') then
            return Framework.CallExport('qb-management', 'RemoveMoney', job, amount) and true or false
        end
        if Framework.HasExport('qb-banking', 'RemoveMoney') then
            return Framework.CallExport('qb-banking', 'RemoveMoney', job, amount, 'Apex Boss Menu') and true or false
        end
        if Framework.HasExport('Renewed-Banking', 'removeAccountMoney') then
            return Framework.CallExport('Renewed-Banking', 'removeAccountMoney', job, amount) and true or false
        end
    end
    return false
end

-- ============================================================
-- SET PLAYER JOB (online)
-- ============================================================
function Framework.SetPlayerJob(src, job, grade)
    -- The cached snapshot describes the job this player is ABOUT to stop
    -- having. Dropped before the write as well as after it, so a handler that
    -- reads back mid-flight cannot re-seed the stale entry.
    Framework.InvalidatePlayer(src)
    local ok = false
    if Framework.IsESX then
        local p = GetESXPlayer(src)
        if p then
            p.setJob(job, tonumber(grade) or 0)
            ok = true
        end
    elseif Framework.IsQB or Framework.IsQBX then
        -- QBox: prefer the standalone export (the canonical qbx_core API);
        -- fall back to the qb-core-compatible player.Functions.SetJob.
        local done = false
        if Framework.IsQBX then
            local res = Framework.CallExport('qbx_core', 'SetJob', src, job, tonumber(grade) or 0)
            if res ~= nil then ok, done = res ~= false, true end
        end
        if not done then
            local p = GetQBPlayer(src)
            if p and p.Functions and p.Functions.SetJob then
                ok = p.Functions.SetJob(job, tonumber(grade) or 0) and true or false
            end
        end
    end
    Framework.InvalidatePlayer(src)
    return ok
end

-- ============================================================
-- SET PLAYER JOB (OFFLINE / persistent)
-- ────────────────────────────────────────────────────────────
-- Writes the job STRAIGHT to the framework's own player table so the
-- change survives even when the target is not connected, and is reflected
-- immediately by GetOfflineCharacters(), which reads that same table.
-- Safe (and recommended) to call for ONLINE players too, paired with
-- SetPlayerJob: the live object updates instantly while the DB row of a
-- framework that only persists on save/drop is brought in sync right away.
--
-- This is what makes "fire" actually stick: without it, firing only
-- removed our cached row and the employee was re-discovered from
-- users/players on the very next list: i.e. they "came back".
-- ============================================================
function Framework.SetJobOffline(identifier, job, grade)
    if not identifier or not job then return false end
    grade = tonumber(grade) or 0
    if Framework.IsESX then
        local ok = pcall(function()
            MySQL.query.await(
                'UPDATE users SET job = ?, job_grade = ? WHERE identifier = ?',
                { job, grade, identifier })
        end)
        return ok
    elseif Framework.IsQB or Framework.IsQBX then
        -- players.job is a JSON blob; rebuild it from the shared job
        -- definition so QBCore reads back a well-formed object.
        local ok = pcall(function()
            local row = MySQL.query.await('SELECT job FROM players WHERE citizenid = ?', { identifier })
            local cur = (row and row[1] and row[1].job and json.decode(row[1].job)) or {}
            local def = (Framework.GetSharedJobs() or {})[job]
            local gradeLabel = ('Grade %d'):format(grade)
            local payment, isboss = 0, false
            if def then
                for _, g in ipairs(def.grades or {}) do
                    if g.grade == grade then
                        gradeLabel = g.label or gradeLabel
                        payment    = g.wage or 0
                        isboss     = g.isBoss == true
                    end
                end
            end
            local fireJob = (Config and Config.jobs and Config.jobs.fireJob) or 'unemployed'
            local newJob = {
                name    = job,
                label   = (def and def.label) or cur.label or job,
                -- downstream scripts index job.type ('leo', 'ems', ...); leaving
                -- it out turns it into nil for every one of them
                type    = (def and def.type) or cur.type or '',
                payment = payment,
                -- `(cur.onduty ~= nil) and cur.onduty or true` is the classic
                -- Lua and/or trap: with cur.onduty == false it returns TRUE, so
                -- a fired employee was written back ON DUTY as unemployed
                onduty  = (job ~= fireJob) and (cur.onduty == nil or cur.onduty == true) or false,
                isboss  = isboss,
                grade   = { name = gradeLabel, level = grade },
            }
            MySQL.query.await('UPDATE players SET job = ? WHERE citizenid = ?',
                { json.encode(newJob), identifier })
        end)
        if not ok then return false end

        -- QBOX ONLY, and the reason an offline fire "did not stick": qbx_core
        -- keeps the real job in `player_groups` and re-hydrates players.job
        -- from it on login. Writing players.job alone means the employee walks
        -- back in with their old job the moment they reconnect.
        if Framework.IsQBX then
            local ok2 = pcall(function()
                MySQL.query.await(
                    "DELETE FROM player_groups WHERE citizenid = ? AND type = 'job'",
                    { identifier })
                if job ~= ((Config and Config.jobs and Config.jobs.fireJob) or 'unemployed') then
                    MySQL.query.await(
                        "INSERT INTO player_groups (citizenid, `group`, type, grade) VALUES (?, ?, 'job', ?) " ..
                        "ON DUPLICATE KEY UPDATE grade = VALUES(grade)",
                        { identifier, job, grade })
                end
            end)
            -- a qbx build without player_groups (or an older schema) must not
            -- turn a successful players.job write into a reported failure
            if not ok2 then
                print(('^3[apex_bossmenu]^0 player_groups update failed for %s. On QBox the fire may not survive a relog')
                    :format(tostring(identifier)))
            end
        end
        return true
    end
    return false
end

-- ============================================================
-- OFFLINE EMPLOYEE LOOKUP: used to list every employee of a
-- job even if they're not connected right now.
-- ============================================================
function Framework.GetOfflineCharacters(job)
    if Framework.IsESX then
        local rows = MySQL.query.await([[
            SELECT identifier, firstname, lastname, job, job_grade
              FROM users
             WHERE job = ?
        ]], { job }) or {}
        local out = {}
        for _, r in ipairs(rows) do
            out[#out + 1] = {
                identifier = r.identifier,
                name       = ((r.firstname or '') .. ' ' .. (r.lastname or '')):gsub('^%s+', ''):gsub('%s+$', ''),
                grade      = tonumber(r.job_grade) or 0,
            }
        end
        return out
    elseif Framework.IsQB or Framework.IsQBX then
        -- Filter in SQL. Pulling EVERY row of `players` and JSON-decoding it
        -- in Lua is fine with 50 characters and a real problem with 50 000:
        -- and this runs on every employee list. JSON_EXTRACT needs MySQL 5.7
        -- or MariaDB 10.2; on anything older the query errors and we fall
        -- back to the original full scan, which still works.
        local rows
        local ok = pcall(function()
            rows = MySQL.query.await([[
                SELECT citizenid AS identifier, charinfo, job
                  FROM players
                 WHERE JSON_UNQUOTE(JSON_EXTRACT(job, '$.name')) = ?
            ]], { job })
        end)
        if not ok or rows == nil then
            rows = MySQL.query.await([[
                SELECT citizenid AS identifier, charinfo, job
                  FROM players
            ]]) or {}
        end
        local out = {}
        for _, r in ipairs(rows) do
            local j = r.job and json.decode(r.job) or {}
            if j.name == job then
                local ci = r.charinfo and json.decode(r.charinfo) or {}
                out[#out + 1] = {
                    identifier = r.identifier,
                    name       = ((ci.firstname or '') .. ' ' .. (ci.lastname or '')):gsub('^%s+', ''):gsub('%s+$', ''),
                    grade      = tonumber(j.grade and (j.grade.level or j.grade)) or 0,
                }
            end
        end
        return out
    end
    return {}
end

-- ============================================================
-- NOTIFICATIONS (server → client passthrough)
-- ============================================================
function Framework.NotifyClient(src, msg, type, title, duration)
    TriggerClientEvent('apex_bossmenu:notify', src, msg, type or 'info', title, duration)
end

return Framework
