Bridge = Bridge or {}

local ox = exports.ox_inventory

function Bridge.itemExists(name)
    return type(name) == 'string' and ox:Items(name) ~= nil
end

function Bridge.itemList()
    local list = {}
    for name, item in pairs(ox:Items()) do
        list[#list + 1] = { name = name, label = item.label }
    end
    table.sort(list, function(a, b) return a.name < b.name end)
    return list
end

function Bridge.canCarry(src, item, count)
    return ox:CanCarryItem(src, item, count)
end

function Bridge.addItem(src, item, count, metadata)
    if not Bridge.canCarry(src, item, count) then return false end
    local ok = ox:AddItem(src, item, count, metadata)
    return ok and true or false
end

function Bridge.currentWeapon(src)
    local ok, weapon = pcall(function() return ox:GetCurrentWeapon(src) end)
    if ok and weapon and weapon.name then return weapon.name end
    return nil
end
