
local queue = {}
local loading = {}
local leftAt = {}
local LOADING_HOLD = 180

local function enabled() return Config.Queue and Config.Queue.Enabled end

-- Players with a free slot still see the card (with the ConnectCards links) for a few seconds before joining.
local function letIn(deferrals)
    local card = Config.Queue and Config.Queue.Card
    if not card then return deferrals.done() end
    local ok = pcall(function()
        deferrals.presentCard(HelmConnectCard({
            title = 'Connecting', headline = 'Joining the server', color = 'good',
            sub = card.Message,
        }), function() end)
    end)
    if not ok then return deferrals.done() end
    SetTimeout((card.Seconds or 5) * 1000, function() deferrals.done() end)
end

local function hasGrace(license, now)
    local t = leftAt[license]
    return t ~= nil and now - t <= (Config.Queue.RejoinMinutes or 15) * 60
end

local function before(a, b, now)
    local ga, gb = hasGrace(a.license, now), hasGrace(b.license, now)
    if ga ~= gb then return ga end
    if a.priority ~= b.priority then return a.priority > b.priority end
    return a.joinedAt < b.joinedAt
end

local function freeSlots(now)
    local holding = 0
    for license, t in pairs(loading) do
        if now - t > LOADING_HOLD then loading[license] = nil else holding = holding + 1 end
    end
    return GetConvarInt('sv_maxclients', 48) - #GetPlayers() - holding
end

local function step()
    local now = os.time()
    for i = #queue, 1, -1 do
        if not GetPlayerName(queue[i].src) then table.remove(queue, i) end
    end
    table.sort(queue, function(a, b) return before(a, b, now) end)

    local free = freeSlots(now)
    while free > 0 and #queue > 0 do
        local e = table.remove(queue, 1)
        loading[e.license] = now
        leftAt[e.license] = nil
        letIn(e.deferrals)
        free = free - 1
    end

    local card = Config.Queue.Card
    for i, e in ipairs(queue) do
        local why = hasGrace(e.license, now) and 'Reconnect priority: you are at the front.'
            or (e.priority > 0 and ('Priority: %d points.'):format(e.priority))
            or (card and card.Message) or 'Subscribers skip ahead of the queue.'
        local waited = math.floor((now - e.joinedAt) / 60)
        local plain = ('Server full. You are %d of %d in the queue (waiting %d min). %s'):format(i, #queue, waited, why)
        if not (card and pcall(function()
            e.deferrals.presentCard(HelmConnectCard({
                title = 'Server full', headline = ('#%d'):format(i), color = 'accent', size = 'extraLarge',
                sub = ('of %d in the queue'):format(#queue),
                facts = { { title = 'Waiting', value = ('%d min'):format(waited) }, { title = 'Status', value = why } },
            }), function() end)
        end)) then
            e.deferrals.update(plain)
        end
    end
end

function HelmQueueJoin(src, license, priority, deferrals)
    if not enabled() or not license then return letIn(deferrals) end
    for _, e in ipairs(queue) do
        if e.license == license then
            e.src, e.deferrals, e.priority = src, deferrals, priority or 0
            return step()
        end
    end
    queue[#queue + 1] = { src = src, license = license, priority = priority or 0, joinedAt = os.time(), deferrals = deferrals }
    step()
end

function HelmQueueSize() return #queue end

AddEventHandler('playerJoining', function()
    local license = HelmLicense(source)
    if license then loading[license] = nil end
end)

AddEventHandler('playerDropped', function()
    local license = HelmLicense(source)
    if not license then return end
    loading[license] = nil
    leftAt[license] = os.time()
end)

CreateThread(function()
    while true do
        Wait(1000)
        if enabled() then
            step()
            local now = os.time()
            for license in pairs(leftAt) do
                if not hasGrace(license, now) then leftAt[license] = nil end
            end
        end
    end
end)
