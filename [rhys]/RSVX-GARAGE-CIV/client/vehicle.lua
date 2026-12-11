Veh = {}

local function running(resource)
    return GetResourceState(resource) == 'started'
end

-- ---------------------------------------------------------------------- fuel

local FUEL_RESOURCES = { 'ox_fuel', 'lc_fuel', 'LegacyFuel', 'cdn-fuel', 'ps-fuel', 'qb-fuel', 'lj-fuel' }
local fuelResource

local function fuelSystem()
    if fuelResource ~= nil then return fuelResource end
    fuelResource = false
    if Config.Fuel == 'native' then return false end
    if Config.Fuel ~= 'auto' then
        fuelResource = running(Config.Fuel) and Config.Fuel or false
        return fuelResource
    end
    for i = 1, #FUEL_RESOURCES do
        if running(FUEL_RESOURCES[i]) then
            fuelResource = FUEL_RESOURCES[i]
            break
        end
    end
    return fuelResource
end

function Veh.getFuel(vehicle)
    if Config.Custom.getFuel then return Config.Custom.getFuel(vehicle) end
    local system = fuelSystem()
    if system == 'ox_fuel' then
        return Entity(vehicle).state.fuel or GetVehicleFuelLevel(vehicle)
    elseif system then
        local ok, level = pcall(function() return exports[system]:GetFuel(vehicle) end)
        if ok and type(level) == 'number' then return level end
    end
    return GetVehicleFuelLevel(vehicle)
end

function Veh.setFuel(vehicle, level)
    level = Utils.clamp(level, 0.0, 100.0, 100.0) + 0.0
    if Config.Custom.setFuel then return Config.Custom.setFuel(vehicle, level) end
    SetVehicleFuelLevel(vehicle, level)
    local system = fuelSystem()
    if system == 'ox_fuel' then
        Entity(vehicle).state:set('fuel', level, true)
    elseif system then
        pcall(function() exports[system]:SetFuel(vehicle, level) end)
    end
end

-- ---------------------------------------------------------------------- keys

local KEY_RESOURCES = { 'Renewed-Vehiclekeys', 'qbx_vehiclekeys', 'qb-vehiclekeys', 'wasabi_carlock', 'MrNewbVehicleKeys', 'qs-vehiclekeys' }

local function keySystem()
    if Config.Keys == 'none' then return nil end
    if Config.Keys ~= 'auto' then return running(Config.Keys) and Config.Keys or nil end
    for i = 1, #KEY_RESOURCES do
        if running(KEY_RESOURCES[i]) then return KEY_RESOURCES[i] end
    end
    return nil
end

function Veh.giveKeys(vehicle, plate)
    if Config.Custom.giveKeys then return Config.Custom.giveKeys(vehicle, plate) end
    local system = keySystem()
    if not system then return end
    pcall(function()
        if system == 'Renewed-Vehiclekeys' then
            exports['Renewed-Vehiclekeys']:addKey(plate)
        elseif system == 'qb-vehiclekeys' then
            TriggerEvent('vehiclekeys:client:SetOwner', plate)
        elseif system == 'wasabi_carlock' then
            exports.wasabi_carlock:GiveKey(plate)
        elseif system == 'MrNewbVehicleKeys' then
            exports.MrNewbVehicleKeys:GiveKeys(vehicle)
        elseif system == 'qs-vehiclekeys' then
            exports['qs-vehiclekeys']:GiveKeys(plate, GetDisplayNameFromVehicleModel(GetEntityModel(vehicle)), true)
        end
        -- qbx_vehiclekeys is handled on the server, where its export lives.
    end)
end

function Veh.removeKeys(vehicle, plate)
    if Config.Custom.removeKeys then return Config.Custom.removeKeys(vehicle, plate) end
    local system = keySystem()
    if not system then return end
    pcall(function()
        if system == 'Renewed-Vehiclekeys' then
            exports['Renewed-Vehiclekeys']:removeKey(plate)
        elseif system == 'wasabi_carlock' then
            exports.wasabi_carlock:RemoveKey(plate)
        elseif system == 'MrNewbVehicleKeys' then
            exports.MrNewbVehicleKeys:RemoveKeys(vehicle)
        elseif system == 'qs-vehiclekeys' then
            exports['qs-vehiclekeys']:RemoveKeys(plate, GetDisplayNameFromVehicleModel(GetEntityModel(vehicle)))
        end
    end)
end

-- -------------------------------------------------------------- model lookups

local SUBMARINES = { [joaat('submersible')] = true, [joaat('submersible2')] = true, [joaat('kosatka')] = true, [joaat('avisa')] = true }

