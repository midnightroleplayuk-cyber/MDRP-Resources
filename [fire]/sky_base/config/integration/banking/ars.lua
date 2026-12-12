if Sky.Config.banking ~= "ars" then return end
if not IsDuplicityVersion() then return end

local RESOURCE = "ars_banking"

local function get_account_balance(name)
    local account = exports[RESOURCE]:GetAccount(name)
    if account == nil then return nil end
    if type(account) ~= "table" or account.account_name ~= name then
        error("[banking/ars] Invalid account response for '" .. name .. "'")
    end
    local balance = exports[RESOURCE]:GetAccountBalance(name)
    if type(balance) ~= "number" or not (balance > -math.huge and balance < math.huge) then
        error("[banking/ars] Invalid account balance for '" .. name .. "': " .. tostring(balance))
    end
    return balance
end

local function confirm_mutation(operation, name, result)
    if type(result) == "table" and type(result.success) == "boolean" then
        return result.success
    end
    Sky.Debug("error", "[banking/ars] %s outcome uncertain for '%s': invalid success response; reconcile before retrying",
        operation, name)
    return nil
end

Sky.FW.SharedAccountCreationSupported = true
-- The public exports confirm cached account presence, not awaited SQL persistence or a fresh insert receipt.
Sky.FW.SharedAccountProvisioner = {
    resource = RESOURCE,
    freshCreationSupported = false,
    probe = function(name, kind)
        local result = { accountName = name, canCreate = true }
        local balance = get_account_balance(name)
        if balance == nil then
            result.status = "missing"
        else
            result.status, result.persisted, result.loaded, result.id = "existing", true, true, name
        end
        return result
    end,
    create = function(name, label, kind)
        if kind == "gang" then return exports[RESOURCE]:CreateGangAccount(name, 0) end
        return exports[RESOURCE]:CreateJobAccount(name, 0)
    end
}

function Sky.FW.GetSharedAccountBalance(name, options)
    local account_name = name:gsub("^society_", "")
    local balance = get_account_balance(account_name)
    if balance == nil then
        error("[banking/ars] Account is unavailable: " .. account_name)
    end
    return balance
end

function Sky.FW.AddSharedAccountBalance(name, amount, options)
    local account_name = name:gsub("^society_", "")
    local reason = options and options.reason or "sky_base"
    local result = exports[RESOURCE]:AddAccountMoney(account_name, amount, reason)
    return confirm_mutation("Deposit", account_name, result)
end

function Sky.FW.RemoveSharedAccountBalance(name, amount, options)
    local account_name = name:gsub("^society_", "")
    local reason = options and options.reason or "sky_base"
    local result = exports[RESOURCE]:RemoveAccountMoney(account_name, amount, reason)
    return confirm_mutation("Withdrawal", account_name, result)
end
