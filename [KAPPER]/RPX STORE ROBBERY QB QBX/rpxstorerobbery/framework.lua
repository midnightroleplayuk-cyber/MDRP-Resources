RPX_Framework = RPX_Framework or {}

local function started(res)
    return GetResourceState(res) == 'started'
end

local function detectInventory()
    if started('ox_inventory') then return 'ox_inventory' end
    if started('qs-inventory') or started('qs_inventory') then return 'qs-inventory' end
    return 'qb'
end

local function qsExport()
    
    return exports['qs-inventory'] or exports['qs_inventory']
end

-- Detect framework
local FW = 'qb'
if started('qbx_core') then
    FW = 'qbx'
elseif started('qb-core') then
    FW = 'qb'
end

RPX_Framework.type = FW


function RPX_Framework.CountCops(jobName)
    jobName = jobName or 'police'

    if FW == 'qbx' then
        
        local ok, count = pcall(function()
            return exports.qbx_core:GetDutyCountJob(jobName)
        end)
        if ok and type(count) == 'number' then return count end
        return 0
    end

    
    local QBCore = exports['qb-core']:GetCoreObject()
    local cops = 0
    for _, src in pairs(QBCore.Functions.GetPlayers()) do
        local P = QBCore.Functions.GetPlayer(src)
        if P and P.PlayerData and P.PlayerData.job and P.PlayerData.job.name == jobName then
            cops += 1
        end
    end
    return cops
end

function RPX_Framework.GetPlayerLabel(src)
    if FW == 'qbx' then
        local ok, data = pcall(function()
            return exports.qbx_core:GetPlayer(src)
        end)
        if ok and data then
            local name = (data.PlayerData and data.PlayerData.charinfo and (data.PlayerData.charinfo.firstname .. ' ' .. data.PlayerData.charinfo.lastname))
                or GetPlayerName(src)
                or ('Player ' .. tostring(src))
            local cid = (data.PlayerData and data.PlayerData.citizenid) or 'n/a'
            return string.format('%s (ID:%s | CID:%s)', name, src, cid)
        end
    end

    local QBCore = exports['qb-core']:GetCoreObject()
    local P = QBCore.Functions.GetPlayer(src)
    local name = P and P.PlayerData and P.PlayerData.charinfo and (P.PlayerData.charinfo.firstname .. ' ' .. P.PlayerData.charinfo.lastname)
        or GetPlayerName(src)
        or ('Player ' .. tostring(src))
    local cid = P and P.PlayerData and P.PlayerData.citizenid or 'n/a'
    return string.format('%s (ID:%s | CID:%s)', name, src, cid)
end

-- =====================
-- Money
-- =====================

function RPX_Framework.AddMoney(src, moneyType, amount, reason)
    moneyType = moneyType or 'cash'
    amount = tonumber(amount) or 0
    if amount <= 0 then return false end

    if FW == 'qbx' then
        local ok, success = pcall(function()
            return exports.qbx_core:AddMoney(src, moneyType, amount, reason)
        end)
        return ok and success == true
    end

    local QBCore = exports['qb-core']:GetCoreObject()
    local P = QBCore.Functions.GetPlayer(src)
    if not P then return false end
    P.Functions.AddMoney(moneyType, amount, reason or 'rpx-store-robbery')
    return true
end

-- =====================
-- Inventory
-- =====================

local function hasOxInv()
    return started('ox_inventory') and exports.ox_inventory ~= nil
end

local function hasQsInv()
    return (started('qs-inventory') or started('qs_inventory')) and ((exports['qs-inventory'] ~= nil) or (exports['qs_inventory'] ~= nil))
end

local function qsExport()
    return exports['qs-inventory'] or exports['qs_inventory']
end

function RPX_Framework.HasItem(src, item, amount)
    amount = tonumber(amount) or 1
    if not item or item == '' then return true end

    if hasOxInv() then
        local count = exports.ox_inventory:Search(src, 'count', item)
        return (count or 0) >= amount
    end

    if hasQsInv() then
        local ok, it = pcall(function()
            return qsExport():GetItemByName(src, item)
        end)
        local count = (ok and it and (it.amount or it.count)) or 0
        return (count or 0) >= amount
    end

    local QBCore = exports['qb-core']:GetCoreObject()
    local P = QBCore.Functions.GetPlayer(src)
    if not P then return false end
    local it = P.Functions.GetItemByName(item)
    return it ~= nil and (it.amount or 0) >= amount
end

function RPX_Framework.AddItem(src, item, amount, metadata)
    amount = tonumber(amount) or 1
    if not item or item == '' or amount < 1 then return false end

    if hasOxInv() then
        return exports.ox_inventory:AddItem(src, item, amount, metadata)
    end

    if hasQsInv() then
        local ok, res = pcall(function()
            -- Quasar: AddItem(source, item, amount, slot, info/metadata)
            return qsExport():AddItem(src, item, amount, nil, metadata)
        end)
        return ok and res ~= false
    end

    local QBCore = exports['qb-core']:GetCoreObject()
    local P = QBCore.Functions.GetPlayer(src)
    if not P then return false end
    return P.Functions.AddItem(item, amount, false, metadata)
end
