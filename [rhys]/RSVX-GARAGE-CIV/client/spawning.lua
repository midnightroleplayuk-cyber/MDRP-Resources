Spawning = {}

local preview = { vehicle = 0, cam = 0, active = false }

--- First parking bay with nothing in it, or nil if they are all blocked.
--- The server checks again before it creates anything.
function Spawning.freeIndex(g)
    local radius = Config.Spawn.clearRadius + 0.0
    for i = 1, #g.spawns do
        local p = g.spawns[i]
        if not IsPositionOccupied(p.x + 0.0, p.y + 0.0, p.z + 0.0, radius, false, true, true, false, false, 0, false) then
            return i
        end
    end
    return nil
end

local function waitForVehicle(netId, timeout)
    local deadline = GetGameTimer() + timeout
    while GetGameTimer() < deadline do
        if NetworkDoesEntityExistWithNetworkId(netId) then
            local vehicle = NetworkGetEntityFromNetworkId(netId)
            if vehicle ~= 0 and DoesEntityExist(vehicle) then return vehicle end
        end
        Wait(50)
    end
    return 0
end

local function takeControl(vehicle, timeout)
    local deadline = GetGameTimer() + timeout
    while not NetworkHasControlOfEntity(vehicle) and GetGameTimer() < deadline do
        NetworkRequestControlOfEntity(vehicle)
        Wait(50)
    end
    return NetworkHasControlOfEntity(vehicle)
end

--- Called once the server has created a vehicle for us: restores its saved
--- state, hands over keys and seats the player.
function Spawning.finish(result, g)
    local vehicle = waitForVehicle(result.netId, 10000)
    if vehicle == 0 then return false end

    local bag
    local deadline = GetGameTimer() + 3000
    repeat
        bag = Entity(vehicle).state.rsvxGarage
        if not bag then Wait(50) end
    until bag or GetGameTimer() > deadline

    if takeControl(vehicle, 3000) then
        Veh.applyBag(vehicle, bag)
        if g.kind == 'car' then SetVehicleOnGroundProperly(vehicle) end
    end

    local plate = Utils.plate(GetVehicleNumberPlateText(vehicle))
    Veh.giveKeys(vehicle, result.plate or plate)

    if Config.Spawn.warpIntoVehicle then
        TaskWarpPedIntoVehicle(PlayerPedId(), vehicle, -1)
    end
    return true
end

-- ------------------------------------------------------------------- preview

function Spawning.endPreview()
    preview.active = false
    if preview.cam ~= 0 then
        RenderScriptCams(false, true, 350, true, false)
        DestroyCam(preview.cam, false)
        preview.cam = 0
    end
    if preview.vehicle ~= 0 and DoesEntityExist(preview.vehicle) then
        DeleteEntity(preview.vehicle)
    end
    preview.vehicle = 0
end

function Spawning.isPreviewing()
    return preview.active
end

--- Shows a local-only copy of the vehicle in a parking bay with an orbiting
--- camera. Nobody else can see it and it cannot be driven or collided with.
function Spawning.preview(g, model, props, cond)
    Spawning.endPreview()

    local hash = type(model) == 'number' and model or joaat(tostring(model))
    if not IsModelInCdimage(hash) or not IsModelAVehicle(hash) then return false, 'model_missing' end

    RequestModel(hash)
    local deadline = GetGameTimer() + 8000
    while not HasModelLoaded(hash) do
        if GetGameTimer() > deadline then return false, 'model_missing' end
        Wait(20)
    end

    local p = g.spawns[Spawning.freeIndex(g) or 1]
    local vehicle = CreateVehicle(hash, p.x + 0.0, p.y + 0.0, p.z + 0.0, p.w + 0.0, false, false)
    SetModelAsNoLongerNeeded(hash)
    if vehicle == 0 then return false, 'spawn_failed' end

    SetEntityCollision(vehicle, false, false)
    FreezeEntityPosition(vehicle, true)
    SetEntityInvincible(vehicle, true)
    SetVehicleDoorsLocked(vehicle, 2)
    SetVehicleEngineOn(vehicle, false, true, true)
    Framework.setProps(vehicle, props)
    if type(cond) == 'table' then
        Veh.applyCondition(vehicle, {
            extras = cond.extras, livery = cond.livery, dirt = cond.dirt, dents = cond.dents,
            engine = cond.engine, body = cond.body, tyres = cond.tyres, doors = cond.doors, windows = cond.windows,
        })
    end

    local min, max = GetModelDimensions(hash)
    local length = math.max(max.y - min.y, max.x - min.x)
    local distance = length * 1.25 + 2.5
    local height = (max.z - min.z) * 0.55 + 0.6
    local centre = GetEntityCoords(vehicle)

    local cam = CreateCam('DEFAULT_SCRIPTED_CAMERA', true)
    SetCamFov(cam, 45.0)
    SetCamActive(cam, true)
    RenderScriptCams(true, true, 500, true, false)

    preview.vehicle, preview.cam, preview.active = vehicle, cam, true

    CreateThread(function()
        local angle = math.rad(p.w + 140.0)
        while preview.active and preview.cam == cam do
            angle = angle + 0.0045
            SetCamCoord(cam, centre.x + math.cos(angle) * distance, centre.y + math.sin(angle) * distance, centre.z + height)
            PointCamAtCoord(cam, centre.x, centre.y, centre.z + 0.2)
            Wait(0)
        end
    end)
    return true
end
