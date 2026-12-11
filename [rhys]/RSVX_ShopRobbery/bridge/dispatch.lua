Bridge = Bridge or {}

local VINEWOOD = 'vinewood-dispatch'
local priorities = { panic = 1, shots = 1, alert = 2, update = 2 }

function Bridge.dispatch(data)
    if GetResourceState(VINEWOOD) ~= 'started' then
        print(('[%s] %s is not started, robbery alert not sent'):format(RESOURCE, VINEWOOD))
        return nil
    end
    local ok, id = pcall(function()
        if data.type == 'update' and data.alertId then
            exports[VINEWOOD]:AddNote(data.alertId, data.message, Config.Branding.subtitle)
            return data.alertId
        end
        local b = Config.Dispatch.blip
        return exports[VINEWOOD]:CreateAlert({
            title = data.title,
            description = data.message,
            code = Config.Dispatch.code,
            priority = priorities[data.type] or 2,
            services = Config.Dispatch.services,
            coords = data.coords,
            blip = { sprite = b.sprite, colour = b.colour, scale = b.scale },
        })
    end)
    if not ok then
        print(('[%s] vinewood-dispatch error: %s'):format(RESOURCE, id))
        return nil
    end
    return id
end
