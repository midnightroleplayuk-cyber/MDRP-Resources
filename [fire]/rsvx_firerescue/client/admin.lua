-- /fireadmin: set the whole job up in game. Everything saves to MySQL and goes live straight away.
local S

local function refresh()
    local ok, data = lib.callback.await('rsvx_fire:admin:open', false)
    if not ok then return false end
    S = data
    return true
end

local function result(ok, err, msg)
    FR.Notify(ok and msg or err or 'Not saved.', ok and 'success' or 'error')
    return ok
end

local mainMenu

-- Job and grades -------------------------------------------------------------------

local function gradesMenu(job)
    local opts = {
        {
            title = 'Job details', icon = 'id-card', description = ('%s (%s) - prefix %s'):format(job.label, job.name, job.refPrefix),
            onSelect = function()
                local i = lib.inputDialog('Job details', {
                    { type = 'input', label = 'Job name (Qbox)', description = 'Lowercase, e.g. fire', default = job.name, required = true, max = 30 },
                    { type = 'input', label = 'Label', default = job.label, required = true, max = 60 },
                    { type = 'input', label = 'Short name', default = job.short, max = 10 },
                    { type = 'input', label = 'Incident reference prefix', default = job.refPrefix, max = 6 },
                    { type = 'checkbox', label = 'Keep other fire departments', checked = job.keepOthers },
                })
                if i then job.name, job.label, job.short, job.refPrefix, job.keepOthers = i[1]:lower(), i[2], i[3], i[4], i[5] end
                gradesMenu(job)
            end,
        },
        {
            title = 'Add grade', icon = 'plus',
            onSelect = function()
                local i = lib.inputDialog('New grade ' .. #job.grades, {
                    { type = 'input', label = 'Name', required = true, max = 40 },
                    { type = 'number', label = 'Pay per paycheck', default = 0, min = 0 },
                    { type = 'checkbox', label = 'Boss (manages staff and society funds)' },
                })
                if i then job.grades[#job.grades + 1] = { name = i[1], payment = i[2], isboss = i[3] } end
                gradesMenu(job)
            end,
        },
    }
    for idx, g in ipairs(job.grades) do
        opts[#opts + 1] = {
            title = ('%d  %s'):format(idx - 1, g.name), icon = g.isboss and 'crown' or 'user',
            description = ('Pay %s%s'):format(g.payment or 0, g.isboss and ' - boss' or ''),
            onSelect = function()
                local i = lib.inputDialog('Grade ' .. (idx - 1), {
                    { type = 'input', label = 'Name', default = g.name, required = true, max = 40 },
                    { type = 'number', label = 'Pay per paycheck', default = g.payment or 0, min = 0 },
                    { type = 'checkbox', label = 'Boss', checked = g.isboss },
                    { type = 'checkbox', label = 'Remove this grade' },
                })
                if i then
                    if i[4] then table.remove(job.grades, idx) else g.name, g.payment, g.isboss = i[1], i[2], i[3] end
                end
                gradesMenu(job)
            end,
        }
    end
    opts[#opts + 1] = {
        title = S.jobExists and 'Save job to Qbox' or 'Create job in Qbox', icon = 'floppy-disk',
        description = 'Writes qbx_core/shared/jobs.lua and updates permissions here. Grade numbers match Config.Permissions.',
        onSelect = function()
            local ok, err = lib.callback.await('rsvx_fire:admin:saveJob', false, job)
            if result(ok, err, ('%s saved. Players may need to relog to see grade changes.'):format(job.label)) then refresh() end
            mainMenu()
        end,
    }
    lib.registerContext({ id = 'rsvx_fire_adm_job', title = 'Job setup', menu = 'rsvx_fire_adm', onBack = function() mainMenu() end, options = opts })
    lib.showContext('rsvx_fire_adm_job')
end

local function jobSetup()
    local name, d = next(S.departments)
    local job = { name = name, label = d.label, short = d.short, refPrefix = d.refPrefix, grades = {} }
    for i, g in ipairs(S.grades) do job.grades[i] = { name = g.name, payment = g.payment or 0, isboss = g.isboss or false } end
    gradesMenu(job)
end

-- Appliances ------------------------------------------------------------------------

