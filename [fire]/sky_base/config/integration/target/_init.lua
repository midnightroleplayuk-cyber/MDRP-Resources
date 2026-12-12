if IsDuplicityVersion() then return end

Sky.Target = Sky.Target or {}

local target_resources = {
    ox = "ox_target",
    qb = "qb-target",
    tgiann = "tgiann-target",
    vivum = "vivum-target",
    ["g-interact"] = "g-interact",
    lation_interact = "lation_interact",
}

function Sky.Target.IsEnabled()
    if Sky.Config.target == "custom" then return true end
    local resource = target_resources[Sky.Config.target]
    return resource ~= nil and GetResourceState(resource) == "started"
end

AddEventHandler("onClientResourceStart", function(resource)
    if resource == target_resources[Sky.Config.target] then
        TriggerEvent("sky_base:targetProviderStarted")
    end
end)

AddEventHandler("onClientResourceStop", function(resource)
    if resource == target_resources[Sky.Config.target] then
        TriggerEvent("sky_base:targetProviderStopped")
    end
end)

local function noop() end

Sky.Target.AddLocalEntity     = Sky.Target.AddLocalEntity     or noop
Sky.Target.RemoveLocalEntity  = Sky.Target.RemoveLocalEntity  or noop
Sky.Target.AddSphereZone      = Sky.Target.AddSphereZone      or function() return nil end
Sky.Target.RemoveZone         = Sky.Target.RemoveZone         or noop
Sky.Target.AddGlobalPlayer    = Sky.Target.AddGlobalPlayer    or noop
Sky.Target.RemoveGlobalPlayer = Sky.Target.RemoveGlobalPlayer or noop
Sky.Target.AddGlobalVehicle   = Sky.Target.AddGlobalVehicle   or noop
Sky.Target.RemoveGlobalVehicle = Sky.Target.RemoveGlobalVehicle or noop
Sky.Target.AddModel           = Sky.Target.AddModel           or noop
Sky.Target.RemoveModel        = Sky.Target.RemoveModel        or noop
Sky.Target.AddVehicleModel    = Sky.Target.AddVehicleModel    or noop
Sky.Target.RemoveVehicleModel = Sky.Target.RemoveVehicleModel or noop
Sky.Target.AddGlobalOption    = Sky.Target.AddGlobalOption    or noop
Sky.Target.RemoveGlobalOption = Sky.Target.RemoveGlobalOption or noop
