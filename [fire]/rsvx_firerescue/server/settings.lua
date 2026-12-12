Settings = { data = {} }

local CATEGORIES = { engine = true, tender = true, aerial = true, rescue = true, command = true, hazmat = true, technical = true, wildfire = true, tanker = true }

local function publish()
    GlobalState.rsvxFireSettings = Settings.data
    ApplySettings(Settings.data)
    if FR_RegisterLocker then FR_RegisterLocker() end
end

local function save(key, value, by)
    Settings.data[key] = value
    MySQL.query.await('INSERT INTO rsvx_fire_settings (k, data, updated_by) VALUES (?, ?, ?) ON DUPLICATE KEY UPDATE data = VALUES(data), updated_by = VALUES(updated_by)',
        { key, json.encode(value), by })
    publish()
    DB.Audit(by, 'settings_' .. key, value)
end

CreateThread(function()
    DB.Await()
    local data = {}
    for _, r in ipairs(MySQL.query.await('SELECT k, data FROM rsvx_fire_settings') or {}) do
        data[r.k] = DB.Decode(r.data)
    end
    Settings.data = data
    publish()
end)

local function admin(src)
    if Perm.IsAdmin(src) then return true end
    Security.Flag(src, 'fire admin menu without permission')
    return false
end

local function int(v, lo, hi, default)
    local n = Security.Num(v, lo, hi)
    return n and math.floor(n) or default
end

