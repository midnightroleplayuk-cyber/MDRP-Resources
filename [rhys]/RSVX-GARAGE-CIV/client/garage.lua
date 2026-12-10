GarageUI = { isOpen = false }

local current          -- garage the interface is showing
local impoundTarget    -- vehicle the impound form is about
local busy = false
local trackBlip

local function send(action, data)
    SendNUIMessage({ action = action, data = data })
end

local function notifyResult(result)
    local text = Utils.message(result)
    if text then Framework.notify(text, result.ok and 'success' or 'error') end
end

local function uiConfig()
    return {
        currency = Config.UI.currency,
        distanceUnit = Config.UI.distanceUnit,
        imageUrl = Config.UI.imageUrl,
        accent = Config.UI.accent,
        allowRename = Config.UI.allowRename,
        allowFavourite = Config.UI.allowFavourite,
        allowTrack = Config.UI.allowTrack,
        allowPreview = Config.UI.allowPreview,
        classLabels = Config.ClassLabels,
    }
end

--- Adds the things only the game client knows: display name, class, validity.
local function enrich(v)
    local d = Veh.describe(v.model)
    v.modelName = d.name
    v.name = (v.nickname and v.nickname ~= '') and v.nickname or d.name
    v.spawnName = d.spawnName
    v.class = d.class
    v.classLabel = d.classLabel
    v.valid = d.valid
    v.hint = d.vtype
    return v
end

local function enrichAll(list)
    for i = 1, #(list or {}) do enrich(list[i]) end
    return list or {}
end

local function fetch(g)
    local result = Utils.request('garage:open', { garage = g.id })
    if not result.ok then return result end
    enrichAll(result.vehicles)
    enrichAll(result.fleet)
    return result
end

-- ---------------------------------------------------------------- open/close

function GarageUI.close()
    if not GarageUI.isOpen then return end
    GarageUI.isOpen = false
    current = nil
    impoundTarget = nil
    Spawning.endPreview()
    SetNuiFocus(false, false)
    send('close')
end

local function show(view, data)
    GarageUI.isOpen = true
    data.ui = uiConfig()
    data.locale = Locale.ui
    data.view = view
    SetNuiFocus(true, true)
    send('open', data)
end

function GarageUI.open(g)
    if GarageUI.isOpen or busy then return end
    busy = true
    local result = fetch(g)
    busy = false
    if not result.ok then return notifyResult(result) end
    current = g
    show(g.type == 'impound' and 'impound' or 'garage', result)
end

-- --------------------------------------------------------------------- store

local function nearbyVehicle(ped)
    local vehicle = GetVehiclePedIsIn(ped, false)
    if vehicle ~= 0 then
        if GetPedInVehicleSeat(vehicle, -1) ~= ped then return 0, true end
        return vehicle, true
    end
    local coords = GetEntityCoords(ped)
    vehicle = GetVehiclePedIsIn(ped, true)
    if vehicle ~= 0 and DoesEntityExist(vehicle) and #(coords - GetEntityCoords(vehicle)) < 7.0 then return vehicle, false end
    vehicle = GetClosestVehicle(coords.x, coords.y, coords.z, 6.0, 0, 71)
    return vehicle, false
end

GarageUI.nearbyVehicle = nearbyVehicle

function GarageUI.storeVehicle(g)
    if busy or GarageUI.isOpen then return end
    local ped = PlayerPedId()
    local vehicle, inside = nearbyVehicle(ped)
    if vehicle == 0 or not DoesEntityExist(vehicle) or not NetworkGetEntityIsNetworked(vehicle) then
        return Framework.notify(L('not_in_vehicle'), 'error')
    end

    busy = true
    local payload = {
        garage = g.id,
        netId = NetworkGetNetworkIdFromEntity(vehicle),
        props = Framework.getProps(vehicle),
        cond = Veh.getCondition(vehicle),
    }
    local plate = Utils.plate(GetVehicleNumberPlateText(vehicle))

    if inside then
        TaskLeaveVehicle(ped, vehicle, 0)
        local deadline = GetGameTimer() + 4000
        while IsPedInVehicle(ped, vehicle, true) and GetGameTimer() < deadline do Wait(50) end
        Wait(250)
    end

    local result = Utils.request('vehicle:store', payload)
    busy = false
    if result.ok then Veh.removeKeys(vehicle, plate) end
    notifyResult(result)
