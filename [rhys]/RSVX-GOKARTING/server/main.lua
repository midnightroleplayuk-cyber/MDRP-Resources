local RES = GetCurrentResourceName()

-- the active track; replaced by applyTrack() when an admin switches tracks
local geo, gates, G, grid, sectorEnd

local placement = nil
local session = nil
local lastQuali = nil -- citizenids in qualifying order
local sessionSeq = 0
local dirty = false
local panelDirty = false
local panelViewers = {}

-- ---------------------------------------------------------------------------
-- helpers
-- ---------------------------------------------------------------------------

local function notify(src, msg, kind)
    TriggerClientEvent('ox_lib:notify', src, { title = 'Karting', description = msg, type = kind or 'inform' })
end

local function isAdmin(src)
    return IsPlayerAceAllowed(src, Config.AdminAce)
end

local function isMarshal(src)
    if isAdmin(src) or IsPlayerAceAllowed(src, Config.Marshal.ace) then return true end
    local player = exports.qbx_core:GetPlayer(src)
    local job = player and player.PlayerData.job
    if not job then return false end
    local min = Config.Marshal.jobs[job.name]
    return min ~= nil and ((job.grade and job.grade.level) or 0) >= min
end

local function clamp(v, lo, hi, default)
    v = tonumber(v) or default
    if v < lo then return lo end
    if v > hi then return hi end
    return math.floor(v)
end

local function loadPlacement()
    -- fixed layouts are already in world coordinates
    if Config.Track.fixed then return { x = 0.0, y = 0.0, z = 0.0, h = 0.0 } end
    local data = Store.get('placement:' .. Config.Track.id)
    if type(data) == 'table' and data.x and data.h then return data end
    return Config.Track.placement
end

-- sign-on point moved in game with /kartdesk, kept per layout
local desk
-- hand edits made in the track editor, kept per track: grid slots, tyre stacks removed and added
local edits

local function applyTrack(layout, newEdits)
    if Config.Track and Config.Track.id ~= layout.id then lastQuali = nil end
    Config.Track = layout
    geo = Geometry.build(layout)
    gates = Geometry.gates(geo, layout.gates)
    G = #gates
    edits = newEdits or { grid = {}, removed = {}, added = {} }
    local stored = not newEdits and Store.get('edits:' .. layout.id)
    if type(stored) == 'table' then
        edits.grid, edits.removed, edits.added = stored.grid or {}, stored.removed or {}, stored.added or {}
    end
    -- a hand-placed grid replaces the automatic one, and sets how many karts can race
    if #edits.grid > 0 then
        grid = {}
        for i, g in ipairs(edits.grid) do grid[i] = { x = g[1], y = g[2], z = g[3], tx = g[4], ty = g[5] } end
    else
        grid = Geometry.grid(geo, Config.Karts.max, layout)
    end
    sectorEnd = { math.floor(G / 3) + 1, math.floor(2 * G / 3) + 1 }
    placement = loadPlacement()

    local d = Store.get('desk:' .. layout.id)
    desk = (type(d) == 'table' and d.x and d.h) and d or nil
end

-- start on the config track; once the saved data has loaded, switch to the track
-- that was active and tell any players already connected
applyTrack(Config.Track)
Store.onReady(function()
    Tracks.load()
    local id = Tracks.activeId()
    applyTrack((id and Tracks.get(id)) or Config.Track)
    TriggerClientEvent('rsvx_karting:layout', -1, { layout = Config.Track, placement = placement, desk = desk, edits = edits })
end)

local function layoutPayload()
    return { layout = Config.Track, placement = placement, desk = desk, edits = edits }
end

