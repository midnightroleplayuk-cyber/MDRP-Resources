Vehicles = {}

--[[
    `out` is the server's record of every vehicle this resource has put in the
    world. Together with a plate scan of all entities it is what stops the
    same vehicle being taken out twice.
]]
local out = {}        -- [plate] = { entity, owner, fleet = { garage, identifier }, metres, lastReport }
local byEntity = {}   -- [entity] = plate
local scanCache = { at = -100000, map = {} }

-- ------------------------------------------------------------------ tracking

--- @return table map of plate -> entity for every vehicle currently in the world
function Vehicles.scan(force)
    local now = GetGameTimer()
    if not force and now - scanCache.at < 2000 then return scanCache.map end
    local map = {}
    local all = GetAllVehicles()
    for i = 1, #all do
        local plate = Utils.plate(GetVehicleNumberPlateText(all[i]))
        if plate ~= '' then map[plate] = all[i] end
    end
    scanCache.at, scanCache.map = now, map
    return map
end

local function invalidateScan()
    scanCache.at = -100000
end

function Vehicles.find(plate)
    local t = out[plate]
    if t and DoesEntityExist(t.entity) and Utils.plate(GetVehicleNumberPlateText(t.entity)) == plate then
        return t.entity
    end
    local entity = Vehicles.scan(true)[plate]
    if entity and DoesEntityExist(entity) then return entity end
    return nil
end

function Vehicles.track(plate, entity, info)
    info = info or {}
    info.entity = entity
    info.metres = info.metres or 0
    info.lastReport = GetGameTimer()
    out[plate] = info
    byEntity[entity] = plate
end

function Vehicles.untrack(plate)
    local t = out[plate]
    if t then byEntity[t.entity] = nil end
    out[plate] = nil
    invalidateScan()
end

function Vehicles.tracked(plate)
    return out[plate]
end

--- Removes a vehicle from the world if it is there.
function Vehicles.despawn(plate)
    local entity = Vehicles.find(plate)
    if entity then DeleteEntity(entity) end
    Vehicles.untrack(plate)
    return entity ~= nil
end

AddEventHandler('entityRemoved', function(entity)
    local plate = byEntity[entity]
    if not plate then return end
    byEntity[entity] = nil
    if out[plate] and out[plate].entity == entity then out[plate] = nil end
    invalidateScan()
end)

-- ------------------------------------------------------------------- helpers

local function entityFrom(netId)
    if type(netId) ~= 'number' then return nil end
    local entity = NetworkGetEntityFromNetworkId(netId)
    if not entity or entity == 0 or not DoesEntityExist(entity) or GetEntityType(entity) ~= 2 then return nil end
    return entity
end

local function occupied(vehicle)
    for seat = -1, 14 do
        local ped = GetPedInVehicleSeat(vehicle, seat)
        if ped and ped ~= 0 then return true end
    end
    return false
end

