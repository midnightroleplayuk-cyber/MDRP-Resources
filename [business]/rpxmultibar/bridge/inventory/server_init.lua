Inventory = {}

if Config.Inventory == 'ox_inventory' then

    Inventory.HasItem = function(source, item, amount)
        return exports.ox_inventory:GetItemCount(source, item) >= amount
    end

    Inventory.RemoveItem = function(source, item, amount)
        return exports.ox_inventory:RemoveItem(source, item, amount)
    end

    Inventory.AddItem = function(source, item, amount)
        return exports.ox_inventory:AddItem(source, item, amount)
    end

elseif Config.Inventory == 'qb-inventory' then

    Inventory.HasItem = function(source, item, amount)
        local Player = exports['qb-core']:GetCoreObject().Functions.GetPlayer(source)
        local hasItem = Player.Functions.GetItemByName(item)
        return hasItem and hasItem.amount >= amount
    end

    Inventory.RemoveItem = function(source, item, amount)
        local Player = exports['qb-core']:GetCoreObject().Functions.GetPlayer(source)
        return Player.Functions.RemoveItem(item, amount)
    end

    Inventory.AddItem = function(source, item, amount)
        local Player = exports['qb-core']:GetCoreObject().Functions.GetPlayer(source)
        return Player.Functions.AddItem(item, amount)
    end

elseif Config.Inventory == 'qs-inventory' then

    Inventory.HasItem = function(source, item, amount)
        return exports['qs-inventory']:GetItemTotalAmount(source, item) >= amount
    end

    Inventory.RemoveItem = function(source, item, amount)
        return exports['qs-inventory']:RemoveItem(source, item, amount)
    end

    Inventory.AddItem = function(source, item, amount)
        return exports['qs-inventory']:AddItem(source, item, amount)
    end
end
