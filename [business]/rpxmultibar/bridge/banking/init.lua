Banking = {}

if Config.Banking == 'renewed' then

    Banking.AddMoney = function(account, amount, reason)
        return exports['Renewed-Banking']:addAccountMoney(account, amount, reason)
    end

    Banking.RemoveMoney = function(account, amount, reason)
        return exports['Renewed-Banking']:removeAccountMoney(account, amount, reason)
    end

    Banking.GetBalance = function(account)
        return exports['Renewed-Banking']:getAccountMoney(account)
    end

elseif Config.Banking == 'tgiann' then

    Banking.AddMoney = function(account, amount, reason)
        return exports['tgiann-bank']:AddMoney(account, amount, reason)
    end

    Banking.RemoveMoney = function(account, amount, reason)
        return exports['tgiann-bank']:RemoveMoney(account, amount, reason)
    end

    Banking.GetBalance = function(account)
        return exports['tgiann-bank']:GetAccount(account)
    end

elseif Config.Banking == 'apex' then

    Banking.AddMoney = function(account, amount, reason)
        return exports['apex_banking']:AddBusinessMoney(account, amount, reason)
    end

    Banking.RemoveMoney = function(account, amount, reason)
        return exports['apex_banking']:RemoveBusinessMoney(account, amount, reason)
    end

    Banking.GetBalance = function(account)
        return exports['apex_banking']:GetBusinessBalance(account)
    end

    elseif Config.Banking == 'qb' then

    Banking.AddMoney = function(account, amount, reason)
        return exports['qb-banking']:AddMoney(account, amount, reason)
    end

    Banking.RemoveMoney = function(account, amount, reason)
        return exports['qb-banking']:RemoveMoney(account, amount, reason)
    end

    Banking.GetBalance = function(account)
        return exports['qb-banking']:GetAccountBalance(account)
    end

elseif Config.Banking == 'okok' then

    Banking.AddMoney = function(account, amount, reason)
        return exports['okokBanking']:AddMoney(account, amount, reason)
    end

    Banking.RemoveMoney = function(account, amount, reason)
        return exports['okokBanking']:RemoveMoney(account, amount, reason)
    end

    Banking.GetBalance = function(account)
        return exports['okokBanking']:GetAccount(account)
    end

elseif Config.Banking == 'lgmods' then

    Banking.AddMoney = function(account, amount, reason)
        return exports['uk-banking']:AddMoney(account, amount, reason)
    end

    Banking.RemoveMoney = function(account, amount, reason)
        return exports['uk-banking']:RemoveMoney(account, amount, reason)
    end

    Banking.GetBalance = function(account)
        return exports['uk-banking']:GetBalance(account)
    end

elseif Config.Banking == 'tgg' then


    Banking.AddMoney = function(account, amount, reason)
        return exports['tgg-banking']:AddSocietyMoney(account, amount)
    end

    Banking.RemoveMoney = function(account, amount, reason)
        return exports['tgg-banking']:RemoveSocietyMoney(account, amount)
    end

    Banking.GetBalance = function(account)
        return exports['tgg-banking']:GetSocietyAccountMoney(account)
    end

elseif Config.Banking == 'nn' then

    local function resolveAccount(account)
        return (Config.NanoBankingAccounts and Config.NanoBankingAccounts[account]) or account
    end

    Banking.AddMoney = function(account, amount, reason)
        local added = exports['nn_banking']:AddAccountMoney(resolveAccount(account), amount, reason)
        return added
    end

    Banking.RemoveMoney = function(account, amount, reason)
        local removed = exports['nn_banking']:RemoveAccountMoney(resolveAccount(account), amount, reason)
        return removed
    end

    Banking.GetBalance = function(account)
        local acc = exports['nn_banking']:GetAccount(resolveAccount(account))
        return acc and acc.balance or nil
    end

elseif Config.Banking == 'qs' then

    Banking.AddMoney = function(account, amount, reason)
        return exports['qs-banking']:AddSocietyMoney(account, amount, reason or 'Bar order')
    end

    Banking.RemoveMoney = function(account, amount, reason)
        return exports['qs-banking']:RemoveSocietyMoney(account, amount, reason or 'Bar expense')
    end

    Banking.GetBalance = function(account)
        return exports['qs-banking']:GetSocietyMoney(account)
    end

else
    error(('rpxmultibar: unknown Config.Banking "%s"'):format(Config.Banking))
end
