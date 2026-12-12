local inConfig = {}
local draft = nil -- { kind = 'station'|'hose', ... }

local POINTS = {
    { key = 'duty', label = 'Clock-in terminal' },
    { key = 'equipment', label = 'Equipment locker' },
    { key = 'uniform', label = 'Uniform locker' },
    { key = 'baService', label = 'BA servicing' },
    { key = 'training', label = 'Training room' },
    { key = 'noticeboard', label = 'Noticeboard' },
    { garage = 'menu', label = 'Appliance bay menu' },
    { garage = 'returnPoint', label = 'Appliance return point' },
    { garage = 'refill', label = 'Tank refill point' },
}

local function text3d(c, s)
    SetDrawOrigin(c.x, c.y, c.z, 0)
    SetTextScale(0.32, 0.32)
    SetTextFont(4)
    SetTextCentre(true)
    SetTextColour(255, 255, 255, 235)
    SetTextOutline()
    BeginTextCommandDisplayText('STRING')
    AddTextComponentSubstringPlayerName(s)
    EndTextCommandDisplayText(0.0, 0.0)
    ClearDrawOrigin()
end

local function ray(range, ignore)
    local from = GetGameplayCamCoord()
    local to = from + FR.RotToDir(GetGameplayCamRot(2)) * range
    local h = StartExpensiveSynchronousShapeTestLosProbe(from.x, from.y, from.z, to.x, to.y, to.z, -1, ignore, 7)
    local _, hit, coords, _, entity = GetShapeTestResult(h)
    return hit == 1 and coords or nil, entity
end

-- Aim with the camera and confirm. Returns coords (and heading) or nil.
local function place(label, opts)
    opts = opts or {}
    local heading = GetEntityHeading(cache.ped)
    lib.showTextUI(('**Placing: %s**  \n[E] place here  \n[G] place at my feet%s  \n[Backspace] cancel'):format(label, opts.heading and '  \n[Scroll] rotate' or ''))
    local result
    while true do
        for _, c in ipairs({ 14, 15, 16, 17, 24, 25, 37, 177, 200 }) do DisableControlAction(0, c, true) end
        local hit, entity = ray(opts.vehicle and 15.0 or 40.0, cache.ped)
        if opts.vehicle and entity ~= opts.vehicle then hit = nil end
        if opts.heading then
            if IsDisabledControlPressed(0, 15) then heading = (heading + 3.0) % 360 end
            if IsDisabledControlPressed(0, 14) then heading = (heading - 3.0) % 360 end
        end
        if hit then
            if opts.heading then
                DrawMarker(36, hit.x, hit.y, hit.z + 1.0, 0, 0, 0, 0.0, 0.0, heading, 2.0, 2.0, 2.0, 222, 2, 15, 200, false, false, 2, false, nil, nil, false)
            end
            DrawMarker(28, hit.x, hit.y, hit.z, 0, 0, 0, 0, 0, 0, 0.18, 0.18, 0.18, 222, 2, 15, 230, false, false, 2, false, nil, nil, false)
            if IsControlJustPressed(0, 38) then result = hit break end
        end
        if not opts.vehicle and IsControlJustPressed(0, 47) then
            local p = GetEntityCoords(cache.ped)
            result, heading = vec3(p.x, p.y, p.z - 0.95), GetEntityHeading(cache.ped)
            break
        end
        if IsDisabledControlJustPressed(0, 177) or IsDisabledControlJustPressed(0, 200) then break end
        Wait(0)
    end
    lib.hideTextUI()
    Wait(100)
    if result and opts.heading then return result, heading end
    return result
end

