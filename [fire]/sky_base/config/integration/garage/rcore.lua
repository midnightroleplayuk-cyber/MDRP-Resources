if Sky.Config.garage ~= "rcore" then return end
if not IsDuplicityVersion() then return end

if Sky.Config.framework ~= "esx" and Sky.Config.framework ~= "qb" then
    error("rcore Garage integration only supports ESX and QBCore.")
end

local table_name = Sky.Config.framework == "esx" and "owned_vehicles" or "player_vehicles"
local properties_column = Sky.Config.framework == "esx" and "vehicle" or "mods"

function Sky.Functions.IsPlateUsed(plate)
    local rows = Sky.Query("SELECT plate FROM " .. table_name .. " WHERE plate = ?", { plate })
    return rows[1] ~= nil
end

function Sky.Functions.GeneratePlate()
    local plate
    repeat
        plate = string.upper(Sky.Math.GetRandomLetters(3) .. Sky.Math.GetRandomNumbers(3))
    until not Sky.Functions.IsPlateUsed(plate)
    return plate
end

function Sky.Functions.GiveVehicle(source, model)
    local plate = Sky.Functions.GeneratePlate()
    local vehicle_data = Sky.Cb.Trigger("sky_base:getVehicleMods", source, model)
    local vehicle_type = "car"
    if vehicle_data.class == 14 then
        vehicle_type = "boat"
    elseif vehicle_data.class == 15 then
        vehicle_type = "heli"
    elseif vehicle_data.class == 16 then
        vehicle_type = "plane"
    end

    vehicle_data.model = joaat(model)
    vehicle_data.plate = plate
    local default_job = Sky.VehicleStorage.registrationDefaults.garages.rcore.job

    if Sky.Config.framework == "esx" then
        Sky.Query(
            "INSERT INTO owned_vehicles (owner, plate, vehicle, type, job, stored) VALUES (?, ?, ?, ?, ?, ?)",
            { Sky.FW.GetIdentifier(source), plate, json.encode(vehicle_data), vehicle_type, default_job, 1 }
        )
    else
        local license = GetPlayerIdentifierByType(source, "license")
        if not license then
            Sky.Debug("error", "[rcore Garage] Cannot register a vehicle without a player license: " .. tostring(source))
            return false
        end
        Sky.Query(
            "INSERT INTO player_vehicles (license, citizenid, vehicle, hash, mods, plate, state, type, job) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)",
            {
                license,
                Sky.FW.GetIdentifier(source),
                model,
                vehicle_data.model,
                json.encode(vehicle_data),
                plate,
                1,
                vehicle_type,
                default_job
            }
        )
    end

    Sky.VehicleKeys.GiveOwned(source, plate, model)
    return plate
end

function Sky.Functions.ChangePlate(old_plate, new_plate)
    local rows = Sky.Query("SELECT " .. properties_column .. " FROM " .. table_name .. " WHERE plate = ?", { old_plate })
    if not rows[1] then
        Sky.Debug("warn", "[rcore Garage] Cannot change an unknown vehicle plate: " .. tostring(old_plate))
        return false
    end

    if old_plate ~= new_plate and Sky.Functions.IsPlateUsed(new_plate) then
        Sky.Debug("warn", "[rcore Garage] Cannot change to an already assigned plate: " .. tostring(new_plate))
        return false
    end

    local decoded, vehicle_data = pcall(json.decode, rows[1][properties_column])
    if not decoded or type(vehicle_data) ~= "table" then
        Sky.Debug("error", "[rcore Garage] Cannot change plate because the vehicle properties are invalid: " .. tostring(old_plate))
        return false
    end

    vehicle_data.plate = new_plate
    Sky.Query(
        "UPDATE " .. table_name .. " SET plate = ?, " .. properties_column .. " = ? WHERE plate = ?",
        { new_plate, json.encode(vehicle_data), old_plate }
    )
    return true
end
