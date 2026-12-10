local function requestSync()
    CreateThread(function()
        -- The character can take a moment to exist on the server after the load event.
        for _ = 1, 10 do
            if Framework.isLoaded() then
                local result = Utils.request('garages:sync')
                if result.ok then return end
            end
            Wait(2500)
        end
    end)
end

-- Character loaded / job or gang changed: ask the server which garages we can use now.
RegisterNetEvent('QBCore:Client:OnPlayerLoaded', requestSync)
RegisterNetEvent('QBCore:Client:OnJobUpdate', requestSync)
RegisterNetEvent('QBCore:Client:OnGangUpdate', requestSync)
RegisterNetEvent('esx:playerLoaded', requestSync)
RegisterNetEvent('esx:setJob', requestSync)

local function unload()
    GarageUI.close()
    Interaction.garages = {}
    Interaction.cleanup()
end

RegisterNetEvent('QBCore:Client:OnPlayerUnload', unload)
RegisterNetEvent('qbx_core:client:playerLoggedOut', unload)
RegisterNetEvent('esx:onPlayerLogout', unload)

RegisterNetEvent(EVT .. ':notify', function(message, kind)
    Framework.notify(message, kind)
end)

RegisterNetEvent(EVT .. ':admin', function()
    GarageUI.openAdmin()
end)

RegisterNetEvent(EVT .. ':impoundForm', function()
    GarageUI.openImpoundForm()
end)

AddEventHandler('onClientResourceStart', function(resource)
    if resource ~= RES then return end
    requestSync()
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= RES then return end
    Spawning.endPreview()
    if GarageUI.isOpen then SetNuiFocus(false, false) end
    Interaction.cleanup()
end)

-- Other resources can open a garage or store the current vehicle directly.
exports('OpenGarage', function(id)
    local g = Interaction.garages[id]
    if g then GarageUI.open(g) end
    return g ~= nil
end)

exports('StoreVehicle', function(id)
    local g = Interaction.garages[id]
    if g then GarageUI.storeVehicle(g) end
    return g ~= nil
end)

exports('IsOpen', function()
    return GarageUI.isOpen
end)
