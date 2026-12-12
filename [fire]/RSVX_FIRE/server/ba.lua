BA = { wearers = {} }
local W = BA.wearers

function BA.IsWearing(src)
    return W[src] ~= nil
end

function BA.Entry(inc, cid)
    local e = inc.ba.entries[cid]
    return e and not e.exited and e or nil
end

function BA.Board(inc)
    local out = {}
    for cid, e in pairs(inc.ba.entries) do
        local w = e.src and W[e.src]
        local pressure = w and math.floor(w.pressure) or e.exitPressure or e.pressure
        out[#out + 1] = {
            citizenid = cid, name = e.name, serial = e.serial, entered = e.entered, entryPressure = e.pressure,
            pressure = pressure, whistle = e.whistle, exited = e.exited, distress = w and w.distress or false,
            overdue = not e.exited and os.time() > e.whistle,
        }
    end
    table.sort(out, function(a, b) return a.entered < b.entered end)
    return { eco = inc.ba.eco, entries = out, evacuating = inc.ba.evacuating }
end

local function findSlot(src, serial)
    for _, slot in pairs(exports.ox_inventory:Search(src, 'slots', Config.BA.item) or {}) do
        if slot.metadata and slot.metadata.serial == serial then return slot end
    end
end

local function saveCylinder(src, w)
    local slot = findSlot(src, w.serial)
    if slot then
        local meta = slot.metadata
        meta.pressure = math.floor(w.pressure)
        exports.ox_inventory:SetMetadata(src, slot.slot, meta)
    end
end

function BA.Remove(src)
    local w = W[src]
    if not w then return end
    if GetPlayerName(src) then saveCylinder(src, w) end
    W[src] = nil
    TriggerClientEvent('rsvx_fire:client:ba', src, nil)
end

lib.callback.register('rsvx_fire:ba:toggle', function(src, slotId)
    if W[src] then
        for _, inc in pairs(Incidents.active) do
            local d = Framework.GetData(src)
            if d and BA.Entry(inc, d.citizenid) then return false, 'Collect your tally from entry control before removing your set.' end
        end
        BA.Remove(src)
        return true, false
    end
    if not Perm.OnDuty(src) then return false, L('not_on_duty') end
    if Config.BA.requireQualification and not Quals.Check(src, 'ba') then return false end
    local slot = exports.ox_inventory:GetSlot(src, tonumber(slotId) or -1)
    if not slot or slot.name ~= Config.BA.item then return false end
    local meta = slot.metadata or {}
    if not meta.serial then
        meta.serial = ('BA-%04d'):format(math.random(1000, 9999))
        meta.pressure = meta.pressure or Config.BA.capacity
        exports.ox_inventory:SetMetadata(src, slot.slot, meta)
    end
    if (meta.pressure or 0) <= Config.BA.whistle then return false, 'Cylinder below whistle pressure - service it at a station.' end
    W[src] = { serial = meta.serial, pressure = meta.pressure, distress = false, warned = false }
    TriggerClientEvent('rsvx_fire:client:ba', src, { pressure = meta.pressure, serial = meta.serial, capacity = Config.BA.capacity, whistle = Config.BA.whistle })
    return true, true
end)

lib.callback.register('rsvx_fire:ba:eco', function(src, incId)
    local inc = Incidents.Get(incId)
    if not inc or not Perm.OnDuty(src) or not Quals.Check(src, 'ba_eco') then return false end
    if not Security.Near(src, inc.coords, inc.radius + 40.0) then return false, L('too_far') end
    local d = Framework.GetData(src)
    local c = Security.Coords(src)
    inc.ba.eco = { citizenid = d.citizenid, name = d.name, x = c.x, y = c.y, z = c.z, h = (GetEntityHeading(GetPlayerPed(src)) + 180.0) % 360 }
    Incidents.Log(inc, ('BA entry control point established by %s'):format(d.name), d.name)
    Incidents.UseEquipment(inc, 'BA entry control board')
    Incidents.SyncScene(inc)
    return true
end)