local CATEGORIES = {
    { value = 'engine', label = 'Pumping appliance' }, { value = 'tender', label = 'Water tender' }, { value = 'tanker', label = 'Water tanker (bulk transfer)' },
    { value = 'aerial', label = 'Aerial ladder / platform' }, { value = 'rescue', label = 'Rescue unit' }, { value = 'technical', label = 'Technical rescue' },
    { value = 'hazmat', label = 'Hazmat unit' }, { value = 'command', label = 'Command unit' }, { value = 'wildfire', label = 'Wildfire unit' },
}

local function stockText(stock)
    local t = {}
    for item, n in pairs(stock or {}) do t[#t + 1] = ('%s=%d'):format(item, n) end
    table.sort(t)
    return table.concat(t, ', ')
end

local function parseStock(s)
    local out = {}
    for item, n in (s or ''):gmatch('([%w_]+)%s*=%s*(%d+)') do out[item] = tonumber(n) end
    return out
end

local appliancesMenu

local function editAppliance(key, a)
    a = a or { label = '', model = '', category = 'engine', minGrade = 0, water = 1800, foam = 200, hoses = 6, reels = true, pumpPressure = 7.0, stations = {}, stock = {}, livery = 0, extras = {} }
    local extras = {}
    for id, on in pairs(a.extras or {}) do if on then extras[#extras + 1] = id end end
    local m = a.monitor
    local i = lib.inputDialog(('Appliance: %s'):format(key), {
        { type = 'input', label = 'Label', default = a.label, required = true },
        { type = 'input', label = 'Vehicle model (spawn name)', default = a.model, required = true },
        { type = 'select', label = 'Type', options = CATEGORIES, default = a.category, required = true },
        { type = 'number', label = 'Water tank (L, 0 = none)', default = a.water, min = 0 },
        { type = 'number', label = 'Foam tank (L)', default = a.foam, min = 0 },
        { type = 'number', label = 'Hose lengths carried', default = a.hoses, min = 0 },
        { type = 'checkbox', label = 'Hose reels', checked = a.reels },
        { type = 'number', label = 'Pump pressure (bar, 0 = no pump)', default = a.pumpPressure, min = 0, max = 15, precision = 1, step = 0.5 },
        { type = 'checkbox', label = 'Monitor fitted', checked = m ~= nil },
        { type = 'number', label = 'Monitor height (m)', default = m and m.height or 3.0, min = 0, max = 40, precision = 1 },
        { type = 'number', label = 'Monitor range (m)', default = m and m.range or 40, min = 5, max = 80 },
        { type = 'checkbox', label = 'Monitor needs a hydrant or tanker supply', checked = m and m.needsFeed },
        { type = 'number', label = 'Minimum grade', default = a.minGrade, min = 0 },
        { type = 'multi-select', label = 'Stations', options = S.stations, default = a.stations },
        { type = 'input', label = 'Locker stock (item=count, ...)', default = stockText(a.stock) },
        { type = 'number', label = 'Livery', default = a.livery or 0, min = 0 },
        { type = 'input', label = 'Extras on (comma separated ids)', default = table.concat(extras, ',') },
    })
    if not i then return appliancesMenu() end
    local ex = {}
    for id in (i[17] or ''):gmatch('%d+') do ex[id] = true end
    local data = {
        label = i[1], model = i[2], category = i[3], water = i[4], foam = i[5], hoses = i[6], reels = i[7], pumpPressure = i[8],
        monitor = i[9] and { enabled = true, height = i[10], range = i[11], flow = m and m.flow or 2.0, needsFeed = i[12] } or nil,
        minGrade = i[13], stations = i[14] or {}, stock = parseStock(i[15]), livery = i[16], extras = ex,
    }
    local ok, err = lib.callback.await('rsvx_fire:admin:saveAppliance', false, key, data)
    if result(ok, err, ('%s saved. Set its pump panel, lockers and hose points with "Vehicle points".'):format(data.label)) then refresh() end
    appliancesMenu()
end

appliancesMenu = function()
    local opts = {
        {
            title = 'Add appliance', icon = 'plus',
            onSelect = function()
                local i = lib.inputDialog('New appliance', { { type = 'input', label = 'Appliance id (letters, numbers, _)', required = true, max = 30 } })
                if not i then return appliancesMenu() end
                local key = i[1]:lower():gsub('[^%w_]', '_')
                if S.appliances[key] then return FR.Notify('That id is already used.', 'error') end
                editAppliance(key)
            end,
        },
        { title = 'Vehicle points for nearest appliance', description = 'Stand next to the vehicle: pump panel, lockers, outlets, reel, inlet, transfer, monitor', icon = 'truck-droplet', onSelect = function() ExecuteCommand('fireeditor') end },
    }
    local keys = {}
    for k in pairs(S.appliances) do keys[#keys + 1] = k end
    table.sort(keys)
    for _, k in ipairs(keys) do
        local a = S.appliances[k]
        opts[#opts + 1] = {
            title = a.label, icon = 'truck-front', description = ('%s - %s - %dL - %s'):format(k, a.model, a.water, table.concat(a.stations, ', ')),
            onSelect = function()
                lib.registerContext({ id = 'rsvx_fire_adm_app1', title = a.label, menu = 'rsvx_fire_adm_app', onBack = appliancesMenu, options = {
                    { title = 'Edit', icon = 'pen', onSelect = function() editAppliance(k, a) end },
                    {
                        title = 'Delete', icon = 'trash',
                        onSelect = function()
                            if lib.alertDialog({ header = 'Delete appliance?', content = ('Remove %s from every station.'):format(a.label), cancel = true }) ~= 'confirm' then return appliancesMenu() end
                            local ok, err = lib.callback.await('rsvx_fire:admin:deleteAppliance', false, k)
                            if result(ok, err, 'Appliance removed.') then refresh() end
                            appliancesMenu()
                        end,
                    },
                } })
                lib.showContext('rsvx_fire_adm_app1')
            end,
        }
    end
    lib.registerContext({ id = 'rsvx_fire_adm_app', title = 'Appliances', menu = 'rsvx_fire_adm', onBack = function() mainMenu() end, options = opts })
    lib.showContext('rsvx_fire_adm_app')
end

-- Hydrants ---------------------------------------------------------------------------

local function aimedEntity()
    local from = GetGameplayCamCoord()
    local to = from + FR.RotToDir(GetGameplayCamRot(2)) * 15.0
    local h = StartExpensiveSynchronousShapeTestLosProbe(from.x, from.y, from.z, to.x, to.y, to.z, 16, cache.ped, 7)
    local _, hit, _, _, entity = GetShapeTestResult(h)
    return hit == 1 and entity ~= 0 and GetEntityType(entity) == 3 and entity or nil
end

local hydrantsMenu

local function saveHydrants(h)
    local ok, err = lib.callback.await('rsvx_fire:admin:saveHydrants', false, h)
    if result(ok, err, 'Hydrants saved.') then refresh() end
    hydrantsMenu()
end

hydrantsMenu = function()
    local h = S.hydrants
    h.models, h.points = h.models or {}, h.points or {}
    local opts = {
        {
            title = 'Add hydrant model I am looking at', icon = 'crosshairs', description = 'Every copy of that prop in the city becomes a hydrant',
            onSelect = function()
                local e = aimedEntity()
                if not e then FR.Notify('Look at the hydrant prop (within 15m).', 'error') return hydrantsMenu() end
                h.models[#h.models + 1] = GetEntityModel(e)
                saveHydrants(h)
            end,
        },
        {
            title = 'Add hydrant point here', icon = 'location-dot', description = 'For underground / pillar hydrants with no prop, or MLO interiors',
            onSelect = function()
                local p = GetEntityCoords(cache.ped)
                h.points[#h.points + 1] = { x = p.x, y = p.y, z = p.z - 0.95 }
                saveHydrants(h)
            end,
        },
        { title = ('Built-in hydrant models: %d'):format(#Config.Water.hydrantModels - #h.models), icon = 'faucet-drip', readOnly = true },
    }
    for idx, m in ipairs(h.models) do
        opts[#opts + 1] = { title = 'Model ' .. tostring(m), description = 'Select to remove', icon = 'cube', onSelect = function() table.remove(h.models, idx) saveHydrants(h) end }
    end
    for idx, p in ipairs(h.points) do
        opts[#opts + 1] = {
            title = ('Hydrant point %d'):format(idx), description = ('%.1f, %.1f, %.1f - select to remove'):format(p.x, p.y, p.z), icon = 'location-dot',
            onSelect = function() table.remove(h.points, idx) saveHydrants(h) end,
        }
    end
    lib.registerContext({ id = 'rsvx_fire_adm_hyd', title = 'Hydrants', menu = 'rsvx_fire_adm', onBack = function() mainMenu() end, options = opts })
    lib.showContext('rsvx_fire_adm_hyd')
end

-- Scheduled calls -----------------------------------------------------------------------

local DAYS = { { value = 1, label = 'Mon' }, { value = 2, label = 'Tue' }, { value = 3, label = 'Wed' }, { value = 4, label = 'Thu' }, { value = 5, label = 'Fri' }, { value = 6, label = 'Sat' }, { value = 7, label = 'Sun' } }
local scheduleMenu

local function saveSchedule(list)
    local ok, err = lib.callback.await('rsvx_fire:admin:saveSchedule', false, list)
    if result(ok, err, 'Scheduled calls saved.') then refresh() end
    scheduleMenu()
end

local function editCall(idx)
    local list = S.schedule
    local e = list[idx] or { type = S.types[1].value, time = '19:00', days = { 1, 2, 3, 4, 5, 6, 7 }, priority = 2, minOnDuty = 1, enabled = true }
    local i = lib.inputDialog(idx and 'Edit scheduled call' or 'New scheduled call', {
        { type = 'select', label = 'Incident type', options = S.types, default = e.type, required = true },
        { type = 'input', label = 'Time (24h, server time)', default = e.time, required = true, placeholder = '19:30' },
        { type = 'multi-select', label = 'Days', options = DAYS, default = e.days, required = true },
        { type = 'select', label = 'Location', options = { { value = 'random', label = 'Random location for that type' }, { value = 'keep', label = 'Keep saved location' }, { value = 'here', label = 'Where I am standing now' } }, default = e.coords and 'keep' or 'random' },
        { type = 'number', label = 'Priority (1 = highest, blank = type default)', default = e.priority, min = 1, max = 4 },
        { type = 'input', label = 'Call details (shown to crews and dispatch)', default = e.description },
        { type = 'number', label = 'Only if at least this many firefighters on duty', default = e.minOnDuty or 0, min = 0 },
        { type = 'checkbox', label = 'Enabled', checked = e.enabled ~= false },
    })
    if not i then return scheduleMenu() end
    local coords = e.coords
    if i[4] == 'random' then coords = nil
    elseif i[4] == 'here' then local p = GetEntityCoords(cache.ped) coords = { x = p.x, y = p.y, z = p.z - 0.95 } end
    local entry = { id = e.id, type = i[1], time = i[2], days = i[3], coords = coords, priority = i[5], description = i[6], minOnDuty = i[7], enabled = i[8] }
    if idx then list[idx] = entry else list[#list + 1] = entry end
    saveSchedule(list)
end

scheduleMenu = function()
    local labels = {}
    for _, t in ipairs(S.types) do labels[t.value] = t.label end
    local opts = { { title = 'Add scheduled call', icon = 'plus', onSelect = function() editCall(nil) end } }
    for idx, e in ipairs(S.schedule) do
        local dn = {}
        for _, d in ipairs(e.days) do dn[#dn + 1] = DAYS[d].label end
        opts[#opts + 1] = {
            title = ('%s  %s'):format(e.time, labels[e.type] or e.type), icon = e.enabled and 'clock' or 'pause',
            description = ('%s - %s%s'):format(table.concat(dn, ' '), e.coords and 'fixed location' or 'random location', e.enabled and '' or ' - disabled'),
            onSelect = function()
                lib.registerContext({ id = 'rsvx_fire_adm_call', title = ('%s %s'):format(e.time, labels[e.type] or e.type), menu = 'rsvx_fire_adm_sched', onBack = scheduleMenu, options = {
                    { title = 'Edit', icon = 'pen', onSelect = function() editCall(idx) end },
                    { title = 'Run now', icon = 'play', onSelect = function()
                        local ok, res = lib.callback.await('rsvx_fire:admin:runScheduled', false, e.id)
                        FR.Notify(ok and ('Created %s'):format(res) or res or 'Unable', ok and 'success' or 'error')
                    end },
                    { title = e.enabled and 'Disable' or 'Enable', icon = e.enabled and 'pause' or 'play', onSelect = function() e.enabled = not e.enabled saveSchedule(S.schedule) end },
                    { title = 'Delete', icon = 'trash', onSelect = function() table.remove(S.schedule, idx) saveSchedule(S.schedule) end },
                } })
                lib.showContext('rsvx_fire_adm_call')
            end,
        }
    end
    lib.registerContext({ id = 'rsvx_fire_adm_sched', title = 'Scheduled calls', menu = 'rsvx_fire_adm', onBack = function() mainMenu() end, options = opts })
    lib.showContext('rsvx_fire_adm_sched')
end

-- Pay, dispatch, alarms, explosions -------------------------------------------------------

local function simple(key, title, fields)
    local cur = S[key]
    local rows = {}
    for _, f in ipairs(fields) do
        rows[#rows + 1] = f.bool and { type = 'checkbox', label = f.label, checked = cur[f.key] }
            or { type = 'number', label = f.label, default = f.get and f.get(cur) or cur[f.key], min = f.min, max = f.max }
    end
    local i = lib.inputDialog(title, rows)
    if not i then return mainMenu() end
    local data = {}
    for n, f in ipairs(fields) do data[f.key] = i[n] end
    local ok, err = lib.callback.await('rsvx_fire:admin:saveSimple', false, key, data)
    if result(ok, err, title .. ' saved.') then refresh() end
    mainMenu()
end

mainMenu = function()
    local name, d = next(S.departments)
    lib.registerContext({ id = 'rsvx_fire_adm', title = 'Fire service admin', options = {
        { title = 'Job and grades', icon = 'id-card', description = ('%s (%s)%s'):format(d.label, name, S.jobExists and '' or ' - not created in Qbox yet'), onSelect = jobSetup },
        { title = 'Stations', icon = 'building', description = 'Clock-in, lockers, bays, alarm lights and speakers', onSelect = function() ExecuteCommand('fireeditor') end },
        { title = 'Appliances', icon = 'truck-front', description = 'Vehicles, tanks, pumps, monitors, stock and stations', onSelect = appliancesMenu },
        { title = 'Scheduled calls', icon = 'clock', description = 'Incidents that come in at set times and days', onSelect = scheduleMenu },
        { title = 'Hydrants', icon = 'faucet-drip', description = 'Extra hydrant models and placed hydrant points', onSelect = hydrantsMenu },
        {
            title = 'Pay', icon = 'sterling-sign', description = 'Crew pay per incident and Apex Banking society income',
            onSelect = function()
                simple('pay', 'Pay', {
                    { key = 'enabled', label = 'Pay crews for closed incidents', bool = true },
                    { key = 'individual', label = 'Pay per firefighter', min = 0 },
                    { key = 'perSeverity', label = 'Extra per severity level', min = 0 },
                    { key = 'commanderBonus', label = 'Incident commander bonus', min = 0 },
                    { key = 'knockdownPool', label = 'Firefighting pool (split by fire put out)', min = 0 },
                    { key = 'minMinutesOnScene', label = 'Minimum minutes in attendance', min = 0 },
                    { key = 'fundFromSociety', label = 'Take crew pay from the department account', bool = true },
                    { key = 'societyIncome', label = 'Department account income per incident', min = 0 },
                })
            end,
        },
        {
            title = 'Automatic incidents', icon = 'tower-broadcast',
            onSelect = function()
                simple('dispatch', 'Automatic incidents', {
                    { key = 'autoEnabled', label = 'Generate incidents automatically', bool = true },
                    { key = 'minOnDuty', label = 'Minimum firefighters on duty', min = 0 },
                    { key = 'maxActive', label = 'Maximum active incidents', min = 1 },
                    { key = 'autoMin', label = 'Minimum minutes between incidents', min = 1, get = function(c) return c.autoMinutes[1] end },
                    { key = 'autoMax', label = 'Maximum minutes between incidents', min = 1, get = function(c) return c.autoMinutes[2] end },
                })
            end,
        },
        {
            title = 'Turnout alarms', icon = 'bell',
            onSelect = function()
                simple('alarms', 'Turnout alarms', {
                    { key = 'enabled', label = 'Station alarms', bool = true },
                    { key = 'seconds', label = 'Alarm length (seconds)', min = 5, max = 120 },
                    { key = 'hearDistance', label = 'Heard up to (m)', min = 10, max = 300 },
                    { key = 'turnoutTarget', label = 'Turnout target (seconds)', min = 10 },
                })
            end,
        },
        {
            title = 'Explosion fires', icon = 'burst',
            onSelect = function()
                simple('explosions', 'Explosion fires', {
                    { key = 'enabled', label = 'Explosions start fire incidents', bool = true },
                    { key = 'cooldown', label = 'Seconds between explosion incidents', min = 0 },
                })
            end,
        },
    } })
    lib.showContext('rsvx_fire_adm')
end

RegisterCommand('fireadmin', function()
    if not refresh() then return FR.Notify(L('no_permission'), 'error') end
    mainMenu()
end, false)

AddStateBagChangeHandler('rsvxFireSettings', 'global', function(_, _, value)
    ApplySettings(value)
    if FR.BuildHydrants then FR.BuildHydrants() end
end)
