Framework = { name = 'qbx' }

if GetResourceState('qbx_core') == 'missing' then
    error('rsvx_firerescue: qbx_core is required')
end

function Framework.IsFireJob(job)
    return job ~= nil and Config.Departments[job] ~= nil
end

if IsDuplicityVersion() then
    function Framework.GetPlayer(src) return exports.qbx_core:GetPlayer(src) end
    function Framework.GetPlayerByCitizenId(cid) return exports.qbx_core:GetPlayerByCitizenId(cid) end
    function Framework.GetPlayers() return exports.qbx_core:GetQBPlayers() end
    function Framework.SetDuty(src, state) return exports.qbx_core:SetJobDuty(src, state) end

    function Framework.GetData(src)
        local p = Framework.GetPlayer(src)
        if not p then return nil end
        local d = p.PlayerData
        return {
            source = src,
            citizenid = d.citizenid,
            name = ('%s %s'):format(d.charinfo.firstname, d.charinfo.lastname),
            job = d.job.name,
            grade = tonumber(d.job.grade.level) or 0,
            gradeName = d.job.grade.name,
            onduty = d.job.onduty,
            gender = d.charinfo.gender,
        }
    end

    function Framework.SetJob(cid, job, grade)
        exports.qbx_core:AddPlayerToJob(cid, job, grade)
        exports.qbx_core:SetPlayerPrimaryJob(cid, job)
        return true
    end

    function Framework.RemoveJob(cid, job)
        exports.qbx_core:RemovePlayerFromJob(cid, job)
        return true
    end

    function Framework.AddBank(src, amount, reason)
        local p = Framework.GetPlayer(src)
        return p ~= nil and p.Functions.AddMoney('bank', amount, reason) ~= false
    end

    function Framework.Notify(src, msg, kind, duration)
        TriggerClientEvent('ox_lib:notify', src, { title = 'Fire & Rescue', description = msg, type = kind or 'inform', duration = duration })
    end

    function Framework.GiveKeys(src, vehicle, plate)
        local keys = Config.Resources.keys
        if keys == 'qbx_vehiclekeys' and GetResourceState(keys) == 'started' then
            return exports.qbx_vehiclekeys:GiveKeys(src, vehicle, true)
        end
        TriggerClientEvent('vehiclekeys:client:SetOwner', src, plate)
    end
else
    function Framework.GetPlayerData() return exports.qbx_core:GetPlayerData() end
end