local function atEco(src, inc)
    local e = inc.ba.eco
    return e and Security.Near(src, e, Config.BA.ecoRadius + 1.0)
end

lib.callback.register('rsvx_fire:ba:tallyIn', function(src, incId)
    local inc = Incidents.Get(incId)
    local w = W[src]
    if not inc or not w or not atEco(src, inc) then return false, 'You must be wearing BA at the entry control point.' end
    if inc.ba.evacuating then return false, 'Evacuation in progress - entry closed.' end
    local d = Framework.GetData(src)
    if BA.Entry(inc, d.citizenid) then return false, 'Already committed.' end
    local entered = os.time()
    inc.ba.entries[d.citizenid] = {
        src = src, name = d.name, serial = w.serial, pressure = math.floor(w.pressure), entered = entered,
        whistle = entered + Sim.timeToWhistle(w.pressure, Config.BA.whistle, Config.BA.consumptionPerMin),
    }
    inc.ba.entries[d.citizenid].logId = MySQL.insert.await('INSERT INTO rsvx_fire_ba_log (incident_ref, citizenid, name, serial, entry_pressure) VALUES (?, ?, ?, ?, ?)',
        { inc.ref, d.citizenid, d.name, w.serial, math.floor(w.pressure) })
    Incidents.Log(inc, ('%s under air - %d bar, set %s'):format(d.name, math.floor(w.pressure), w.serial), inc.ba.eco.name)
    TriggerClientEvent('rsvx_fire:client:baCommitted', src, inc.id, true)
    return true
end)

local function tallyOut(inc, cid, by)
    local e = inc.ba.entries[cid]
    if not e or e.exited then return end
    local w = e.src and W[e.src]
    e.exited = os.time()
    e.exitPressure = w and math.floor(w.pressure) or 0
    if e.logId then MySQL.update('UPDATE rsvx_fire_ba_log SET exit_pressure = ?, exited_at = NOW() WHERE id = ?', { e.exitPressure, e.logId }) end
    Incidents.Log(inc, ('%s withdrawn - %d bar'):format(e.name, e.exitPressure), by)
    if e.src then TriggerClientEvent('rsvx_fire:client:baCommitted', e.src, inc.id, false) end
    if w then w.distress = false end
end

lib.callback.register('rsvx_fire:ba:tallyOut', function(src, incId)
    local inc = Incidents.Get(incId)
    if not inc or not atEco(src, inc) then return false, L('too_far') end
    local d = Framework.GetData(src)
    if not BA.Entry(inc, d.citizenid) then return false end
    tallyOut(inc, d.citizenid, inc.ba.eco.name)
    if inc.ba.evacuating then
        local remaining = false
        for _, e in pairs(inc.ba.entries) do if not e.exited then remaining = true end end
        if not remaining then
            inc.ba.evacuating = false
            Incidents.Log(inc, 'Evacuation complete - all BA crews accounted for')
        end
    end
    return true
end)

function BA.Evacuate(inc, by)
    inc.ba.evacuating = true
    Incidents.Log(inc, 'EMERGENCY EVACUATION ordered', by)
    for _, e in pairs(inc.ba.entries) do
        if not e.exited and e.src then TriggerClientEvent('rsvx_fire:client:evacuate', e.src, inc.ref) end
    end
    for _, a in pairs(inc.attending) do
        if a.src then TriggerClientEvent('rsvx_fire:client:evacuate', a.src, inc.ref) end
    end
end

function BA.CloseIncident(inc)
    for cid in pairs(inc.ba.entries) do tallyOut(inc, cid, 'System') end
end

