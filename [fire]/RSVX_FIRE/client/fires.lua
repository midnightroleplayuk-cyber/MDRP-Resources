local Fires = FR.fires -- [incId] = { [fireId] = fire }
local running = false
local lastSafe = nil
local notified = 0

local function stopFx(f)
    if f.fx then StopParticleFxLooped(f.fx, false) f.fx = nil end
    if f.smoke then StopParticleFxLooped(f.smoke, false) f.smoke = nil end
    f.mode = nil
end

local function loopFx(def, x, y, z, scale)
    lib.requestNamedPtfxAsset(def[1])
    UseParticleFxAsset(def[1])
    return StartParticleFxLoopedAtCoord(def[2], x, y, z, 0.0, 0.0, 0.0, scale, false, false, false, false)
end

local function render(f)
    if not f.gz then
        local found, gz = GetGroundZFor_3dCoord(f.x, f.y, f.z + 3.0, false)
        f.gz = found and gz or f.z
    end
    local mode = f.s == 1 and 'burn' or 'smoulder'
    local scale = f.s == 1 and (0.5 + f.i / 100 * 1.8) or 0.6
    if f.mode ~= mode then
        stopFx(f)
        f.mode = mode
        if mode == 'burn' then
            f.fx = loopFx(Config.Ptfx.fire, f.x, f.y, f.gz, scale)
            if f.i >= 30 then f.smoke = loopFx(Config.Ptfx.smoke, f.x, f.y, f.gz + 1.5, scale * 0.8) end
        else
            f.smoke = loopFx(Config.Ptfx.smoulder, f.x, f.y, f.gz, scale)
        end
        f.scale = scale
    elseif mode == 'burn' and math.abs((f.scale or 0) - scale) > 0.12 then
        if f.fx then SetParticleFxLoopedScale(f.fx, scale) end
        if f.smoke then SetParticleFxLoopedScale(f.smoke, scale * 0.8)
        elseif f.i >= 30 then f.smoke = loopFx(Config.Ptfx.smoke, f.x, f.y, f.gz + 1.5, scale * 0.8) end
        f.scale = scale
    end
end

local function protected(incId)
    return FR.ba ~= nil and (FR.baCommitted[incId] or not Config.BA.enforceZones)
end

local function hazards(pos)
    local ped = cache.ped
    local heat, smoke, smokeInc = 0, false, nil
    for incId, list in pairs(Fires) do
        for _, f in pairs(list) do
            if f.s == 1 then
                local d = #(pos - vec3(f.x, f.y, f.gz or f.z))
                local hr = Config.Fire.heatRadius * (0.5 + f.i / 100)
                if d < hr then heat = math.max(heat, 1 - d / hr) end
                if f.i >= 30 and d < Config.Fire.smokeRadius then smoke, smokeInc = true, incId end
            end
        end
    end
    if IsPedDeadOrDying(ped, true) then return end
    if heat > 0 then
        local dmg = math.floor(Config.Fire.heatDamage * heat * (FR.ppe and 0.35 or 1.0) + 0.5)
        if dmg > 0 then ApplyDamageToPed(ped, dmg, false) end
        if Config.Fire.ignitePlayers and heat >= Config.Fire.igniteAt and not FR.ppe and not IsEntityOnFire(ped) then StartEntityFire(ped) end
    end
    if smoke and not (FR.ba and FR.ba.pressure > 0) then
        ApplyDamageToPed(ped, Config.Fire.smokeDamage, false)
        if not AnimpostfxIsRunning('DrugsMichaelAliensFight') then AnimpostfxPlay('DrugsMichaelAliensFight', 4000, false) end
    end
    if smoke and FR.onDuty and Config.BA.enforceZones and not protected(smokeInc) then
        if GetGameTimer() - notified > 5000 then
            notified = GetGameTimer()
            FR.Notify(L('ba_required'), 'error')
        end
        if Config.BA.blockEntry and lastSafe then SetEntityCoords(ped, lastSafe.x, lastSafe.y, lastSafe.z, false, false, false, false) end
    elseif not smoke then
        lastSafe = pos
    end
end

local function anyFires()
    for _, list in pairs(Fires) do if next(list) then return true end end
    return false
end

