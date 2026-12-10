Garages = {}

local list = {}      -- [id] = garage
local access = {}    -- [garageId] = { [identifier] = role }   (personal garages)

local TYPES = { public = true, personal = true, job = true, gang = true, impound = true }
local STORAGE = { none = true, individual = true, shared = true }
local DEFAULT_RADIUS = { car = 14.0, air = 60.0, sea = 40.0 }

-- ---------------------------------------------------------------- validation

local function groupMap(raw)
    local out = {}
    if type(raw) ~= 'table' then return out end
    for name, grade in pairs(raw) do
        local id = Security.id(tostring(name), 40)
        if id then out[id] = Security.int(grade, 0, 100, 0) end
    end
    return out
end

local function modelMap(raw)
    if type(raw) ~= 'table' then return nil end
    local out, n = {}, 0
    for k, v in pairs(raw) do
        local name = type(k) == 'string' and k or v
        name = Security.id(tostring(name), 40)
        if name and v and n < 200 then
            out[name:lower()] = true
            n = n + 1
        end
    end
    return n > 0 and out or nil
end

local function fleetList(raw)
    local out = {}
    if type(raw) ~= 'table' then return out end
    for i = 1, math.min(#raw, 80) do
        local e = raw[i]
        local model = type(e) == 'table' and Security.id(tostring(e.model or ''), 40)
        if model then
            local entry = {
                model = model:lower(),
                label = Security.text(tostring(e.label or model), 40) or model,
                minGrade = Security.int(e.minGrade, 0, 100, 0),
            }
            if e.livery ~= nil then entry.livery = Security.int(e.livery, -1, 200, -1) end
            if type(e.extras) == 'table' then
                local extras, n = {}, 0
                for id, on in pairs(e.extras) do
                    local idx = Security.int(id, 0, 30, nil)
                    if idx and n < 31 then
                        extras[tostring(idx)] = on == true or on == 1
                        n = n + 1
                    end
                end
                if n > 0 then entry.extras = extras end
            end
            if type(e.props) == 'table' then
                local ok, encoded = pcall(json.encode, e.props)
                if ok and #encoded < 8000 then entry.props = e.props end
            end
            out[#out + 1] = entry
        end
    end
    return out
end

--- Checks and tidies one garage definition, whether it came from the config
--- file, the database or an admin's form.
--- @return table|nil garage, string|nil problem
local function normalise(id, raw, source)
    id = Security.id(id, 64)
    if not id then return nil, 'id may only contain letters, numbers, _ and -' end
    if type(raw) ~= 'table' then return nil, 'no data' end

    local g = { id = id, source = source }

    g.label = Security.text(tostring(raw.label or id), 48)
    if not g.label or g.label == '' then g.label = id end

    g.type = raw.type
    if not TYPES[g.type] then return nil, 'unknown type' end

    g.kind = raw.kind or 'car'
    if not Config.Kinds[g.kind] then return nil, 'unknown kind' end

    g.coords = Utils.point(raw.coords)
    if not g.coords then return nil, 'access point is missing' end
    g.coords.w = nil
    if math.abs(g.coords.x) > 12000 or math.abs(g.coords.y) > 12000 or math.abs(g.coords.z) > 3000 then
        return nil, 'access point is outside the map'
    end

    g.radius = Utils.clamp(raw.radius, 3.0, 200.0, DEFAULT_RADIUS[g.kind])

    g.spawns = {}
    if type(raw.spawns) == 'table' then
        for i = 1, math.min(#raw.spawns, 20) do
            local p = Utils.point(raw.spawns[i])
            if p and Utils.dist(p, g.coords) <= 400.0 then g.spawns[#g.spawns + 1] = p end
        end
    end
    if #g.spawns == 0 then return nil, 'at least one spawn point within 400m is needed' end

    -- The store zone always reaches every parking bay, so a vehicle can go back where it came out.
    for i = 1, #g.spawns do
        g.radius = math.min(200.0, math.max(g.radius, Utils.round(Utils.dist(g.spawns[i], g.coords) + 4.0, 1)))
    end

    if raw.blip == false then
        g.blip = false
    elseif type(raw.blip) == 'table' then
        g.blip = {
            sprite = Security.int(raw.blip.sprite, 0, 900, nil),
            colour = Security.int(raw.blip.colour or raw.blip.color, 0, 90, nil),
            scale = Utils.clamp(raw.blip.scale, 0.3, 1.5, nil),
        }
    end

    if type(raw.categories) == 'table' then
        local cats = {}
        for i = 1, #raw.categories do
            if Config.Categories[raw.categories[i]] then cats[#cats + 1] = raw.categories[i] end
        end
        if #cats > 0 then g.categories = cats end
    end

    g.blockedModels = modelMap(raw.blockedModels)
    g.allowedModels = modelMap(raw.allowedModels)
    if type(raw.transferable) == 'boolean' then g.transferable = raw.transferable end

    g.vehicles = {}
    if g.type == 'job' or g.type == 'gang' then
        local key = g.type == 'job' and 'jobs' or 'gangs'
        g[key] = groupMap(raw[key])
        if next(g[key]) == nil then return nil, ('a %s garage needs at least one %s'):format(g.type, g.type) end
        g.storage = STORAGE[raw.storage] and raw.storage or 'none'
        g.vehicles = fleetList(raw.vehicles)
        local prefix = tostring(raw.platePrefix or ''):upper():gsub('[^%w]', ''):sub(1, 4)
        g.platePrefix = prefix
    elseif g.type == 'personal' then
        g.property = Security.text(tostring(raw.property or ''), 64)
    end

    return g
end

Garages.normalise = normalise

-- ------------------------------------------------------------------- loading

function Garages.load()
    list = {}
    access = {}

    for id, raw in pairs(Config.Garages or {}) do
        local g, problem = normalise(id, raw, 'config')
        if g then
            list[g.id] = g
        else
            print(('^3[%s] config garage "%s" skipped: %s^0'):format(RES, tostring(id), problem))
        end
    end

    local rows = DB.loadGarages()
    for i = 1, #rows do
        local row = rows[i]
        if row.enabled == 0 or row.enabled == false then
            list[row.id] = nil
        else
            local ok, data = pcall(json.decode, row.data)
            local g, problem = normalise(row.id, ok and data or nil, 'db')
            if g then
                list[g.id] = g
            else
                print(('^3[%s] saved garage "%s" skipped: %s^0'):format(RES, tostring(row.id), problem))
            end
        end
    end

    local accessRows = DB.loadAccess()
    for i = 1, #accessRows do
        local r = accessRows[i]
        access[r.garage_id] = access[r.garage_id] or {}
        access[r.garage_id][r.identifier] = r.role
    end

    local count = 0
    for _ in pairs(list) do count = count + 1 end
    return count
end

function Garages.get(id)
    if type(id) ~= 'string' then return nil end
    return list[id]
end

function Garages.all()
    return list
end

function Garages.firstOfType(garageType, kind)
    local best
    for _, g in pairs(list) do
        if g.type == garageType and (not kind or g.kind == kind) then
            if not best or g.id < best.id then best = g end
        end
    end
    return best
end

-- -------------------------------------------------------------------- access

--- @return boolean allowed, number grade
function Garages.canAccess(src, identifier, g)
    if g.type == 'public' or g.type == 'impound' then return true, 0 end
    if g.type == 'personal' then
        local who = access[g.id]
        return who ~= nil and who[identifier] ~= nil, 0
    end
    local name, grade
    if g.type == 'job' then
        name, grade = Framework.job(src)
        local min = name and g.jobs[name]
        return min ~= nil and grade >= min, grade or 0
    end
    name, grade = Framework.gang(src)
    local min = name and g.gangs[name]
    return min ~= nil and grade >= min, grade or 0
end

function Garages.isImpoundStaff(src)
    if Framework.isAdmin(src) then return true end
    local name, grade, onDuty = Framework.job(src)
    local min = name and Config.ImpoundStaff[name]
    if min == nil or grade < min then return false end
    if Config.ImpoundRequiresDuty and not onDuty then return false end
    return true
end

local function inModelList(models, model)
    if not models then return false end
    if type(model) == 'string' and models[model:lower()] then return true end
    for name in pairs(models) do
        if Utils.sameModel(name, model) then return true end
    end
    return false
end

--- Can this garage hold this vehicle at all?
function Garages.accepts(g, vtype, model)
    if vtype and not Config.Kinds[g.kind][vtype] then return false, 'wrong_type' end
    if vtype and g.categories then
        local fits = false
        for i = 1, #g.categories do
            if Config.Categories[g.categories[i]].types[vtype] then fits = true break end
        end
        if not fits then return false, 'wrong_type' end
    end
    if inModelList(Config.BlacklistedModels, model) then return false, 'model_blocked' end
    if inModelList(g.blockedModels, model) then return false, 'model_blocked' end
    if g.allowedModels and not inModelList(g.allowedModels, model) then return false, 'model_blocked' end
    return true
end


function Garages.transferable(g)
    if g.transferable ~= nil then return g.transferable end
    return Config.Transfer.types[g.type] == true
end

-- ---------------------------------------------------------------------- sync

local function view(g)
    return {
        id = g.id,
        label = g.label,
        type = g.type,
        kind = g.kind,
        coords = g.coords,
        radius = g.radius,
        spawns = g.spawns,
        blip = g.blip,
        fleet = #g.vehicles > 0,
        storage = g.storage,
    }
end

--- Sends a player only the garages they can actually use.
function Garages.sync(src)
    local identifier = Framework.identifier(src)
    if not identifier then return end
    local out = {}
    for _, g in pairs(list) do
        if Garages.canAccess(src, identifier, g) then out[#out + 1] = view(g) end
    end
    TriggerClientEvent(EVT .. ':garages', src, out, {
        staff = Garages.isImpoundStaff(src),
        admin = Framework.isAdmin(src),
    })
end

function Garages.syncAll()
    local players = GetPlayers()
    for i = 1, #players do
        Garages.sync(tonumber(players[i]))
    end
end

-- ------------------------------------------------------------------ changing

function Garages.upsert(id, raw, by)
    local g, problem = normalise(id, raw, 'db')
    if not g then return nil, problem end
    local data = Utils.copy(g)
    data.id, data.source = nil, nil
    DB.saveGarage(g.id, data, by)
    list[g.id] = g
    Garages.syncAll()
    return g
end

function Garages.remove(id, by)
    if not list[id] then return false end
    if Config.Garages and Config.Garages[id] then
        DB.disableGarage(id, by)
    else
        DB.deleteGarage(id)
    end
    list[id] = nil
    access[id] = nil
    Garages.syncAll()
    return true
end

function Garages.accessList(id)
    local out = {}
    for identifier, role in pairs(access[id] or {}) do
        local online = Framework.sourceOf(identifier)
        out[#out + 1] = { identifier = identifier, role = role, name = online and Framework.charName(online) or nil }
    end
    table.sort(out, function(a, b) return a.identifier < b.identifier end)
    return out
end

--- @param role string|nil 'owner' | 'resident', nil removes access
function Garages.setAccess(id, identifier, role)
    local g = list[id]
    if not g or g.type ~= 'personal' then return false end
    if role ~= nil and role ~= 'owner' and role ~= 'resident' then return false end
    DB.setAccess(id, identifier, role)
    access[id] = access[id] or {}
    access[id][identifier] = role
    local online = Framework.sourceOf(identifier)
    if online then Garages.sync(online) end
    return true
end

--- Accepts a server id of an online player or a raw character identifier.
--- @return string|nil identifier, number|nil source
function Garages.resolveTarget(target)
    local n = tonumber(target)
    if n and n > 0 and n < 65536 and GetPlayerName(n) then
        local identifier = Framework.identifier(n)
        if identifier then return identifier, n end
        return nil
    end
    if type(target) ~= 'string' then return nil end
    target = Utils.trim(target)
    if #target < 3 or #target > 80 or not target:match('^[%w:_%-]+$') then return nil end
    return target, Framework.sourceOf(target)
end

-- ----------------------------------------------------------------- transfers

--- Works out whether a transfer is allowed and what it costs.
--- @return number|nil fee, string|nil error, table|nil args
local function transferQuote(src, identifier, v, dest, owned)
    if not Config.Transfer.enabled then return nil, 'transfer_disabled' end
    if v.state ~= 'stored' then return nil, v.state == 'impounded' and 'is_impounded' or 'not_stored' end
    if not Config.Transfer.kinds[v.kind] then return nil, 'transfer_kind' end
    if dest.id == v.garage then return nil, 'transfer_same' end
    if dest.kind ~= v.kind then return nil, 'wrong_type' end

    local from = Garages.get(v.garage)
    if (from and not Garages.transferable(from)) or not Garages.transferable(dest) then return nil, 'transfer_type' end
    if not Garages.canAccess(src, identifier, dest) then return nil, 'no_access' end
    if dest.storage == 'none' then return nil, 'no_personal_storage' end

    local ok, reason = Garages.accepts(dest, v.vtype, v.model)
    if not ok then return nil, reason end

    local wait = (v.lastTransfer or 0) + Config.Transfer.cooldown - os.time()
    if wait > 0 then return nil, 'transfer_cooldown', { Utils.duration(wait) } end

    local km = from and Utils.dist(from.coords, dest.coords) / 1000.0 or 0.0
    return math.floor(Config.Transfer.baseFee + Config.Transfer.perKm * km + 0.5)
end

Security.register('transfer:options', { cooldown = 600 }, function(src, p, identifier)
    local plate = Security.plate(p.plate)
    if not plate then return { ok = false, error = 'bad_request' } end
    local v = DB.getByPlate(plate)
    if not v then return { ok = false, error = 'not_found' } end
    if v.owner ~= identifier then return { ok = false, error = 'not_owner' } end

    local owned = DB.getOwned(identifier)
    local options, firstError, firstArgs = {}, nil, nil
    for _, dest in pairs(Garages.all()) do
        if dest.type ~= 'impound' and dest.kind == v.kind and dest.id ~= v.garage then
            local fee, err, args = transferQuote(src, identifier, v, dest, owned)
            if fee then
                options[#options + 1] = { id = dest.id, label = dest.label, type = dest.type, fee = fee }
            elseif err == 'transfer_cooldown' or err == 'transfer_disabled' or err == 'transfer_kind' or err == 'not_stored' or err == 'is_impounded' then
                firstError, firstArgs = err, args
                break
            end
        end
    end
    if firstError then return { ok = false, error = firstError, args = firstArgs } end
    table.sort(options, function(a, b) return a.fee < b.fee end)
    return { ok = true, options = options }
end)

Security.register('transfer:confirm', { cooldown = 1500 }, function(src, p, identifier)
    local plate = Security.plate(p.plate)
    local dest = Garages.get(p.to)
    if not plate or not dest then return { ok = false, error = 'bad_request' } end

    return Security.withLock('veh:' .. plate, function()
        local v = DB.getByPlate(plate)
        if not v then return { ok = false, error = 'not_found' } end
        if v.owner ~= identifier then
            Security.flag(src, 'transfer of a vehicle they do not own', plate)
            return { ok = false, error = 'not_owner' }
        end

        local fee, err, args = transferQuote(src, identifier, v, dest)
        if not fee then return { ok = false, error = err, args = args } end
        if not Framework.canPay(src, fee, Config.Transfer.account) then
            return { ok = false, error = 'no_money', args = { Utils.money(fee) } }
        end

        local from = v.garage
        DB.update(v, { garage = dest.id, state = 'stored', lastTransfer = os.time() })
        if not Framework.charge(src, fee, Config.Transfer.account, 'garage-transfer') then
            DB.update(v, { garage = from, state = 'stored', lastTransfer = v.lastTransfer })
            return { ok = false, error = 'no_money', args = { Utils.money(fee) } }
        end

        DB.addTransfer(plate, identifier, from, dest.id, fee)
        Log.add('transfer', src, plate, dest.id, { from = from, fee = fee })
        return { ok = true, message = 'transferred', args = { Utils.money(fee) }, garage = dest.id, garageLabel = dest.label }
    end)
end)

-- ------------------------------------------------------------ opening a garage

local function fleetFor(g, grade)
    local out = {}
    for i = 1, #g.vehicles do
        local e = g.vehicles[i]
        -- Vehicles above the player's grade are left out rather than shown locked.
        if grade >= e.minGrade then
            out[#out + 1] = { index = i, model = e.model, label = e.label, minGrade = e.minGrade }
        end
    end
    return out
end

local function openImpound(src, identifier, g)
    local staff = Garages.isImpoundStaff(src)
    local owned = DB.getOwned(identifier)
    local world = Vehicles.scan()

    local records = {}
    local wanted, seen = {}, {}
    if staff then
        local rows = DB.activeImpoundsAt(g.id)
        for i = 1, #rows do
            records[rows[i].plate] = rows[i]
            if not seen[rows[i].plate] then
                seen[rows[i].plate] = true
                wanted[#wanted + 1] = rows[i].plate
            end
        end
    end

    local mine = {}
    for i = 1, #owned do mine[#mine + 1] = owned[i].plate end
    local myRecords = DB.activeImpoundsFor(mine)

    local vehicles = {}
    for i = 1, #owned do
        local v = owned[i]
        local rec = myRecords[v.plate]
        if v.state == 'impounded' and (not rec or rec.lot_id == g.id) then
            seen[v.plate] = true
            vehicles[#vehicles + 1] = Vehicles.public(v, g, identifier, rec, world)
        elseif v.state == 'out' and not world[v.plate] then
            seen[v.plate] = true
            vehicles[#vehicles + 1] = Vehicles.public(v, g, identifier, nil, world)
        end
    end

    if staff and #wanted > 0 then
        local others = {}
        for i = 1, #wanted do
            local owns = false
            for j = 1, #owned do
                if owned[j].plate == wanted[i] then owns = true break end
            end
            if not owns then others[#others + 1] = wanted[i] end
        end
        local rows = DB.getByPlates(others)
        for i = 1, #rows do
            local v = rows[i]
            if v.state == 'impounded' then
                vehicles[#vehicles + 1] = Vehicles.public(v, g, identifier, records[v.plate], world)
            end
        end
    end

    return {
        ok = true,
        garage = { id = g.id, label = g.label, type = g.type, kind = g.kind },
        vehicles = vehicles,
        fleet = {},
        perms = { staff = staff, admin = Framework.isAdmin(src) },
        recoveryFee = Config.Impound.recoveryFee,
    }
end

Security.register('garage:open', { cooldown = 700 }, function(src, p, identifier)
    local g = Garages.get(p.garage)
    if not g then return { ok = false, error = 'no_garage_near' } end
    if not Security.near(src, g.coords, g.radius) then return { ok = false, error = 'too_far' } end

    local allowed, grade = Garages.canAccess(src, identifier, g)
    if not allowed then return { ok = false, error = 'no_access' } end

    if g.type == 'impound' then return openImpound(src, identifier, g) end

    local vehicles = {}
    local owned = {}
    local world

    if g.storage ~= 'none' then
        owned = DB.getOwned(identifier)
        world = Vehicles.scan()
        local plates = {}
        for i = 1, #owned do
            if owned[i].state == 'impounded' then plates[#plates + 1] = owned[i].plate end
        end
        local records = DB.activeImpoundsFor(plates)
        local seen = {}
        for i = 1, #owned do
            local v = owned[i]
            if v.kind == g.kind then
                seen[v.plate] = true
                vehicles[#vehicles + 1] = Vehicles.public(v, g, identifier, records[v.plate], world)
            end
        end
        if g.storage == 'shared' then
            local pooled = DB.getStoredAt(g.id)
            for i = 1, #pooled do
                if not seen[pooled[i].plate] then
                    vehicles[#vehicles + 1] = Vehicles.public(pooled[i], g, identifier, nil, world)
                end
            end
        end
    end

    return {
        ok = true,
        garage = {
            id = g.id,
            label = g.label,
            type = g.type,
            kind = g.kind,
            storage = g.storage,
        },
        vehicles = vehicles,
        fleet = fleetFor(g, grade),
        perms = { staff = Garages.isImpoundStaff(src), admin = Framework.isAdmin(src) },
        transfers = Config.Transfer.enabled and Garages.transferable(g),
    }
end)

Security.register('garages:sync', { cooldown = 2000 }, function(src)
    Garages.sync(src)
    return { ok = true }
end)

-- ------------------------------------------------------------ admin: garages

Security.register('admin:garage:save', { cooldown = 800, admin = true }, function(src, p, identifier)
    local raw = p.garage
    if type(raw) ~= 'table' then return { ok = false, error = 'bad_request' } end
    local id = Security.id(tostring(raw.id or ''), 64)
    if not id then return { ok = false, error = 'garage_invalid', args = { 'id may only contain letters, numbers, _ and -' } } end
    if p.create and Garages.get(id) then return { ok = false, error = 'garage_exists' } end

    local g, problem = Garages.upsert(id, raw, identifier)
    if not g then return { ok = false, error = 'garage_invalid', args = { problem } } end
    Log.add(p.create and 'garage_create' or 'garage_edit', src, nil, id, { label = g.label, type = g.type, kind = g.kind, fleet = #g.vehicles })
    return { ok = true, message = 'saved', garage = g }
end)

Security.register('admin:garage:delete', { cooldown = 800, admin = true }, function(src, p, identifier)
    local g = Garages.get(p.id)
    if not g then return { ok = false, error = 'bad_request' } end
    Garages.remove(g.id, identifier)
    Log.add('garage_delete', src, nil, g.id, { label = g.label })
    return { ok = true, message = 'deleted' }
end)

Security.register('admin:access:list', { cooldown = 400, admin = true }, function(_, p)
    local g = Garages.get(p.garage)
    if not g then return { ok = false, error = 'bad_request' } end
    return { ok = true, access = Garages.accessList(g.id) }
end)

Security.register('admin:access:set', { cooldown = 500, admin = true }, function(src, p)
    local g = Garages.get(p.garage)
    if not g or g.type ~= 'personal' then return { ok = false, error = 'bad_request' } end
    local target = Garages.resolveTarget(p.target)
    if not target then return { ok = false, error = 'target_invalid' } end
    local role = p.role
    if role ~= nil and role ~= 'owner' and role ~= 'resident' then return { ok = false, error = 'bad_request' } end
    Garages.setAccess(g.id, target, role)
    Log.add('garage_access', src, nil, g.id, { target = target, role = role or 'removed' })
    return { ok = true, message = 'saved', access = Garages.accessList(g.id) }
end)
