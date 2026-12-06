local shownFrom
local presenting = false

local putAway = lib.addKeybind({
    name = 'rsvx_emergencyid_putaway',
    description = 'Put identification away',
    defaultKey = Config.Presentation.putAwayKey,
    disabled = true,
    onPressed = function()
        if presenting then TriggerServerEvent('RSVX_EmergencyID:server:cancel') end
    end,
})

local function hideCard()
    SendNUIMessage({ action = 'hide' })
    if shownFrom then Photo.release(shownFrom) end
    shownFrom = nil
end

RegisterNetEvent('RSVX_EmergencyID:client:show', function(presenter, payload, isSelf, remaining, name)
    if GetInvokingResource() then return end
    if presenting and not isSelf then
        lib.notify({ title = 'Identification', description = name .. ' is presenting their credentials.', type = 'inform' })
        return
    end
    if shownFrom and shownFrom ~= presenter then Photo.release(shownFrom) end
    shownFrom = presenter

    if isSelf then
        presenting = true
        putAway:disable(false)
        CreateThread(function() Anim.start(payload.dept) end)
    end

    SendNUIMessage({
        action = 'show',
        id = presenter,
        self = isSelf,
        duration = remaining,
        presenter = name,
        key = Config.Presentation.putAwayKey,
        scale = Config.Presentation.uiScale,
        card = payload,
    })

    if not payload.photo then
        CreateThread(function()
            local url = Photo.capture(presenter)
            if url and shownFrom == presenter then
                SendNUIMessage({ action = 'photo', id = presenter, url = url })
            end
        end)
    end
end)

RegisterNetEvent('RSVX_EmergencyID:client:update', function(presenter, payload)
    if GetInvokingResource() or shownFrom ~= presenter then return end
    SendNUIMessage({ action = 'update', id = presenter, card = payload })
end)

RegisterNetEvent('RSVX_EmergencyID:client:hide', function(presenter)
    if GetInvokingResource() then return end
    if presenter == cache.serverId and presenting then
        presenting = false
        putAway:disable(true)
        Anim.stop()
    end
    if shownFrom == presenter then hideCard() end
end)

RegisterNetEvent('RSVX_EmergencyID:client:inspect', function(text)
    if GetInvokingResource() then return end
    lib.alertDialog({ header = 'Identification record', content = text, centered = true, size = 'lg' })
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    Anim.clear()
    Photo.releaseAll()
end)

AddEventHandler('ox_lib:cache:ped', function()
    if presenting then TriggerServerEvent('RSVX_EmergencyID:server:cancel') end
end)
