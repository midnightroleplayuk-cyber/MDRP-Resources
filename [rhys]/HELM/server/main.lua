local function debug(...)
    if Config.Debug then print('[helm]', ...) end
end

local SERVER_TOKEN = GetConvar('helm_token', '')
if SERVER_TOKEN == '' then SERVER_TOKEN = Config.ServerToken or '' end
if SERVER_TOKEN == '' or SERVER_TOKEN == 'hs_replace_me' then
    print('^1[helm] No server token set. Put it in server_config.lua or add  set helm_token "hs_..."  to server.cfg.^7')
end

local API_TIMEOUT_MS = 20000
local CONNECT_TIMEOUT_MS = 8000
local PANEL_RETRY_MS = 30000

local lastRefused = {}
local function refused(path, data)
    local now = GetGameTimer()
    if lastRefused[path] and now - lastRefused[path] < 300000 then return end
    lastRefused[path] = now
    print(('^3[helm]^7 the panel did not accept %s: %s'):format(path, tostring(data.error or 'invalid request')))
end

local function api(method, path, body, timeoutMs)
    local p = promise.new()
    local settled = false
    local function settle(r)
        if settled then return end
        settled = true
        p:resolve(r)
    end
    SetTimeout(timeoutMs or API_TIMEOUT_MS, function() settle({ status = 0 }) end)
    PerformHttpRequest((Config.PanelUrl:gsub('/+$', '')) .. path, function(status, text)
        local ok, data = pcall(json.decode, text or '')
        data = (ok and type(data) == 'table') and data or nil
        if status == 400 and data and data.issues then refused(path, data) end
        settle({ status = status, data = data })
    end, method, body and json.encode(body) or '', {
        ['Content-Type'] = 'application/json',
        ['Authorization'] = 'Bearer ' .. SERVER_TOKEN,
    })
    return Citizen.Await(p)
end

HelmApi = api

local function identifiersFor(src)
    local ids = {}
    for _, id in ipairs(GetPlayerIdentifiers(src)) do
        if not id:find('^ip:') and #id <= 100 and #ids < 20 then ids[#ids + 1] = id end
    end
    return ids
end

local function licenseFor(src)
    return GetPlayerIdentifierByType(src, 'license')
end

local function tokensFor(src)
    local out = {}
    local n = GetNumPlayerTokens(src) or 0
    for i = 0, math.min(n, 30) - 1 do
        local t = GetPlayerToken(src, i)
        if t and #t <= 100 then out[#out + 1] = t end
    end
    return out
end

local function nameOf(src) return HelmTrim(GetPlayerName(src) or 'unknown', 64) end

HelmIdentifiers = identifiersFor
HelmLicense = licenseFor
HelmTokens = tokensFor

local function sourceByLicense(license)
    for _, src in ipairs(GetPlayers()) do
        if licenseFor(tonumber(src)) == license then return tonumber(src) end
    end
    return nil
end

local function alertsKey(src)
    local license = licenseFor(src)
    return license and ('alerts_off:' .. license) or nil
end

function HelmAlertsOn(src)
    local key = alertsKey(src)
    return not key or HelmStore.get(key) == nil
end

function HelmSetAlerts(src, on)
    local key = alertsKey(src)
    if not key then return end
    HelmStore.set(key, not on and '1' or nil)
end

local function notifyStaff(licenses, title, message)
    if type(licenses) ~= 'table' or #licenses == 0 or not message then return end
    local wanted = {}
    for _, l in ipairs(licenses) do wanted[l] = true end
    for _, s in ipairs(GetPlayers()) do
        local src = tonumber(s)
        if wanted[licenseFor(src)] and HelmAlertsOn(src) then
            TriggerClientEvent('helm:client:staffNotice', src, title, message)
            if GetResourceState('chat') == 'started' then
                TriggerClientEvent('chat:addMessage', src, { args = { 'HELM ' .. title:upper(), message } })
            end
        end
    end
end
HelmNotifyStaff = notifyStaff

local function formatExpiry(iso)
    local d, t = tostring(iso):match('^(%d+%-%d+%-%d+)T(%d+:%d+)')
    return d and (d .. ' ' .. t .. ' UTC') or tostring(iso)
end

