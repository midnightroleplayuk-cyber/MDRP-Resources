Permissions = {}

function Permissions.canEdit(src)
    if not src or src <= 0 then return false end
    if IsPlayerAceAllowed(src, Config.Admin.ace) then return true end
    local groups = Config.Admin.groups
    for i = 1, #groups do
        if IsPlayerAceAllowed(src, groups[i]) then return true end
    end
    return false
end