local function markers()
    CreateThread(function()
        while draft do
            if draft.kind == 'station' then
                local d = draft.data
                for _, p in ipairs(POINTS) do
                    local c = p.key and d[p.key] or d.garage[p.garage]
                    if c then
                        DrawMarker(28, c.x, c.y, c.z + 0.1, 0, 0, 0, 0, 0, 0, 0.25, 0.25, 0.25, 222, 2, 15, 200, false, false, 2, false, nil, nil, false)
                        text3d(vec3(c.x, c.y, c.z + 0.45), p.label)
                    end
                end
                if d.garage.returnPoint then
                    local r = d.garage.returnPoint
                    DrawMarker(1, r.x, r.y, r.z - 1.0, 0, 0, 0, 0, 0, 0, d.garage.returnRadius * 2, d.garage.returnRadius * 2, 0.6, 222, 2, 15, 50, false, false, 2, false, nil, nil, false)
                end
                for _, kind in ipairs({ 'lights', 'speakers' }) do
                    for i, c in ipairs(d.alarm and d.alarm[kind] or {}) do
                        DrawMarker(28, c.x, c.y, c.z, 0, 0, 0, 0, 0, 0, 0.2, 0.2, 0.2, 229, 56, 59, 200, false, false, 2, false, nil, nil, false)
                        text3d(vec3(c.x, c.y, c.z + 0.35), (kind == 'lights' and 'Alarm light ' or 'Alarm speaker ') .. i)
                    end
                end
                for i, sp in ipairs(d.garage.spawns) do
                    DrawMarker(36, sp.x, sp.y, sp.z + 1.0, 0, 0, 0, 0.0, 0.0, sp.w, 2.0, 2.0, 2.0, 255, 255, 255, 160, false, false, 2, false, nil, nil, false)
                    text3d(vec3(sp.x, sp.y, sp.z + 2.4), 'Bay ' .. i)
                end
            elseif DoesEntityExist(draft.veh) then
                local function show(off, label, col)
                    local c = GetOffsetFromEntityInWorldCoords(draft.veh, off.x, off.y, off.z)
                    DrawMarker(28, c.x, c.y, c.z, 0, 0, 0, 0, 0, 0, 0.15, 0.15, 0.15, col[1], col[2], col[3], 230, false, false, 2, false, nil, nil, false)
                    text3d(vec3(c.x, c.y, c.z + 0.3), label)
                end
                local hp = draft.data
                for i, o in ipairs(hp.outlets) do show(o, 'Outlet ' .. i, { 222, 2, 15 }) end
                if hp.reel then show(hp.reel, 'Hose reel', { 59, 130, 246 }) end
                if hp.inlet then show(hp.inlet, 'Hydrant inlet', { 34, 197, 94 }) end
                if hp.monitor then show(hp.monitor, 'Monitor', { 239, 68, 68 }) end
                if hp.panel then show(hp.panel, 'Pump control panel', { 240, 165, 0 }) end
                if hp.locker then show(hp.locker, 'Equipment lockers', { 255, 255, 255 }) end
                if hp.transfer then show(hp.transfer, 'Water transfer outlet', { 61, 139, 253 }) end
            end
            Wait(0)
        end
    end)
end

local function discard()
    if draft then FR.Notify('Editor closed - unsaved changes discarded.') end
    draft = nil
end

local function fmt(c) return c and ('%.1f, %.1f, %.1f'):format(c.x, c.y, c.z) or 'Not placed' end

local stationMenu

