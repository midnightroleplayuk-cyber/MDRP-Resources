Framework = { id = nil }

local IS_SERVER = IsDuplicityVersion()
local QBCore, ESX

local function running(resource)
    return GetResourceState(resource) == 'started'
end

local function detect()
    local want = Config.Framework
    if want == 'qbox' or want == 'qbcore' or want == 'esx' then return want end
    -- qbx_core also answers to the name qb-core, so it has to be checked first.
    if running('qbx_core') then return 'qbox' end
    if running('qb-core') then return 'qbcore' end
    if running('es_extended') then return 'esx' end
    return nil
end

Framework.id = detect()

if Framework.id == 'qbcore' then
    QBCore = exports['qb-core']:GetCoreObject()
elseif Framework.id == 'esx' then
    ESX = exports['es_extended']:getSharedObject()
elseif not Framework.id then
    print(('^1[%s] No supported framework is running. Start qbx_core, qb-core or es_extended before this resource, or set Config.Framework.^0'):format(RES))
end

Utils.debug('framework:', Framework.id)

local CATEGORY_TYPES = {
    boats = 'boat', boat = 'boat',
    helicopters = 'heli', helicopter = 'heli',
    planes = 'plane', plane = 'plane', airplane = 'plane',
    motorcycles = 'bike', cycles = 'bike',
    submarine = 'submarine',
}

-- ===========================================================================
-- Server
-- ===========================================================================
if IS_SERVER then
    local function qbPlayer(src)
        if Framework.id == 'qbox' then return exports.qbx_core:GetPlayer(src) end
        return QBCore.Functions.GetPlayer(src)
    end

    --- Character identifier used as the vehicle owner (citizenid on QB/Qbox, identifier on ESX).
    function Framework.identifier(src)
        if Framework.id == 'esx' then
            local x = ESX.GetPlayerFromId(src)
            return x and x.identifier or nil
        elseif Framework.id then
            local p = qbPlayer(src)
            return p and p.PlayerData.citizenid or nil
        end
        return nil
    end

    function Framework.charName(src)
        if Framework.id == 'esx' then
            local x = ESX.GetPlayerFromId(src)
            return x and x.getName() or GetPlayerName(src)
        elseif Framework.id then
            local p = qbPlayer(src)
            local c = p and p.PlayerData.charinfo
            if c then return ('%s %s'):format(c.firstname or '', c.lastname or '') end
        end
        return GetPlayerName(src) or 'Unknown'
    end

    --- @return string|nil name, number grade, boolean onDuty
    function Framework.job(src)
        if Framework.id == 'esx' then
            local x = ESX.GetPlayerFromId(src)
            if not x or not x.job then return nil, 0, false end
            return x.job.name, tonumber(x.job.grade) or 0, true
        elseif Framework.id then
            local p = qbPlayer(src)
            local job = p and p.PlayerData.job
            if not job then return nil, 0, false end
            local grade = type(job.grade) == 'table' and job.grade.level or job.grade
            return job.name, tonumber(grade) or 0, job.onduty ~= false
        end
        return nil, 0, false
    end

    --- @return string|nil name, number grade
    function Framework.gang(src)
        if Framework.id == 'esx' then
            if not Config.ESXGangsAsJobs then return nil, 0 end
            local name, grade = Framework.job(src)
            return name, grade
        elseif Framework.id then
            local p = qbPlayer(src)
            local gang = p and p.PlayerData.gang
            if not gang or gang.name == 'none' then return nil, 0 end
            local grade = type(gang.grade) == 'table' and gang.grade.level or gang.grade
            return gang.name, tonumber(grade) or 0
        end
        return nil, 0
    end

    function Framework.balance(src, account)
        if Framework.id == 'esx' then
            local x = ESX.GetPlayerFromId(src)
            if not x then return 0 end
            if account == 'cash' then return x.getMoney() end
            local acc = x.getAccount('bank')
            return acc and acc.money or 0
        elseif Framework.id then
            local p = qbPlayer(src)
            return p and p.PlayerData.money and p.PlayerData.money[account] or 0
        end
        return 0
    end

    local function take(src, account, amount, reason)
        if Framework.id == 'esx' then
            local x = ESX.GetPlayerFromId(src)
            if not x then return false end
            if account == 'cash' then x.removeMoney(amount, reason) else x.removeAccountMoney('bank', amount, reason) end
            return true
        end
        local p = qbPlayer(src)
        if not p then return false end
        return p.Functions.RemoveMoney(account, amount, reason) ~= false
    end

    --- Which account could cover this amount, preferred one first.
    function Framework.canPay(src, amount, preferred)
        if amount <= 0 then return preferred or 'bank' end
        local first = preferred == 'cash' and 'cash' or 'bank'
        local second = first == 'cash' and 'bank' or 'cash'
        if Framework.balance(src, first) >= amount then return first end
        if Framework.balance(src, second) >= amount then return second end
        return nil
    end

    --- Takes the money. The amount is always worked out on the server.
    function Framework.charge(src, amount, preferred, reason)
        amount = math.floor(amount)
        if amount <= 0 then return true end
        local account = Framework.canPay(src, amount, preferred)
        if not account then return false end
        return take(src, account, amount, reason or 'garage')
    end

    function Framework.isAdmin(src)
        if src == 0 then return true end
        if Config.Admin.ace and IsPlayerAceAllowed(src, Config.Admin.ace) then return true end
        local groups = Config.Admin.groups or {}
        if Framework.id == 'esx' then
            local x = ESX.GetPlayerFromId(src)
            local group = x and x.getGroup()
            for i = 1, #groups do
                if groups[i] == group then return true end
            end
        elseif Framework.id == 'qbcore' then
            for i = 1, #groups do
                if QBCore.Functions.HasPermission(src, groups[i]) then return true end
            end
        elseif Framework.id == 'qbox' then
            for i = 1, #groups do
                if IsPlayerAceAllowed(src, groups[i]) or IsPlayerAceAllowed(src, 'group.' .. groups[i]) then return true end
            end
        end
        return false
    end

    --- Server id of an online character, or nil.
    function Framework.sourceOf(identifier)
        if not identifier then return nil end
        if Framework.id == 'esx' then
            local x = ESX.GetPlayerFromIdentifier(identifier)
            return x and x.source or nil
        elseif Framework.id == 'qbox' then
            local p = exports.qbx_core:GetPlayerByCitizenId(identifier)
            return p and p.PlayerData.source or nil
        elseif Framework.id == 'qbcore' then
            local p = QBCore.Functions.GetPlayerByCitizenId(identifier)
            return p and p.PlayerData.source or nil
        end
        return nil
    end

    --- Rockstar licence of an online player (QB/Qbox keep it next to the citizenid).
    function Framework.license(src)
        return GetPlayerIdentifierByType(src, 'license2') or GetPlayerIdentifierByType(src, 'license')
    end

    local function sharedVehicle(model)
        if type(model) ~= 'string' then return nil end
        if Framework.id == 'qbox' then
            local ok, list = pcall(function() return exports.qbx_core:GetVehiclesByName() end)
            return ok and list and list[model:lower()] or nil
        elseif Framework.id == 'qbcore' then
            local list = QBCore.Shared and QBCore.Shared.Vehicles
            return list and (list[model] or list[model:lower()]) or nil
        end
        return nil
    end

    --- Best server-side guess at a model's engine type before the vehicle has ever been spawned.
    --- @return string|nil vtype
    function Framework.vehicleType(model, fwType)
        if type(model) == 'string' then
            local forced = Config.VehicleTypes[model:lower()]
            if Utils.validType(forced) then return forced end
        end
        local entry = sharedVehicle(model)
        if entry then
            if Utils.validType(entry.type) then return entry.type end
            local fromCategory = CATEGORY_TYPES[tostring(entry.category or ''):lower()]
            if fromCategory then return fromCategory end
        end
        if type(fwType) == 'string' then
            -- ESX `type` column: car, truck, boat, airplane, helicopter
            local t = fwType:lower()
            if t == 'boat' then return 'boat' end
            if t == 'helicopter' then return 'heli' end
            if t == 'airplane' or t == 'plane' or t == 'aircraft' then return 'plane' end
        end
        return nil
    end

    function Framework.notify(src, message, kind)
        if src and src > 0 and message then
            TriggerClientEvent(EVT .. ':notify', src, message, kind or 'inform')
        end
    end

    return
