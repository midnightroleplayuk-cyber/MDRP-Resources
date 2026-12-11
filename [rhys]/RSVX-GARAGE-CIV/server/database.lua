--[[
    All SQL lives in this file. Every value is passed as a parameter;
    the only things formatted into a query are table and column names that
    come from config or from the database itself, and those are checked first.

    Ownership, model and modifications are read from (and written back to)
    the framework's own table. rsvx_civ_garage_vehicles only adds where the
    vehicle is and what condition it is in.
]]

DB = {}
Log = {}

local META = 'rsvx_civ_garage_vehicles'
local META_COLS = 'plate, garage_id, state, vtype, fuel, engine, body, dirt, mileage, nickname, favourite, cond, last_transfer'

local fw = { cols = {} }

local function safeName(name)
    assert(type(name) == 'string' and name:match('^[%w_]+$'), 'invalid table name in Config.Database.tables')
    return name
end

local function decode(s)
    if type(s) == 'table' then return s end
    if type(s) ~= 'string' or s == '' then return nil end
    local ok, value = pcall(json.decode, s)
    if ok and type(value) == 'table' then return value end
    return nil
end

local function marks(n)
    return ('?,'):rep(n):sub(1, -2)
end

local function now()
    return os.time()
end

-- ---------------------------------------------------------------------- init

local function install()
    local sql = LoadResourceFile(RES, 'sql/install.sql')
    if not sql then
        print(('^1[%s] sql/install.sql is missing, cannot create tables.^0'):format(RES))
        return
    end
    sql = sql:gsub('%-%-[^\n]*', '')
    for statement in sql:gmatch('[^;]+') do
        if statement:match('%S') then
            MySQL.query.await(statement)
        end
    end
end

