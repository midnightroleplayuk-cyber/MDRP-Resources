Appliances = { spawned = {}, byNet = {} }
local Spawned = Appliances.spawned

local function stashId(plate) return 'rsvx_appl_' .. plate:gsub('%s', '') end
Appliances.StashId = stashId

local function registerStash(plate, label)
    local groups = {}
    for job in pairs(Config.Departments) do groups[job] = 0 end
    exports.ox_inventory:RegisterStash(stashId(plate), label .. ' (' .. plate .. ')', 40, 200000, false, groups)
end

function Appliances.StockMeta(item)
    if item == Config.BA.item then return { pressure = Config.BA.capacity, serial = ('BA-%04d'):format(math.random(1000, 9999)) } end
    if Config.Extinguishers[item] then return { charge = 100 } end
end

function Appliances.FromNet(netId)
    local plate = Appliances.byNet[netId]
    local ap = plate and Spawned[plate]
    if ap and DoesEntityExist(ap.entity) then return ap end
end

-- Hydrant feed plus the standpipe prop that shows it.
function Appliances.SetFeed(ap, hydrant)
    if ap.standpipe and DoesEntityExist(ap.standpipe) then DeleteEntity(ap.standpipe) end
    ap.standpipe = nil
    ap.feed = hydrant
    if hydrant then ap.standpipe = SpawnWorldProp('standpipe', hydrant, GetEntityHeading(ap.entity)) end
end

function Appliances.Pressure(ap)
    return ap.pressure or Config.Appliances[ap.key].pumpPressure
end

-- Water coming in from a hydrant or a tanker.
function Appliances.Supplied(ap)
    return ap.feed ~= nil or ap.supplyFrom ~= nil
end

local function unlinkTransfer(ap)
    local other = ap.transferTo and Spawned[ap.transferTo]
    if other then other.supplyFrom = nil end
    local from = ap.supplyFrom and Spawned[ap.supplyFrom]
    if from then from.transferTo = nil end
    ap.transferTo, ap.supplyFrom = nil, nil
end

function Appliances.Point(ap, kind, idx)
    local p = Utils.Offset(GetEntityCoords(ap.entity), GetEntityHeading(ap.entity), Editor.Offset(ap.key, kind, idx))
    return vec3(p.x, p.y, p.z)
end

function Appliances.Near(src, ap, dist)
    return ap and DoesEntityExist(ap.entity) and Security.Near(src, GetEntityCoords(ap.entity), dist or 8.0)
end

function Appliances.Of(src)
    for _, ap in pairs(Spawned) do
        if ap.owner == src then return ap end
    end
end

function Appliances.SyncHoses()
    local hoses, feeds = {}, {}
    for src, s in pairs(Spray.state) do
        if s.kind == 'hose' then
            local ap = Spawned[s.plate]
            if ap then hoses[src] = { veh = ap.net, prop = s.prop, type = s.hose, off = s.off } end
        end
    end
    local transfers = {}
    for plate, ap in pairs(Spawned) do
        if ap.feed then feeds[plate] = { veh = ap.net, x = ap.feed.x, y = ap.feed.y, z = ap.feed.z, off = Editor.Offset(ap.key, 'inlet') } end
        local to = ap.transferTo and Spawned[ap.transferTo]
        if to then transfers[plate] = { from = ap.net, to = to.net, offA = Editor.Offset(ap.key, 'transfer'), offB = Editor.Offset(to.key, 'inlet') } end
    end
    TriggerClientEvent('rsvx_fire:client:hoses', -1, hoses, feeds, transfers)
end

lib.callback.register('rsvx_fire:garage:list', function(src, stationId)
    local d = Perm.Info(src)
    local st = Config.Stations[stationId]
    if not d or not st then return {} end
    local list = {}
    for key, a in pairs(Config.Appliances) do
        for _, s in ipairs(a.stations) do
            if s == stationId then
                list[#list + 1] = {
                    key = key, label = a.label, locked = d.grade < a.minGrade or not Quals.Check(src, a.qualification, true),
                    qualification = a.qualification and Config.Qualifications.list[a.qualification].label or nil, minGrade = a.minGrade,
                }
            end
        end
    end
    table.sort(list, function(x, y) return x.label < y.label end)
    return list
end)