end

-- ------------------------------------------------------------- NUI callbacks

-- Requests the interface may pass straight through to the server.
-- The server still checks every one of them.
local PASSTHROUGH = {
    ['transfer:options'] = true,
    ['transfer:confirm'] = true,
    ['vehicle:rename'] = true,
    ['vehicle:favourite'] = true,
    ['vehicle:details'] = true,
    ['impound:hold'] = true,
    ['admin:overview'] = true,
    ['admin:garage:save'] = true,
    ['admin:garage:delete'] = true,
    ['admin:access:list'] = true,
    ['admin:access:set'] = true,
    ['admin:vehicle:owner'] = true,
    ['admin:vehicle:store'] = true,
    ['admin:vehicle:impound'] = true,
    ['admin:vehicle:release'] = true,
    ['admin:impounds'] = true,
    ['admin:cleanup'] = true,
    ['admin:logs'] = true,
}

local function withText(result)
    result.text = Utils.message(result)
    return result
end

RegisterNUICallback('close', function(_, cb)
    GarageUI.close()
    cb({ ok = true })
end)

RegisterNUICallback('server', function(body, cb)
    if type(body) ~= 'table' or not PASSTHROUGH[body.name] then return cb({ ok = false }) end
    cb(withText(Utils.request(body.name, type(body.payload) == 'table' and body.payload or {})))
end)

RegisterNUICallback('refresh', function(_, cb)
    if not current then return cb({ ok = false }) end
    cb(withText(fetch(current)))
end)

--- Shared by take out, fleet, release and recover: anything that ends with
--- a vehicle appearing in a parking bay.
local function spawnAction(name, payload, hint)
    local g = current
    if not g or busy then return { ok = false } end
    if hint and hint.valid == false then
        return withText({ ok = false, error = 'model_missing' })
    end

    payload.garage = g.id
    payload.spawn = Spawning.freeIndex(g)
    payload.vtype = hint and hint.hint or nil
    if not payload.spawn then return withText({ ok = false, error = 'spawn_blocked' }) end

    busy = true
    Spawning.endPreview()
    local result = Utils.request(name, payload)
    busy = false

    if result.ok and result.netId then
        GarageUI.close()
        if not Spawning.finish(result, g) then
            Utils.debug('vehicle', result.netId, 'did not stream in for setup')
        end
        notifyResult(result)
    end
    return withText(result)
end

RegisterNUICallback('takeout', function(body, cb)
    cb(spawnAction('vehicle:takeout', { plate = body.plate }, body))
end)

RegisterNUICallback('fleet', function(body, cb)
    cb(spawnAction('fleet:takeout', { index = body.index }, body))
end)

RegisterNUICallback('release', function(body, cb)
    cb(spawnAction('impound:release', { id = body.id, staff = body.staff == true }, body))
end)

RegisterNUICallback('recover', function(body, cb)
    cb(spawnAction('impound:recover', { plate = body.plate }, body))
end)

RegisterNUICallback('preview', function(body, cb)
    local g = current
    if not g or not Config.UI.allowPreview then return cb({ ok = false }) end
    local result = Utils.request('vehicle:preview', { garage = g.id, plate = body.plate, index = body.index })
    if not result.ok then return cb(withText(result)) end
    local ok, problem = Spawning.preview(g, result.model, result.props, result.cond)
    if not ok then return cb(withText({ ok = false, error = problem })) end
    cb({ ok = true })
end)

RegisterNUICallback('previewEnd', function(_, cb)
    Spawning.endPreview()
    cb({ ok = true })
end)

RegisterNUICallback('track', function(body, cb)
    local result = Utils.request('vehicle:track', { plate = body.plate })
    if result.ok and result.coords then
        local c = result.coords
        SetNewWaypoint(c.x + 0.0, c.y + 0.0)
        if trackBlip and DoesBlipExist(trackBlip) then RemoveBlip(trackBlip) end
        local blip = AddBlipForCoord(c.x + 0.0, c.y + 0.0, c.z + 0.0)
        SetBlipSprite(blip, 225)
        SetBlipColour(blip, 27)
        SetBlipScale(blip, 0.85)
        BeginTextCommandSetBlipName('STRING')
        AddTextComponentSubstringPlayerName(tostring(body.plate))
        EndTextCommandSetBlipName(blip)
        trackBlip = blip
        SetTimeout((Config.UI.trackSeconds or 90) * 1000, function()
            if trackBlip == blip and DoesBlipExist(blip) then
                RemoveBlip(blip)
                trackBlip = nil
            end
        end)
    end
    cb(withText(result))
end)

