-- Framework bridge (server).

function Bridge.Notify(src, text, ntype)
    ntype = ntype or 'info'
    if Bridge.Framework() == 'kv' then
        return Bridge.Core().Functions.Notify(src, text, ntype)
    end
    -- QBCore notify types: primary | success | error | police | ambulance
    local map = { info = 'primary', warning = 'primary' }
    TriggerClientEvent('QBCore:Notify', src, text, map[ntype] or ntype, 5000)
end

function Bridge.HasPermission(src, perm)
    return Bridge.Core().Functions.HasPermission(src, perm) and true or false
end

-- Items given to the player: QBCore's qb-inventory shows the little "+ item" popup only when asked to.
function Bridge.ItemBox(src, item, amount)
    if Bridge.Framework() ~= 'qbcore' then return end
    if GetResourceState('qb-inventory') ~= 'started' then return end
    local data = Bridge.Core().Shared and Bridge.Core().Shared.Items and Bridge.Core().Shared.Items[item]
    if data then TriggerClientEvent('qb-inventory:client:ItemBox', src, data, 'add', amount) end
end