local function freeSpawn(st)
    local vehicles = GetAllVehicles()
    for _, sp in ipairs(st.garage.spawns) do
        local free = true
        for _, v in ipairs(vehicles) do
            if #(GetEntityCoords(v) - sp.xyz) < 3.5 then free = false break end
        end
        if free then return sp end
    end
end

local function fleetRow(stationId, key, a)
    local row = MySQL.single.await('SELECT * FROM rsvx_fire_appliances WHERE station = ? AND vehicle = ? AND stored = 1 LIMIT 1', { stationId, key })
    if row then return row, false end
    local plate
    repeat
        plate = ('%s%05d'):format(Config.Garage.platePrefix, math.random(0, 99999)):sub(1, 8)
    until not MySQL.scalar.await('SELECT 1 FROM rsvx_fire_appliances WHERE plate = ?', { plate })
    local callsign = ('%s-%s'):format(stationId:upper():sub(1, 3), key:upper())
    MySQL.insert.await('INSERT INTO rsvx_fire_appliances (plate, vehicle, station, callsign, water, foam, hoses) VALUES (?, ?, ?, ?, ?, ?, ?)',
        { plate, key, stationId, callsign, a.water, a.foam, a.hoses })
    return MySQL.single.await('SELECT * FROM rsvx_fire_appliances WHERE plate = ?', { plate }), true
end

lib.callback.register('rsvx_fire:garage:spawn', function(src, stationId, key)
    local ok, d = Perm.Require(src, 'vehicle.spawn')
    local st, a = Config.Stations[stationId], Config.Appliances[key]
    if not ok or not st or not a then return false end
    if not FR_NearStationPoint(src, stationId, 'garage', 5.0) then return false, L('too_far') end
    if not Security.Rate(src, 'spawn', 5000) then return false, L('slow_down') end
    if d.grade < a.minGrade then return false, L('no_permission') end
    if not Quals.Check(src, a.qualification) then return false end
    local allowed = false
    for _, s in ipairs(a.stations) do if s == stationId then allowed = true end end
    if not allowed then return false end
    if Appliances.Of(src) then return false, 'Return your current appliance first.' end
    local sp = freeSpawn(st)
    if not sp then return false, 'All appliance bays are blocked.' end

    local row, fresh = fleetRow(stationId, key, a)
    local veh = CreateVehicleServerSetter(joaat(a.model), 'automobile', sp.x, sp.y, sp.z, sp.w)
    local timeout = GetGameTimer() + 5000
    while not DoesEntityExist(veh) and GetGameTimer() < timeout do Wait(50) end
    if not DoesEntityExist(veh) then return false, 'Vehicle failed to spawn.' end
    SetVehicleNumberPlateText(veh, row.plate)
    local net = NetworkGetNetworkIdFromEntity(veh)
    Entity(veh).state:set('rsvxAppliance', { plate = row.plate, key = key }, true)
    Entity(veh).state:set('fuel', row.fuel, true)

    MySQL.update('UPDATE rsvx_fire_appliances SET stored = 0 WHERE plate = ?', { row.plate })
    registerStash(row.plate, a.label)
    if fresh then
        for item, n in pairs(a.stock or {}) do
            for _ = 1, n do exports.ox_inventory:AddItem(stashId(row.plate), item, 1, Appliances.StockMeta(item)) end
        end
    end

    Spawned[row.plate] = {
        plate = row.plate, key = key, label = a.label, callsign = row.callsign, station = stationId, entity = veh, net = net,
        water = row.water, foam = row.foam, hoses = row.hoses, hosesOut = 0, pumpOn = false, feed = nil, owner = src, driver = src,
        pressure = a.pumpPressure, tankFill = true, foamRatio = 3,
    }
    Appliances.byNet[net] = row.plate
    Framework.GiveKeys(src, veh, row.plate)
    DB.Audit(d.name, 'appliance_spawn', { plate = row.plate, key = key, station = stationId })
    return true, { net = net, livery = a.livery, extras = a.extras, fuel = row.fuel, body = row.body, engine = row.engine, plate = row.plate }
end)

local function save(ap, stored)
    local e = ap.entity
    local fuel = (DoesEntityExist(e) and Entity(e).state.fuel) or 100
    local body = DoesEntityExist(e) and GetVehicleBodyHealth(e) or 1000
    local engine = DoesEntityExist(e) and GetVehicleEngineHealth(e) or 1000
    MySQL.update.await('UPDATE rsvx_fire_appliances SET water = ?, foam = ?, hoses = ?, fuel = ?, body = ?, engine = ?, stored = ? WHERE plate = ?',
        { math.floor(ap.water), math.floor(ap.foam), ap.hoses + ap.hosesOut, fuel, body, engine, stored and 1 or 0, ap.plate })
