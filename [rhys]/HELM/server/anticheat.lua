local localCfg = Config.AntiCheat or {}
local RESOURCE = GetCurrentResourceName()

HelmAC = { ready = false }

local cfg = nil
local version = nil
local lists = {}
local panelWl = {}
local staffLicense, staffDiscord = {}, {}
local tempWl = {}
local txAdmins = {}
local aceCache = {}
local state = {}
local joinedAt = {}
local graceUntil = {}
local permits = {}
local listeners = {}

local REPORT_EVERY = 5 * 60 * 1000
local STRIKE_WINDOW = 10 * 60 * 1000
local REFRESH_MS = 5 * 60 * 1000

local LEGACY = { GodMode = 'godmode', Health = 'health', Invisible = 'invisible', Weapons = 'weapon_blacklist', Teleport = 'teleport', EntitySpam = 'entity_spam' }
local legacyOff = {}
for key, module in pairs(LEGACY) do
    if localCfg[key] == false then legacyOff[module] = true end
end

local function u32(n) return (tonumber(n) or 0) % 4294967296 end
HelmAC.u32 = u32

local function hashSet(names)
    local out = {}
    for _, name in ipairs(names or {}) do
        local n = tonumber(name)
        out[n and u32(n) or u32(GetHashKey(name))] = tostring(name)
    end
    return out
end

local function wordSet(names)
    local out = {}
    for _, name in ipairs(names or {}) do out[tostring(name):lower()] = true end
    return out
end