function DB.init()
    if Config.Database.autoInstall then install() end

    if Framework.id == 'esx' then
        fw.table = safeName(Config.Database.tables.esx)
        fw.owner, fw.props = 'owner', 'vehicle'
    else
        fw.table = safeName(Config.Database.tables.qb)
        fw.owner, fw.props, fw.model = 'citizenid', 'mods', 'vehicle'
    end

    local columns = MySQL.query.await(('SHOW COLUMNS FROM `%s`'):format(fw.table))
    for i = 1, #columns do
        fw.cols[columns[i].Field] = true
    end
    for _, required in ipairs({ 'plate', fw.owner, fw.props }) do
        assert(fw.cols[required], ('column `%s` not found in `%s`'):format(required, fw.table))
    end

    local select = { 'plate', ('`%s` AS owner'):format(fw.owner), ('`%s` AS props'):format(fw.props) }
    local function optional(column, alias)
        if fw.cols[column] then select[#select + 1] = ('`%s` AS %s'):format(column, alias) end
    end
    if Framework.id == 'esx' then
        optional('type', 'fwtype')
        optional('stored', 'fwstored')
        optional('parking', 'fwgarage')
    else
        optional('vehicle', 'model')
        optional('state', 'fwstate')
        optional('garage', 'fwgarage')
        optional('fuel', 'fwfuel')
        optional('engine', 'fwengine')
        optional('body', 'fwbody')
    end
    fw.select = ('SELECT %s FROM `%s`'):format(table.concat(select, ', '), fw.table)

    -- Drop location rows for vehicles that no longer exist in the framework table
    -- (sold, wiped, deleted). Compared here rather than with a JOIN so it does not
    -- depend on the two tables sharing a collation.
    local known = {}
    local owned = MySQL.query.await(('SELECT plate FROM `%s`'):format(fw.table))
    for i = 1, #owned do known[Utils.plate(owned[i].plate)] = true end
    local located = MySQL.query.await(('SELECT plate FROM %s'):format(META))
    local orphans = {}
    for i = 1, #located do
        if not known[Utils.plate(located[i].plate)] then orphans[#orphans + 1] = located[i].plate end
    end
    for first = 1, #orphans, 200 do
        local chunk = {}
        for i = first, math.min(first + 199, #orphans) do chunk[#chunk + 1] = orphans[i] end
        MySQL.query.await(('DELETE FROM %s WHERE plate IN (%s)'):format(META, marks(#chunk)), chunk)
    end
end

-- ------------------------------------------------------------------- reading

local function metaFor(plates)
    local map = {}
    if #plates == 0 then return map end
    local rows = MySQL.query.await(('SELECT %s FROM %s WHERE plate IN (%s)'):format(META_COLS, META, marks(#plates)), plates)
    for i = 1, #rows do
        map[Utils.plate(rows[i].plate)] = rows[i]
    end
    return map
end

local function truthy(v)
    return v == 1 or v == true or v == '1'
end

--- Turns framework rows into one consistent vehicle shape, creating the
--- location row the first time a vehicle is seen.
local function hydrate(rows)
    local out = {}
    if not rows or #rows == 0 then return out end

    local plates = {}
    for i = 1, #rows do plates[i] = Utils.plate(rows[i].plate) end
    local metas = metaFor(plates)

    for i = 1, #rows do
        local r = rows[i]
        local props = decode(r.props) or {}
        local model = r.model
        if model == nil or model == '' then model = props.model end

        local v = {
            plate = plates[i],
            rawPlate = r.plate,
            owner = r.owner,
            props = props,
            model = model,
        }

        local m = metas[v.plate]
        if m then
            v.garage = m.garage_id
            v.state = m.state
            v.vtype = m.vtype
            v.fuel = m.fuel
            v.engine = m.engine
            v.body = m.body
            v.dirt = m.dirt
            v.mileage = m.mileage
            v.nickname = m.nickname
            v.favourite = truthy(m.favourite)
            v.cond = decode(m.cond) or {}
            v.lastTransfer = m.last_transfer or 0
        else
            local stored
            if Framework.id == 'esx' then
                stored = r.fwstored == nil or truthy(r.fwstored)
            else
                stored = r.fwstate == nil or tonumber(r.fwstate) == 1
            end
            v.state = stored and 'stored' or 'out'
            v.garage = type(r.fwgarage) == 'string' and r.fwgarage or nil
            v.fuel = Utils.clamp(r.fwfuel or props.fuelLevel, 0, 100, 100)
            v.engine = Utils.clamp(r.fwengine or props.engineHealth, -4000, 1000, 1000)
            v.body = Utils.clamp(r.fwbody or props.bodyHealth, 0, 1000, 1000)
            v.dirt = Utils.clamp(props.dirtLevel, 0, 15, 0)
            v.mileage = 0
            v.favourite = false
            v.cond = {}
            v.lastTransfer = 0
        end

        v.typeGuess = v.vtype or Framework.vehicleType(model, r.fwtype)
        v.kind = Utils.kindOf(v.typeGuess) or 'car'

        -- A stored vehicle always has to be somewhere that still exists.
        if v.state == 'stored' then
            local g = v.garage and Garages.get(v.garage)
            if not g or g.type == 'impound' or (v.vtype and g.kind ~= v.kind) then
                v.garage = Config.DefaultGarages[v.kind]
            end
        end

        if not m then
            MySQL.query.await(
                ('INSERT IGNORE INTO %s (plate, garage_id, state, fuel, engine, body, dirt) VALUES (?, ?, ?, ?, ?, ?, ?)'):format(META),
                { v.plate, v.garage or Config.DefaultGarages[v.kind], v.state, v.fuel, v.engine, v.body, v.dirt }
            )
        end

        out[#out + 1] = v
    end
    return out
end

function DB.getByPlate(plate)
    local rows = MySQL.query.await(fw.select .. ' WHERE plate = ? LIMIT 1', { plate })
    return hydrate(rows)[1]
end

function DB.getOwned(owner)
    local rows = MySQL.query.await(fw.select .. (' WHERE `%s` = ?'):format(fw.owner), { owner })
    return hydrate(rows)
end

function DB.getByPlates(plates)
    if #plates == 0 then return {} end
    local rows = MySQL.query.await(fw.select .. (' WHERE plate IN (%s)'):format(marks(#plates)), plates)
    return hydrate(rows)
end

--- Every vehicle parked in one garage, whoever owns it.
function DB.getStoredAt(garageId)
    local rows = MySQL.query.await(('SELECT plate FROM %s WHERE garage_id = ? AND state = ? LIMIT 300'):format(META), { garageId, 'stored' })
    local plates = {}
    for i = 1, #rows do plates[i] = rows[i].plate end
    return DB.getByPlates(plates)
end

function DB.plateExists(plate)
    return MySQL.scalar.await(('SELECT 1 FROM `%s` WHERE plate = ? LIMIT 1'):format(fw.table), { plate }) ~= nil
end

function DB.search(term)
    local like = '%' .. term:gsub('[%%_\\]', '\\%0') .. '%'
    local rows = MySQL.query.await(
        fw.select .. (' WHERE plate LIKE ? OR `%s` LIKE ? ORDER BY plate LIMIT 60'):format(fw.owner),
        { like, like }
    )
    return hydrate(rows)
end

function DB.stateCounts()
    local out = { stored = 0, out = 0, impounded = 0 }
    local rows = MySQL.query.await(('SELECT state, COUNT(*) AS n FROM %s GROUP BY state'):format(META))
    for i = 1, #rows do out[rows[i].state] = rows[i].n end
    return out
end

-- ------------------------------------------------------------------- writing

--- Builds the UPDATE that keeps the framework table in step, so other
--- resources reading player_vehicles / owned_vehicles see the right thing.
local function mirror(rawPlate, f)
    local set, params = {}, {}
    local function add(column, value)
        if fw.cols[column] then
            set[#set + 1] = ('`%s` = ?'):format(column)
            params[#params + 1] = value
        end
    end

    if f.props then add(fw.props, json.encode(f.props)) end

    if Framework.id == 'esx' then
        if f.state then
            add('stored', f.state == 'stored' and 1 or 0)
            if fw.cols.pound then
                if f.state == 'impounded' and f.garage then
                    add('pound', f.garage)
                else
                    set[#set + 1] = '`pound` = NULL'
                end
            end
            if f.state == 'stored' and f.garage then add('parking', f.garage) end
        elseif f.garage then
            add('parking', f.garage)
        end
    else
        if f.state then
            add('state', f.state == 'stored' and 1 or (f.state == 'impounded' and 2 or 0))
        end
        if f.garage then add('garage', f.garage) end
        if f.fuel then add('fuel', math.floor(f.fuel + 0.5)) end
        if f.engine then add('engine', math.floor(f.engine + 0.5)) end
        if f.body then add('body', math.floor(f.body + 0.5)) end
    end

    if f.owner then
        add(fw.owner, f.owner)
        if Framework.id ~= 'esx' and f.license then add('license', f.license) end
    end

    if #set == 0 then return nil end
    params[#params + 1] = rawPlate
    return ('UPDATE `%s` SET %s WHERE plate = ?'):format(fw.table, table.concat(set, ', ')), params
end

--- Writes any mix of location, condition, properties and ownership for one
--- vehicle. Both tables change together or not at all.
function DB.update(v, f)
    local set, params = {}, {}
    local function add(column, value)
        set[#set + 1] = column .. ' = ?'
        params[#params + 1] = value
    end

    if f.garage then add('garage_id', f.garage) end
    if f.state then add('state', f.state) end
    if f.vtype then add('vtype', f.vtype) end
    if f.fuel then add('fuel', f.fuel) end
    if f.engine then add('engine', f.engine) end
    if f.body then add('body', f.body) end
    if f.dirt then add('dirt', f.dirt) end
    if f.mileage then add('mileage', f.mileage) end
    if f.cond then add('cond', json.encode(f.cond)) end
    if f.lastTransfer then add('last_transfer', f.lastTransfer) end
    if f.favourite ~= nil then add('favourite', f.favourite and 1 or 0) end
    if f.nickname ~= nil then
        if f.nickname == false or f.nickname == '' then
            set[#set + 1] = 'nickname = NULL'
        else
            add('nickname', f.nickname)
        end
    end

    local queries = {}
    if #set > 0 then
        params[#params + 1] = v.plate
        queries[#queries + 1] = { query = ('UPDATE %s SET %s WHERE plate = ?'):format(META, table.concat(set, ', ')), values = params }
    end
    local q, p = mirror(v.rawPlate, f)
    if q then queries[#queries + 1] = { query = q, values = p } end

    if #queries == 0 then return true end
    if #queries == 1 then
        MySQL.update.await(queries[1].query, queries[1].values)
        return true
    end
    return MySQL.transaction.await(queries) == true
end

-- ------------------------------------------------------------------- restart

function DB.outPlates()
    local rows = MySQL.query.await(('SELECT plate FROM %s WHERE state = ?'):format(META), { 'out' })
    local plates = {}
    for i = 1, #rows do plates[i] = Utils.plate(rows[i].plate) end
    return plates
end

--- Marks vehicles as stored again in their last garage (used after a restart).
function DB.restore(plates)
    for start = 1, #plates, 200 do
        local chunk = {}
        for i = start, math.min(start + 199, #plates) do chunk[#chunk + 1] = plates[i] end
        local params = { 'stored' }
        for i = 1, #chunk do params[#params + 1] = chunk[i] end
        MySQL.update.await(('UPDATE %s SET state = ? WHERE plate IN (%s)'):format(META, marks(#chunk)), params)

        local column = Framework.id == 'esx' and 'stored' or 'state'
        if fw.cols[column] then
            MySQL.update.await(('UPDATE `%s` SET `%s` = 1 WHERE plate IN (%s)'):format(fw.table, column, marks(#chunk)), chunk)
        end
    end
end

-- ------------------------------------------------------------------ impounds

local IMPOUND_COLS = 'id, plate, owner, lot_id, officer_id, officer_name, reason, fee, hold, impounded_at, release_at, released_at, released_by'

local function impoundRow(r)
    if not r then return nil end
    r.plate = Utils.plate(r.plate)
    r.hold = truthy(r.hold)
    return r
end

function DB.addImpound(rec)
    return MySQL.insert.await(
        'INSERT INTO rsvx_civ_garage_impounds (plate, owner, lot_id, officer_id, officer_name, reason, fee, hold, impounded_at, release_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
        { rec.plate, rec.owner, rec.lot, rec.officerId, rec.officerName, rec.reason, rec.fee, rec.hold and 1 or 0, now(), rec.releaseAt }
    )
end

function DB.getImpound(id)
    return impoundRow(MySQL.single.await(('SELECT %s FROM rsvx_civ_garage_impounds WHERE id = ?'):format(IMPOUND_COLS), { id }))
end

function DB.activeImpound(plate)
    return impoundRow(MySQL.single.await(
        ('SELECT %s FROM rsvx_civ_garage_impounds WHERE plate = ? AND released_at IS NULL ORDER BY id DESC LIMIT 1'):format(IMPOUND_COLS),
        { plate }
    ))
end

--- @return table map of plate -> active impound record
function DB.activeImpoundsFor(plates)
    local map = {}
    if #plates == 0 then return map end
    local rows = MySQL.query.await(
        ('SELECT %s FROM rsvx_civ_garage_impounds WHERE released_at IS NULL AND plate IN (%s) ORDER BY id'):format(IMPOUND_COLS, marks(#plates)),
        plates
    )
    for i = 1, #rows do
        local r = impoundRow(rows[i])
        map[r.plate] = r
    end
    return map
end

function DB.activeImpoundsAt(lotId)
    local rows
    if lotId then
        rows = MySQL.query.await(
            ('SELECT %s FROM rsvx_civ_garage_impounds WHERE lot_id = ? AND released_at IS NULL ORDER BY id DESC LIMIT 200'):format(IMPOUND_COLS),
            { lotId }
        )
    else
        rows = MySQL.query.await(
            ('SELECT %s FROM rsvx_civ_garage_impounds WHERE released_at IS NULL ORDER BY id DESC LIMIT 200'):format(IMPOUND_COLS)
        )
    end
    for i = 1, #rows do impoundRow(rows[i]) end
    return rows
end

function DB.releaseImpound(id, by)
    MySQL.update.await('UPDATE rsvx_civ_garage_impounds SET released_at = ?, released_by = ? WHERE id = ? AND released_at IS NULL', { now(), by, id })
end

function DB.releaseAllFor(plate, by)
    MySQL.update.await('UPDATE rsvx_civ_garage_impounds SET released_at = ?, released_by = ? WHERE plate = ? AND released_at IS NULL', { now(), by, plate })
end

function DB.setHold(id, hold)
    MySQL.update.await('UPDATE rsvx_civ_garage_impounds SET hold = ? WHERE id = ? AND released_at IS NULL', { hold and 1 or 0, id })
end

function DB.impoundHistory(plate, limit)
    local rows = MySQL.query.await(
        ('SELECT %s FROM rsvx_civ_garage_impounds WHERE plate = ? ORDER BY id DESC LIMIT %d'):format(IMPOUND_COLS, math.floor(limit or 10)),
        { plate }
    )
    for i = 1, #rows do impoundRow(rows[i]) end
    return rows
end

-- ----------------------------------------------------------------- transfers

function DB.addTransfer(plate, owner, from, to, fee)
    MySQL.insert.await(
        'INSERT INTO rsvx_civ_garage_transfers (plate, owner, from_garage, to_garage, fee, created_at) VALUES (?, ?, ?, ?, ?, ?)',
        { plate, owner, from or '', to, fee, now() }
    )
end

function DB.transferHistory(plate, limit)
    return MySQL.query.await(
        ('SELECT from_garage, to_garage, fee, created_at FROM rsvx_civ_garage_transfers WHERE plate = ? ORDER BY id DESC LIMIT %d'):format(math.floor(limit or 10)),
        { plate }
    )
end

-- ------------------------------------------------------------------- garages

function DB.loadGarages()
    return MySQL.query.await('SELECT id, data, enabled FROM rsvx_civ_garages')
end

function DB.saveGarage(id, data, by)
    MySQL.query.await(
        'INSERT INTO rsvx_civ_garages (id, data, enabled, updated_by) VALUES (?, ?, 1, ?) ON DUPLICATE KEY UPDATE data = VALUES(data), enabled = 1, updated_by = VALUES(updated_by)',
        { id, json.encode(data), by }
    )
end

--- Config garages cannot be deleted from the file at runtime, so they are switched off instead.
function DB.disableGarage(id, by)
    MySQL.query.await(
        'INSERT INTO rsvx_civ_garages (id, data, enabled, updated_by) VALUES (?, ?, 0, ?) ON DUPLICATE KEY UPDATE enabled = 0, updated_by = VALUES(updated_by)',
        { id, '{}', by }
    )
end

function DB.deleteGarage(id)
    MySQL.query.await('DELETE FROM rsvx_civ_garages WHERE id = ?', { id })
    MySQL.query.await('DELETE FROM rsvx_civ_garage_access WHERE garage_id = ?', { id })
end

function DB.loadAccess()
    return MySQL.query.await('SELECT garage_id, identifier, role FROM rsvx_civ_garage_access')
end

function DB.setAccess(garageId, identifier, role)
    if role then
        MySQL.query.await(
            'INSERT INTO rsvx_civ_garage_access (garage_id, identifier, role) VALUES (?, ?, ?) ON DUPLICATE KEY UPDATE role = VALUES(role)',
            { garageId, identifier, role }
        )
    else
        MySQL.query.await('DELETE FROM rsvx_civ_garage_access WHERE garage_id = ? AND identifier = ?', { garageId, identifier })
    end
end

-- ---------------------------------------------------------------------- logs

local webhook

--- @param src number|nil player source, 0 for console, nil for the system
function Log.add(action, src, plate, garageId, details)
    local actor, name = 'system', 'System'
    if src == 0 then
        actor, name = 'console', 'Console'
    elseif src then
        actor = Framework.identifier(src) or ('src:' .. src)
        name = GetPlayerName(src) or 'Unknown'
    end
    local detailText = details and json.encode(details) or nil

    if Config.Logging.console then
        print(('[%s] %s by %s plate=%s garage=%s %s'):format(RES, action, name, plate or '-', garageId or '-', detailText or ''))
    end

    if Config.Logging.database then
        MySQL.insert(
            'INSERT INTO rsvx_civ_garage_logs (action, actor, actor_name, plate, garage_id, details) VALUES (?, ?, ?, ?, ?, ?)',
            { action, actor, name, plate or '', garageId or '', detailText or '' }
        )
    end

    if webhook == nil then webhook = GetConvar('rsvx_garage_webhook', '') end
    if webhook ~= '' then
        PerformHttpRequest(webhook, function() end, 'POST', json.encode({
            username = 'RSVX Garage',
            embeds = { {
                title = action,
                color = 7153919,
                description = ('**Actor:** %s (`%s`)\n**Plate:** %s\n**Garage:** %s\n%s'):format(
                    name, actor, plate or '-', garageId or '-', detailText and ('```json\n' .. detailText .. '\n```') or ''
                ),
                timestamp = os.date('!%Y-%m-%dT%H:%M:%SZ'),
            } },
        }), { ['Content-Type'] = 'application/json' })
    end
end

function DB.logs(page, action, search)
    local where, params = {}, {}
    if action and action ~= '' then
        where[#where + 1] = 'action = ?'
        params[#params + 1] = action
    end
    if search and search ~= '' then
        local like = '%' .. search:gsub('[%%_\\]', '\\%0') .. '%'
        where[#where + 1] = '(plate LIKE ? OR actor LIKE ? OR actor_name LIKE ? OR garage_id LIKE ?)'
        for _ = 1, 4 do params[#params + 1] = like end
    end
    local offset = math.max(0, math.floor(page) - 1) * 40
    return MySQL.query.await(
        ('SELECT id, action, actor, actor_name, plate, garage_id, details, UNIX_TIMESTAMP(created_at) AS at FROM rsvx_civ_garage_logs %s ORDER BY id DESC LIMIT 40 OFFSET %d'):format(
            #where > 0 and ('WHERE ' .. table.concat(where, ' AND ')) or '', offset
        ),
        params
    )
end
