Inventory = {}

if Config.Inventory == 'ox_inventory' then

    Inventory.OpenStorage = function(stashId, label, slots, maxWeight)
        exports.ox_inventory:openInventory('stash', stashId)
    end

    Inventory.GetItemCount = function(itemName)
        local item = exports.ox_inventory:Search('count', itemName)
        return item or 0
    end

elseif Config.Inventory == 'qb-inventory' then

    Inventory.OpenStorage = function(stashId)
        TriggerServerEvent('rpxmultibar:openQbStash', stashId)
    end

    Inventory.GetItemCount = function(itemName)
        local item = exports['qb-inventory']:GetItemByName(itemName)
        return item and item.amount or 0
    end

elseif Config.Inventory == 'qs-inventory' then

    Inventory.OpenStorage = function(stashId)
        TriggerServerEvent('rpxmultibar:requestQsStash', stashId)
    end

    RegisterNetEvent('rpxmultibar:openQsStash', function(stashId, slots, maxWeight)
        exports['qs-inventory']:RegisterStash(stashId, slots or 50, maxWeight or 100000)
        TriggerServerEvent('inventory:server:OpenInventory', 'stash', stashId, {
            maxweight = maxWeight or 100000,
            slots = slots or 50
        })
        TriggerEvent('inventory:client:SetCurrentStash', stashId)
    end)

    Inventory.GetItemCount = function(itemName)
        local inv = exports['qs-inventory']:getUserInventory()
        for _, item in pairs(inv or {}) do
            if item.name == itemName then return item.amount or 0 end
        end
        return 0
    end
else
    error(('rpxmultibar: unknown Config.Inventory "%s"'):format(Config.Inventory))
end
