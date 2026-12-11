
local cfg = Config.Logging or {}
if cfg.Enabled == false then return end

local queue = {}
local MAX_QUEUE = 2000
local BATCH = 200
local dropped = 0

local CATEGORIES = {}
for _, c in ipairs({ 'connection', 'chat', 'command', 'death', 'vehicle', 'explosion', 'economy', 'inventory', 'job', 'character', 'anticheat', 'combat', 'custom' }) do
    CATEGORIES[c] = true
end

local function characterName(src)
    local c = Bridge.Brief(src)
    return c and c.name or nil
end

local function coords(src)
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return nil end
    local c = GetEntityCoords(ped)
    return { x = math.floor(c.x), y = math.floor(c.y), z = math.floor(c.z) }
end

local function playerLabel(src)
    local name = GetPlayerName(src) or 'unknown'
    local char = characterName(src)
    if char and char ~= ' ' then return ('[%d] %s (%s)'):format(src, char, name) end
    return ('[%d] %s'):format(src, name)
end

local function log(src, category, type_, message, data)
    message = HelmTrim(tostring(message), 400)
    type_ = HelmTrim(tostring(type_), 40)
    if message == '' or type_ == '' then return end
    if #queue >= MAX_QUEUE then
        dropped = dropped + 1
        return
    end
    src = tonumber(src)
    local e = {
        category = CATEGORIES[category] and category or 'custom',
        type = type_,
        message = message,
        -- The panel only takes a keyed table here; a list or an empty table would sink the whole batch.
        data = type(data) == 'table' and #data == 0 and next(data) ~= nil and data or nil,
        t = os.time(),
    }
    if src and src > 0 then
        e.license = HelmLicense and HelmLicense(src) or nil
        e.playerName = HelmTrim(GetPlayerName(src), 64)
        e.src = src <= 65535 and src or nil
        e.character = HelmTrim(characterName(src), 80)
        if e.data == nil then
            local c = coords(src)
            if c then e.data = { pos = c } end
        end
    end
    queue[#queue + 1] = e
end

exports('Log', function(src, category, type_, message, data)
    log(src, category or 'custom', type_ or 'event', message or '', data)
end)

CreateThread(function()
    while true do
        Wait((cfg.FlushSeconds or 5) * 1000)
        if dropped > 0 then
            print(('^3[helm]^7 activity log: %d events were not recorded because the queue to the panel was full'):format(dropped))
            dropped = 0
        end
        while #queue > 0 do
            local n = math.min(#queue, BATCH)
            local batch = table.move(queue, 1, n, 1, {})
            queue = table.move(queue, n + 1, #queue, 1, {})
            local now = os.time()
            local payload = {}
            for _, e in ipairs(batch) do
                payload[#payload + 1] = {
                    category = e.category, type = e.type, message = e.message, data = e.data,
                    license = e.license, playerName = e.playerName, character = e.character, src = e.src,
                    ago = math.min(3600, math.max(0, now - e.t)),
                }
            end
            local res = HelmApi('POST', '/api/game/events', { events = payload })
            if res.status == 0 or res.status >= 500 or res.status == 429 then
                for i = #batch, 1, -1 do
                    if #queue < MAX_QUEUE then table.insert(queue, 1, batch[i]) end
                end
                Wait(15000)
                break
            end
        end
    end
end)

if cfg.Connections ~= false then
    AddEventHandler('playerJoining', function()
        local src = source
        log(src, 'connection', 'join', ('[%d] %s joined the server'):format(src, GetPlayerName(src) or 'unknown'))
    end)
    AddEventHandler('playerDropped', function(reason)
        local src = source
        log(src, 'connection', 'leave', ('%s left: %s'):format(playerLabel(src), reason or 'unknown'))
    end)
end

if cfg.Chat ~= false or cfg.Commands ~= false then
    local redact = {}
    for _, c in ipairs(cfg.RedactCommands or {}) do redact[c:lower()] = true end

    local function logCommand(src, text)
        local name, args = text:match('^/?(%S+)%s*(.*)$')
        if not name then return end
        if args ~= '' and (redact[name:lower()] or cfg.CommandArguments == false) then args = '[hidden]' end
        log(src, 'command', name:lower(), ('%s: /%s %s'):format(playerLabel(src), name, args))
    end

    local chatHooked = false
    local chatRes = cfg.ChatResource or 'chat'
    for i = 0, GetNumResourceMetadata(chatRes, 'client_script') - 1 do
        if (GetResourceMetadata(chatRes, 'client_script', i) or ''):find('commands.lua', 1, true) then chatHooked = true end
    end
    if cfg.Commands ~= false and not chatHooked then
        print(("^3[helm]^7 commands typed in chat (/me etc.) are not logged: add  client_script '@%s/commands.lua'  to %s's fxmanifest.lua"):format(GetCurrentResourceName(), chatRes))
    end

    if cfg.Commands ~= false then
        local sent = {}
        RegisterNetEvent('helm:log:command', function(text)
            local src = source
            if type(text) ~= 'string' or text == '' then return end
            local now = os.time()
            local s = sent[src]
            if not s or now - s.at >= 60 then s = { at = now, n = 0 }; sent[src] = s end
            s.n = s.n + 1
            if s.n > 40 then return end
            logCommand(src, text:sub(1, 400))
        end)
        AddEventHandler('playerDropped', function() sent[source] = nil end)
    end

    AddEventHandler('chatMessage', function(src, _, message)
        if type(message) ~= 'string' or message == '' then return end
        if message:sub(1, 1) == '/' then
            -- Unknown commands land here too; with the chat hook they are already logged.
            if cfg.Commands == false or chatHooked then return end
            logCommand(src, message)
        elseif cfg.Chat ~= false then
            log(src, 'chat', 'message', message)
        end
    end)
end

local lastSeen = {}
local function throttled(src, key, ms)
    local k = key .. ':' .. tostring(src)
    local now = GetGameTimer()
    if lastSeen[k] and now - lastSeen[k] < ms then return true end
    lastSeen[k] = now
    return false
end
AddEventHandler('playerDropped', function()
    local suffix = ':' .. tostring(source)
    for k in pairs(lastSeen) do
        if k:sub(-#suffix) == suffix then lastSeen[k] = nil end
    end
end)

if cfg.Deaths ~= false then
    RegisterNetEvent('baseevents:onPlayerDied', function(_, pos)
        local src = source
        if throttled(src, 'died', 1000) then return end
        log(src, 'death', 'died', ('%s died'):format(playerLabel(src)))
    end)

    RegisterNetEvent('baseevents:onPlayerKilled', function(killerId, data)
        local src = source
        if throttled(src, 'killed', 1000) then return end
        data = type(data) == 'table' and data or {}
        local killer = tonumber(killerId)
        if killer and (killer <= 0 or killer == src or not GetPlayerName(killer)) then killer = nil end
        local who = killer and playerLabel(killer) or 'something else'
        log(src, 'death', 'killed', ('%s was killed by %s'):format(playerLabel(src), who), {
            killerLicense = killer and HelmLicense(killer) or nil,
            weapon = data.weaponhash,
            inVehicle = data.killerinveh,
        })
    end)
end

if cfg.Vehicles ~= false then
    RegisterNetEvent('baseevents:enteredVehicle', function(_, seat, display)
        local src = source
        if throttled(src, 'enter', 1000) then return end
        display = tostring(display):sub(1, 40)
        log(src, 'vehicle', 'enter', ('%s got into %s (seat %s)'):format(playerLabel(src), tostring(display), tostring(seat)))
    end)
    RegisterNetEvent('baseevents:leftVehicle', function(_, _, display)
        local src = source
        if throttled(src, 'leave', 1000) then return end
        display = tostring(display):sub(1, 40)
        log(src, 'vehicle', 'leave', ('%s left %s'):format(playerLabel(src), tostring(display)))
    end)
end

if cfg.Explosions ~= false then
    local lastExplosion = {}
    AddEventHandler('explosionEvent', function(sender, ev)
        local now = GetGameTimer()
        if lastExplosion[sender] and now - lastExplosion[sender] < 3000 then return end
        lastExplosion[sender] = now
        log(sender, 'explosion', 'explosion', ('%s caused an explosion (type %s)'):format(playerLabel(sender), tostring(ev.explosionType)), {
            explosionType = ev.explosionType,
            pos = { x = math.floor(ev.posX or 0), y = math.floor(ev.posY or 0), z = math.floor(ev.posZ or 0) },
        })
    end)
    AddEventHandler('playerDropped', function() lastExplosion[source] = nil end)
end

if cfg.Combat ~= false then
    local WEAPONS = {
        'WEAPON_UNARMED', 'WEAPON_KNIFE', 'WEAPON_NIGHTSTICK', 'WEAPON_HAMMER', 'WEAPON_BAT', 'WEAPON_GOLFCLUB', 'WEAPON_CROWBAR',
        'WEAPON_BOTTLE', 'WEAPON_DAGGER', 'WEAPON_HATCHET', 'WEAPON_KNUCKLE', 'WEAPON_MACHETE', 'WEAPON_SWITCHBLADE',
        'WEAPON_WRENCH', 'WEAPON_BATTLEAXE', 'WEAPON_POOLCUE', 'WEAPON_STONE_HATCHET', 'WEAPON_FLASHLIGHT',
        'WEAPON_PISTOL', 'WEAPON_PISTOL_MK2', 'WEAPON_COMBATPISTOL', 'WEAPON_APPISTOL', 'WEAPON_STUNGUN', 'WEAPON_PISTOL50',
        'WEAPON_SNSPISTOL', 'WEAPON_SNSPISTOL_MK2', 'WEAPON_HEAVYPISTOL', 'WEAPON_VINTAGEPISTOL', 'WEAPON_FLAREGUN',
        'WEAPON_MARKSMANPISTOL', 'WEAPON_REVOLVER', 'WEAPON_REVOLVER_MK2', 'WEAPON_DOUBLEACTION', 'WEAPON_CERAMICPISTOL',
        'WEAPON_NAVYREVOLVER', 'WEAPON_GADGETPISTOL', 'WEAPON_MICROSMG', 'WEAPON_SMG', 'WEAPON_SMG_MK2', 'WEAPON_ASSAULTSMG',
        'WEAPON_COMBATPDW', 'WEAPON_MACHINEPISTOL', 'WEAPON_MINISMG', 'WEAPON_PUMPSHOTGUN', 'WEAPON_PUMPSHOTGUN_MK2',
        'WEAPON_SAWNOFFSHOTGUN', 'WEAPON_ASSAULTSHOTGUN', 'WEAPON_BULLPUPSHOTGUN', 'WEAPON_MUSKET', 'WEAPON_HEAVYSHOTGUN',
        'WEAPON_DBSHOTGUN', 'WEAPON_AUTOSHOTGUN', 'WEAPON_COMBATSHOTGUN', 'WEAPON_ASSAULTRIFLE', 'WEAPON_ASSAULTRIFLE_MK2',
        'WEAPON_CARBINERIFLE', 'WEAPON_CARBINERIFLE_MK2', 'WEAPON_ADVANCEDRIFLE', 'WEAPON_SPECIALCARBINE',
        'WEAPON_SPECIALCARBINE_MK2', 'WEAPON_BULLPUPRIFLE', 'WEAPON_BULLPUPRIFLE_MK2', 'WEAPON_COMPACTRIFLE',
        'WEAPON_MILITARYRIFLE', 'WEAPON_HEAVYRIFLE', 'WEAPON_TACTICALRIFLE', 'WEAPON_MG', 'WEAPON_COMBATMG',
        'WEAPON_COMBATMG_MK2', 'WEAPON_GUSENBERG', 'WEAPON_SNIPERRIFLE', 'WEAPON_HEAVYSNIPER', 'WEAPON_HEAVYSNIPER_MK2',
        'WEAPON_MARKSMANRIFLE', 'WEAPON_MARKSMANRIFLE_MK2', 'WEAPON_PRECISIONRIFLE', 'WEAPON_RPG', 'WEAPON_GRENADELAUNCHER',
        'WEAPON_MINIGUN', 'WEAPON_FIREWORK', 'WEAPON_RAILGUN', 'WEAPON_HOMINGLAUNCHER', 'WEAPON_COMPACTLAUNCHER',
        'WEAPON_GRENADE', 'WEAPON_BZGAS', 'WEAPON_MOLOTOV', 'WEAPON_STICKYBOMB', 'WEAPON_PROXMINE', 'WEAPON_PIPEBOMB',
        'WEAPON_SMOKEGRENADE', 'WEAPON_PETROLCAN', 'WEAPON_FIREEXTINGUISHER',
        'WEAPON_RUN_OVER_BY_CAR', 'WEAPON_RAMMED_BY_CAR', 'WEAPON_FALL', 'WEAPON_DROWNING', 'WEAPON_EXPLOSION', 'WEAPON_FIRE',
    }
    local NAMES = {}
    for _, w in ipairs(WEAPONS) do NAMES[GetHashKey(w) % 4294967296] = w:gsub('^WEAPON_', ''):lower() end
    local lastHit = {}

    AddEventHandler('weaponDamageEvent', function(sender, ev)
        sender = tonumber(sender)
        if not sender or type(ev) ~= 'table' or not ev.hitGlobalId then return end
        local victimPed = NetworkGetEntityFromNetworkId(ev.hitGlobalId)
        if not victimPed or victimPed == 0 or not DoesEntityExist(victimPed) or not IsPedAPlayer(victimPed) then return end
        local victim = NetworkGetEntityOwner(victimPed)
        if not victim or victim <= 0 or victim == sender then return end

        local kill = ev.willKill == true
        local key = sender .. ':' .. victim
        local now = GetGameTimer()
        if not kill and lastHit[key] and now - lastHit[key] < 10000 then return end
        lastHit[key] = now

        local hash = (tonumber(ev.weaponType) or 0) % 4294967296
        local weapon = NAMES[hash] or ('weapon ' .. tostring(ev.weaponType))
        local a, v = GetEntityCoords(GetPlayerPed(sender)), GetEntityCoords(victimPed)
        local distance = math.floor(#(a - v) + 0.5)
        log(sender, 'combat', kill and 'kill' or 'hit',
            ('%s %s %s with %s from %d m'):format(playerLabel(sender), kill and 'killed' or 'hit', playerLabel(victim), weapon, distance), {
                victim = HelmLicense and HelmLicense(victim) or nil,
                victimName = GetPlayerName(victim),
                victimSrc = victim,
                weapon = weapon,
                damage = tonumber(ev.weaponDamage),
                distance = distance,
                pos = { x = math.floor(a.x), y = math.floor(a.y), z = math.floor(a.z) },
            })
    end)
    AddEventHandler('playerDropped', function()
        local prefix, suffix = source .. ':', ':' .. source
        for k in pairs(lastHit) do
            if k:sub(1, #prefix) == prefix or k:sub(-#suffix) == suffix then lastHit[k] = nil end
        end
    end)
end

if cfg.Economy ~= false then
    Bridge.OnMoneyChange(function(src, account, amount, kind, reason)
        log(src, 'economy', 'money_' .. tostring(kind), ('%s: %s %s%s %s (%s)'):format(
            playerLabel(src), tostring(kind), Config.Currency or '£', tostring(amount), tostring(account), tostring(reason or 'n/a')), {
            account = account, amount = amount, kind = kind, reason = reason,
        })
    end)
end

if cfg.Jobs ~= false then
    Bridge.OnJobChange(function(src, job, grade)
        log(src, 'job', 'changed', ('%s is now %s (grade %s)'):format(playerLabel(src), tostring(job), tostring(grade or '?')))
    end)
end

if cfg.Characters ~= false then
    Bridge.OnCharacterLoaded(function(src)
        log(src, 'character', 'loaded', ('[%d] %s loaded character %s'):format(src, GetPlayerName(src) or 'unknown', characterName(src) or '?'))
    end)
    Bridge.OnCharacterUnloaded(function(src)
        log(src, 'character', 'unloaded', ('%s unloaded their character'):format(playerLabel(src)))
    end)
end

if cfg.Inventory ~= false then
    Bridge.OnItemMove(function(src, item, count, fromType, toType)
        local dest = toType == 'player' and 'a player' or tostring(toType)
        local from = fromType == 'player' and 'their inventory' or tostring(fromType)
        log(src, 'inventory', 'move', ('%s moved %sx %s from %s to %s'):format(playerLabel(src), tostring(count), item, from, dest), {
            item = item, count = count, fromType = fromType, toType = toType,
        })
    end)
end
