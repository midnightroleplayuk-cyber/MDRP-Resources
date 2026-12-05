Presentation = {}

local active = {}
local lastUse = {}
local loopRunning = false

local function inRange(a, b, maxDist)
    if GetPlayerRoutingBucket(a) ~= GetPlayerRoutingBucket(b) then return false end
    local pa, pb = GetPlayerPed(a), GetPlayerPed(b)
    if pa == 0 or pb == 0 then return false end
    return #(GetEntityCoords(pa) - GetEntityCoords(pb)) <= maxDist
end

local function presenterName(p)
    return ('%s %s. %s'):format(p.rankShort or p.rank, p.firstName:sub(1, 1), p.lastName)
end

local function syncViewers(src, pres)
    local dist = Config.Presentation.distance
    for _, id in ipairs(GetPlayers()) do
        id = tonumber(id)
        if id ~= src then
            local near = inRange(src, id, dist)
            if near and not pres.viewers[id] then
                pres.viewers[id] = true
                TriggerClientEvent('RSVX_EmergencyID:client:show', id, src, pres.payload, false, pres.remaining(), presenterName(pres.payload))
            elseif not near and pres.viewers[id] then
                pres.viewers[id] = nil
                TriggerClientEvent('RSVX_EmergencyID:client:hide', id, src)
            end
        end
    end
end

local function startLoop()
    if loopRunning then return end
    loopRunning = true
    CreateThread(function()
        while next(active) do
            local now = GetGameTimer()
            for src, pres in pairs(active) do
                if now >= pres.endsAt or not GetPlayerName(src) then
                    Presentation.stop(src)
                else
                    syncViewers(src, pres)
                end
            end
            Wait(Config.Presentation.rangeCheckInterval)
        end
        loopRunning = false
    end)
end

function Presentation.isActive(src)
    return active[src] ~= nil
end

function Presentation.start(src, deptKey)
    local now = GetGameTimer()
    if lastUse[src] and now - lastUse[src] < Config.Presentation.cooldown * 1000 then
        return false, 'Please wait before presenting again.'
    end

    local payload, reason = Identity.build(src, deptKey)
    if not payload then return false, reason end

    lastUse[src] = now
    local durationMs = Config.Presentation.duration * 1000
    local pres = { payload = payload, viewers = {}, endsAt = now + durationMs }
    pres.remaining = function() return math.max(0, pres.endsAt - GetGameTimer()) end
    active[src] = pres

    TriggerClientEvent('RSVX_EmergencyID:client:show', src, src, payload, true, durationMs, presenterName(payload))
    syncViewers(src, pres)
    startLoop()
    Utils.debug(('presentation started by %s (%s)'):format(src, deptKey))
    return true
end

function Presentation.stop(src)
    local pres = active[src]
    if not pres then return end
    active[src] = nil
    for id in pairs(pres.viewers) do
        TriggerClientEvent('RSVX_EmergencyID:client:hide', id, src)
    end
    if GetPlayerName(src) then
        TriggerClientEvent('RSVX_EmergencyID:client:hide', src, src)
    end
end

function Presentation.stopAll()
    for src in pairs(active) do Presentation.stop(src) end
end

RegisterNetEvent('RSVX_EmergencyID:server:cancel', function()
    Presentation.stop(source)
end)

AddEventHandler('playerDropped', function()
    local src = source
    Presentation.stop(src)
    lastUse[src] = nil
    for _, pres in pairs(active) do pres.viewers[src] = nil end
end)

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() then Presentation.stopAll() end
end)

local function onJobChange(src)
    local pres = active[src]
    if not pres then return end
    local payload = Identity.build(src, pres.payload.dept)
    if not payload then return Presentation.stop(src) end
    pres.payload = payload
    TriggerClientEvent('RSVX_EmergencyID:client:update', src, src, payload)
    for id in pairs(pres.viewers) do
        TriggerClientEvent('RSVX_EmergencyID:client:update', id, src, payload)
    end
end
Presentation.refresh = onJobChange

AddEventHandler('QBCore:Server:OnJobUpdate', function(src) onJobChange(src) end)
AddEventHandler('QBCore:Server:SetDuty', function(src) onJobChange(src) end)
