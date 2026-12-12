-- Server-only adapter for existing framework vehicle records. Callers authorize the operation.
-- Keep failure returns dense: Cfx function references can drop nil-leading return tuples.
Sky.VehicleStorage = {}

-- Offline ownership imports use the same storage as the selected garage. These defaults
-- are customer integration code (not Job Configurator settings). No vehicle is spawned.
Sky.VehicleStorage.registrationDefaults = {
    esx = { type = "car", stored = 1 },
    qb = { state = 1, garage = "pillboxgarage" },
    qbox = { state = 1, garage = "pillboxgarage" },
    garages = {
        msk = { type = "car", stored = 1, garage = "A" },
        cd = { in_garage = 1, garage_id = "A", garage_type = "car", impound = 0, impound_data = "{}" },
        jg = { type = "vehicle", in_garage = 1, garage_id = "Legion Square" },
        codem = { parking = "Garage A" },
        rcore = { job = "civ", type = "car" }, -- Match rcore's Config.DefaultGarageJob.
        okok = { parking = "Legion Square" },
        quasar = { type = "vehicle", garage = "Legion Square" },
        op = { parking = "Würfelpark" },
    },
}

-- One SQL schema for tuning persistence and the shared vehicle register.
-- Custom garage schemas belong here; Qbox property writes still use qbx_vehicles.
function Sky.VehicleStorage.GetSchema()
    local framework = Sky.Config.framework
    if framework == "esx" then
        return { tableName = "owned_vehicles", ownerColumn = "owner", propertiesColumn = "vehicle", modelColumn = "vehicle" }
    elseif framework == "qb" or framework == "qbox" then
        return { tableName = "player_vehicles", ownerColumn = "citizenid", propertiesColumn = "mods",
            modelColumn = framework == "qb" and "hash" or "vehicle" }
    end
    return false, "unsupported_vehicle_storage"
end

function Sky.VehicleStorage.Read(plate, vehicle)
    local framework = Sky.Config.framework
    if framework == "qbox" then
        local vehicle_id = vehicle and Entity(vehicle).state.vehicleid
            or exports.qbx_vehicles:GetVehicleIdByPlate(plate)
        if not vehicle_id then return false, "not_owned" end
        local row = exports.qbx_vehicles:GetPlayerVehicle(vehicle_id)
        if not row then return false, "not_owned" end
        local properties = row.props
        local needs_initialization = properties == nil or (type(properties) == "table" and next(properties) == nil)
        if needs_initialization then
            -- Ownership may exist before the first complete property save. Verify its plate
            -- independently of props before allowing the caller to initialize that snapshot.
            if exports.qbx_vehicles:GetVehicleIdByPlate(plate) ~= vehicle_id then
                Sky.Debug("error", "[Sky.VehicleStorage.Read] Qbox vehicle id %s does not match plate %s", tostring(vehicle_id), plate)
                return false, "plate_mismatch"
            end
        elseif type(properties) ~= "table" or type(properties.plate) ~= "string" or not properties.plate:find("%S") then
            Sky.Debug("error", "[Sky.VehicleStorage.Read] Invalid Qbox vehicle properties for vehicle id %s: propsType=%s plate=%s",
                tostring(vehicle_id), type(properties), type(properties) == "table" and tostring(properties.plate) or "<missing>")
            return false, "invalid_vehicle_properties"
        end
        return { id = vehicle_id, plate = needs_initialization and plate or properties.plate, model = joaat(row.modelName),
            properties = properties, codec = "ox", needsInitialization = needs_initialization }
    end
    local schema, reason = Sky.VehicleStorage.GetSchema()
    if not schema then return false, reason end
    local model_column = schema.modelColumn == schema.propertiesColumn and "NULL" or ("`%s`"):format(schema.modelColumn)
    local query = ("SELECT plate, `%s` AS owner_id, %s AS model, `%s` AS properties FROM `%s` WHERE plate = ? OR TRIM(plate) = ?")
        :format(schema.ownerColumn, model_column, schema.propertiesColumn, schema.tableName)
    local rows = Sky.DB.Select(query, { plate, plate })
    if not rows then return false, "load_failed" end
    if #rows == 0 then return false, "not_owned" end
    if #rows ~= 1 then return false, "ambiguous_vehicle" end
    local row = rows[1]
    local decoded, properties = pcall(json.decode, row.properties or "{}")
    if not decoded or type(properties) ~= "table" then return false, "invalid_vehicle_properties" end
    row.encoded = row.properties
    row.properties = properties
    row.model = tonumber(row.model) or tonumber(properties.model)
    row.codec = framework
    return row
