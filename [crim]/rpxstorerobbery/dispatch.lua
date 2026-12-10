RPX_Dispatch = RPX_Dispatch or {}

local function resStarted(name)
    return GetResourceState(name) == 'started'
end

local function safeCall(fn)
    local ok, err = pcall(fn)
    if not ok then
        print(('[rpxrobberies] Dispatch call failed: %s'):format(err))
    end
    return ok
end

local function detectDispatch()

    local pref = (Config and Config.DispatchSystem) and string.lower(tostring(Config.DispatchSystem)) or 'auto'

    if pref == 'cd' or pref == 'cd_dispatch'       then return resStarted('cd_dispatch')    and 'cd_dispatch'    or 'none' end
    if pref == 'ps' or pref == 'ps-dispatch'        then return resStarted('ps-dispatch')    and 'ps-dispatch'    or 'none' end
    if pref == 'qs' or pref == 'qs-dispatch'        then return resStarted('qs-dispatch')    and 'qs-dispatch'    or 'none' end
    if pref == 'tk' or pref == 'tk_dispatch'        then return resStarted('tk_dispatch')    and 'tk_dispatch'    or 'none' end
    if pref == 'rc' or pref == 'rcore_dispatch'     then return resStarted('rcore_dispatch') and 'rcore_dispatch' or 'none' end
    if pref == 'rm' or pref == 'redutzu-mdt'        then return resStarted('redutzu-mdt')   and 'redutzu-mdt'   or 'none' end
    if pref == 'vw' or pref == 'vinewood' or pref == 'vinewood-dispatch' then return resStarted('vinewood-dispatch') and 'vinewood-dispatch' or 'none' end

    -- Auto-detect order
    if resStarted('vinewood-dispatch') then return 'vinewood-dispatch' end
    if resStarted('rcore_dispatch') then return 'rcore_dispatch' end
    if resStarted('redutzu-mdt')    then return 'redutzu-mdt'   end
    if resStarted('cd_dispatch')    then return 'cd_dispatch'    end
    if resStarted('ps-dispatch')    then return 'ps-dispatch'    end
    if resStarted('qs-dispatch')    then return 'qs-dispatch'    end
    if resStarted('tk_dispatch')    then return 'tk_dispatch'    end
    return 'none'
end

-- =========================
-- PS-DISPATCH
-- =========================
local function psDispatch(coords, title, message)
    return safeCall(function()
        exports['ps-dispatch']:CustomAlert({
            coords = coords,
            message = message or title or "Criminal Activity",
            dispatchCode = "10-31",
            description = title or "Reported Activity",
            radius = 0,
            sprite = 161,
            color = 1,
            scale = 1.0,
            length = 2,
        })
    end)
end

-- =========================
-- CD_DISPATCH
-- =========================
local function cdDispatch(coords, title, message)
    return safeCall(function()
        local data = exports['cd_dispatch']:GetPlayerInfo()
        TriggerServerEvent('cd_dispatch:AddNotification', {
            job_table = { 'police' },
            coords = coords,
            title = title or '10-31 - Suspicious Activity',
            message = message or title or 'Suspicious activity reported',
            flash = 0,
            unique_id = data.unique_id,
            blip = {
                sprite = 161,
                scale = 1.0,
                colour = 1,
                flashes = false,
                time = 1,
                sound = 1
            }
        })
    end)
end

-- =========================
-- QS-DISPATCH
-- =========================
local function qsDispatch(coords, title, message)
    return safeCall(function()
        local loc = vector3(coords.x, coords.y, coords.z)

        TriggerServerEvent('qs-dispatch:server:CreateDispatchCall', {
            job = { 'police' },
            callLocation = loc,
            callCode = { code = '10-31', snippet = 'Petty Crime' },
            message = message or title or 'Suspicious activity reported',
            flashes = false,
            image = nil,
            blip = {
                sprite = 161,
                scale = 1.0,
                colour = 1,
                flashes = true,
                text = title or 'Reported Activity',
                time = ((Config and Config.Alert and Config.Alert.BlipSeconds) or 60) * 1000
            },
            otherData = {
                { text = title or 'Petty Crime', icon = 'fa-solid fa-triangle-exclamation' }
            }
        })
    end)
end

-- =========================
-- TK_DISPATCH (CLIENT EXPORT)
-- =========================
local function tkDispatch(coords, title, message)
    return safeCall(function()
        local loc = vector3(coords.x, coords.y, coords.z)

        exports['tk_dispatch']:addCall({
            title = title or 'Suspicious Activity',
            code = '10-31',
            priority = 'Priority 3',
            message = message or title or 'Suspicious activity reported',
            coords = loc,

            showLocation = true,
            showGender = true,
            playSound = true,

            removeTime = (((Config and Config.Alert and Config.Alert.BlipSeconds) or 60) * 1000),

            showTime = 10000,
            blip = {
                sprite = 161,
                scale = 1.0,
                color = 1,
            },
            jobs = { 'police' },
        })
    end)
