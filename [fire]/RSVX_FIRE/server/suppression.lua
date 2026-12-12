Spray = { state = {} }
local State = Spray.state
local Spawned = Appliances.spawned

local function msg(src, text, kind)
    if Security.Rate(src, 'spraymsg', 3000) then Framework.Notify(src, text, kind or 'error') end
end

local function logUse(src, label)
    local inc = Incidents.AttendingOf(src)
    if inc then Incidents.UseEquipment(inc, label) end
end

local function relayFx(src, on, pitch, rel)
    local s = State[src]
    TriggerClientEvent('rsvx_fire:client:sprayFx', -1, src, on and {
        kind = s.kind, agent = s.agent, mode = s.mode, pitch = pitch or 0.0, rel = rel or 0.0,
        veh = s.kind == 'monitor' and Spawned[s.plate] and Spawned[s.plate].net or nil,
        off = s.kind == 'monitor' and Spawned[s.plate] and Editor.Offset(Spawned[s.plate].key, 'monitor') or nil,
    } or nil)
end

function Spray.Stop(src)
    local s = State[src]
    if not s then return end
    State[src] = nil
    if s.kind == 'hose' then
        local ap = Spawned[s.plate]
        if ap and Config.Hoses[s.hose].usesLength then
            ap.hosesOut = math.max(0, ap.hosesOut - 1)
            ap.hoses = ap.hoses + 1
        end
        Appliances.SyncHoses()
    elseif s.kind == 'ext' and GetPlayerName(src) then
        local slot = exports.ox_inventory:GetSlot(src, s.slot)
        if not slot or slot.name ~= s.item then
            slot = exports.ox_inventory:GetSlotWithItem(src, s.item)
        end
        if slot then
            local meta = slot.metadata or {}
            meta.charge = math.floor(s.charge)
            exports.ox_inventory:SetMetadata(src, slot.slot, meta)
        end
    end
    TriggerClientEvent('rsvx_fire:client:sprayFx', -1, src, nil)
    TriggerClientEvent('rsvx_fire:client:sprayStopped', src)
end

lib.callback.register('rsvx_fire:hose:take', function(src, netId, hoseType, propNet)
    local ap, h = Appliances.FromNet(netId), Config.Hoses[hoseType]
    if not ap or not h or type(h) ~= 'table' or not Perm.OnDuty(src) then return false end
    local pkind, pidx = hoseType == 'reel' and 'reel' or 'outlet', nil
    if pkind == 'outlet' then
        local pc, best = Security.Coords(src), nil
        for i in ipairs(Editor.Outlets(ap.key)) do
            local d = #(pc - Appliances.Point(ap, 'outlet', i))
            if not best or d < best then pidx, best = i, d end
        end
    end
    if not Security.Near(src, Appliances.Point(ap, pkind, pidx), 6.0) then return false, L('too_far') end
    if not Security.Rate(src, 'hose', 1500) then return false, L('slow_down') end
    local a = Config.Appliances[ap.key]
    if a.pumpPressure <= 0 then return false, 'This appliance has no pump.' end
    if hoseType == 'reel' and not a.reels then return false, 'No hose reels on this appliance.' end
    if h.usesLength and ap.hoses <= 0 then return false, 'No hose lengths left on this appliance.' end
    Spray.Stop(src)
    if h.usesLength then ap.hoses, ap.hosesOut = ap.hoses - 1, ap.hosesOut + 1 end
    State[src] = { kind = 'hose', hose = hoseType, plate = ap.plate, prop = tonumber(propNet), agent = 'water', mode = 'jet', last = GetGameTimer(), pkind = pkind, pidx = pidx, off = Editor.Offset(ap.key, pkind, pidx) }
    Appliances.SyncHoses()
    logUse(src, h.label)
    return true, { label = h.label, length = h.length, foam = h.foam, plate = ap.plate, off = State[src].off }
end)

lib.callback.register('rsvx_fire:monitor:take', function(src, netId)
    local ap = Appliances.FromNet(netId)
    if not ap or not Perm.OnDuty(src) then return false end
    local a = Config.Appliances[ap.key]
    if not a.monitor then return false end
    if not Appliances.Near(src, ap, 6.0) then return false, L('too_far') end
    Spray.Stop(src)
    State[src] = { kind = 'monitor', plate = ap.plate, agent = 'water', mode = 'jet', last = GetGameTimer() }
    logUse(src, 'Monitor - ' .. ap.callsign)
    return true, { off = Editor.Offset(ap.key, 'monitor'), range = a.monitor.range, net = ap.net }
end)

