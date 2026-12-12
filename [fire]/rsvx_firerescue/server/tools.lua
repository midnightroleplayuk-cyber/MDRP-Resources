-- Rescue tools on any vehicle (outside RTC incidents).
local chocks = {} -- [netId] = { veh, props }

local function needs(bag, action, arg)
    if action == 'stabilise' then return bag.stab and 'Already stabilised' end
    if not bag.stab then return 'Stabilise the vehicle first' end
    if action == 'glass' then return bag.glass and 'Glass already managed' end
    if not bag.glass then return 'Glass management required first' end
    if action == 'door' then
        arg = tonumber(arg)
        if not arg or arg < 0 or arg > 3 then return 'Choose a door' end
        return bag.doors['d' .. arg] and 'Door already removed'
    elseif action == 'roof' then
        return bag.roof and 'Roof already removed'
    elseif action == 'dash' then
        if bag.dash then return 'Dash already rolled' end
        return not bag.doors.d0 and "Remove the driver's door first"
    end
    return 'Unknown action'
end

local function context(src, net, action, arg)
    local veh = Security.Entity(net)
    if not veh or GetEntityType(veh) ~= 2 or not Perm.OnDuty(src) then return nil, 'Not available' end
    if Entity(veh).state.rsvxWreck then return nil, 'Use the incident menu on this vehicle' end
    if not Security.Near(src, GetEntityCoords(veh), 5.0) then return nil, L('too_far') end
    local bag = Entity(veh).state.rsvxTools or { doors = {} }
    bag.doors = bag.doors or {}
    local locked = needs(bag, action, arg)
    if locked then return nil, locked end
    local a = Config.RTC.actions[action]
    for _, it in ipairs({ a.item, action == 'roof' and 'hydraulic_cutter' or a.item2 }) do
        if it and not Security.HasItem(src, it) then return nil, L('missing_item', Config.ItemLabels[it] or it) end
    end
    return veh, bag, a
end

local function key(src, net, action, arg) return ('tool:%s:%s:%s'):format(net, action, type(arg) == 'table' and 'dim' or tostring(arg)) end

lib.callback.register('rsvx_fire:tool:begin', function(src, net, action, arg)
    local veh, bag, a = context(src, net, action, arg)
    if not veh then return false, bag end
    Security.Begin(src, key(src, net, action, arg), a.duration)
    return true, a.duration, a.anim
end)

lib.callback.register('rsvx_fire:tool:complete', function(src, net, action, arg)
    if not Security.Complete(src, key(src, net, action, arg)) then return false end
    local veh, bag = context(src, net, action, arg)
    if not veh then return false, bag end
    if action == 'stabilise' then
        bag.stab = true
        FreezeEntityPosition(veh, true)
        -- arg = { half width, half length, origin height } from the client's model dimensions
        local dim = type(arg) == 'table' and arg or {}
        local w, l, z = Utils.clamp(tonumber(dim[1]) or 0.95, 0.6, 1.5), Utils.clamp(tonumber(dim[2]) or 2.2, 1.2, 7.0), Utils.clamp(tonumber(dim[3]) or 0.5, 0.2, 1.5)
        local pos, h, props = GetEntityCoords(veh), GetEntityHeading(veh), {}
        for _, off in ipairs({ { -w, l * 0.45 }, { w, l * 0.45 }, { -w, -l * 0.45 }, { w, -l * 0.45 } }) do
            local p = Utils.Offset(pos, h, { x = off[1], y = off[2], z = -z })
            props[#props + 1] = SpawnWorldProp('chock', vec3(p.x, p.y, p.z), h + (off[1] < 0 and 90.0 or -90.0))
        end
        chocks[net] = { veh = veh, props = props }
    elseif action == 'door' then
        bag.doors['d' .. tonumber(arg)] = true
    else
        bag[action == 'glass' and 'glass' or action] = true
    end
    Entity(veh).state:set('rsvxTools', bag, true)
    return true, Config.RTC.actions[action].label .. ' done'
end)

CreateThread(function()
    while true do
        Wait(30000)
        for net, c in pairs(chocks) do
            if not DoesEntityExist(c.veh) then
                for _, p in ipairs(c.props) do if p and DoesEntityExist(p) then DeleteEntity(p) end end
                chocks[net] = nil
            end
        end
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for _, c in pairs(chocks) do
        for _, p in ipairs(c.props) do if p and DoesEntityExist(p) then DeleteEntity(p) end end
    end
end)
