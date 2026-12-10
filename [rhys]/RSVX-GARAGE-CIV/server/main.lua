Boot = { ready = false }

Admin = {}

-- ---------------------------------------------------------------------- boot

MySQL.ready(function()
    if not Framework.id then return end

    local ok, problem = pcall(function()
        DB.init()
        local garages = Garages.load()
        local present, missing = Vehicles.reconcile()
        Boot.ready = true
        print(('[%s] ready on %s: %d garages, %d vehicles still out in the world, %d %s.'):format(
            RES, Framework.id, garages, present, missing,
            Config.OnRestart == 'store' and 'returned to their garages' or 'left for depot recovery'
        ))
    end)

    if not ok then
        print(('^1[%s] failed to start: %s^0'):format(RES, tostring(problem)))
        return
    end

    Garages.syncAll()
end)

if Config.Cleanup.intervalMinutes and Config.Cleanup.intervalMinutes > 0 then
    CreateThread(function()
        while true do
            Wait(Config.Cleanup.intervalMinutes * 60000)
            if Boot.ready then Vehicles.sweep(nil) end
        end
    end)
end

-- ------------------------------------------------------------- admin actions

local function reply(src, ok, key, ...)
    local text = L(key, ...)
    if src == 0 then
        print(('[%s] %s'):format(RES, text))
    else
        Framework.notify(src, text, ok and 'success' or 'error')
    end
end

function Admin.forceStore(src, plate, garageId)
    local v = DB.getByPlate(plate)
    if not v then return false, 'not_found' end
    local g = Garages.get(garageId)
    if g and (g.type == 'impound' or g.kind ~= v.kind) then return false, 'wrong_type' end
    g = g or Garages.get(Config.DefaultGarages[v.kind]) or Garages.firstOfType('public', v.kind)
    if not g then return false, 'no_garage_near' end

    return Security.withLock('veh:' .. plate, function()
        if v.state == 'impounded' then DB.releaseAllFor(plate, src and src > 0 and Framework.identifier(src) or 'admin') end
        Vehicles.despawn(plate)
        DB.update(v, { state = 'stored', garage = g.id })
        Log.add('admin_force_store', src, plate, g.id)
        return { ok = true, message = 'stored', garage = g.id, garageLabel = g.label }
    end)
end

function Admin.setOwner(src, plate, target)
    local v = DB.getByPlate(plate)
    if not v then return false, 'not_found' end
    local identifier, online = Garages.resolveTarget(target)
    if not identifier then return false, 'target_invalid' end
    DB.update(v, { owner = identifier, license = online and Framework.license(online) or nil })
    Log.add('admin_set_owner', src, plate, nil, { from = v.owner, to = identifier })
    return { ok = true, message = 'owner_changed', owner = identifier }
end

function Admin.release(src, plate)
    local v = DB.getByPlate(plate)
    if not v then return false, 'not_found' end
    if v.state ~= 'impounded' then return false, 'not_impounded' end
    local g = Vehicles.releaseToGarage(v, src and src > 0 and Framework.identifier(src) or 'admin')
    if not g then return false, 'no_garage_near' end
    Log.add('admin_release', src, plate, g.id)
    return { ok = true, message = 'released_to_garage', args = { g.label } }
end

function Admin.impound(src, plate, data)
    local ok, problem = Vehicles.impoundByPlate(plate, data, src)
    if not ok then return false, problem end
    return { ok = true, message = 'impounded' }
end

--- Turns the (result | false, error) shape above into a request reply.
local function asReply(result, problem)
    if result == false or result == nil then return { ok = false, error = problem or 'server_error' } end
    return result
end

-- ------------------------------------------------------------ admin requests