local function snapshot()
    local grades = {}
    for i = 0, #Config.Grades do grades[#grades + 1] = { name = Config.Grades[i] } end
    local job = next(Config.Departments)
    local qbx = exports.qbx_core:GetJob(job)
    if qbx and qbx.grades then
        for i, g in ipairs(grades) do
            local q = qbx.grades[i - 1]
            if q then g.payment, g.isboss = q.payment, q.isboss end
        end
    end
    return {
        appliances = Config.Appliances, departments = Config.Departments, grades = Settings.data.grades or grades,
        hydrants = Settings.data.hydrants or { models = {}, points = {} },
        schedule = Settings.data.schedule or {},
        types = (function() local t = {} for k, d in pairs(Config.IncidentTypes) do t[#t + 1] = { value = k, label = d.label } end table.sort(t, function(a, b) return a.label < b.label end) return t end)(),
        pay = Config.Pay, dispatch = Config.Dispatch, alarms = Config.Alarms, explosions = Config.Explosions,
        jobExists = qbx ~= nil, job = job,
        stations = (function() local s = {} for id, st in pairs(Config.Stations) do s[#s + 1] = { value = id, label = st.label } end return s end)(),
        items = Config.ItemLabels,
    }
end

lib.callback.register('rsvx_fire:admin:open', function(src)
    if not admin(src) then return false end
    return true, snapshot()
end)

-- Job: creates or updates the Qbox job (written to qbx_core/shared/jobs.lua) and the department entry.
lib.callback.register('rsvx_fire:admin:saveJob', function(src, p)
    if not admin(src) or type(p) ~= 'table' or not Security.Rate(src, 'admin', 1000) then return false end
    local name = type(p.name) == 'string' and p.name:lower() or nil
    if not name or not name:match('^[a-z0-9_]+$') or #name > 30 then return false, 'Job name must be lowercase letters, numbers or underscores.' end
    local label = Security.Str(p.label, 60)
    if not label then return false, 'The job needs a label.' end
    local grades = {}
    for i, g in ipairs(type(p.grades) == 'table' and p.grades or {}) do
        if i > 20 then break end
        local gname = Security.Str(g.name, 40)
        if not gname then return false, ('Grade %d needs a name.'):format(i - 1) end
        grades[i] = { name = gname, payment = int(g.payment, 0, 100000, 0), isboss = g.isboss == true }
    end
    if #grades == 0 then return false, 'Add at least one grade.' end

    local qbxGrades = {}
    for i, g in ipairs(grades) do qbxGrades[i - 1] = { name = g.name, payment = g.payment, isboss = g.isboss or nil, bankAuth = g.isboss or nil } end
    local existing = exports.qbx_core:GetJob(name)
    if existing then
        exports.qbx_core:UpsertJobData(name, { label = label, type = existing.type or 'fire', defaultDuty = false, offDutyPay = false }, true)
        for lvl, g in pairs(qbxGrades) do exports.qbx_core:UpsertJobGrade(name, lvl, g, true) end
        for lvl in pairs(existing.grades or {}) do
            if not qbxGrades[tonumber(lvl)] then exports.qbx_core:RemoveJobGrade(name, tonumber(lvl), true) end
        end
    else
        local ok, err = exports.qbx_core:CreateJob(name, { label = label, type = 'fire', defaultDuty = false, offDutyPay = false, grades = qbxGrades }, true)
        if not ok then return false, 'Qbox refused the job: ' .. tostring(err) end
    end

    local prev = Config.Departments[name] or select(2, next(Config.Departments)) or {}
    local short = Security.Str(p.short, 10) or prev.short or 'MFR'
    local depts = {}
    depts[name] = { label = label, short = short, refPrefix = Security.Str(p.refPrefix, 6) or short, colour = prev.colour or '#de020f' }
    for job, d in pairs(Config.Departments) do
        if job ~= name and p.keepOthers then depts[job] = d end
    end
    save('departments', depts, GetPlayerName(src))
    save('grades', grades, GetPlayerName(src))
    return true
end)

local function validAppliance(p)
    if type(p) ~= 'table' then return nil, 'Invalid data' end
    local a = {
        label = Security.Str(p.label, 60), model = Security.Str(p.model, 40),
        category = CATEGORIES[p.category] and p.category or 'engine',
        minGrade = int(p.minGrade, 0, 20, 0),
        livery = int(p.livery, 0, 60, 0), extras = {},
        water = int(p.water, 0, 60000, 0), foam = int(p.foam, 0, 10000, 0), hoses = int(p.hoses, 0, 40, 0),
        reels = p.reels == true, pumpPressure = Security.Num(p.pumpPressure, 0, Config.Water.maxPumpPressure) or 0,
        stations = {}, stock = {},
    }
    if not a.label or not a.model then return nil, 'Label and model are required.' end
    a.model = a.model:lower()
    if p.monitor and p.monitor.enabled then
        a.monitor = {
            height = Security.Num(p.monitor.height, 0, 40) or 3.0, range = Security.Num(p.monitor.range, 5, 80) or 40.0,
            flow = Security.Num(p.monitor.flow, 0.1, 5) or 2.0, needsFeed = p.monitor.needsFeed == true,
        }
    end
    for _, s in ipairs(type(p.stations) == 'table' and p.stations or {}) do
        if Config.Stations[s] then a.stations[#a.stations + 1] = s end
    end
    for item, n in pairs(type(p.stock) == 'table' and p.stock or {}) do
        if Config.ItemLabels[item] then a.stock[item] = int(n, 1, 20, 1) end
    end
    for id, on in pairs(type(p.extras) == 'table' and p.extras or {}) do
        local e = int(id, 0, 20)
        if e then a.extras[tostring(e)] = on == true end
    end
    return a
end

lib.callback.register('rsvx_fire:admin:saveAppliance', function(src, key, p)
    if not admin(src) or not Security.Rate(src, 'admin', 1000) then return false end
    key = type(key) == 'string' and key:lower() or nil
    if not key or not key:match('^[a-z0-9_]+$') or #key > 30 then return false, 'Appliance id must be letters, numbers or underscores.' end
    local a, err = validAppliance(p)
    if not a then return false, err end
    local list = Utils.ToPlain(Config.Appliances)
    list[key] = a
    save('appliances', list, GetPlayerName(src))
    return true
end)

lib.callback.register('rsvx_fire:admin:deleteAppliance', function(src, key)
    if not admin(src) or not Config.Appliances[key] then return false end
    for _, ap in pairs(Appliances.spawned) do
        if ap.key == key then return false, 'That appliance is booked out. Return it first.' end
    end
    local list = Utils.ToPlain(Config.Appliances)
    list[key] = nil
    save('appliances', list, GetPlayerName(src))
    return true
end)

lib.callback.register('rsvx_fire:admin:saveHydrants', function(src, p)
    if not admin(src) or type(p) ~= 'table' then return false end
    local out = { models = {}, points = {} }
    for i, m in ipairs(type(p.models) == 'table' and p.models or {}) do
        if i > 60 then break end
        if type(m) == 'number' and m == math.floor(m) then out.models[#out.models + 1] = m
        elseif type(m) == 'string' and m:match('^[%w_]+$') and #m <= 40 then out.models[#out.models + 1] = m:lower() end
    end
    for i, v in ipairs(type(p.points) == 'table' and p.points or {}) do
        if i > 500 then break end
        local c = Security.Vec(v)
        if c then out.points[#out.points + 1] = { x = Utils.round(c.x, 2), y = Utils.round(c.y, 2), z = Utils.round(c.z, 2) } end
    end
    save('hydrants', out, GetPlayerName(src))
    return true
end)

local SIMPLE = {
    pay = {
        enabled = 'bool', fundFromSociety = 'bool', individual = { 0, 100000 }, perSeverity = { 0, 100000 },
        commanderBonus = { 0, 100000 }, knockdownPool = { 0, 100000 }, societyIncome = { 0, 1000000 }, minMinutesOnScene = { 0, 120 },
    },
    dispatch = { autoEnabled = 'bool', minOnDuty = { 0, 64 }, maxActive = { 1, 20 } },
    alarms = { enabled = 'bool', seconds = { 5, 120 }, hearDistance = { 10, 300 }, turnoutTarget = { 10, 900 } },
    explosions = { enabled = 'bool', cooldown = { 0, 3600 } },
}

lib.callback.register('rsvx_fire:admin:saveSimple', function(src, key, p)
    local spec = SIMPLE[key]
    if not admin(src) or not spec or type(p) ~= 'table' then return false end
    local out = Settings.data[key] or {}
    for k, rule in pairs(spec) do
        if rule == 'bool' then
            if p[k] ~= nil then out[k] = p[k] == true end
        else
            local n = Security.Num(p[k], rule[1], rule[2])
            if n then out[k] = n end
        end
    end
    if key == 'dispatch' then
        local a, b = Security.Num(p.autoMin, 1, 240), Security.Num(p.autoMax, 1, 240)
        if a and b then out.autoMinutes = { math.min(a, b), math.max(a, b) } end
    end
    save(key, out, GetPlayerName(src))
    return true
end)

-- Scheduled calls ----------------------------------------------------------------
lib.callback.register('rsvx_fire:admin:saveSchedule', function(src, list)
    if not admin(src) or type(list) ~= 'table' then return false end
    local out = {}
    for i, e in ipairs(list) do
        if i > 50 then break end
        local h, m = tostring(e.time or ''):match('^(%d%d?):(%d%d)$')
        h, m = tonumber(h), tonumber(m)
        if not Config.IncidentTypes[e.type] then return false, ('Call %d has an unknown incident type.'):format(i) end
        if not h or h > 23 or m > 59 then return false, ('Call %d needs a time like 19:30.'):format(i) end
        local days = {}
        for _, d in ipairs(type(e.days) == 'table' and e.days or {}) do
            d = int(d, 1, 7)
            if d then days[#days + 1] = d end
        end
        if #days == 0 then return false, ('Call %d needs at least one day.'):format(i) end
        out[#out + 1] = {
            id = Security.Str(e.id, 20) or tostring(os.time() + i), type = e.type, time = ('%02d:%02d'):format(h, m), days = days,
            coords = e.coords and Security.Vec(e.coords) and { x = Utils.round(e.coords.x, 2), y = Utils.round(e.coords.y, 2), z = Utils.round(e.coords.z, 2) } or nil,
            description = Security.Str(e.description, 200), priority = int(e.priority, 1, 4),
            minOnDuty = int(e.minOnDuty, 0, 64, 0), enabled = e.enabled ~= false,
        }
    end
    save('schedule', out, GetPlayerName(src))
    return true
end)

local function runScheduled(e, by)
    if Utils.count(Incidents.active) >= Config.Fire.maxIncidents then return false, 'Maximum active incidents reached.' end
    return Incidents.Create({
        type = e.type, coords = e.coords and vec3(e.coords.x, e.coords.y, e.coords.z) or nil, priority = e.priority,
        description = e.description, origin = 'scheduled', by = by or 'Control',
    })
end

lib.callback.register('rsvx_fire:admin:runScheduled', function(src, id)
    if not admin(src) then return false end
    for _, e in ipairs(Settings.data.schedule or {}) do
        if e.id == id then
            local inc, err = runScheduled(e, GetPlayerName(src))
            return inc ~= nil, inc and inc.ref or err
        end
    end
    return false, 'Not found.'
end)

-- Checked every 20s against server local time; each call fires once per matching minute.
CreateThread(function()
    local fired = {}
    while true do
        Wait(20000)
        local now = os.date('*t')
        local day = now.wday == 1 and 7 or now.wday - 1 -- 1 = Monday
        local hm = ('%02d:%02d'):format(now.hour, now.min)
        local stamp = os.date('%Y%m%d') .. hm
        for _, e in ipairs(Settings.data.schedule or {}) do
            if e.enabled and e.time == hm and fired[e.id] ~= stamp then
                local today = false
                for _, d in ipairs(e.days) do if d == day then today = true end end
                if today then
                    fired[e.id] = stamp
                    if #Perm.OnDutyPlayers() >= (e.minOnDuty or 0) then
                        local inc, err = runScheduled(e)
                        print(('[rsvx_fire] scheduled call %s %s: %s'):format(e.id, e.type, inc and inc.ref or err))
                    end
                end
            end
        end
    end
end)
