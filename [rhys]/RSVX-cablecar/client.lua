local CAR_MODEL = `p_cablecar_s`
local DOOR_L_MODEL = `p_cablecar_s_door_l`
local DOOR_R_MODEL = `p_cablecar_s_door_r`
local ANIM_DICT = 'p_cablecar_s'
local SOUND_SET = 'CABLE_CAR_SOUNDS'
local STATE_KEY = 'rsvxCableCar'

local TRACK_NODES = {
    {
        vec3(-740.911, 5599.341, 47.25),
        vec3(-739.557, 5599.346, 46.997),
        vec3(-581.009, 5596.517, 77.379),
        vec3(-575.717, 5596.388, 79.22),
        vec3(-273.805, 5590.844, 240.795),
        vec3(-268.707, 5590.744, 243.395),
        vec3(6.896, 5585.668, 423.614),
        vec3(11.774, 5585.591, 426.711),
        vec3(236.82, 5581.445, 599.642),
        vec3(241.365, 5581.369, 603.183),
        vec3(412.855, 5578.216, 774.401),
        vec3(417.541, 5578.124, 777.688),
        vec3(444.93, 5577.589, 786.535),
        vec3(446.288, 5577.59, 786.75),
    },
    {
        vec3(446.291, 5566.377, 786.75),
        vec3(444.937, 5566.383, 786.551),
        vec3(417.371, 5567.001, 777.708),
        vec3(412.661, 5567.085, 774.439),
        vec3(241.31, 5570.594, 603.137),
        vec3(236.821, 5570.663, 599.561),
        vec3(11.35, 5575.298, 426.629),
        vec3(6.575, 5575.391, 423.57),
        vec3(-268.965, 5580.996, 243.386),
        vec3(-273.993, 5581.124, 240.808),
        vec3(-575.898, 5587.286, 79.251),
        vec3(-581.321, 5587.4, 77.348),
        vec3(-739.646, 5590.614, 47.006),
        vec3(-740.97, 5590.617, 47.306),
    },
}

local CAR_HEADING = { 270.0, 90.0 }
local CAR_GOES_UP_FIRST = { true, false }

local HOOK_ANIMS = {
    up = { [0] = '_up_9', [1] = '_up_1', [3] = '_up_3', [5] = '_up_4', [7] = '_up_5', [9] = '_up_6', [11] = '_up_8', [12] = '_up_9' },
    down = { [0] = '_down_1', [1] = '_down_2', [3] = '_down_3', [5] = '_down_4', [7] = '_down_5', [9] = '_down_6', [11] = '_down_8', [12] = '_down_9' },
}

local BOTTOM_STATION = vec3(-740.9, 5595.0, 42.0)
local TOP_STATION = vec3(446.3, 5572.0, 781.5)

local cars = {}
local standIns = {}
local epoch
local lastPhase
local active = false
local riding
local cabinMin, cabinMax

local waitMs = math.floor(Config.StationWait * 1000)
local doorMs = math.max(1, math.floor(Config.DoorTime * 1000))
local closeMs = doorMs + math.floor(Config.DepartDelay * 1000)
local rampMs, travelMs, legMs

