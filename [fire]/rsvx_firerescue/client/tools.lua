-- Rescue tools on any vehicle (RTC incident vehicles keep their own menu).
local A = Config.RTC.actions
local doorBones = { [0] = 'door_dside_f', 'door_pside_f', 'door_dside_r', 'door_pside_r' }
local doorNames = { [0] = 'Driver front', 'Passenger front', 'Driver rear', 'Passenger rear' }
FR.ToolItems = { stabilisation_blocks = true, glass_punch = true, hydraulic_spreader = true, hydraulic_cutter = true, hydraulic_ram = true }

local function has(item) return (exports.ox_inventory:Search('count', item) or 0) > 0 end
local function bagOf(veh) local b = Entity(veh).state.rsvxTools or {} b.doors = b.doors or {} return b end

local function nearestDoor(veh)
    local me, best, bestD = GetEntityCoords(cache.ped), nil, 2.5
    for i = 0, 3 do
        local bone = GetEntityBoneIndexByName(veh, doorBones[i])
        if bone ~= -1 and not IsVehicleDoorDamaged(veh, i) then
            local d = #(me - GetWorldPositionOfEntityBone(veh, bone))
            if d < bestD then best, bestD = i, d end
        end
    end
    return best
end

local function run(veh, action, arg, label)
    local net = NetworkGetNetworkIdFromEntity(veh)
    local prop = Config.PropForItem[A[action].item or 'hydraulic_cutter']
    local ok, msg = FR.Timed('rsvx_fire:tool:begin', 'rsvx_fire:tool:complete', label or A[action].label, prop and { prop = prop } or nil, net, action, arg)
    if ok then FR.Notify(msg, 'success') end
end

-- Each action: shown when the tools are carried and its earlier steps are done.
local steps = {
    { action = 'stabilise', items = { 'stabilisation_blocks' }, icon = 'cubes', ready = function(b) return not b.stab end },
    { action = 'glass', items = { 'glass_punch' }, icon = 'car-burst', ready = function(b) return b.stab and not b.glass end },
    { action = 'door', items = { 'hydraulic_spreader', 'hydraulic_cutter' }, icon = 'door-open', label = 'Remove nearest door',
        ready = function(b, veh) return b.stab and b.glass and nearestDoor(veh) ~= nil end },
    { action = 'roof', items = { 'hydraulic_cutter' }, icon = 'scissors', ready = function(b) return b.stab and b.glass and not b.roof end },
    { action = 'dash', items = { 'hydraulic_ram' }, icon = 'arrows-up-down', ready = function(b) return b.doors.d0 and not b.dash end },
}

local function usable(step, veh)
    if not FR.onDuty or Entity(veh).state.rsvxWreck then return false end
    for _, it in ipairs(step.items) do if not has(it) then return false end end
    return step.ready(bagOf(veh), veh)
end

local function start(step, veh)
    if step.action == 'door' then
        local d = nearestDoor(veh)
        if not d then return FR.Notify('Stand next to the door you want to remove.', 'error') end
        return run(veh, 'door', d, 'Removing ' .. doorNames[d] .. ' door')
    end
    run(veh, step.action)
end

local opts = {}
for i, step in ipairs(steps) do
    opts[i] = {
        name = 'rsvx_fire_tool_' .. step.action, icon = 'fas fa-' .. step.icon, label = step.label or A[step.action].label, distance = 3.0,
        canInteract = function(entity) return usable(step, entity) end,
        onSelect = function(data) start(step, data.entity) end,
    }
end
exports.ox_target:addGlobalVehicle(opts)

-- Using a tool from the inventory opens the same actions for the closest vehicle.
function FR.ToolMenu()
    if not FR.onDuty then return FR.Notify('You must be on duty.', 'error') end
    local veh = lib.getClosestVehicle(GetEntityCoords(cache.ped), 4.0, false)
    if not veh then return FR.Notify('Stand next to a vehicle to use this.', 'error') end
    if Entity(veh).state.rsvxWreck then return FR.Notify('Use third eye on the incident vehicle.', 'inform') end
    local options = {}
    for _, step in ipairs(steps) do
        if usable(step, veh) then
            options[#options + 1] = { title = step.label or A[step.action].label, icon = step.icon, onSelect = function() start(step, veh) end }
        end
    end
    if #options == 0 then return FR.Notify('Nothing you can do to this vehicle with the tools you carry. Stabilise it first.', 'inform') end
    lib.registerContext({ id = 'rsvx_fire_tools', title = 'Rescue tools', options = options })
    lib.showContext('rsvx_fire_tools')
end

local function apply(veh, b)
    if b.stab then SetVehicleUndriveable(veh, true) end
    if b.glass then for i = 0, 7 do SmashVehicleWindow(veh, i) end end
    for i = 0, 3 do if b.doors and b.doors['d' .. i] then SetVehicleDoorBroken(veh, i, true) end end
    if b.roof then
        for i = 0, 3 do SetVehicleDoorBroken(veh, i, true) end
        RemoveVehicleWindow(veh, 6)
        RemoveVehicleWindow(veh, 7)
    end
end

AddStateBagChangeHandler('rsvxTools', nil, function(bagName, _, value)
    if not value then return end
    local veh = GetEntityFromStateBagName(bagName)
    if veh ~= 0 and DoesEntityExist(veh) then apply(veh, value) end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    local names = {}
    for i, step in ipairs(steps) do names[i] = 'rsvx_fire_tool_' .. step.action end
    exports.ox_target:removeGlobalVehicle(names)
end)
