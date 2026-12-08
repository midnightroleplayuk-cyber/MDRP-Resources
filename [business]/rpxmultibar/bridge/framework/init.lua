Framework = {}

Framework.Notify = function(msg, type)
    lib.notify({ description = msg, type = type or 'inform' })
end

if Config.Framework == 'qb' then
    local QBCore = exports['qb-core']:GetCoreObject()

    Framework.GetPlayerData = function()
        return QBCore.Functions.GetPlayerData()
    end

    Framework.GetJob = function()
        local pd = QBCore.Functions.GetPlayerData()
        return pd.job and pd.job.name, pd.job and pd.job.grade and pd.job.grade.level
    end

    Framework.AddThirst = function(amount)
        local pd = QBCore.Functions.GetPlayerData()
        if pd and pd.metadata then
            local newThirst = math.min(100, (pd.metadata.thirst or 0) + amount)
            TriggerServerEvent('consumables:server:addThirst', newThirst)
        end
    end

elseif Config.Framework == 'qbox' then
    Framework.GetPlayerData = function()
        return exports.qbx_core:GetPlayerData()
    end

    Framework.GetJob = function()
        local pd = exports.qbx_core:GetPlayerData()
        return pd.job and pd.job.name, pd.job and pd.job.grade and pd.job.grade.level
    end

    Framework.AddThirst = function(amount)
        local pd = exports.qbx_core:GetPlayerData()
        if pd and pd.metadata then
            local newThirst = math.min(100, (pd.metadata.thirst or 0) + amount)
            TriggerServerEvent('consumables:server:addThirst', newThirst)
        end
    end
else
    error(('rpxmultibar: unknown Config.Framework "%s"'):format(Config.Framework))
end
