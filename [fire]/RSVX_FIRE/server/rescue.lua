Rescue = {}
local casSeq = 0

local function addCasualty(inc, c)
    casSeq = casSeq + 1
    c.id = ('%d-%d'):format(inc.id, casSeq + #inc.casualties)
    c.condition = c.condition or 100
    inc.casualties[#inc.casualties + 1] = c
    return c
end

local function findCas(inc, id)
    for _, c in ipairs(inc.casualties) do if c.id == id then return c end end
end
Rescue.Find = findCas

local function setCasState(inc, c, state, extra)
    c.state = state
    local e = inc.entities.peds[c.id]
    if e and DoesEntityExist(e) then
        local bag = { state = state }
        for k, v in pairs(extra or {}) do bag[k] = v end
        Entity(e).state:set('rsvxCasualty', bag, true)
    end
    Incidents.SyncScene(inc)
end
Rescue.SetState = setCasState

function Rescue.AddFireCasualty(inc)
    local p = Sim.spreadPoint(inc.coords, math.random(0, 359), 2.0, 9.0)
    addCasualty(inc, { kind = 'fire', x = p.x, y = p.y, z = inc.coords.z, state = 'trapped', model = Config.Casualty.models[math.random(#Config.Casualty.models)] })
end

function Rescue.InitRTC(inc, scenario)
    local list = Config.IncidentTypes.rtc.scenarios
    scenario = (scenario and Config.RTC.scenarios[scenario]) and scenario or list[math.random(#list)]
    inc.scenario = scenario
    local h = math.rad(inc.heading or 0.0)
    for i, v in ipairs(Config.RTC.scenarios[scenario].vehicles) do
        local off = v.offset or vec3(0.0, 0.0, 0.0)
        local x = inc.coords.x + off.x * math.cos(h) - off.y * math.sin(h)
        local y = inc.coords.y + off.x * math.sin(h) + off.y * math.cos(h)
        local models = Config.RTC.models[v.class]
        local key = 'v' .. i
        local veh = {
            key = key, label = ('Vehicle %d'):format(i), model = models[math.random(#models)], x = x, y = y, z = inc.coords.z,
            h = (inc.heading or 0.0) + (i - 1) * 35.0, roll = v.roll or 0.0, ev = v.ev or false,
            leak = math.random() < Config.RTC.leakChance, onFire = v.onFire or false, done = {}, doors = {}, pillars = {},
        }
        inc.vehicles[key] = veh
        for _, cas in ipairs(v.casualties) do
            addCasualty(inc, { kind = 'rtc', veh = key, seat = cas.seat, entrap = cas.entrap, state = 'entrapped', x = x, y = y, z = inc.coords.z, model = Config.Casualty.models[math.random(#Config.Casualty.models)] })
        end
        if veh.onFire then
            Incidents.NewFire(inc, vec3(x, y, inc.coords.z), 45, 'vehicle')
            inc.class, inc.cause = 'vehicle', 'undetermined'
        end
    end
end

function Rescue.InitSpecialist(inc, kind, loc)
    local spec = Config.Specialist[kind]
    inc.rescue = { kind = kind, label = spec.label, stage = 1, total = #spec.stages, done = {}, op = loc.op, finished = false }
    if spec.casualty then
        local model = spec.casualty == 'animal' and spec.models[math.random(#spec.models)] or Config.Casualty.models[math.random(#Config.Casualty.models)]
        addCasualty(inc, { kind = 'specialist', animal = spec.casualty == 'animal', x = loc.casualty.x, y = loc.casualty.y, z = loc.casualty.z, state = 'trapped', model = model })
    end
end

local function keep(e)
    if SetEntityOrphanMode then SetEntityOrphanMode(e, 2) end
end

local function playersNear(pos, dist)
    for _, id in ipairs(GetPlayers()) do
        local c = Security.Coords(tonumber(id))
        if c and #(c - pos) < dist then return true end
    end
    return false
end

local function wreckBag(v)
    return { roll = v.roll, glass = v.done.glass or false, doors = v.doors, roof = v.done.roof or false, leak = v.leak }
end

local function spawnProps(inc)
    local props = inc.entities.props or {}
    inc.entities.props = props
    local eco = inc.ba.eco
    if eco and (props.eco == nil or (props.eco and not DoesEntityExist(props.eco))) then
        props.eco = SpawnWorldProp('eco', vec3(eco.x, eco.y, eco.z - 0.98), eco.h or 0.0) or false
    end
    for key, v in pairs(inc.vehicles) do
        local e = inc.entities.vehicles[key]
        local pk = 'chocks_' .. key
        if v.done.stabilise and e and DoesEntityExist(e) and props[pk .. '_1'] == nil then
            local pos, h = GetEntityCoords(e), GetEntityHeading(e)
            for i, off in ipairs({ { -1.05, 1.3 }, { 1.05, 1.3 }, { -1.05, -1.3 }, { 1.05, -1.3 } }) do
                local p = Utils.Offset(pos, h, { x = off[1], y = off[2], z = -0.45 })
                props[pk .. '_' .. i] = SpawnWorldProp('chock', vec3(p.x, p.y, p.z), h + (off[1] < 0 and 90.0 or -90.0)) or false
            end
        end
    end
end

local function spawnEntities(inc)
    spawnProps(inc)
    local changed = false
    for key, v in pairs(inc.vehicles) do
        local e = inc.entities.vehicles[key]
        if not e or not DoesEntityExist(e) then
            e = CreateVehicleServerSetter(joaat(v.model), 'automobile', v.x, v.y, v.z, v.h)
            local timeout = GetGameTimer() + 4000
            while not DoesEntityExist(e) and GetGameTimer() < timeout do Wait(25) end
            if DoesEntityExist(e) then
                keep(e)
                SetVehicleDoorsLocked(e, 1)
                inc.entities.vehicles[key] = e
                v.net = NetworkGetNetworkIdFromEntity(e)
                Entity(e).state:set('rsvxWreck', wreckBag(v), true)
                changed = true
            end
        end
    end
    for _, c in ipairs(inc.casualties) do
        if c.state ~= 'handed' and c.state ~= 'deceased_removed' then
            local e = inc.entities.peds[c.id]
            if not e or not DoesEntityExist(e) then
                local hash = joaat(c.model)
                if c.kind == 'rtc' and (c.state == 'entrapped') then
                    local veh = inc.entities.vehicles[c.veh]
                    if veh and DoesEntityExist(veh) then e = CreatePedInsideVehicle(veh, 4, hash, c.seat, true, true) end
                else
                    e = CreatePed(c.animal and 28 or 4, hash, c.x, c.y, c.z, math.random(0, 359) + 0.0, true, true)
                end
                local timeout = GetGameTimer() + 4000
                while e and not DoesEntityExist(e) and GetGameTimer() < timeout do Wait(25) end
                if e and DoesEntityExist(e) then
                    keep(e)
                    inc.entities.peds[c.id] = e
                    c.net = NetworkGetNetworkIdFromEntity(e)
                    Entity(e).state:set('rsvxCasualty', { state = c.state == 'carried' and 'trapped' or c.state, animal = c.animal, kind = c.kind, entrap = c.entrap }, true)
                    changed = true
                end
            end
        end
    end
    if changed then Incidents.SyncScene(inc) end
end

local function handed(inc, c, by, viaAmbulance)
    setCasState(inc, c, 'handed')
    Incidents.Log(inc, ('Casualty %s handed over to %s (condition %d%%)'):format(c.id, viaAmbulance and 'ambulance crew' or 'ambulance service (fire crew transfer)', math.floor(c.condition)), by)
    TriggerEvent('rsvx_fire:server:casualtyHandover', { incident = inc.ref, casualty = c.id, condition = math.floor(c.condition), coords = inc.coords, by = by })
    local e = inc.entities.peds[c.id]
    inc.entities.peds[c.id] = nil
    SetTimeout(15000, function()
        if e and DoesEntityExist(e) then DeleteEntity(e) end
    end)
end

function Rescue.Tick(inc, t)
    local last = inc.lastRescueTick or t
    local dtMin = (t - last) / 60
    inc.lastRescueTick = t

    if (#inc.casualties > 0 or next(inc.vehicles)) and playersNear(inc.coords, Config.Casualty.spawnDistance) then
        spawnEntities(inc)
    end

    for _, c in ipairs(inc.casualties) do
        local e = inc.entities.peds[c.id]
        if e and DoesEntityExist(e) and c.state ~= 'handed' and c.state ~= 'deceased' then
            local pos = GetEntityCoords(e)
            c.x, c.y, c.z = pos.x, pos.y, pos.z
            if c.state == 'entrapped' or c.state == 'trapped' or c.state == 'carried' or c.state == 'rescued' then
                local _, fd = Incidents.NearestFire(inc, pos, true)
                local rate = (fd and fd < 10.0 and c.state ~= 'rescued') and Config.Casualty.fireDecayPerMin or Config.Casualty.decayPerMin
                if c.state == 'rescued' then rate = rate * 0.5 end
                c.condition = math.max(0, c.condition - rate * dtMin)
                if c.condition <= 0 and not c.animal then
                    Incidents.Log(inc, ('Casualty %s has died'):format(c.id))
                    setCasState(inc, c, 'deceased')
                end
            end
            if c.state == 'freeing' and inc.rescue then
                local op = inc.rescue.op
                if #(pos - vec3(op.x, op.y, op.z)) < 4.0 or (c.freeingSince and t - c.freeingSince > 60) then
                    if c.animal then
                        setCasState(inc, c, 'handed')
                        Incidents.Log(inc, 'Animal freed and handed to owner / animal welfare')
                        local ent = e
                        inc.entities.peds[c.id] = nil
                        SetTimeout(10000, function() if DoesEntityExist(ent) then DeleteEntity(ent) end end)
                    else
                        setCasState(inc, c, 'rescued', { place = { x = op.x, y = op.y, z = op.z } })
                        Incidents.Log(inc, ('Casualty %s brought to safety'):format(c.id))
                    end
                end
            end
        elseif e and not DoesEntityExist(e) then
            inc.entities.peds[c.id] = nil
            c.net = nil
        end
    end

    for key, v in pairs(inc.vehicles) do
        local e = inc.entities.vehicles[key]
        if e and not DoesEntityExist(e) then
            inc.entities.vehicles[key] = nil
            v.net = nil
        end
    end
end

local function helpersNear(pos, n)
    if n <= 1 then return true end
    local count = 0
    for _, src in ipairs(Perm.OnDutyPlayers()) do
        if Security.Near(src, pos, 6.0) then count = count + 1 end
    end
    return count >= n
end

local function gate(src, item, item2, q, helpers, pos, uniform, needBA)
    if not Quals.Check(src, q) then return false end
    for _, it in ipairs({ item, item2 }) do
        if it and not Security.HasItem(src, it) then return false, L('missing_item', Config.ItemLabels[it] or it) end
    end
    if uniform and not UniformHasTag(src, uniform) then return false, ('You need the correct PPE (%s).'):format(uniform) end
    if needBA and not BA.IsWearing(src) then return false, 'You must be wearing BA.' end
    if helpers and not helpersNear(pos, helpers) then return false, L('need_helpers', helpers) end
    return true
end

-- RTC ---------------------------------------------------------------------

local function rtcLocked(inc, v, action, arg)
    local a = Config.RTC.actions[action]
    if not a then return 'Unknown action' end
    if v.done[action] and action ~= 'door' and action ~= 'pillar' and action ~= 'extricate' then return 'Already done' end
    if a.onlyEV and not v.ev then return 'Not an electric vehicle' end
    if a.onlyLeak and not v.leak then return 'No fuel leak' end
    for _, req in ipairs(a.requires or {}) do
        if req == 'pillars' then
            if not v.done.pillars then return 'Cut all six pillars first' end
        elseif req == 'door0' then
            if not v.doors.d0 then return "Remove the driver's door first" end
        elseif not v.done[req] then
            return ('%s required first'):format(Config.RTC.actions[req].label)
        end
    end
    if v.ev and not v.done.isolate and (action == 'door' or action == 'pillar' or action == 'roof' or action == 'dash') then
        return 'High-voltage system is live - isolate the battery first'
    end
    if action == 'door' then
        arg = tonumber(arg)
        if not arg or arg < 0 or arg > 3 then return 'Choose a door' end
        if v.doors['d' .. arg] then return 'Door already removed' end
    elseif action == 'pillar' then
        arg = tonumber(arg)
        if not arg or not Config.RTC.pillars[arg] then return 'Choose a pillar' end
        if v.pillars['p' .. arg] then return 'Pillar already cut' end
    elseif action == 'extricate' then
        local c = findCas(inc, arg)
        if not c or c.veh ~= v.key or c.state ~= 'entrapped' then return 'No casualty to extricate' end
        if not v.done.stabilise then return 'Stabilise the vehicle first' end
        if c.entrap == 'door' and not v.doors['d' .. (Const.seatDoor[c.seat] or 0)] then return 'Remove the door beside the casualty' end
        if c.entrap == 'roof' and not v.done.roof then return 'Roof removal required' end
        if c.entrap == 'dash' and not v.done.dash then return 'Dash roll required' end
        if c.entrap ~= 'none' and not v.done.glass then return 'Glass management required' end
    end
    return nil
end
Rescue.RTCLocked = rtcLocked

local function rtcContext(src, incId, key)
    local inc = Incidents.Get(incId)
    local v = inc and inc.vehicles[key]
    local e = v and inc.entities.vehicles[key]
    if not e or not DoesEntityExist(e) or not Perm.OnDuty(src) then return nil end
    if not Security.Near(src, GetEntityCoords(e), 5.0) then return nil end
    return inc, v, e
end

lib.callback.register('rsvx_fire:rtc:begin', function(src, incId, key, action, arg)
    local inc, v, e = rtcContext(src, incId, key)
    if not inc then return false, L('too_far') end
    local locked = rtcLocked(inc, v, action, arg)
    if locked then return false, L('stage_locked', locked) end
    local a = Config.RTC.actions[action]
    local ok, why = gate(src, a.item, a.item2, a.qualification, a.helpers, GetEntityCoords(e))
    if not ok then return false, why end
    Security.Begin(src, ('rtc:%d:%s:%s:%s'):format(inc.id, key, action, tostring(arg)), a.duration)
    return true, a.duration, a.anim
end)

lib.callback.register('rsvx_fire:rtc:complete', function(src, incId, key, action, arg)
    local inc, v, e = rtcContext(src, incId, key)
    if not inc or not Security.Complete(src, ('rtc:%d:%s:%s:%s'):format(inc.id, key, action, tostring(arg))) then return false end
    if rtcLocked(inc, v, action, arg) then return false end
    local a = Config.RTC.actions[action]
    local d = Framework.GetData(src)
    local label = a.label
    if action == 'door' then
        v.doors['d' .. tonumber(arg)] = true
        label = ('Door %d removed'):format(tonumber(arg) + 1)
    elseif action == 'pillar' then
        v.pillars['p' .. tonumber(arg)] = true
        label = Config.RTC.pillars[tonumber(arg)] .. ' cut'
        local all = true
        for i = 1, #Config.RTC.pillars do if not v.pillars['p' .. i] then all = false end end
        v.done.pillars = all
    elseif action == 'extricate' then
        local c = findCas(inc, arg)
        local ox, h = (c.seat == -1 or c.seat == 1) and -3.0 or 3.0, math.rad(GetEntityHeading(e))
        local side = GetEntityCoords(e) + vec3(math.cos(h) * ox, math.sin(h) * ox, 0.0)
        setCasState(inc, c, 'rescued', { extricate = v.net, place = { x = side.x, y = side.y, z = side.z } })
        label = ('Casualty %s extricated'):format(c.id)
    elseif action == 'assess' then
        v.done.assess = true
        local found = {}
        if v.leak then found[#found + 1] = 'Fuel leak' end
        if v.ev then found[#found + 1] = 'Electric vehicle - HV system' end
        if v.roll ~= 0 then found[#found + 1] = 'Vehicle on roof' end
        found[#found + 1] = 'Undeployed airbags (SRS)'
        for _, h in ipairs(found) do inc.hazards[#inc.hazards + 1] = { id = #inc.hazards + 1, label = ('%s: %s'):format(v.label, h), cleared = false, by = d.name } end
        Framework.Notify(src, 'Hazards identified: ' .. table.concat(found, ', '), 'warning', 9000)
    else
        v.done[action] = true
        if action == 'spill' then v.leak = false end
        if action == 'isolate' or action == 'spill' then
            for _, h in ipairs(inc.hazards) do
                if h.label:find(v.label, 1, true) and ((action == 'isolate' and h.label:find('HV', 1, true)) or (action == 'spill' and h.label:find('Fuel', 1, true))) then h.cleared, h.by = true, d.name end
            end
        end
    end
    for _, it in ipairs({ a.item, a.item2 }) do Incidents.UseEquipment(inc, Config.ItemLabels[it] or it) end
    Incidents.Log(inc, ('%s: %s'):format(v.label, label), d.name)
    Entity(e).state:set('rsvxWreck', wreckBag(v), true)
    if v.leak and (action == 'door' or action == 'pillar') and math.random() < 0.25 then
        Incidents.NewFire(inc, GetEntityCoords(e), 35, 'vehicle')
        Incidents.Log(inc, ('%s: leaking fuel ignited during cutting'):format(v.label))
        Incidents.NotifyAttending(inc, 'Fuel ignited at ' .. v.label .. '!', 'error')
        Incidents.SyncFires(inc)
    end
    Incidents.SyncScene(inc)
    return true, label
end)

-- Specialist ---------------------------------------------------------------

local function specContext(src, incId)
    local inc = Incidents.Get(incId)
    if not inc or not inc.rescue or inc.rescue.finished or not Perm.OnDuty(src) then return nil end
    if not Security.Near(src, inc.rescue.op, 10.0) then return nil end
    return inc, Config.Specialist[inc.rescue.kind].stages[inc.rescue.stage]
end

lib.callback.register('rsvx_fire:spec:begin', function(src, incId)
    local inc, st = specContext(src, incId)
    if not inc then return false, L('too_far') end
    local ok, why = gate(src, st.item, nil, st.qualification, st.helpers, inc.rescue.op, st.uniform, st.ba)
    if not ok then return false, why end
    Security.Begin(src, ('spec:%d:%d'):format(inc.id, inc.rescue.stage), st.duration)
    return true, st.duration, st.label
end)

lib.callback.register('rsvx_fire:spec:complete', function(src, incId)
    local inc, st = specContext(src, incId)
    if not inc or not Security.Complete(src, ('spec:%d:%d'):format(inc.id, inc.rescue.stage)) then return false end
    local d = Framework.GetData(src)
    local spec = Config.Specialist[inc.rescue.kind]
    inc.rescue.done[st.key] = d.name
    if st.item then Incidents.UseEquipment(inc, Config.ItemLabels[st.item] or st.item) end
    Incidents.Log(inc, L('stage_done', st.label), d.name)
    if inc.rescue.stage >= #spec.stages then
        inc.rescue.finished = true
        local c = inc.casualties[1]
        if c and spec.finish ~= 'none' then
            c.freeingSince = os.time()
            setCasState(inc, c, 'freeing', { finish = spec.finish, target = { x = inc.rescue.op.x, y = inc.rescue.op.y, z = inc.rescue.op.z } })
        else
            for _, h in ipairs(inc.hazards) do h.cleared, h.by = true, d.name end
            Incidents.Log(inc, 'Hazardous release made safe', d.name)
        end
    else
        inc.rescue.stage = inc.rescue.stage + 1
    end
    Incidents.SyncScene(inc)
    return true
end)

-- Casualty handling ----------------------------------------------------------

local function casContext(src, incId, casId, dist)
    local inc = Incidents.Get(incId)
    local c = inc and findCas(inc, casId)
    local e = c and inc.entities.peds[c.id]
    if not e or not DoesEntityExist(e) then return nil end
    if not Security.Near(src, GetEntityCoords(e), dist or 3.5) then return nil end
    return inc, c, e
end

lib.callback.register('rsvx_fire:casualty:carry', function(src, incId, casId)
    local inc, c, e = casContext(src, incId, casId)
    if not inc or not Perm.OnDuty(src) then return false, L('too_far') end
    if c.state ~= 'trapped' or c.kind ~= 'fire' then return false end
    for _, other in ipairs(inc.casualties) do
        if other.carrier == src and other.state == 'carried' then return false, 'You are already carrying someone.' end
    end
    if Config.BA.enforceZones and Incidents.InSmoke(GetEntityCoords(e)) and not BA.IsWearing(src) then return false, L('ba_required') end
    c.carrier = src
    setCasState(inc, c, 'carried', { carrier = src })
    Incidents.Log(inc, ('Casualty %s located and being removed'):format(c.id), Framework.GetData(src).name)
    return true, c.net
end)

lib.callback.register('rsvx_fire:casualty:place', function(src, incId, casId)
    local inc = Incidents.Get(incId)
    local c = inc and findCas(inc, casId)
    if not c or c.carrier ~= src or c.state ~= 'carried' then return false end
    local pos = Security.Coords(src)
    local _, fd = Incidents.NearestFire(inc, pos, true)
    local safe = not fd or fd >= Config.Casualty.safeDistance
    c.carrier = nil
    setCasState(inc, c, safe and 'rescued' or 'trapped', { place = { x = pos.x, y = pos.y, z = pos.z } })
    if safe then Incidents.Log(inc, ('Casualty %s rescued to a place of safety'):format(c.id), Framework.GetData(src).name) end
    return true, safe
end)

lib.callback.register('rsvx_fire:casualty:handover', function(src, incId, casId)
    local inc, c = casContext(src, incId, casId, 4.0)
    if not inc or c.state ~= 'rescued' then return false end
    local d = Framework.GetData(src)
    local isAmbulance = false
    for _, j in ipairs(Config.Integrations.ambulance.jobs) do if d and d.job == j and d.onduty then isAmbulance = true end end
    if isAmbulance then
        handed(inc, c, d.name, true)
        return true
    end
    if not Perm.OnDuty(src) then return false end
    if Integrations.Available('ambulance') then return false, 'Ambulance crews are on duty - hand the casualty over to them.' end
    handed(inc, c, d.name, false)
    return true
end)

-- Used by external ambulance resources.
exports('HandoverCasualty', function(src, incidentRef, casId)
    for _, inc in pairs(Incidents.active) do
        if inc.ref == incidentRef then
            local c = findCas(inc, casId)
            if c and c.state == 'rescued' then
                handed(inc, c, src and Framework.GetData(src) and Framework.GetData(src).name or 'Ambulance', true)
                return true
            end
        end
    end
    return false
end)

AddEventHandler('rsvx_fire:server:offDuty', function(src)
    for _, inc in pairs(Incidents.active) do
        for _, c in ipairs(inc.casualties) do
            if c.carrier == src and c.state == 'carried' then
                c.carrier = nil
                setCasState(inc, c, 'trapped')
            end
        end
    end
end)
