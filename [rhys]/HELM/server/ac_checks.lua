local AC = HelmAC
local u32 = AC.u32
local INTERVAL = 3000

local lastPos, hidden, godSamples, camSamples, jumps = {}, {}, {}, {}, {}
local downUntil, esxDead = {}, {}
local beats = {}
local reports = {}
local REVIVE_GRACE = 20000

AddEventHandler('esx:onPlayerDeath', function() esxDead[source] = true end)
AddEventHandler('esx:onPlayerSpawn', function() esxDead[source] = nil end)

local CLIENT = {
    'godmode', 'invisible', 'noclip', 'speed', 'spectate', 'freecam', 'vision', 'weapon_blacklist', 'weapon_damage',
    'infinite_ammo', 'vehicle_mods', 'resource_stop', 'resource_inject', 'menu',
}
local CLIENT_SET = {}
for _, m in ipairs(CLIENT) do CLIENT_SET[m] = true end

function HelmAcClientSync(src)
    if not GetPlayerName(src) then return end
    local cfg = AC.config()
    if not AC.active() or not cfg then
        TriggerClientEvent('helm:ac:config', src, { enabled = false, replay = { enabled = false } })
        return
    end
    local modules = {}
    if not AC.bypass(src) then
        for _, m in ipairs(CLIENT) do
            if AC.on(m) and not AC.bypass(src, m) then modules[m] = (cfg.modules[m] or {}).options or {} end
        end
    end
    local l = AC.lists()
    TriggerClientEvent('helm:ac:config', src, {
        enabled = true,
        modules = modules,
        weapons = modules.weapon_blacklist and l.weaponNames or {},
        commands = modules.menu and l.commands or {},
        textures = modules.menu and l.textures or {},
        replay = { enabled = cfg.replay and cfg.replay.enabled == true, seconds = cfg.replay and cfg.replay.seconds or 30 },
    })
end

RegisterNetEvent('helm:ac:ready', function()
    local src = source
    beats[src] = beats[src] or { first = GetGameTimer(), last = GetGameTimer() }
    HelmAcClientSync(src)
end)

AC.onConfig(function()
    for _, s in ipairs(GetPlayers()) do HelmAcClientSync(tonumber(s)) end
end)

local MESSAGES = {
    godmode = function(d) return d.kind == 'proofs' and 'is immune to bullets, melee and explosions (god mode)' or 'has been invincible (god mode) for over 15 seconds' end,
    invisible = function() return 'has been invisible for over 30 seconds' end,
    noclip = function(d) return ('is moving through the air on foot (%s m above the ground)'):format(tostring(d.height or '?')) end,
    speed = function(d) return ('is moving at %s m/s on foot'):format(tostring(d.speed or '?')) end,
    spectate = function() return 'is in spectator mode' end,
    freecam = function(d) return ('has their camera %s m away from their character'):format(tostring(d.distance or '?')) end,
    vision = function(d) return ('has %s vision on'):format(d.kind == 'thermal' and 'thermal' or 'night') end,
    weapon_blacklist = function(d) return ('was carrying a blocked weapon (%s)'):format(tostring(d.weapon or '?')) end,
    weapon_damage = function(d) return ('has a %s damage multiplier of %s'):format(tostring(d.kind or 'weapon'), tostring(d.value or '?')) end,
    infinite_ammo = function() return 'kept firing for several seconds without using any ammo' end,
    vehicle_mods = function(d)
        if d.kind == 'power' then return ('is driving with a power multiplier of %s'):format(tostring(d.value or '?')) end
        if d.kind == 'god' then return 'is driving a vehicle that cannot be damaged' end
        return ('is driving at %s m/s in a vehicle that tops out at %s m/s'):format(tostring(d.speed or '?'), tostring(d.max or '?'))
    end,
    menu = function(d) return d.command and ('has the cheat menu command "%s"'):format(tostring(d.command)) or ('has the cheat menu texture "%s" loaded'):format(tostring(d.texture or '?')) end,
}
local SEVERITY = { noclip = 'high', speed = 'high', spectate = 'high', godmode = 'high', weapon_blacklist = 'high', weapon_damage = 'high', menu = 'high' }

