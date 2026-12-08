Framework = {}

if Config.Framework == 'qb' then
    local QBCore = exports['qb-core']:GetCoreObject()

    Framework.GetJob = function(source)
        local Player = QBCore.Functions.GetPlayer(source)
        if not Player then return nil end
        return Player.PlayerData.job.name, Player.PlayerData.job.grade.level
    end

    Framework.RemoveMoney = function(source, amount)
        local Player = QBCore.Functions.GetPlayer(source)
        if not Player then return false end

        if Player.PlayerData.money.cash >= amount then
            return Player.Functions.RemoveMoney('cash', amount, 'Bar tab')
        elseif Player.PlayerData.money.bank >= amount then
            return Player.Functions.RemoveMoney('bank', amount, 'Bar tab')
        end
        return false
    end

    
    Framework.GetEmployees = function(job)
        local employees = {}
        for _, Player in pairs(QBCore.Functions.GetQBPlayers()) do
            if Player.PlayerData.job.name == job then
                local name = Player.PlayerData.charinfo
                    and ('%s %s'):format(Player.PlayerData.charinfo.firstname, Player.PlayerData.charinfo.lastname)
                    or ('Player %s'):format(Player.PlayerData.source)
                employees[#employees + 1] = {
                    name = name,
                    grade = Player.PlayerData.job.grade.name or Player.PlayerData.job.grade.level
                }
            end
        end
        return employees
    end

elseif Config.Framework == 'qbox' then
    Framework.GetJob = function(source)
        local player = exports.qbx_core:GetPlayer(source)
        if not player then return nil end
        return player.PlayerData.job.name, player.PlayerData.job.grade.level
    end

    Framework.RemoveMoney = function(source, amount)
        local player = exports.qbx_core:GetPlayer(source)
        if not player then return false end

        if player.PlayerData.money.cash >= amount then
            return player.Functions.RemoveMoney('cash', amount, 'Bar tab')
        elseif player.PlayerData.money.bank >= amount then
            return player.Functions.RemoveMoney('bank', amount, 'Bar tab')
        end
        return false
    end

    Framework.GetEmployees = function(job)
        local employees = {}
        for _, Player in pairs(exports.qbx_core:GetQBPlayers()) do
            if Player.PlayerData.job.name == job then
                local name = Player.PlayerData.charinfo
                    and ('%s %s'):format(Player.PlayerData.charinfo.firstname, Player.PlayerData.charinfo.lastname)
                    or ('Player %s'):format(Player.PlayerData.source)
                employees[#employees + 1] = {
                    name = name,
                    grade = Player.PlayerData.job.grade.name or Player.PlayerData.job.grade.level
                }
            end
        end
        return employees
    end
end