end

function Appliances.Remove(ap)
    for src, s in pairs(Spray.state) do
        if s.plate == ap.plate then Spray.Stop(src) end
    end
    save(ap, true)
    unlinkTransfer(ap)
    Appliances.SetFeed(ap, nil)
    if DoesEntityExist(ap.entity) then DeleteEntity(ap.entity) end
    Appliances.byNet[ap.net] = nil
    Spawned[ap.plate] = nil
    Appliances.SyncHoses()
end

lib.callback.register('rsvx_fire:garage:store', function(src, netId, stationId)
    local ap = Appliances.FromNet(netId)
    local st = Config.Stations[stationId]
    if not ap or not st or not Perm.OnDuty(src) then return false end
    if #(GetEntityCoords(ap.entity) - st.garage.returnPoint) > st.garage.returnRadius then return false, L('too_far') end
    if not Security.Near(src, GetEntityCoords(ap.entity), 10.0) then return false, L('too_far') end
    if ap.station ~= stationId then MySQL.update('UPDATE rsvx_fire_appliances SET station = ? WHERE plate = ?', { stationId, ap.plate }) end
    Appliances.Remove(ap)
    return true
end)

lib.callback.register('rsvx_fire:appliance:info', function(src, netId)
    local ap = Appliances.FromNet(netId)
    if not ap or not Perm.OnDuty(src) then return nil end
    local a = Config.Appliances[ap.key]
    local deliveries = {}
    for s, st in pairs(Spray.state) do
        if st.plate == ap.plate then
            local ped = GetPlayerPed(s)
            local from = st.kind == 'hose' and Appliances.Point(ap, st.pkind, st.pidx) or GetEntityCoords(ap.entity)
            local len = ped ~= 0 and #(GetEntityCoords(ped) - from) or 0
            local d = Framework.GetData(s)
            deliveries[#deliveries + 1] = {
                name = d and d.name or '?', hose = st.kind == 'hose' and Config.Hoses[st.hose].label or 'Monitor',
                length = math.floor(len), agent = st.agent,
                pressure = ap.pumpOn and Utils.round(Sim.pressure(Appliances.Pressure(ap), Config.Water.lossPerMetre, st.kind == 'hose' and len or 0), 1) or 0,
            }
        end
    end
    local to, from = ap.transferTo and Spawned[ap.transferTo], ap.supplyFrom and Spawned[ap.supplyFrom]
    return {
        plate = ap.plate, label = ap.label, callsign = ap.callsign, category = a.category,
        water = math.floor(ap.water), waterMax = a.water, foam = math.floor(ap.foam), foamMax = a.foam,
        hoses = ap.hoses, hosesOut = ap.hosesOut, reels = a.reels, pumpOn = ap.pumpOn, hasPump = a.pumpPressure > 0,
        feed = ap.feed ~= nil, supplyFrom = from and from.callsign or nil, transferTo = to and to.callsign or nil,
        monitor = a.monitor ~= nil, stash = stashId(ap.plate),
        pressure = Appliances.Pressure(ap), maxPressure = Config.Water.maxPumpPressure, tankFill = ap.tankFill, foamRatio = ap.foamRatio,
        foamRatios = Config.Water.foamRatios, deliveries = deliveries, engine = DoesEntityExist(ap.entity) and GetIsVehicleEngineRunning(ap.entity),
    }
end)

lib.callback.register('rsvx_fire:appliance:set', function(src, netId, field, value)
    local ap = Appliances.FromNet(netId)
    if not ap or not Perm.OnDuty(src) or not Appliances.Near(src, ap, 8.0) then return false, L('too_far') end
    if not Security.Rate(src, 'pumpset', 150) then return false end
    if field == 'pressure' then
        if not Quals.Check(src, 'pump_operator') then return false end
        local v = Security.Num(value, 0, Config.Water.maxPumpPressure)
        if not v then return false end
        ap.pressure = Utils.round(v, 1)
    elseif field == 'tankFill' then
        ap.tankFill = value == true
    elseif field == 'foamRatio' then
        local ok = false
        for _, r in ipairs(Config.Water.foamRatios) do if r == value then ok = true end end
        if not ok then return false end
        ap.foamRatio = value
    else
        return false
    end
    return true
end)

