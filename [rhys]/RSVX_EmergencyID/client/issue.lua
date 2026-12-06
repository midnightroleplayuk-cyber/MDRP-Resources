local busy = false
local cropPromise

RegisterNUICallback('cropped', function(data, cb)
    cb(1)
    if cropPromise then cropPromise:resolve(data and data.image or false) end
end)

local function takePhoto()
    if GetResourceState('screenshot-basic') ~= 'started' then return nil end

    local shot = promise.new()
    exports['screenshot-basic']:requestScreenshot({ encoding = 'jpg', quality = 0.95 }, function(data) shot:resolve(data) end)
    local raw = Citizen.Await(shot)
    if type(raw) ~= 'string' then return nil end

    cropPromise = promise.new()
    local cfg = Config.IssuePhoto
    SendNUIMessage({ action = 'crop', image = raw, w = cfg.width, h = cfg.height, q = cfg.quality })
    SetTimeout(5000, function() if cropPromise then cropPromise:resolve(false) end end)
    local cropped = Citizen.Await(cropPromise)
    cropPromise = nil
    return cropped or nil
end

local function photoSession(ped)
    local me = cache.ped
    ClearPedTasks(ped)
    TaskTurnPedToFaceEntity(ped, me, 1000)
    TaskTurnPedToFaceEntity(me, ped, 1000)
    Wait(1100)
    ClearPedTasks(me)
    FreezeEntityPosition(me, true)
    TaskStartScenarioInPlace(ped, Config.IssuePhoto.scenario, 0, true)

    local head = GetPedBoneCoords(me, 31086, 0.0, 0.0, 0.0)
    local camPos = head + GetEntityForwardVector(me) * 1.1
    local cam = CreateCamWithParams('DEFAULT_SCRIPTED_CAMERA', camPos.x, camPos.y, camPos.z + 0.02, 0.0, 0.0, 0.0, 40.0, false, 2)
    PointCamAtCoord(cam, head.x, head.y, head.z - 0.08)
    SetCamActive(cam, true)
    RenderScriptCams(true, true, 600, true, true)

    local hideHud = true
    CreateThread(function()
        while hideHud do
            HideHudAndRadarThisFrame()
            Wait(0)
        end
    end)

    Wait(800)
    for i = 3, 1, -1 do
        SendNUIMessage({ action = 'countdown', text = tostring(i) })
        Wait(800)
    end
    SendNUIMessage({ action = 'countdown' })
    Wait(50)

    local photo = takePhoto()
    PlaySoundFrontend(-1, 'Camera_Shoot', 'Phone_Soundset_Franklin', true)
    SendNUIMessage({ action = 'flash' })
    Wait(700)

    RenderScriptCams(false, true, 600, true, true)
    DestroyCam(cam, false)
    hideHud = false
    FreezeEntityPosition(me, false)
    return photo
end

local function startIssue(index, ped)
    if busy then return end
    busy = true

    local ok, reason = lib.callback.await('RSVX_EmergencyID:issue:start', false, index)
    if not ok and reason == 'needCollar' then
        local input = lib.inputDialog('Warrant card issue', {
            { type = 'number', label = 'Collar number', description = 'This is printed on your warrant card and cannot be changed by you later.', required = true, min = 1, max = 999999 },
        })
        if input then
            ok, reason = lib.callback.await('RSVX_EmergencyID:issue:start', false, index, input[1])
        else
            ok, reason = false, nil
        end
    end

    if not ok then
        if reason and reason ~= 'needCollar' then
            lib.notify({ title = 'Identification', description = reason, type = 'error' })
        end
        busy = false
        return
    end

    local photo = photoSession(ped)
    TriggerLatentServerEvent('RSVX_EmergencyID:server:issuePhoto', 50000, photo)
    busy = false
end

for index, desk in ipairs(Config.IssueDesks) do
    local ped
    lib.points.new({
        coords = desk.coords.xyz,
        distance = 40.0,
        onEnter = function()
            local ok, model = pcall(lib.requestModel, desk.model, 5000)
            if not ok then return end
            ped = CreatePed(4, model, desk.coords.x, desk.coords.y, desk.coords.z - 1.0, desk.coords.w, false, true)
            SetModelAsNoLongerNeeded(model)
            FreezeEntityPosition(ped, true)
            SetEntityInvincible(ped, true)
            SetBlockingOfNonTemporaryEvents(ped, true)
            TaskStartScenarioInPlace(ped, Config.IssuePhoto.scenario, 0, true)
            exports.ox_target:addLocalEntity(ped, {
                {
                    name = 'rsvx_emergencyid_issue',
                    label = desk.label,
                    icon = 'fa-solid fa-camera',
                    distance = 2.5,
                    onSelect = function() startIssue(index, ped) end,
                },
            })
        end,
        onExit = function()
            if ped and DoesEntityExist(ped) then
                exports.ox_target:removeLocalEntity(ped, 'rsvx_emergencyid_issue')
                DeletePed(ped)
            end
            ped = nil
        end,
    })
end

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    RenderScriptCams(false, false, 0, true, true)
    FreezeEntityPosition(cache.ped, false)
end)
