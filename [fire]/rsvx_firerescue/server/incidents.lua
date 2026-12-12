Incidents = { active = {} }
local Active = Incidents.active
local fireSeq = 0

local function now() return os.time() end

local function def(inc) return Config.IncidentTypes[inc.type] end

function Incidents.Get(id)
    return Active[tonumber(id) or -1]
end

function Incidents.Log(inc, msg, by)
    table.insert(inc.log, { t = now(), msg = msg, by = by or 'System' })
    if #inc.log > 300 then table.remove(inc.log, 1) end
end

function Incidents.UseEquipment(inc, item, n)
    inc.equipment[item] = (inc.equipment[item] or 0) + (n or 1)
end

function Incidents.NotifyFire(msg, kind, coords)
    for _, src in ipairs(Perm.OnDutyPlayers()) do
        Framework.Notify(src, msg, kind or 'inform', 8000)
    end
end

function Incidents.NotifyAttending(inc, msg, kind)
    for _, a in pairs(inc.attending) do
        if a.src and GetPlayerName(a.src) then Framework.Notify(a.src, msg, kind or 'inform', 8000) end
    end
end

-- Nearest burning fire to a point, plus its distance.
function Incidents.NearestFire(inc, pos, burningOnly)
    local best, bd
    for _, f in ipairs(inc.fires) do
        if not burningOnly or f.s == 1 then
            local d = Utils.dist(f, pos)
            if not bd or d < bd then best, bd = f, d end
        end
    end
    return best, bd
end

function Incidents.InSmoke(pos)
    for _, inc in pairs(Active) do
        for _, f in ipairs(inc.fires) do
            if f.s == 1 and f.i >= 30 and Utils.dist(f, pos) <= Config.Fire.smokeRadius then return inc end
        end
    end
end

