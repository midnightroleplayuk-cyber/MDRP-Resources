-- Incident command actions, used by the incident command and entry control menus.
local A = {}

local function canCommand(src, inc)
    local ok, d = Perm.Has(src, 'incident.command')
    if not ok then return false, d end
    return inc.commander == nil or inc.commander == d.citizenid or d.grade >= 4, d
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

local commandOps = {}

function commandOps.setCommander(src, inc, d, data)
    local a = inc.attending[data.citizenid]
    if not a then return false, 'Must be attending.' end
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
