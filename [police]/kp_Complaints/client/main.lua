local isOpen = false
local currentJob
local targetZoneIds = {}
local openTablet
local notify
local targetConfiguration = {
    zones = {},
    jobs = {},
}

local function getFramework()
    if Config.Framework ~= 'auto' then
        return Config.Framework
    end

    if GetResourceState('qbx_core') == 'started' then
        return 'qbox'
    end

    if GetResourceState('qb-core') == 'started' then
        return 'qb'
    end

    if GetResourceState('es_extended') == 'started' then
        return 'esx'
    end
end

local function readLocalJob()
    local stateJob = LocalPlayer.state.job
    if stateJob then
        return stateJob
    end

    local framework = getFramework()
    if framework == 'qb' then
        local core = exports['qb-core']:GetCoreObject()
        local playerData = core.Functions.GetPlayerData()
        return playerData and playerData.job
    elseif framework == 'esx' then
        local esx = exports.es_extended:getSharedObject()
        local playerData = esx.GetPlayerData()
        return playerData and playerData.job
    end
end

local function hasDepartmentJob(departmentId)
    local jobs = targetConfiguration.jobs[departmentId]
    if type(jobs) ~= 'table' or not next(jobs) then
        return false
    end

    if not currentJob or type(currentJob.name) ~= 'string' then
        return false
    end

    local ranges = jobs[currentJob.name]
    if type(ranges) ~= 'table' or #ranges == 0 then
        return false
    end

    local grade = currentJob.grade
    if type(grade) == 'table' then
        grade = grade.level or grade.grade
    end
    grade = tonumber(grade)
    if not grade then
        return false
    end

    local minimumGrade
    local withinConfiguredRange = false
    for _, range in ipairs(ranges) do
        local minimum = tonumber(range.min)
        local maximum = tonumber(range.max)
        if minimum and maximum then
            minimumGrade = not minimumGrade and minimum or math.min(minimumGrade, minimum)
            if grade >= minimum and grade <= maximum then
                withinConfiguredRange = true
            end
        end
    end
    if not withinConfiguredRange then
        return false
    end

    if getFramework() == 'qbox' then
        return exports.qbx_core:HasGroup({ [currentJob.name] = minimumGrade })
    end
    return true
end

local function removeTargetZones()
    for _, zoneId in ipairs(targetZoneIds) do
        exports.ox_target:removeZone(zoneId)
    end
    targetZoneIds = {}
end

local function registerTargetZones()
    removeTargetZones()

    for departmentId, department in pairs(Config.Departments) do
        for index, coordinate in ipairs(targetConfiguration.zones[departmentId] or {}) do
            local targetDepartment = departmentId
            local targetConfig = department
            local coords = type(coordinate) == 'vector3'
                and coordinate
                or vec3(tonumber(coordinate.x), tonumber(coordinate.y), tonumber(coordinate.z))
            targetZoneIds[#targetZoneIds + 1] = exports.ox_target:addBoxZone({
                name = ('kp_complaints_zone_%s_%s'):format(targetDepartment, index),
                coords = coords,
                size = vec3(0.8, 0.8, 1.8),
                rotation = 0,
                debug = false,
                options = {
                    {
                        name = ('kp_complaints_%s_%s'):format(targetDepartment, index),
                        label = ('Open %s'):format(targetConfig.label),
                        icon = ('fa-solid fa-%s'):format(targetConfig.icon or 'file-lines'),
                        distance = Config.Target.distance,
                        canInteract = function()
                            return targetConfig.publicSubmissions ~= false or hasDepartmentJob(targetDepartment)
                        end,
                        onSelect = function()
                            openTablet(targetDepartment)
                        end,
                    },
                },
            })
        end
    end
end

local function applyTargetConfiguration(configuration)
    if type(configuration) ~= 'table'
        or type(configuration.zones) ~= 'table'
        or type(configuration.jobs) ~= 'table' then
        notify('Could not load department desk settings.', 'error')
        return false
    end

    targetConfiguration = configuration
    registerTargetZones()
    return true
end

local function updateLocalJob(job)
    currentJob = job or readLocalJob()
    registerTargetZones()
end

