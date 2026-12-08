Target = {}

if Config.Target == 'ox_target' then

    Target.AddBoxZone = function(name, coords, size, opts, targetOptions)
        return exports.ox_target:addBoxZone({
            coords = coords,
            size = size or vec3(1.5, 1.5, 2.0),
            rotation = opts and opts.heading or 0.0,
            debug = Config.Debug,
            options = targetOptions
        })
    end

    Target.RemoveZone = function(id)
        exports.ox_target:removeZone(id)
    end

    Target.AddEntityZone = function(entity, targetOptions)
        exports.ox_target:addLocalEntity(entity, targetOptions)
    end

elseif Config.Target == 'qb-target' then

    Target.AddBoxZone = function(name, coords, size, opts, targetOptions)
        local qbOptions = {}
        for i, opt in ipairs(targetOptions) do
            qbOptions[i] = {
                icon = opt.icon,
                label = opt.label,
                action = opt.onSelect,
                canInteract = opt.canInteract
            }
        end
        exports['qb-target']:AddBoxZone(name, coords, size.x or 1.5, size.y or 1.5, {
            name = name,
            heading = opts and opts.heading or 0.0,
            debugPoly = Config.Debug,
            minZ = coords.z - 1.0,
            maxZ = coords.z + 1.0
        }, { options = qbOptions, distance = 2.5 })
        return name
    end

    Target.RemoveZone = function(id)
        exports['qb-target']:RemoveZone(id)
    end

    Target.AddEntityZone = function(entity, targetOptions)
        local qbOptions = {}
        for i, opt in ipairs(targetOptions) do
            qbOptions[i] = {
                icon = opt.icon,
                label = opt.label,
                action = opt.onSelect,
                canInteract = opt.canInteract
            }
        end
        exports['qb-target']:AddTargetEntity(entity, { options = qbOptions, distance = 2.5 })
    end
else
    error(('rpxmultibar: unknown Config.Target "%s"'):format(Config.Target))
end