end

function Sky.VehicleStorage.Save(record, properties, vehicle)
    if record.codec == "ox" then
        if not vehicle then return false, "vehicle_required" end
        local vehicle_id = Entity(vehicle).state.vehicleid or exports.qbx_vehicles:GetVehicleIdByPlate(record.plate)
        if vehicle_id ~= record.id then
            Sky.Debug("error", "[Sky.VehicleStorage.Save] Qbox vehicle identity changed: expected id %s, current id %s",
                tostring(record.id), tostring(vehicle_id))
            return false, "vehicle_changed"
        end
        local saved, reason = exports.qbx_vehicles:SaveVehicle(vehicle, { props = properties })
        if not saved then return false, reason and reason.code or "save_failed" end
    else
        local schema, reason = Sky.VehicleStorage.GetSchema()
        if not schema then return false, reason end
        local query = ("UPDATE `%s` SET `%s` = ? WHERE plate = ? AND COALESCE(`%s`, '') = ? AND COALESCE(`%s`, '') = ?")
            :format(schema.tableName, schema.propertiesColumn, schema.ownerColumn, schema.propertiesColumn)
        local encoded = json.encode(properties)
        if encoded ~= record.encoded then
            local changed = Sky.DB.Update(query, { encoded, record.plate, record.owner_id or "", record.encoded or "" })
            if changed ~= 1 then return false, changed == nil and "save_failed" or "vehicle_changed" end
        end
    end
    -- Current ESX persistence may also retain its properties on the live entity.
    if vehicle and Entity(vehicle).state.VehicleProperties ~= nil then
        Entity(vehicle).state:set("VehicleProperties", properties, true)
    end
    if Sky.Config.garage == "quasar" then
        exports["qs-advancedgarages"]:updatePersistentVehicleProps(record.plate, properties)
    end
    return true
end

