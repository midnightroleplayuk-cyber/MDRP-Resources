-- Rescue tools on any vehicle (RTC incident vehicles keep their own menu).
local A = Config.RTC.actions
local doorBones = { [0] = 'door_dside_f', 'door_pside_f', 'door_dside_r', 'door_pside_r' }
local doorNames = { [0] = 'Driver front', 'Passenger front', 'Driver rear', 'Passenger rear' }
FR.ToolItems = { stabilisation_blocks = true, glass_punch = true, hydraulic_spreader = true, hydraulic_cutter = true, hydraulic_ram = true }

local carryAnim = { 'anim@heists@box_carry@', 'idle' }

local function spawnAttached(model, to, bone, pos, rot)
    local hash = joaat(model)
    if not IsModelInCdimage(hash) then return nil end
    lib.requestModel(hash)
    local c = GetEntityCoords(cache.ped)
    local e = CreateObject(hash, c.x, c.y, c.z, true, true, false)
    SetEntityCollision(e, false, false)
    AttachEntityToEntity(e, to, bone, pos.x, pos.y, pos.z, rot.x, rot.y, rot.z, true, true, false, false, 2, true)
    SetModelAsNoLongerNeeded(hash)
    return e
end

-- Hydraulic tool held in both hands with its jaws (or ram) moving as the job progresses.
local function rig(propKey)
    local def, model = Config.ToolRig[propKey], Utils.PropModel(propKey)
    if not model then return nil end
    local h = Config.ToolRig.hold
    local body = spawnAttached(model, cache.ped, 0, h.pos, h.rot)
    if not body then return nil end
    local r = { body = body, parts = {}, def = def, phase = 0.0 }
    for i, part in ipairs(def and def.parts or {}) do r.parts[i] = spawnAttached(part.model, body, 0, part.pos, vec3(0.0, 0.0, 0.0)) end
    lib.requestAnimDict(carryAnim[1])
    TaskPlayAnim(cache.ped, carryAnim[1], carryAnim[2], 8.0, -8.0, -1, 49, 0, false, false, false)
    return r
end

local function pose(r, t)
    for i, part in ipairs(r.def and r.def.parts or {}) do
        local e = r.parts[i]
        if e and DoesEntityExist(e) then
            local f = r.def.cycle and math.abs(math.sin(t * math.pi * 3)) or t
            local p, rot = part.pos, vec3(0.0, 0.0, 0.0)
            if part.slide then p = p + part.slide * f end
            if part.open then rot = part.open * f end
            AttachEntityToEntity(e, r.body, 0, p.x, p.y, p.z, rot.x, rot.y, rot.z, true, true, false, false, 2, true)
        end
    end
end

local function unrig(r)
    if not r then return end
    for _, e in pairs(r.parts) do if e and DoesEntityExist(e) then DeleteEntity(e) end end
    if DoesEntityExist(r.body) then DeleteEntity(r.body) end
    StopAnimTask(cache.ped, carryAnim[1], carryAnim[2], 2.0)
end

-- Like FR.Timed, but the work is a run of skill checks. Slips set the job back; too many and it is abandoned.
function FR.ToolTimed(beginName, doneName, label, item, ...)
    local ok, secs, anim = lib.callback.await(beginName, false, ...)
    if not ok then
        if secs then FR.Notify(secs, 'error') end
        return false
    end
    local G, propKey = Config.ToolGame, Config.PropForItem[item]
    local r = Config.ToolRig[propKey or ''] and rig(propKey)
    local held = not r and propKey and FR.AttachProp(propKey)
    if not r and type(anim) == 'table' then
        lib.requestAnimDict(anim[1])
        TaskPlayAnim(cache.ped, anim[1], anim[2], 8.0, -8.0, -1, 49, 0, false, false, false)
    end
    local started, rounds, done, slips, shown = GetGameTimer(), math.max(2, math.floor(secs / G.secondsPerCheck)), 0, 0, 0.0
    local busy = true
    if r then
        CreateThread(function()
            while busy do
                local target = done / rounds
                shown = shown + (target - shown) * 0.08
                pose(r, shown)
                Wait(50)
            end
        end)
    end
    lib.showTextUI(label)
    while done < rounds do
        if lib.skillCheck(G.difficulty, G.keys) then
            done = done + 1
        else
            slips = slips + 1
            done = math.max(0, done - 1)
            if slips >= G.maxSlips then break end
            FR.Notify(('The tool slipped (%d/%d)'):format(slips, G.maxSlips), 'warning')
        end
        Wait(250)
    end
    lib.hideTextUI()
    local finished = done >= rounds
    -- the server checks the job took about as long as it should
    local left = secs * 1000 - (GetGameTimer() - started)
    if finished and left > 0 then finished = FR.Progress(label, left / 1000, nil) end
    busy = false
    unrig(r)
    if held and DoesEntityExist(held) then DeleteEntity(held) end
    if not r and type(anim) == 'table' then StopAnimTask(cache.ped, anim[1], anim[2], 2.0) end
    if not finished then
        if slips >= G.maxSlips then FR.Notify('You lost control of the tool. Start again.', 'error') end
        TriggerServerEvent('rsvx_fire:server:cancelAction')
        return false
    end
    local ok2, msg = lib.callback.await(doneName, false, ...)
    if not ok2 then FR.Notify(msg or 'Action failed.', 'error') return false end
    return true, msg
end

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
    local ok, msg = FR.ToolTimed('rsvx_fire:tool:begin', 'rsvx_fire:tool:complete', label or A[action].label, A[action].item or 'hydraulic_cutter', net, action, arg)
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
    if step.action == 'stabilise' then
        local min, max = GetModelDimensions(GetEntityModel(veh))
        local _, gz = GetGroundZFor_3dCoord(GetEntityCoords(veh).x, GetEntityCoords(veh).y, GetEntityCoords(veh).z + 1.0, false)
        -- chocks go just inside the sills, tall end under the body
        return run(veh, 'stabilise', { (max.x - min.x) / 2 - 0.15, (max.y - min.y) / 2, GetEntityCoords(veh).z - gz })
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
    if NetworkGetEntityOwner(veh) ~= PlayerId() then return end
    for i = 0, 3 do if b.doors and b.doors['d' .. i] and not IsVehicleDoorDamaged(veh, i) then SetVehicleDoorBroken(veh, i, false) end end
    if b.roof then
        for i = 0, 3 do if not IsVehicleDoorDamaged(veh, i) then SetVehicleDoorBroken(veh, i, false) end end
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