-- Tanker (or any appliance with water) pumping into another appliance's inlet.
lib.callback.register('rsvx_fire:appliance:transfer', function(src, netId, targetNet)
    local ap = Appliances.FromNet(netId)
    if not ap or not Perm.OnDuty(src) or not Appliances.Near(src, ap, 8.0) then return false, L('too_far') end
    if not targetNet then
        unlinkTransfer(ap)
        Appliances.SyncHoses()
        return true
    end
    local target = Appliances.FromNet(targetNet)
    if not target or target == ap then return false, 'No appliance to transfer into.' end
    if Config.Appliances[target.key].water <= 0 then return false, ('%s has no water tank.'):format(target.callsign) end
    if ap.water <= 0 then return false, 'This tank is empty.' end
    if #(Appliances.Point(ap, 'transfer') - Appliances.Point(target, 'inlet')) > Config.Water.transferLength then return false, 'The other appliance is too far away for the transfer line.' end
    if not Security.Rate(src, 'transfer', 2000) then return false end
    unlinkTransfer(ap)
    if target.supplyFrom then unlinkTransfer(Spawned[target.supplyFrom] or target) end
    ap.transferTo, target.supplyFrom = target.plate, ap.plate
    local inc = Incidents.AttendingOf(src)
    if inc then Incidents.Log(inc, ('Water transfer %s to %s'):format(ap.callsign, target.callsign), Framework.GetData(src).name) end
    Appliances.SyncHoses()
    return true, target.callsign
end)

lib.callback.register('rsvx_fire:appliance:pump', function(src, netId, state)
    local ap = Appliances.FromNet(netId)
    if not ap or not Perm.OnDuty(src) or not Appliances.Near(src, ap, 6.0) then return false, L('too_far') end
    if Config.Appliances[ap.key].pumpPressure <= 0 then return false, 'This appliance has no pump.' end
    if state and not Quals.Check(src, 'pump_operator') then return false end
    if state and #GetEntityVelocity(ap.entity) > 1.0 then return false, 'Appliance must be stationary.' end
    ap.pumpOn = state == true
    local inc = Incidents.AttendingOf(src)
    if inc then Incidents.Log(inc, ('Pump %s on %s'):format(ap.pumpOn and 'engaged' or 'disengaged', ap.callsign), Framework.GetData(src).name) end
    return true
end)

lib.callback.register('rsvx_fire:appliance:hydrant', function(src, netId, hydrant)
    local ap = Appliances.FromNet(netId)
    if not ap or not Perm.OnDuty(src) then return false end
    if not hydrant then
        Appliances.SetFeed(ap, nil)
        Appliances.SyncHoses()
        return true
    end
    hydrant = Security.Vec(hydrant)
    if not hydrant or not Security.Near(src, hydrant, 3.0) then return false, L('too_far') end
    if #(Appliances.Point(ap, 'inlet') - hydrant) > Config.Water.hydrantFeedLength then return false, 'The appliance inlet is too far from the hydrant.' end
    if not Quals.Check(src, 'pump_operator') then return false end
    if not Security.Rate(src, 'hydrant', 2000) then return false end
    Appliances.SetFeed(ap, hydrant)
    local inc = Incidents.AttendingOf(src)
    if inc then
        Incidents.Log(inc, ('Hydrant feed established to %s'):format(ap.callsign), Framework.GetData(src).name)
        Incidents.UseEquipment(inc, 'Hydrant connection')
    end
    Appliances.SyncHoses()
    return true
end)

local function stationFor(src, point)
    for id, st in pairs(Config.Stations) do
        local c = point == 'refill' and st.garage.refill or st.garage.returnPoint
        if Security.Near(src, c, point == 'refill' and 8.0 or st.garage.returnRadius) then return id, st end
    end
end

lib.callback.register('rsvx_fire:garage:serviceBegin', function(src, netId, kind)
    local ap = Appliances.FromNet(netId)
    if not ap or not Perm.Require(src, 'station.maintain') then return false end
    local stId = stationFor(src, kind == 'refill' and 'refill' or 'bay')
    if not stId or not Appliances.Near(src, ap, 10.0) then return false, L('too_far') end
    local secs = kind == 'refill' and Config.Garage.refillSeconds or Config.Garage.maintainSeconds
    Security.Begin(src, 'service:' .. kind .. ':' .. ap.plate, secs)
    return true, secs
end)