local function newFire(inc, pos, intensity, class)
    if #inc.fires >= inc.maxFires then return nil end
    fireSeq = fireSeq + 1
    local f = { id = fireSeq, x = Utils.round(pos.x, 2), y = Utils.round(pos.y, 2), z = Utils.round(pos.z, 2), i = intensity, c = class, s = 1, ov = 0, ra = 0 }
    if inc.isolated.power and f.c == 'electrical' then f.c = 'ordinary' end
    if inc.isolated.gas and f.c == 'gas' then f.c = 'ordinary' end
    inc.fires[#inc.fires + 1] = f
    inc.hadFires = true
    inc.allOut = false
    return f
end
Incidents.NewFire = newFire

local function tooClose(inc, p)
    for _, f in ipairs(inc.fires) do
        if Utils.dist2d(f, p) < Config.Fire.spreadMin * 0.8 then return true end
    end
    return false
end

local function secondaryClass(inc, d)
    for cls, chance in pairs(d.secondary or {}) do
        if math.random() < chance then return cls end
    end
    return d.class
end

function Incidents.SyncFires(inc)
    local out = {}
    for i, f in ipairs(inc.fires) do
        out[i] = { f.id, f.x, f.y, f.z, math.floor(f.i + 0.5), f.s, f.c }
    end
    TriggerClientEvent('rsvx_fire:client:fires', -1, inc.id, out)
end

-- Scene payload: everything a client needs to render targets for this incident.
function Incidents.Scene(inc)
    local cas = {}
    for i, c in ipairs(inc.casualties) do
        cas[i] = { id = c.id, net = c.net, state = c.state, condition = math.floor(c.condition), entrap = c.entrap, veh = c.veh, carrier = c.carrier }
    end
    local vehs = {}
    for k, v in pairs(inc.vehicles or {}) do
        vehs[k] = { net = v.net, done = v.done, ev = v.ev, leak = v.leak, pillars = v.pillars, doors = v.doors, label = v.label }
    end
    return {
        id = inc.id, ref = inc.ref, type = inc.type, kind = inc.kind, label = inc.label, coords = inc.coords,
        status = inc.status, casualties = cas, vehicles = vehs, eco = inc.ba.eco, rescue = inc.rescue,
        operations = def(inc).operations or {}, isolated = inc.isolated, radius = inc.radius,
    }
end

function Incidents.SyncScene(inc)
    TriggerClientEvent('rsvx_fire:client:scene', -1, Incidents.Scene(inc))
end

function Incidents.Summary(inc, full)
    local attending, burning = {}, 0
    for cid, a in pairs(inc.attending) do
        attending[#attending + 1] = { citizenid = cid, name = a.name, callsign = a.callsign, role = a.role, arrived = a.arrived, status = a.src and Personnel.status[a.src] or 'unavailable' }
    end
    for _, f in ipairs(inc.fires) do if f.s == 1 then burning = burning + 1 end end
    local hazardsOpen = 0
    for _, h in ipairs(inc.hazards) do if not h.cleared then hazardsOpen = hazardsOpen + 1 end end
    local s = {
        id = inc.id, ref = inc.ref, type = inc.type, label = inc.label, kind = inc.kind, coords = { x = inc.coords.x, y = inc.coords.y, z = inc.coords.z },
        street = inc.street, priority = inc.priority, severity = inc.severity, status = inc.status, created = inc.created,
        commander = inc.commanderName, commanderId = inc.commander, attending = attending, appliances = inc.appliances,
        fires = #inc.fires, burning = burning, hazardsOpen = hazardsOpen, integrity = math.floor(inc.integrity),
        casualties = #inc.casualties, description = inc.description, wind = inc.wind, station = inc.station, turnout = inc.turnout,
    }
    if full then
        s.hazards, s.sectors, s.decisions, s.requests, s.log = inc.hazards, inc.sectors, inc.decisions, inc.requests, inc.log
        s.equipment = inc.equipment
        s.casualtyList = {}
        for i, c in ipairs(inc.casualties) do
            s.casualtyList[i] = { id = c.id, state = c.state, condition = math.floor(c.condition), entrap = c.entrap, kind = c.kind }
        end
        s.ba = BA.Board(inc)
        s.rescue = inc.rescue
        s.vehicles = {}
        for k, v in pairs(inc.vehicles or {}) do s.vehicles[k] = { label = v.label, done = v.done, ev = v.ev, leak = v.leak } end
    end
    return s
end

function Incidents.PushList()
    local list = {}
    for _, inc in pairs(Active) do list[#list + 1] = Incidents.Summary(inc) end
    for _, src in ipairs(Perm.OnDutyPlayers()) do
        TriggerClientEvent('rsvx_fire:client:incidents', src, list)
    end
end

local function serialise(inc)
    local copy = {}
    for k, v in pairs(inc) do
        if k ~= 'entities' then copy[k] = v end
    end
    copy.coords = { x = inc.coords.x, y = inc.coords.y, z = inc.coords.z }
    return json.encode(copy)
end

function Incidents.Save(inc)
    MySQL.update('UPDATE rsvx_fire_incidents SET status = ?, severity = ?, priority = ?, commander = ?, street = ?, state = ? WHERE id = ?',
        { inc.status, inc.severity, inc.priority, inc.commanderName, inc.street, serialise(inc), inc.id })
end

local function nearExisting(coords)
    for _, inc in pairs(Active) do
        if Utils.dist2d(inc.coords, coords) < Config.Incidents.minDistance then return inc end
    end
end

-- params: type, coords, priority, description, origin ('auto'|'manual'|'report'|'admin'|'external'), by, scenario, location
function Incidents.Create(params)
    local d = Config.IncidentTypes[params.type]
    if not d then return nil, 'Unknown incident type.' end
    local count = Utils.count(Active)
    if count >= Config.Fire.maxIncidents then return nil, 'Maximum active incidents reached.' end

    local coords, specialist = params.coords, nil
    if d.kind == 'rescue' then
        local spec = Config.Specialist[d.rescue]
        specialist = params.location or spec.locations[math.random(#spec.locations)]
        coords = coords or specialist.op
    elseif not coords then
        local loc = d.locations[math.random(#d.locations)]
        coords = vec3(loc.x, loc.y, loc.z)
        params.heading = loc.w
    end
    coords = vec3(coords.x, coords.y, coords.z)
    local existing = nearExisting(coords)
    if existing then return nil, ('Incident %s already open at this location.'):format(existing.ref) end

    local dept = Config.Departments[params.department] and params.department or next(Config.Departments)
    local prefix = Config.Departments[dept].refPrefix
    local id = MySQL.insert.await('INSERT INTO rsvx_fire_incidents (ref, type, label, x, y, z, priority, status) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
        { ('TMP-%d-%d'):format(os.time(), math.random(1e6)), params.type, d.label, coords.x, coords.y, coords.z, params.priority or d.priority, 'pending' })
    if not id then return nil, 'Database error.' end
    local ref = Config.Incidents.refFormat:format(prefix, os.date('%y%m%d'), id)
    MySQL.update.await('UPDATE rsvx_fire_incidents SET ref = ? WHERE id = ?', { ref, id })

    local inc = {
        id = id, ref = ref, type = params.type, kind = d.kind, label = d.label, coords = coords, heading = params.heading or 0.0,
        street = params.street, priority = params.priority or d.priority, severity = 1, status = 'pending', created = now(),
        description = params.description, origin = params.origin or 'manual', department = dept, vwAlert = params.vwAlert,
        commander = nil, commanderName = nil, attending = {}, appliances = {}, sectors = {}, hazards = {}, log = {}, decisions = {}, requests = {},
        fires = {}, casualties = {}, vehicles = {}, equipment = {}, isolated = {}, explosives = {},
        ba = { entries = {}, eco = nil }, integrity = 100, wind = math.random(0, 359), class = d.class,
        maxFires = math.min(d.maxFires or 6, Config.Fire.maxFires), radius = d.radius or Config.Fire.maxRadius,
        entities = { peds = {}, vehicles = {} },
    }
    for _, h in ipairs(d.hazards or {}) do
        inc.hazards[#inc.hazards + 1] = { id = #inc.hazards + 1, label = h, cleared = false, by = 'Control' }
    end

    if d.kind == 'fire' then
        newFire(inc, coords, d.intensity, d.class)
        for _, ex in ipairs(d.explosives or {}) do
            if math.random() < ex.chance then
                local p = Sim.spreadPoint(coords, math.random(0, 359), 2.0, 10.0)
                inc.explosives[#inc.explosives + 1] = { label = ex.label, x = p.x, y = p.y, z = p.z, threshold = ex.threshold, done = false }
            end
        end
        local cmin, cmax = table.unpack(d.casualties or { 0, 0 })
        for _ = 1, math.random(cmin, cmax) do Rescue.AddFireCasualty(inc) end
        inc.cause = params.cause or d.causes[math.random(#d.causes)]
    elseif d.kind == 'rtc' then
        Rescue.InitRTC(inc, params.scenario)
    else
        Rescue.InitSpecialist(inc, d.rescue, specialist)
    end

    Active[id] = inc
    Incidents.Log(inc, ('Incident created (%s)%s'):format(inc.origin, params.description and (': ' .. params.description) or ''), params.by)
    Incidents.Save(inc)
    if #inc.fires > 0 then Incidents.SyncFires(inc) end
    Incidents.SyncScene(inc)
    Dispatch.Announce(inc)
    Incidents.PushList()
    Integrations.Broadcast('created', inc)
    return inc
end

function Incidents.SetStatus(inc, status, by)
    if inc.status == status then return end
    inc.status = status
    Incidents.Log(inc, ('Status: %s'):format(Const.status[status] or status), by)
    VW.Note(inc, ('Status: %s'):format(Const.status[status] or status), by)
    Integrations.Broadcast('status', inc)
    Incidents.PushList()
end

local function despawn(inc)
    for _, e in pairs(inc.entities.peds) do if DoesEntityExist(e) then DeleteEntity(e) end end
    for _, e in pairs(inc.entities.vehicles) do if DoesEntityExist(e) then DeleteEntity(e) end end
    for _, e in pairs(inc.entities.props or {}) do if e and DoesEntityExist(e) then DeleteEntity(e) end end
    inc.entities = { peds = {}, vehicles = {}, props = {} }
end
Incidents.Despawn = despawn

function Incidents.Close(inc, by, cancelled)
    inc.status = cancelled and 'cancelled' or 'closed'
    inc.closed = now()
    Incidents.Log(inc, cancelled and 'Incident cancelled' or 'Incident closed', by)
    BA.CloseIncident(inc)
    MySQL.update.await('UPDATE rsvx_fire_incidents SET status = ?, severity = ?, commander = ?, street = ?, state = ?, closed_at = NOW(), outcome = COALESCE(outcome, ?) WHERE id = ?',
        { inc.status, inc.severity, inc.commanderName, inc.street, serialise(inc), inc.id, cancelled and 'Cancelled' or (inc.allOut and 'Extinguished / resolved' or 'Closed by incident commander') })
    if not cancelled and inc.kind == 'fire' and inc.hadFires and inc.origin ~= 'training' then Investigation.Open(inc) end
    if not cancelled then Banking.PayIncident(inc) end
    despawn(inc)
    Active[inc.id] = nil
    TriggerClientEvent('rsvx_fire:client:fires', -1, inc.id, {})
    TriggerClientEvent('rsvx_fire:client:sceneRemove', -1, inc.id)
    for _, a in pairs(inc.attending) do
        if a.src and Personnel.status[a.src] then Personnel.SetStatus(a.src, 'returning') end
    end
    if not cancelled then
        local crews, hz = 0, {}
        for _ in pairs(inc.attending) do crews = crews + 1 end
        for _, h in ipairs(inc.hazards) do hz[#hz + 1] = h.label end
        VW.Note(inc, ('Stop message. IC: %s. Duration %d min. Crews: %d. Casualties: %d.%s'):format(inc.commanderName or 'none', math.floor((inc.closed - inc.created) / 60),
            crews, #inc.casualties, #hz > 0 and (' Hazards: ' .. table.concat(hz, ', ') .. '.') or ''), by)
    end
    VW.Close(inc)
    Integrations.Broadcast(cancelled and 'cancelled' or 'closed', inc)
    Incidents.PushList()
    DB.DispatchLog(inc.ref, cancelled and 'Cancelled' or 'Closed')
end

function Incidents.Attach(src, inc, fromDispatch)
    local d = Perm.Info(src)
    if not d then return false end
    local a = inc.attending[d.citizenid]
    if not a then
        a = { src = src, name = d.name, callsign = Personnel.Callsign(d.citizenid), role = 'Crew', arrived = false }
        inc.attending[d.citizenid] = a
        Incidents.Log(inc, ('%s (%s) attached'):format(a.name, a.callsign), d.name)
        if not fromDispatch then VW.Respond(inc, src) end
    end
    a.src = src
    if inc.status == 'pending' then Incidents.SetStatus(inc, 'dispatched', d.name) end
    Personnel.SetStatus(src, 'mobile')
    TriggerClientEvent('rsvx_fire:client:attached', src, inc.id, inc.coords)
    Incidents.PushList()
    return true
end

function Incidents.Detach(src, inc)
    local d = Perm.Info(src)
    if not d or not inc.attending[d.citizenid] then return false end
    Incidents.Log(inc, ('%s detached'):format(d.name), d.name)
    inc.attending[d.citizenid] = nil
    if inc.commander == d.citizenid then inc.commander, inc.commanderName = nil, nil end
    Personnel.SetStatus(src, 'available')
    Incidents.PushList()
    return true
end

function Incidents.AttendingOf(src)
    local p = Framework.GetPlayer(src)
    if not p then return nil end
    for _, inc in pairs(Active) do
        if inc.attending[p.PlayerData.citizenid] then return inc end
    end
end

-- Explosions run on the closest client so they are networked once.
local function explode(inc, ex)
    ex.done = true
    Incidents.Log(inc, ('Explosion: %s'):format(ex.label))
    inc.hazards[#inc.hazards + 1] = { id = #inc.hazards + 1, label = 'Explosion - ' .. ex.label, cleared = false, by = 'System' }
    local closest, cd
    for _, id in ipairs(GetPlayers()) do
        local c = Security.Coords(tonumber(id))
        local dd = c and #(c - vec3(ex.x, ex.y, ex.z))
        if dd and dd < 200.0 and (not cd or dd < cd) then closest, cd = tonumber(id), dd end
    end
    if closest then TriggerClientEvent('rsvx_fire:client:explode', closest, vec3(ex.x, ex.y, ex.z)) end
    for _, f in ipairs(inc.fires) do
        if Utils.dist(f, ex) < 12.0 then f.s, f.i, f.ov = 1, math.min(100, f.i + 25), 0 end
    end
    for _ = 1, 2 do newFire(inc, Sim.spreadPoint(ex, math.random(0, 359), 3.0, 9.0), 45, inc.class) end
    Incidents.NotifyFire(L('explosion', inc.ref, ex.label), 'error')
end

local function tickFire(inc, d, wf, t)
    local burning, total = 0, 0
    local i = 1
    while i <= #inc.fires do
        local f = inc.fires[i]
        if f.s == 1 then
            f.i = Sim.grow(f.i, d.growth * (f.c == 'gas' and 1.3 or 1.0), wf)
            burning, total = burning + 1, total + f.i
            if f.i >= 55 and math.random() < d.spreadChance * wf * 0.5 then
                local p = Sim.spreadPoint(f, inc.wind, Config.Fire.spreadMin, Config.Fire.spreadMax)
                if Utils.dist2d(p, inc.coords) <= inc.radius and not tooClose(inc, p) then
                    newFire(inc, p, 20, secondaryClass(inc, d))
                end
            end
            i = i + 1
        elseif f.ov >= 100 then
            table.remove(inc.fires, i)
        else
            if t >= f.ra then
                local chance = ((f.c == 'gas' and not inc.isolated.gas) or inc.origin == 'training') and 1.0 or Config.Fire.reigniteChance
                if math.random() < chance then
                    f.s, f.i, f.ov = 1, 25, 0
                    Incidents.Log(inc, 'Reignition detected')
                    Incidents.NotifyAttending(inc, L('reignition', inc.ref), 'warning')
                else
                    f.ra = t + Config.Fire.reigniteSeconds
                end
            end
            i = i + 1
        end
    end

    if d.structure and burning > 0 then
        inc.integrity = math.max(0, inc.integrity - (total / (burning * 100)) * Config.Fire.integrityDecay * (Config.Fire.tickMs / 4000))
        if inc.integrity <= Config.Fire.collapseAt and not inc.collapsed then
            inc.collapsed = true
            Incidents.Log(inc, 'Structural collapse')
            inc.hazards[#inc.hazards + 1] = { id = #inc.hazards + 1, label = 'Structural collapse', cleared = false, by = 'System' }
            TriggerClientEvent('rsvx_fire:client:collapse', -1, inc.coords, inc.radius * 0.5)
            Incidents.NotifyFire(L('collapse', inc.ref), 'error')
        end
    end

    for _, ex in ipairs(inc.explosives) do
        if not ex.done then
            for _, f in ipairs(inc.fires) do
                if f.s == 1 and f.i >= ex.threshold and Utils.dist(f, ex) <= 8.0 then explode(inc, ex) break end
            end
        end
    end

    local sev = Sim.severity(total, burning, inc.maxFires)
    if sev > inc.severity then
        inc.severity = sev
        Incidents.Log(inc, ('Escalated to severity %d'):format(sev))
        Incidents.NotifyFire(L('escalate', inc.ref, sev), 'warning')
    end

    if inc.hadFires and #inc.fires == 0 and not inc.allOut then
        inc.allOut = true
        Incidents.Log(inc, 'All fires extinguished')
        Incidents.NotifyAttending(inc, L('extinguished', inc.ref), 'success')
    end
    return burning
end

local function weatherFactor()
    local w = Config.GetWeather()
    return Config.Fire.weather[w] or 1.0
end

local function tickArrivals(inc)
    for cid, a in pairs(inc.attending) do
        if a.src and not a.arrived and Security.Near(a.src, inc.coords, Config.Dispatch.arriveDistance) then
            a.arrived, a.arrivedAt = true, os.time()
            Incidents.Log(inc, ('%s (%s) in attendance'):format(a.name, a.callsign))
            Personnel.SetStatus(a.src, 'on_scene')
            if inc.status == 'pending' or inc.status == 'dispatched' then Incidents.SetStatus(inc, 'in_progress') end
            if not inc.commander then
                local d = Framework.GetData(a.src)
                if d and d.grade >= Config.Permissions['incident.command'] then
                    inc.commander, inc.commanderName, a.role = cid, a.name, 'Incident Commander'
                    Incidents.Log(inc, ('%s assumed incident command'):format(a.name))
                end
            end
        end
    end
    for plate, ap in pairs(Appliances.spawned) do
        if not inc.appliances[plate] and DoesEntityExist(ap.entity) and #(GetEntityCoords(ap.entity) - inc.coords) < Config.Dispatch.arriveDistance then
            inc.appliances[plate] = ap.callsign or ap.label
            Incidents.Log(inc, ('Appliance %s (%s) in attendance'):format(ap.callsign or plate, ap.label))
        end
    end
end

CreateThread(function()
    DB.Await()
    local rows = MySQL.query.await("SELECT id, state FROM rsvx_fire_incidents WHERE status IN ('pending','dispatched','in_progress','under_control') AND state IS NOT NULL") or {}
    for _, r in ipairs(rows) do
        local inc = DB.Decode(r.state)
        if inc then
            inc.coords = vec3(inc.coords.x, inc.coords.y, inc.coords.z)
            inc.entities = { peds = {}, vehicles = {} }
            inc.isolated, inc.explosives, inc.vehicles = inc.isolated or {}, inc.explosives or {}, inc.vehicles or {}
            for _, a in pairs(inc.attending) do a.src = nil end
            for _, e in pairs(inc.ba.entries) do e.src = nil end
            for _, f in ipairs(inc.fires) do fireSeq = math.max(fireSeq, f.id) end
            for _, c in ipairs(inc.casualties) do
                c.net = nil
                if c.state == 'carried' then c.state, c.carrier = 'trapped', nil end
            end
            for _, v in pairs(inc.vehicles) do v.net = nil end
            Active[inc.id] = inc
        end
    end
    if #rows > 0 then print(('[rsvx_fire] restored %d active incidents'):format(#rows)) end

    local lastSave = GetGameTimer()
    while true do
        Wait(Config.Fire.tickMs)
        local t, wf = now(), weatherFactor()
        for _, inc in pairs(Active) do
            local d = def(inc)
            if #inc.fires > 0 or inc.hadFires then
                tickFire(inc, d, wf, t)
                Incidents.SyncFires(inc)
            end
            tickArrivals(inc)
            Rescue.Tick(inc, t)
        end
        if GetGameTimer() - lastSave > Config.Fire.saveIntervalMs then
            lastSave = GetGameTimer()
            for _, inc in pairs(Active) do Incidents.Save(inc) end
            Incidents.PushList()
        end
    end
end)

-- Late joiners get the current fires and scenes.
RegisterNetEvent('rsvx_fire:server:requestState', function()
    local src = source
    if not Security.Rate(src, 'state', 10000) then return end
    for _, inc in pairs(Active) do
        local out = {}
        for i, f in ipairs(inc.fires) do out[i] = { f.id, f.x, f.y, f.z, math.floor(f.i + 0.5), f.s, f.c } end
        TriggerClientEvent('rsvx_fire:client:fires', src, inc.id, out)
        TriggerClientEvent('rsvx_fire:client:scene', src, Incidents.Scene(inc))
    end
    Appliances.SyncHoses()
end)

RegisterNetEvent('rsvx_fire:server:street', function(id, street)
    local inc = Active[tonumber(id) or -1]
    street = Security.Str(street, 120)
    if not inc or inc.street or not street or not Perm.OnDuty(source) then return end
    inc.street = street
end)

lib.callback.register('rsvx_fire:incident:operation', function(src, id, op)
    local inc, o = Active[tonumber(id) or -1], Config.Operations[op]
    if not inc or not o or not Perm.OnDuty(src) then return false end
    local allowed = false
    for _, k in ipairs(def(inc).operations or {}) do if k == op then allowed = true end end
    if not allowed or not Security.Near(src, inc.coords, 20.0) then return false, L('too_far') end
    Security.Begin(src, ('op:%d:%s'):format(inc.id, op), o.duration)
    return true, o.duration
end)

lib.callback.register('rsvx_fire:incident:operationDone', function(src, id, op)
    local inc, o = Active[tonumber(id) or -1], Config.Operations[op]
    if not inc or not o or not Security.Complete(src, ('op:%d:%s'):format(inc.id, op)) then return false end
    local d = Framework.GetData(src)
    local kind = op == 'isolate_power' and 'power' or 'gas'
    inc.isolated[kind] = true
    for _, f in ipairs(inc.fires) do
        if o.convert[f.c] then f.c = o.convert[f.c] end
    end
    for _, h in ipairs(inc.hazards) do
        if h.label == o.hazard then h.cleared, h.by = true, d.name end
    end
    Incidents.Log(inc, o.label .. ' - complete', d.name)
    Incidents.SyncScene(inc)
    return true
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for _, inc in pairs(Active) do
        Incidents.Save(inc)
        despawn(inc)
    end
end)
