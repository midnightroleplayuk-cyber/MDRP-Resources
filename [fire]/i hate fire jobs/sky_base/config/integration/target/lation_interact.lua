---@diagnostic disable: duplicate-set-field
if IsDuplicityVersion() then return end
if Sky.Config.target ~= "lation_interact" then return end

-- Lation exposes the Ox-compatible API directly on lation_interact.
-- Keep Sky/Ox option names, callback arguments and removal semantics intact.

function Sky.Target.AddLocalEntity(entity, options)
    exports["lation_interact"]:addLocalEntity(entity, options)
end

function Sky.Target.RemoveLocalEntity(entity, optionNames)
    exports["lation_interact"]:removeLocalEntity(entity, optionNames)
end

function Sky.Target.AddSphereZone(params)
    return exports["lation_interact"]:addSphereZone({
        coords = params.coords,
        radius = params.radius,
        debug = params.debug == true,
        drawSprite = params.drawSprite == true,
        options = params.options,
    })
end

function Sky.Target.RemoveZone(handle)
    exports["lation_interact"]:removeZone(handle)
end

function Sky.Target.AddGlobalPlayer(options)
    exports["lation_interact"]:addGlobalPlayer(options)
end

function Sky.Target.RemoveGlobalPlayer(optionNames)
    exports["lation_interact"]:removeGlobalPlayer(optionNames)
end

function Sky.Target.AddGlobalVehicle(options)
    exports["lation_interact"]:addGlobalVehicle(options)
end

function Sky.Target.RemoveGlobalVehicle(optionNames)
    exports["lation_interact"]:removeGlobalVehicle(optionNames)
end

function Sky.Target.AddModel(models, options)
    exports["lation_interact"]:addModel(models, options)
end

function Sky.Target.RemoveModel(models, optionNames)
    exports["lation_interact"]:removeModel(models, optionNames)
end

Sky.Target.AddVehicleModel = Sky.Target.AddModel
Sky.Target.RemoveVehicleModel = Sky.Target.RemoveModel

function Sky.Target.AddGlobalOption(options)
    exports["lation_interact"]:addGlobalOption(options)
end

function Sky.Target.RemoveGlobalOption(optionNames)
    exports["lation_interact"]:removeGlobalOption(optionNames)
end