RegisterNetEvent('rsvx_fire:server:distress', function(on)
    local src = source
    local w = W[src]
    if not w or not Security.Rate(src, 'distress', 2000) then return end
    w.distress = on == true
    local d = Framework.GetData(src)
    local c = Security.Coords(src)
    local inc
    for _, i in pairs(Incidents.active) do if BA.Entry(i, d.citizenid) then inc = i end end
    if w.distress then
        if inc then Incidents.Log(inc, ('DISTRESS SIGNAL - %s'):format(d.name)) end
        for _, p in ipairs(Perm.OnDutyPlayers()) do
            TriggerClientEvent('rsvx_fire:client:distress', p, src, d.name, c, true)
        end
    else
        if inc then Incidents.Log(inc, ('Distress cancelled - %s'):format(d.name)) end
        for _, p in ipairs(Perm.OnDutyPlayers()) do TriggerClientEvent('rsvx_fire:client:distress', p, src, d.name, c, false) end
    end
end)

lib.callback.register('rsvx_fire:ba:service', function(src, stationId)
    if not Perm.Require(src, 'station.maintain') then return false end
    if not FR_NearStationPoint(src, stationId, 'baService', 4.0) then return false, L('too_far') end
    if W[src] then return false, 'Remove your set first.' end
    local serviced = 0
    for _, slot in pairs(exports.ox_inventory:Search(src, 'slots', Config.BA.item) or {}) do
        local meta = slot.metadata or {}
        meta.pressure = Config.BA.capacity
        meta.serial = meta.serial or ('BA-%04d'):format(math.random(1000, 9999))
        meta.serviced = os.date('%Y-%m-%d %H:%M')
        exports.ox_inventory:SetMetadata(src, slot.slot, meta)
        serviced = serviced + 1
    end
    for item in pairs(Config.Extinguishers) do
        for _, slot in pairs(exports.ox_inventory:Search(src, 'slots', item) or {}) do
            local meta = slot.metadata or {}
            meta.charge = 100
            exports.ox_inventory:SetMetadata(src, slot.slot, meta)
            serviced = serviced + 1
        end
    end
    if serviced > 0 then
        local d = Framework.GetData(src)
        MySQL.insert('INSERT INTO rsvx_fire_station_log (station, kind, author, message) VALUES (?, ?, ?, ?)', { stationId, 'maintenance', d.name, ('Serviced %d BA sets / extinguishers'):format(serviced) })
    end
    return true, serviced
end)

-- Server-side air consumption. Exertion is read from the ped's velocity.
CreateThread(function()
    local step = 5
    while true do
        Wait(step * 1000)
        for src, w in pairs(W) do
            local ped = GetPlayerPed(src)
            if ped == 0 then
                W[src] = nil
            else
                local rate = Config.BA.consumptionPerMin / 60 * step
                if #GetEntityVelocity(ped) > 4.0 then rate = rate * Config.BA.exertionMultiplier end
                w.pressure = math.max(0, w.pressure - rate)
                local warn = w.pressure <= Config.BA.whistle
                if warn and not w.warned then
                    w.warned = true
                    Framework.Notify(src, L('ba_low', math.floor(w.pressure)), 'error', 10000)
                end
                TriggerClientEvent('rsvx_fire:client:baPressure', src, math.floor(w.pressure), warn)
                if w.pressure <= 0 then Framework.Notify(src, L('ba_empty'), 'error', 10000) end
            end
        end
        for _, inc in pairs(Incidents.active) do
            for cid, e in pairs(inc.ba.entries) do
                if not e.exited and not e.overdueLogged and os.time() > e.whistle + 120 then
                    e.overdueLogged = true
                    Incidents.Log(inc, ('BA wearer %s OVERDUE - initiate emergency procedures'):format(e.name))
                    Incidents.NotifyAttending(inc, ('BA wearer %s is overdue at %s'):format(e.name, inc.ref), 'error')
                end
            end
        end
    end
end)

AddEventHandler('rsvx_fire:server:offDuty', function(src)
    BA.Remove(src)
end)