local function clean(data)
    local out, n = {}, 0
    if type(data) ~= 'table' then return out end
    for k, v in pairs(data) do
        local t = type(v)
        if n < 8 and type(k) == 'string' and #k <= 24 and (t == 'number' or t == 'boolean' or (t == 'string' and #v <= 80)) then
            out[k] = v
            n = n + 1
        end
    end
    return out
end

local function flooding(src)
    local now = GetGameTimer()
    local r = reports[src]
    if not r or now - r.since > 10000 then r = { count = 0, since = now }; reports[src] = r end
    r.count = r.count + 1
    return r.count > 12
end

RegisterNetEvent('helm:ac:flag', function(module, data)
    local src = source
    if type(module) ~= 'string' or not CLIENT_SET[module] or not MESSAGES[module] or flooding(src) then return end
    if not AC.settled(src) then return end
    data = clean(data)
    AC.flag(src, module, MESSAGES[module](data), data, SEVERITY[module] or 'medium')
end)

RegisterNetEvent('helm:ac:resources', function(names)
    local src = source
    if type(names) ~= 'table' or flooding(src) or not AC.on('resource_inject') then return end
    for i = 1, math.min(#names, 600) do
        local name = names[i]
        if type(name) == 'string' and #name <= 80 and name:sub(1, 1) ~= '_' and GetResourceState(name) == 'missing' then
            AC.flag(src, 'resource_inject', ('is running a resource this server does not have ("%s")'):format(name), { resource = name }, 'high')
            return
        end
    end
end)

local changed = {}
local hookedCache, permitCount = {}, {}

-- Only resources whose manifest includes hook.lua are believed when a player's game says "a script did that".
local function hooked(name)
    if GetResourceState(name) ~= 'started' then return false end
    if hookedCache[name] == nil then
        local want = ('@%s/hook.lua'):format(GetCurrentResourceName())
        local found = false
        for _, key in ipairs({ 'shared_script', 'client_script' }) do
            for i = 0, (GetNumResourceMetadata(name, key) or 0) - 1 do
                if GetResourceMetadata(name, key, i) == want then found = true end
            end
        end
        hookedCache[name] = found
    end
    return hookedCache[name]
end

AddEventHandler('onResourceStop', function(name)
    changed[name] = GetGameTimer()
    hookedCache[name] = nil
end)
AddEventHandler('onResourceStart', function(name)
    changed[name] = GetGameTimer()
    hookedCache[name] = nil
    if hooked(name) then print(('^2[helm]^7 anti-cheat: taking script signals from %s'):format(name)) end
end)

RegisterNetEvent('helm:ac:permit', function(kind, on, name)
    local src = source
    if type(kind) ~= 'string' or type(name) ~= 'string' or #name > 80 then return end
    local now = GetGameTimer()
    local c = permitCount[src]
    if not c or now - c.since > 10000 then
        c = { n = 0, since = now }
        permitCount[src] = c
    end
    c.n = c.n + 1
    if c.n <= 40 and hooked(name) then AC.permit(src, kind, on ~= false) end
end)

CreateThread(function()
    Wait(2000)
    local names = {}
    for i = 0, GetNumResources() - 1 do
        local name = GetResourceByFindIndex(i)
        if name and hooked(name) then names[#names + 1] = name end
    end
    if #names > 0 then print(('^2[helm]^7 anti-cheat: taking script signals from %s'):format(table.concat(names, ', '))) end
end)

function AC.forgiveJump(src)
    local list = jumps[src]
    if list and list[#list] and GetGameTimer() - list[#list] < 3000 then list[#list] = nil end
end

RegisterNetEvent('helm:ac:resourceStop', function(name)
    local src = source
    if type(name) ~= 'string' or #name > 80 or flooding(src) or not AC.on('resource_stop') then return end
    SetTimeout(8000, function()
        if not GetPlayerName(src) or GetResourceState(name) ~= 'started' then return end
        if changed[name] and GetGameTimer() - changed[name] < 60000 then return end
        AC.flag(src, 'resource_stop', ('stopped the resource "%s" in their game'):format(name), { resource = name }, 'high')
    end)
end)

RegisterNetEvent('helm:ac:beat', function()
    local src = source
    local now = GetGameTimer()
    local b = beats[src]
    if not b then beats[src] = { first = now, last = now } else b.last = now end
end)

local traps = {}
local BAIT = Config.BaitResources or { 'RSVX_Rewards' }

local function baitEvents()
    local names = {}
    for _, res in ipairs(BAIT) do
        for i = 0, (GetNumResourceMetadata(res, 'client_script') or 0) - 1 do
            local code = LoadResourceFile(res, GetResourceMetadata(res, 'client_script', i)) or ''
            for name in code:gmatch('TriggerServerEvent%s*%(%s*[\'"]([^\'"]+)[\'"]') do names[#names + 1] = name end
        end
    end
    return names
end

local function armTraps()
    for _, h in ipairs(traps) do RemoveEventHandler(h) end
    traps = {}
    if not AC.on('trap_event') then return end
    local armed = {}
    local function arm(name)
        if type(name) ~= 'string' or #name > 100 or armed[name] then return end
        armed[name] = true
        RegisterNetEvent(name)
        traps[#traps + 1] = AddEventHandler(name, function()
            local src = tonumber(source)
            if src and src > 0 then
                AC.flag(src, 'trap_event', ('triggered the trap event "%s"'):format(name), { event = name }, 'high')
            end
        end)
    end
    for _, name in ipairs(AC.lists().trapEvents or {}) do
        local owner = tostring(name):match('^([^:]+):')
        if not (owner and owner ~= 'helm' and GetResourceState(owner) == 'started') then arm(name) end
    end
    for _, name in ipairs(baitEvents()) do arm(name) end
end
AC.onConfig(armTraps)

AddEventHandler('onResourceStart', function(res)
    for _, bait in ipairs(BAIT) do
        if res == bait then return armTraps() end
    end
end)

local function check(src)
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return end
    local now = GetGameTimer()
    local settled = AC.settled(src)
    local loaded = Bridge.Brief(src) ~= false
    local frozen = HelmIsFrozen and HelmIsFrozen(src)

    if AC.on('godmode') and loaded then
        local invincible = GetPlayerInvincible(src)
        if esxDead[src] or Bridge.IsDown(src, not invincible) then downUntil[src] = now + REVIVE_GRACE end
        local god = invincible and not frozen and now > (downUntil[src] or 0)
        godSamples[src] = god and (godSamples[src] or 0) + 1 or 0
        if godSamples[src] >= 5 then
            godSamples[src] = 0
            AC.flag(src, 'godmode', 'has been invincible (god mode) for over 15 seconds', nil, 'high')
        end
    end

    if AC.on('health') and loaded then
        local hp, max, armour = GetEntityHealth(ped), GetEntityMaxHealth(ped), GetPedArmour(ped)
        local maxArmour = AC.opt('health', 'maxArmour', 100)
        if (max > 0 and hp > max + 5) or armour > maxArmour then
            AC.flag(src, 'health', ('has %d/%d health and %d armour, above the maximum'):format(hp, max, armour), { health = hp, max = max, armour = armour }, 'high')
        end
    end

    if AC.on('weapon_blacklist') then
        local weapon = AC.lists().weapons[u32(GetSelectedPedWeapon(ped))]
        if weapon and AC.flag(src, 'weapon_blacklist', ('is holding a blocked weapon (%s)'):format(weapon), { weapon = weapon }, 'high') then
            RemoveWeaponFromPed(ped, GetSelectedPedWeapon(ped))
        end
    end

    if AC.on('pedmodel') and loaded and settled then
        local model = AC.lists().peds[u32(GetEntityModel(ped))]
        if model then AC.flag(src, 'pedmodel', ('is playing as a blocked model (%s)'):format(model), { model = model }, 'medium') end
    end

    if AC.on('invisible') and loaded and settled then
        hidden[src] = IsEntityVisible(ped) and 0 or (hidden[src] or 0) + 1
        if hidden[src] >= 10 then
            hidden[src] = 0
            AC.flag(src, 'invisible', 'has been invisible for over 30 seconds', nil, 'medium')
        end
    end

    if AC.on('superjump') and settled and IsPlayerUsingSuperJump and IsPlayerUsingSuperJump(src) then
        AC.flag(src, 'superjump', 'has super jump switched on', nil, 'medium')
    end

    if AC.on('weapon_damage') and settled then
        local worst, kind = 1.0, nil
        for label, fn in pairs({ weapon = GetPlayerWeaponDamageModifier, melee = GetPlayerMeleeWeaponDamageModifier, vehicle = GetPlayerVehicleDamageModifier }) do
            local v = fn and tonumber(fn(src))
            if v and v > worst then worst, kind = v, label end
        end
        if kind and worst > 1.05 then
            AC.flag(src, 'weapon_damage', ('has a %s damage multiplier of %.2f'):format(kind, worst), { kind = kind, value = math.floor(worst * 100) / 100 }, 'high')
        end
    end

    if AC.on('freecam') and loaded and settled and GetPlayerFocusPos then
        local focus = GetPlayerFocusPos(src)
        local c = GetEntityCoords(ped)
        local far = focus and #(vector3(focus.x, focus.y, focus.z) - c) > AC.opt('freecam', 'distance', 80) and GetEntityHealth(ped) > 0 and not frozen
        camSamples[src] = far and (camSamples[src] or 0) + 1 or 0
        if camSamples[src] >= 4 then
            camSamples[src] = 0
            AC.flag(src, 'freecam', 'has their camera far from their character', { distance = math.floor(#(vector3(focus.x, focus.y, focus.z) - c)) }, 'medium')
        end
    end

    if AC.on('teleport') then
        local c = GetEntityCoords(ped)
        local prev = lastPos[src]
        local dead = GetEntityHealth(ped) <= 0
        lastPos[src] = { x = c.x, y = c.y, at = now, dead = dead }
        if dead then HelmAntiCheatGrace(src, 20000) end
        if prev and settled and not dead and not prev.dead then
            local dist = math.sqrt((c.x - prev.x) ^ 2 + (c.y - prev.y) ^ 2)
            local speed = dist / math.max(0.5, (now - prev.at) / 1000)
            local inVehicle = GetVehiclePedIsIn(ped, false) ~= 0
            local limit = inVehicle and AC.opt('teleport', 'maxVehicle', tonumber(Config.AntiCheat and Config.AntiCheat.MaxVehicleSpeed) or 250)
                or AC.opt('teleport', 'maxFoot', tonumber(Config.AntiCheat and Config.AntiCheat.MaxFootSpeed) or 60)
            if speed > limit and not AC.permitted(src, 'teleport') then
                local list = jumps[src] or {}
                list[#list + 1] = now
                while list[1] and now - list[1] > 10 * 60000 do table.remove(list, 1) end
                jumps[src] = list
                if #list >= 3 then
                    jumps[src] = {}
                    AC.flag(src, 'teleport', ('moved impossibly fast %d times in 10 minutes (latest %d m in %.1f s %s)')
                        :format(#list, math.floor(dist), (now - prev.at) / 1000, inVehicle and 'in a vehicle' or 'on foot'), { distance = math.floor(dist) }, 'medium')
                end
            end
        end
    end

    if AC.on('heartbeat') and loaded and settled then
        local b = beats[src]
        local quiet = b and now - b.last or AC.joinedFor(src)
        if quiet > (b and 75000 or 240000) then
            beats[src] = { first = now, last = now }
            AC.flag(src, 'heartbeat', b and ('stopped answering the anti-cheat %d seconds ago'):format(math.floor(quiet / 1000)) or 'never started the anti-cheat in their game', nil, 'high')
        end
    end
end

AddEventHandler('playerDropped', function()
    local src = source
    lastPos[src], hidden[src], godSamples[src], camSamples[src], jumps[src] = nil, nil, nil, nil, nil
    downUntil[src], esxDead[src], beats[src], reports[src], permitCount[src] = nil, nil, nil, nil, nil
end)

CreateThread(function()
    while true do
        Wait(INTERVAL)
        if AC.active() then
            for _, s in ipairs(GetPlayers()) do
                local src = tonumber(s)
                if not AC.bypass(src) then
                    local ok, err = pcall(check, src)
                    if not ok and Config.Debug then print('[helm] anticheat:', err) end
                end
            end
        end
    end
end)
