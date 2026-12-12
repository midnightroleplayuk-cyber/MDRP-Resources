local function actor(src)
    return src == 0 and 'console' or ('%s [%d]'):format(GetPlayerName(src) or '?', src)
end

local function reply(src, msg, kind)
    if src == 0 then print('[rsvx_fire] ' .. msg) else Framework.Notify(src, msg, kind or 'inform', 8000) end
end

local function admin(src)
    if Perm.IsAdmin(src) then return true end
    Security.Flag(src, 'admin command without permission')
    return false
end

lib.addCommand('fireincident', {
    help = 'Create a fire service incident (type at your position, or random location)',
    params = { { name = 'type', type = 'string', help = 'Incident type key' }, { name = 'here', type = 'number', optional = true, help = '1 = at your position' } },
    restricted = Config.Admin.group,
}, function(src, args)
    if not admin(src) then return end
    local coords = (args.here == 1 and src ~= 0) and Security.Coords(src) or nil
    local inc, err = Incidents.Create({ type = args.type, coords = coords, origin = 'admin', by = actor(src) })
    DB.Audit(actor(src), 'admin_incident_create', { type = args.type, ok = inc ~= nil })
    reply(src, inc and ('Created %s'):format(inc.ref) or err, inc and 'success' or 'error')
end)

lib.addCommand('firestart', {
    help = 'Start a fire at your position (adds to the nearest incident or creates one)',
    params = { { name = 'intensity', type = 'number', optional = true }, { name = 'class', type = 'string', optional = true } },
    restricted = Config.Admin.group,
}, function(src, args)
    if src == 0 or not admin(src) then return end
    local c = Security.Coords(src)
    local cls = Config.Effectiveness.water[args.class or ''] and args.class or 'ordinary'
    for _, inc in pairs(Incidents.active) do
        if Utils.dist2d(inc.coords, c) < inc.radius then
            Incidents.NewFire(inc, c, Utils.clamp(args.intensity or 50, 5, 100), cls)
            Incidents.Log(inc, 'Fire started by administrator', actor(src))
            Incidents.SyncFires(inc)
            DB.Audit(actor(src), 'admin_fire_start', inc.ref)
            return reply(src, 'Fire added to ' .. inc.ref, 'success')
        end
    end
    local inc, err = Incidents.Create({ type = 'bin', coords = c, origin = 'admin', by = actor(src) })
    if inc then
        inc.fires[1].i, inc.fires[1].c = Utils.clamp(args.intensity or 50, 5, 100), cls
        Incidents.SyncFires(inc)
    end
    DB.Audit(actor(src), 'admin_fire_start', inc and inc.ref or err)
    reply(src, inc and ('Created %s'):format(inc.ref) or err)
end)

lib.addCommand('firestop', {
    help = 'Extinguish all fires of an incident',
    params = { { name = 'id', type = 'number', help = 'Incident id' } },
    restricted = Config.Admin.group,
}, function(src, args)
    if not admin(src) then return end
    local inc = Incidents.Get(args.id)
    if not inc then return reply(src, 'No such incident', 'error') end
    inc.fires = {}
    Incidents.Log(inc, 'Fires extinguished by administrator', actor(src))
    Incidents.SyncFires(inc)
    DB.Audit(actor(src), 'admin_fire_stop', inc.ref)
    reply(src, 'Fires stopped at ' .. inc.ref, 'success')
end)

lib.addCommand('fireclear', {
    help = 'Cancel an incident, or all incidents with id 0',
    params = { { name = 'id', type = 'number' } },
    restricted = Config.Admin.group,
}, function(src, args)
    if not admin(src) then return end
    local n = 0
    for id, inc in pairs(Incidents.active) do
        if args.id == 0 or id == args.id then
            Incidents.Close(inc, actor(src), true)
            n = n + 1
        end
    end
    DB.Audit(actor(src), 'admin_clear', { id = args.id, count = n })
    reply(src, ('Cleared %d incident(s)'):format(n), 'success')
end)

