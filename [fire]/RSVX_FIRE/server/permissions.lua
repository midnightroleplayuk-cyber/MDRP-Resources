Perm = {}

function Perm.Info(src)
    local d = Framework.GetData(src)
    if not d or not Framework.IsFireJob(d.job) then return nil end
    return d
end

-- Returns allowed, playerData. needDuty defaults to true.
function Perm.Has(src, perm, needDuty)
    local d = Perm.Info(src)
    if not d then return false end
    if needDuty ~= false and not d.onduty then return false, d end
    local req = Config.Permissions[perm]
    if req == nil then return false, d end
    return d.grade >= req, d
end

-- Permission check that notifies on failure.
function Perm.Require(src, perm, needDuty)
    local ok, d = Perm.Has(src, perm, needDuty)
    if not ok then
        Framework.Notify(src, (d and needDuty ~= false and not d.onduty) and L('not_on_duty') or L('no_permission'), 'error')
    end
    return ok, d
end

function Perm.OnDuty(src)
    local d = Perm.Info(src)
    return d ~= nil and d.onduty, d
end

function Perm.IsAdmin(src)
    return src == 0 or IsPlayerAceAllowed(src, Config.Admin.ace) or IsPlayerAceAllowed(src, 'command')
end

function Perm.OnDutyPlayers()
    local list = {}
    for src, p in pairs(Framework.GetPlayers()) do
        local j = p.PlayerData.job
        if Framework.IsFireJob(j.name) and j.onduty then list[#list + 1] = tonumber(src) end
    end
    return list
end

function Perm.JobPlayers(jobs)
    local set, list = {}, {}
    for _, j in ipairs(jobs) do set[j] = true end
    for src, p in pairs(Framework.GetPlayers()) do
        local j = p.PlayerData.job
        if set[j.name] and j.onduty then list[#list + 1] = tonumber(src) end
    end
    return list
end