lib.callback.register('rsvx_fire:ext:equip', function(src, slotId)
    local slot = exports.ox_inventory:GetSlot(src, tonumber(slotId) or -1)
    local e = slot and Config.Extinguishers[slot.name]
    if not e then return false end
    if State[src] and State[src].kind == 'ext' and State[src].slot == slot.slot then
        Spray.Stop(src)
        return true, nil
    end
    local charge = slot.metadata and slot.metadata.charge or 100
    if charge <= 0 then return false, 'Extinguisher is empty. Recharge it at a station.' end
    Spray.Stop(src)
    State[src] = { kind = 'ext', item = slot.name, slot = slot.slot, agent = e.agent, mode = 'jet', charge = charge, last = GetGameTimer() }
    logUse(src, Config.ItemLabels[slot.name] or slot.name)
    return true, { prop = e.prop, agent = e.agent, charge = charge, range = e.range }
end)

lib.callback.register('rsvx_fire:hose:stow', function(src)
    Spray.Stop(src)
    return true
end)

lib.callback.register('rsvx_fire:nozzle', function(src, mode)
    local s = State[src]
    if not s or s.kind ~= 'hose' or not Config.Nozzle[mode] then return false end
    s.mode = mode
    return true
end)

lib.callback.register('rsvx_fire:foam', function(src, on)
    local s = State[src]
    if not s or s.kind == 'ext' then return false end
    local ap = Spawned[s.plate]
    if on then
        if s.kind == 'hose' and not Config.Hoses[s.hose].foam then return false, 'This line has no foam inductor.' end
        if not ap or ap.foam <= 0 then return false, 'No foam concentrate on this appliance.' end
    end
    s.agent = on and 'foam' or 'water'
    if on then logUse(src, 'Foam concentrate') end
    return true
end)

RegisterNetEvent('rsvx_fire:server:sprayFx', function(on, pitch, rel)
    local src = source
    if not State[src] or not Security.Rate(src, 'sprayfx', 120) then return end
    relayFx(src, on == true, Security.Num(pitch, -90, 90) or 0.0, Security.Num(rel, -720, 720) or 0.0)
end)

function Spray.Apply(src, hit, agent, power, flow, radius)
    local eff = Config.Effectiveness[agent]
    local reach = radius + 1.5
    local t = os.time()
    local k0 = State[src] and State[src].kind == 'ext' and Config.Fire.extinguisherRate or 1
    for _, inc in pairs(Incidents.active) do
        if #inc.fires > 0 and Utils.dist2d(inc.coords, hit) < inc.radius + 40.0 then
            for _, f in ipairs(inc.fires) do
                local d = Utils.dist(f, hit)
                if d <= reach then
                    if f.s == 1 then
                        if f.c == 'electrical' and Config.Conductive[agent] then
                            if Security.Rate(src, 'shock', 4000) then
                                TriggerClientEvent('rsvx_fire:client:shock', src)
                                Framework.Notify(src, L('electrocuted'), 'error')
                            end
                        else
                            local k = Sim.knockdown(eff[f.c] or 0.5, power, flow, d, reach) * Config.Fire.knockdownRate * (k0 or 1)
                            f.i = Utils.clamp(f.i - k, 0, 100)
                            if k > 0 then
                                local p = Framework.GetPlayer(src)
                                if p then
                                    inc.contrib = inc.contrib or {}
                                    inc.contrib[p.PlayerData.citizenid] = (inc.contrib[p.PlayerData.citizenid] or 0) + k
                                end
                            end
                            if f.i <= 0 then
                                f.s, f.ov, f.ra = 2, 0, t + Config.Fire.reigniteSeconds
                            elseif k < 0 and f.i >= 60 and math.random() < 0.08 then
                                Incidents.NewFire(inc, Sim.spreadPoint(f, math.random(0, 359), 2.0, 5.0), 30, f.c)
                            end
                        end
                    else
                        f.ov = math.min(100, f.ov + 12 * Config.Fire.dampingRate * math.max(0.2, eff[f.c] or 0.5) * math.max(flow, 0.3))
                    end
                end
            end
        end
    end
end