lib.callback.register('rsvx_fire:garage:serviceDone', function(src, netId, kind)
    local ap = Appliances.FromNet(netId)
    if not ap or not Security.Complete(src, 'service:' .. kind .. ':' .. ap.plate) then return false end
    local a, d = Config.Appliances[ap.key], Framework.GetData(src)
    if kind == 'refill' then
        ap.water, ap.foam, ap.hoses = a.water, a.foam, a.hoses - ap.hosesOut
        for item, n in pairs(a.stock or {}) do
            local have = exports.ox_inventory:GetItemCount(stashId(ap.plate), item) or 0
            for _ = have + 1, n do exports.ox_inventory:AddItem(stashId(ap.plate), item, 1, Appliances.StockMeta(item)) end
        end
    else
        local owner = NetworkGetEntityOwner(ap.entity)
        TriggerClientEvent('rsvx_fire:client:repairVehicle', owner, ap.net)
        MySQL.update('UPDATE rsvx_fire_appliances SET body = 1000, engine = 1000, last_service = NOW() WHERE plate = ?', { ap.plate })
    end
    DB.Audit(d.name, 'appliance_' .. kind, ap.plate)
    MySQL.insert('INSERT INTO rsvx_fire_station_log (station, kind, author, message) VALUES (?, ?, ?, ?)',
        { ap.station, 'maintenance', d.name, ('%s %s'):format(kind == 'refill' and 'Refilled and restocked' or 'Serviced and repaired', ap.callsign) })
    return true
end)

-- Hydrant feeds top the tank up; feeds break if the appliance drives off.
CreateThread(function()
    while true do
        Wait(1000)
        local changed = false
        for plate, ap in pairs(Spawned) do
            if not DoesEntityExist(ap.entity) then
                unlinkTransfer(ap)
                if ap.standpipe and DoesEntityExist(ap.standpipe) then DeleteEntity(ap.standpipe) end
                Appliances.byNet[ap.net] = nil
                Spawned[plate] = nil
                MySQL.update('UPDATE rsvx_fire_appliances SET stored = 1, water = ?, foam = ?, hoses = ? WHERE plate = ?', { math.floor(ap.water), math.floor(ap.foam), ap.hoses + ap.hosesOut, plate })
                changed = true
            elseif ap.feed then
                if #(Appliances.Point(ap, 'inlet') - ap.feed) > Config.Water.hydrantFeedLength + 5.0 then
                    Appliances.SetFeed(ap, nil)
                    changed = true
                elseif ap.tankFill then
                    ap.water = math.min(Config.Appliances[ap.key].water, ap.water + Config.Water.hydrantRefillPerSecond)
                end
            end
            local to = ap.transferTo and Spawned[ap.transferTo]
            if ap.transferTo and (not to or not DoesEntityExist(to.entity) or #(Appliances.Point(ap, 'transfer') - Appliances.Point(to, 'inlet')) > Config.Water.transferLength + 5.0) then
                unlinkTransfer(ap)
                changed = true
            elseif to and to.tankFill then
                local n = math.min(Config.Water.transferPerSecond, ap.water, Config.Appliances[to.key].water - to.water)
                if n > 0 then ap.water, to.water = ap.water - n, to.water + n end
            end
            local ped = GetPedInVehicleSeat(ap.entity, -1)
            if ped ~= 0 then
                local owner = NetworkGetEntityOwner(ped)
                if owner and Perm.OnDuty(owner) then ap.driver = owner end
            end
        end
        if changed then Appliances.SyncHoses() end
    end
end)

AddEventHandler('rsvx_fire:server:offDuty', function(src)
    local ap = Appliances.Of(src)
    if ap and not GetPlayerName(src) then ap.owner = nil end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for _, ap in pairs(Spawned) do
        if DoesEntityExist(ap.entity) then DeleteEntity(ap.entity) end
        if ap.standpipe and DoesEntityExist(ap.standpipe) then DeleteEntity(ap.standpipe) end
        MySQL.update('UPDATE rsvx_fire_appliances SET stored = 1, water = ?, foam = ?, hoses = ? WHERE plate = ?', { math.floor(ap.water), math.floor(ap.foam), ap.hoses + ap.hosesOut, ap.plate })
    end
end)

CreateThread(function()
    DB.Await()
    MySQL.update('UPDATE rsvx_fire_appliances SET stored = 1')
end)
