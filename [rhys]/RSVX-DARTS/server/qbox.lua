Core = {}

local qbx = exports.qbx_core

function Core.GetIdentifier(src)
    local p = qbx:GetPlayer(src)
    return p and p.PlayerData.citizenid
end

function Core.GetName(src)
    local p = qbx:GetPlayer(src)
    local c = p and p.PlayerData.charinfo
    if c and c.firstname then return ('%s %s'):format(c.firstname, c.lastname or '') end
    return GetPlayerName(src) or ('Player ' .. src)
end

function Core.GetMoney(src, account)
    return qbx:GetMoney(src, account) or 0
end

function Core.RemoveMoney(src, account, amount, reason)
    if Core.GetMoney(src, account) < amount then return false end
    return qbx:RemoveMoney(src, account, amount, reason) ~= false
end

function Core.AddMoney(src, account, amount, reason)
    return qbx:AddMoney(src, account, amount, reason) ~= false
end

function Core.Notify(src, msg, kind)
    TriggerClientEvent('ox_lib:notify', src, { title = 'Darts', description = msg, type = kind or 'inform' })
end
