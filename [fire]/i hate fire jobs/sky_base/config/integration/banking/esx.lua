if Sky.Config.banking ~= "esx" then return end
if not IsDuplicityVersion() then return end

local RESOURCE = "esx_addonaccount"

local function read_shared_account(account_name)
    local account
    local replied = false
    TriggerEvent("esx_addonaccount:getSharedAccount", account_name, function(shared_account)
        account = shared_account
        replied = true
    end)
    return account, replied
end

local function get_shared_account(name, operation)
    local account_name = "society_" .. name:gsub("^society_", "")
    local account = read_shared_account(account_name)
    if not account then
        local message = ("[banking/esx] Shared account '%s' is not loaded. Register it in addon_account with shared=1 and restart the server; existing balances must be preserved.")
            :format(account_name)
        if operation then
            Sky.Debug("error", "%s %s rejected before any account mutation.", message, operation)
            return nil
        end
        error(message, 2)
    end
    return account
end

Sky.FW.SharedAccountCreationSupported = true
Sky.FW.SharedAccountCreationAwaited = true
Sky.FW.SharedAccountProvisioner = {
    resource = RESOURCE,
    freshCreationSupported = true,
    probe = function(name, kind)
        local account_name = "society_" .. name
        local result = { accountName = account_name, accountType = "shared", canCreate = kind == "job" }
        if #account_name > 60 then
            result.status, result.error = "blocked", "invalid_society_account"
            return result
        end
        if kind ~= "job" then
            result.status, result.error = "blocked", "account_creation_unsupported"
            return result
        end
        local account_rows = Sky.DB.Select("SELECT name, shared FROM addon_account WHERE name = ?", { account_name })
        local balance_rows = Sky.DB.Select("SELECT id, owner FROM addon_account_data WHERE account_name = ?", { account_name })
        if not account_rows or not balance_rows then
            result.status, result.error = "blocked", "account_storage_unavailable"
            return result
        end

        local loaded_account, replied = read_shared_account(account_name)
        if not replied then
            error("[banking/esx] esx_addonaccount:getSharedAccount did not reply for '" .. account_name .. "'")
        end

        local saved_account = account_rows[1]
        local saved_balance = balance_rows[1]
        result.persisted = saved_account ~= nil and saved_balance ~= nil
        result.loaded = loaded_account ~= nil and loaded_account ~= false
        result.id = saved_balance and saved_balance.id

        if #account_rows > 1 or #balance_rows > 1
            or (saved_account and tonumber(saved_account.shared) ~= 1)
            or (saved_balance and not saved_account)
            or (loaded_account and (loaded_account.name ~= account_name or loaded_account.owner ~= nil)) then
            result.status, result.error = "blocked", "account_type_collision"
        elseif saved_account and (not saved_balance or not loaded_account) then
            result.status, result.error = "blocked", "account_not_loaded"
        elseif loaded_account and not result.persisted then
            result.status, result.error = "blocked", "account_persistence_pending"
        elseif result.persisted then
            result.status = "existing"
        else
            -- Some ESX packages support the lookup event but omit account creation.
            local has_creation_export, lookup_error = pcall(function()
                return exports[RESOURCE].AddSharedAccount
            end)
            if has_creation_export then
                result.status = "missing"
            else
                Sky.Debug("warn", "[banking/esx] Cannot create '%s': %s", account_name, tostring(lookup_error))
                result.status, result.error, result.canCreate = "blocked", "account_creation_unsupported", false
            end
        end
        return result
    end,
    create = function(name, label, kind, options)
        local account_name = "society_" .. name
        local require_new = options and options.requireNew
        if require_new then
            local existing, replied = read_shared_account(account_name)
            if existing or not replied then return false, nil, false end
        end

        local account = exports[RESOURCE]:AddSharedAccount({ name = account_name, label = label }, 0)
        if not account then return false end
        if not require_new then return true end

        local rows = Sky.DB.Select("SELECT id FROM addon_account_data WHERE account_name = ? AND owner IS NULL", { account_name })
        if not rows or #rows ~= 1 then return false end
        return true, tonumber(rows[1].id)
    end
}

function Sky.FW.GetSharedAccountBalance(name, options)
    local account = get_shared_account(name)
    return account.money
end

-- Legacy ESX account mutations return no value after applying the change.
function Sky.FW.AddSharedAccountBalance(name, amount, options)
    local account = get_shared_account(name, "Credit")
    if not account then return false end
    return account.addMoney(amount) ~= false
end

function Sky.FW.RemoveSharedAccountBalance(name, amount, options)
    local account = get_shared_account(name, "Withdrawal")
    if not account then return false end
    if account.money < amount then
        Sky.Debug("error", ("[banking/esx] Withdrawal rejected for '%s': amount=%s balance=%s")
            :format(name, tostring(amount), tostring(account.money)))
        return false
    end
    return account.removeMoney(amount) ~= false
end
