-- shared/framework.lua
local Framework = {}

local function started(name)
    return GetResourceState(name) == 'started'
end

Framework.name = (started('qbx_core') and 'qbox') or (started('qb-core') and 'qb') or 'unknown'

-- =========================================================
-- QB IMPLEMENTATION
-- =========================================================
local function QB()
    local QBCore = exports['qb-core']:GetCoreObject()

    return {
        GetPlayers = function()
            return QBCore.Functions.GetPlayers()
        end,

        GetPlayer = function(src)
            return QBCore.Functions.GetPlayer(src)
        end,

        GetJobName = function(Player)
            return Player and Player.PlayerData and Player.PlayerData.job and Player.PlayerData.job.name or nil
        end,

        IsOnDuty = function(Player)
            return Player and Player.PlayerData and Player.PlayerData.job and Player.PlayerData.job.onduty or false
        end,

        AddMoney = function(Player, moneyType, amount, reason)
            if not Player then return false end
            Player.Functions.AddMoney(moneyType, amount, reason)
            return true
        end,

        RemoveMoney = function(Player, moneyType, amount, reason)
            if not Player then return false end
            return Player.Functions.RemoveMoney(moneyType, amount, reason) == true
        end,

        GetMeta = function(Player, key, default)
            if not Player then return default end
            local md = Player.PlayerData and Player.PlayerData.metadata or {}
            local v = md[key]
            if v == nil then return default end
            return v
        end,

        SetMeta = function(Player, key, value)
            if not Player then return false end
            Player.Functions.SetMetaData(key, value)
            return true
        end
    }
end

-- =========================================================
-- QBOX IMPLEMENTATION 
-- =========================================================
local function QBOX()
    local qbx = exports.qbx_core

    local function qbPlayersMap()
        local ok, res = pcall(function()
            return qbx:GetQBPlayers()
        end)
        if ok and type(res) == 'table' then
            return res
        end
        return {}
    end

    local function getIdentifierFromPlayer(P)
        local pd = P and (P.PlayerData or P.playerData or P.data)
        if pd and pd.citizenid then return pd.citizenid end
        if P and P.citizenid then return P.citizenid end
        return nil
    end

    local function getPlayerBySource(src)
        local ok, P = pcall(function()
            return qbx:GetPlayer(src)
        end)
        if ok then return P end
        return nil
    end

    local function getIdentifierBySource(src)
        local P = getPlayerBySource(src)
        return getIdentifierFromPlayer(P)
    end

    local function addMoneyExport(identifierOrSource, moneyType, amount, reason)
        local ok, res = pcall(function()
            return qbx:AddMoney(identifierOrSource, moneyType, amount, reason)
        end)
        if not ok then return false end
        
        return (res == nil) or (res == true)
    end

    local function removeMoneyExport(identifierOrSource, moneyType, amount, reason)
        local ok, res = pcall(function()
            return qbx:RemoveMoney(identifierOrSource, moneyType, amount, reason)
        end)
        if not ok then return false end
        return (res == true) or (res == nil)
    end

    return {
        
        GetPlayers = function()
            local players = {}
            local map = qbPlayersMap()
            for src, _ in pairs(map) do
                players[#players + 1] = tonumber(src)
            end

            
            if #players == 0 then
                for _, id in ipairs(GetPlayers()) do
                    players[#players + 1] = tonumber(id)
                end
            end

            return players
        end,

        GetPlayer = function(src)
            return getPlayerBySource(src)
        end,

        GetJobName = function(Player)
            local pd = Player and (Player.PlayerData or Player.playerData or Player.data)
            local job = pd and pd.job
            return job and job.name or nil
        end,

        IsOnDuty = function(Player)
            local pd = Player and (Player.PlayerData or Player.playerData or Player.data)
            local job = pd and pd.job
            return job and job.onduty or false
        end,

        AddMoney = function(Player, moneyType, amount, reason)
            if not Player then return false end

            
            if Player.Functions and Player.Functions.AddMoney then
                Player.Functions.AddMoney(moneyType, amount, reason)
                return true
            end

            
            local src = Player.source or Player.src
            if src and addMoneyExport(src, moneyType, amount, reason) then return true end

            local cid = getIdentifierFromPlayer(Player) or (src and getIdentifierBySource(src))
            if cid and addMoneyExport(cid, moneyType, amount, reason) then return true end

            return false
        end,

        RemoveMoney = function(Player, moneyType, amount, reason)
            if not Player then return false end

            if Player.Functions and Player.Functions.RemoveMoney then
                return Player.Functions.RemoveMoney(moneyType, amount, reason) == true
            end

            local src = Player.source or Player.src
            if src and removeMoneyExport(src, moneyType, amount, reason) then return true end

            local cid = getIdentifierFromPlayer(Player) or (src and getIdentifierBySource(src))
            if cid and removeMoneyExport(cid, moneyType, amount, reason) then return true end

            return false
        end,

        GetMeta = function(Player, key, default)
            if not Player then return default end
            local pd = Player and (Player.PlayerData or Player.playerData or Player.data)
            local md = pd and pd.metadata or {}
            local v = md[key]
            if v == nil then return default end
            return v
        end,

        SetMeta = function(Player, key, value)
            if not Player then return false end

            
            local src = Player.source or Player.src
            local cid = getIdentifierFromPlayer(Player) or (src and getIdentifierBySource(src))

            local identifier = src or cid
            if not identifier then return false end

            local ok, res = pcall(function()
                return qbx:SetMetadata(identifier, key, value)
            end)
            if not ok then return false end
            return (res == nil) or (res == true)
        end
    }
end

Framework.impl = (Framework.name == 'qbox' and QBOX()) or (Framework.name == 'qb' and QB()) or QB()

return Framework