RegisterNetEvent('rsvx_fire:server:spray', function(hit)
    local src = source
    local s = State[src]
    if not s or not Security.Rate(src, 'spray', 220) then return end
    hit = Security.Vec(hit)
    if not hit then return end
    local now = GetGameTimer()
    local dt = Utils.clamp((now - (s.last or now)) / 1000, 0.1, 0.6)
    s.last = now
    local pc = GetEntityCoords(GetPlayerPed(src))
    local origin, range, radius, power, flow

    if s.kind == 'ext' then
        local e = Config.Extinguishers[s.item]
        if s.charge <= 0 then return msg(src, 'Extinguisher empty.') end
        s.charge = math.max(0, s.charge - e.drainPerTick * (dt / 0.3))
        origin, range, radius, power, flow = pc, e.range, e.radius, e.power, 1.0
    else
        local ap = Spawned[s.plate]
        if not ap or not DoesEntityExist(ap.entity) then return Spray.Stop(src) end
        local a = Config.Appliances[ap.key]
        local vc = GetEntityCoords(ap.entity)
        if not ap.pumpOn then return msg(src, L('hose_no_pressure')) end
        if s.kind == 'hose' then
            local h, nz = Config.Hoses[s.hose], Config.Nozzle[s.mode]
            local dist = #(pc - Appliances.Point(ap, s.pkind, s.pidx))
            if dist > h.length + 2.0 then return msg(src, L('hose_too_far')) end
            flow = Sim.flowFactor(Sim.pressure(Appliances.Pressure(ap), Config.Water.lossPerMetre, dist), Config.Water.nominalPressure, Config.Water.minPressure) * h.flow
            if flow <= 0 then return msg(src, 'Insufficient pressure at the branch.') end
            origin, range, radius, power = pc, nz.range, nz.radius, nz.power
        else
            if #(pc - vc) > 8.0 then return Spray.Stop(src) end
            if a.monitor.needsFeed and not Appliances.Supplied(ap) then return msg(src, 'The monitor needs a hydrant or relay feed.') end
            origin, range, radius, power, flow = Appliances.Point(ap, 'monitor'), a.monitor.range, 4.5, 1.0, a.monitor.flow
        end
        if s.agent == 'foam' then
            ap.foam = ap.foam - Config.Water.foamPerSecond * flow * dt * (ap.foamRatio or 3) / 3
            if ap.foam <= 0 then
                ap.foam, s.agent = 0, 'water'
                msg(src, 'Foam concentrate exhausted - water only.', 'warning')
            end
        end
        if not (Appliances.Supplied(ap) and (a.water == 0 or not ap.tankFill)) then
            local need = Config.Water.litresPerSecond * flow * dt
            if ap.water < need then
                ap.water = 0
                return msg(src, L('hose_tank_empty'))
            end
            ap.water = ap.water - need
        end
    end

    if #(origin - hit) > range + 3.0 then return end
    Spray.Apply(src, hit, s.agent, power, flow, radius)
    if Config.Decals.agents[s.agent] and Security.Rate(src, 'decal', Config.Decals.everyMs) then
        TriggerClientEvent('rsvx_fire:client:decal', -1, hit, s.agent, s.mode)
    end
end)

lib.callback.register('rsvx_fire:spray:status', function(src)
    local s = State[src]
    if not s then return nil end
    if s.kind == 'ext' then return { charge = math.floor(s.charge) } end
    local ap = Spawned[s.plate]
    if not ap then return nil end
    local a = Config.Appliances[ap.key]
    local dist = #(GetEntityCoords(GetPlayerPed(src)) - (s.kind == 'hose' and Appliances.Point(ap, s.pkind, s.pidx) or GetEntityCoords(ap.entity)))
    local pressure = ap.pumpOn and Sim.pressure(Appliances.Pressure(ap), Config.Water.lossPerMetre, s.kind == 'hose' and dist or 0) or 0
    return { water = math.floor(ap.water), waterMax = a.water, foam = math.floor(ap.foam), pressure = Utils.round(pressure, 1), agent = s.agent, mode = s.mode, feed = Appliances.Supplied(ap), length = s.kind == 'hose' and Config.Hoses[s.hose].length or nil, distance = math.floor(dist) }
end)

AddEventHandler('rsvx_fire:server:offDuty', function(src)
    Spray.Stop(src)
end)
