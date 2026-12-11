Bridge = Bridge or {}

local customHandler

exports('RegisterDispatchHandler', function(fn)
    customHandler = fn
end)

local senders = {}

local VINEWOOD = 'vinewood-dispatch'
local priorities = { panic = 1, shots = 1, alert = 2, update = 2 }

senders[VINEWOOD] = function(data)
    if GetResourceState(VINEWOOD) ~= 'started' then
        print(('[%s] %s is not started, robbery alert not sent'):format(RESOURCE, VINEWOOD))
        return
    end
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
end

senders.builtin = function(data)
    for _, src in ipairs(Bridge.policePlayers()) do
        TriggerClientEvent('rsvx_sr:policeAlert', src, data)
    end
end

senders['ps-dispatch'] = function(data)
    TriggerEvent('ps-dispatch:server:notify', {
        message = data.title,
        codeName = 'storerobbery',
        code = Config.Dispatch.code,
        icon = 'fas fa-store',
        priority = 2,
        coords = data.coords,
        street = data.label,
        jobs = Config.Police.jobs,
        information = data.message,
        alert = {
            radius = 0,
            sprite = Config.Dispatch.blip.sprite,
            color = Config.Dispatch.blip.colour,
            scale = Config.Dispatch.blip.scale,
            length = 2,
            flash = true,
        },
    })
end

senders.cd_dispatch = function(data)
    TriggerEvent('cd_dispatch:AddNotification', {
        job_table = Config.Police.jobs,
        coords = data.coords,
        title = ('%s - %s'):format(Config.Dispatch.code, data.title),
        message = data.message,
        flash = 0,
        unique_id = data.id,
        sound = 1,
        blip = {
            sprite = Config.Dispatch.blip.sprite,
            scale = Config.Dispatch.blip.scale,
            colour = Config.Dispatch.blip.colour,
            flashes = true,
            text = data.title,
            time = Config.Dispatch.blip.time / 60,
            radius = 0,
        },
    })
end

senders.event = function() end
senders.none = function() end

function Bridge.dispatch(data)
    data.timestamp = data.timestamp or os.time()
    data.code = Config.Dispatch.code
    TriggerEvent('rsvx_shoprobbery:dispatch', data)
    if customHandler then
        local ok, err = pcall(customHandler, data)
        if not ok then print(('[%s] custom dispatch handler error: %s'):format(RESOURCE, err)) end
        return
    end
    local send = senders[Config.Dispatch.system] or senders.builtin
    local ok, id = pcall(send, data)
    if not ok then print(('[%s] dispatch error: %s'):format(RESOURCE, id)) return nil end
    return id
end
