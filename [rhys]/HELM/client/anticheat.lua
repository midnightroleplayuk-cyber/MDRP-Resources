local cfg = nil
local lastFlag = {}
local samples = {}

local function opts(module) return cfg and cfg.enabled and cfg.modules and cfg.modules[module] or nil end

local function flag(module, data)
    local now = GetGameTimer()
    if lastFlag[module] and now - lastFlag[module] < 20000 then return end
    lastFlag[module] = now
    TriggerServerEvent('helm:ac:flag', module, data or {})
end

local function sustained(key, cond, need)
    samples[key] = cond and (samples[key] or 0) + 1 or 0
    if samples[key] >= need then
        samples[key] = 0
        return true
    end
    return false
end

local function staffMode() return HelmStaffMode ~= nil and HelmStaffMode() end

RegisterNetEvent('helm:ac:config', function(c)
    if type(c) ~= 'table' then return end
    cfg = c
    samples = {}
    local replay = type(c.replay) == 'table' and c.replay or {}
    SendNUIMessage({ type = 'replay', enabled = replay.enabled == true, seconds = tonumber(replay.seconds) or 30 })
end)

local function round(n, places)
    local m = 10 ^ (places or 0)
    return math.floor(n * m + 0.5) / m
end

local function onFootAndFree(ped)
    return not IsPedInAnyVehicle(ped, true) and not IsEntityDead(ped) and not IsPedRagdoll(ped) and not IsPedFalling(ped)
        and not IsPedInParachuteFreeFall(ped) and GetPedParachuteState(ped) <= 0 and not IsEntityAttached(ped)
        and not IsPedJumpingOutOfVehicle(ped) and not IsPlayerSwitchInProgress() and not IsCutsceneActive()
end

local lastCoords = nil

local function everySecond()
    local ped = PlayerPedId()
    local player = PlayerId()
    if staffMode() or IsEntityDead(ped) or IsScreenFadedOut() then
        samples = {}
        lastCoords = nil
        return
    end
    local coords = GetEntityCoords(ped)
    local free = onFootAndFree(ped)

    if opts('godmode') then
        local _, bullet, fire, explosion, _, melee = GetEntityProofs(ped)
        if sustained('proofs', bullet and explosion and melee and fire, 15) then flag('godmode', { kind = 'proofs' }) end
        if sustained('god', GetPlayerInvincible(player) or not GetEntityCanBeDamaged(ped), 15) then flag('godmode', { kind = 'invincible' }) end
    end

    if opts('invisible') and sustained('invisible', not IsEntityVisible(ped) or GetEntityAlpha(ped) < 50, 30) then
        flag('invisible', { alpha = GetEntityAlpha(ped) })
    end

    local noclip = opts('noclip')
    if noclip then
        local height = GetEntityHeightAboveGround(ped)
        local moved = lastCoords and #(coords - lastCoords) or 0.0
        local floating = free and height > (tonumber(noclip.height) or 6) and not IsPedClimbing(ped) and not IsPedVaulting(ped)
            and not IsPedSwimming(ped) and not IsPedSwimmingUnderWater(ped) and not IsPedJumping(ped) and not GetIsTaskActive(ped, 47)
            and GetEntityVelocity(ped).z > -1.0 and moved > 0.5
        if floating then
            local probe = StartExpensiveSynchronousShapeTestLosProbe(coords.x, coords.y, coords.z, coords.x, coords.y, coords.z - 3.5, 19, ped, 4)
            local _, hit = GetShapeTestResult(probe)
            if hit and hit ~= 0 then floating = false end
        end
        local ghost = free and GetEntityCollisionDisabled(ped) and moved > 3.0
        if sustained('noclip', floating or ghost, 3) then flag('noclip', { height = round(height, 1), ghost = ghost or nil }) end
    end

    local speed = opts('speed')
    if speed then
        local v = GetEntitySpeed(ped)
        if sustained('speed', free and not IsPedJumping(ped) and v > (tonumber(speed.maxFoot) or 11), 3) then flag('speed', { speed = round(v, 1) }) end
    end

    if opts('spectate') and sustained('spectate', NetworkIsInSpectatorMode(), 2) then flag('spectate') end

    local freecam = opts('freecam')
    if freecam then
        local d = #(GetFinalRenderedCamCoord() - coords)
        local far = d > (tonumber(freecam.distance) or 80) and not IsPlayerSwitchInProgress() and not IsCutsceneActive()
        if sustained('freecam', far, 8) then flag('freecam', { distance = round(d) }) end
    end

    if opts('vision') then
        if sustained('thermal', GetUsingseethrough(), 3) then flag('vision', { kind = 'thermal' }) end
        if sustained('night', GetUsingnightvision(), 3) then flag('vision', { kind = 'night' }) end
    end

    if opts('weapon_damage') then
        local worst, kind = 1.0, nil
        for label, v in pairs({ weapon = GetPlayerWeaponDamageModifier(player), melee = GetPlayerMeleeWeaponDamageModifier(player), vehicle = GetPlayerVehicleDamageModifier(player) }) do
            if type(v) == 'number' and v > worst then worst, kind = v, label end
        end
        if kind and worst > 1.05 then flag('weapon_damage', { kind = kind, value = round(worst, 2) }) end
    end

    local vmods = opts('vehicle_mods')
    local veh = GetVehiclePedIsIn(ped, false)
    if vmods and veh ~= 0 and GetPedInVehicleSeat(veh, -1) == ped then
        local power = GetVehicleCheatPowerIncrease(veh)
        if power > 1.01 then flag('vehicle_mods', { kind = 'power', value = round(power, 2) }) end
        local v = GetEntitySpeed(veh)
        if sustained('vehgod', v > 5.0 and not GetEntityCanBeDamaged(veh), 20) then flag('vehicle_mods', { kind = 'god' }) end
        local class = GetVehicleClass(veh)
        local max = GetVehicleEstimatedMaxSpeed(veh)
        local land = class ~= 14 and class ~= 15 and class ~= 16 and class ~= 21
        local tooFast = land and max > 1.0 and IsVehicleOnAllWheels(veh) and v > max * ((tonumber(vmods.speedFactor) or 160) / 100) + 5.0
        if sustained('vehspeed', tooFast, 3) then flag('vehicle_mods', { kind = 'speed', speed = round(v), max = round(max) }) end
    else
        samples.vehgod, samples.vehspeed = 0, 0
    end

    lastCoords = coords