end

-- ===========================================================================
-- Client
-- ===========================================================================
function Framework.isLoaded()
    if Framework.id == 'esx' then
        return ESX.IsPlayerLoaded()
    elseif Framework.id then
        return LocalPlayer.state.isLoggedIn == true
    end
    return false
end

function Framework.notify(message, kind)
    if not message then return end
    kind = kind or 'inform'
    if Config.Custom.notify then return Config.Custom.notify(message, kind) end

    local system = Config.Notify
    if system == 'auto' then
        system = running('ox_lib') and 'ox_lib' or 'framework'
    end

    if system == 'ox_lib' and running('ox_lib') then
        exports.ox_lib:notify({ title = 'Garage', description = message, type = kind })
    elseif system == 'chat' or not Framework.id then
        TriggerEvent('chat:addMessage', { args = { 'Garage', message } })
    elseif Framework.id == 'esx' then
        ESX.ShowNotification(message, kind == 'inform' and 'info' or kind)
    elseif Framework.id == 'qbox' then
        exports.qbx_core:Notify(message, kind)
    else
        QBCore.Functions.Notify(message, kind == 'inform' and 'primary' or kind)
    end
end

local function useOx()
    if not lib or not lib.getVehicleProperties then return false end
    return Config.VehicleProperties == 'ox' or Framework.id == 'qbox'
end

function Framework.getProps(vehicle)
    if useOx() then return lib.getVehicleProperties(vehicle) end
    if Framework.id == 'esx' then return ESX.Game.GetVehicleProperties(vehicle) end
    if Framework.id == 'qbcore' then return QBCore.Functions.GetVehicleProperties(vehicle) end
    if lib and lib.getVehicleProperties then return lib.getVehicleProperties(vehicle) end
    return nil
end

function Framework.setProps(vehicle, props)
    if type(props) ~= 'table' or next(props) == nil then return end
    if useOx() then return lib.setVehicleProperties(vehicle, props) end
    if Framework.id == 'esx' then return ESX.Game.SetVehicleProperties(vehicle, props) end
    if Framework.id == 'qbcore' then return QBCore.Functions.SetVehicleProperties(vehicle, props) end
    if lib and lib.setVehicleProperties then return lib.setVehicleProperties(vehicle, props) end
end
