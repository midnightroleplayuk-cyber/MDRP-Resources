local lastMeter = 0
local meterShown = false

local function threatenable(state)
    return state == States.AVAILABLE or state == States.THREATENED or state == States.INTIMIDATING
end

local function aimingAt(id, loc)
    local ped = Client.ped(id)
    if not ped or IsEntityDead(ped) then return false end
    local me = cache.ped
    if IsPedInAnyVehicle(me, false) or IsEntityDead(me) then return false end
    local aimed = false
    if IsPlayerFreeAiming(cache.playerId) then
        local ok, target = GetEntityPlayerIsFreeAimingAt(cache.playerId)
        aimed = ok and target == ped
    end
    if not aimed and not IsPlayerTargettingEntity(cache.playerId, ped) then return false end
    if #(GetEntityCoords(me) - GetEntityCoords(ped)) > Config.Intimidation.maxDistance then return false end
    if not Client.weaponAllowed(GetSelectedPedWeapon(me), loc) then return false end
    if loc.requireLos ~= false and not HasEntityClearLosToEntity(me, ped, 17) then return false end
    return true
end

Client.onEnter(function(id, loc)
    if Client.blockedJob() then return end
    CreateThread(function()
        local lastBeat, lastShot = 0, 0
        while Client.current == id do
            local st = Client.state(id).state
            local now = GetGameTimer()
            if threatenable(st) then
                if aimingAt(id, loc) and now - lastBeat >= Config.Intimidation.heartbeatMs then
                    lastBeat = now
                    TriggerServerEvent('rsvx_sr:aim', id, true)
                end
            end
            if IsPedShooting(cache.ped) and now - lastShot > 5000 then
                lastShot = now
                TriggerServerEvent('rsvx_sr:shots', id)
            end
            if meterShown and now - lastMeter > 1500 then
                meterShown = false
                SendNUIMessage({ action = 'meter', show = false })
            end
            Wait(threatenable(st) and 100 or 250)
        end
        if meterShown then
            meterShown = false
            SendNUIMessage({ action = 'meter', show = false })
        end
    end)
end)

RegisterNetEvent('rsvx_sr:intimidation', function(id, data)
    if Client.current ~= id then return end
    lastMeter = GetGameTimer()
    meterShown = true
    SendNUIMessage({
        action = 'meter',
        show = true,
        progress = data.progress,
        status = data.status,
        active = data.active,
        personality = data.personality,
        labels = {
            title = locale('meter_title'),
            hint = data.active and locale('meter_hold') or locale('meter_dropping'),
            registers = locale('meter_registers_locked'),
            combo = locale('meter_combo_unknown'),
        },
    })
end)