local function buildLists()
    local l = cfg.lists or {}
    local weapons = {}
    for _, w in ipairs(l.weapons or {}) do weapons[#weapons + 1] = w end
    for _, w in ipairs(localCfg.BlacklistedWeapons or {}) do weapons[#weapons + 1] = w end
    lists = {
        weapons = hashSet(weapons),
        vehicles = hashSet(l.vehicles),
        peds = hashSet(l.peds),
        objects = hashSet(l.objects),
        explosions = {},
        commands = l.commands or {},
        textures = l.textures or {},
        trapEvents = l.trapEvents or {},
        weaponNames = weapons,
    }
    for _, n in ipairs(l.explosions or {}) do
        if tonumber(n) then lists.explosions[tonumber(n)] = true end
    end
    lists.blockedNames = {}
    for _, n in ipairs((cfg.connect or {}).blockedNames or {}) do lists.blockedNames[#lists.blockedNames + 1] = tostring(n):lower() end
end

local function apply(data)
    if type(data) ~= 'table' or type(data.config) ~= 'table' or type(data.config.modules) ~= 'table' then return false end
    cfg = data.config
    version = data.version
    buildLists()
    panelWl = {}
    for _, w in ipairs(data.whitelist or {}) do
        if type(w.license) == 'string' then
            if type(w.modules) ~= 'table' or #w.modules == 0 then
                panelWl[w.license] = true
            else
                local set = {}
                for _, m in ipairs(w.modules) do set[m] = true end
                panelWl[w.license] = set
            end
        end
    end
    staffLicense, staffDiscord = {}, {}
    for _, s in ipairs(data.staff or {}) do
        if type(s.license) == 'string' then staffLicense[s.license] = true end
        if type(s.discord) == 'string' then staffDiscord['discord:' .. s.discord] = true end
    end
    HelmAC.ready = true
    if HelmRules then HelmRules.set(data.rules or {}) end
    for _, fn in ipairs(listeners) do pcall(fn) end
    return true
end

local function fetch()
    local res = HelmApi('GET', '/api/game/anticheat/config')
    if res.status == 200 and res.data and apply(res.data) then
        HelmStore.set('ac_config', json.encode(res.data))
        return true
    end
    return false
end

function HelmAcVersion(v)
    if version ~= nil and v ~= version then CreateThread(fetch) end
end

function HelmAC.onConfig(fn) listeners[#listeners + 1] = fn end
function HelmAC.active() return cfg ~= nil and cfg.enabled == true and localCfg.Enabled ~= false end
function HelmAC.config() return cfg end
function HelmAC.lists() return lists end

function HelmAC.action(module)
    if not HelmAC.active() or legacyOff[module] then return 'off' end
    local m = cfg.modules[module]
    return m and m.action or 'off'
end

function HelmAC.on(module) return HelmAC.action(module) ~= 'off' end

function HelmAC.opt(module, key, default)
    local m = cfg and cfg.modules[module]
    local v = m and type(m.options) == 'table' and tonumber(m.options[key])
    return v or default
end

local function isStaff(src)
    local license = HelmLicense(src)
    if license and staffLicense[license] then return true end
    if next(staffDiscord) then
        local discord = GetPlayerIdentifierByType(src, 'discord')
        if discord and staffDiscord[discord] then return true end
    end
    return false
end
HelmAC.isStaff = isStaff

local function ace(src, module)
    local now = GetGameTimer()
    local c = aceCache[src]
    if not c or now - c.at > 60000 then
        c = { at = now, all = IsPlayerAceAllowed(src, 'helm.bypass') and true or false }
        aceCache[src] = c
    end
    if c.all then return true end
    if module == nil then return false end
    if c[module] == nil then c[module] = IsPlayerAceAllowed(src, 'helm.bypass.' .. module) and true or false end
    return c[module]
end

function HelmAC.bypass(src, module)
    src = tonumber(src)
    if not src or src <= 0 then return true end
    local t = tempWl[src]
    if t and (t['*'] or (module and t[module])) then return true end
    if cfg and cfg.whitelistStaff ~= false and isStaff(src) then return true end
    if cfg and cfg.whitelistTxAdmin ~= false and txAdmins[src] then return true end
    local w = panelWl[HelmLicense(src) or '']
    if w == true or (module and type(w) == 'table' and w[module]) then return true end
    return ace(src, module)
end

AddEventHandler('txAdmin:events:adminAuth', function(d)
    if type(d) ~= 'table' then return end
    local id = tonumber(d.netid)
    if id == -1 then txAdmins = {} return end
    if id then txAdmins[id] = d.isAdmin and true or nil end
end)

function HelmAntiCheatGrace(src, ms)
    graceUntil[src] = GetGameTimer() + (ms or 10000)
end
exports('Grace', HelmAntiCheatGrace)

local PERMITS = {}
for _, kind in ipairs({
    'teleport', 'godmode', 'invisible', 'noclip', 'speed', 'superjump', 'spectate', 'freecam', 'vision', 'weapon_damage',
    'infinite_ammo', 'vehicle_mods', 'health',
}) do PERMITS[kind] = true end

-- A script saying "that was me" (hook.lua). Each one covers 15 seconds, or 5 once the script says it has stopped.
function HelmAC.permit(src, kind, on)
    src = tonumber(src)
    if not src or not PERMITS[kind] or not GetPlayerName(src) then return false end
    permits[src] = permits[src] or {}
    permits[src][kind] = GetGameTimer() + (on == false and 5000 or 15000)
    if kind == 'teleport' and HelmAC.forgiveJump then HelmAC.forgiveJump(src) end
    return true
end

function HelmAC.permitted(src, kind)
    local p = permits[src]
    return p ~= nil and (p[kind] or 0) > GetGameTimer()
end

AddEventHandler('helm:ac:permitLocal', function(src, kind, on) HelmAC.permit(src, kind, on) end)

function HelmAC.settled(src)
    local now = GetGameTimer()
    local grace = ((cfg and tonumber(cfg.joinGraceSeconds)) or 60) * 1000
    return now - (joinedAt[src] or now) > grace and now > (graceUntil[src] or 0)
end

function HelmAC.joinedFor(src) return GetGameTimer() - (joinedAt[src] or GetGameTimer()) end

local function setTemp(src, module, on)
    src = tonumber(src)
    if not src or type(module) ~= 'string' or module == '' then return false end
    tempWl[src] = tempWl[src] or {}
    tempWl[src][module] = on and true or nil
    if not on then HelmAntiCheatGrace(src, 5000) end
    if HelmAcClientSync then HelmAcClientSync(src) end
    return true
end
exports('tempWhitelistPlayer', function(src, module) return setTemp(src, module, true) end)
exports('tempUnWhitelistPlayer', function(src, module) return setTemp(src, module, false) end)

local held = {}
HelmStore.onLoad(function()
    local ok, data = pcall(json.decode, HelmStore.get('ac_held') or '')
    if ok and type(data) == 'table' then held = data end
end)
local function saveHeld() HelmStore.set('ac_held', next(held) and json.encode(held) or nil) end

function HelmAcLocalBan(license)
    local h = license and held[license]
    if not h then return nil end
    if h.expiresAtMs and h.expiresAtMs < os.time() * 1000 then
        held[license] = nil
        saveHeld()
        return nil
    end
    return { reason = h.reason, expiresAtMs = h.expiresAtMs }
end

local function st(src)
    local s = state[src]
    if not s then
        s = { strikes = {}, lastReport = {} }
        state[src] = s
    end
    return s
end

local function send(body) return HelmApi('POST', '/api/game/anticheat/detections', body) end

local retry = {}
CreateThread(function()
    while true do
        Wait(60000)
        if #retry > 0 then
            local pending = retry
            retry = {}
            for _, body in ipairs(pending) do
                local res = send(body)
                if res.status ~= 200 and #retry < 200 and (res.status == 0 or res.status >= 500) then retry[#retry + 1] = body end
            end
        end
        for license, h in pairs(held) do
            if type(h.body) == 'table' then
                local res = send(h.body)
                if res.status == 200 then
                    held[license] = nil
                    saveHeld()
                elseif res.status ~= 0 and res.status < 500 then
                    h.body = nil
                    saveHeld()
                end
            end
        end
    end
end)

local function notifyStaff(licenses, text)
    if cfg and cfg.notifyStaff == false then return end
    HelmNotifyStaff(licenses, 'Anti-cheat', text)
end

local function position(src)
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return nil end
    local c = GetEntityCoords(ped)
    return { x = math.floor(c.x), y = math.floor(c.y), z = math.floor(c.z) }
end

local function carryOut(src, action, o)
    local name = GetPlayerName(src) or 'unknown'
    local license = HelmLicense(src)
    if not license then
        if action == 'kick' or action == 'ban' then DropPlayer(src, o.reason or 'Removed by the anti-cheat') end
        return false
    end
    local data = o.data or {}
    data.pos = data.pos or position(src)
    local removing = action == 'kick' or action == 'ban'
    local body = {
        license = license, name = HelmTrim(name, 64), src = src <= 65535 and src or nil, identifiers = HelmIdentifiers(src),
        module = o.module, ruleId = o.ruleId, severity = o.severity or 'medium',
        message = HelmTrim(('[%d] %s %s'):format(src, name, o.message), 400), data = next(data) and data or nil,
        action = action, reason = o.reason, details = o.details, banHours = o.banHours,
        source = o.source or 'anticheat', by = HelmTrim(o.by, 60),
        evidence = o.evidence ~= false and (removing or action == 'warn' or o.evidence == true),
    }
    local res = send(body)
    local ok = res.status == 200 and res.data ~= nil
    local d = ok and res.data or {}
    local reason = d.reason or o.reason or 'Removed by the anti-cheat'

    if ok then
        if o.source ~= 'script' then notifyStaff(d.notify, body.message) end
    elseif (res.status == 0 or res.status >= 500) and action ~= 'ban' then
        body.evidence = false
        if #retry < 200 then retry[#retry + 1] = body end
    end

    local waitMs = 0
    if GetPlayerName(src) then
        if d.screenshotId and HelmRequestScreenshot(src, d.screenshotId) then waitMs = 2500 end
        if type(d.clip) == 'table' and HelmRequestClip(src, d.clip.id, d.clip.token, cfg and cfg.replay and cfg.replay.seconds) then waitMs = 4000 end
    end

    if action == 'warn' then
        if GetPlayerName(src) then HelmWarn(src, reason, 'Helm Anti-cheat') end
        TriggerEvent('helm:playerWarned', src, reason, o.details or o.message, o.source ~= 'script')
    elseif removing then
        local expiresAt = d.expiresAt
        if action == 'ban' and not ok then
            local hours = tonumber(o.banHours) or (cfg and tonumber(cfg.banHours)) or 0
            body.evidence = false
            held[license] = { reason = reason, expiresAtMs = hours > 0 and (os.time() + hours * 3600) * 1000 or nil, body = body }
            saveHeld()
        end
        TriggerEvent(action == 'ban' and 'helm:playerBanned' or 'helm:playerKicked', src, reason, o.details or o.message, o.source ~= 'script')
        if waitMs > 0 then Wait(waitMs) end
        if GetPlayerName(src) and HelmLicense(src) == license then
            HelmRemove(src, { kind = action, detail = reason, by = o.source == 'script' and (o.by or 'Server') or 'Helm Anti-cheat', expiresAt = expiresAt, license = license })
        end
    end
    return ok, d
end

function HelmAC.flag(src, module, message, data, severity)
    src = tonumber(src)
    if not src or src <= 0 or not GetPlayerName(src) then return false end
    local action = HelmAC.action(module)
    if action == 'off' or HelmAC.bypass(src, module) or HelmAC.permitted(src, module) then return false end
    local s = st(src)
    if s.removing then return true end
    local now = GetGameTimer()

    local hits = s.strikes[module] or {}
    while hits[1] and now - hits[1] > STRIKE_WINDOW do table.remove(hits, 1) end
    hits[#hits + 1] = now
    s.strikes[module] = hits

    local m = cfg.modules[module]
    local punish = (action == 'warn' or action == 'kick' or action == 'ban') and #hits >= (tonumber(m.strikes) or 1)
    if punish then
        s.strikes[module] = {}
        if action ~= 'warn' then s.removing = true end
    else
        if s.lastReport[module] and now - s.lastReport[module] < REPORT_EVERY then return true end
        action = 'log'
    end
    s.lastReport[module] = now

    CreateThread(function()
        carryOut(src, action, { module = module, message = message, data = data, severity = severity or 'medium' })
    end)
    return true
end

function HelmAC.ruleHit(src, rule, action, message, data)
    local s = st(src)
    if s.removing then return end
    local now = GetGameTimer()
    local key = 'rule:' .. rule.id
    if (action == 'log' or action == 'block') then
        if s.lastReport[key] and now - s.lastReport[key] < 30000 then return end
    elseif action == 'kick' or action == 'ban' then
        s.removing = true
    end
    s.lastReport[key] = now
    CreateThread(function()
        carryOut(src, action, {
            module = 'rule', ruleId = rule.id, message = message, data = data, severity = 'high',
            reason = ('Security rule: %s'):format(rule.name),
        })
        if src > 65535 then state[src] = nil end
    end)
end

local function scriptAction(action)
    return function(src, reason, details, overrideWhitelist)
        src = tonumber(src)
        if not src or not GetPlayerName(src) or type(reason) ~= 'string' or not reason:find('%S') then return false end
        if not overrideWhitelist and HelmAC.bypass(src) then return false end
        local by = GetInvokingResource() or RESOURCE
        local s = st(src)
        if action ~= 'warn' then
            if s.removing then return true end
            s.removing = true
        end
        CreateThread(function()
            carryOut(src, action, {
                module = 'manual', source = 'script', by = by, severity = 'medium',
                message = ('%s by %s: %s'):format(action == 'ban' and 'was banned' or action == 'kick' and 'was kicked' or 'was warned', by, reason),
                reason = HelmTrim(reason, 300), details = type(details) == 'string' and HelmTrim(details, 400) or nil,
            })
        end)
        return true
    end
end
exports('banPlayer', scriptAction('ban'))
exports('kickPlayer', scriptAction('kick'))
exports('warnPlayer', scriptAction('warn'))

local function revoke(kind)
    return function(id)
        if type(id) ~= 'string' or id == '' then return false end
        local res = HelmApi('POST', '/api/game/anticheat/revoke', { id = id, type = kind, by = GetInvokingResource() or RESOURCE })
        return res.status == 200 and res.data ~= nil and res.data.ok == true
    end
end
exports('removeBan', revoke('BAN'))
exports('removeKick', revoke('KICK'))
exports('removeWarn', revoke('WARN'))

exports('getBanInfo', function(banId)
    if type(banId) ~= 'string' or banId == '' then return nil end
    local res = HelmApi('POST', '/api/game/anticheat/bans', { banId = banId })
    return res.status == 200 and res.data and res.data.bans and res.data.bans[1] or nil
end)

exports('getPlayerBans', function(identifiers)
    if type(identifiers) ~= 'table' or #identifiers == 0 then return {} end
    local res = HelmApi('POST', '/api/game/anticheat/bans', { identifiers = identifiers })
    return res.status == 200 and res.data and res.data.bans or {}
end)

local function discordAgeDays(discord)
    local id = discord and tonumber((discord:gsub('^discord:', '')))
    if not id or math.type(id) ~= 'integer' then return nil end
    local createdMs = (id >> 22) + 1420070400000
    return math.floor((os.time() * 1000 - createdMs) / 86400000)
end

function HelmAcConnect(src, license, identifiers)
    local ban = HelmAcLocalBan(license)
    if ban then return 'You are banned from this server', 'Reason: ' .. (ban.reason or 'Anti-cheat') .. '.' end
    if not HelmAC.active() then return nil end
    local c = cfg.connect or {}
    local name = GetPlayerName(src) or ''
    local discord = GetPlayerIdentifierByType(src, 'discord')
    local steam = GetPlayerIdentifierByType(src, 'steam')
    local age = discordAgeDays(discord)
    local exempt = isStaff(src) or panelWl[license] == true

    if not exempt then
        if c.requireDiscord and not discord then
            return 'Discord is needed to join', 'Open Discord, make sure it is linked in FiveM settings, restart FiveM and connect again.'
        end
        if c.requireSteam and not steam then
            return 'Steam is needed to join', 'Start Steam, then restart FiveM and connect again.'
        end
        local minAge = tonumber(c.minDiscordAgeDays) or 0
        if minAge > 0 and age and age < minAge then
            return 'Your Discord account is too new', ('This server asks for a Discord account at least %d days old.'):format(minAge)
        end
        local lower = name:lower()
        for _, bad in ipairs(lists.blockedNames or {}) do
            if lower:find(bad, 1, true) then return 'That name is not allowed here', 'Change your FiveM name in settings and connect again.' end
        end
    end

    if HelmRules then
        local blocked, rule = HelmRules.run('playerConnecting', src, {
            name = name, license = license, discord = discord and discord:gsub('^discord:', '') or nil,
            steam = steam, discordAgeDays = age, identifiers = identifiers, tokens = GetNumPlayerTokens(src) or 0,
        })
        if blocked then return 'You can\'t join this server', ('Refused by a server rule%s.'):format(rule and (' (' .. rule .. ')') or '') end
    end
    return nil
end

AddEventHandler('playerJoining', function() joinedAt[source] = GetGameTimer() end)
AddEventHandler('playerDropped', function()
    local src = source
    state[src], tempWl[src], txAdmins[src], aceCache[src], joinedAt[src], graceUntil[src] = nil, nil, nil, nil, nil, nil
    permits[src] = nil
end)

CreateThread(function()
    for _, s in ipairs(GetPlayers()) do joinedAt[tonumber(s)] = GetGameTimer() end
    if localCfg.Enabled == false then
        print('^3[helm]^7 Anti-cheat is off (Config.AntiCheat.Enabled = false). The ban, kick and warn exports still work.')
    end
    HelmStore.onLoad(function()
        if version ~= nil then return end
        local ok, saved = pcall(json.decode, HelmStore.get('ac_config') or '')
        if ok and type(saved) == 'table' then apply(saved) end
    end)
    Wait(3000)
    while not fetch() do Wait(30000) end
    while true do
        Wait(REFRESH_MS)
        fetch()
    end
end)
