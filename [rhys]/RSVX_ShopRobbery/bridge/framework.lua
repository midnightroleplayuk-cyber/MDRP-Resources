Bridge = Bridge or {}

if IsDuplicityVersion() then
    function Bridge.getPlayer(src)
        return exports.qbx_core:GetPlayer(src)
    end

    function Bridge.identifier(src)
        local p = Bridge.getPlayer(src)
        return p and p.PlayerData.citizenid or GetPlayerIdentifierByType(src, 'license') or ('src:' .. src)
    end

    function Bridge.name(src)
        local p = Bridge.getPlayer(src)
        if p then
            local c = p.PlayerData.charinfo
            return ('%s %s'):format(c.firstname, c.lastname)
        end
        return GetPlayerName(src) or ('#' .. src)
    end

    function Bridge.job(src)
        local p = Bridge.getPlayer(src)
        if not p then return nil end
        return p.PlayerData.job
    end

    function Bridge.isPolice(src)
        local job = Bridge.job(src)
        if not job then return false end
        local match = lib.table.contains(Config.Police.jobs, job.name) or lib.table.contains(Config.Police.jobTypes, job.type)
        if not match then return false end
        return not Config.Police.requireOnDuty or job.onduty
    end

    function Bridge.policeCount()
        if Config.Dispatch.system == 'vinewood-dispatch' and GetResourceState('vinewood-dispatch') == 'started' then
            local ok, count = pcall(function() return exports['vinewood-dispatch']:GetOnDutyCount('police') end)
            if ok and tonumber(count) then return tonumber(count) end
        end
        local n = 0
        for _, src in ipairs(GetPlayers()) do
            if Bridge.isPolice(tonumber(src)) then n = n + 1 end
        end
        return n
    end

    function Bridge.policePlayers()
        local list = {}
        for _, src in ipairs(GetPlayers()) do
            src = tonumber(src)
            if Bridge.isPolice(src) then list[#list + 1] = src end
        end
        return list
    end

    function Bridge.isAdmin(src)
        if IsPlayerAceAllowed(src, Config.AdminAce) then return true end
        for _, perm in ipairs(Config.AdminQbxPermissions) do
            local ok, has = pcall(function() return exports.qbx_core:HasPermission(src, perm) end)
            if ok and has then return true end
        end
        return false
    end

    function Bridge.addMoney(src, amount, reason)
        local p = Bridge.getPlayer(src)
        if not p then return false end
        return p.Functions.AddMoney(Config.CashReward.account, amount, reason or 'shop-robbery') ~= false
    end

    function Bridge.notify(src, msg, kind, duration)
        TriggerClientEvent('ox_lib:notify', src, { title = Config.Branding.subtitle, description = msg, type = kind or 'inform', duration = duration })
    end
else
    function Bridge.job()
        local data = exports.qbx_core:GetPlayerData()
        return data and data.job
    end

    function Bridge.notify(msg, kind, duration)
        lib.notify({ title = Config.Branding.subtitle, description = msg, type = kind or 'inform', duration = duration })
    end
end
