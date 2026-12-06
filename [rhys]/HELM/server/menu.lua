
local staffCache = {}
local lastAction = {}
local ALLOWED = {
    warn = true, kick = true, ban = true, revive = true, ['goto'] = true, bring = true, spectate = true,
    freeze = true, heal = true, sendback = true, message = true, bucket = true,
}

local function notify(src, msg)
    TriggerClientEvent('chat:addMessage', src, { args = { 'HELM', msg } })
    TriggerClientEvent('helm:client:menuStatus', src, msg)
end

local NOT_LINKED = 'You are not linked to a staff account. Link your game account on the panel (Game account), or your Discord ID.'
local PANEL_SILENT = 'The panel did not answer. Try again in a moment.'

local function staffInfo(src)
    local c = staffCache[src]
    if c and GetGameTimer() < c.untilAt then return c.data, c.reason end
    local res = HelmApi('POST', '/api/game/staff-check', { identifiers = HelmIdentifiers(src) })
    if res.status ~= 200 or not res.data then
        -- A panel hiccup is not an answer: keep what was last known and ask again shortly.
        c = c or { data = false, reason = PANEL_SILENT }
        c.untilAt = GetGameTimer() + 5000
        staffCache[src] = c
        return c.data, c.reason
    end
    c = { untilAt = GetGameTimer() + 60000, data = res.data.isStaff and res.data or false, reason = res.data.reason }
    staffCache[src] = c
    return c.data, c.reason
end

local function staffOnly(src)
    local info, reason = staffInfo(src)
    if not info then notify(src, reason or NOT_LINKED) end
    return info
end

function HelmIsStaff(src) return staffInfo(src) and true or false end

AddEventHandler('playerDropped', function()
    staffCache[source] = nil
    lastAction[source] = nil
end)

