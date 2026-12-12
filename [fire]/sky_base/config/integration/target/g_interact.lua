---@diagnostic disable: duplicate-set-field
if IsDuplicityVersion() then return end
if Sky.Config.target ~= "g-interact" then return end

Sky.Target = Sky.Target or {}

function Sky.Target.AddLocalEntity(entity, options)
    exports["g-interact"]:addLocalEntity(entity, options)
end

function Sky.Target.RemoveLocalEntity(entity, optionNames)
    exports["g-interact"]:removeLocalEntity(entity, optionNames)
end

function Sky.Target.AddSphereZone(params)
    return exports["g-interact"]:addSphereZone({
        coords = params.coords,
        radius = params.radius,
        debug = params.debug == true,
        drawSprite = params.drawSprite == true,
        options = params.options,
    })
end

function Sky.Target.RemoveZone(handle)
    exports["g-interact"]:removeZone(handle)
end

function Sky.Target.AddGlobalPlayer(options)
    exports["g-interact"]:addGlobalPlayer(options)
end

function Sky.Target.RemoveGlobalPlayer(optionNames)
    exports["g-interact"]:removeGlobalPlayer(optionNames)
end

function Sky.Target.AddGlobalVehicle(options)
    exports["g-interact"]:addGlobalVehicle(options)
end

function Sky.Target.RemoveGlobalVehicle(optionNames)
    exports["g-interact"]:removeGlobalVehicle(optionNames)
end

function Sky.Target.AddModel(models, options)
    exports["g-interact"]:addModel(models, options)
end

function Sky.Target.RemoveModel(models, option_names)
    exports["g-interact"]:removeModel(models, option_names)
end

Sky.Target.AddVehicleModel = Sky.Target.AddModel
Sky.Target.RemoveVehicleModel = Sky.Target.RemoveModel

function Sky.Target.AddGlobalOption(options)
    exports["g-interact"]:addGlobalOption(options)
end

function Sky.Target.RemoveGlobalOption(optionNames)
    exports["g-interact"]:removeGlobalOption(optionNames)
end