--- Engine vehicle type for a model. Only a hint: the server uses it when it
--- has never seen the vehicle before, and reads the real type once it has.
function Veh.typeOf(hash)
    if IsThisModelAHeli(hash) then return 'heli' end
    if IsThisModelAPlane(hash) then return 'plane' end
    if SUBMARINES[hash] then return 'submarine' end
    if IsThisModelABoat(hash) or IsThisModelAJetski(hash) then return 'boat' end
    if IsThisModelABike(hash) and not IsThisModelAQuadbike(hash) then return 'bike' end
    if GetVehicleClassFromName(hash) == 11 and GetVehicleModelNumberOfSeats(hash) == 0 then return 'trailer' end
    return 'automobile'
end

--- Name, class and spawn name for a model, for the interface.
function Veh.describe(model)
    local hash = type(model) == 'number' and model or joaat(tostring(model))
    local valid = IsModelInCdimage(hash)
    local display = valid and GetDisplayNameFromVehicleModel(hash) or nil
    local spawnName = type(model) == 'string' and model:lower() or (display and display:lower()) or tostring(model)

    local name = Config.ModelLabels[spawnName]
    if not name and display then
        local label = GetLabelText(display)
        name = (label and label ~= 'NULL') and label or display
        local make = GetMakeNameFromVehicleModel(hash)
        if make and make ~= '' then
            local makeLabel = GetLabelText(make)
            if makeLabel and makeLabel ~= 'NULL' and not name:find(makeLabel, 1, true) then
                name = makeLabel .. ' ' .. name
            end
        end
    end

    local class = valid and GetVehicleClassFromName(hash) or -1
    return {
        hash = hash,
        valid = valid,
        name = name or spawnName,
        spawnName = spawnName,
        class = class,
        classLabel = Config.ClassLabels[class] or 'Vehicle',
        vtype = valid and Veh.typeOf(hash) or nil,
    }
end

-- ----------------------------------------------------------------- condition

local WHEELS = { 0, 1, 2, 3, 4, 5, 45, 47 }

local function round(n) return math.floor(n * 100 + 0.5) / 100 end

