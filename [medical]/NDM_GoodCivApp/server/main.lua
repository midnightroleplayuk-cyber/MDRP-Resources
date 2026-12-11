-- NDM_GoodCivApp server: registers the GoodCiv app on Apex Phone, turns GoodCiv / PublicDefib events
-- into phone notifications and live updates, and keeps each character's lifesaving stats in MySQL.
-- GoodCiv stays in charge of every call: accepting, declining and duty all go through its exports.

local APP = Config.App.Id
local PHONE = 'apex_phone'
local RES = GetCurrentResourceName()

local function dbg(...)
    if Config.Debug then print('^5[goodcivapp]^7', ...) end
end

---------------------------------------------------------------------------
-- Calling other resources safely
---------------------------------------------------------------------------
local function call(res, fn, ...)
    if not res or GetResourceState(res) ~= 'started' then return nil end
    local args = table.pack(...)
    local ok, a, b = pcall(function()
        local e = exports[res]
        return e[fn](e, table.unpack(args, 1, args.n))
    end)
    if not ok then
        dbg(('%s:%s failed: %s'):format(res, fn, tostring(a)))
        return nil
    end
    return a, b
end

local function phone(fn, ...) return call(PHONE, fn, ...) end

local function goodcivRes()
    for _, r in ipairs(Config.GoodCivResources) do
        if GetResourceState(r) == 'started' then return r end
    end
end

local function gc(fn, ...) return call(goodcivRes(), fn, ...) end

---------------------------------------------------------------------------
-- Players
---------------------------------------------------------------------------
---citizen id + full name, through the phone (same id the phone uses for storage / notifications)
local function who(src)
    local p = phone('GetPlayerInfo', src)
    if type(p) ~= 'table' or not p.citizenid then return nil end
    local name = ((p.firstname or '') .. ' ' .. (p.lastname or '')):gsub('^%s+', ''):gsub('%s+$', '')
    if name == '' then name = GetPlayerName(src) or 'Unknown' end
    return tostring(p.citizenid), name
end

local function pedPos(src)
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return nil end
    return GetEntityCoords(ped)
end

local function distTo(src, c)
    local p = pedPos(src)
    if not p or not c then return nil end
    return math.floor(#(p - vector3(c.x + 0.0, c.y + 0.0, c.z + 0.0)))
end

local function fmtDist(m)
    if not m then return nil end
    if m >= 1000 then return ('%.1f km'):format(m / 1000) end
    return ('%d m'):format(m)
end

local function settingsFor(cid)
    local s = phone('GetAppStorage', cid, APP, 'settings')
    return type(s) == 'table' and s or {}
end

---Player's own toggle from the app's Settings, falling back to the server default.
local function wants(cid, key, default)
    if not default then return false end
    local v = settingsFor(cid)[key]
    if v == nil then return true end
    return v == true
end

local function notify(src, title, msg)
    phone('SendNotification', src, { app = APP, title = title, msg = msg })
end

---------------------------------------------------------------------------
-- Stats (MySQL)
---------------------------------------------------------------------------
local COLS = { 'saves', 'handovers', 'assists', 'responses', 'alerts', 'cpr', 'tourniquets', 'aed_shocks', 'aed_saves' }
local lbCache = {}

MySQL.ready(function()
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `ndm_goodciv_stats` (
            `citizenid` VARCHAR(64) NOT NULL,
            `name` VARCHAR(100) NOT NULL DEFAULT '',
            `saves` INT NOT NULL DEFAULT 0,
            `handovers` INT NOT NULL DEFAULT 0,
            `assists` INT NOT NULL DEFAULT 0,
            `responses` INT NOT NULL DEFAULT 0,
            `alerts` INT NOT NULL DEFAULT 0,
            `cpr` INT NOT NULL DEFAULT 0,
            `tourniquets` INT NOT NULL DEFAULT 0,
            `aed_shocks` INT NOT NULL DEFAULT 0,
            `aed_saves` INT NOT NULL DEFAULT 0,
            `last_save` INT NULL DEFAULT NULL,
            PRIMARY KEY (`citizenid`)
        )
    ]])
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `ndm_goodciv_log` (
            `id` INT NOT NULL AUTO_INCREMENT,
            `citizenid` VARCHAR(64) NOT NULL,
            `kind` VARCHAR(16) NOT NULL,
            `at` INT NOT NULL,
            PRIMARY KEY (`id`),
            KEY `kind_at` (`kind`, `at`),
            KEY `cid_kind_at` (`citizenid`, `kind`, `at`)
        )
    ]])
    print('^2[goodcivapp]^7 stats tables ready')