local function ordered(s)
    local rows = {}
    for _, d in pairs(s.drivers) do rows[#rows + 1] = d end

    if s.mode == 'race' then
        table.sort(rows, function(a, b)
            if a.dsq ~= b.dsq then return b.dsq end
            if a.progress ~= b.progress then return a.progress > b.progress end
            if a.progressAt ~= b.progressAt then return a.progressAt < b.progressAt end
            return a.no < b.no
        end)
    else
        table.sort(rows, function(a, b)
            if a.dsq ~= b.dsq then return b.dsq end
            if a.best and b.best and a.best ~= b.best then return a.best < b.best end
            if (a.best ~= nil) ~= (b.best ~= nil) then return a.best ~= nil end
            return a.no < b.no
        end)
    end
    return rows
end

local function snapshot()
    local s = session
    if not s then return nil end

    local rows, list = {}, ordered(s)
    local leader = list[1]
    for i = 1, #list do
        local d = list[i]
        local gap
        if i > 1 and not d.dsq then
            if s.mode == 'race' then
                local behind = leader.progress - d.progress
                if behind >= G then
                    gap = { laps = math.floor(behind / G) }
                elseif d.progress > 0 and s.progressTimes[d.progress] then
                    gap = { ms = d.progressAt - s.progressTimes[d.progress] }
                end
            elseif d.best and leader.best then
                gap = { ms = d.best - leader.best }
            end
        end
        rows[i] = {
            src = d.src, no = d.no, name = d.name, laps = d.laps,
            best = d.best, last = d.last, gap = gap, fin = d.finished, dsq = d.dsq,
        }
    end

    return {
        id = s.id, mode = s.mode, label = Config.Modes[s.mode].label, state = s.state, flag = s.flag,
        laps = s.mode == 'race' and s.laps or nil,
        minutes = Config.Modes[s.mode].timed and math.floor(s.duration / 60000) or nil,
        host = s.owner, hostName = s.ownerName, collisions = s.collisions, gridFromQuali = s.gridFromQuali,
        max = #grid,
        remaining = s.endsAt and s.flag ~= 'red' and math.max(0, s.endsAt - GetGameTimer()) or nil,
        paused = s.flag == 'red',
        rows = rows,
    }
end

local function audience(s)
    local out = {}
    for src in pairs(s.drivers) do out[src] = true end
    for src in pairs(s.watchers) do out[src] = true end
    return out
end

local function emit(s, event, ...)
    for src in pairs(audience(s)) do TriggerClientEvent(event, src, ...) end
end

local function sendKartList(s)
    local ids = {}
    for _, d in pairs(s.drivers) do
        if d.netId then ids[#ids + 1] = d.netId end
    end
    for src in pairs(s.drivers) do
        TriggerClientEvent('rsvx_karting:karts', src, ids, not s.collisions)
    end
end

local function removeKart(d)
    local veh = d.kart and DoesEntityExist(d.kart) and d.kart or nil
    if d.plate then pcall(Config.RemoveKeys, d.src, veh, d.plate) end
    if veh then DeleteEntity(veh) end
    d.kart, d.netId, d.plate = nil, nil, nil
end

local function closeSession(reason)
    local s = session
    if not s then return end
    session = nil
    panelDirty = true
    for src, d in pairs(s.drivers) do
        removeKart(d)
        TriggerClientEvent('rsvx_karting:release', src)
    end
    for src in pairs(audience(s)) do
        TriggerClientEvent('rsvx_karting:standings', src, nil)
        if reason then notify(src, reason) end
    end
end

local function allDone(s)
    for _, d in pairs(s.drivers) do
        if not d.finished and not d.dsq then return false end
    end
    return true
end

local function finalize(s)
    if session ~= s or s.state == 'results' then return end
    s.state = 'results'

    local list, rows = ordered(s), {}
    for i = 1, #list do
        local d = list[i]
        rows[i] = { pos = i, no = d.no, name = d.name, laps = d.laps, best = d.best, dsq = d.dsq, src = d.src }
        if d.best and d.bestSectors then
            Records.save(Config.Track.id, d.cid, d.name, d.best, d.bestSectors, s.mode)
        end
    end

    if s.mode == 'qualifying' then
        lastQuali = {}
        for i = 1, #list do lastQuali[i] = list[i].cid end
    end

    emit(s, 'rsvx_karting:results', { mode = s.mode, label = Config.Modes[s.mode].label, rows = rows })
    SetTimeout(Config.ResultsHoldMs, function()
        if session == s then closeSession() end
    end)
end

local function chequered(s)
    if s.state ~= 'green' then return end
    s.state = 'chequered'
    s.deadline = GetGameTimer() + Config.FinishGraceMs
    emit(s, 'rsvx_karting:flag', 'chequered')
    dirty = true
end

local function finishDriver(s, d)
    d.finished = true
    TriggerClientEvent('rsvx_karting:finished', d.src)
    if allDone(s) then finalize(s) end
end

-- ---------------------------------------------------------------------------
-- karts
-- ---------------------------------------------------------------------------

local function spawnKart(s, d, slot, go)
    local g = grid[slot]
    local x, y = Geometry.toWorld(placement, g.x, g.y)
    local h = Geometry.headingForward(placement, g.tx, g.ty)
    local models = Config.Karts.models
    for _, pack in ipairs(Config.Karts.packs or {}) do
        if GetResourceState(pack.resource) == 'started' then models = pack.models break end
    end
    local model = models[(slot - 1) % #models + 1]

    local veh = CreateVehicleServerSetter(joaat(model), 'automobile', x, y, placement.z + g.z + 0.35, h)
    local tries = 0
    while not DoesEntityExist(veh) and tries < 60 do
        Wait(50)
        tries = tries + 1
    end
    if not DoesEntityExist(veh) then
        notify(d.src, 'Your kart failed to spawn.', 'error')
        return false
    end

    -- full 8 characters so key scripts never compare a padded plate against a trimmed one
    local plate = ('KART%04d'):format(d.no)
    SetVehicleNumberPlateText(veh, plate)
    if Config.Karts.fuelStateBag then
        Entity(veh).state:set(Config.Karts.fuelStateBag, 100.0, true)
    end
    Entity(veh).state:set('rsvxKart', d.no, true)

    d.kart, d.netId, d.slot, d.plate = veh, NetworkGetNetworkIdFromEntity(veh), slot, plate
    local ok, err = pcall(Config.GiveKeys, d.src, veh, plate)
    if not ok then print(('^3[RSVX_GoKarting] keys for %s failed: %s^0'):format(plate, err)) end

    TriggerClientEvent('rsvx_karting:seat', d.src, d.netId, {
        no = d.no, mode = s.mode, label = Config.Modes[s.mode].label, laps = s.laps, go = go or false,
        flag = s.flag, cap = s.cap, slot = slot,
    })
    return true
end

local function newDriver(s, src)
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return nil end
    local info = player.PlayerData.charinfo or {}

    local used = {}
    for _, d in pairs(s.drivers) do used[d.no] = true end
    local no
    for i = 1, #grid do
        if not used[i] then no = i break end
    end
    if not no then return nil end

    return {
        src = src, cid = player.PlayerData.citizenid,
        name = ((info.firstname or 'Driver') .. ' ' .. (info.lastname or '')):sub(1, 60),
        no = no, joinedAt = GetGameTimer(),
        laps = 0, nextGate = 1, progress = 0, progressAt = 0,
        bestS = {}, cur = {}, finished = false, dsq = false,
    }
end

local function hasKartOnTrack(s)
    for _, d in pairs(s.drivers) do
        if d.kart then return true end
    end
    return false
end

--- Called whenever a kart leaves: closes or classifies a session nobody is driving in.
local function settle(s)
    if session ~= s then return end
    local running = s.state == 'green' or s.state == 'chequered'
    if running and not hasKartOnTrack(s) then
        closeSession('The session ended: no drivers left on track.')
    elseif s.state == 'chequered' and allDone(s) then
        finalize(s)
    else
        sendKartList(s)
    end
end

--- The host walked away: pass the session to the longest-waiting driver, or close an empty lobby.
--- A marshal who is still connected keeps a session they are running from the pit wall.
local function handOver(s, src, gone)
    if s.owner ~= src then return end
    if not gone and isMarshal(src) then return end

    local nextHost
    for _, d in pairs(s.drivers) do
        if not nextHost or d.joinedAt < nextHost.joinedAt then nextHost = d end
    end

    if nextHost then
        s.owner, s.ownerName = nextHost.src, nextHost.name
        notify(nextHost.src, 'You are now the host of this session.', 'inform')
    elseif s.state == 'lobby' then
        closeSession('The session was closed: the host left.')
    end
end

local function dropDriver(src, quiet)
    local s = session
    local d = s and s.drivers[src]
    if not d then return end
    removeKart(d)
    s.drivers[src] = nil
    if not quiet then TriggerClientEvent('rsvx_karting:release', src) end
    dirty = true

    settle(s)
    if session == s then handOver(s, src, quiet) end
end

-- ---------------------------------------------------------------------------
-- timing
-- ---------------------------------------------------------------------------

local function sectorDone(s, d, k, t)
    local ms = t - d.secStart
    d.secStart = t
    d.cur[k] = ms

    local class = 'no'
    if not s.bestS[k] or ms < s.bestS[k] then
        s.bestS[k] = ms
        class = 'sb'
    elseif not d.bestS[k] or ms < d.bestS[k] then
        class = 'pb'
    end
    if not d.bestS[k] or ms < d.bestS[k] then d.bestS[k] = ms end

    TriggerClientEvent('rsvx_karting:sector', d.src, k, ms, class)
end

local function lapDone(s, d, t, now)
    local lapMs, serverMs = t - d.lapStart, now - d.lapStartSv
    local trusted = math.abs(lapMs - serverMs) <= 2000
    if not trusted then lapMs = serverMs end

    sectorDone(s, d, 3, t)
    d.laps = d.laps + 1

    if lapMs < (Config.Track.minLapMs or Config.MinLapMs) then
        TriggerClientEvent('rsvx_karting:lap', d.src, { no = d.laps, invalid = true })
        return
    end

    d.last = lapMs
    local pb = not d.best or lapMs < d.best
    if pb then
        d.best = lapMs
        d.bestSectors = trusted and { d.cur[1], d.cur[2], d.cur[3] } or {}
    end
    local sb = not s.bestLap or lapMs < s.bestLap
    if sb then s.bestLap = lapMs end

    TriggerClientEvent('rsvx_karting:lap', d.src, { no = d.laps, ms = lapMs, pb = pb, sb = sb, best = d.best })
end

RegisterNetEvent('rsvx_karting:gate', function(idx, t)
    local src = source
    local s = session
    if not s or (s.state ~= 'green' and s.state ~= 'chequered') then return end
    local d = s.drivers[src]
    if not d or d.finished or d.dsq or not d.kart then return end
    if type(idx) ~= 'number' or type(t) ~= 'number' then return end

    if idx ~= d.nextGate then
        TriggerClientEvent('rsvx_karting:resync', src, d.nextGate)
        return
    end

    local g = gates[idx]
    local gx, gy = Geometry.toWorld(placement, g.x, g.y)
    local pos = GetEntityCoords(GetPlayerPed(src))
    if #(vector2(pos.x, pos.y) - vector2(gx, gy)) > geo.maxWidth + 12.0 then
        TriggerClientEvent('rsvx_karting:resync', src, d.nextGate)
        return
    end

    local now = GetGameTimer()
    d.nextGate = idx % G + 1

    if idx == 1 then
        if d.lapStart then lapDone(s, d, t, now) end
        d.lapStart, d.lapStartSv, d.secStart, d.cur = t, now, t, {}
        TriggerClientEvent('rsvx_karting:lapstart', src, d.laps + 1)
    elseif d.lapStart and (idx == sectorEnd[1] or idx == sectorEnd[2]) then
        sectorDone(s, d, idx == sectorEnd[1] and 1 or 2, t)
    end

    d.progress = d.progress + 1
    d.progressAt = now
    if not s.progressTimes[d.progress] then s.progressTimes[d.progress] = now end
    dirty = true

    if idx == 1 then
        if s.state == 'chequered' then
            finishDriver(s, d)
        elseif s.mode == 'race' and d.laps >= s.laps then
            chequered(s)
            finishDriver(s, d)
        end
    end
end)

-- ---------------------------------------------------------------------------
-- session control
-- ---------------------------------------------------------------------------

local function goGreen(s)
    if session ~= s then return end
    s.state = 'green'
    s.startedAt = GetGameTimer()
    if Config.Modes[s.mode].timed then s.endsAt = s.startedAt + s.duration end
    emit(s, 'rsvx_karting:green')
    dirty = true
end

local function startSession(s)
    s.state = 'grid'

    local order = {}
    for _, d in pairs(s.drivers) do order[#order + 1] = d end
    local rank = {}
    if s.mode == 'race' and s.gridFromQuali and lastQuali then
        for i, cid in ipairs(lastQuali) do rank[cid] = i end
    end
    table.sort(order, function(a, b)
        local ra, rb = rank[a.cid] or 999, rank[b.cid] or 999
        if ra ~= rb then return ra < rb end
        return a.joinedAt < b.joinedAt
    end)

    for slot, d in ipairs(order) do
        if session ~= s then return end
        if not spawnKart(s, d, slot, false) then dropDriver(d.src) end
    end
    if session ~= s then return end
    if not hasKartOnTrack(s) then return closeSession('The session was cancelled: no karts could be spawned.') end
    sendKartList(s)
    dirty = true

    Wait(3500)
    if session ~= s then return end

    if s.mode == 'race' then
        for n = 1, 5 do
            emit(s, 'rsvx_karting:lights', n)
            Wait(1000)
            if session ~= s then return end
        end
        Wait(math.random(700, 2400))
    else
        emit(s, 'rsvx_karting:lights', 0)
        Wait(1500)
    end
    goGreen(s)
end

local function joinSession(src)
    local s = session
    if not s then return notify(src, 'No session is open.', 'error') end
    if s.drivers[src] then return end

    local late = s.state == 'green' and (s.mode == 'timetrial' or s.mode == 'practice')
    if s.state ~= 'lobby' and not late then
        return notify(src, 'This session has already started.', 'error')
    end

    local d = newDriver(s, src)
    if not d then return notify(src, 'The grid is full.', 'error') end
    s.drivers[src] = d
    dirty = true

    if late then
        if spawnKart(s, d, d.no, true) then
            sendKartList(s)
        else
            dropDriver(src)
        end
    end
end

RegisterNetEvent('rsvx_karting:open', function(o)
    local src = source
    if type(o) ~= 'table' or not Config.Modes[o.mode] then return end
    if session then return notify(src, 'There is already a session on track.', 'error') end
    if not placement then return notify(src, 'The track has not been placed yet.', 'error') end

    local marshal = isMarshal(src)
    if not marshal and not Config.PlayersCanHost then
        return notify(src, 'Only a marshal can open a session.', 'error')
    end

    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end
    local info = player.PlayerData.charinfo or {}

    local mode = o.mode
    local cfg = Config.Modes[mode]
    sessionSeq = sessionSeq + 1
    session = {
        id = sessionSeq, mode = mode, state = 'lobby', flag = 'green',
        owner = src, ownerName = ((info.firstname or 'Driver') .. ' ' .. (info.lastname or '')):sub(1, 60),
        drivers = {}, watchers = {},
        laps = clamp(o.laps, 1, 50, cfg.laps or 8),
        duration = clamp(o.minutes, 1, 30, cfg.minutes or 5) * 60000,
        gridFromQuali = o.gridFromQuali and lastQuali ~= nil,
        collisions = mode ~= 'timetrial' and o.collisions ~= false,
        progressTimes = {}, bestS = {}, openedAt = GetGameTimer(),
    }

    if mode == 'timetrial' then
        session.state = 'green'
        session.startedAt = GetGameTimer()
        session.endsAt = session.startedAt + (cfg.maxMinutes or 20) * 60000
    end
    dirty = true

    -- the host drives unless a marshal chose to run it from the pit wall
    if not (marshal and o.spectate) then joinSession(src) end
end)

RegisterNetEvent('rsvx_karting:join', function()
    joinSession(source)
end)

RegisterNetEvent('rsvx_karting:leave', function()
    dropDriver(source)
end)

RegisterNetEvent('rsvx_karting:start', function()
    local src = source
    local s = session
    if not s or s.state ~= 'lobby' then return end
    if s.owner ~= src and not isMarshal(src) then return notify(src, 'Only the host can start the session.', 'error') end
    if next(s.drivers) == nil then return notify(src, 'Nobody has signed on yet.', 'error') end
    startSession(s)
end)

RegisterNetEvent('rsvx_karting:flag', function(flag)
    local src = source
    local s = session
    if not s or not isMarshal(src) then return end
    if flag ~= 'green' and flag ~= 'yellow' and flag ~= 'red' then return end
    if s.state ~= 'green' or s.flag == flag then return end

    local now = GetGameTimer()
    if flag == 'red' then
        s.redSince = now
    elseif s.flag == 'red' and s.redSince then
        if s.endsAt then s.endsAt = s.endsAt + (now - s.redSince) end -- the clock stops under red
        s.redSince = nil
    end

    s.flag = flag
    emit(s, 'rsvx_karting:flag', flag)
    dirty = true
end)

RegisterNetEvent('rsvx_karting:cap', function(kmh)
    local src = source
    local s = session
    if not s or not isMarshal(src) then return end
    kmh = tonumber(kmh) or 0
    s.cap = kmh >= 10 and math.min(kmh, Config.Karts.maxSpeedKmh) or nil
    for dsrc in pairs(s.drivers) do TriggerClientEvent('rsvx_karting:cap', dsrc, s.cap) end
    notify(src, s.cap and ('Karts limited to %d km/h.'):format(s.cap) or 'Speed limit lifted.')
end)

RegisterNetEvent('rsvx_karting:blackflag', function(target, warnOnly)
    local src = source
    local s = session
    if not s or not isMarshal(src) then return end
    local d = s.drivers[tonumber(target) or -1]
    if not d or d.dsq then return end

    if warnOnly then
        TriggerClientEvent('rsvx_karting:warning', d.src)
        return notify(src, ('Kart %d has been shown the warning flag.'):format(d.no))
    end

    d.dsq = true
    TriggerClientEvent('rsvx_karting:blackflag', d.src)
    notify(src, ('Kart %d black-flagged.'):format(d.no))
    dirty = true

    SetTimeout(4000, function()
        if session ~= s or s.drivers[d.src] ~= d then return end
        removeKart(d)
        TriggerClientEvent('rsvx_karting:release', d.src)
        settle(s)
    end)
end)

RegisterNetEvent('rsvx_karting:finish', function()
    local src = source
    local s = session
    if not s then return end
    if s.owner ~= src and not isMarshal(src) then return end

    if s.state == 'lobby' or s.state == 'grid' then
        closeSession('The session was cancelled.')
    elseif s.state == 'green' then
        if s.mode == 'timetrial' then finalize(s) else chequered(s) end
    end
end)

RegisterNetEvent('rsvx_karting:abort', function()
    if session and isMarshal(source) then closeSession('The session was stopped by a marshal.') end
end)

RegisterNetEvent('rsvx_karting:watch', function(on)
    local s = session
    if not s then return end
    s.watchers[source] = on and true or nil
    TriggerClientEvent('rsvx_karting:standings', source, on and snapshot() or nil)
end)

-- ---------------------------------------------------------------------------
-- placement, state, records
-- ---------------------------------------------------------------------------

RegisterNetEvent('rsvx_karting:savePlacement', function(pl)
    local src = source
    if not isAdmin(src) then return end
    if Config.Track.fixed then return notify(src, 'This layout has a fixed position.', 'error') end
    if session then return notify(src, 'Close the running session before moving the track.', 'error') end

    if pl == false then
        placement = nil
    else
        if type(pl) ~= 'table' then return end
        local x, y, z, h = tonumber(pl.x), tonumber(pl.y), tonumber(pl.z), tonumber(pl.h)
        if not (x and y and z and h) then return end
        placement = { x = x, y = y, z = z, h = h % 360.0 }
    end

    Store.set('placement:' .. Config.Track.id, placement)
    TriggerClientEvent('rsvx_karting:placement', -1, placement)
    panelDirty = true
    notify(src, placement and 'Track placed.' or 'Track removed.', 'success')
end)

local function stateFor(src)
    local s = session
    return {
        placement = placement,
        desk = desk,
        session = snapshot(),
        joined = s ~= nil and s.drivers[src] ~= nil,
        owner = s ~= nil and s.owner == src,
        marshal = isMarshal(src),
        admin = isAdmin(src),
        hasQuali = lastQuali ~= nil,
        track = { id = Config.Track.id, label = Config.Track.label or Config.Track.id, custom = Config.Track.custom or false },
        canHost = Config.PlayersCanHost or isMarshal(src),
    }
end

RegisterNetEvent('rsvx_karting:saveDesk', function(pos)
    local src = source
    if not isAdmin(src) then return notify(src, 'You need the karting admin permission for that.', 'error') end
    if pos == false then
        desk = nil
    else
        if type(pos) ~= 'table' then return end
        local x, y, z, h = tonumber(pos.x), tonumber(pos.y), tonumber(pos.z), tonumber(pos.h)
        if not (x and y and z and h) then return end
        desk = { x = x, y = y, z = z, h = h % 360.0 }
    end
    Store.set('desk:' .. Config.Track.id, desk)
    TriggerClientEvent('rsvx_karting:desk', -1, desk)
    notify(src, desk and 'Sign-on point moved here.' or 'Sign-on point reset to the layout default.', 'success')
end)

lib.callback.register('rsvx_karting:state', function(src)
    return stateFor(src)
end)

-- players with the race control screen open get pushed every change
RegisterNetEvent('rsvx_karting:panel', function(open)
    panelViewers[source] = open and true or nil
end)

-- ---------------------------------------------------------------------------
-- tracks: switching, the in-game creator, deleting
-- ---------------------------------------------------------------------------

lib.callback.register('rsvx_karting:layout', function()
    return layoutPayload()
end)

lib.callback.register('rsvx_karting:tracks', function()
    return { list = Tracks.list(), active = Config.Track.id }
end)

local function activate(id, src)
    local layout = Tracks.get(id)
    if not layout then return notify(src, 'That track no longer exists.', 'error') end
    if session then return notify(src, 'Wait for the running session to finish first.', 'error') end
    applyTrack(layout)
    Tracks.setActive(id)
    TriggerClientEvent('rsvx_karting:layout', -1, layoutPayload())
    panelDirty = true
    notify(src, ('%s is now the active track.'):format(layout.label or id), 'success')
end

local function num(v, lim) v = tonumber(v); return v and math.abs(v) <= lim and v or nil end

RegisterNetEvent('rsvx_karting:saveEdits', function(e)
    local src = source
    if not isAdmin(src) or type(e) ~= 'table' then return end
    if session and type(e.grid) == 'table' then return notify(src, 'Wait for the running session to finish before changing the grid.', 'error') end

    local out = { grid = edits.grid, removed = edits.removed, added = edits.added }
    if type(e.grid) == 'table' then
        out.grid = {}
        for _, g in ipairs(e.grid) do
            local x, y, z, tx, ty = num(g[1], 12000), num(g[2], 12000), num(g[3], 2000), num(g[4], 1.01), num(g[5], 1.01)
            if x and y and z and tx and ty and #out.grid < 24 then out.grid[#out.grid + 1] = { x, y, z, tx, ty } end
        end
    end
    if type(e.removed) == 'table' then
        out.removed = {}
        for _, r in ipairs(e.removed) do
            local x, y = num(r[1], 12000), num(r[2], 12000)
            if x and y and #out.removed < 5000 then out.removed[#out.removed + 1] = { x, y } end
        end
    end
    if type(e.added) == 'table' then
        out.added = {}
        for _, a in ipairs(e.added) do
            local x, y, z, h = num(a[1], 12000), num(a[2], 12000), num(a[3], 2000), num(a[4], 720)
            if x and y and z and h and #out.added < 2000 then out.added[#out.added + 1] = { x, y, z, h } end
        end
    end

    Store.set('edits:' .. Config.Track.id, out)
    applyTrack(Config.Track, out)
    TriggerClientEvent('rsvx_karting:layout', -1, layoutPayload())
    panelDirty = true
    notify(src, 'Track changes saved.', 'success')
end)

RegisterNetEvent('rsvx_karting:setTrack', function(id)
    local src = source
    if not isAdmin(src) or type(id) ~= 'string' then return end
    activate(id, src)
end)

RegisterNetEvent('rsvx_karting:deleteTrack', function(id)
    local src = source
    if not isAdmin(src) or type(id) ~= 'string' then return end
    if id == Config.Track.id then return notify(src, 'Switch to another track before deleting this one.', 'error') end
    if Tracks.delete(id) then
        notify(src, 'Track deleted. Its lap records are kept.', 'success')
    else
        notify(src, 'Only tracks made with the track creator can be deleted.', 'error')
    end
end)

RegisterNetEvent('rsvx_karting:saveTrack', function(data)
    local src = source
    if not isAdmin(src) then return notify(src, 'You need the karting admin permission to save tracks.', 'error') end
    if type(data) ~= 'table' or type(data.points) ~= 'table' then return end

    local label = tostring(data.label or ''):gsub('[%c<>]', ''):match('^%s*(.-)%s*$'):sub(1, 32)
    if #label < 3 then return notify(src, 'Give the track a name of at least 3 characters.', 'error') end
    if #data.points < 40 or #data.points > 6000 then return notify(src, 'That recording is too short or too long to use.', 'error') end

    local width = math.max(3.5, math.min(12.0, tonumber(data.width) or 6.0))
    local pts = {}
    for i, p in ipairs(data.points) do
        local x, y, z = tonumber(p[1]), tonumber(p[2]), tonumber(p[3])
        if not (x and y and z) or math.abs(x) > 12000 or math.abs(y) > 12000 then
            return notify(src, 'The recording was damaged, drive it again.', 'error')
        end
        pts[i] = { x, y, z }
    end

    local cp = Geometry.fromRecording(pts, width)
    local g = Geometry.build({ width = width, controlPoints = cp })
    if g.length < 100 or g.length > 5000 then
        return notify(src, ('A lap has to be between 100 m and 5 km (this one is %d m).'):format(math.floor(g.length)), 'error')
    end

    local obstacles = {}
    for _, o in ipairs(type(data.obstacles) == 'table' and data.obstacles or {}) do
        local x, y, z = tonumber(o[1]), tonumber(o[2]), tonumber(o[3])
        if x and y and z and #obstacles < 300 then obstacles[#obstacles + 1] = { x, y, z } end
    end

    -- sign-on point: just off the right of the start line, facing the track
    local x, y, tx, ty, z = Geometry.at(g, 0)
    local off = width * 0.5 + 3.5
    local minX, minY, maxX, maxY = Geometry.bounds(g)
    local player = exports.qbx_core:GetPlayer(src)
    local info = player and player.PlayerData.charinfo or {}

    local layout = {
        id = Tracks.uniqueId(label),
        label = label,
        custom = true,
        fixed = true,
        width = width,
        gates = math.max(10, math.min(60, math.floor(g.length / 24))),
        streamDistance = math.min(420.0, math.max(160.0, math.sqrt((maxX - minX) ^ 2 + (maxY - minY) ^ 2) * 0.5 + 80.0)),
        minLapMs = math.floor(g.length / 25.0 * 1000),
        desk = { x = x + ty * off, y = y - tx * off, z = z, h = Geometry.headingForward({ x = 0.0, y = 0.0, z = 0.0, h = 0.0 }, -ty, tx) },
        gridOffset = 3.0,
        gridSpacing = 2.4,
        gridLateral = math.min(1.6, width * 0.22),
        obstacles = obstacles,
        controlPoints = cp,
        length = math.floor(g.length + 0.5),
        createdBy = ((info.firstname or GetPlayerName(src) or '?') .. ' ' .. (info.lastname or '')):match('^%s*(.-)%s*$'),
        createdAt = os.date('%d/%m/%Y'),
    }

    Tracks.save(layout)
    notify(src, ('Saved "%s", %d m.'):format(label, layout.length), 'success')

    if data.activate then
        if session then
            notify(src, 'A session is running, so it was not switched in. Use Change track once it finishes.', 'inform')
        else
            activate(layout.id, src)
        end
    end
end)

lib.callback.register('rsvx_karting:records', function()
    return Records.top(Config.Track.id, 15)
end)

-- ---------------------------------------------------------------------------
-- housekeeping
-- ---------------------------------------------------------------------------

CreateThread(function()
    local lastSend = 0
    while true do
        Wait(500)
        local s = session
        if dirty or panelDirty then
            panelDirty = false
            for src in pairs(panelViewers) do
                TriggerClientEvent('rsvx_karting:panelState', src, stateFor(src))
            end
        end
        if s then
            local now = GetGameTimer()

            if s.state == 'lobby' and now - s.openedAt > Config.LobbyTimeoutMs then
                closeSession('The session closed: it was never started.')
            elseif s.state == 'green' and s.endsAt and s.flag ~= 'red' and now >= s.endsAt then
                if s.mode == 'timetrial' then finalize(s) else chequered(s) end
            elseif s.state == 'chequered' and now >= s.deadline then
                finalize(s)
            end

            if session == s and (dirty or now - lastSend > 3000) then
                dirty, lastSend = false, now
                emit(s, 'rsvx_karting:standings', snapshot())
            end
        end
    end
end)

AddEventHandler('playerDropped', function()
    local src = source
    panelViewers[src] = nil
    if session then
        session.watchers[src] = nil
        if session.drivers[src] then
            dropDriver(src, true)
        else
            handOver(session, src, true)
        end
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= RES or not session then return end
    for _, d in pairs(session.drivers) do removeKart(d) end
end)

-- Outline recordings from /kartrecord, kept on disk as well as on the admin's clipboard.
RegisterNetEvent('rsvx_karting:saveRecording', function(name, points)
    local src = source
    if not isAdmin(src) or type(points) ~= 'table' or #points > 5000 then return end
    name = tostring(name or 'outline'):gsub('[^%w_]', ''):sub(1, 24)
    if name == '' then name = 'outline' end
    Store.set('rec:' .. name, points)
end)

function GetKartingPlacement()
    return placement
end