lib.addCommand('fireinspect', {
    help = 'Print incident state to the server console',
    params = { { name = 'id', type = 'number', optional = true } },
    restricted = Config.Admin.group,
}, function(src, args)
    if not admin(src) then return end
    if not args.id then
        for id, inc in pairs(Incidents.active) do
            print(('[rsvx_fire] #%d %s %s status=%s fires=%d sev=%d cas=%d'):format(id, inc.ref, inc.type, inc.status, #inc.fires, inc.severity, #inc.casualties))
        end
    else
        local inc = Incidents.Get(args.id)
        print(inc and json.encode(Incidents.Summary(inc, true), { indent = true }) or 'not found')
    end
    DB.Audit(actor(src), 'admin_inspect', args.id or 'all')
    reply(src, 'Incident state written to the server console.')
end)

lib.addCommand('firepersonnel', {
    help = 'Hire (grade) or dismiss (-1) a player in the fire service',
    params = { { name = 'target', type = 'playerId' }, { name = 'grade', type = 'number' }, { name = 'department', type = 'string', optional = true } },
    restricted = Config.Admin.group,
}, function(src, args)
    if not admin(src) then return end
    local d = Framework.GetData(args.target)
    local job = args.department or next(Config.Departments)
    if not d or not Config.Departments[job] then return reply(src, 'Invalid player or department', 'error') end
    if args.grade < 0 then
        Framework.RemoveJob(d.citizenid, job)
        MySQL.update.await('DELETE FROM rsvx_fire_personnel WHERE citizenid = ?', { d.citizenid })
    else
        Framework.SetJob(d.citizenid, job, math.floor(Utils.clamp(args.grade, 0, #Config.Grades)))
        d.job, d.grade = job, math.floor(Utils.clamp(args.grade, 0, #Config.Grades))
        Personnel.Ensure(d)
    end
    DB.Audit(actor(src), 'admin_personnel', { target = d.name, grade = args.grade, department = job })
    reply(src, 'Personnel updated for ' .. d.name, 'success')
end)

lib.addCommand('firereset', {
    help = "Reset a player's fire equipment state (hoses, BA, carried casualties)",
    params = { { name = 'target', type = 'playerId' } },
    restricted = Config.Admin.group,
}, function(src, args)
    if not admin(src) then return end
    TriggerEvent('rsvx_fire:server:offDuty', args.target, true)
    TriggerClientEvent('rsvx_fire:client:reset', args.target)
    DB.Audit(actor(src), 'admin_reset', args.target)
    reply(src, 'Equipment state reset.', 'success')
end)

-- Integration exports ---------------------------------------------------------

exports('CreateIncident', function(data)
    if type(data) ~= 'table' then return false end
    local inc, err = Incidents.Create({ type = data.type, coords = data.coords and Security.Vec(data.coords), priority = data.priority, description = data.description, origin = 'external', by = data.by or GetInvokingResource() })
    return inc and inc.ref or false, err
end)

exports('ReportFire', function(coords, description)
    local inc = Incidents.Create({ type = 'domestic', coords = Security.Vec(coords), description = description, origin = 'external', by = GetInvokingResource() })
    return inc and inc.ref or false
end)

exports('GetActiveIncidents', function()
    local out = {}
    for _, inc in pairs(Incidents.active) do out[#out + 1] = Incidents.Summary(inc) end
    return out
end)

exports('GetIncident', function(ref)
    for _, inc in pairs(Incidents.active) do
        if inc.ref == ref or inc.id == ref then return Incidents.Summary(inc, true) end
    end
end)

exports('RequestFireService', function(ref, note)
    for _, inc in pairs(Incidents.active) do
        if inc.ref == ref then return Dispatch.RequestResources(inc, 0, 'Additional fire resources', note) end
    end
    return false
end)

exports('IsOnDuty', function(src)
    return Perm.OnDuty(src) == true
end)

exports('GetOnDutyCount', function()
    return #Perm.OnDutyPlayers()
end)

exports('GetOnDutyPersonnel', function()
    return Personnel.Online()
end)

-- Training fires: placed where the trainer aims, no dispatch, pay or investigation.
lib.callback.register('rsvx_fire:training:fire', function(src, coords, cls, intensity)
    if not (Perm.Has(src, 'training.fire') or Perm.IsAdmin(src)) then return false, L('no_permission') end
    local c = Security.Vec(coords)
    if not c or not Security.Near(src, c, 45.0) then return false, L('too_far') end
    if not Security.Rate(src, 'trainingfire', 750) then return false end
    cls = Config.Effectiveness.water[cls] and cls or 'ordinary'
    intensity = Utils.clamp(tonumber(intensity) or 50, 5, 100)
    for _, inc in pairs(Incidents.active) do
        if inc.origin == 'training' and Utils.dist2d(inc.coords, c) < inc.radius then
            Incidents.NewFire(inc, c, intensity, cls)
            Incidents.SyncFires(inc)
            return true, inc.ref
        end
    end
    local inc, err = Incidents.Create({ type = 'bin', coords = c, origin = 'training', by = actor(src), description = 'Training fire' })
    if not inc then return false, err end
    inc.label = 'Training fire'
    inc.fires[1].i, inc.fires[1].c = intensity, cls
    Incidents.SyncFires(inc)
    Incidents.PushList()
    DB.Audit(actor(src), 'training_fire', inc.ref)
    return true, inc.ref
end)