end

-- =========================
-- RCORE_DISPATCH
-- =========================
local function rcoreDispatch(coords, title, message)
    return safeCall(function()
        local loc = vector3(coords.x, coords.y, coords.z)

        local alertData = {
            code        = '10-31',
            default_priority = 'medium',
            coords      = loc,
            job         = 'police',
            text        = message or title or 'Store robbery in progress',
            type        = 'shop_robbery',
            blip_time   = (Config and Config.Alert and Config.Alert.BlipSeconds) or 60,
            blip = {
                sprite  = 161,
                colour  = 1,
                scale   = 1.0,
                text    = title or 'Store Robbery',
                flashes = true,
                radius  = 0,
            },
        }

        TriggerServerEvent('rcore_dispatch:server:sendAlert', alertData)
    end)
end

-- =========================
-- REDUTZU-MDT
-- =========================
local function redutzuDispatch(coords, title, message, storeName)
    return safeCall(function()
        local loc = { x = coords.x, y = coords.y, z = coords.z }

        -- Get the street name at the store coords if possible
        local street = storeName or title or 'Unknown Location'
        local streetHash, crossHash = GetStreetNameAtCoord(coords.x, coords.y, coords.z, true)
        if streetHash and streetHash ~= 0 then
            street = GetStreetNameFromHashKey(streetHash)
            if crossHash and crossHash ~= 0 then
                street = street .. ' / ' .. GetStreetNameFromHashKey(crossHash)
            end
        end

        TriggerServerEvent('redutzu-mdt:server:addDispatchToMDT', {
            code     = '10-31',
            title    = title or 'Store Robbery',
            street   = street,
            gender   = 'Unknown',
            duration = ((Config and Config.Alert and Config.Alert.BlipSeconds) or 60) * 1000,
            coords   = loc,
        })
    end)
end

-- =========================
-- VINEWOOD-DISPATCH (CLIENT EXPORT)
-- =========================
local function vinewoodDispatch(coords, title, message)
    return safeCall(function()
        exports['vinewood-dispatch']:StoreRobbery({
            title = title,
            description = message,
            coords = vector3(coords.x, coords.y, coords.z),
        })
    end)
end

-- =========================
-- INTERNAL: GENERIC ALERT
-- =========================
local function sendDispatch(coords, reason, storeName)
    local sys   = detectDispatch()
    local title   = reason or 'Suspicious Activity'
    local message = reason or 'Suspicious activity reported'

    if sys == 'vinewood-dispatch' then
        return vinewoodDispatch(coords, title, message)
    end

    if sys == 'rcore_dispatch' then
        rcoreDispatch(coords, '10-31 - ' .. title, message)
        return true
    end

    if sys == 'redutzu-mdt' then
        redutzuDispatch(coords, title, message, storeName)
        return true
    end

    if sys == 'cd_dispatch' then
        cdDispatch(coords, '10-31 - ' .. title, message)
        return true
    end

    if sys == 'ps-dispatch' then
        psDispatch(coords, title, message)
        return true
    end

    if sys == 'qs-dispatch' then
        qsDispatch(coords, title, message)
        return true
    end

    if sys == 'tk_dispatch' then
        tkDispatch(coords, '10-31 - ' .. title, message)
        return true
    end

    return false
end

-- =========================
-- PUBLIC API USED BY CLIENT
-- =========================
local function buildReason(kind, storeName)
    if kind == 'shoplift' then
        return ('Shoplifting reported at %s'):format(storeName)
    elseif kind == 'safe_attempt' then
        return ('Safe tampering reported at %s'):format(storeName)
    elseif kind == 'safe_opened' then
        return ('Safe opened at %s'):format(storeName)
    end
    return ('Store robbery reported at %s'):format(storeName)
end

function RPX_Dispatch.Send(storeIndex, kind)
    local store   = (Config and Config.Stores and Config.Stores[storeIndex]) or {}
    local name    = store.name or ('Store #' .. tostring(storeIndex))
    local coords  = store.coords or GetEntityCoords(PlayerPedId())

    local reason  = buildReason(kind or 'till', name)

    local ok = sendDispatch(coords, reason, name)
    if ok then return true end

    -- Fallback: fire server event for built-in blip/notify method
    TriggerServerEvent('rpxstorerobbery:alertPolice', storeIndex, kind or 'till')
    return false
end