function HelmConnectCard(o)
    local cc = Config.ConnectCards or {}
    local logo = cc.Logo or ((Config.PanelUrl:gsub('/+$', '')) .. '/helm-card.png')
    local title = cc.ServerName or o.title
    local body = { { type = 'Image', url = logo, size = 'auto', horizontalAlignment = 'center' } }
    if title then
        body[#body + 1] = { type = 'TextBlock', text = title, size = 'large', weight = 'bolder', horizontalAlignment = 'center', wrap = true, spacing = 'medium' }
    end
    body[#body + 1] = { type = 'TextBlock', text = o.headline, size = o.size or 'large', weight = 'bolder', color = o.color, horizontalAlignment = 'center', wrap = true, spacing = 'medium' }
    if o.sub then body[#body + 1] = { type = 'TextBlock', text = o.sub, isSubtle = true, horizontalAlignment = 'center', spacing = 'none' } end
    if o.facts then body[#body + 1] = { type = 'FactSet', facts = o.facts, spacing = 'medium' } end
    if o.help then body[#body + 1] = { type = 'TextBlock', text = o.help, wrap = true, isSubtle = true, horizontalAlignment = 'center', spacing = 'medium' } end

    local actions = {}
    for _, l in ipairs(o.links or {}) do actions[#actions + 1] = { type = 'Action.OpenUrl', title = l.label, url = l.url } end
    for _, l in ipairs(cc.Links or {}) do
        if l.label and l.url then actions[#actions + 1] = { type = 'Action.OpenUrl', title = l.label, url = l.url } end
    end
    if o.close then actions[#actions + 1] = { type = 'Action.Submit', title = 'Close', data = { action = 'close' } } end

    return json.encode({
        type = 'AdaptiveCard',
        ['$schema'] = 'http://adaptivecards.io/schemas/adaptive-card.json',
        version = '1.0',
        body = body,
        actions = #actions > 0 and actions or nil,
    })
end

local CARD_SECONDS = 30

local function rejectWithCard(deferrals, title, facts, help, plain, links)
    if Config.BrandedRejections == false then
        deferrals.done(plain)
        return
    end

    local finished = false
    local function finish()
        if finished then return end
        finished = true
        deferrals.done(plain)
    end

    local ok, err = pcall(function()
        local card = HelmConnectCard({ headline = title, color = 'attention', facts = facts, help = help, links = links, close = true })
        deferrals.presentCard(card, function() finish() end)
    end)
    if not ok then
        print(('^3[helm]^7 could not show the rejection card (%s); using the plain message'):format(tostring(err)))
        finish()
        return
    end
    SetTimeout(CARD_SECONDS * 1000, finish)
end

local banIndex = {}
local banCount = 0

local function indexBans(list)
    local idx, n = {}, 0
    for _, b in ipairs(list or {}) do
        local entry = { reason = b.reason, expiresAtMs = b.expiresAtMs }
        if b.license then idx[b.license] = entry end
        for _, id in ipairs(b.identifiers or {}) do idx[id] = entry end
        n = n + 1
    end
    banIndex, banCount = idx, n
end

if Config.BanCache ~= false then
    HelmStore.onLoad(function()
        local ok, data = pcall(json.decode, HelmStore.get('bans') or '')
        if ok and type(data) == 'table' then indexBans(data.bans) end
    end)

    CreateThread(function()
        Wait(5000)
        while true do
            local res = api('GET', '/api/game/bans')
            if res.status == 200 and res.data and type(res.data.bans) == 'table' then
                indexBans(res.data.bans)
                HelmStore.set('bans', json.encode({ bans = res.data.bans }))
                debug(('ban list refreshed: %d active bans'):format(banCount))
            end
            Wait((Config.BanListSeconds or 120) * 1000)
        end
    end)
end

local function cachedBan(license, identifiers)
    local held = HelmAcLocalBan and HelmAcLocalBan(license)
    if held then return held end
    if Config.BanCache == false then return nil end
    local nowMs = os.time() * 1000
    local function live(e) return e and (not e.expiresAtMs or e.expiresAtMs > nowMs) and e or nil end
    local hit = live(banIndex[license])
    if hit then return hit end
    for _, id in ipairs(identifiers or {}) do
        hit = live(banIndex[id])
        if hit then return hit end
    end
    return nil
end

local launchLock
local panelDownUntil = 0

local function launchLockFrom(data)
    if type(data) ~= 'table' then return nil end
    local left = tonumber(data.secondsLeft)
    return { opensAt = left and (os.time() + left) or nil, label = data.opensLabel, message = data.message }
end

local function launchLockActive()
    return launchLock and (not launchLock.opensAt or launchLock.opensAt > os.time()) and launchLock or nil
end

local function countdown(seconds)
    if seconds < 60 then return 'less than a minute' end
    local d, h, m = math.floor(seconds / 86400), math.floor(seconds % 86400 / 3600), math.floor(seconds % 3600 / 60)
    local parts = {}
    if d > 0 then parts[#parts + 1] = ('%d day%s'):format(d, d == 1 and '' or 's') end
    if h > 0 then parts[#parts + 1] = ('%d hour%s'):format(h, h == 1 and '' or 's') end
    if d == 0 and m > 0 then parts[#parts + 1] = ('%d minute%s'):format(m, m == 1 and '' or 's') end
    return table.concat(parts, ' ')
end

local function rejectLaunch(deferrals, lock)
    local facts, plain = {}, 'This server has not launched yet.'
    if lock.opensAt then
        local left = countdown(math.max(0, lock.opensAt - os.time()))
        facts[#facts + 1] = { title = 'Opens', value = lock.label or os.date('!%Y-%m-%d %H:%M UTC', lock.opensAt) }
        facts[#facts + 1] = { title = 'Time left', value = left }
        plain = ('This server opens %s (in %s).'):format(lock.label or os.date('!%Y-%m-%d %H:%M UTC', lock.opensAt), left)
    end
    local help = lock.message or 'Come back when the server launches.'
    rejectWithCard(deferrals, lock.opensAt and 'Launching soon' or 'Not open yet', #facts > 0 and facts or nil, help, plain .. ' ' .. help)
end

local function checkAccess(src, deferrals)
    deferrals.update('Checking access...')

    local license = licenseFor(src)
    if not license then
        deferrals.done('No Rockstar license found. Restart FiveM and try again.')
        return
    end

    local identifiers = identifiersFor(src)
    if HelmAcConnect then
        local title, help = HelmAcConnect(src, license, identifiers)
        if title then
            rejectWithCard(deferrals, title, nil, help, title .. '. ' .. help)
            return false
        end
    end
    local res = { status = 0 }
    if GetGameTimer() >= panelDownUntil then
        res = api('POST', '/api/game/ban-check', {
            license = license, name = nameOf(src), identifiers = identifiers, tokens = tokensFor(src),
        }, CONNECT_TIMEOUT_MS)
        if res.status == 0 then panelDownUntil = GetGameTimer() + PANEL_RETRY_MS end
    end
    if res.status ~= 200 or not res.data then
        debug('ban-check failed, status', res.status)
        local ban = cachedBan(license, identifiers)
        if ban then
            local expires = ban.expiresAtMs and os.date('!%Y-%m-%d %H:%M UTC', math.floor(ban.expiresAtMs / 1000)) or nil
            local plain = ('You are banned. Reason: %s. %s'):format(ban.reason or 'n/a', expires and ('Expires: ' .. expires) or 'This ban is permanent.')
            rejectWithCard(deferrals, 'You are banned from this server', {
                { title = 'Reason', value = ban.reason or 'No reason given' },
                { title = 'Expires', value = expires or 'Never (permanent)' },
            }, 'If you think this is a mistake, contact the server staff.', plain)
            return false
        end
        local lock = launchLockActive()
        if lock then
            rejectLaunch(deferrals, lock)
            return false
        end
        if Config.EnforceAllowlist then
            print(('^1[helm]^7 refused %s: the panel did not answer (status %s), so the allowlist could not be checked'):format(GetPlayerName(src) or license, tostring(res.status)))
            deferrals.done('This server could not check the allowlist right now. Try again in a minute.')
            return false
        end
        return true, 0
    end

    if res.data.banned then
        local expires = res.data.expiresAt and formatExpiry(res.data.expiresAt) or nil
        local plain = ('You are banned. Reason: %s. %s'):format(res.data.reason or 'n/a', expires and ('Expires: ' .. expires) or 'This ban is permanent.')
        local facts = {
            { title = 'Reason', value = res.data.reason or 'No reason given' },
            { title = 'Expires', value = expires or 'Never (permanent)' },
        }
        if res.data.banRef then facts[#facts + 1] = { title = 'Ban ID', value = res.data.banRef } end
        local help = 'If you think this is a mistake, contact the server staff.'
        local links
        if res.data.appealUrl then
            help = 'Think this is a mistake? Press Appeal and sign in with Discord.'
            links = { { label = 'Appeal', url = res.data.appealUrl } }
            plain = plain .. ' Appeal at ' .. res.data.appealUrl .. ' (ban ID ' .. (res.data.banRef or '') .. ').'
        end
        rejectWithCard(deferrals, 'You are banned from this server', facts, help, plain, links)
        return
    end

    if res.data.networkNotice then notifyStaff(res.data.notify, 'Shared ban network', res.data.networkNotice) end

    if res.data.evasion then
        notifyStaff(res.data.notify, 'Ban evasion', res.data.staffNotice)
        if Config.BlockBanEvasion then
            rejectWithCard(deferrals, 'You are banned from this server', {
                { title = 'Reason', value = res.data.evasion.reason or 'No reason given' },
            }, 'This device is linked to a banned account. If you think this is a mistake, contact the server staff.',
                'You are banned from this server.')
            return
        end
    end

    if res.data.launchLock then
        launchLock = launchLockFrom(res.data.launchLock)
        rejectLaunch(deferrals, launchLock)
        return false
    end

    if Config.EnforceAllowlist and not res.data.allowlisted then
        local help = res.data.allowlistHelp or 'This server is allowlist only. Ask the server staff to add you, then connect again.'
        rejectWithCard(deferrals, 'You are not allowlisted', nil, help, 'You are not allowlisted on this server. ' .. help)
        return false
    end

    return true, tonumber(res.data.priority) or 0
end

AddEventHandler('playerConnecting', function(name, _, deferrals)
    local src = source
    deferrals.defer()
    Wait(0)
    local ok, allowed, priority = pcall(checkAccess, src, deferrals)
    if not ok then
        print(('^1[helm]^7 connect check failed for %s: %s'):format(tostring(name), tostring(allowed)))
        allowed, priority = not Config.EnforceAllowlist, 0
        if not allowed then deferrals.done('This server could not check the allowlist right now. Try again in a minute.') end
    end
    if allowed then HelmQueueJoin(src, licenseFor(src), priority, deferrals) end
end)

AddEventHandler('playerJoining', function()
    local src = source
    local license = licenseFor(src)
    if not license then return end
    local res = api('POST', '/api/game/session', {
        event = 'join',
        license = license,
        name = nameOf(src),
        identifiers = identifiersFor(src),
        tokens = tokensFor(src),
        src = src,
    })
    if res.status == 200 and res.data and res.data.staffNotice then
        notifyStaff(res.data.notify, 'Player joined', res.data.staffNotice)
    end
end)

AddEventHandler('playerDropped', function(reason)
    local src = source
    local license = licenseFor(src)
    if not license then return end
    api('POST', '/api/game/session', {
        event = 'leave',
        license = license,
        name = nameOf(src),
        identifiers = identifiersFor(src),
        reason = HelmTrim(type(reason) == 'string' and reason or nil, 200),
    })
end)

CreateThread(function()
    while true do
        local live = {}
        for _, s in ipairs(GetPlayers()) do
            local src = tonumber(s)
            local license = licenseFor(src)
            if license and #live < 300 then
                local entry = { id = src, license = license, name = nameOf(src), ping = GetPlayerPing(src) }
                local char = Bridge.Brief(src)
                if char then
                    entry.character = HelmTrim(char.name, 80)
                    entry.job = HelmTrim(char.job, 40)
                end
                local ped = GetPlayerPed(src)
                if ped and ped ~= 0 then
                    local c = GetEntityCoords(ped)
                    entry.x, entry.y, entry.z = math.floor(c.x), math.floor(c.y), math.floor(c.z)
                    local veh = GetVehiclePedIsIn(ped, false)
                    if veh and veh ~= 0 then
                        local plate = (GetVehicleNumberPlateText(veh) or ''):gsub('^%s+', ''):gsub('%s+$', '')
                        entry.vehicle = { plate = plate:sub(1, 16), model = GetEntityModel(veh), driver = GetPedInVehicleSeat(veh, -1) == ped }
                    end
                end
                live[#live + 1] = entry
            end
        end
        local hb = api('POST', '/api/game/heartbeat', {
            playerCount = #GetPlayers(),
            maxPlayers = GetConvarInt('sv_maxclients', 48),
            players = live,
            framework = Bridge.Detected().framework,
            enforceAllowlist = Config.EnforceAllowlist == true,
        })
        if hb.status == 200 and hb.data then
            panelDownUntil = 0
            launchLock = launchLockFrom(hb.data.launchLock)
            if hb.data.ac ~= nil and HelmAcVersion then HelmAcVersion(hb.data.ac) end
        end
        Wait(Config.HeartbeatSeconds * 1000)
    end
end)

local handlers = {}

local TELL_DEFAULTS = { ['goto'] = false, spectate = false, screenshot = false, live_view = false }
function HelmTellPlayer(src, kind, text, by)
    local tell = (Config.Notices or {}).TellPlayer or {}
    local on = tell[kind]
    if on == nil then on = TELL_DEFAULTS[kind] ~= false end
    if not on or not src then return end
    local who = ((Config.Notices or {}).ShowStaffName ~= false and by) and by or 'Staff'
    TriggerClientEvent('helm:client:staffNotice', src, 'Staff action', (text:gsub('{who}', function() return who end)))
end

function HelmRemove(src, p)
    local kind = p.kind == 'ban' and 'ban' or 'kick'
    local detail = p.detail or p.reason or 'Removed by staff'
    local plain
    if kind == 'ban' then
        plain = ('You have been banned. Reason: %s. %s'):format(detail,
            p.expiresAt and ('Expires: ' .. formatExpiry(p.expiresAt)) or 'This ban is permanent.')
    else
        plain = ('You have been kicked. Reason: %s'):format(detail)
    end

    local seconds = math.max(0, math.min(tonumber((Config.Notices or {}).RemovalSeconds) or 8, 30))
    if seconds == 0 then
        DropPlayer(src, plain)
        return true
    end
    TriggerClientEvent('helm:client:removed', src, {
        kind = kind, reason = detail, by = p.by, expiresAt = p.expiresAt, seconds = seconds,
    })
    local license = p.license or licenseFor(src)
    -- The removal screen only holds a game that plays along, so the player waits it out in a world of their own.
    if src <= 65535 then pcall(SetPlayerRoutingBucket, src, 100000 + src) end
    SetTimeout(seconds * 1000, function()
        if GetPlayerName(src) and licenseFor(src) == license then DropPlayer(src, plain) end
    end)
    return true
end

handlers.kick = function(p)
    local src = sourceByLicense(p.license)
    if not src then return true, 'player offline' end
    TriggerEvent(p.kind == 'ban' and 'helm:playerBanned' or 'helm:playerKicked', src, p.detail or p.reason, nil, false)
    return HelmRemove(src, p)
end

local function chatRunning()
    return GetResourceState('chat') == 'started' and ((Config.Notices or {}).AlsoChat ~= false)
end

local pendingWarnings = {}
AddEventHandler('playerDropped', function() pendingWarnings[source] = nil end)

function HelmWarn(src, reason, by)
    pendingWarnings[src] = (pendingWarnings[src] or 0) + 1
    TriggerClientEvent('helm:client:warn', src, reason or '', by)
    if chatRunning() then
        TriggerClientEvent('chat:addMessage', src, { args = { 'STAFF WARNING', reason or '' } })
    end
end

handlers.warn = function(p)
    local src = sourceByLicense(p.license)
    if not src then return true, 'player offline' end
    HelmWarn(src, p.reason, p.by)
    TriggerEvent('helm:playerWarned', src, p.reason, nil, false)
    return true
end

handlers.announce = function(p)
    TriggerClientEvent('helm:client:announce', -1, p.message or '', p.by)
    if chatRunning() then
        TriggerClientEvent('chat:addMessage', -1, { args = { 'ANNOUNCEMENT', p.message or '' } })
    end
    return true
end

handlers.restart = function(p)
    if not Config.ScheduledRestarts then return false, 'Config.ScheduledRestarts is off in config.lua' end
    if tonumber(p.at) and os.time() - tonumber(p.at) > 300 then return false, 'restart was more than 5 minutes old' end
    local msg = (p.message and p.message ~= '') and p.message or 'Server restarting. Back in a few minutes.'
    for _, id in ipairs(GetPlayers()) do DropPlayer(id, msg) end
    print('^3[helm]^7 Scheduled restart: quitting in 3 seconds.')
    SetTimeout(3000, function() ExecuteCommand('quit') end)
    return true
end

RegisterNetEvent('helm:server:warnAck', function(count)
    local src = source
    local pending = pendingWarnings[src]
    if not pending or pending < 1 then return end
    local n = math.max(1, math.min(tonumber(count) or 1, pending))
    pendingWarnings[src] = pending - n
    pcall(function()
        exports[GetCurrentResourceName()]:Log(src, 'custom', 'warning_ack',
            n == 1 and 'Acknowledged a staff warning' or ('Acknowledged %d staff warnings'):format(n))
    end)
end)

handlers.revive = function(p)
    local src = sourceByLicense(p.license)
    if not src then return false, 'player offline' end
    Bridge.Revive(src, p.by)
    HelmTellPlayer(src, 'revive', '{who} revived you.', p.by)
    return true
end

local frozen = {}
local lastPosition = {}

function HelmRememberPosition(src)
    local ped = GetPlayerPed(src)
    if ped ~= 0 then lastPosition[src] = GetEntityCoords(ped) end
    if HelmAntiCheatGrace then HelmAntiCheatGrace(src) end
end

function HelmIsFrozen(src) return frozen[src] == true end

function HelmFreeze(src, on, by)
    frozen[src] = on and true or nil
    TriggerClientEvent('helm:client:freeze', src, on == true, by)
end

function HelmHeal(src, by)
    TriggerClientEvent('helm:client:heal', src)
    HelmTellPlayer(src, 'heal', '{who} restored your health and armour.', by)
end

function HelmSendBack(src, by)
    local c = lastPosition[src]
    if not c then return false, 'staff have not moved this player, so there is nowhere to send them back to' end
    lastPosition[src] = nil
    if HelmAntiCheatGrace then HelmAntiCheatGrace(src) end
    TriggerClientEvent('helm:client:teleport', src, c.x, c.y, c.z)
    HelmTellPlayer(src, 'sendback', '{who} sent you back to where you were.', by)
    return true
end

function HelmMessage(src, text, by)
    TriggerClientEvent('helm:client:staffNotice', src, ('Message from %s'):format(by or 'staff'), text, 20)
    if chatRunning() then
        TriggerClientEvent('chat:addMessage', src, { args = { ('STAFF (%s)'):format(by or 'Staff'), text } })
    end
end

AddEventHandler('playerDropped', function()
    frozen[source] = nil
    lastPosition[source] = nil
end)

handlers.teleport = function(p)
    local src = sourceByLicense(p.license)
    if not src then return false, 'player offline' end
    HelmRememberPosition(src)
    TriggerClientEvent('helm:client:teleport', src, p.x, p.y, p.z)
    HelmTellPlayer(src, 'teleport', '{who} teleported you.', p.by)
    return true
end

local function occupied(veh)
    for seat = -1, 6 do
        if GetPedInVehicleSeat(veh, seat) ~= 0 then return true end
    end
    return false
end

local spawnedBy = {}
AddEventHandler('entityCreated', function(e)
    if not DoesEntityExist(e) or GetEntityPopulationType(e) ~= 7 then return end
    local owner = NetworkGetEntityOwner(e)
    if owner and owner > 0 then spawnedBy[e] = owner end
end)
AddEventHandler('entityRemoved', function(e) spawnedBy[e] = nil end)
AddEventHandler('playerDropped', function()
    local src = source
    for e, o in pairs(spawnedBy) do if o == src then spawnedBy[e] = nil end end
end)

local function within(entity, center, radius)
    return #(GetEntityCoords(entity) - center) <= radius
end

function HelmCleanupVehicles(center, radius)
    local n = 0
    for _, veh in ipairs(GetAllVehicles()) do
        if within(veh, center, radius) and not occupied(veh) and GetEntityAttachedTo(veh) == 0 then DeleteEntity(veh); n = n + 1 end
    end
    return n
end

function HelmCleanupProps(center, radius)
    local n = 0
    for _, obj in ipairs(GetAllObjects()) do
        if GetEntityPopulationType(obj) == 7 and within(obj, center, radius) then DeleteEntity(obj); n = n + 1 end
    end
    return n
end

function HelmCleanupWorld(kind)
    local n = 0
    if kind == 'vehicles' then
        for _, veh in ipairs(GetAllVehicles()) do
            if not occupied(veh) and GetEntityAttachedTo(veh) == 0 then DeleteEntity(veh); n = n + 1 end
        end
    elseif kind == 'peds' then
        for _, ped in ipairs(GetAllPeds()) do
            if not IsPedAPlayer(ped) and GetEntityPopulationType(ped) == 7 then DeleteEntity(ped); n = n + 1 end
        end
    elseif kind == 'objects' then
        for _, obj in ipairs(GetAllObjects()) do
            if GetEntityPopulationType(obj) == 7 then DeleteEntity(obj); n = n + 1 end
        end
    end
    return n
end

function HelmReviveNearby(center, radius, by)
    local n = 0
    for _, s in ipairs(GetPlayers()) do
        local id = tonumber(s)
        local ped = GetPlayerPed(id)
        if ped ~= 0 and within(ped, center, radius) and Bridge.IsDown(id) then
            Bridge.Revive(id, by)
            HelmTellPlayer(id, 'revive', '{who} revived you.', by)
            n = n + 1
        end
    end
    return n
end

function HelmCleanupSpawnsOf(src)
    local n = 0
    for e, o in pairs(spawnedBy) do
        if o == src and DoesEntityExist(e) then
            local skip = (GetEntityType(e) == 1 and IsPedAPlayer(e))
                or (GetEntityType(e) == 2 and occupied(e))
            if not skip then DeleteEntity(e); n = n + 1 end
        end
        spawnedBy[e] = nil
    end
    return n
end

handlers.world_cleanup = function(p)
    if p.kind ~= 'vehicles' and p.kind ~= 'peds' and p.kind ~= 'objects' then return false, 'bad request' end
    return true, ('deleted %d %s'):format(HelmCleanupWorld(p.kind), p.kind)
end

handlers.cleanup_spawns = function(p)
    local src = sourceByLicense(p.license)
    if not src then return false, 'player offline' end
    local n = HelmCleanupSpawnsOf(src)
    return true, ('deleted %d entities'):format(n)
end

handlers.freeze = function(p)
    local src = sourceByLicense(p.license)
    if not src then return false, 'player offline' end
    HelmFreeze(src, p.frozen == true, p.by)
    return true
end

handlers.heal = function(p)
    local src = sourceByLicense(p.license)
    if not src then return false, 'player offline' end
    HelmHeal(src, p.by)
    return true
end

handlers.send_back = function(p)
    local src = sourceByLicense(p.license)
    if not src then return false, 'player offline' end
    return HelmSendBack(src, p.by)
end

handlers.message = function(p)
    local src = sourceByLicense(p.license)
    if not src then return false, 'player offline' end
    if type(p.text) ~= 'string' or p.text == '' then return false, 'empty message' end
    HelmMessage(src, p.text:sub(1, 300), p.by)
    return true
end

handlers.give_item = function(p)
    local src = sourceByLicense(p.license)
    if not src then return false, 'player offline' end
    if not Bridge.GiveItem(src, p.item, p.amount) then return false, 'item could not be added' end
    HelmTellPlayer(src, 'give_item', ('{who} gave you %dx %s.'):format(tonumber(p.amount) or 1, tostring(p.item)), p.by)
    return true
end

handlers.set_job = function(p)
    local src = sourceByLicense(p.license)
    if not src then return false, 'player offline' end
    local ok, err = Bridge.SetJob(src, p.job, p.grade or 0)
    if ok then HelmTellPlayer(src, 'set_job', ('{who} set your job to %s (grade %d).'):format(tostring(p.job), tonumber(p.grade) or 0), p.by) end
    return ok, err
end

handlers.remove_item = function(p)
    local src = sourceByLicense(p.license)
    if not src then return false, 'player offline' end
    if not Bridge.RemoveItem(src, p.item, p.amount) then return false, 'item could not be removed' end
    HelmTellPlayer(src, 'remove_item', ('{who} removed %dx %s from your inventory.'):format(tonumber(p.amount) or 1, tostring(p.item)), p.by)
    return true
end

handlers.clear_inventory = function(p)
    local src = sourceByLicense(p.license)
    if not src then return false, 'player offline' end
    if not Bridge.ClearInventory(src) then return false, 'inventory could not be cleared' end
    HelmTellPlayer(src, 'clear_inventory', '{who} cleared your inventory.', p.by)
    return true
end

handlers.set_money = function(p)
    local src = sourceByLicense(p.license)
    if not src then return false, 'player offline' end
    local ok, err = Bridge.SetMoney(src, p.account, p.amount)
    if ok then HelmTellPlayer(src, 'set_money', ('{who} set your %s to %s%d.'):format(tostring(p.account), Config.Currency or '£', tonumber(p.amount) or 0), p.by) end
    return ok, err
end
handlers.report_reply = function(p)
    local src = sourceByLicense(p.license)
    if not src then return true, 'player offline' end
    local title = ('Report %s'):format(p.ref or '')
    TriggerClientEvent('helm:client:staffNotice', src, title, ('%s: %s'):format(p.by or 'Staff', p.text or ''))
    if chatRunning() then
        TriggerClientEvent('chat:addMessage', src, { args = { ('STAFF (%s)'):format(p.by or 'Staff'), p.text or '' } })
    end
    return true
end

local pendingShots = {}
local shotConfig = Config.Screenshots or {}

handlers.screenshot = function(p)
    if shotConfig.Enabled == false then return false, 'screenshots are turned off in config.lua' end
    local src = sourceByLicense(p.license)
    if not src then return false, 'player offline' end
    if type(p.requestId) ~= 'string' then return false, 'bad request' end
    pendingShots[p.requestId] = { src = src, license = p.license, at = GetGameTimer() }
    HelmTellPlayer(src, 'screenshot', '{who} took a screenshot of your screen.', p.by)
    TriggerClientEvent('helm:client:screenshot', src, p.requestId, {
        maxWidth = tonumber(shotConfig.MaxWidth) or 1280,
        quality = tonumber(shotConfig.Quality) or 0.75,
    })
    return true
end

function HelmRequestScreenshot(src, requestId)
    if shotConfig.Enabled == false or type(requestId) ~= 'string' then return false end
    pendingShots[requestId] = { src = src, license = licenseFor(src), at = GetGameTimer() }
    TriggerClientEvent('helm:client:screenshot', src, requestId, {
        maxWidth = tonumber(shotConfig.MaxWidth) or 1280,
        quality = tonumber(shotConfig.Quality) or 0.75,
    })
    return true
end

function HelmRequestClip(src, clipId, token, seconds)
    if type(clipId) ~= 'string' or type(token) ~= 'string' or not token:match('^%x+$') then return false end
    TriggerClientEvent('helm:client:clip', src, {
        id = clipId, token = token, url = (Config.PanelUrl:gsub('/+$', '')), seconds = tonumber(seconds) or 30,
    })
    return true
end

handlers.clip = function(p)
    local src = sourceByLicense(p.license)
    if not src then return false, 'player offline' end
    if not HelmRequestClip(src, p.clipId, p.token, p.seconds) then return false, 'bad request' end
    HelmTellPlayer(src, 'screenshot', '{who} saved a clip of your screen.', p.by)
    return true
end

RegisterNetEvent('helm:server:screenshot', function(requestId, image, err)
    local src = source
    local pending = type(requestId) == 'string' and pendingShots[requestId]
    if not pending or pending.src ~= src or licenseFor(src) ~= pending.license then return end
    pendingShots[requestId] = nil
    if GetGameTimer() - pending.at > 60000 then return end
    local body = { requestId = requestId }
    if type(image) == 'string' and #image <= 5600000 then body.image = image end
    if type(err) == 'string' then body.error = err:sub(1, 200) end
    if not body.image and not body.error then body.error = 'The picture was too large' end
    local res = api('POST', '/api/game/screenshot', body)
    if res.status ~= 200 then debug('screenshot upload failed', res.status, res.data and res.data.error) end
end)

local liveViews = {}

handlers.live_view = function(p)
    if shotConfig.Enabled == false then return false, 'screenshots are turned off in config.lua' end
    local src = sourceByLicense(p.license)
    if not src then return false, 'player offline' end
    local seconds = tonumber(p.seconds) or 0
    if seconds <= 0 then
        if liveViews[src] and (p.streamId == nil or p.streamId == '' or liveViews[src].id == p.streamId) then liveViews[src] = nil end
        return true
    end
    if type(p.streamId) ~= 'string' or not p.streamId:match('^live_%w+$') then return false, 'bad request' end
    local current = liveViews[src]
    local token = type(p.token) == 'string' and p.token:match('^%x+$') and p.token or nil
    if current and current.id == p.streamId then
        current.untilAt = GetGameTimer() + math.min(seconds, 60) * 1000
        current.token = token or current.token
        return true
    end
    local mine = { id = p.streamId, untilAt = GetGameTimer() + math.min(seconds, 60) * 1000, token = token }
    liveViews[src] = mine
    HelmTellPlayer(src, 'live_view', '{who} is watching your screen.', p.by)
    CreateThread(function()
        while liveViews[src] == mine and GetGameTimer() < mine.untilAt and GetPlayerName(src) do
            local opts = { maxWidth = 960, quality = 0.5 }
            if mine.token then
                opts.url, opts.token = (Config.PanelUrl:gsub('/+$', '')), mine.token
            else
                pendingShots[mine.id] = { src = src, license = p.license, at = GetGameTimer() }
            end
            TriggerClientEvent('helm:client:screenshot', src, mine.id, opts)
            Wait(2000)
        end
        if liveViews[src] == mine then liveViews[src] = nil end
    end)
    return true
end

local liveVideos = {}

handlers.live_video = function(p)
    if shotConfig.Enabled == false then return false, 'screenshots are turned off in config.lua' end
    local src = sourceByLicense(p.license)
    if not src then return false, 'player offline' end
    local seconds = tonumber(p.seconds) or 0
    local current = liveVideos[src]
    if seconds <= 0 then
        if current and (p.streamId == nil or p.streamId == '' or current.id == p.streamId) then
            liveVideos[src] = nil
            TriggerClientEvent('helm:client:liveVideo', src, false)
        end
        return true
    end
    if type(p.streamId) ~= 'string' or not p.streamId:match('^live_%w+$') then return false, 'bad request' end
    local untilAt = GetGameTimer() + math.min(seconds, 60) * 1000
    if not p.token then
        if not current or current.id ~= p.streamId then return false, 'not streaming' end
        current.untilAt = untilAt
        return true
    end
    if type(p.token) ~= 'string' or not p.token:match('^%x+$') then return false, 'bad request' end
    local mine = { id = p.streamId, untilAt = untilAt }
    liveVideos[src] = mine
    if not current then HelmTellPlayer(src, 'live_view', '{who} is watching your screen.', p.by) end
    TriggerClientEvent('helm:client:liveVideo', src, {
        id = p.streamId, token = p.token, url = (Config.PanelUrl:gsub('/+$', '')), iceServers = p.iceServers,
    })
    CreateThread(function()
        while liveVideos[src] == mine and GetGameTimer() < mine.untilAt and GetPlayerName(src) do Wait(1000) end
        if liveVideos[src] == mine then
            liveVideos[src] = nil
            TriggerClientEvent('helm:client:liveVideo', src, false)
        end
    end)
    return true
end

AddEventHandler('playerDropped', function()
    local src = source
    liveViews[src] = nil
    liveVideos[src] = nil
    for id, p in pairs(pendingShots) do
        if p.src == src then pendingShots[id] = nil end
    end
end)

handlers.spectate = function(p)
    local staffSrc = sourceByLicense(p.staffLicense)
    if not staffSrc then return false, 'you are not in game on this server' end
    local target = sourceByLicense(p.license)
    if not target then return false, 'player offline' end
    if staffSrc == target then return false, 'you cannot spectate yourself' end
    HelmStartSpectate(staffSrc, target)
    HelmTellPlayer(target, 'spectate', '{who} is spectating you.', p.by)
    return true
end

handlers.give_vehicle = function(p)
    if type(p.model) ~= 'string' or not p.model:match('^[%w_]+$') then return false, 'invalid model' end
    if type(p.citizenId) ~= 'string' or p.citizenId == '' then return false, 'missing character' end
    local ok, err = Bridge.GiveVehicle({
        license = p.license,
        citizenId = p.citizenId,
        model = p.model,
        plate = p.plate,
        garage = p.garage or Config.DefaultGarage or 'pillboxgarage',
    })
    if not ok then return false, err or 'vehicle could not be added' end
    local src = p.license and sourceByLicense(p.license)
    if src then
        TriggerClientEvent('chat:addMessage', src, { args = { 'VEHICLE', ('You received a %s (plate %s). Check your garage.'):format(p.model, p.plate or '?') } })
        HelmTellPlayer(src, 'give_vehicle', ('{who} gave you a %s (plate %s). Check your garage.'):format(p.model, p.plate or '?'), p.by)
    end
    return true, p.plate
end

CreateThread(function()
    while true do
        local res = api('GET', '/api/game/commands')
        if res.status == 200 and res.data and res.data.commands then
            for _, cmd in ipairs(res.data.commands) do
                local handler = handlers[cmd.type]
                local ok, result = false, 'unknown command'
                if handler then
                    local success, a, b = pcall(handler, cmd.payload or {})
                    if success then ok, result = a, b else ok, result = false, tostring(a) end
                end
                api('POST', '/api/game/commands/' .. cmd.id, { ok = ok, result = result })
            end
        end
        Wait(Config.CommandPollSeconds * 1000)
    end
end)

local SYNC_CHARACTERS, SYNC_VEHICLES = 50, 500
local lastSyncWarning = -600000

CreateThread(function()
    Wait(15000)
    while true do
        local characters = {}
        for _, s in ipairs(GetPlayers()) do
            local src = tonumber(s)
            local c = Bridge.Character(src)
            local license = licenseFor(src)
            if c and license and type(c.citizenid) == 'string' and #c.citizenid <= 80 then
                local inventory = {}
                for _, item in ipairs(Bridge.Inventory(src)) do
                    local amount = tonumber(item.amount)
                    if #inventory < 300 and type(item.name) == 'string' and #item.name <= 80 and amount then
                        inventory[#inventory + 1] = { name = item.name, amount = math.floor(amount) }
                    end
                end
                characters[#characters + 1] = {
                    license = license,
                    citizenId = c.citizenid,
                    firstName = HelmTrim(c.firstname, 60),
                    lastName = HelmTrim(c.lastname, 60),
                    job = HelmTrim(c.job, 60),
                    cash = c.cash,
                    bank = c.bank,
                    inventory = inventory,
                }
            end
        end

        for _, group in ipairs(HelmSlices(characters, SYNC_CHARACTERS)) do
            local citizenIds = {}
            for _, c in ipairs(group) do citizenIds[#citizenIds + 1] = c.citizenId end
            local banking = Bridge.Banking(citizenIds)
            for _, c in ipairs(group) do c.banking = banking[c.citizenId] end

            local owned = {}
            for _, v in ipairs(Bridge.OwnedVehicles(citizenIds)) do
                if type(v.plate) == 'string' and #v.plate <= 20 then
                    owned[#owned + 1] = {
                        citizenId = v.citizenId, plate = v.plate, model = HelmTrim(tostring(v.model or 'unknown'), 80),
                        garage = v.garage ~= nil and HelmTrim(tostring(v.garage), 80) or nil,
                        state = math.floor(tonumber(v.state) or 1),
                    }
                end
            end
            local vehicles = HelmSlices(owned, SYNC_VEHICLES)
            local res = api('POST', '/api/game/sync', { characters = group, vehicles = vehicles[1] })
            for i = 2, #vehicles do
                if res.status ~= 200 then break end
                res = api('POST', '/api/game/sync', { vehicles = vehicles[i] })
            end
            if res.status ~= 200 then
                if GetGameTimer() - lastSyncWarning > 600000 then
                    lastSyncWarning = GetGameTimer()
                    print(('^3[helm]^7 characters and vehicles could not be sent to the panel (status %s)'):format(tostring(res.status)))
                end
                break
            end
        end
        Wait(Config.SyncSeconds * 1000)
    end
end)

local lastLink = {}
RegisterCommand('helmlink', function(src, args)
    if src == 0 then print('[helm] /helmlink is for players in game.') return end
    local now = GetGameTimer()
    if lastLink[src] and now - lastLink[src] < 3000 then return end
    lastLink[src] = now

    local function say(msg) TriggerClientEvent('chat:addMessage', src, { args = { 'HELM', msg } }) end
    local code = tostring(args[1] or '')
    local license = licenseFor(src)
    if code == '' or not license then say('Usage: /helmlink CODE (get a code on the panel Account page)') return end

    local res = api('POST', '/api/game/link', { code = code, license = license })
    if res.status == 200 and res.data and res.data.ok then
        say(('Linked to staff account %s. The staff menu now recognises this game account.'):format(res.data.name or ''))
    else
        say('Link failed: ' .. ((res.data and res.data.error) or ('panel returned ' .. tostring(res.status))))
    end
end, false)
AddEventHandler('playerDropped', function() lastLink[source] = nil end)

local spectating = {}

function HelmStartSpectate(staffSrc, target)
    local ped = GetPlayerPed(target)
    local c = ped ~= 0 and GetEntityCoords(ped) or nil
    spectating[staffSrc] = target
    TriggerClientEvent('helm:client:spectate', staffSrc, target, c and { x = c.x, y = c.y, z = c.z } or nil, GetPlayerName(target))
end

RegisterNetEvent('helm:server:spectateWhere', function()
    local src = source
    local target = spectating[src]
    if not target or not GetPlayerName(target) then
        spectating[src] = nil
        TriggerClientEvent('helm:client:spectateEnd', src, 'The player left')
        return
    end
    local c = GetEntityCoords(GetPlayerPed(target))
    TriggerClientEvent('helm:client:spectateWhere', src, { x = c.x, y = c.y, z = c.z })
end)

RegisterNetEvent('helm:server:spectateStopped', function() spectating[source] = nil end)

AddEventHandler('playerDropped', function()
    local src = source
    spectating[src] = nil
    for staff, target in pairs(spectating) do
        if target == src then
            spectating[staff] = nil
            TriggerClientEvent('helm:client:spectateEnd', staff, 'The player left')
        end
    end
end)

local lastReport = {}
RegisterCommand(Config.ReportCommand or 'report', function(src, args)
    if src == 0 then print('[helm] /report is for players in game.') return end
    local function say(msg)
        TriggerClientEvent('helm:client:staffNotice', src, 'Report', msg)
        if GetResourceState('chat') == 'started' then TriggerClientEvent('chat:addMessage', src, { args = { 'REPORT', msg } }) end
    end

    local now = GetGameTimer()
    if lastReport[src] and now - lastReport[src] < 30000 then
        say('Please wait a little before sending another report.')
        return
    end

    local target
    local first = tonumber(args[1])
    if first and GetPlayerName(first) and #args > 1 then
        target = first
        table.remove(args, 1)
    end
    local message = table.concat(args, ' ')
    if #message < 3 then
        say(('Usage: /%s [player id] what happened'):format(Config.ReportCommand or 'report'))
        return
    end
    lastReport[src] = now

    local ped = GetPlayerPed(src)
    local pos = GetEntityCoords(ped)
    local nearby = {}
    for _, s in ipairs(GetPlayers()) do
        local other = tonumber(s)
        if other ~= src then
            local d = #(GetEntityCoords(GetPlayerPed(other)) - pos)
            if d <= 50.0 and #nearby < 20 then
                nearby[#nearby + 1] = { id = other, name = nameOf(other), distance = math.floor(d * 10) / 10 }
            end
        end
    end
    table.sort(nearby, function(a, b) return a.distance < b.distance end)

    local res = api('POST', '/api/game/reports', {
        license = licenseFor(src),
        name = nameOf(src),
        src = src,
        message = HelmTrim(message, 500),
        target = target and { src = target, license = licenseFor(target), name = nameOf(target) } or nil,
        position = { x = math.floor(pos.x), y = math.floor(pos.y), z = math.floor(pos.z) },
        nearby = nearby,
    })
    if res.status == 200 and res.data and res.data.ok then
        say(('Report %s sent. Staff have been notified.'):format(res.data.ref or ''))
        notifyStaff(res.data.notify, 'New report', res.data.staffNotice)
    else
        lastReport[src] = nil
        say('Your report could not be sent: ' .. ((res.data and res.data.error) or 'the panel did not answer') .. '.')
    end
end, false)
AddEventHandler('playerDropped', function() lastReport[source] = nil end)
