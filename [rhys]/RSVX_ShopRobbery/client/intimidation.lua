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
    if not Client.weaponAllowed(GetSelectedPedWeapon(me), loc) then return false end
    local myPos, pedPos = GetEntityCoords(me), GetEntityCoords(ped)
    local dist = #(myPos - pedPos)
    local targeting = IsPlayerTargettingEntity(cache.playerId, ped)
    if not IsPedArmed(me, 4) then
        if dist > Config.Intimidation.meleeDistance then return false end
        if not targeting then
            if not (IsControlPressed(0, 25) or IsDisabledControlPressed(0, 25)) then return false end
            local fwd = GetEntityForwardVector(me)
            local dir = (pedPos - myPos) / math.max(dist, 0.01)
            if fwd.x * dir.x + fwd.y * dir.y < 0.6 then return false end
        end
    else
        if dist > Config.Intimidation.maxDistance then return false end
        if not targeting then
            if not IsPlayerFreeAiming(cache.playerId) then return false end
            local ok, target = GetEntityPlayerIsFreeAimingAt(cache.playerId)
            if not ok or target ~= ped then return false end
        end
    end
    if loc.requireLos ~= false and not HasEntityClearLosToEntity(me, ped, 17) then return false end
    return true
end

Client.onEnter(function(id, loc)
    CreateThread(function()
        local lastBeat, lastShot, lastWarn = 0, 0, 0
        while Client.current == id do
            local st = Client.state(id).state
            local now = GetGameTimer()
            if threatenable(st) then
                if aimingAt(id, loc) and now - lastBeat >= Config.Intimidation.heartbeatMs then
                    lastBeat = now
                    if Client.blockedJob() then
                        if now - lastWarn > 15000 then
                            lastWarn = now
                            Bridge.notify(locale('job_blocked'), 'error')
                        end
                    else
                        TriggerServerEvent('rsvx_sr:aim', id, true)
                    end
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