-- ------------------------------------------------------------------- impound

function GarageUI.openImpoundForm()
    if GarageUI.isOpen or busy then return end
    local ped = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(ped, false)
    if vehicle == 0 then vehicle = nearbyVehicle(ped) end
    if vehicle == 0 or not DoesEntityExist(vehicle) or not NetworkGetEntityIsNetworked(vehicle) then
        return Framework.notify(L('not_in_vehicle'), 'error')
    end

    busy = true
    local result = Utils.request('impound:check')
    busy = false
    if not result.ok then return notifyResult(result) end

    impoundTarget = vehicle
    local d = Veh.describe(GetEntityModel(vehicle))
    result.vehicle = { name = d.name, plate = Utils.plate(GetVehicleNumberPlateText(vehicle)), classLabel = d.classLabel }
    show('impoundForm', result)
end

RegisterNUICallback('impoundSubmit', function(body, cb)
    local vehicle = impoundTarget
    if not vehicle or not DoesEntityExist(vehicle) then
        GarageUI.close()
        return cb(withText({ ok = false, error = 'not_found' }))
    end

    local ped = PlayerPedId()
    local payload = {
        netId = NetworkGetNetworkIdFromEntity(vehicle),
        reason = body.reason,
        fee = body.fee,
        hours = body.hours,
        hold = body.hold == true,
        lot = body.lot,
        props = Framework.getProps(vehicle),
        cond = Veh.getCondition(vehicle),
    }

    if IsPedInVehicle(ped, vehicle, true) then
        TaskLeaveVehicle(ped, vehicle, 0)
        local deadline = GetGameTimer() + 4000
        while IsPedInVehicle(ped, vehicle, true) and GetGameTimer() < deadline do Wait(50) end
        Wait(250)
    end

    local result = Utils.request('impound:create', payload)
    if result.ok then
        GarageUI.close()
        notifyResult(result)
    end
    cb(withText(result))
end)

-- --------------------------------------------------------------------- admin

function GarageUI.openAdmin()
    if GarageUI.isOpen or busy then return end
    busy = true
    local result = Utils.request('admin:overview')
    busy = false
    if not result.ok then return notifyResult(result) end
    show('admin', result)
end

RegisterNUICallback('adminVehicles', function(body, cb)
    local result = Utils.request('admin:vehicles', { query = body.query })
    if result.ok then enrichAll(result.vehicles) end
    cb(withText(result))
end)

--- Where the admin is standing, for placing access and spawn points.
RegisterNUICallback('position', function(_, cb)
    local ped = PlayerPedId()
    local entity = GetVehiclePedIsIn(ped, false)
    if entity == 0 then entity = ped end
    local c = GetEntityCoords(entity)
    cb({
        ok = true,
        x = Utils.round(c.x, 2),
        y = Utils.round(c.y, 2),
        z = Utils.round(c.z, 2),
        w = Utils.round(GetEntityHeading(entity), 1),
    })
end)

--- Lets the fleet editor check a spawn name before it is saved.
RegisterNUICallback('describe', function(body, cb)
    local model = tostring(body.model or ''):lower()
    if model == '' or not model:match('^[%w_%-]+$') then return cb({ ok = false }) end
    local d = Veh.describe(model)
    cb({ ok = d.valid, name = d.name, classLabel = d.classLabel })
end)

RegisterNUICallback('goto', function(body, cb)
    -- Sets a waypoint to a garage from the admin list.
    if type(body.x) == 'number' and type(body.y) == 'number' then SetNewWaypoint(body.x + 0.0, body.y + 0.0) end
    cb({ ok = true })
end)

-- These are called from key mappings, chat commands, target scripts and net
-- events. Each one waits on the server, so give each call its own thread.
for _, name in ipairs({ 'open', 'storeVehicle', 'openImpoundForm', 'openAdmin' }) do
    local fn = GarageUI[name]
    GarageUI[name] = function(...)
        local args = { ... }
        CreateThread(function() fn(table.unpack(args)) end)
    end
end
