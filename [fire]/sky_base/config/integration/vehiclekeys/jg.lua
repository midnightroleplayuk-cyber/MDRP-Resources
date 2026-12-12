if Sky.Config.vehiclekeys ~= "jg" then return end

local RESOURCE = "jg-vehiclekeys"

local function key_result(action, plate, result)
    if not result.success then
        Sky.Debug("warn", "[vehiclekeys/jg] Could not %s keys for plate %s: %s", action, tostring(plate), tostring(result.code))
        return false, result.code
    end
    return true
end

if IsDuplicityVersion() then
    function Sky.VehicleKeys.Give(player_id, plate, model)
        plate = Sky.Math.Trim(plate)
        return key_result("give", plate, exports[RESOURCE]:giveKeys(player_id, plate, model))
    end

    Sky.VehicleKeys.GiveOwned = Sky.VehicleKeys.Give

    function Sky.VehicleKeys.Remove(player_id, plate, model)
        plate = Sky.Math.Trim(plate)
        return key_result("remove", plate, exports[RESOURCE]:removeKeys(player_id, plate, model))
    end

    function Sky.VehicleKeys.SetLockState(vehicle, locked)
        if type(locked) ~= "boolean" then
            Sky.Debug("error", "[vehiclekeys/jg] Invalid lock state for vehicle %s: %s", tostring(vehicle), tostring(locked))
            return false
        end
        exports[RESOURCE]:setLockState(vehicle, locked and "lock" or "unlock")
        return true
    end
    return
end

function Sky.Functions.GiveVehicleKeys(vehicle, plate, model)
    plate = Sky.Math.Trim(plate)
    return key_result("give", plate, exports[RESOURCE]:giveKeys(plate, vehicle and GetEntityModel(vehicle) or model))
end

function Sky.Functions.RemoveVehicleKeys(vehicle, plate, model)
    plate = Sky.Math.Trim(plate)
    return key_result("remove", plate, exports[RESOURCE]:removeKeys(plate, vehicle and GetEntityModel(vehicle) or model))
end