end)

---Add to a character's counters. fields = { saves = 1, ... } (only names in COLS are used).
local function bump(cid, name, fields)
    local cols, marks, upd, vals = { '`citizenid`', '`name`' }, { '?', '?' }, { '`name` = VALUES(`name`)' }, { cid, name }
    for _, c in ipairs(COLS) do
        local n = tonumber(fields[c])
        if n and n ~= 0 then
            cols[#cols + 1] = ('`%s`'):format(c)
            marks[#marks + 1] = '?'
            vals[#vals + 1] = n
            upd[#upd + 1] = ('`%s` = `%s` + VALUES(`%s`)'):format(c, c, c)
        end
    end
    local now = os.time()
    if (tonumber(fields.saves) or 0) > 0 then
        cols[#cols + 1] = '`last_save`'
        marks[#marks + 1] = '?'
        vals[#vals + 1] = now
        upd[#upd + 1] = '`last_save` = VALUES(`last_save`)'
    end
    MySQL.query.await(('INSERT INTO `ndm_goodciv_stats` (%s) VALUES (%s) ON DUPLICATE KEY UPDATE %s')
        :format(table.concat(cols, ', '), table.concat(marks, ', '), table.concat(upd, ', ')), vals)
    for _, kind in ipairs({ 'saves', 'assists' }) do
        if (tonumber(fields[kind]) or 0) > 0 then
            MySQL.insert.await('INSERT INTO `ndm_goodciv_log` (`citizenid`, `kind`, `at`) VALUES (?, ?, ?)',
                { cid, kind == 'saves' and 'save' or 'assist', now })
            lbCache = {}
        end
    end
end

local function getStats(cid)
    local row = MySQL.single.await('SELECT * FROM `ndm_goodciv_stats` WHERE `citizenid` = ?', { cid }) or {}
    local out = {}
    for _, c in ipairs(COLS) do out[c] = tonumber(row[c]) or 0 end
    out.lastSave = row.last_save and (tonumber(row.last_save) * 1000) or nil
    if out.saves > 0 then
        local above = MySQL.scalar.await('SELECT COUNT(*) FROM `ndm_goodciv_stats` WHERE `saves` > ?', { out.saves })
        out.rank = (tonumber(above) or 0) + 1
    end
    return out
end

local function pushStats(src, cid)
    local st = getStats(cid)
    phone('PushToApp', src, APP, 'stats', st)
    return st
end

---------------------------------------------------------------------------
-- Leaderboard
---------------------------------------------------------------------------
local function monthStart()
    local t = os.date('*t')
    return os.time({ year = t.year, month = t.month, day = 1, hour = 0, min = 0, sec = 0 })
end

local function displayName(name, i)
    local mode = Config.Leaderboard.Names
    if mode == 'hidden' then return ('Volunteer #%d'):format(i) end
    name = tostring(name or '')
    if mode == 'full' or name == '' then return name ~= '' and name or 'Volunteer' end
    local first, rest = name:match('^(%S+)%s*(.*)$')
    if not first then return name end
    return rest ~= '' and ('%s %s.'):format(first, rest:sub(1, 1):upper()) or first
end

local function topRows(period)
    local c = lbCache[period]
    if c and os.time() - c.at < Config.Leaderboard.CacheSeconds then return c.rows end
    local size = Config.Leaderboard.Size
    local rows
    if period == 'month' then
        rows = MySQL.query.await([[
            SELECT l.`citizenid`, MAX(s.`name`) AS `name`, COUNT(*) AS `value`
            FROM `ndm_goodciv_log` l LEFT JOIN `ndm_goodciv_stats` s ON s.`citizenid` = l.`citizenid`
            WHERE l.`kind` = 'save' AND l.`at` >= ?
            GROUP BY l.`citizenid` ORDER BY `value` DESC LIMIT ?
        ]], { monthStart(), size }) or {}
    else
        rows = MySQL.query.await([[
            SELECT `citizenid`, `name`, `saves` AS `value` FROM `ndm_goodciv_stats`
            WHERE `saves` > 0 ORDER BY `saves` DESC, `assists` DESC LIMIT ?
        ]], { size }) or {}
    end
    lbCache[period] = { at = os.time(), rows = rows }
    return rows
end

local function leaderboard(cid, period)
    period = period == 'month' and 'month' or 'all'
    local out = {}
    for i, r in ipairs(topRows(period)) do
        out[#out + 1] = { rank = i, name = displayName(r.name, i), value = tonumber(r.value) or 0, me = r.citizenid == cid }
    end
    local mine
    if period == 'month' then
        mine = tonumber(MySQL.scalar.await(
            "SELECT COUNT(*) FROM `ndm_goodciv_log` WHERE `citizenid` = ? AND `kind` = 'save' AND `at` >= ?",
            { cid, monthStart() })) or 0
    else
        mine = tonumber(MySQL.scalar.await('SELECT `saves` FROM `ndm_goodciv_stats` WHERE `citizenid` = ?', { cid })) or 0
    end
    local rank
    if mine > 0 then
        local above
        if period == 'month' then
            above = MySQL.scalar.await([[
                SELECT COUNT(*) FROM (SELECT `citizenid` FROM `ndm_goodciv_log`
                WHERE `kind` = 'save' AND `at` >= ? GROUP BY `citizenid` HAVING COUNT(*) > ?) x
            ]], { monthStart(), mine })
        else
            above = MySQL.scalar.await('SELECT COUNT(*) FROM `ndm_goodciv_stats` WHERE `saves` > ?', { mine })
        end
        rank = (tonumber(above) or 0) + 1
    end
    return { period = period, rows = out, me = { value = mine, rank = rank } }
end

---------------------------------------------------------------------------
-- Live call state for the page
---------------------------------------------------------------------------
local alertedAt = {} -- [src] = { [incidentId] = os.time() }
local declined = {}  -- [src] = { [incidentId] = true }

local function tags(v) return type(v.tags) == 'table' and v.tags or {} end

local function alertItem(src, v)
    local at = alertedAt[src] and alertedAt[src][v.id] or os.time()
    return {
        id = v.id,
        tags = tags(v),
        distance = distTo(src, v.coords),
        x = v.coords and v.coords.x, y = v.coords and v.coords.y,
        responders = v.responders or 0,
        max = v.maxResponders,
        hospital = v.hospital,
        at = at * 1000,
    }
end

local function activeItem(src, v)
    local s = type(v.state) == 'table' and v.state or {}
    return {
        id = v.id,
        tags = tags(v),
        assessed = v.assessed == true,
        stable = v.stable == true,
        conscious = s.conscious ~= false,
        breathing = s.breathing ~= false,
        bleeding = s.bleeding or 'none',
        transport = type(v.transport) == 'table' and v.transport.hospital or nil,
        hospital = v.hospital,
        responders = v.responders or 1,
        max = v.maxResponders,
        distance = distTo(src, v.coords),
        x = v.coords and v.coords.x, y = v.coords and v.coords.y,
    }
end

local function buildState(src)
    local s = gc('GetPhoneState', src)
    if type(s) ~= 'table' then return { running = false } end
    local alerts = {}
    for _, v in ipairs(s.alerts or {}) do
        if not (declined[src] and declined[src][v.id]) then alerts[#alerts + 1] = alertItem(src, v) end
    end
    table.sort(alerts, function(a, b) return (a.distance or 1e9) < (b.distance or 1e9) end)
    return {
        running = true,
        onDuty = s.onDuty == true,
        certified = s.certified == true,
        ineligible = s.ineligible,
        alerts = alerts,
        active = s.active and activeItem(src, s.active) or nil,
        medics = s.medicsOnDuty or 0,
    }
end

local function pushState(src)
    if not GetPlayerName(src) then return end
    local st = buildState(src)
    phone('PushToApp', src, APP, 'state', st)
    phone('SetAppBadge', src, APP, st.alerts and #st.alerts or 0)
end

-- several GoodCiv events can arrive in the same tick: send one update
local queued = {}
local function queueState(src)
    src = tonumber(src)
    if not src or queued[src] then return end
    queued[src] = true
    SetTimeout(300, function()
        queued[src] = nil
        pushState(src)
    end)
end

---------------------------------------------------------------------------
-- Credit for saves and assists
---------------------------------------------------------------------------
local pairAt = {}    -- ['responderCid|patientCid'] = os.time()
local aedRecent = {} -- ['userSrc|patientSrc'] = os.time() of a successful AED shock

local function pairBlocked(key)
    local cd = Config.Stats.PairCooldown or 0
    if cd <= 0 then return false end
    local last = pairAt[key]
    return last ~= nil and os.time() - last < cd
end

local OUTCOME = {
    handover = { fields = { saves = 1, handovers = 1 }, title = 'Life saved',
        msg = function(st, where) return ('You handed your patient over at %s. Lives saved: %d.'):format(where or 'hospital', st.saves) end },
    save = { fields = { saves = 1 }, title = 'Life saved',
        msg = function(st) return ('Your patient is breathing again. Lives saved: %d.'):format(st.saves) end },
    aed = { title = 'Life saved',
        msg = function(st) return ('The defibrillator brought your patient back. Lives saved: %d.'):format(st.saves) end },
    assist = { fields = { assists = 1 }, title = 'Patient revived',
        msg = function(st) return ('Your first aid helped keep them alive. Assists: %d.'):format(st.assists) end },
}

local function credit(src, patient, kind, where)
    local cid, name = who(src)
    if not cid then return end
    local pcid = who(patient) or ('src:' .. tostring(patient))
    if pcid == cid then return end
    local key = cid .. '|' .. pcid
    if pairBlocked(key) then
        dbg(('no %s credit for %s: same patient within the cooldown'):format(kind, cid))
        return
    end
    pairAt[key] = os.time()

    local def = OUTCOME[kind]
    local fields = def.fields
    if kind == 'aed' then fields = { aed_saves = 1, saves = Config.Stats.AedCountsAsSave and 1 or 0 } end
    bump(cid, name, fields)
    local st = pushStats(src, cid)
    if Config.Notify.Outcomes and wants(cid, 'outcomes', true) then
        notify(src, def.title, def.msg(st, where))
    end
    dbg(('%s credited %s (%s)'):format(cid, kind, where or '-'))
end

---------------------------------------------------------------------------
-- GoodCiv events (server-only, raised with TriggerEvent by NDM_GoodCiv)
---------------------------------------------------------------------------
AddEventHandler('ndm_goodciv:server:alerted', function(src, v)
    if type(v) ~= 'table' or not v.id then return end
    alertedAt[src] = alertedAt[src] or {}
    alertedAt[src][v.id] = os.time()
    if declined[src] then declined[src][v.id] = nil end -- a re-alert shows again
    CreateThread(function()
        local cid, name = who(src)
        if cid then
            bump(cid, name, { alerts = 1 })
            if Config.Notify.Alerts and wants(cid, 'alerts', true) then
                local t = table.concat(tags(v), ', ')
                local d = fmtDist(distTo(src, v.coords))
                notify(src, 'GoodCiv emergency', ('%s%s. Open GoodCiv to respond.')
                    :format(t ~= '' and t or 'Medical emergency', d and (', ' .. d .. ' away') or ''))
            end
        end
        queueState(src)
    end)
end)

AddEventHandler('ndm_goodciv:server:accepted', function(src, v)
    CreateThread(function()
        local cid, name = who(src)
        if cid then
            bump(cid, name, { responses = 1 })
            pushStats(src, cid)
        end
    end)
    queueState(src)
    -- other volunteers alerted to the same call see the new responder count
    if type(v) == 'table' and v.id then
        for other, list in pairs(alertedAt) do
            if other ~= src and list[v.id] then queueState(other) end
        end
    end
end)

AddEventHandler('ndm_goodciv:server:updated', function(src) queueState(src) end)
AddEventHandler('ndm_goodciv:server:responderLeft', function(src) queueState(src) end)
AddEventHandler('ndm_goodciv:server:carrierChanged', function(src) queueState(src) end)

AddEventHandler('ndm_goodciv:server:treatment', function(src, _, action, success)
    local fields
    if action == 'cpr' then fields = { cpr = 1 }
    elseif action == 'tourniquet' and success then fields = { tourniquets = 1 } end
    if not fields then return end
    CreateThread(function()
        local cid, name = who(src)
        if cid then
            bump(cid, name, fields)
            pushStats(src, cid)
        end
    end)
end)

AddEventHandler('ndm_goodciv:server:closed', function(info)
    if type(info) ~= 'table' then return end
    for _, s in ipairs(info.alerted or {}) do
        if alertedAt[s] then alertedAt[s][info.id] = nil end
        if declined[s] then declined[s][info.id] = nil end
        queueState(s)
    end
    CreateThread(function()
        for _, r in ipairs(info.responders or {}) do
            queueState(r.src)
            if r.treated and not r.attacker then
                local kind
                if info.handedOverAt then
                    kind = 'handover'
                elseif info.reason == 'resolved' then
                    local aed = aedRecent[r.src .. '|' .. tostring(info.patient)]
                    if aed and os.time() - aed < 300 then
                        kind = nil -- already counted as an AED save
                    elseif info.wokenBy == r.src then
                        kind = 'save'
                    else
                        kind = 'assist'
                    end
                end
                if kind then credit(r.src, info.patient, kind, info.handedOverAt) end
            end
        end
    end)
end)

---------------------------------------------------------------------------
-- PublicDefib (server-only event raised by NDM_PublicDefib)
---------------------------------------------------------------------------
AddEventHandler('NDM_PublicDefib:server:shock', function(src, patient, success, cabinet)
    CreateThread(function()
        local cid, name = who(src)
        if not cid then return end
        bump(cid, name, { aed_shocks = 1 })
        if success then
            aedRecent[src .. '|' .. tostring(patient)] = os.time()
            credit(src, patient, 'aed', cabinet)
        else
            pushStats(src, cid)
        end
    end)
end)

---------------------------------------------------------------------------
-- Public defibs near the player (NDM_PublicDefib shares its cabinets in GlobalState)
---------------------------------------------------------------------------
local function defibs(src)
    if not Config.Defibs.Enabled then return { enabled = false } end
    local defs = GlobalState.NDM_PublicDefib_defs
    local st = GlobalState.NDM_PublicDefib
    if GetResourceState(Config.PublicDefibResource) ~= 'started' or type(defs) ~= 'table' then
        return { enabled = true, running = false, items = {} }
    end
    local states = type(st) == 'table' and type(st.cabinets) == 'table' and st.cabinets or {}
    local list = {}
    for id, d in pairs(defs) do
        local c = d.coords
        if type(c) == 'table' or type(c) == 'vector4' or type(c) == 'vector3' then
            list[#list + 1] = {
                label = d.label or 'Public defibrillator',
                state = states[id] or 'ready',
                distance = distTo(src, c),
                x = c.x, y = c.y,
            }
        end
    end
    table.sort(list, function(a, b) return (a.distance or 1e9) < (b.distance or 1e9) end)
    while #list > Config.Defibs.MaxListed do table.remove(list) end
    return { enabled = true, running = true, unlocked = type(st) == 'table' and st.unlocked == true, items = list }
end

---------------------------------------------------------------------------
-- Phone app + RPCs
---------------------------------------------------------------------------
local RPC = {}

RPC.state = function(src)
    local _, name = who(src)
    local st = buildState(src)
    st.name = name
    st.defibs = Config.Defibs.Enabled
    phone('SetAppBadge', src, APP, st.alerts and #st.alerts or 0)
    return st
end

RPC.stats = function(src)
    local cid = who(src)
    if not cid then return { error = 'noplayer' } end
    return getStats(cid)
end

RPC.leaderboard = function(src, data)
    local cid = who(src)
    if not cid then return { error = 'noplayer' } end
    return leaderboard(cid, type(data) == 'table' and data.period or 'all')
end

RPC.defibs = function(src) return defibs(src) end

RPC.accept = function(src, data)
    local id = tonumber(type(data) == 'table' and data.id)
    if not id then return { error = 'invalid' } end
    if not goodcivRes() then return { error = 'offline' } end
    local ok = gc('AcceptIncident', src, id)
    if not ok then return { error = 'unavailable', state = buildState(src) } end
    return { ok = true, state = buildState(src) }
end

RPC.decline = function(src, data)
    local id = tonumber(type(data) == 'table' and data.id)
    if not id then return { error = 'invalid' } end
    declined[src] = declined[src] or {}
    declined[src][id] = true
    gc('DeclineAlert', src, id)
    local st = buildState(src)
    phone('SetAppBadge', src, APP, st.alerts and #st.alerts or 0)
    return { ok = true, state = st }
end

RPC.abandon = function(src)
    if not goodcivRes() then return { error = 'offline' } end
    gc('AbandonIncident', src)
    return { ok = true, state = buildState(src) }
end

RPC.duty = function(src)
    if not goodcivRes() then return { error = 'offline' } end
    gc('ToggleCarrier', src)
    return { ok = true, state = buildState(src) }
end

-- Requests from the page come through client/main.lua (NUI callback -> this event), not apex_phone's
-- RegisterAppRPC: apex only accepts real Lua functions there, and a function sent from another resource
-- always arrives as a function reference, so it refuses every handler.
local RATE_WINDOW, RATE_MAX = 5, 20  -- at most 20 requests per player per 5 seconds
local rate = {}

RegisterNetEvent('ndm_goodcivapp:server:call', function(id, name, data)
    local src = source
    if type(id) ~= 'number' or type(name) ~= 'string' then return end
    local fn = RPC[name]
    if not fn then
        return TriggerClientEvent('ndm_goodcivapp:client:reply', src, id, { error = 'nohandler' })
    end
    local now = os.time()
    local r = rate[src]
    if not r or now - r.start >= RATE_WINDOW then r = { start = now, n = 0 } rate[src] = r end
    r.n = r.n + 1
    if r.n > RATE_MAX then
        return TriggerClientEvent('ndm_goodcivapp:client:reply', src, id, { error = 'ratelimit' })
    end
    local ok, result = pcall(fn, src, type(data) == 'table' and data or {})
    if not ok then
        print(('^1[goodcivapp]^7 %s failed: %s'):format(name, tostring(result)))
        result = { error = 'internal' }
    end
    TriggerClientEvent('ndm_goodcivapp:client:reply', src, id, result or {})
end)

local function setup()
    local ok = phone('RegisterApp', {
        id = APP,
        name = Config.App.Name,
        -- ?res= tells the page which resource's NUI callback to call
        url = ('nui://%s/html/index.html?res=%s'):format(RES, RES),
        icon = Config.App.Icon,
        category = Config.App.Category,
        description = Config.App.Description,
        author = 'NDM Development',
        defaultInstalled = Config.App.DefaultInstalled,
        statusBar = 'auto',
    })
    print(('^2[goodcivapp]^7 app "%s" %s on apex_phone'):format(APP, ok and 'registered' or 'could NOT be registered'))
end

-- console: goodcivapp_register (re-sends the app to apex_phone)
RegisterCommand('goodcivapp_register', function(src)
    if src ~= 0 then return end
    setup()
end, true)

-- apex_phone keeps registrations in memory: register now and again whenever it restarts
CreateThread(function()
    if GetResourceState(PHONE) == 'started' then setup() end
end)

AddEventHandler('onResourceStart', function(res)
    if res == PHONE then
        Wait(500)
        setup()
    end
end)

AddEventHandler('playerDropped', function()
    local src = source
    alertedAt[src], declined[src], queued[src], rate[src] = nil, nil, nil, nil
end)