local function baysMenu()
    local d = draft.data
    local opts = {
        {
            title = 'Add appliance bay', icon = 'plus', description = 'Aim where the appliance should spawn and rotate with the scroll wheel',
            onSelect = function()
                local c, h = place('Appliance bay', { heading = true })
                if c then d.garage.spawns[#d.garage.spawns + 1] = vec4(c.x, c.y, c.z + 0.5, h) end
                baysMenu()
            end,
        },
    }
    for i, sp in ipairs(d.garage.spawns) do
        opts[#opts + 1] = {
            title = 'Bay ' .. i, description = ('%s - heading %d. Select to remove.'):format(fmt(sp), math.floor(sp.w)), icon = 'truck-front',
            onSelect = function()
                table.remove(d.garage.spawns, i)
                baysMenu()
            end,
        }
    end
    lib.registerContext({ id = 'rsvx_fire_ed_bays', title = 'Appliance bays', menu = 'rsvx_fire_ed_station', onBack = function() stationMenu() end, onExit = discard, options = opts })
    lib.showContext('rsvx_fire_ed_bays')
end

local function alarmMenu(kind, label)
    local d = draft.data
    d.alarm = d.alarm or { lights = {}, speakers = {} }
    local list = d.alarm[kind]
    local opts = {
        {
            title = 'Add ' .. label:lower(), icon = 'plus', description = 'Aim where it should be and press E',
            onSelect = function()
                local c = place(label)
                if c then list[#list + 1] = c end
                alarmMenu(kind, label)
            end,
        },
    }
    for i, c in ipairs(list) do
        opts[#opts + 1] = { title = label .. ' ' .. i, description = fmt(c) .. ' - select to remove', icon = kind == 'lights' and 'lightbulb' or 'volume-high', onSelect = function() table.remove(list, i) alarmMenu(kind, label) end }
    end
    lib.registerContext({ id = 'rsvx_fire_ed_alarm', title = 'Turnout alarm - ' .. label:lower() .. 's', menu = 'rsvx_fire_ed_station', onBack = function() stationMenu() end, onExit = discard, options = opts })
    lib.showContext('rsvx_fire_ed_alarm')
end

local function details()
    local d = draft.data
    local depts = {}
    for job, dep in pairs(Config.Departments) do depts[#depts + 1] = { value = job, label = dep.label } end
    local input = lib.inputDialog('Station details', {
        { type = 'input', label = 'Name', default = d.label, required = true, max = 60 },
        { type = 'select', label = 'Department', options = depts, default = d.department, required = true },
        { type = 'number', label = 'Radio channel (0 = none)', default = d.radio or 0, min = 0 },
        { type = 'number', label = 'Blip sprite', default = d.blip.sprite or 436, min = 1 },
        { type = 'number', label = 'Blip colour', default = d.blip.colour or 1, min = 0, max = 85 },
        { type = 'number', label = 'Return area radius (m)', default = d.garage.returnRadius or 12, min = 3, max = 40 },
    })
    if input then
        d.label, d.department, d.radio = input[1], input[2], input[3]
        d.blip.sprite, d.blip.colour, d.garage.returnRadius = input[4], input[5], input[6]
    end
end

stationMenu = function()
    local d = draft.data
    local opts = {
        { title = d.label or 'Unnamed station', description = ('ID: %s - %s'):format(draft.id, Config.Departments[d.department] and Config.Departments[d.department].label or 'no department'), icon = 'pen', onSelect = function() details() stationMenu() end },
    }
    for _, p in ipairs(POINTS) do
        local c = p.key and d[p.key] or d.garage[p.garage]
        opts[#opts + 1] = {
            title = p.label, description = fmt(c), icon = c and 'location-dot' or 'circle-exclamation',
            onSelect = function()
                local hit = place(p.label)
                if hit then
                    if p.key then d[p.key] = hit else d.garage[p.garage] = hit end
                    if p.key == 'duty' then d.blip.coords = hit end
                end
                stationMenu()
            end,
        }
    end
    opts[#opts + 1] = { title = ('Appliance bays (%d)'):format(#d.garage.spawns), icon = 'warehouse', onSelect = baysMenu }
    d.alarm = d.alarm or { lights = {}, speakers = {} }
    opts[#opts + 1] = { title = ('Turnout alarm lights (%d)'):format(#d.alarm.lights), description = 'Flash red when this station is turned out', icon = 'lightbulb', onSelect = function() alarmMenu('lights', 'Alarm light') end }
    opts[#opts + 1] = { title = ('Turnout alarm speakers (%d)'):format(#d.alarm.speakers), description = 'Where the alert tones are heard from', icon = 'volume-high', onSelect = function() alarmMenu('speakers', 'Alarm speaker') end }
    opts[#opts + 1] = {
        title = 'Save station', icon = 'floppy-disk',
        onSelect = function()
            local ok, err = lib.callback.await('rsvx_fire:editor:saveStation', false, draft.id, Utils.ToPlain(d))
            if not ok then
                FR.Notify(err or 'Not saved.', 'error')
                return stationMenu()
            end
            FR.Notify(('%s saved and live.'):format(d.label), 'success')
            draft = nil
        end,
    }
    if Config.Stations[draft.id] then
        opts[#opts + 1] = {
            title = 'Delete station', icon = 'trash',
            onSelect = function()
                if lib.alertDialog({ header = 'Delete station?', content = ('Remove %s from the server.'):format(d.label), cancel = true }) ~= 'confirm' then return stationMenu() end
                lib.callback.await('rsvx_fire:editor:deleteStation', false, draft.id, false)
                FR.Notify('Station deleted.', 'success')
                draft = nil
            end,
        }
    end
    if inConfig[draft.id] then
        opts[#opts + 1] = {
            title = 'Revert to config file', icon = 'rotate-left',
            onSelect = function()
                lib.callback.await('rsvx_fire:editor:deleteStation', false, draft.id, true)
                FR.Notify('Station reverted to config/stations.lua.', 'success')
                draft = nil
            end,
        }
    end
    opts[#opts + 1] = { title = 'Discard changes', icon = 'xmark', onSelect = function() draft = nil end }
    lib.registerContext({ id = 'rsvx_fire_ed_station', title = 'Station editor', options = opts, onExit = discard })
    lib.showContext('rsvx_fire_ed_station')
end

local function editStation(id)
    local src = Config.Stations[id]
    local data = src and Utils.FromPlain(Utils.ToPlain(src)) or {
        label = nil, department = next(Config.Departments), radio = 0,
        blip = { sprite = 436, colour = 1, scale = 0.8 },
        garage = { returnRadius = 12.0, spawns = {} },
    }
    data.garage = data.garage or { returnRadius = 12.0, spawns = {} }
    data.garage.spawns = data.garage.spawns or {}
    data.blip = data.blip or { sprite = 436, colour = 1, scale = 0.8 }
    local wasEditing = draft ~= nil
    draft = { kind = 'station', id = id, data = data }
    if not wasEditing then markers() end
    stationMenu()
end

-- Hose points -------------------------------------------------------------------

local function applianceModel(veh)
    local hash = GetEntityModel(veh)
    for _, a in pairs(Config.Appliances) do
        if joaat(a.model) == hash then return a.model:lower() end
    end
end

local hoseMenu

local function placeOnVehicle(label)
    local hit = place(label, { vehicle = draft.veh })
    return hit and GetOffsetFromEntityGivenWorldCoords(draft.veh, hit.x, hit.y, hit.z)
end

hoseMenu = function()
    local hp = draft.data
    local opts = {
        {
            title = 'Add hose outlet', icon = 'plus', description = 'Aim at the outlet on the vehicle body',
            onSelect = function()
                local o = placeOnVehicle('Hose outlet')
                if o then hp.outlets[#hp.outlets + 1] = o end
                hoseMenu()
            end,
        },
    }
    for i, o in ipairs(hp.outlets) do
        opts[#opts + 1] = { title = 'Outlet ' .. i, description = 'Select to remove', icon = 'circle-dot', onSelect = function() table.remove(hp.outlets, i) hoseMenu() end }
    end
    local singles = { { 'panel', 'Pump control panel' }, { 'locker', 'Equipment lockers' }, { 'reel', 'Hose reel' }, { 'inlet', 'Hydrant / supply inlet' }, { 'transfer', 'Water transfer outlet (tankers)' }, { 'monitor', 'Monitor' } }
    for _, s in ipairs(singles) do
        local key, label = s[1], s[2]
        opts[#opts + 1] = {
            title = label, description = hp[key] and 'Placed - select to move, or clear below' or 'Not placed (whole vehicle)', icon = hp[key] and 'location-dot' or 'circle-exclamation',
            onSelect = function()
                local o = placeOnVehicle(label)
                if o and key == 'monitor' then
                    local input = lib.inputDialog('Monitor height', { { type = 'number', label = 'Metres above this point (for raised platforms)', default = 0, min = 0, max = 35 } })
                    o = vec3(o.x, o.y, o.z + (input and input[1] or 0))
                end
                if o then hp[key] = o end
                hoseMenu()
            end,
        }
        if hp[key] then
            opts[#opts + 1] = { title = 'Clear ' .. label:lower(), icon = 'eraser', onSelect = function() hp[key] = nil hoseMenu() end }
        end
    end
    opts[#opts + 1] = {
        title = 'Save vehicle points', icon = 'floppy-disk',
        onSelect = function()
            local ok, err = lib.callback.await('rsvx_fire:editor:saveHosePoints', false, draft.model, Utils.ToPlain(hp))
            FR.Notify(ok and ('Vehicle points saved for %s.'):format(draft.model) or err or 'Not saved.', ok and 'success' or 'error')
            if ok then draft = nil else hoseMenu() end
        end,
    }
    opts[#opts + 1] = { title = 'Discard changes', icon = 'xmark', onSelect = function() draft = nil end }
    lib.registerContext({ id = 'rsvx_fire_ed_hose', title = ('Vehicle points - %s'):format(draft.model), options = opts, onExit = discard })
    lib.showContext('rsvx_fire_ed_hose')
end

local function editHosePoints()
    local pos = GetEntityCoords(cache.ped)
    local best, bd
    for _, v in ipairs(GetGamePool('CVehicle')) do
        local d = #(GetEntityCoords(v) - pos)
        if d < 10.0 and applianceModel(v) and (not bd or d < bd) then best, bd = v, d end
    end
    if not best then return FR.Notify('Stand next to a configured appliance model.', 'error') end
    local model = applianceModel(best)
    local saved = (GlobalState.rsvxFireHosePoints or {})[model]
    local data = saved and Utils.FromPlain(saved) or {}
    data.outlets = data.outlets or {}
    local wasEditing = draft ~= nil
    draft = { kind = 'hose', veh = best, model = model, data = data }
    if not wasEditing then markers() end
    hoseMenu()
end

RegisterCommand('fireeditor', function()
    local ok, info = lib.callback.await('rsvx_fire:editor:open', false)
    if not ok then return FR.Notify(L('no_permission'), 'error') end
    inConfig = info.inConfig
    local opts = {
        {
            title = 'New station', icon = 'plus',
            onSelect = function()
                local input = lib.inputDialog('New station', { { type = 'input', label = 'Station ID (letters, numbers, _)', required = true, max = 30 } })
                local id = input and input[1]:lower():gsub('[^%w_]', '_')
                if not id then return end
                if Config.Stations[id] then return FR.Notify('That ID is already in use.', 'error') end
                editStation(id)
            end,
        },
        { title = 'Vehicle points for nearest appliance', description = 'Pump panel, lockers, outlets, reel, inlet, transfer, monitor', icon = 'truck-droplet', onSelect = editHosePoints },
    }
    local list = {}
    for id, st in pairs(Config.Stations) do list[#list + 1] = { id = id, label = st.label } end
    table.sort(list, function(a, b) return a.label < b.label end)
    for _, s in ipairs(list) do
        opts[#opts + 1] = { title = s.label, description = s.id .. (inConfig[s.id] and '' or ' (created in game)'), icon = 'building', onSelect = function() editStation(s.id) end }
    end
    lib.registerContext({ id = 'rsvx_fire_ed', title = 'Fire service editor', options = opts })
    lib.showContext('rsvx_fire_ed')
end, false)

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() and draft then
        draft = nil
        lib.hideTextUI()
    end
end)