-- Return transaction statements, rather than committing ownership separately from the
-- caller's purchase/migration. Conflicts never adopt or overwrite an existing vehicle.
function Sky.VehicleStorage.PrepareCreate(owner, model, plate, properties)
    local schema, reason = Sky.VehicleStorage.GetSchema()
    if not schema then return false, reason end
    if type(owner) ~= "string" or owner == "" or type(model) ~= "string" or model == ""
        or type(plate) ~= "string" or #plate < 1 or #plate > 8 or plate ~= plate:upper():match("^%s*(.-)%s*$")
        or type(properties) ~= "table" then return false, "invalid_vehicle_registration" end
    local existing = Sky.DB.Select(("SELECT plate FROM `%s` WHERE UPPER(TRIM(plate)) = ?"):format(schema.tableName), { plate })
    if not existing then return false, "load_failed" end
    if #existing > 0 then return false, "plate_in_use" end
    local values = { plate = plate }
    local props = {}
    for key, value in pairs(properties) do props[key] = value end
    props.model, props.plate = joaat(model), plate
    if Sky.Config.framework == "esx" then
        local players = Sky.DB.Select("SELECT identifier FROM users WHERE identifier = ?", { owner })
        if not players then return false, "load_failed" end
        if #players ~= 1 then return false, "vehicle_owner_not_found" end
        values.owner, values.vehicle = owner, json.encode(props)
    else
        local players = Sky.DB.Select("SELECT license FROM players WHERE citizenid = ?", { owner })
        if not players then return false, "load_failed" end
        if #players ~= 1 or not players[1].license then return false, "vehicle_owner_not_found" end
        values.license, values.citizenid = players[1].license, owner
        values.vehicle, values.hash, values.mods = model, joaat(model), json.encode(props)
    end
    local defaults = Sky.VehicleStorage.registrationDefaults
    for key, value in pairs(defaults[Sky.Config.framework]) do values[key] = value end
    for key, value in pairs(defaults.garages[Sky.Config.garage] or {}) do values[key] = value end
    -- Only write optional integration fields actually installed on this server. Required
    -- nonstandard columns still fail the transaction and leave the source backup intact.
    local columns = Sky.DB.Select(("SHOW COLUMNS FROM `%s`"):format(schema.tableName))
    if not columns then return false, "load_failed" end
    local available = {}
    for _, column in ipairs(columns) do available[column.Field] = true end
    if not available.plate or not available[schema.ownerColumn] or not available[schema.propertiesColumn] then
        return false, "unsupported_vehicle_storage"
    end
    if available.fuel then values.fuel = tonumber(props.fuelLevel) or 100 end
    if available.engine then values.engine = tonumber(props.engineHealth) or 1000 end
    if available.body then values.body = tonumber(props.bodyHealth) or 1000 end
    local names = {}
    for key in pairs(values) do if available[key] then names[#names + 1] = key end end
    table.sort(names)
    local fields, placeholders, params = {}, {}, {}
    for _, key in ipairs(names) do
        fields[#fields + 1], placeholders[#placeholders + 1], params[#params + 1] = "`" .. key .. "`", "?", values[key]
    end
    return { {
        query = ("INSERT INTO `%s` (%s) VALUES (%s)"):format(schema.tableName, table.concat(fields, ", "), table.concat(placeholders, ", ")),
        params = params,
    } }
end

function Sky.VehicleStorage.PrepareDelete(owner, model, plate)
    local schema, reason = Sky.VehicleStorage.GetSchema()
    if not schema then return false, reason end
    local rows = Sky.DB.Select(("SELECT `%s` AS owner_id, `%s` AS properties FROM `%s` WHERE UPPER(TRIM(plate)) = ?")
        :format(schema.ownerColumn, schema.propertiesColumn, schema.tableName), { plate })
    if not rows then return false, "load_failed" end
    if #rows ~= 1 or rows[1].owner_id ~= owner then return false, "vehicle_owner_changed" end
    local ok, props = pcall(json.decode, rows[1].properties or "{}")
    if not ok or type(props) ~= "table" or (tonumber(props.model) or 0) % 4294967296 ~= joaat(model) % 4294967296 then
        return false, "vehicle_model_changed"
    end
    return { {
        query = ("DELETE FROM `%s` WHERE UPPER(TRIM(plate)) = ? AND `%s` = ? AND `%s` = ?")
            :format(schema.tableName, schema.ownerColumn, schema.propertiesColumn),
        params = { plate, owner, rows[1].properties },
    } }, props
end

function Sky.VehicleStorage.PrepareTransfer(owner, new_owner, model, plate)
    local removal, properties = Sky.VehicleStorage.PrepareDelete(owner, model, plate)
    if not removal then return false, properties end
    local schema = Sky.VehicleStorage.GetSchema()
    local params = { new_owner }
    local assignment = ("`%s` = ?"):format(schema.ownerColumn)
    if Sky.Config.framework ~= "esx" then
        local players = Sky.DB.Select("SELECT license FROM players WHERE citizenid = ?", { new_owner })
        if not players then return false, "load_failed" end
        if #players ~= 1 or not players[1].license then return false, "vehicle_owner_not_found" end
        assignment = assignment .. ", license = ?"
        params[#params + 1] = players[1].license
    else
        local players = Sky.DB.Select("SELECT identifier FROM users WHERE identifier = ?", { new_owner })
        if not players then return false, "load_failed" end
        if #players ~= 1 then return false, "vehicle_owner_not_found" end
    end
    params[#params + 1], params[#params + 2] = plate, owner
    return { {
        query = ("UPDATE `%s` SET %s WHERE UPPER(TRIM(plate)) = ? AND `%s` = ?")
            :format(schema.tableName, assignment, schema.ownerColumn),
        params = params,
    } }, properties
end
