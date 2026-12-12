if Sky.Config.banking ~= "tgg" then return end
if not IsDuplicityVersion() then return end

local RESOURCE = "tgg-banking"
local ensured_accounts = {}

local function parse_balance(name, value)
    -- TGG can return a decimal string such as "0.00".
    local balance = tonumber(value)
    if balance and balance > -math.huge and balance < math.huge then
        return balance
    end
    error(("[banking/tgg] Invalid provider account balance for '%s': %s"):format(name, tostring(value)), 2)
end

local function create_account(name, label)
    local result = exports[RESOURCE]:CreateBusinessAccount(name, 0, label)
    if result.success then return true end

    Sky.Debug("warn", "[banking/tgg] CreateBusinessAccount('%s') failed: %s",
        name, result.error or result.message or "unknown error")
    return false
end

local function ensure_account(name)
    if not ensured_accounts[name] and create_account(name) then
        ensured_accounts[name] = true
    end
end

Sky.FW.SharedAccountCreationSupported = true
Sky.FW.SharedAccountProvisioner = {
    resource = RESOURCE,
    probe = function(name, kind)
        local result = { accountName = name, accountType = "job", canCreate = true }
        if kind ~= "job" then
            result.status, result.error, result.canCreate = "blocked", "account_creation_unsupported", false
            return result
        end

        local account = exports[RESOURCE]:GetSocietyAccount(name)
        if not account then
            result.status = "missing"
            return result
        end

        parse_balance(name, account.balance)
        result.status, result.persisted, result.loaded = "existing", true, true
        result.id = account.id or name
        return result
    end,
    create = create_account
}

function Sky.FW.GetSharedAccountBalance(name, options)
    name = name:gsub("^society_", "")
    local strict = options and options.strict
    if not strict then ensure_account(name) end
    local balance = exports[RESOURCE]:GetSocietyAccountMoney(name)
    if not strict and (balance == nil or balance == false) then return 0 end
    return parse_balance(name, balance)
end

function Sky.FW.AddSharedAccountBalance(name, amount, options)
    name = name:gsub("^society_", "")
    if not (options and options.strict) then ensure_account(name) end
    return exports[RESOURCE]:AddSocietyMoney(name, amount)
end

function Sky.FW.RemoveSharedAccountBalance(name, amount, options)
    name = name:gsub("^society_", "")
    if not (options and options.strict) then ensure_account(name) end
    return exports[RESOURCE]:RemoveSocietyMoney(name, amount)
end

Sky.FW.BankInvestigationCapabilities = { accounts = true, statements = false, freeze = true }
Sky.FW.BankPlayerPaymentsSupported = false -- No documented personal debit/credit export.

function Sky.FW.GetBankAccounts(identifier)
    local account = exports[RESOURCE]:GetPersonalAccountByPlayerIdentifier(identifier)
    if not account then return {} end
    if not tonumber(account.iban) then error("[banking/tgg] Personal account has no numeric IBAN") end
    return { { id = tostring(account.iban), number = tostring(account.iban), label = tostring(account.iban),
        balance = tonumber(account.balance), primary = true,
        frozen = exports[RESOURCE]:IsAccountFrozen(tonumber(account.iban)) } }
end

function Sky.FW.SetBankAccountFrozen(account_id, frozen, actor, reason)
    local accepted
    if frozen then
        accepted = exports[RESOURCE]:FreezeAccount(tonumber(account_id))
    else
        accepted = exports[RESOURCE]:UnfreezeAccount(tonumber(account_id))
    end
    if accepted ~= true then return accepted end
    return exports[RESOURCE]:IsAccountFrozen(tonumber(account_id)) == frozen
end