local function buildTrack(nodes)
    local cumulative = { 0.0 }
    for i = 2, #nodes do
        cumulative[i] = cumulative[i - 1] + #(nodes[i] - nodes[i - 1])
    end
    return { nodes = nodes, cumulative = cumulative, length = cumulative[#nodes] }
end

local tracks = { buildTrack(TRACK_NODES[1]), buildTrack(TRACK_NODES[2]) }

do
    local length = (tracks[1].length + tracks[2].length) / 2
    rampMs = math.floor(Config.RampTime * 1000)
    travelMs = math.floor(length / Config.Speed * 1000) + rampMs
    if travelMs < rampMs * 2 then rampMs = math.floor(travelMs / 2) end
    legMs = waitMs + closeMs + travelMs + doorMs
end

local function travelProgress(t)
    local cruise = travelMs - rampMs
    if rampMs <= 0 then return t / travelMs end
    if t < rampMs then
        return (t * t) / (2 * rampMs * cruise)
    elseif t <= travelMs - rampMs then
        return (t - rampMs / 2) / cruise
    end
    local left = travelMs - t
    return 1.0 - (left * left) / (2 * rampMs * cruise)
end

-- leg (0 outbound, 1 return), phase, progress, door opening
local function getTimetable(now)
    local t = (now - epoch) % (legMs * 2)
    local leg = 0
    if t >= legMs then
        leg = 1
        t = t - legMs
    end

    if t < waitMs then
        return leg, 'wait', 0.0, 1.0
    end
    t = t - waitMs

    if t < closeMs then
        return leg, 'closing', 0.0, 1.0 - math.min(1.0, t / doorMs)
    end
    t = t - closeMs

    if t < travelMs then
        return leg, 'travel', travelProgress(t), 0.0
    end
    t = t - travelMs

    return leg, 'opening', 1.0, math.min(1.0, t / doorMs)
end

local function trackPosition(track, progress)
    local nodes, cumulative = track.nodes, track.cumulative
    local distance = progress * track.length
    local segment = #nodes - 1
    for i = 1, #nodes - 1 do
        if distance <= cumulative[i + 1] then
            segment = i
            break
        end
    end

    local span = cumulative[segment + 1] - cumulative[segment]
    local f = span > 0.0 and (distance - cumulative[segment]) / span or 0.0
    local a, b = nodes[segment], nodes[segment + 1]
    local z = a.z + (b.z - a.z) * f

    if span > 30.0 then
        z = z - (1.0 - math.abs(1.0 - 2.0 * f)) * Config.CableSag
    end

    return vec3(a.x + (b.x - a.x) * f, a.y + (b.y - a.y) * f, z), segment
end

local function distanceToLine(point)
    local line = TOP_STATION - BOTTOM_STATION
    local f = ((point.x - BOTTOM_STATION.x) * line.x + (point.y - BOTTOM_STATION.y) * line.y + (point.z - BOTTOM_STATION.z) * line.z)
        / (line.x * line.x + line.y * line.y + line.z * line.z)
    f = math.max(0.0, math.min(1.0, f))
    return #(point - (BOTTOM_STATION + line * f))
end

local function loadModel(model)
    RequestModel(model)
    while not HasModelLoaded(model) do Wait(50) end
end

local function setDoors(car, opening)
    local y = Config.DoorClosed + Config.DoorTravel * opening
    local doors = car.doors
    for i = 1, 4 do DetachEntity(doors[i], false, false) end
    AttachEntityToEntity(doors[1], car.entity, 0, 0.0, -y, 0.0, 0.0, 0.0, 0.0, false, false, true, false, 2, true)
    AttachEntityToEntity(doors[2], car.entity, 0, 0.0, y, 0.0, 0.0, 0.0, 0.0, false, false, true, false, 2, true)
    AttachEntityToEntity(doors[3], car.entity, 0, 0.0, y, 0.0, 0.0, 0.0, 180.0, false, false, true, false, 2, true)
    AttachEntityToEntity(doors[4], car.entity, 0, 0.0, -y, 0.0, 0.0, 0.0, 180.0, false, false, true, false, 2, true)
    car.doorOpening = opening
end

local function spawnCars()
    loadModel(CAR_MODEL)
    loadModel(DOOR_L_MODEL)
    loadModel(DOOR_R_MODEL)

    if Config.HookAnimations then
        RequestAnimDict(ANIM_DICT)
        while not HasAnimDictLoaded(ANIM_DICT) do Wait(50) end
    end

    if Config.Sounds then
        RequestScriptAudioBank('CABLE_CAR', false, -1)
        RequestScriptAudioBank('CABLE_CAR_SOUNDS', false, -1)
    end

    cabinMin, cabinMax = GetModelDimensions(CAR_MODEL)

    for i = 1, 2 do
        local start = tracks[i].nodes[1]
        local entity = CreateObjectNoOffset(CAR_MODEL, start.x, start.y, start.z, false, false, false)
        FreezeEntityPosition(entity, true)
        SetEntityRotation(entity, 0.0, 0.0, CAR_HEADING[i], 0, true)
        SetEntityLodDist(entity, 1500)

        local doors = {
            CreateObjectNoOffset(DOOR_L_MODEL, start.x, start.y, start.z, false, false, false),
            CreateObjectNoOffset(DOOR_R_MODEL, start.x, start.y, start.z, false, false, false),
            CreateObjectNoOffset(DOOR_L_MODEL, start.x, start.y, start.z, false, false, false),
            CreateObjectNoOffset(DOOR_R_MODEL, start.x, start.y, start.z, false, false, false),
        }

        cars[i] = { index = i, entity = entity, doors = doors, track = tracks[i], position = start }
        setDoors(cars[i], 1.0)
    end

    SetModelAsNoLongerNeeded(CAR_MODEL)
    SetModelAsNoLongerNeeded(DOOR_L_MODEL)
    SetModelAsNoLongerNeeded(DOOR_R_MODEL)
end

local function stopRunningSound(car)
    if car.sound then
        StopSound(car.sound)
        ReleaseSoundId(car.sound)
        car.sound = nil
    end
end

local function startRunningSound(car)
    if not Config.Sounds or car.sound then return end
    car.sound = GetSoundId()
    PlaySoundFromEntity(car.sound, 'Running', car.entity, SOUND_SET, false, 0)
end

local function playCarSound(car, name)
    if Config.Sounds then
        PlaySoundFromEntity(-1, name, car.entity, SOUND_SET, false, 0)
    end
end

local function playHookAnim(car, leg, segment)
    if not Config.HookAnimations then return end

    local goingUp = CAR_GOES_UP_FIRST[car.index]
    if leg == 1 then goingUp = not goingUp end

    local key = leg == 0 and segment - 1 or segment
    local suffix = (goingUp and HOOK_ANIMS.up or HOOK_ANIMS.down)[key]
    if suffix then
        PlayEntityAnim(car.entity, ('C%d%s'):format(car.index, suffix), ANIM_DICT, 8.0, false, true, false, 0.0, 0)
    end
end

local function isInsideCar(car, coords)
    local offset = GetOffsetFromEntityGivenWorldCoords(car.entity, coords.x, coords.y, coords.z)
    local margin = Config.CabinMargin
    local floor = Config.FloorOffset
    return offset.x > cabinMin.x + margin and offset.x < cabinMax.x - margin
        and offset.y > cabinMin.y + margin and offset.y < cabinMax.y - margin
        and offset.z > floor - 0.5 and offset.z < floor + 3.0
end

local function carPlayerIsIn(coords)
    for i = 1, 2 do
        if #(coords - cars[i].position) < 12.0 and isInsideCar(cars[i], coords) then
            return cars[i]
        end
    end
end

local function attachToCar(car)
    local ped = cache.ped
    local coords = GetEntityCoords(ped)
    local offset = GetOffsetFromEntityGivenWorldCoords(car.entity, coords.x, coords.y, coords.z)
    local heading = GetEntityHeading(ped) - GetEntityHeading(car.entity)
    AttachEntityToEntity(ped, car.entity, 0, offset.x, offset.y, offset.z, 0.0, 0.0, heading, false, false, false, true, 2, true)
    riding = car.index
    LocalPlayer.state:set(STATE_KEY, { car = car.index, x = offset.x, y = offset.y, z = offset.z, h = heading }, true)
end

local function detachFromCar()
    DetachEntity(cache.ped, true, false)
    riding = nil
    LocalPlayer.state:set(STATE_KEY, nil, true)
end

local function updateRider(phase)
    if riding then
        if phase == 'opening' or phase == 'wait' or IsEntityDead(cache.ped) then
            detachFromCar()
        end
    elseif phase == 'closing' or phase == 'travel' then
        local car = carPlayerIsIn(GetEntityCoords(cache.ped))
        if car then attachToCar(car) end
    end
end

-- Attachments to local props aren't networked, so remote riders are hidden
-- and replaced with a local copy placed in this client's car.
local function removeStandIn(serverId)
    local s = standIns[serverId]
    if not s then return end
    if DoesEntityExist(s.ped) then DeleteEntity(s.ped) end
    if NetworkIsPlayerActive(s.player) then NetworkConcealPlayer(s.player, false, false) end
    standIns[serverId] = nil
end

local function addStandIn(serverId, player, data)
    local car = cars[data.car]
    local realPed = GetPlayerPed(player)
    if not car or realPed == 0 or not DoesEntityExist(realPed) then return end

    local ped = ClonePed(realPed, false, false, true)
    if ped == 0 then return end
    SetEntityInvincible(ped, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    SetPedCanRagdoll(ped, false)
    AttachEntityToEntity(ped, car.entity, 0, data.x + 0.0, data.y + 0.0, data.z + 0.0, 0.0, 0.0, data.h + 0.0, false, false, false, true, 2, true)
    NetworkConcealPlayer(player, true, false)
    standIns[serverId] = { ped = ped, player = player, car = data.car }
end

local function clearStandIns()
    for serverId in pairs(standIns) do removeStandIn(serverId) end
end

local nextStandInScan = 0
local function updateStandIns(now)
    if now < nextStandInScan then return end
    nextStandInScan = now + 250

    local seen = {}
    for _, player in ipairs(GetActivePlayers()) do
        if player ~= cache.playerId then
            local serverId = GetPlayerServerId(player)
            local data = Player(serverId).state[STATE_KEY]
            if type(data) == 'table' and cars[data.car] then
                seen[serverId] = true
                local s = standIns[serverId]
                if s and (s.car ~= data.car or not DoesEntityExist(s.ped)) then
                    removeStandIn(serverId)
                    s = nil
                end
                if not s then addStandIn(serverId, player, data) end
            end
        end
    end

    for serverId in pairs(standIns) do
        if not seen[serverId] then removeStandIn(serverId) end
    end
end

local function onPhaseChange(phase)
    for i = 1, 2 do
        local car = cars[i]
        if phase == 'closing' then
            playCarSound(car, 'Leave_Station')
            playCarSound(car, 'DOOR_CLOSE')
        elseif phase == 'travel' then
            startRunningSound(car)
        elseif phase == 'opening' then
            stopRunningSound(car)
            playCarSound(car, 'Arrive_Station')
            playCarSound(car, 'DOOR_OPEN')
        else
            stopRunningSound(car)
        end
    end
end

local function goIdle()
    active = false
    lastPhase = nil
    clearStandIns()
    for i = 1, 2 do stopRunningSound(cars[i]) end
end

local function syncClock()
    local best, bestRtt
    for _ = 1, 5 do
        local sent = GetGameTimer()
        local elapsed = lib.callback.await('RSVX_CableCar:getElapsed', false)
        local received = GetGameTimer()
        if elapsed then
            local rtt = received - sent
            if not bestRtt or rtt < bestRtt then
                bestRtt = rtt
                best = math.floor((sent + received) / 2) - elapsed
            end
        end
        Wait(100)
    end

    if best and (not epoch or math.abs(best - epoch) > 30) then
        epoch = best
    end
end

local function createBlips()
    if not Config.Blips.enabled then return end
    for _, coords in ipairs({ BOTTOM_STATION, TOP_STATION }) do
        local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
        SetBlipSprite(blip, Config.Blips.sprite)
        SetBlipDisplay(blip, 4)
        SetBlipScale(blip, Config.Blips.scale)
        SetBlipColour(blip, Config.Blips.colour)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName('STRING')
        AddTextComponentSubstringPlayerName(Config.Blips.label)
        EndTextCommandSetBlipName(blip)
    end
end

CreateThread(function()
    createBlips()
    spawnCars()

    while not epoch do
        syncClock()
        if not epoch then Wait(2000) end
    end

    CreateThread(function()
        while true do
            Wait(60000)
            if not riding and not carPlayerIsIn(GetEntityCoords(cache.ped)) then
                syncClock()
            end
        end
    end)

    while true do
        if not riding and distanceToLine(GetEntityCoords(cache.ped)) > Config.ActiveDistance then
            if active then goIdle() end
            Wait(1000)
        else
            active = true
            local now = GetGameTimer()
            local leg, phase, progress, opening = getTimetable(now)
            local alongTrack = leg == 0 and progress or 1.0 - progress

            for i = 1, 2 do
                local car = cars[i]
                local position, segment = trackPosition(car.track, alongTrack)
                car.position = position

                -- moving a parked car every frame drops people standing in it through the floor
                if car.progress ~= alongTrack then
                    car.progress = alongTrack
                    SetEntityCoords(car.entity,
                        position.x + Config.CarOffset.x, position.y + Config.CarOffset.y, position.z + Config.CarOffset.z,
                        false, false, false, false)
                end

                if opening ~= car.doorOpening then
                    setDoors(car, opening)
                end

                if segment ~= car.segment then
                    if car.segment and phase == 'travel' then
                        playHookAnim(car, leg, segment)
                    end
                    car.segment = segment
                end
            end

            if phase ~= lastPhase then
                onPhaseChange(phase)
                lastPhase = phase
            end

            updateRider(phase)
            updateStandIns(now)
            Wait(0)
        end
    end
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    if riding then DetachEntity(cache.ped, true, false) end
    LocalPlayer.state:set(STATE_KEY, nil, true)
    clearStandIns()
    for i = 1, 2 do
        local car = cars[i]
        if car then
            stopRunningSound(car)
            for d = 1, 4 do DeleteEntity(car.doors[d]) end
            DeleteEntity(car.entity)
        end
    end
end)
