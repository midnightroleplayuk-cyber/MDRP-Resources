local Bridge = {}

local function started(name)
    return GetResourceState(name) == 'started'
end

function Bridge.detectInventory()
    if Config.Inventory ~= 'auto' then return Config.Inventory end
    if started('ox_inventory') then return 'ox' end
    if started('qs-inventory') or started('qs_inventory') then return 'qs' end
    return 'qb'
end

function Bridge.detectTarget()
    if Config.Target ~= 'auto' then return Config.Target end
    if started('ox_target') then return 'ox' end
    if started('qb-target') then return 'qb' end
    return 'ox' 
end

return Bridge
