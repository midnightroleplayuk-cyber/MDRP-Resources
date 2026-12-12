local Scenes = FR.scenes
local targets = {} -- [incId] = { zones = {}, ents = {} }
local applied = {} -- [netId] = bag signature applied by this client
local deformed = {}

local function sig(t) return json.encode(t) end

local function clearTargets(id)
    local t = targets[id]
    if not t then return end
    for _, z in ipairs(t.zones) do exports.ox_target:removeZone(z) end
    for _, e in ipairs(t.ents) do exports.ox_target:removeEntity(e.net, e.names) end
    targets[id] = nil
end

local function casById(scene, casId)
    for _, c in ipairs(scene.casualties) do if c.id == casId then return c end end
end

-- RTC ------------------------------------------------------------------------

local function rtcAction(scene, key, action, arg, label)
    local a = Config.RTC.actions[action]
    local ok, msg
    if a.item then
        ok, msg = FR.ToolTimed('rsvx_fire:rtc:begin', 'rsvx_fire:rtc:complete', label or a.label, a.item, scene.id, key, action, arg)
    else
        ok, msg = FR.Timed('rsvx_fire:rtc:begin', 'rsvx_fire:rtc:complete', label or a.label, nil, scene.id, key, action, arg)
    end
    if ok then FR.Notify(msg or L('stage_done', label or action), 'success') end
end

