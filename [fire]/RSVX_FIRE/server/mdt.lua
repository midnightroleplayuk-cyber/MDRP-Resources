local A = {}

local function perms(src)
    local out = {}
    for p in pairs(Config.Permissions) do out[p] = Perm.Has(src, p) == true end
    return out
end

local function canCommand(src, inc)
    local ok, d = Perm.Has(src, 'incident.command')
    if not ok then return false, d end
    if not Quals.Check(src, 'incident_command', true) then return false, d end
    return inc.commander == nil or inc.commander == d.citizenid or d.grade >= 4, d
end

function A.bootstrap(src)
    local d = Perm.Info(src)
    local types = {}
    for k, t in pairs(Config.IncidentTypes) do types[#types + 1] = { key = k, label = t.label, kind = t.kind, priority = t.priority } end
    table.sort(types, function(a, b) return a.label < b.label end)
    local quals = {}
    for k, q in pairs(Config.Qualifications.list) do quals[#quals + 1] = { key = k, label = q.label, assessment = Config.Training.assessments[k] ~= nil } end
    table.sort(quals, function(a, b) return a.label < b.label end)
    local stations = {}
    for k, s in pairs(Config.Stations) do stations[#stations + 1] = { key = k, label = s.label } end
    local rtc = {}
    for k in pairs(Config.RTC.scenarios) do rtc[#rtc + 1] = k end
    return {
        me = { citizenid = d.citizenid, name = d.name, grade = d.grade, rank = Config.Grades[d.grade], callsign = Personnel.Callsign(d.citizenid), onduty = d.onduty, department = Config.Departments[d.job].label },
        perms = perms(src), grades = Config.Grades, qualifications = quals, statuses = Config.Dispatch.statuses, types = types,
        classifications = Config.ReportClassifications, causes = Config.Investigation.categories, stations = stations, rtcScenarios = rtc,
        requests = { 'Additional pump', 'Aerial appliance', 'Heavy rescue unit', 'Hazmat unit', 'Incident command unit', 'Water tender', 'police', 'ambulance', 'Utility company' },
    }
end

function A.incidents()
    local out = {}
    for _, inc in pairs(Incidents.active) do out[#out + 1] = Incidents.Summary(inc) end
    table.sort(out, function(a, b) return a.priority < b.priority or (a.priority == b.priority and a.created < b.created) end)
    return out
end

function A.incident(_, data)
    local inc = Incidents.Get(data and data.id)
    return inc and Incidents.Summary(inc, true) or nil
end

function A.attach(src, data)
    local inc = Incidents.Get(data and data.id)
    if not inc or not Perm.Require(src, 'incident.attach') then return false end
    return Incidents.Attach(src, inc)
end

function A.detach(src, data)
    local inc = Incidents.Get(data and data.id)
    return inc and Incidents.Detach(src, inc) or false
end

function A.createIncident(src, data)
    local ok, d = Perm.Require(src, 'incident.create')
    if not ok or type(data) ~= 'table' or not Config.IncidentTypes[data.type] then return false, 'Invalid incident' end
    local coords
    if data.where == 'here' then coords = Security.Coords(src)
    elseif data.where == 'waypoint' then coords = Security.Vec(data.coords) end
    local inc, err = Incidents.Create({
        type = data.type, coords = coords, priority = Security.Num(data.priority, 1, 4), description = Security.Str(data.description, 300),
        origin = 'manual', by = d.name, scenario = data.scenario, street = Security.Str(data.street, 120), department = d.job,
    })
    if not inc then return false, err end
    DB.Audit(d.name, 'incident_create', { ref = inc.ref, type = inc.type })
    return true, inc.id
end

local commandOps = {}

function commandOps.setCommander(src, inc, d, data)
    local a = inc.attending[data.citizenid]
    if not a then return false, 'Must be attending.' end
    if not Quals.Has(data.citizenid, 'incident_command') then return false, 'They do not hold Incident Command.' end
    for _, other in pairs(inc.attending) do if other.role == 'Incident Commander' then other.role = 'Crew' end end
    inc.commander, inc.commanderName, a.role = data.citizenid, a.name, 'Incident Commander'
    Incidents.Log(inc, ('Incident command transferred to %s'):format(a.name), d.name)
    return true
end

function commandOps.setRole(src, inc, d, data)
    local a = inc.attending[data.citizenid]
    local role = Security.Str(data.role, 40)
    if not a or not role then return false end
    a.role = role
    Incidents.Log(inc, ('%s assigned as %s'):format(a.name, role), d.name)
    return true
end

function commandOps.setPriority(src, inc, d, data)
    local p = Security.Num(data.priority, 1, 4)
    if not p then return false end
    inc.priority = math.floor(p)
    Incidents.Log(inc, ('Priority set to P%d'):format(inc.priority), d.name)
    return true
end

function commandOps.addSector(src, inc, d, data)
    local name = Security.Str(data.name, 40)
    if not name or #inc.sectors >= 12 then return false end
    inc.sectors[#inc.sectors + 1] = { name = name, crew = {}, task = Security.Str(data.task, 120) or '' }
    Incidents.Log(inc, ('Sector opened: %s'):format(name), d.name)
    return true
end

function commandOps.removeSector(src, inc, d, data)
    local i = Security.Num(data.index, 1, #inc.sectors)
    if not i then return false end
    local s = table.remove(inc.sectors, i)
    Incidents.Log(inc, ('Sector closed: %s'):format(s.name), d.name)
    return true
end

function commandOps.assignSector(src, inc, d, data)
    local i = Security.Num(data.index, 1, #inc.sectors)
    local a = inc.attending[data.citizenid]
    if not i or not a then return false end
    for _, s in ipairs(inc.sectors) do
        for k = #s.crew, 1, -1 do if s.crew[k].citizenid == data.citizenid then table.remove(s.crew, k) end end
    end
    table.insert(inc.sectors[i].crew, { citizenid = data.citizenid, name = a.name })
    if data.task then inc.sectors[i].task = Security.Str(data.task, 120) or inc.sectors[i].task end
    Incidents.Log(inc, ('%s allocated to %s'):format(a.name, inc.sectors[i].name), d.name)
    if a.src then Framework.Notify(a.src, ('Allocated to %s: %s'):format(inc.sectors[i].name, inc.sectors[i].task), 'inform', 8000) end
    return true
end

function commandOps.addHazard(src, inc, d, data)
    local label = Security.Str(data.label, 80)
    if not label then return false end
    inc.hazards[#inc.hazards + 1] = { id = #inc.hazards + 1, label = label, cleared = false, by = d.name }
    Incidents.Log(inc, 'Hazard recorded: ' .. label, d.name)
    return true
end

function commandOps.clearHazard(src, inc, d, data)
    for _, h in ipairs(inc.hazards) do
        if h.id == tonumber(data.hid) then
            h.cleared, h.by = true, d.name
            Incidents.Log(inc, 'Hazard controlled: ' .. h.label, d.name)
            return true
        end
    end
    return false
end

function commandOps.decision(src, inc, d, data)
    local text = Security.Str(data.text, 400)
    if not text then return false end
    table.insert(inc.decisions, { t = os.time(), text = text, by = d.name })
    Incidents.Log(inc, 'Tactical decision: ' .. text, d.name)
    return true
end

function commandOps.request(src, inc, d, data)
    local kind = Security.Str(data.kind, 40)
    if not kind then return false end
    return Dispatch.RequestResources(inc, src, kind, data.note)
end

function commandOps.assignAppliance(src, inc, d, data)
    local ap = Appliances.spawned[data.plate]
    if not ap then return false end
    inc.appliances[ap.plate] = ap.callsign
    Incidents.Log(inc, ('Appliance %s assigned'):format(ap.callsign), d.name)
    if ap.driver then
        TriggerClientEvent('rsvx_fire:client:dispatch', ap.driver, { id = inc.id, ref = inc.ref, label = inc.label, coords = inc.coords, priority = inc.priority, description = 'Your appliance has been assigned', type = inc.type })
    end
    return true
end

function commandOps.evacuate(src, inc, d)
    BA.Evacuate(inc, d.name)
    return true
end

function commandOps.underControl(src, inc, d)
    Incidents.SetStatus(inc, 'under_control', d.name)
    return true
end

function commandOps.close(src, inc, d)
    if not Perm.Has(src, 'incident.close') then return false, L('no_permission') end
    for _, e in pairs(inc.ba.entries) do
        if not e.exited then return false, 'BA crews are still committed.' end
    end
    Incidents.Close(inc, d.name, false)
    DB.Audit(d.name, 'incident_close', inc.ref)
    return true
end

function commandOps.cancel(src, inc, d)
    if not Perm.Has(src, 'incident.cancel') then return false, L('no_permission') end
    Incidents.Close(inc, d.name, true)
    DB.Audit(d.name, 'incident_cancel', inc.ref)
    return true
end

function A.command(src, data)
    local inc = Incidents.Get(data and data.id)
    local fn = data and commandOps[data.op]
    if not inc or not fn then return false end
    local ok, d = canCommand(src, inc)
    if data.op == 'request' or data.op == 'addHazard' then ok = Perm.OnDuty(src) and true or false; d = Framework.GetData(src) end
    if not ok then return false, 'Only the incident commander (or a senior officer) can do that.' end
    local res, err = fn(src, inc, d, data)
    if res then Incidents.PushList() end
    return res, err
end

function A.roster(src)
    if not Perm.Has(src, 'personnel.view') then return {} end
    return Personnel.Roster()
end

function A.onduty()
    return Personnel.Online()
end

function A.person(src, data)
    if not Perm.Has(src, 'personnel.view') then return nil end
    local cid = data and data.citizenid
    local r = cid and Personnel.Get(cid)
    if not r then return nil end
    return {
        person = r, rank = Config.Grades[r.grade], qualifications = Quals.List(cid),
        training = MySQL.query.await('SELECT qualification, instructor, score, passed, created_at FROM rsvx_fire_training WHERE citizenid = ? ORDER BY id DESC LIMIT 25', { cid }) or {},
        ba = MySQL.query.await('SELECT incident_ref, serial, entry_pressure, exit_pressure, entered_at, exited_at FROM rsvx_fire_ba_log WHERE citizenid = ? ORDER BY id DESC LIMIT 15', { cid }) or {},
    }
end

function A.personnel(src, data)
    if type(data) ~= 'table' then return false end
    if data.op == 'hire' then return Personnel.Hire(src, data.target, data.grade) end
    if data.op == 'grade' then return Personnel.SetGrade(src, data.citizenid, data.grade) end
    if data.op == 'dismiss' then return Personnel.Dismiss(src, data.citizenid) end
    if data.op == 'callsign' then return Personnel.SetCallsign(src, data.citizenid, data.callsign) end
    if data.op == 'qualGrant' or data.op == 'qualRevoke' then
        local ok, d = Perm.Require(src, 'qualification.award')
        if not ok or not Config.Qualifications.list[data.qualification] or not Personnel.Get(data.citizenid) then return false end
        if data.op == 'qualGrant' then Quals.Grant(data.citizenid, data.qualification, d.name) else Quals.Revoke(data.citizenid, data.qualification) end
        DB.Audit(d.name, data.op, { citizenid = data.citizenid, qualification = data.qualification })
        return true
    end
    return false
end

function A.appliances(src)
    local live = {}
    for plate, ap in pairs(Appliances.spawned) do
        local a = Config.Appliances[ap.key]
        local driver = ap.driver and Framework.GetData(ap.driver)
        live[#live + 1] = {
            plate = plate, label = ap.label, callsign = ap.callsign, station = ap.station, water = math.floor(ap.water), waterMax = a.water,
            foam = math.floor(ap.foam), foamMax = a.foam, hoses = ap.hoses, hosesOut = ap.hosesOut, pumpOn = ap.pumpOn, feed = ap.feed ~= nil,
            driver = driver and driver.name or nil, status = ap.driver and Personnel.status[ap.driver] or 'available',
        }
    end
    local fleet = MySQL.query.await('SELECT plate, vehicle, station, callsign, water, foam, hoses, fuel, body, engine, stored, last_service FROM rsvx_fire_appliances ORDER BY station, vehicle') or {}
    for _, f in ipairs(fleet) do f.label = Config.Appliances[f.vehicle] and Config.Appliances[f.vehicle].label or f.vehicle end
    return { live = live, fleet = fleet }
end

function A.reports(src, data)
    local q = data and Security.Str(data.search, 60)
    local like = q and ('%' .. q .. '%') or '%'
    return MySQL.query.await([[SELECT id, ref, type, label, street, priority, severity, status, commander, classification, reviewed_by, created_at, closed_at
        FROM rsvx_fire_incidents WHERE status IN ('closed','cancelled') AND (ref LIKE ? OR label LIKE ? OR street LIKE ? OR commander LIKE ?) ORDER BY id DESC LIMIT 100]], { like, like, like, like }) or {}
end

function A.report(src, data)
    local row = MySQL.single.await('SELECT * FROM rsvx_fire_incidents WHERE id = ?', { tonumber(data and data.id) })
    if not row then return nil end
    local st = DB.Decode(row.state, {})
    row.state = nil
    local attending, casualties = {}, {}
    for _, a in pairs(st.attending or {}) do attending[#attending + 1] = { name = a.name, callsign = a.callsign, role = a.role } end
    for _, c in ipairs(st.casualties or {}) do casualties[#casualties + 1] = { id = c.id, kind = c.kind, state = c.state, condition = math.floor(c.condition or 0), entrap = c.entrap } end
    row.attending, row.casualties = attending, casualties
    row.appliances, row.log, row.equipment = st.appliances or {}, st.log or {}, st.equipment or {}
    row.hazards, row.decisions, row.sectors, row.requests = st.hazards or {}, st.decisions or {}, st.sectors or {}, st.requests or {}
    row.investigation = MySQL.single.await('SELECT id, cause, ignition_source, status, investigator FROM rsvx_fire_investigations WHERE incident_id = ?', { row.id })
    return row
end

function A.reportSave(src, data)
    local ok, d = Perm.Require(src, 'reports.edit', false)
    if not ok or type(data) ~= 'table' then return false end
    local cls = data.classification
    local valid = false
    for _, c in ipairs(Config.ReportClassifications) do if c == cls then valid = true end end
    if cls and not valid then return false, 'Invalid classification' end
    MySQL.update.await('UPDATE rsvx_fire_incidents SET classification = ?, outcome = ?, summary = ?, reviewed_by = NULL WHERE id = ? AND status IN (\'closed\',\'cancelled\')',
        { cls, Security.Str(data.outcome, 1000), Security.Str(data.summary, 6000), tonumber(data.id) })
    DB.Audit(d.name, 'report_edit', data.id)
    return true
end

function A.reportReview(src, data)
    local ok, d = Perm.Require(src, 'reports.review', false)
    if not ok then return false end
    MySQL.update.await('UPDATE rsvx_fire_incidents SET reviewed_by = ? WHERE id = ?', { d.name, tonumber(data and data.id) })
    DB.Audit(d.name, 'report_review', data.id)
    return true
end

function A.investigations(src)
    if not Perm.Has(src, 'investigate', false) then return { open = {}, history = {} } end
    local open = {}
    for _, inv in pairs(Investigation.open) do open[#open + 1] = Investigation.Public(inv) end
    local history = Investigation.History(50)
    for _, h in ipairs(history) do
        h.evidence, h.photos, h.statements = DB.Decode(h.evidence, {}), DB.Decode(h.photos, {}), DB.Decode(h.statements, {})
    end
    return { open = open, history = history }
end

function A.investUpdate(src, data)
    return Investigation.Update(src, data and data.id, data)
end

function A.investStatement(src, data)
    return Investigation.Statement(src, data and data.id, data and data.witness, data and data.text)
end

function A.training(src)
    if not Perm.Has(src, 'personnel.view', false) then return {} end
    return MySQL.query.await('SELECT t.qualification, t.instructor, t.score, t.passed, t.created_at, p.name FROM rsvx_fire_training t LEFT JOIN rsvx_fire_personnel p ON p.citizenid = t.citizenid ORDER BY t.id DESC LIMIT 100') or {}
end

function A.station(src, data)
    local st = data and data.station
    if st and not Config.Stations[st] then return nil end
    return {
        notices = Stations.Log(st, 'notice', 25), inspections = Stations.Log(st, 'inspection', 25), maintenance = Stations.Log(st, 'maintenance', 25),
    }
end

function A.postNotice(src, data)
    local ok, d = Perm.Require(src, 'station.notice', false)
    local text = Security.Str(data and data.text, 600)
    if not ok or not text or not Config.Stations[data.station] then return false end
    MySQL.insert.await('INSERT INTO rsvx_fire_station_log (station, kind, author, message) VALUES (?, ?, ?, ?)', { data.station, 'notice', d.name, text })
    return true
end

function A.dispatchLog()
    return MySQL.query.await('SELECT incident_ref, message, created_at FROM rsvx_fire_dispatch_log ORDER BY id DESC LIMIT 100') or {}
end

function A.audit(src)
    if not Perm.Has(src, 'station.manage', false) then return {} end
    return MySQL.query.await('SELECT actor, action, details, created_at FROM rsvx_fire_audit ORDER BY id DESC LIMIT 150') or {}
end

function A.status(src, data)
    return Personnel.SetStatus(src, data and data.status)
end

lib.callback.register('rsvx_fire:mdt', function(src, action, data)
    local fn = A[action]
    if not fn or not Perm.Info(src) then return nil end
    if not Perm.Has(src, 'mdt', false) then return nil end
    if not Security.Rate(src, 'mdt:' .. action, 120) then return nil, L('slow_down') end
    local ok, a, b = pcall(fn, src, data)
    if not ok then
        print(('[rsvx_fire] MDT %s error: %s'):format(action, a))
        return nil, 'Server error'
    end
    return a, b
end)
