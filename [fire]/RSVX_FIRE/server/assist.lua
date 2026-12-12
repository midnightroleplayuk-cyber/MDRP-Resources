-- Fire crews moving real players: carrying a downed player and pulling occupants out of vehicles.
local carrying = {}

local function downed(src)
    local p = Framework.GetPlayer(src)
    local m = p and p.PlayerData.metadata
    return m ~= nil and (m.isdead or m.inlaststand)
end

lib.callback.register('rsvx_fire:assist:carry', function(src, target)
    if carrying[src] then
        TriggerClientEvent('rsvx_fire:client:carried', carrying[src], nil)
        carrying[src] = nil
        return true, false
    end
    target = tonumber(target)
    if not Perm.OnDuty(src) or not target or target == src or not GetPlayerName(target) then return false end
    if not Security.Near(src, GetEntityCoords(GetPlayerPed(target)), 3.0) then return false, L('too_far') end
    if not downed(target) then return false, 'Only casualties who are down can be carried.' end
    for _, t in pairs(carrying) do if t == target then return false, 'Someone is already carrying them.' end end
    carrying[src] = target
    TriggerClientEvent('rsvx_fire:client:carried', target, src)
    return true, true
end)

lib.callback.register('rsvx_fire:assist:pullOut', function(src, target)
    target = tonumber(target)
    if not Perm.OnDuty(src) or not target or not GetPlayerName(target) then return false end
    local ped = GetPlayerPed(target)
    if GetVehiclePedIsIn(ped, false) == 0 then return false end
    if not Security.Near(src, GetEntityCoords(ped), 4.0) then return false, L('too_far') end
    if not Security.Rate(src, 'pullout', 3000) then return false end
    TriggerClientEvent('rsvx_fire:client:pullOut', target)
    return true
end)

AddEventHandler('playerDropped', function()
    local src = source
    if carrying[src] then TriggerClientEvent('rsvx_fire:client:carried', carrying[src], nil) end
    carrying[src] = nil
    for c, t in pairs(carrying) do
        if t == src then
            carrying[c] = nil
            TriggerClientEvent('rsvx_fire:client:carryEnded', c)
        end
    end
end)
