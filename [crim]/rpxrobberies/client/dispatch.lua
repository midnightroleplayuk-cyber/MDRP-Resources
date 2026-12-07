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

-- =========================
-- SERVER SIDE: LG DISPATCH
-- =========================
if IsDuplicityVersion() then
    RegisterNetEvent('rpxrobberies:server:lgDispatch', function(coords, title, message, streetName)
        local ok, err = pcall(function()
            exports['LG_Dispatch']:CreateDispatchCall({
                type = 'robbery',
                priority = 1,
                coords = {
                    x = coords.x,
                    y = coords.y,
                    z = coords.z
                },
                street = streetName or 'Unknown Location',
                description = message or title or 'Suspicious activity reported',
                callerNotes = title or 'Petty crime in progress',
                createdBy = 'rpxrobberies'
            })
        end)

        if not ok then
            print(('[rpxrobberies] LG Dispatch server call failed: %s'):format(err))
        end
    end)

    return
end

local function detectDispatch()
    if resStarted('cd_dispatch') then return 'cd_dispatch' end
    if resStarted('ps-dispatch') then return 'ps-dispatch' end
    if resStarted('qs-dispatch') then return 'qs-dispatch' end
    if resStarted('tk_dispatch') then return 'tk_dispatch' end
    if resStarted('LG_Dispatch') then return 'LG_Dispatch' end
    return 'none'
end

-- =========================
-- PS DISPATCH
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
-- CD DISPATCH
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
-- QS DISPATCH
-- =========================
local function qsDispatch(coords, title, message)
    return safeCall(function()
        local loc = vector3(coords.x, coords.y, coords.z)

        TriggerServerEvent('qs-dispatch:server:CreateDispatchCall', {
            job = { 'police' },
            callLocation = loc,
            callCode = {
                code = '10-31',
                snippet = 'Petty Crime'
            },
            message = message or title or 'Suspicious activity reported',
            flashes = false,
            image = nil,
            blip = {
                sprite = 161,
                scale = 1.0,
                colour = 1,
                flashes = true,
                text = title or 'Reported Activity',
                time = 60000
            },
            otherData = {
                {
                    text = title or 'Petty Crime',
                    icon = 'fa-solid fa-triangle-exclamation'
                }
            }
        })
    end)
end

-- =========================
-- TK DISPATCH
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
            removeTime = 60000,
            showTime = 10000,
            blip = {
                sprite = 161,
                scale = 1.0,
                color = 1,
            },
            jobs = { 'police' }
        })
    end)
end

-- =========================
-- LG DISPATCH
-- =========================
local function lgDispatch(coords, title, message)
    return safeCall(function()
        local streetHash = GetStreetNameAtCoord(coords.x, coords.y, coords.z)
        local streetName = 'Unknown Location'

        if streetHash and streetHash ~= 0 then
            streetName = GetStreetNameFromHashKey(streetHash)
        end

        TriggerServerEvent(
            'rpxrobberies:server:lgDispatch',
            coords,
            title,
            message,
            streetName
        )
    end)
end

-- =========================
-- MAIN EVENT
-- =========================
RegisterNetEvent('petty:client:dispatchAlert', function(coords, reason)
    local sys = detectDispatch()
    local title = reason or 'Suspicious Activity'
    local message = reason or 'Suspicious activity reported'

    if sys == 'cd_dispatch' then
        cdDispatch(coords, '10-31 - ' .. title, message)
        return
    end

    if sys == 'ps-dispatch' then
        psDispatch(coords, title, message)
        return
    end

    if sys == 'qs-dispatch' then
        qsDispatch(coords, title, message)
        return
    end

    if sys == 'tk_dispatch' then
        tkDispatch(coords, '10-31 - ' .. title, message)
        return
    end

    if sys == 'LG_Dispatch' then
        lgDispatch(coords, '10-31 - ' .. title, message)
        return
    end
end)