RegisterNetEvent('helm:server:openMenu', function()
    local src = source
    local info, reason = staffInfo(src)
    if not info then
        -- Every player has the menu key bound, so only people the panel knows about are told why it stayed shut.
        if reason and reason ~= PANEL_SILENT then notify(src, reason) else TriggerClientEvent('helm:client:hint', src, reason or NOT_LINKED) end
        return
    end

    local players = {}
    for _, s in ipairs(GetPlayers()) do
        local id = tonumber(s)
        local bucket = GetPlayerRoutingBucket(id)
        players[#players + 1] = { id = id, name = GetPlayerName(id) or 'unknown', bucket = bucket ~= 0 and bucket or nil, me = id == src or nil }
    end
    table.sort(players, function(a, b) return a.id < b.id end)

    local places = {}
    for _, t in ipairs(HelmTeleports or {}) do places[#places + 1] = { id = t.id, label = t.label, area = t.area } end
    TriggerClientEvent('helm:client:openMenu', src, { staff = info.name, caps = info.caps, players = players, alerts = HelmAlertsOn(src), teleports = places })
end)

local function toggleAlerts(src)
    local info, reason = staffInfo(src)
    if not info then
        notify(src, reason or NOT_LINKED)
        return
    end
    local on = not HelmAlertsOn(src)
    HelmSetAlerts(src, on)
    TriggerClientEvent('helm:client:alertsState', src, on)
    TriggerClientEvent('helm:client:staffNotice', src, 'Staff alerts',
        on and 'Staff alerts are on. You will be notified in game.' or 'Staff alerts are off. They still appear on the panel.')
end

RegisterNetEvent('helm:server:toggleAlerts', function() toggleAlerts(source) end)

RegisterCommand('helmalerts', function(src)
    if src == 0 then print('[helm] /helmalerts is for staff in game.') return end
    toggleAlerts(src)
end, false)

RegisterNetEvent('helm:server:action', function(data)
    local src = source
    if type(data) ~= 'table' or not ALLOWED[data.action] then return end

    local now = GetGameTimer()
    if lastAction[src] and (now - lastAction[src]) < 1000 then return end
    lastAction[src] = now

    local target = tonumber(data.target)
    if not target or not GetPlayerName(target) then
        notify(src, 'That player is no longer online.')
        return
    end

    local reason = nil
    if type(data.reason) == 'string' then reason = data.reason:sub(1, 300) end
    local hours = tonumber(data.hours)
    if hours then
        hours = math.floor(hours)
        if hours < 1 then hours = nil end
    end

    local bucket = nil
    if data.action == 'bucket' then
        bucket = math.floor(tonumber(data.bucket) or -1)
        if bucket < 0 or bucket > 60000 then notify(src, 'Routing bucket: enter a number from 0 (the main world) to 60000.') return end
    end

    if not staffOnly(src) then return end
    local res = HelmApi('POST', '/api/game/mod-action', {
        actorIdentifiers = HelmIdentifiers(src),
        action = data.action,
        targetLicense = HelmLicense(target),
        reason = reason,
        durationHours = hours,
    })

    if res.status ~= 200 or not res.data or not res.data.ok then
        local err = (res.data and res.data.error) or ('panel returned ' .. tostring(res.status))
        notify(src, 'Failed: ' .. err)
        return
    end

    local name = res.data.targetName or GetPlayerName(target)
    local staffName = staffInfo(src) and staffInfo(src).name
    if data.action == 'goto' then
        local c = GetEntityCoords(GetPlayerPed(target))
        TriggerClientEvent('helm:client:teleport', src, c.x, c.y, c.z)
        HelmTellPlayer(target, 'goto', '{who} teleported to you.', staffName)
        notify(src, 'Teleported to ' .. name)
    elseif data.action == 'spectate' then
        if target == src then notify(src, 'You cannot spectate yourself.') return end
        HelmStartSpectate(src, target)
        HelmTellPlayer(target, 'spectate', '{who} is spectating you.', staffName)
        notify(src, 'Spectating ' .. name)
    elseif data.action == 'bring' then
        local c = GetEntityCoords(GetPlayerPed(src))
        HelmRememberPosition(target)
        TriggerClientEvent('helm:client:teleport', target, c.x, c.y, c.z)
        HelmTellPlayer(target, 'bring', '{who} brought you to them.', staffName)
        notify(src, 'Brought ' .. name)
    elseif data.action == 'freeze' then
        local on = not HelmIsFrozen(target)
        HelmFreeze(target, on, staffName)
        notify(src, (on and 'Froze ' or 'Unfroze ') .. name)
    elseif data.action == 'heal' then
        HelmHeal(target, staffName)
        notify(src, 'Healed ' .. name)
    elseif data.action == 'sendback' then
        local ok, err = HelmSendBack(target, staffName)
        notify(src, ok and ('Sent ' .. name .. ' back') or ('Could not send ' .. name .. ' back: ' .. err))
    elseif data.action == 'message' then
        HelmMessage(target, reason, staffName)
        notify(src, 'Message sent to ' .. name)
    elseif data.action == 'bucket' then
        if HelmAntiCheatGrace then HelmAntiCheatGrace(target) end
        SetPlayerRoutingBucket(target, bucket)
        pcall(function() exports[GetCurrentResourceName()]:Log(src, 'custom', 'staff_bucket', ('Moved %s to routing bucket %d'):format(name, bucket)) end)
        notify(src, ('%s is now in routing bucket %d%s'):format(name, bucket, bucket == 0 and ' (the main world)' or ''))
    else
        notify(src, ('%s applied to %s (takes effect within a few seconds)'):format(data.action, name))
    end
end)

local reportCache = {}
local REPORT_ACTS = { claim = true, unclaim = true, reply = true, close = true }

local function sendReports(src)
    local res = HelmApi('POST', '/api/game/staff-reports', { actorIdentifiers = HelmIdentifiers(src), op = 'list' })
    if res.status ~= 200 or not res.data or not res.data.ok then
        local err = (res.data and res.data.error) or ('panel returned ' .. tostring(res.status))
        TriggerClientEvent('helm:client:reports', src, { error = err })
        return
    end
    local byId = {}
    for _, r in ipairs(res.data.reports or {}) do byId[r.id] = r end
    reportCache[src] = byId
    TriggerClientEvent('helm:client:reports', src, { reports = res.data.reports or {} })
end

RegisterNetEvent('helm:server:reports', function()
    local src = source
    local now = GetGameTimer()
    if lastAction[src] and (now - lastAction[src]) < 1000 then return end
    lastAction[src] = now
    if staffOnly(src) then sendReports(src) end
end)

RegisterNetEvent('helm:server:reportAction', function(data)
    local src = source
    if type(data) ~= 'table' or type(data.id) ~= 'string' then return end
    local now = GetGameTimer()
    if lastAction[src] and (now - lastAction[src]) < 1000 then return end
    lastAction[src] = now

    if data.action == 'goto' then
        local info = staffInfo(src)
        local r = reportCache[src] and reportCache[src][data.id]
        if not info or not info.caps or not info.caps['goto'] then notify(src, 'You do not have permission to teleport.') return end
        if not r or not r.here or type(r.position) ~= 'table' then notify(src, 'That report has no location on this server.') return end
        TriggerClientEvent('helm:client:teleport', src, tonumber(r.position.x) or 0, tonumber(r.position.y) or 0, tonumber(r.position.z) or 0)
        return
    end

    if not REPORT_ACTS[data.action] or not staffOnly(src) then return end
    local act = { action = data.action }
    if data.action == 'reply' then
        if type(data.text) ~= 'string' or data.text:match('^%s*$') then notify(src, 'Type a reply first.') return end
        act.text = data.text:sub(1, 300)
    elseif data.action == 'close' and type(data.text) == 'string' and not data.text:match('^%s*$') then
        act.note = data.text:sub(1, 300)
    end

    local res = HelmApi('POST', '/api/game/staff-reports', { actorIdentifiers = HelmIdentifiers(src), op = 'act', id = data.id, act = act })
    if res.status ~= 200 or not res.data or not res.data.ok then
        local err = (res.data and res.data.error) or ('panel returned ' .. tostring(res.status))
        TriggerClientEvent('helm:client:staffNotice', src, 'Report', 'Failed: ' .. err)
        return
    end
    local ref = res.data.ref or ''
    local done = ({ claim = 'claimed', unclaim = 'released', reply = 'replied to', close = 'closed' })[data.action]
    local extra = ''
    if (data.action == 'reply' or data.action == 'close') and res.data.delivered == false then extra = ' The player is offline, so they were not told in game.' end
    TriggerClientEvent('helm:client:staffNotice', src, 'Report ' .. ref, ('Report %s %s.%s'):format(ref, done, extra))
    sendReports(src)
end)

AddEventHandler('playerDropped', function() reportCache[source] = nil end)

local TOOLS = {
    noclip = { cap = 'noclip', label = 'Toggled noclip' },
    waypoint = { cap = 'goto', label = 'Teleported to waypoint' },
    fixvehicle = { cap = 'vehicles', label = 'Fixed a vehicle' },
    deletevehicle = { cap = 'vehicles', label = 'Deleted a vehicle' },
    cleanupvehicles = { cap = 'cleanup', server = function(src, c) return ('Deleted %d empty vehicles within 50 m'):format(HelmCleanupVehicles(c, 50.0)) end },
    cleanupprops = { cap = 'cleanup', server = function(src, c) return ('Deleted %d spawned props within 30 m'):format(HelmCleanupProps(c, 30.0)) end },
    revivenearby = { cap = 'reviveNearby', server = function(src, c, by) return ('Revived %d players within 30 m'):format(HelmReviveNearby(c, 30.0, by)) end },
    worldvehicles = { cap = 'cleanup', server = function() return ('Deleted %d empty vehicles across the server'):format(HelmCleanupWorld('vehicles')) end },
    worldpeds = { cap = 'cleanup', server = function() return ('Deleted %d spawned peds across the server'):format(HelmCleanupWorld('peds')) end },
    worldobjects = { cap = 'cleanup', server = function() return ('Deleted %d spawned props across the server'):format(HelmCleanupWorld('objects')) end },
    esp = { cap = 'esp', label = 'Toggled player ESP' },
}

RegisterNetEvent('helm:server:selfTool', function(tool)
    local src = source
    local t = type(tool) == 'string' and TOOLS[tool]
    if not t then return end
    local now = GetGameTimer()
    if lastAction[src] and (now - lastAction[src]) < 500 then return end
    lastAction[src] = now

    local info, reason = staffInfo(src)
    if not info then
        notify(src, reason or NOT_LINKED)
        return
    end
    if not info.caps or not info.caps[t.cap] then
        TriggerClientEvent('helm:client:staffNotice', src, 'Staff tools', 'Your panel role does not allow that.')
        return
    end
    if t.server then
        local done = t.server(src, GetEntityCoords(GetPlayerPed(src)), info.name)
        pcall(function() exports[GetCurrentResourceName()]:Log(src, 'custom', 'staff_' .. tool, done) end)
        TriggerClientEvent('helm:client:staffNotice', src, 'Clean-up', done)
        return
    end
    exports[GetCurrentResourceName()]:Log(src, 'custom', 'staff_' .. tool, t.label)
    TriggerClientEvent('helm:client:selfTool', src, tool)
end)

RegisterNetEvent('helm:server:teleportTo', function(id)
    local src = source
    if type(id) ~= 'string' then return end
    local now = GetGameTimer()
    if lastAction[src] and (now - lastAction[src]) < 1000 then return end
    lastAction[src] = now
    local info, reason = staffInfo(src)
    if not info then notify(src, reason or NOT_LINKED) return end
    if not info.caps or not info.caps['goto'] then notify(src, 'You do not have permission to teleport.') return end
    for _, t in ipairs(HelmTeleports or {}) do
        if t.id == id then
            exports[GetCurrentResourceName()]:Log(src, 'custom', 'staff_teleport', ('Teleported to %s'):format(t.label))
            TriggerClientEvent('helm:client:teleport', src, tonumber(t.x) or 0, tonumber(t.y) or 0, tonumber(t.z) or 0)
            return
        end
    end
    notify(src, 'That location is no longer on the list.')
end)

RegisterNetEvent('helm:server:spawnVehicle', function(model)
    local src = source
    if type(model) ~= 'string' or not model:match('^[%w_]+$') or #model > 40 then return end
    local now = GetGameTimer()
    if lastAction[src] and (now - lastAction[src]) < 1500 then return end
    lastAction[src] = now
    local info, reason = staffInfo(src)
    if not info then notify(src, reason or NOT_LINKED) return end
    if not info.caps or not info.caps.vehicles then notify(src, 'Your panel role does not allow spawning vehicles.') return end
    exports[GetCurrentResourceName()]:Log(src, 'custom', 'staff_spawnvehicle', ('Spawned a %s'):format(model))
    TriggerClientEvent('helm:client:spawnVehicle', src, model)
end)

RegisterNetEvent('helm:server:announce', function(text)
    local src = source
    if type(text) ~= 'string' or text:match('^%s*$') then return end
    local now = GetGameTimer()
    if lastAction[src] and (now - lastAction[src]) < 3000 then return end
    lastAction[src] = now
    local info, reason = staffInfo(src)
    if not info then notify(src, reason or NOT_LINKED) return end
    if not info.caps or not info.caps.announce then notify(src, 'Your panel role does not allow announcements.') return end
    text = text:sub(1, 300)
    TriggerClientEvent('helm:client:announce', -1, text, info.name)
    if GetResourceState('chat') == 'started' and ((Config.Notices or {}).AlsoChat ~= false) then
        TriggerClientEvent('chat:addMessage', -1, { args = { 'ANNOUNCEMENT', text } })
    end
    exports[GetCurrentResourceName()]:Log(src, 'custom', 'staff_announce', ('Announced: %s'):format(text))
    notify(src, 'Announcement sent to everyone on this server.')
end)

RegisterNetEvent('helm:server:acRecent', function()
    local src = source
    local now = GetGameTimer()
    if lastAction[src] and (now - lastAction[src]) < 1000 then return end
    lastAction[src] = now
    if not staffOnly(src) then return end
    local res = HelmApi('POST', '/api/game/anticheat/recent', { actorIdentifiers = HelmIdentifiers(src) })
    if res.status ~= 200 or not res.data or not res.data.ok then
        TriggerClientEvent('helm:client:acRecent', src, { error = (res.data and res.data.error) or ('panel returned ' .. tostring(res.status)) })
        return
    end
    local online = {}
    for _, s in ipairs(GetPlayers()) do online[HelmLicense(tonumber(s)) or ''] = tonumber(s) end
    for _, d in ipairs(res.data.detections or {}) do
        d.online = d.license and online[d.license] or nil
        d.license = nil
    end
    TriggerClientEvent('helm:client:acRecent', src, { detections = res.data.detections or {} })
end)

local function selectorCaps(src)
    local info = staffInfo(src)
    return info and info.caps and info.caps.entity and info.caps or nil
end

RegisterNetEvent('helm:server:entityCaps', function()
    local src = source
    local caps = selectorCaps(src)
    TriggerClientEvent('helm:client:entityCaps', src, caps and { use = true, delete = caps.cleanup == true, block = caps.anticheatManage == true } or { use = false })
end)

RegisterNetEvent('helm:server:entityInfo', function(netId)
    local src = source
    if not selectorCaps(src) then return end
    local ent = tonumber(netId) and NetworkGetEntityFromNetworkId(tonumber(netId)) or 0
    if not ent or ent == 0 or not DoesEntityExist(ent) then
        TriggerClientEvent('helm:client:entityInfo', src, netId, {})
        return
    end
    local function who(id)
        id = tonumber(id)
        return id and id > 0 and GetPlayerName(id) and ('[%d] %s'):format(id, GetPlayerName(id)) or nil
    end
    TriggerClientEvent('helm:client:entityInfo', src, netId, {
        owner = who(NetworkGetEntityOwner(ent)),
        firstOwner = NetworkGetFirstEntityOwner and who(NetworkGetFirstEntityOwner(ent)) or nil,
        script = GetEntityScript and GetEntityScript(ent) or nil,
        population = GetEntityPopulationType(ent),
        bucket = GetEntityRoutingBucket(ent),
    })
end)

RegisterNetEvent('helm:server:entityDelete', function(netId)
    local src = source
    local caps = selectorCaps(src)
    if not caps or not caps.cleanup then notify(src, 'Your panel role does not allow deleting entities.') return end
    local ent = tonumber(netId) and NetworkGetEntityFromNetworkId(tonumber(netId)) or 0
    if not ent or ent == 0 or not DoesEntityExist(ent) then notify(src, 'That entity no longer exists.') return end
    if GetEntityType(ent) == 1 and IsPedAPlayer(ent) then notify(src, 'That is a player. Use kick instead.') return end
    local model = GetEntityModel(ent)
    DeleteEntity(ent)
    exports[GetCurrentResourceName()]:Log(src, 'custom', 'staff_entitydelete', ('Deleted an entity (model %s)'):format(tostring(model)))
    notify(src, 'Entity deleted.')
end)

RegisterNetEvent('helm:server:entityBlock', function(model, entityType, label)
    local src = source
    model, entityType = tonumber(model), tonumber(entityType)
    if not model or not entityType or entityType < 1 or entityType > 3 then return end
    local now = GetGameTimer()
    if lastAction[src] and (now - lastAction[src]) < 2000 then return end
    lastAction[src] = now
    if not staffOnly(src) then return end
    local res = HelmApi('POST', '/api/game/anticheat/block-model', {
        actorIdentifiers = HelmIdentifiers(src), model = math.floor(model), entityType = math.floor(entityType),
        label = type(label) == 'string' and label:sub(1, 60) or nil,
    })
    if res.status ~= 200 or not res.data or not res.data.ok then
        notify(src, 'Could not block that model: ' .. ((res.data and res.data.error) or ('panel returned ' .. tostring(res.status))))
        return
    end
    notify(src, res.data.existing and ('That model is already blocked by the rule "%s".'):format(res.data.name) or ('Security rule "%s" deployed. The model can no longer be spawned.'):format(res.data.name))
end)
