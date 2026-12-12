Dispatch = {}

local lastReport = {}

function Dispatch.Announce(inc)
    if inc.origin == 'training' then return end
    local payload = { id = inc.id, ref = inc.ref, label = inc.label, coords = inc.coords, priority = inc.priority, description = inc.description, type = inc.type }
    for _, src in ipairs(Perm.OnDutyPlayers()) do
        TriggerClientEvent('rsvx_fire:client:dispatch', src, payload)
    end
    DB.DispatchLog(inc.ref, ('Dispatched: %s P%d'):format(inc.label, inc.priority))
    VW.Incident(inc)
    Alarms.Turnout(inc)
end

function Dispatch.RequestResources(inc, src, kind, note)
    local d = Framework.GetData(src)
    local by = d and d.name or 'Control'
    note = Security.Str(note, 200)
    local req = { t = os.time(), kind = kind, note = note, by = by }
    table.insert(inc.requests, req)
    local text = ('%s requests %s%s'):format(inc.ref, kind, note and (' - ' .. note) or '')
    Incidents.Log(inc, 'Resource request: ' .. kind .. (note and (' - ' .. note) or ''), by)
    DB.DispatchLog(inc.ref, text)
    VW.Note(inc, 'Resource request: ' .. kind .. (note and (' - ' .. note) or ''), by)
    if kind == 'police' or kind == 'ambulance' then
        local n = Integrations.Notify(kind, 'Fire & Rescue request', text, inc.coords, inc.ref)
        if n == 0 then Incidents.Log(inc, ('No %s units on duty - request logged for control'):format(kind)) end
    else
        for _, p in ipairs(Perm.OnDutyPlayers()) do
            TriggerClientEvent('rsvx_fire:client:dispatch', p, { id = inc.id, ref = inc.ref, label = 'Request: ' .. kind, coords = inc.coords, priority = 1, description = note, type = inc.type })
        end
    end
    return true
end

local function weightedType()
    local total, pool = 0, {}
    for k, d in pairs(Config.IncidentTypes) do
        if (d.weight or 0) > 0 then total = total + d.weight; pool[#pool + 1] = { k, total } end
    end
    local r = math.random() * total
    for _, e in ipairs(pool) do if r <= e[2] then return e[1] end end
end

CreateThread(function()
    DB.Await()
    while true do
        local mins = Config.Dispatch.autoMinutes
        Wait(math.random(mins[1], mins[2]) * 60000)
        if Config.Dispatch.autoEnabled and #Perm.OnDutyPlayers() >= Config.Dispatch.minOnDuty and Utils.count(Incidents.active) < Config.Dispatch.maxActive then
            for _ = 1, 5 do
                if Incidents.Create({ type = weightedType(), origin = 'auto', by = 'Control' }) then break end
            end
        end
    end
end)

if Config.Dispatch.publicCommand then RegisterCommand(Config.Dispatch.publicCommand, function(src, args)
    if src == 0 then return end
    local last = lastReport[src]
    if last and os.time() - last < Config.Dispatch.publicReportCooldown then
        return Framework.Notify(src, L('slow_down'), 'error')
    end
    local text = Security.Str(table.concat(args, ' '), 200) or 'Fire reported by member of the public'
    local c = Security.Coords(src)
    if not c then return end
    lastReport[src] = os.time()
    local inc, err = Incidents.Create({ type = 'domestic', coords = c, origin = 'report', description = text, by = GetPlayerName(src) })
    if not inc then
        local existing
        for _, i in pairs(Incidents.active) do if Utils.dist2d(i.coords, c) < Config.Incidents.minDistance then existing = i end end
        if existing then Incidents.Log(existing, 'Further call received: ' .. text, GetPlayerName(src)) end
        return Framework.Notify(src, existing and L('report_sent') or err, existing and 'success' or 'error')
    end
    Framework.Notify(src, L('report_sent'), 'success')
end, false) end

-- Live appliance positions for on-duty crews.
CreateThread(function()
    while true do
        Wait(Config.Dispatch.applianceTrackMs)
        if next(Appliances.spawned) then
            local list = {}
            for plate, ap in pairs(Appliances.spawned) do
                if DoesEntityExist(ap.entity) then
                    local c = GetEntityCoords(ap.entity)
                    list[#list + 1] = { plate = plate, label = ap.label, callsign = ap.callsign, x = c.x, y = c.y, status = ap.driver and Personnel.status[ap.driver] or 'available' }
                end
            end
            for _, src in ipairs(Perm.OnDutyPlayers()) do
                TriggerClientEvent('rsvx_fire:client:appliances', src, list)
            end
        end
    end
end)

AddEventHandler('playerDropped', function()
    lastReport[source] = nil
end)
