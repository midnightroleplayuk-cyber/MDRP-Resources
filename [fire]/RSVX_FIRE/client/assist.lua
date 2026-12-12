local carriedBy, carrying = nil, false

local function playAnim(dict, name, flag)
    lib.requestAnimDict(dict)
    TaskPlayAnim(cache.ped, dict, name, 8.0, -8.0, -1, flag, 0, false, false, false)
end

local function stopCarry()
    carrying = false
    ClearPedSecondaryTask(cache.ped)
end

RegisterNetEvent('rsvx_fire:client:carried', function(by)
    carriedBy = by
    if not by then
        DetachEntity(cache.ped, true, false)
        ClearPedTasks(cache.ped)
        return
    end
    local carrier = GetPlayerPed(GetPlayerFromServerId(by))
    AttachEntityToEntity(cache.ped, carrier, 0, 0.27, 0.15, 0.63, 0.5, 0.5, 180.0, false, false, false, false, 2, false)
    CreateThread(function()
        while carriedBy do
            if not IsEntityPlayingAnim(cache.ped, 'nm', 'firemans_carry', 3) then playAnim('nm', 'firemans_carry', 33) end
            Wait(500)
        end
    end)
end)

RegisterNetEvent('rsvx_fire:client:carryEnded', stopCarry)

RegisterNetEvent('rsvx_fire:client:pullOut', function()
    local veh = GetVehiclePedIsIn(cache.ped, false)
    if veh == 0 then return end
    local c = GetOffsetFromEntityInWorldCoords(veh, -2.2, 0.0, 0.0)
    if IsPedDeadOrDying(cache.ped, true) or LocalPlayer.state.isDead then
        SetEntityCoords(cache.ped, c.x, c.y, c.z, false, false, false, false)
    else
        TaskLeaveVehicle(cache.ped, veh, 16)
    end
end)

local function occupants(veh)
    local list = {}
    for seat = -1, GetVehicleMaxNumberOfPassengers(veh) - 1 do
        local ped = GetPedInVehicleSeat(veh, seat)
        if ped ~= 0 and IsPedAPlayer(ped) and ped ~= cache.ped then
            list[#list + 1] = GetPlayerServerId(NetworkGetPlayerIndexFromPed(ped))
        end
    end
    return list
end

CreateThread(function()
    exports.ox_target:addGlobalPlayer({
        {
            name = 'rsvx_fire_carry', icon = 'fa-solid fa-person-carry-box', label = 'Carry casualty', distance = 2.0,
            canInteract = function(ent) return FR.onDuty and not carrying and IsPedDeadOrDying(ent, true) end,
            onSelect = function(data)
                local ok, res = lib.callback.await('rsvx_fire:assist:carry', false, GetPlayerServerId(NetworkGetPlayerIndexFromPed(data.entity)))
                if not ok then return FR.Notify(res or 'Unable', 'error') end
                carrying = true
                CreateThread(function()
                    while carrying do
                        if not IsEntityPlayingAnim(cache.ped, 'missfinale_c2mcs_1', 'fin_c2_mcs_1_camman', 3) then playAnim('missfinale_c2mcs_1', 'fin_c2_mcs_1_camman', 49) end
                        Wait(500)
                    end
                end)
                FR.Notify('Carrying casualty. Use the target on them again, or /firedrop, to put them down.')
            end,
        },
        {
            name = 'rsvx_fire_drop', icon = 'fa-solid fa-person-arrow-down-to-line', label = 'Put casualty down', distance = 2.0,
            canInteract = function() return carrying end,
            onSelect = function() ExecuteCommand('firedrop') end,
        },
    })
    exports.ox_target:addGlobalVehicle({
        {
            name = 'rsvx_fire_pullout', icon = 'fa-solid fa-door-open', label = 'Pull occupant out', distance = 2.5,
            canInteract = function(veh) return FR.onDuty and not IsPedInAnyVehicle(cache.ped, false) and #occupants(veh) > 0 end,
            onSelect = function(data)
                if not FR.Progress('Pulling occupant out', 3, { 'mini@repair', 'fixing_a_ped' }) then return end
                for _, id in ipairs(occupants(data.entity)) do lib.callback.await('rsvx_fire:assist:pullOut', false, id) end
            end,
        },
    })
end)

RegisterCommand('firedrop', function()
    if not carrying then return end
    lib.callback.await('rsvx_fire:assist:carry', false, -1)
    stopCarry()
end, false)