local function intList(raw, hi)
    if type(raw) ~= 'table' then return nil end
    local list = {}
    for i = 1, math.min(#raw, 12) do
        local n = Security.int(raw[i], 0, hi, nil)
        if n then list[#list + 1] = n end
    end
    return #list > 0 and list or nil
end

--- Condition reported by a client, forced into sane ranges.
--- @return table main { fuel, engine, body, dirt }, table extra (stored as JSON)
local function cleanCondition(c, v)
    if type(c) ~= 'table' then
        return { fuel = v.fuel, engine = v.engine, body = v.body, dirt = v.dirt }, v.cond or {}
    end
    local main = {
        fuel = Utils.clamp(c.fuel, 0, 100, v.fuel or 100),
        engine = Utils.clamp(c.engine, -4000, 1000, v.engine or 1000),
        body = Utils.clamp(c.body, 0, 1000, v.body or 1000),
        dirt = Utils.clamp(c.dirt, 0, 15, v.dirt or 0),
    }
    local extra = { tank = Utils.clamp(c.tank, -1000, 1000, 1000) }
    if c.livery ~= nil then extra.livery = Security.int(c.livery, -1, 200, -1) end
    if type(c.extras) == 'table' then
        local extras, n = {}, 0
        for id, on in pairs(c.extras) do
            local idx = Security.int(id, 0, 30, nil)
            if idx and n < 31 then
                extras[tostring(idx)] = on == true or on == 1
                n = n + 1
            end
        end
        if n > 0 then extra.extras = extras end
    end
    extra.tyres = intList(c.tyres, 47)
    extra.doors = intList(c.doors, 7)
    extra.windows = intList(c.windows, 13)
    if type(c.dents) == 'table' then
        local dents = {}
        for i = 1, math.min(#c.dents, 105) do
            local d = c.dents[i]
            if type(d) == 'table' and tonumber(d[1]) and tonumber(d[2]) and tonumber(d[3]) and tonumber(d[4]) then
                dents[#dents + 1] = {
                    Utils.clamp(d[1], -10, 10, 0), Utils.clamp(d[2], -15, 15, 0),
                    Utils.clamp(d[3], -5, 5, 0), Utils.clamp(d[4], 0, 3, 0),
                }
            end
        end
        if #dents > 0 then extra.dents = dents end
    end
    return main, extra
end

--- Properties reported by a client. The plate and model are never taken from
--- the client: they are overwritten with what the server knows.
local function cleanProps(props, v, entityModel)
    if type(props) ~= 'table' then return nil end
    local ok, encoded = pcall(json.encode, props)
    if not ok or #encoded > Config.Security.maxPropsBytes then return nil end
    props.plate = v.rawPlate
    props.model = entityModel
    return props
end

local function bagFor(v)
    local props = v.props or {}
    props.plate = v.rawPlate
    local cond = Utils.copy(v.cond or {})
    cond.fuel, cond.engine, cond.body, cond.dirt = v.fuel, v.engine, v.body, v.dirt
    return { plate = Utils.trim(v.rawPlate), props = props, cond = cond, mileage = v.mileage or 0 }
end

local function blocked(point)
    local radius = Config.Spawn.clearRadius
    local all = GetAllVehicles()
    for i = 1, #all do
        if Utils.dist(GetEntityCoords(all[i]), point) < radius then return true end
    end
    return false
end

local function serverKeys(src, vehicle)
    if Config.Keys ~= 'auto' and Config.Keys ~= 'qbx_vehiclekeys' then return end
    if GetResourceState('qbx_vehiclekeys') ~= 'started' then return end
    pcall(function() exports.qbx_vehiclekeys:GiveKeys(src, vehicle, true) end)
end

--- Creates the vehicle on the server at the first clear bay.
--- @return number|nil entity, number|string netId or error key
local function spawn(g, wantIndex, modelHash, vtype, bag)
    local count = #g.spawns
    if count == 0 then return nil, 'spawn_invalid' end
    local first = Security.int(wantIndex, 1, count, 1)

    local point
    for offset = 0, count - 1 do
        local candidate = g.spawns[((first - 1 + offset) % count) + 1]
        if not blocked(candidate) then
            point = candidate
            break
        end
    end
    if not point then return nil, 'spawn_blocked' end

    local vehicle = CreateVehicleServerSetter(modelHash, vtype, point.x + 0.0, point.y + 0.0, point.z + 0.0, point.w + 0.0)
    if not vehicle or vehicle == 0 then return nil, 'spawn_failed' end

    local deadline = GetGameTimer() + Config.Spawn.timeout
    while true do
        if DoesEntityExist(vehicle) then
            local owner = NetworkGetEntityOwner(vehicle)
            if owner and owner > 0 then break end
        end
        if GetGameTimer() > deadline then
            if DoesEntityExist(vehicle) then DeleteEntity(vehicle) end
            return nil, 'spawn_failed'
        end
        Wait(50)
    end

    SetVehicleNumberPlateText(vehicle, bag.plate)
    Entity(vehicle).state:set('rsvxGarage', bag, true)
    invalidateScan()
    return vehicle, NetworkGetNetworkIdFromEntity(vehicle)
end

--- Takes an owned vehicle from "not in the world" to "in the world".
--- The database is marked out before the entity is created, and put back
--- exactly as it was if anything goes wrong.
--- @return number|nil netId, string|nil error
local function bringOut(src, g, v, p)
    if Vehicles.find(v.plate) then
        if v.state ~= 'out' then DB.update(v, { state = 'out' }) end
        return nil, 'already_out'
    end

    local hash = Utils.hash(v.model)
    if not hash then return nil, 'model_missing' end
    local vtype = v.vtype or v.typeGuess or (Utils.validType(p.vtype) and p.vtype) or 'automobile'

    local before = { state = v.state, garage = v.garage }
    local leaving = { state = 'out' }
    -- A vehicle leaving the pound needs a real garage on record to go back to.
    local home = v.garage and Garages.get(v.garage)
    if not home or home.type == 'impound' then leaving.garage = Config.DefaultGarages[v.kind] end
    DB.update(v, leaving)

    local ok, vehicle, netId = pcall(spawn, g, p.spawn, hash, vtype, bagFor(v))
    if not ok or not vehicle then
        DB.update(v, before)
        if not ok then print(('^1[%s] spawn error for %s: %s^0'):format(RES, v.plate, tostring(vehicle))) end
        return nil, ok and netId or 'spawn_failed'
    end

    Vehicles.track(v.plate, vehicle, { owner = v.owner })
    serverKeys(src, vehicle)
    return netId
end

--- Undo for bringOut when a later step (payment) fails.
local function putBack(v, before)
    Vehicles.despawn(v.plate)
    DB.update(v, before)
end

--- What the interface is allowed to know about a vehicle.
function Vehicles.public(v, g, identifier, record, world)
    local inWorld = v.state == 'out' and world ~= nil and world[v.plate] ~= nil
    local home = v.garage and Garages.get(v.garage)
    local here = v.state == 'stored' and v.garage == g.id
    local roaming = Config.Storage.globalRetrieval and (g.type == 'public' or g.type == 'personal')
        and home ~= nil and (home.type == 'public' or home.type == 'personal')

    local p = {
        plate = v.plate,
        model = v.model,
        state = v.state,
        kind = v.kind,
        vtype = v.typeGuess,
        garage = v.garage,
        garageLabel = home and home.label or nil,
        fuel = v.fuel,
        engine = v.engine,
        body = v.body,
        dirt = v.dirt,
        mileage = v.mileage or 0,
        nickname = v.nickname,
        favourite = v.favourite,
        mine = v.owner == identifier,
        here = here,
        inWorld = inWorld,
        lost = v.state == 'out' and not inWorld,
        canTake = g.type ~= 'impound' and v.state == 'stored' and (here or (roaming and v.owner == identifier)),
        canTransfer = v.owner == identifier and v.state == 'stored' and Config.Transfer.enabled
            and Config.Transfer.kinds[v.kind] == true and (home == nil or Garages.transferable(home)),
    }

    if record then
        local lot = Garages.get(record.lot_id)
        p.impound = {
            id = record.id,
            reason = record.reason,
            officer = record.officer_name,
            fee = record.fee,
            at = record.impounded_at,
            releaseAt = record.release_at,
            hold = record.hold,
            lot = record.lot_id,
            lotLabel = lot and lot.label or record.lot_id,
            now = os.time(),
        }
    end
    return p
end

-- ------------------------------------------------------------------ take out

Security.register('vehicle:takeout', { cooldown = 1500 }, function(src, p, identifier)
    local g = Garages.get(p.garage)
    local plate = Security.plate(p.plate)
    if not g or not plate then return { ok = false, error = 'bad_request' } end
    if g.type == 'impound' then return { ok = false, error = 'bad_request' } end
    if not Security.near(src, g.coords, g.radius) then return { ok = false, error = 'too_far' } end
    if not Garages.canAccess(src, identifier, g) then return { ok = false, error = 'no_access' } end

    return Security.withLock('veh:' .. plate, function()
        local v = DB.getByPlate(plate)
        if not v then return { ok = false, error = 'not_found' } end

        local pooled = g.storage == 'shared' and v.garage == g.id
        if v.owner ~= identifier and not pooled then
            Security.flag(src, 'take out of a vehicle they do not own', plate)
            return { ok = false, error = 'not_owner' }
        end

        if v.state == 'impounded' then return { ok = false, error = 'is_impounded' } end
        if v.state ~= 'stored' then return { ok = false, error = 'not_stored' } end

        if v.garage ~= g.id then
            local home = Garages.get(v.garage)
            local roaming = Config.Storage.globalRetrieval
                and (g.type == 'public' or g.type == 'personal')
                and home and (home.type == 'public' or home.type == 'personal')
            if not roaming then return { ok = false, error = 'wrong_garage' } end
        end

        local vtype = v.vtype or v.typeGuess or (Utils.validType(p.vtype) and p.vtype) or nil
        if vtype and not Config.Kinds[g.kind][vtype] then return { ok = false, error = 'wrong_type' } end

        local netId, err = bringOut(src, g, v, p)
        if not netId then return { ok = false, error = err } end

        Log.add('takeout', src, plate, g.id)
        return { ok = true, message = 'taken_out', netId = netId, plate = plate }
    end)
end)

-- --------------------------------------------------------------------- fleet

local function fleetPlate(prefix)
    if not prefix or prefix == '' then prefix = 'FL' end
    local digits = 8 - #prefix
    for _ = 1, 20 do
        local plate = prefix .. ('%0' .. digits .. 'd'):format(math.random(0, math.floor(10 ^ digits) - 1))
        if not out[plate] and not DB.plateExists(plate) then return plate end
    end
    return nil
end

local function fleetOutFor(identifier)
    local n = 0
    for _, t in pairs(out) do
        if t.fleet and t.fleet.identifier == identifier and DoesEntityExist(t.entity) then n = n + 1 end
    end
    return n
end

Security.register('fleet:takeout', { cooldown = 2000 }, function(src, p, identifier)
    local g = Garages.get(p.garage)
    if not g then return { ok = false, error = 'bad_request' } end
    if not Security.near(src, g.coords, g.radius) then return { ok = false, error = 'too_far' } end
    local allowed, grade = Garages.canAccess(src, identifier, g)
    if not allowed then return { ok = false, error = 'no_access' } end

    local entry = g.vehicles[Security.int(p.index, 1, 200, 0)]
    if not entry then return { ok = false, error = 'bad_request' } end
    if grade < entry.minGrade then
        Security.flag(src, 'fleet vehicle above their grade', entry.model)
        return { ok = false, error = 'fleet_grade' }
    end
    if fleetOutFor(identifier) >= Config.Fleet.maxPerPlayer then return { ok = false, error = 'fleet_limit' } end

    local plate = fleetPlate(g.platePrefix)
    if not plate then return { ok = false, error = 'server_error' } end

    local vtype = Framework.vehicleType(entry.model) or (Utils.validType(p.vtype) and p.vtype) or 'automobile'
    if not Config.Kinds[g.kind][vtype] then return { ok = false, error = 'wrong_type' } end

    local props = Utils.copy(entry.props or {})
    props.plate = plate
    local bag = {
        plate = plate,
        props = props,
        cond = { fuel = 100, engine = 1000, body = 1000, dirt = 0, livery = entry.livery, extras = entry.extras },
        fleet = g.id,
    }

    local ok, vehicle, netId = pcall(spawn, g, p.spawn, Utils.hash(entry.model), vtype, bag)
    if not ok or not vehicle then
        return { ok = false, error = ok and netId or 'spawn_failed' }
    end

    Vehicles.track(plate, vehicle, { fleet = { garage = g.id, identifier = identifier } })
    serverKeys(src, vehicle)
    Log.add('fleet_out', src, plate, g.id, { model = entry.model })
    return { ok = true, message = 'fleet_out', netId = netId, plate = plate }
end)

-- --------------------------------------------------------------------- store

--- Collects everything worth saving from a vehicle that is about to leave the world.
local function snapshot(v, vehicle, p)
    local main, extra = cleanCondition(p.cond, v)
    local t = out[v.plate]
    local fields = {
        fuel = main.fuel,
        engine = main.engine,
        body = main.body,
        dirt = main.dirt,
        cond = extra,
        vtype = GetVehicleType(vehicle),
        mileage = (v.mileage or 0) + (t and t.metres or 0),
        props = cleanProps(p.props, v, GetEntityModel(vehicle)),
    }
    if not Utils.validType(fields.vtype) then fields.vtype = nil end
    return fields
end

Security.register('vehicle:store', { cooldown = 1500 }, function(src, p, identifier)
    local g = Garages.get(p.garage)
    local vehicle = entityFrom(p.netId)
    if not g or not vehicle then return { ok = false, error = 'bad_request' } end
    if not Security.near(src, g.coords, g.radius + 5.0) then return { ok = false, error = 'too_far' } end
    if Utils.dist(GetEntityCoords(vehicle), g.coords) > g.radius + Config.Security.distanceSlack then
        return { ok = false, error = 'too_far' }
    end
    if not Security.near(src, GetEntityCoords(vehicle), 12.0) then return { ok = false, error = 'too_far' } end
    if not Garages.canAccess(src, identifier, g) then return { ok = false, error = 'no_access' } end

    -- The plate is read from the entity on the server, never from the request.
    local plate = Utils.plate(GetVehicleNumberPlateText(vehicle))
    if plate == '' then return { ok = false, error = 'not_owned' } end

    return Security.withLock('veh:' .. plate, function()
        if Config.Storage.requireEmpty and occupied(vehicle) then return { ok = false, error = 'not_empty' } end

        local t = out[plate]
        if t and t.fleet and t.entity == vehicle then
            if #g.vehicles == 0 then return { ok = false, error = 'not_fleet_garage' } end
            DeleteEntity(vehicle)
            Vehicles.untrack(plate)
            Log.add('fleet_return', src, plate, g.id)
            return { ok = true, message = 'fleet_returned', plate = plate }
        end

        if g.type == 'impound' then return { ok = false, error = 'cannot_store_here' } end
        if g.storage == 'none' then return { ok = false, error = 'no_personal_storage' } end

        local v = DB.getByPlate(plate)
        if not v then return { ok = false, error = 'not_owned' } end

        if not Utils.sameModel(GetEntityModel(vehicle), v.model) then
            Security.flag(src, 'stored a vehicle whose model does not match its plate', plate)
            return { ok = false, error = 'model_mismatch' }
        end

        local mine = v.owner == identifier
        local pooled = g.storage == 'shared' and v.garage == g.id
        local courtesy = Config.Storage.allowNonOwnerStore and g.type == 'public'
        if not mine and not pooled and not courtesy then return { ok = false, error = 'not_owner' } end
        if v.state == 'impounded' then return { ok = false, error = 'is_impounded' } end

        local vtype = GetVehicleType(vehicle)
        local accepted, reason = Garages.accepts(g, vtype, v.model)
        if not accepted then return { ok = false, error = reason } end


        local fields = snapshot(v, vehicle, p)
        fields.garage, fields.state = g.id, 'stored'
        DB.update(v, fields)

        DeleteEntity(vehicle)
        Vehicles.untrack(plate)
        Log.add('store', src, plate, g.id, { owner = not mine and v.owner or nil })
        return { ok = true, message = 'stored', plate = plate }
    end)
end)

-- ------------------------------------------------------------- owner actions

local function ownedBy(src, identifier, rawPlate, action)
    local plate = Security.plate(rawPlate)
    if not plate then return nil, { ok = false, error = 'bad_request' } end
    local v = DB.getByPlate(plate)
    if not v then return nil, { ok = false, error = 'not_found' } end
    if v.owner ~= identifier then
        Security.flag(src, action .. ' on a vehicle they do not own', plate)
        return nil, { ok = false, error = 'not_owner' }
    end
    return v
end

Security.register('vehicle:rename', { cooldown = 1000 }, function(src, p, identifier)
    if not Config.UI.allowRename then return { ok = false, error = 'no_permission' } end
    local v, fail = ownedBy(src, identifier, p.plate, 'rename')
    if not v then return fail end
    local name = Security.text(p.name or '', 28)
    if name == nil then return { ok = false, error = 'name_invalid' } end
    name = name:gsub('[^%w%s%-%.\'&]', '')
    DB.update(v, { nickname = name ~= '' and name or false })
    return { ok = true, message = 'renamed', nickname = name ~= '' and name or nil }
end)

Security.register('vehicle:favourite', { cooldown = 300 }, function(src, p, identifier)
    if not Config.UI.allowFavourite then return { ok = false, error = 'no_permission' } end
    local v, fail = ownedBy(src, identifier, p.plate, 'favourite')
    if not v then return fail end
    DB.update(v, { favourite = p.value == true })
    return { ok = true, favourite = p.value == true }
end)

Security.register('vehicle:track', { cooldown = 3000 }, function(src, p, identifier)
    if not Config.UI.allowTrack then return { ok = false, error = 'no_permission' } end
    local v, fail = ownedBy(src, identifier, p.plate, 'track')
    if not v then return fail end
    local entity = Vehicles.find(v.plate)
    if not entity then return { ok = false, error = 'not_found' } end
    local c = GetEntityCoords(entity)
    return { ok = true, message = 'tracking', coords = { x = c.x, y = c.y, z = c.z } }
end)

Security.register('vehicle:details', { cooldown = 700 }, function(src, p, identifier)
    local plate = Security.plate(p.plate)
    if not plate then return { ok = false, error = 'bad_request' } end
    local v = DB.getByPlate(plate)
    if not v then return { ok = false, error = 'not_found' } end
    if v.owner ~= identifier and not Garages.isImpoundStaff(src) then return { ok = false, error = 'not_owner' } end

    local transfers = DB.transferHistory(plate, 10)
    for i = 1, #transfers do
        local from, to = Garages.get(transfers[i].from_garage), Garages.get(transfers[i].to_garage)
        transfers[i].fromLabel = from and from.label or transfers[i].from_garage
        transfers[i].toLabel = to and to.label or transfers[i].to_garage
    end
    return { ok = true, impounds = DB.impoundHistory(plate, 10), transfers = transfers, now = os.time() }
end)

--- Properties for the local preview shown before a vehicle is taken out.
Security.register('vehicle:preview', { cooldown = 1200 }, function(src, p, identifier)
    if not Config.UI.allowPreview then return { ok = false, error = 'no_permission' } end
    local g = Garages.get(p.garage)
    if not g or g.type == 'impound' then return { ok = false, error = 'bad_request' } end
    if not Security.near(src, g.coords, g.radius) then return { ok = false, error = 'too_far' } end
    local allowed, grade = Garages.canAccess(src, identifier, g)
    if not allowed then return { ok = false, error = 'no_access' } end

    if p.index ~= nil then
        local entry = g.vehicles[Security.int(p.index, 1, 200, 0)]
        if not entry or grade < entry.minGrade then return { ok = false, error = 'bad_request' } end
        return { ok = true, model = entry.model, props = entry.props or {}, cond = { livery = entry.livery, extras = entry.extras, dirt = 0 } }
    end

    local plate = Security.plate(p.plate)
    if not plate then return { ok = false, error = 'bad_request' } end
    local v = DB.getByPlate(plate)
    if not v then return { ok = false, error = 'not_found' } end
    if v.owner ~= identifier and not (g.storage == 'shared' and v.garage == g.id) then
        return { ok = false, error = 'not_owner' }
    end
    local cond = Utils.copy(v.cond or {})
    cond.dirt, cond.engine, cond.body = v.dirt, v.engine, v.body
    return { ok = true, model = v.model, props = v.props, cond = cond }
end)

-- ------------------------------------------------------------------- impound

local function pickLot(wanted, kind)
    local g = Garages.get(wanted)
    if g and g.type == 'impound' then return g end
    return Garages.firstOfType('impound', kind) or Garages.firstOfType('impound')
end

--- Impounds a vehicle by plate whether or not it is in the world.
--- Used by the admin tools and the export.
function Vehicles.impoundByPlate(plate, data, src)
    local v = DB.getByPlate(plate)
    if not v then return false, 'not_found' end
    if v.state == 'impounded' then return false, 'is_impounded' end
    local lot = pickLot(data.lot, v.kind)
    if not lot then return false, 'no_lot' end

    Vehicles.despawn(plate)
    DB.update(v, { state = 'impounded', garage = lot.id })
    local hours = Security.int(data.hours, 0, Config.Impound.maxHours, 0)
    DB.addImpound({
        plate = plate,
        owner = v.owner,
        lot = lot.id,
        officerId = src and src > 0 and Framework.identifier(src) or 'system',
        officerName = data.officerName or (src and src > 0 and Framework.charName(src)) or 'Staff',
        reason = Security.text(tostring(data.reason or ''), 200) or '',
        fee = Security.int(data.fee, 0, Config.Impound.maxFee, Config.Impound.defaultFee),
        hold = data.hold == true,
        releaseAt = os.time() + hours * 3600,
    })
    Log.add('impound', src, plate, lot.id, { reason = data.reason, fee = data.fee, hours = hours, hold = data.hold == true, byPlate = true })

    local online = Framework.sourceOf(v.owner)
    if online then Framework.notify(online, L('your_vehicle_impounded', plate, data.reason or '-'), 'error') end
    return true
end

--- Ends an impound without bringing the vehicle out: it goes to a garage instead.
function Vehicles.releaseToGarage(v, by)
    local g = Garages.get(Config.DefaultGarages[v.kind]) or Garages.firstOfType('public', v.kind)
    if not g then return nil end
    DB.releaseAllFor(v.plate, by)
    DB.update(v, { state = 'stored', garage = g.id })
    return g
end

Security.register('impound:check', { cooldown = 500 }, function(src)
    if not Garages.isImpoundStaff(src) then return { ok = false, error = 'not_staff' } end
    local lots = {}
    for _, g in pairs(Garages.all()) do
        if g.type == 'impound' then lots[#lots + 1] = { id = g.id, label = g.label, kind = g.kind } end
    end
    if #lots == 0 then return { ok = false, error = 'no_lot' } end
    table.sort(lots, function(a, b) return a.label < b.label end)
    return {
        ok = true,
        lots = lots,
        reasons = Config.Impound.reasons,
        defaultFee = Config.Impound.defaultFee,
        maxFee = Config.Impound.maxFee,
        maxHours = Config.Impound.maxHours,
    }
end)

Security.register('impound:create', { cooldown = 2000 }, function(src, p, identifier)
    if not Garages.isImpoundStaff(src) then
        Security.flag(src, 'impound without permission')
        return { ok = false, error = 'not_staff' }
    end
    local vehicle = entityFrom(p.netId)
    if not vehicle then return { ok = false, error = 'bad_request' } end
    if not Security.near(src, GetEntityCoords(vehicle), 12.0) then return { ok = false, error = 'too_far' } end

    local plate = Utils.plate(GetVehicleNumberPlateText(vehicle))
    return Security.withLock('veh:' .. plate, function()
        if occupied(vehicle) then return { ok = false, error = 'not_empty' } end

        local t = out[plate]
        local v = plate ~= '' and not (t and t.fleet) and DB.getByPlate(plate) or nil
        if not v then
            if not Config.Impound.deleteUnowned and not (t and t.fleet) then return { ok = false, error = 'not_owned' } end
            DeleteEntity(vehicle)
            Vehicles.untrack(plate)
            Log.add('impound_unowned', src, plate, nil)
            return { ok = true, message = 'impound_removed' }
        end
        if v.state == 'impounded' then return { ok = false, error = 'is_impounded' } end

        local vtype = GetVehicleType(vehicle)
        local lot = pickLot(p.lot, Utils.kindOf(vtype) or v.kind)
        if not lot then return { ok = false, error = 'no_lot' } end

        local reason = Security.text(p.reason or '', 200)
        if not reason or reason == '' then reason = 'No reason given' end
        local fee = Security.int(p.fee, 0, Config.Impound.maxFee, Config.Impound.defaultFee)
        local hours = Security.int(p.hours, 0, Config.Impound.maxHours, 0)
        local hold = p.hold == true

        local fields = Utils.sameModel(GetEntityModel(vehicle), v.model) and snapshot(v, vehicle, p) or {}
        fields.state, fields.garage = 'impounded', lot.id
        DB.update(v, fields)
        DB.addImpound({
            plate = plate,
            owner = v.owner,
            lot = lot.id,
            officerId = identifier,
            officerName = Framework.charName(src),
            reason = reason,
            fee = fee,
            hold = hold,
            releaseAt = os.time() + hours * 3600,
        })

        DeleteEntity(vehicle)
        Vehicles.untrack(plate)
        Log.add('impound', src, plate, lot.id, { reason = reason, fee = fee, hours = hours, hold = hold })

        local online = Framework.sourceOf(v.owner)
        if online then Framework.notify(online, L('your_vehicle_impounded', plate, reason), 'error') end
        return { ok = true, message = 'impounded', plate = plate }
    end)
end)

Security.register('impound:release', { cooldown = 2000 }, function(src, p, identifier)
    local g = Garages.get(p.garage)
    local id = Security.int(p.id, 1, 2 ^ 31, nil)
    if not g or g.type ~= 'impound' or not id then return { ok = false, error = 'bad_request' } end
    if not Security.near(src, g.coords, g.radius) then return { ok = false, error = 'too_far' } end

    local rec = DB.getImpound(id)
    if not rec or rec.released_at or rec.lot_id ~= g.id then return { ok = false, error = 'not_impounded' } end

    return Security.withLock('veh:' .. rec.plate, function()
        local v = DB.getByPlate(rec.plate)
        if not v then return { ok = false, error = 'not_found' } end
        if v.state ~= 'impounded' then
            DB.releaseImpound(id, 'system')
            return { ok = false, error = 'not_impounded' }
        end

        local staff = Garages.isImpoundStaff(src)
        local fee = 0
        if not (staff and p.staff == true) then
            if v.owner ~= identifier then
                Security.flag(src, 'release of a vehicle they do not own', rec.plate)
                return { ok = false, error = 'not_owner' }
            end
            if rec.hold then return { ok = false, error = 'on_hold' } end
            if os.time() < rec.release_at then return { ok = false, error = 'not_yet' } end
            fee = rec.fee
            if not Framework.canPay(src, fee, Config.Impound.account) then
                return { ok = false, error = 'no_money', args = { Utils.money(fee) } }
            end
        end

        local before = { state = 'impounded', garage = v.garage }
        local vtype = v.vtype or v.typeGuess or (Utils.validType(p.vtype) and p.vtype) or nil
        local fits = not vtype or Config.Kinds[g.kind][vtype]

        if not fits then
            -- A boat cannot be driven out of a car pound: hand it back to a garage instead.
            if not Framework.charge(src, fee, Config.Impound.account, 'impound-release') then
                return { ok = false, error = 'no_money', args = { Utils.money(fee) } }
            end
            local dest = Vehicles.releaseToGarage(v, identifier)
            if not dest then return { ok = false, error = 'server_error' } end
            Log.add('impound_release', src, rec.plate, g.id, { fee = fee, to = dest.id })
            return { ok = true, message = 'released_to_garage', args = { dest.label }, plate = rec.plate }
        end

        local netId, err = bringOut(src, g, v, p)
        if not netId then return { ok = false, error = err } end
        if not Framework.charge(src, fee, Config.Impound.account, 'impound-release') then
            putBack(v, before)
            return { ok = false, error = 'no_money', args = { Utils.money(fee) } }
        end

        DB.releaseImpound(id, identifier)
        Log.add('impound_release', src, rec.plate, g.id, { fee = fee, staff = fee == 0 and staff or nil })
        return { ok = true, message = 'released', netId = netId, plate = rec.plate }
    end)
end)

Security.register('impound:recover', { cooldown = 2000 }, function(src, p, identifier)
    local g = Garages.get(p.garage)
    local plate = Security.plate(p.plate)
    if not g or g.type ~= 'impound' or not plate then return { ok = false, error = 'bad_request' } end
    if not Security.near(src, g.coords, g.radius) then return { ok = false, error = 'too_far' } end

    return Security.withLock('veh:' .. plate, function()
        local v = DB.getByPlate(plate)
        if not v then return { ok = false, error = 'not_found' } end
        if v.owner ~= identifier then
            Security.flag(src, 'recovery of a vehicle they do not own', plate)
            return { ok = false, error = 'not_owner' }
        end
        if v.state ~= 'out' then return { ok = false, error = v.state == 'impounded' and 'is_impounded' or 'bad_request' } end
        if Vehicles.find(plate) then return { ok = false, error = 'in_world' } end

        local fee = Config.Impound.recoveryFee
        if not Framework.canPay(src, fee, Config.Impound.account) then
            return { ok = false, error = 'no_money', args = { Utils.money(fee) } }
        end

        local vtype = v.vtype or v.typeGuess or (Utils.validType(p.vtype) and p.vtype) or nil
        if vtype and not Config.Kinds[g.kind][vtype] then
            if not Framework.charge(src, fee, Config.Impound.account, 'vehicle-recovery') then
                return { ok = false, error = 'no_money', args = { Utils.money(fee) } }
            end
            local dest = Vehicles.releaseToGarage(v, identifier)
            if not dest then return { ok = false, error = 'server_error' } end
            Log.add('recover', src, plate, g.id, { fee = fee, to = dest.id })
            return { ok = true, message = 'released_to_garage', args = { dest.label }, plate = plate }
        end

        local before = { state = 'out', garage = v.garage }
        local netId, err = bringOut(src, g, v, p)
        if not netId then return { ok = false, error = err } end
        if not Framework.charge(src, fee, Config.Impound.account, 'vehicle-recovery') then
            putBack(v, before)
            return { ok = false, error = 'no_money', args = { Utils.money(fee) } }
        end

        Log.add('recover', src, plate, g.id, { fee = fee })
        return { ok = true, message = 'recovered', netId = netId, plate = plate }
    end)
end)

Security.register('impound:hold', { cooldown = 800 }, function(src, p)
    if not Garages.isImpoundStaff(src) then return { ok = false, error = 'not_staff' } end
    local id = Security.int(p.id, 1, 2 ^ 31, nil)
    local rec = id and DB.getImpound(id)
    if not rec or rec.released_at then return { ok = false, error = 'not_impounded' } end
    DB.setHold(id, p.hold == true)
    Log.add('impound_hold', src, rec.plate, rec.lot_id, { hold = p.hold == true })
    return { ok = true, message = 'saved', hold = p.hold == true }
end)

-- ------------------------------------------------------------------- mileage

RegisterNetEvent(EVT .. ':mileage', function(netId, metres)
    local src = source
    if not Security.throttle(src, 'mileage', 5000) then return end
    local vehicle = entityFrom(netId)
    metres = Utils.num(metres)
    if not vehicle or not metres or metres <= 0 then return end

    local plate = byEntity[vehicle]
    local t = plate and out[plate]
    if not t or t.fleet then return end
    if GetPedInVehicleSeat(vehicle, -1) ~= GetPlayerPed(src) and not Security.near(src, GetEntityCoords(vehicle), 30.0) then return end

    -- Nothing drives faster than 100 m/s for long, so cap what a client can claim.
    local now = GetGameTimer()
    local elapsed = (now - t.lastReport) / 1000.0
    t.lastReport = now
    t.metres = t.metres + math.min(metres, elapsed * 100.0)
end)

-- ------------------------------------------------------------ housekeeping

AddEventHandler('playerDropped', function()
    if not Config.Fleet.deleteOnDisconnect then return end
    local identifier = Framework.identifier(source)
    if not identifier then return end
    for plate, t in pairs(out) do
        if t.fleet and t.fleet.identifier == identifier then
            if DoesEntityExist(t.entity) and not occupied(t.entity) then DeleteEntity(t.entity) end
            Vehicles.untrack(plate)
        end
    end
end)

--- Runs once on start: works out which "out" vehicles are really still in
--- the world and deals with the ones that are not.
function Vehicles.reconcile()
    local world = Vehicles.scan(true)

    local all = GetAllVehicles()
    for i = 1, #all do
        local bag = Entity(all[i]).state.rsvxGarage
        if type(bag) == 'table' and bag.fleet then
            Vehicles.track(Utils.plate(bag.plate), all[i], { fleet = { garage = bag.fleet } })
        end
    end

    local plates = DB.outPlates()
    local missing, present = {}, 0
    for i = 1, #plates do
        local entity = world[plates[i]]
        if entity then
            Vehicles.track(plates[i], entity, {})
            present = present + 1
        else
            missing[#missing + 1] = plates[i]
        end
    end

    if Config.OnRestart == 'store' and #missing > 0 then
        DB.restore(missing)
    end
    return present, #missing
end

--- Removes tracked vehicles that have been left empty.
--- @return number how many were removed
function Vehicles.sweep(src)
    local removed = 0
    local snapshotOut = {}
    for plate, t in pairs(out) do snapshotOut[plate] = t end

    for plate, t in pairs(snapshotOut) do
        if DoesEntityExist(t.entity) and not occupied(t.entity) then
            if t.fleet then
                local online = t.fleet.identifier and Framework.sourceOf(t.fleet.identifier)
                if not online then
                    DeleteEntity(t.entity)
                    Vehicles.untrack(plate)
                    removed = removed + 1
                end
            else
                local v = DB.getByPlate(plate)
                local online = v and Framework.sourceOf(v.owner)
                if v and not (Config.Cleanup.ownerOfflineOnly and online) then
                    DeleteEntity(t.entity)
                    Vehicles.untrack(plate)
                    if Config.Cleanup.action == 'store' then
                        DB.update(v, { state = 'stored' })
                    end
                    removed = removed + 1
                end
            end
        end
    end

    Log.add('cleanup', src, nil, nil, { removed = removed, action = Config.Cleanup.action })
    return removed
end
