local function IsInWhitelistedArea(coords)
    local areasCfg = Config.placing.checks.whitelistedAreas
    if not (areasCfg and areasCfg.enabled) then
        return false
    end

    for _, area in pairs(areasCfg.areas or {}) do
        if IsWithinDistance(coords, area.coords, area.radius) then
            return true
        end
    end
    return false
end

local function IsInHousing(player)
    local housingCfg = Config.placing.checks.housing
    if not (housingCfg and housingCfg.enabled) then
        return false
    end

    local sys = housingCfg.system
    if sys == 'nolag_properties' then
        return Player(player).state.insideArea or Player(player).state.currentProperty or Player(player).state.propertyId
    elseif sys == 'bcs_housing' then
        return Player(player).state.insideArea or Player(player).state.isInsideHome
    elseif sys == 'vms_housing' then
        return exports['vms_housing']:GetPlayerCurrentProperty(player) ~= nil
    elseif sys == 'loaf_housing' then
        return Player(player).state.loaf_housing_instance ~= nil
    elseif sys == 'rtx_housing' then
        return exports["rtx_housing"]:IsPlayerInsideProperty(player)
    end

    -- This housing system can only be checked on the client, so let it through here
    return true
end

function IsAllowedToPlace(player, coords, objectType)
    local checks = Config.placing.checks
    local pedCoords = GetEntityCoords(GetPlayerPed(player))
    coords = coords or pedCoords
    
    local maxDist = Settings.misc.maxPlaceDistance or 8.0
    if not IsWithinDistance(pedCoords, coords, maxDist) then
        return false, L('placement.cant_place', { name = L('placement.' .. objectType) })
    end

    local housingEnabled = checks.housing and checks.housing.enabled
    local areasEnabled = checks.whitelistedAreas and checks.whitelistedAreas.enabled

    local inHousing = IsInHousing(player)
    local inArea = IsInWhitelistedArea(coords)

    if checks.onlyInNonDefaultRoutingBucket then
        local inNonDefaultBucket = GetPlayerRoutingBucket(player) ~= 0
        if not inNonDefaultBucket and not inArea then
            return false, L('placement.cant_place', { name = L('placement.' .. objectType) })
        end
    end

    if checks.limits and checks.limits.enabled then
        local playersPlacedAmount = GetPlayerPlacedAmount(player, objectType)
        local maxAmount = checks.limits[objectType]

        if maxAmount and playersPlacedAmount >= maxAmount then
            return false, L('placement.cant_place_limit', { name = L('placement.' .. objectType) })
        end
    end

    if housingEnabled and areasEnabled then
        if inHousing or inArea then
            return true
        end
        return false, L('placement.cant_place', { name = L('placement.' .. objectType) })
    elseif housingEnabled then
        if inHousing then
            return true
        end
        return false, L('placement.cant_place', { name = L('placement.' .. objectType) })
    elseif areasEnabled then
        if inArea then
            return true
        end
        return false, L('placement.cant_place', { name = L('placement.' .. objectType) })
    end

    return true
end