notify = function(description, type)
    lib.notify({
        title = 'Complaints',
        description = description,
        type = type or 'inform',
    })
end

openTablet = function(preferredDepartment)
    if isOpen then
        return
    end

    if type(preferredDepartment) ~= 'string' then
        notify('Use a configured department desk to open this form.', 'error')
        return
    end

    local bootstrap = lib.callback.await('kp_complaints:getBootstrap', false, preferredDepartment)
    if not bootstrap then
        notify('Could not load the complaints service.', 'error')
        return
    end

    if bootstrap.ok == false then
        notify(bootstrap.error or 'You are not authorised to use this department desk.', 'error')
        return
    end

    if #bootstrap.departments == 0 then
        notify('Your current job is not authorised for a complaints department.', 'error')
        return
    end

    isOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({
        action = 'open',
        bootstrap = bootstrap,
        preferredDepartment = preferredDepartment,
    })
end

RegisterNUICallback('close', function(_, callback)
    isOpen = false
    SetNuiFocus(false, false)
    callback({ ok = true })
end)

RegisterNUICallback('list', function(data, callback)
    local result = lib.callback.await('kp_complaints:list', false, data.department)
    callback(result or { ok = false, error = 'Could not load complaints.' })
end)

RegisterNUICallback('getComplaintDetail', function(data, callback)
    local result = lib.callback.await('kp_complaints:getComplaintDetail', false, data.department, data.complaintId)
    callback(result or { ok = false, error = 'Could not load this complaint.' })
end)

RegisterNUICallback('updateWorkflow', function(data, callback)
    local result = lib.callback.await(
        'kp_complaints:updateWorkflow',
        false,
        data.department,
        data.complaintId,
        data.status,
        data.assignee
    )
    callback(result or { ok = false, error = 'Could not update this complaint.' })
end)

RegisterNUICallback('deleteComplaint', function(data, callback)
    local result = lib.callback.await(
        'kp_complaints:deleteComplaint',
        false,
        data.department,
        data.complaintId
    )
    callback(result or { ok = false, error = 'Could not delete this complaint.' })
end)

RegisterNUICallback('addInternalNote', function(data, callback)
    local result = lib.callback.await(
        'kp_complaints:addInternalNote',
        false,
        data.department,
        data.complaintId,
        data.note
    )
    callback(result or { ok = false, error = 'Could not save this internal note.' })
end)

RegisterNUICallback('submit', function(data, callback)
    local result = lib.callback.await('kp_complaints:submit', false, data.department, data.values)
    callback(result or { ok = false, error = 'Could not submit the complaint.' })
end)

CreateThread(function()
    local configuration = lib.callback.await('kp_complaints:getTargetConfig', false)
    if configuration then
        applyTargetConfiguration(configuration)
    end

    for departmentId in pairs(Config.Departments) do
        local coordinates = targetConfiguration.zones[departmentId] or {}
        if #coordinates == 0 then
            print(('[kp_complaints] No ox_target coordinates configured for %s. Add them in Config.Target.zones.'):format(departmentId))
        end
    end

    for attempt = 1, 10 do
        updateLocalJob()
        if currentJob or getFramework() == 'qbox' then
            break
        end
        Wait(500)
    end
end)

AddEventHandler('QBCore:Client:OnJobUpdate', updateLocalJob)
AddEventHandler('esx:setJob', updateLocalJob)
AddEventHandler('QBCore:Client:OnPlayerLoaded', function()
    updateLocalJob()
end)
AddEventHandler('esx:playerLoaded', function(playerData)
    updateLocalJob(playerData and playerData.job)
end)
AddEventHandler('QBCore:Client:OnPlayerUnload', function()
    currentJob = nil
    registerTargetZones()
end)

AddStateBagChangeHandler('job', nil, function(bagName, _, job)
    local localPlayerBag = ('player:%s'):format(GetPlayerServerId(PlayerId()))
    if bagName == localPlayerBag then
        updateLocalJob(job)
    end
end)

AddEventHandler('onResourceStop', function(resourceName)
    if resourceName == GetCurrentResourceName() then
        removeTargetZones()
        if isOpen then
            SetNuiFocus(false, false)
        end
    end
end)