local function vehicleMenu(scene, key)
    local v = scene.vehicles[key]
    if not v then return end
    local A = Config.RTC.actions
    local function item(action, title, done, onSelect, hidden)
        if hidden then return nil end
        return { title = title or A[action].label, icon = done and 'check' or 'wrench', disabled = done, description = A[action].item and ('Requires: %s'):format(Config.ItemLabels[A[action].item]) or nil, onSelect = onSelect or function() rtcAction(scene, key, action) end }
    end
    local opts = {}
    local function add(o) if o then opts[#opts + 1] = o end end
    add(item('assess', nil, v.done.assess))
    add(item('stabilise', nil, v.done.stabilise))
    add(item('isolate', nil, v.done.isolate, nil, not v.ev))
    add(item('spill', nil, not v.leak, nil, not v.leak and not v.done.spill))
    add(item('glass', nil, v.done.glass))
    add({ title = 'Remove a door', icon = 'door-open', menu = 'rsvx_fire_rtc_doors' })
    add({ title = ('Cut pillars (%d/6)'):format(Utils.count(v.pillars or {})), icon = 'scissors', menu = 'rsvx_fire_rtc_pillars', disabled = v.done.pillars })
    add(item('roof', nil, v.done.roof))
    add(item('dash', nil, v.done.dash))
    local cas = {}
    for _, c in ipairs(scene.casualties) do
        if c.veh == key and c.state == 'entrapped' then
            cas[#cas + 1] = { title = ('Extricate casualty %s'):format(c.id), description = ('Entrapment: %s - condition %d%%'):format(c.entrap, c.condition), icon = 'user-injured',
                onSelect = function() rtcAction(scene, key, 'extricate', c.id, 'Extricating casualty') end }
        end
    end
    for _, o in ipairs(cas) do add(o) end

    local doors = {}
    local names = { 'Driver front', 'Passenger front', 'Driver rear', 'Passenger rear' }
    for i = 0, 3 do
        local done = v.doors and v.doors['d' .. i]
        doors[#doors + 1] = { title = names[i + 1], icon = done and 'check' or 'door-closed', disabled = done, onSelect = function() rtcAction(scene, key, 'door', i, 'Removing ' .. names[i + 1] .. ' door') end }
    end
    local pillars = {}
    for i, label in ipairs(Config.RTC.pillars) do
        local done = v.pillars and v.pillars['p' .. i]
        pillars[#pillars + 1] = { title = label, icon = done and 'check' or 'scissors', disabled = done, onSelect = function() rtcAction(scene, key, 'pillar', i, 'Cutting ' .. label) end }
    end
    lib.registerContext({ id = 'rsvx_fire_rtc_doors', title = 'Door removal', menu = 'rsvx_fire_rtc', options = doors })
    lib.registerContext({ id = 'rsvx_fire_rtc_pillars', title = 'Pillar cuts', menu = 'rsvx_fire_rtc', options = pillars })
    lib.registerContext({ id = 'rsvx_fire_rtc', title = ('%s - %s'):format(scene.ref, v.label), options = opts })
    lib.showContext('rsvx_fire_rtc')
end

-- Casualties ---------------------------------------------------------------------

local carryAnims = { carrier = { 'missfinale_c2mcs_1', 'fin_c2_mcs_1_camman' }, carried = { 'nm', 'firemans_carry' } }

local function stopCarry(placeServer)
    local c = FR.carrying
    if not c then return end
    FR.carrying = nil
    lib.hideTextUI()
    if DoesEntityExist(c.ped) then DetachEntity(c.ped, true, false) end
    ClearPedTasks(cache.ped)
    if placeServer then
        local ok, safe = lib.callback.await('rsvx_fire:casualty:place', false, c.incId, c.casId)
        if ok then FR.Notify(safe and 'Casualty at a place of safety.' or 'Casualty put down - still inside the risk area.', safe and 'success' or 'warning') end
    end
end

local function carry(scene, c)
    if FR.carrying then return end
    local ok, err = lib.callback.await('rsvx_fire:casualty:carry', false, scene.id, c.id)
    if not ok then return FR.Notify(err or 'Unable', 'error') end
    local ped = FR.NetEntity(c.net)
    if ped == 0 or not FR.RequestControl(ped) then
        lib.callback.await('rsvx_fire:casualty:place', false, scene.id, c.id)
        return FR.Notify('Could not take hold of the casualty.', 'error')
    end
    lib.requestAnimDict(carryAnims.carrier[1])
    lib.requestAnimDict(carryAnims.carried[1])
    ClearPedTasksImmediately(ped)
    AttachEntityToEntity(ped, cache.ped, 0, 0.27, 0.15, 0.63, 0.5, 0.5, 180.0, false, false, false, false, 2, false)
    TaskPlayAnim(ped, carryAnims.carried[1], carryAnims.carried[2], 8.0, -8.0, -1, 33, 0, false, false, false)
    TaskPlayAnim(cache.ped, carryAnims.carrier[1], carryAnims.carrier[2], 8.0, -8.0, -1, 49, 0, false, false, false)
    FR.carrying = { incId = scene.id, casId = c.id, ped = ped }
    lib.showTextUI('[E] Put the casualty down')
    CreateThread(function()
        while FR.carrying do
            if IsControlJustPressed(0, 38) then stopCarry(true) break end
            if not IsEntityPlayingAnim(cache.ped, carryAnims.carrier[1], carryAnims.carrier[2], 3) then
                TaskPlayAnim(cache.ped, carryAnims.carrier[1], carryAnims.carrier[2], 8.0, -8.0, -1, 49, 0, false, false, false)
            end
            if IsPedRagdoll(cache.ped) or IsPedDeadOrDying(cache.ped, true) then stopCarry(true) break end
            Wait(0)
        end
    end)
end

local function casualtyOptions(scene, c)
    return {
        {
            name = 'rsvx_fire_cas_carry', icon = 'fa-solid fa-person-carry-box', label = 'Rescue casualty (fireman carry)', distance = 2.5,
            canInteract = function()
                local cur = casById(Scenes[scene.id] or scene, c.id)
                return FR.onDuty and cur and cur.state == 'trapped' and scene.kind == 'fire' and not FR.carrying
            end,
            onSelect = function() carry(Scenes[scene.id], casById(Scenes[scene.id], c.id)) end,
        },
        {
            name = 'rsvx_fire_cas_check', icon = 'fa-solid fa-heart-pulse', label = 'Check casualty', distance = 2.5,
            canInteract = function() return FR.onDuty or FR.IsAmbulance() end,
            onSelect = function()
                local cur = casById(Scenes[scene.id], c.id)
                if cur then FR.Notify(('Casualty %s - %s, condition %d%%, entrapment: %s'):format(cur.id, cur.state, cur.condition, cur.entrap or 'none'), 'inform', 8000) end
            end,
        },
        {
            name = 'rsvx_fire_cas_handover', icon = 'fa-solid fa-truck-medical', label = 'Hand over casualty to ambulance', distance = 3.0,
            canInteract = function()
                local cur = casById(Scenes[scene.id] or scene, c.id)
                return cur and cur.state == 'rescued' and (FR.onDuty or FR.IsAmbulance())
            end,
            onSelect = function()
                local ok, err = lib.callback.await('rsvx_fire:casualty:handover', false, scene.id, c.id)
                FR.Notify(ok and L('handover_done') or err or 'Unable', ok and 'success' or 'error')
            end,
        },
    }
end

-- Incident operations point ------------------------------------------------------

local function operationsMenu(scene)
    scene = Scenes[scene.id]
    if not scene then return end
    local opts = {}
    opts[#opts + 1] = {
        title = scene.eco and ('BA entry control: %s'):format(scene.eco.name) or 'Set up BA entry control here', icon = 'clipboard-user', disabled = scene.eco ~= nil,
        onSelect = function()
            local ok, err = lib.callback.await('rsvx_fire:ba:eco', false, scene.id)
            FR.Notify(ok and 'Entry control point established.' or err or 'Unable', ok and 'success' or 'error')
        end,
    }
    for _, op in ipairs(scene.operations or {}) do
        local o = Config.Operations[op]
        local done = scene.isolated and scene.isolated[op == 'isolate_power' and 'power' or 'gas']
        opts[#opts + 1] = {
            title = o.label, icon = done and 'check' or 'plug-circle-xmark', disabled = done,
            onSelect = function()
                local ok = FR.Timed('rsvx_fire:incident:operation', 'rsvx_fire:incident:operationDone', o.label, { 'mini@repair', 'fixing_a_ped' }, scene.id, op)
                if ok then FR.Notify(o.label .. ' - complete', 'success') end
            end,
        }
    end
    local r = scene.rescue
    if r then
        local spec = Config.Specialist[r.kind]
        if r.finished then
            opts[#opts + 1] = { title = spec.label .. ': procedure complete', icon = 'check', disabled = true }
        else
            local st = spec.stages[r.stage]
            local req = {}
            if st.item then req[#req + 1] = Config.ItemLabels[st.item] end
            if st.uniform then req[#req + 1] = st.uniform .. ' PPE' end
            if st.ba then req[#req + 1] = 'BA' end
            if st.helpers then req[#req + 1] = st.helpers .. ' crew' end
            opts[#opts + 1] = {
                title = ('Stage %d/%d: %s'):format(r.stage, r.total, st.label), icon = 'person-drowning',
                description = #req > 0 and ('Requires: ' .. table.concat(req, ', ')) or nil,
                onSelect = function()
                    local ok = FR.Timed('rsvx_fire:spec:begin', 'rsvx_fire:spec:complete', st.label, { anim = { 'amb@world_human_hammering@male@base', 'base' }, prop = Config.PropForItem[st.item] }, scene.id)
                    if ok then FR.Notify(L('stage_done', st.label), 'success') end
                end,
            }
        end
    end
    opts[#opts + 1] = { title = 'Open incident on MDT', icon = 'tablet-screen-button', onSelect = function() FR.OpenMDT({ view = 'incident', id = scene.id }) end }
    lib.registerContext({ id = 'rsvx_fire_ops', title = ('%s - %s'):format(scene.ref, scene.label), options = opts })
    lib.showContext('rsvx_fire_ops')
end

local function buildTargets(scene)
    clearTargets(scene.id)
    local t = { zones = {}, ents = {} }
    targets[scene.id] = t
    local c = scene.coords
    t.zones[#t.zones + 1] = exports.ox_target:addSphereZone({
        coords = vec3(c.x, c.y, c.z), radius = 3.0, debug = Config.DebugZones,
        options = { { name = 'rsvx_fire_ops', icon = 'fa-solid fa-helmet-safety', label = 'Incident operations', canInteract = function() return FR.onDuty end, onSelect = function() operationsMenu(scene) end } },
    })
    if scene.eco then
        t.zones[#t.zones + 1] = exports.ox_target:addSphereZone({ coords = vec3(scene.eco.x, scene.eco.y, scene.eco.z), radius = Config.BA.ecoRadius, debug = Config.DebugZones, options = FR.EcoOptions(scene) })
    end
    for key, v in pairs(scene.vehicles or {}) do
        if v.net then
            local names = { 'rsvx_fire_rtc' }
            exports.ox_target:addEntity(v.net, { {
                name = 'rsvx_fire_rtc', icon = 'fa-solid fa-car-burst', label = 'Rescue operations', distance = 3.5,
                canInteract = function() return FR.onDuty end,
                onSelect = function() vehicleMenu(Scenes[scene.id], key) end,
            } })
            t.ents[#t.ents + 1] = { net = v.net, names = names }
        end
    end
    for _, cas in ipairs(scene.casualties or {}) do
        if cas.net then
            local opts = casualtyOptions(scene, cas)
            local names = {}
            for _, o in ipairs(opts) do names[#names + 1] = o.name end
            exports.ox_target:addEntity(cas.net, opts)
            t.ents[#t.ents + 1] = { net = cas.net, names = names }
        end
    end
end

RegisterNetEvent('rsvx_fire:client:scene', function(scene)
    Scenes[scene.id] = scene
    buildTargets(scene)
end)

RegisterNetEvent('rsvx_fire:client:sceneRemove', function(id)
    clearTargets(id)
    Scenes[id] = nil
    if FR.carrying and FR.carrying.incId == id then stopCarry(false) end
    FR.baCommitted[id] = nil
end)

-- Entity owners apply wreck and casualty visuals from state bags -------------------

local function applyWreck(veh, bag, net)
    if not deformed[net] then
        deformed[net] = true
        for _ = 1, 6 do
            SetVehicleDamage(veh, math.random(-10, 10) / 10, math.random(-20, 20) / 10, 0.2, 400.0, 150.0, true)
        end
        SetVehicleEngineHealth(veh, 50.0)
        SetVehicleUndriveable(veh, true)
        if bag.roll and bag.roll ~= 0 then
            local r = GetEntityRotation(veh, 2)
            SetEntityRotation(veh, bag.roll, r.y, r.z, 2, true)
        else
            SetVehicleOnGroundProperly(veh)
        end
    end
    if bag.glass then
        for i = 0, 7 do SmashVehicleWindow(veh, i) end
        RemoveVehicleWindow(veh, 6)
        RemoveVehicleWindow(veh, 7)
    end
    for i = 0, 3 do
        if bag.doors and bag.doors['d' .. i] and not IsVehicleDoorDamaged(veh, i) then SetVehicleDoorBroken(veh, i, false) end
    end
    if bag.roof then
        for i = 0, 5 do if not IsVehicleDoorDamaged(veh, i) then SetVehicleDoorBroken(veh, i, false) end end
    end
    if bag.leak then SetVehiclePetrolTankHealth(veh, 300.0) end
end

local lying = { 'combat@damage@writhe', 'writhe_loop' }

local function applyCasualty(ped, bag)
    SetBlockingOfNonTemporaryEvents(ped, true)
    SetPedKeepTask(ped, true)
    if bag.state == 'deceased' then
        SetEntityHealth(ped, 0)
        return
    end
    if bag.state == 'carried' or bag.state == 'handed' then return end
    if bag.state == 'entrapped' then
        SetPedCanBeDraggedOut(ped, false)
        return
    end
    if bag.extricate then
        local veh = FR.NetEntity(bag.extricate)
        if veh ~= 0 and IsPedInVehicle(ped, veh, false) then
            TaskLeaveVehicle(ped, veh, 256)
            local timeout = GetGameTimer() + 8000
            while IsPedInAnyVehicle(ped, false) and GetGameTimer() < timeout do Wait(200) end
        end
    end
    if bag.state == 'freeing' and bag.target then
        local t = bag.target
        if bag.finish == 'lower' then
            local from = GetEntityCoords(ped)
            local found, gz = GetGroundZFor_3dCoord(t.x, t.y, t.z + 2.0, false)
            local endZ = found and gz or t.z
            FreezeEntityPosition(ped, true)
            for i = 1, 60 do
                local f = i / 60
                SetEntityCoordsNoOffset(ped, from.x + (t.x - from.x) * f, from.y + (t.y - from.y) * f, from.z + (endZ - from.z) * f, false, false, false)
                Wait(150)
            end
            FreezeEntityPosition(ped, false)
        else
            TaskGoToCoordAnyMeans(ped, t.x, t.y, t.z, 1.2, 0, false, 786603, 0xbf800000)
        end
        return
    end
    if bag.place then
        local p = bag.place
        if #(GetEntityCoords(ped) - vec3(p.x, p.y, p.z)) > 1.5 then
            TaskGoStraightToCoord(ped, p.x, p.y, p.z, 1.0, 8000, 0.0, 0.5)
            local timeout = GetGameTimer() + 8000
            while #(GetEntityCoords(ped) - vec3(p.x, p.y, p.z)) > 1.5 and GetGameTimer() < timeout do Wait(200) end
        end
    end
    if bag.animal then
        TaskStandStill(ped, -1)
        return
    end
    if not IsEntityInWater(ped) then
        lib.requestAnimDict(lying[1])
        TaskPlayAnim(ped, lying[1], lying[2], 8.0, -8.0, -1, 1, 0, false, false, false)
    end
end

CreateThread(function()
    while true do
        Wait(2000)
        for _, scene in pairs(Scenes) do
            for _, v in pairs(scene.vehicles or {}) do
                local e = FR.NetEntity(v.net)
                if e ~= 0 and FR.OwnsEntity(e) then
                    local bag = Entity(e).state.rsvxWreck
                    local s = bag and sig(bag)
                    if bag and applied[v.net] ~= s then
                        applied[v.net] = s
                        applyWreck(e, bag, v.net)
                    end
                end
            end
            for _, c in ipairs(scene.casualties or {}) do
                local e = FR.NetEntity(c.net)
                if e ~= 0 and FR.OwnsEntity(e) and not (FR.carrying and FR.carrying.ped == e) then
                    local bag = Entity(e).state.rsvxCasualty
                    local s = bag and sig(bag)
                    if bag and applied[c.net] ~= s then
                        applied[c.net] = s
                        CreateThread(function() applyCasualty(e, bag) end)
                    end
                end
            end
        end
    end
end)

AddEventHandler('rsvx_fire:client:offDuty', function()
    stopCarry(false)
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    stopCarry(false)
    for id in pairs(targets) do clearTargets(id) end
end)