local function start()
    if running then return end
    running = true
    CreateThread(function()
        while anyFires() do
            local pos = GetEntityCoords(cache.ped)
            local near = false
            for _, list in pairs(Fires) do
                for _, f in pairs(list) do
                    if #(pos - vec3(f.x, f.y, f.z)) < Config.Fire.renderDistance then
                        render(f)
                        near = true
                    elseif f.mode then
                        stopFx(f)
                    end
                end
            end
            if near then hazards(pos) end
            Wait(near and 1000 or 3000)
        end
        running = false
    end)
end

RegisterNetEvent('rsvx_fire:client:fires', function(incId, list)
    local cur = Fires[incId] or {}
    local seen = {}
    for _, r in ipairs(list) do
        local id = r[1]
        seen[id] = true
        local f = cur[id]
        if not f then
            f = { id = id }
            cur[id] = f
        end
        f.x, f.y, f.z, f.i, f.s, f.c = r[2], r[3], r[4], r[5], r[6], r[7]
    end
    for id, f in pairs(cur) do
        if not seen[id] then stopFx(f) cur[id] = nil end
    end
    Fires[incId] = next(cur) and cur or nil
    if Fires[incId] then start() end
end)

-- Thermal imaging: see-through vision plus hidden hotspots and casualties.
local ticProp

function FR.ToggleThermal()
    FR.thermal = not FR.thermal
    SetSeethrough(FR.thermal)
    if FR.thermal then ticProp = FR.AttachProp('tic') else FR.DeleteProp(ticProp) ticProp = nil end
    FR.Notify(FR.thermal and 'Thermal imaging camera on' or 'Thermal imaging camera off')
    if not FR.thermal then return end
    CreateThread(function()
        while FR.thermal do
            local pos = GetEntityCoords(cache.ped)
            for _, list in pairs(Fires) do
                for _, f in pairs(list) do
                    if #(pos - vec3(f.x, f.y, f.z)) < 40.0 then
                        local hot = f.s == 2 and { 255, 140, 0 } or { 255, 30, 30 }
                        DrawMarker(28, f.x, f.y, (f.gz or f.z) + 0.3, 0, 0, 0, 0, 0, 0, 0.6, 0.6, 0.6, hot[1], hot[2], hot[3], 120, false, false, 2, false, nil, nil, false)
                    end
                end
            end
            for _, s in pairs(FR.scenes) do
                for _, c in ipairs(s.casualties or {}) do
                    local e = FR.NetEntity(c.net)
                    if e ~= 0 and #(pos - GetEntityCoords(e)) < 40.0 then
                        local p = GetEntityCoords(e)
                        DrawMarker(0, p.x, p.y, p.z + 1.2, 0, 0, 0, 0, 0, 0, 0.4, 0.4, 0.4, 255, 255, 255, 180, true, false, 2, false, nil, nil, false)
                    end
                end
            end
            Wait(0)
        end
    end)
end

RegisterNetEvent('rsvx_fire:client:explode', function(c)
    AddExplosion(c.x, c.y, c.z, 9, 1.0, true, false, 1.0)
end)

RegisterNetEvent('rsvx_fire:client:collapse', function(c, radius)
    local pos = GetEntityCoords(cache.ped)
    local d = #(pos - vec3(c.x, c.y, c.z))
    if d > 150.0 then return end
    ShakeGameplayCam('LARGE_EXPLOSION_SHAKE', math.max(0.1, 1.0 - d / 150.0))
    lib.requestNamedPtfxAsset(Config.Ptfx.collapse[1])
    UseParticleFxAsset(Config.Ptfx.collapse[1])
    StartParticleFxNonLoopedAtCoord(Config.Ptfx.collapse[2], c.x, c.y, c.z, 0.0, 0.0, 0.0, 3.0, false, false, false)
    if d < radius then
        SetPedToRagdoll(cache.ped, 3000, 3000, 0, false, false, false)
        ApplyDamageToPed(cache.ped, 35, false)
    end
end)

RegisterNetEvent('rsvx_fire:client:shock', function()
    SetPedToRagdoll(cache.ped, 2500, 2500, 0, false, false, false)
    ApplyDamageToPed(cache.ped, 15, false)
    AnimpostfxPlay('Dont_tazeme_bro', 2000, false)
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for _, list in pairs(Fires) do for _, f in pairs(list) do stopFx(f) end end
    if FR.thermal then SetSeethrough(false) end
    FR.DeleteProp(ticProp)
end)