end

local function everyFewSeconds()
    local ped = PlayerPedId()
    if opts('weapon_blacklist') and not staffMode() then
        for _, name in ipairs(cfg.weapons or {}) do
            local hash = GetHashKey(name)
            if HasPedGotWeapon(ped, hash, false) then
                RemoveWeaponFromPed(ped, hash)
                flag('weapon_blacklist', { weapon = name })
                break
            end
        end
    end
end

local function menuTraces()
    if not opts('menu') then return end
    local wanted = {}
    for _, name in ipairs(cfg.commands or {}) do wanted[tostring(name):lower()] = true end
    if next(wanted) then
        for _, c in ipairs(GetRegisteredCommands()) do
            if type(c) == 'table' and type(c.name) == 'string' and wanted[c.name:lower()] then
                flag('menu', { command = c.name:sub(1, 40) })
                return
            end
        end
    end
    for _, name in ipairs(cfg.textures or {}) do
        if HasStreamedTextureDictLoaded(name) then
            flag('menu', { texture = tostring(name):sub(1, 60) })
            return
        end
    end
end

CreateThread(function()
    while not NetworkIsPlayerActive(PlayerId()) do Wait(500) end
    TriggerServerEvent('helm:ac:ready')
    local tick = 0
    while true do
        Wait(1000)
        tick = tick + 1
        if tick % 15 == 0 then TriggerServerEvent('helm:ac:beat') end
        if cfg and cfg.enabled and next(cfg.modules or {}) then
            local ok, err = pcall(everySecond)
            if not ok and Config.Debug then print('[helm] anticheat:', err) end
            if tick % 5 == 0 then pcall(everyFewSeconds) end
            if tick % 30 == 0 then pcall(menuTraces) end
        end
    end
end)

local UNARMED, STUNGUN = GetHashKey('WEAPON_UNARMED'), GetHashKey('WEAPON_STUNGUN')

CreateThread(function()
    while true do
        local wait = 1000
        if opts('infinite_ammo') and not staffMode() then
            local ped = PlayerPedId()
            local _, weapon = GetCurrentPedWeapon(ped, true)
            if weapon and weapon ~= 0 and weapon ~= UNARMED and weapon ~= STUNGUN and GetWeaponClipSize(weapon) > 1 then
                wait = 0
                local s = samples.ammo
                if type(s) ~= 'table' or s.weapon ~= weapon then
                    s = { weapon = weapon, firing = 0.0 }
                    samples.ammo = s
                end
                local _, clip = GetAmmoInClip(ped, weapon)
                local total = GetAmmoInPedWeapon(ped, weapon)
                if s.clip and (clip < s.clip or total < s.total or IsPedReloading(ped)) then s.firing = 0.0 end
                s.clip, s.total = clip, total
                if IsPedShooting(ped) then
                    s.firing = s.firing + GetFrameTime()
                    if s.firing >= 6.0 then
                        s.firing = 0.0
                        flag('infinite_ammo', { shots = 'several seconds of' })
                    end
                end
            else
                samples.ammo = nil
            end
        end
        Wait(wait)
    end
end)

local function sendResources(names) TriggerServerEvent('helm:ac:resources', names) end

CreateThread(function()
    Wait(30000)
    local names = {}
    for i = 0, GetNumResources() - 1 do
        local name = GetResourceByFindIndex(i)
        if name and GetResourceState(name) == 'started' then names[#names + 1] = name end
    end
    sendResources(names)
end)

AddEventHandler('onClientResourceStart', function(name)
    if cfg and name ~= GetCurrentResourceName() then sendResources({ name }) end
end)

AddEventHandler('onClientResourceStop', function(name)
    if name ~= GetCurrentResourceName() then TriggerServerEvent('helm:ac:resourceStop', name) end
end)