-- Samples a grid inside the body; GetVehicleDeformationAtPos is how far each point has been pushed in.
local function readDents(vehicle)
    local min, max = GetModelDimensions(GetEntityModel(vehicle))
    local dents = {}
    for ix = 0, 4 do
        for iy = 0, 6 do
            for iz = 0, 2 do
                local x = (min.x + (max.x - min.x) * ix / 4) * 0.85
                local y = (min.y + (max.y - min.y) * iy / 6) * 0.9
                local z = (min.z + (max.z - min.z) * iz / 2) * 0.85
                local d = #GetVehicleDeformationAtPos(vehicle, x, y, z)
                if d > 0.05 then dents[#dents + 1] = { round(x), round(y), round(z), round(d) } end
            end
        end
    end
    return dents
end

-- Damage scale differs per model, so hit each point in small steps until it is as deep as it was.
local function applyDents(vehicle, dents)
    for i = 1, #dents do
        local x, y, z, target = dents[i][1], dents[i][2], dents[i][3], dents[i][4]
        for _ = 1, 8 do
            if #GetVehicleDeformationAtPos(vehicle, x, y, z) >= target * 0.9 then break end
            SetVehicleDamage(vehicle, x, y, z, 80.0, 0.45, true)
            Wait(0)
        end
    end
end

--- Everything about the vehicle's state that the properties table may not carry.
function Veh.getCondition(vehicle)
    local cond = {
        fuel = Veh.getFuel(vehicle),
        engine = GetVehicleEngineHealth(vehicle),
        body = GetVehicleBodyHealth(vehicle),
        tank = GetVehiclePetrolTankHealth(vehicle),
        dirt = GetVehicleDirtLevel(vehicle),
        livery = GetVehicleLivery(vehicle),
        extras = {},
        tyres = {},
        doors = {},
        windows = {},
        dents = readDents(vehicle),
    }
    for id = 0, 20 do
        if DoesExtraExist(vehicle, id) then
            cond.extras[tostring(id)] = IsVehicleExtraTurnedOn(vehicle, id) == 1 or IsVehicleExtraTurnedOn(vehicle, id) == true
        end
    end
    for i = 1, #WHEELS do
        if IsVehicleTyreBurst(vehicle, WHEELS[i], false) then cond.tyres[#cond.tyres + 1] = WHEELS[i] end
    end
    for door = 0, 5 do
        if IsVehicleDoorDamaged(vehicle, door) then cond.doors[#cond.doors + 1] = door end
    end
    for window = 0, 7 do
        if not IsVehicleWindowIntact(vehicle, window) then cond.windows[#cond.windows + 1] = window end
    end
    return cond
end

function Veh.applyCondition(vehicle, cond)
    if type(cond) ~= 'table' then return end

    -- Extras first: switching one can repair the bodywork.
    if type(cond.extras) == 'table' then
        for id, on in pairs(cond.extras) do
            id = tonumber(id)
            if id and DoesExtraExist(vehicle, id) then SetVehicleExtra(vehicle, id, not on) end
        end
    end
    if cond.livery and cond.livery >= 0 and GetVehicleLiveryCount(vehicle) > 0 then
        SetVehicleLivery(vehicle, cond.livery)
    end

    -- Before health: denting the body knocks its health down.
    if type(cond.dents) == 'table' then applyDents(vehicle, cond.dents) end

    if cond.engine then SetVehicleEngineHealth(vehicle, cond.engine + 0.0) end
    if cond.body then SetVehicleBodyHealth(vehicle, cond.body + 0.0) end
    if cond.tank then SetVehiclePetrolTankHealth(vehicle, cond.tank + 0.0) end
    if cond.dirt then SetVehicleDirtLevel(vehicle, cond.dirt + 0.0) end
    if cond.fuel then Veh.setFuel(vehicle, cond.fuel) end

    if type(cond.tyres) == 'table' then
        for i = 1, #cond.tyres do SetVehicleTyreBurst(vehicle, cond.tyres[i], true, 1000.0) end
    end
    if type(cond.doors) == 'table' then
        for i = 1, #cond.doors do SetVehicleDoorBroken(vehicle, cond.doors[i], true) end
    end
    if type(cond.windows) == 'table' then
        for i = 1, #cond.windows do SmashVehicleWindow(vehicle, cond.windows[i]) end
    end
end

--- Applies everything the server attached to a vehicle it spawned.
function Veh.applyBag(vehicle, bag)
    if type(bag) ~= 'table' or not DoesEntityExist(vehicle) then return end
    SetEntityAsMissionEntity(vehicle, true, true)
    SetVehicleHasBeenOwnedByPlayer(vehicle, true)
    SetVehicleNeedsToBeHotwired(vehicle, false)
    SetVehRadioStation(vehicle, 'OFF')
    Framework.setProps(vehicle, bag.props)
    if bag.plate then SetVehicleNumberPlateText(vehicle, bag.plate) end
    Veh.applyCondition(vehicle, bag.cond)
end

-- Whoever the game makes the network owner applies the saved state, so it
-- still works if the player who asked for the vehicle is not the owner.
AddStateBagChangeHandler('rsvxGarage', nil, function(bagName, _, value)
    if type(value) ~= 'table' then return end
    CreateThread(function()
        local vehicle = 0
        local deadline = GetGameTimer() + 5000
        while GetGameTimer() < deadline do
            vehicle = GetEntityFromStateBagName(bagName)
            if vehicle ~= 0 and DoesEntityExist(vehicle) then break end
            Wait(50)
        end
        if vehicle == 0 or not DoesEntityExist(vehicle) then return end
        if NetworkGetEntityOwner(vehicle) ~= PlayerId() then return end
        Veh.applyBag(vehicle, value)
    end)
end)

-- ------------------------------------------------------------------- mileage

local tracking = { vehicle = 0, last = nil, metres = 0.0, sentAt = 0 }

local function flush()
    if tracking.metres >= 25.0 and tracking.vehicle ~= 0 and DoesEntityExist(tracking.vehicle) then
        TriggerServerEvent(EVT .. ':mileage', NetworkGetNetworkIdFromEntity(tracking.vehicle), Utils.round(tracking.metres, 1))
    end
    tracking.metres = 0.0
    tracking.sentAt = GetGameTimer()
end

--- Called from the one slow client loop. Adds up distance driven in owned
--- vehicles and reports it about once a minute.
function Veh.tick(ped, coords)
    local vehicle = GetVehiclePedIsIn(ped, false)
    local driving = vehicle ~= 0 and GetPedInVehicleSeat(vehicle, -1) == ped

    if not driving then
        if tracking.vehicle ~= 0 then
            flush()
            tracking.vehicle, tracking.last = 0, nil
        end
        return
    end

    if tracking.vehicle ~= vehicle then
        flush()
        local bag = Entity(vehicle).state.rsvxGarage
        if type(bag) ~= 'table' or bag.fleet then
            tracking.vehicle, tracking.last = 0, nil
            return
        end
        tracking.vehicle, tracking.last = vehicle, coords
        return
    end

    local step = #(coords - tracking.last)
    tracking.last = coords
    -- Ignore teleports.
    if step < 150.0 then tracking.metres = tracking.metres + step end
    if GetGameTimer() - tracking.sentAt > 60000 then flush() end
end