Security.register('admin:overview', { cooldown = 500, admin = true }, function()
    local garages = {}
    for _, g in pairs(Garages.all()) do garages[#garages + 1] = g end
    table.sort(garages, function(a, b) return a.label:lower() < b.label:lower() end)

    local categories = {}
    for key, c in pairs(Config.Categories) do categories[#categories + 1] = { id = key, label = c.label } end
    table.sort(categories, function(a, b) return a.label < b.label end)

    return {
        ok = true,
        garages = garages,
        counts = DB.stateCounts(),
        categories = categories,
        impound = {
            reasons = Config.Impound.reasons,
            defaultFee = Config.Impound.defaultFee,
            maxFee = Config.Impound.maxFee,
            maxHours = Config.Impound.maxHours,
        },
    }
end)

Security.register('admin:vehicles', { cooldown = 700, admin = true }, function(_, p)
    local term = Security.text(p.query or '', 40)
    if not term or #term < 2 then return { ok = true, vehicles = {} } end

    local rows = DB.search(term)
    local world = Vehicles.scan()
    local plates = {}
    for i = 1, #rows do
        if rows[i].state == 'impounded' then plates[#plates + 1] = rows[i].plate end
    end
    local records = DB.activeImpoundsFor(plates)

    local vehicles = {}
    for i = 1, #rows do
        local v = rows[i]
        local g = v.garage and Garages.get(v.garage)
        local online = Framework.sourceOf(v.owner)
        local rec = records[v.plate]
        vehicles[#vehicles + 1] = {
            plate = v.plate,
            model = v.model,
            owner = v.owner,
            ownerName = online and Framework.charName(online) or nil,
            ownerOnline = online ~= nil,
            state = v.state,
            kind = v.kind,
            garage = v.garage,
            garageLabel = g and g.label or v.garage,
            inWorld = world[v.plate] ~= nil,
            fuel = v.fuel,
            engine = v.engine,
            body = v.body,
            impound = rec and { reason = rec.reason, fee = rec.fee, officer = rec.officer_name, hold = rec.hold } or nil,
        }
    end
    return { ok = true, vehicles = vehicles }
end)

Security.register('admin:vehicle:owner', { cooldown = 800, admin = true }, function(src, p)
    local plate = Security.plate(p.plate)
    if not plate then return { ok = false, error = 'bad_request' } end
    return asReply(Admin.setOwner(src, plate, p.target))
end)

Security.register('admin:vehicle:store', { cooldown = 800, admin = true }, function(src, p)
    local plate = Security.plate(p.plate)
    if not plate then return { ok = false, error = 'bad_request' } end
    return asReply(Admin.forceStore(src, plate, p.garage))
end)

Security.register('admin:vehicle:impound', { cooldown = 800, admin = true }, function(src, p)
    local plate = Security.plate(p.plate)
    if not plate then return { ok = false, error = 'bad_request' } end
    local reason = Security.text(p.reason or '', 200)
    if not reason or reason == '' then reason = 'Impounded by staff' end
    return Security.withLock('veh:' .. plate, function()
        return asReply(Admin.impound(src, plate, { reason = reason, fee = p.fee, hours = p.hours, hold = p.hold == true, lot = p.lot }))
    end)
end)

Security.register('admin:vehicle:release', { cooldown = 800, admin = true }, function(src, p)
    local plate = Security.plate(p.plate)
    if not plate then return { ok = false, error = 'bad_request' } end
    return Security.withLock('veh:' .. plate, function()
        return asReply(Admin.release(src, plate))
    end)
end)

Security.register('admin:impounds', { cooldown = 700, admin = true }, function()
    local rows = DB.activeImpoundsAt(nil)
    for i = 1, #rows do
        local lot = Garages.get(rows[i].lot_id)
        rows[i].lotLabel = lot and lot.label or rows[i].lot_id
    end
    return { ok = true, impounds = rows, now = os.time() }
end)

Security.register('admin:cleanup', { cooldown = 5000, admin = true }, function(src)
    local removed = Vehicles.sweep(src)
    return { ok = true, message = 'cleanup_done', args = { removed } }
end)

Security.register('admin:logs', { cooldown = 500, admin = true }, function(_, p)
    local page = Security.int(p.page, 1, 5000, 1)
    local action = p.action and Security.id(tostring(p.action), 32) or nil
    local search = Security.text(p.search or '', 40)
    return { ok = true, logs = DB.logs(page, action, search), page = page }
end)

-- ------------------------------------------------------------------ commands

local function command(name, handler)
    if not name or name == '' then return end
    RegisterCommand(name, function(src, args)
        if not Boot.ready then
            local msg = ('%s did not start, check the server console for the error.'):format(RES)
            if src == 0 then print(msg) else TriggerClientEvent('chat:addMessage', src, { args = { 'Garage', msg } }) end
            return
        end
        local ok, problem = pcall(handler, src, args)
        if not ok then print(('^1[%s] /%s failed: %s^0'):format(RES, name, tostring(problem))) end
    end, false)
end

local function adminCommand(name, handler)
    command(name, function(src, args)
        if not Framework.isAdmin(src) then return reply(src, false, 'no_permission') end
        handler(src, args)
    end)
end

local function finish(src, result, problem)
    result = asReply(result, problem)
    if result.ok then
        reply(src, true, result.message or 'saved', table.unpack(result.args or {}))
    else
        reply(src, false, result.error, table.unpack(result.args or {}))
    end
end

command(Config.Commands.admin, function(src)
    if src == 0 then return end
    if not Framework.isAdmin(src) then return reply(src, false, 'no_permission') end
    TriggerClientEvent(EVT .. ':admin', src)
end)

command(Config.Commands.impound, function(src)
    if src == 0 then return end
    if not Garages.isImpoundStaff(src) then return reply(src, false, 'not_staff') end
    TriggerClientEvent(EVT .. ':impoundForm', src)
end)

adminCommand(Config.Commands.forceStore, function(src, args)
    local plate = Security.plate(args[1] or '')
    if not plate then return reply(src, false, 'bad_request') end
    finish(src, Admin.forceStore(src, plate, args[2]))
end)

adminCommand(Config.Commands.adminImpound, function(src, args)
    local plate = Security.plate(args[1] or '')
    if not plate then return reply(src, false, 'bad_request') end
    local reason = Security.text(table.concat(args, ' ', 3), 200)
    if not reason or reason == '' then reason = 'Impounded by staff' end
    finish(src, Security.withLock('veh:' .. plate, function()
        return asReply(Admin.impound(src, plate, { reason = reason, fee = args[2] }))
    end))
end)

adminCommand(Config.Commands.release, function(src, args)
    local plate = Security.plate(args[1] or '')
    if not plate then return reply(src, false, 'bad_request') end
    finish(src, Admin.release(src, plate))
end)

adminCommand(Config.Commands.setOwner, function(src, args)
    local plate = Security.plate(args[1] or '')
    if not plate or not args[2] then return reply(src, false, 'bad_request') end
    finish(src, Admin.setOwner(src, plate, args[2]))
end)

adminCommand(Config.Commands.cleanup, function(src)
    reply(src, true, 'cleanup_done', Vehicles.sweep(src))
end)

-- ------------------------------------------------------------------- exports

--- Location, state and condition of a vehicle, or nil if the plate is not owned.
exports('GetVehicle', function(plate)
    if not Boot.ready then return nil end
    local v = DB.getByPlate(Utils.plate(plate))
    if not v then return nil end
    return {
        plate = v.plate, owner = v.owner, model = v.model, state = v.state, garage = v.garage,
        fuel = v.fuel, engine = v.engine, body = v.body, mileage = v.mileage, kind = v.kind,
    }
end)

--- Entity handle if the vehicle is in the world right now, otherwise nil.
exports('GetVehicleEntity', function(plate)
    return Vehicles.find(Utils.plate(plate))
end)

--- data = { reason, fee, hours, hold, lot, officerName }
exports('ImpoundVehicle', function(plate, data)
    if not Boot.ready then return false, 'not_loaded' end
    plate = Utils.plate(plate)
    local result = Security.withLock('veh:' .. plate, function()
        local ok, problem = Vehicles.impoundByPlate(plate, type(data) == 'table' and data or {}, nil)
        return { ok = ok, error = problem }
    end)
    return result.ok == true, result.error
end)

--- Ends an active impound and returns the vehicle to a garage.
exports('ReleaseVehicle', function(plate)
    if not Boot.ready then return false, 'not_loaded' end
    local result, problem = Admin.release(nil, Utils.plate(plate))
    return result ~= false and result ~= nil, problem
end)

exports('GetGarages', function()
    return Garages.all()
end)

--- For housing scripts: creates or updates the garage attached to a property.
--- data = { label, coords, spawns, kind, radius, property }
exports('CreatePropertyGarage', function(id, data)
    if not Boot.ready then return false, 'not_loaded' end
    data = type(data) == 'table' and Utils.copy(data) or {}
    data.type = 'personal'
    if data.blip == nil then data.blip = false end
    local g, problem = Garages.upsert(tostring(id), data, 'export')
    if not g then return false, problem end
    Log.add('garage_create', nil, nil, g.id, { via = GetInvokingResource() })
    return true
end)

--- role = 'owner' | 'resident', or nil to take access away.
exports('SetPropertyAccess', function(id, identifier, role)
    return Garages.setAccess(tostring(id), identifier, role)
end)

exports('RemoveGarage', function(id)
    return Garages.remove(tostring(id), 'export')
end)
