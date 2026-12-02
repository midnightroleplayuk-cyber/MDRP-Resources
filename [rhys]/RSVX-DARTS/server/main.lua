local Boards = {}
local Matches = {}
local PlayerMatch = {}
local ready = false

local function adminAce()
    return 'command.' .. Config.AdminCommand
end

local function publicBoard(b)
    return { id = b.id, label = b.label, coords = b.coords, heading = b.heading, prop = b.prop }
end

local function modeById(id)
    for _, m in ipairs(Config.Modes) do
        if m.id == id then return m end
    end
end

local function contains(t, v)
    for _, x in ipairs(t) do
        if x == v then return true end
    end
    return false
end

local function nearBoard(src, board, dist)
    local ped = GetPlayerPed(src)
    if ped == 0 then return false end
    return #(GetEntityCoords(ped) - board.coords) <= (dist or Config.JoinRadius)
end

local function setBoardStatus(boardId)
    local m = Matches[boardId]
    local key = 'rsvx_darts:' .. boardId
    if not m or m.state == 'finished' then
        GlobalState[key] = nil
        return
    end
    GlobalState[key] = {
        state = m.state,
        count = #m.players,
        max = Config.MaxPlayers,
        host = m.players[1] and m.players[1].name,
        mode = m.mode.label,
        wager = m.wager,
    }
end

local function snapshot(m)
    local players = {}
    for i, p in ipairs(m.players) do
        local s = p.stats
        players[i] = {
            src = p.src,
            name = p.name,
            score = p.score,
            target = p.target,
            legs = p.legs,
            avg = s.x01Darts > 0 and math.floor(s.x01Scored / s.x01Darts * 300 + 0.5) / 100 or 0,
        }
    end
    return {
        boardId = m.boardId,
        state = m.state,
        mode = m.mode.id,
        modeLabel = m.mode.label,
        type = m.mode.type,
        legsToWin = m.legsToWin,
        doubleOut = m.doubleOut,
        wager = m.wager,
        pot = m.pot,
        payout = m.payout,
        host = m.host,
        players = players,
        turn = m.turn,
        darts = m.darts,
        turnStart = m.turnStart,
        leg = m.leg,
        pending = m.pending,
        timeLeft = m.deadline and math.max(0, m.deadline - os.time()) or nil,
        event = m.event,
        winner = m.winner,
        maxPlayers = Config.MaxPlayers,
    }
end

local function sendBoardDarts(boardId, darts, thrower)
    local board = Boards[boardId]
    if not board then return end
    for _, id in ipairs(GetPlayers()) do
        local src = tonumber(id)
        local ped = GetPlayerPed(src)
        if ped ~= 0 and #(GetEntityCoords(ped) - board.coords) <= Config.Darts.syncRadius then
            TriggerClientEvent('rsvx_darts:client:boardDarts', src, boardId, darts, thrower)
        end
    end
end

local function broadcast(m)
    local snap = snapshot(m)
    for _, p in ipairs(m.players) do
        TriggerClientEvent('rsvx_darts:client:state', p.src, snap)
    end
    setBoardStatus(m.boardId)
    if m.state ~= 'lobby' then
        local thrower = m.players[m.turn]
        sendBoardDarts(m.boardId, m.darts, thrower and thrower.src)
    end
end

local function clearBoardDarts(boardId, delay)
    SetTimeout(delay or 0, function()
        if Matches[boardId] then return end
        sendBoardDarts(boardId, {}, nil)
    end)
end

local function newStats()
    return { darts = 0, x01Darts = 0, x01Scored = 0, ton80 = 0, bulls = 0, highCheckout = 0, bestLeg = 0 }
end

local function addPlayer(m, src)
    m.players[#m.players + 1] = {
        src = src,
        id = Core.GetIdentifier(src),
        name = Core.GetName(src),
        legs = 0,
        score = 0,
        target = 1,
        legDarts = 0,
        stats = newStats(),
    }
    PlayerMatch[src] = m.boardId
end

local function resetLeg(m)
    for _, p in ipairs(m.players) do
        p.score = m.mode.start or 0
        p.target = 1
        p.legDarts = 0
    end
end

local startTurn, finishMatch

startTurn = function(m)
    m.darts = {}
    m.pending = false
    m.turnId = (m.turnId or 0) + 1
    m.turnStart = m.players[m.turn].score
    m.deadline = os.time() + Config.Throw.turnTime
    broadcast(m)
end

local function nextTurn(m)
    m.turn = m.turn % #m.players + 1
    m.event = nil
    startTurn(m)
end

local function queue(m, fn)
    m.pending = true
    m.deadline = nil
    broadcast(m)
    local tid = m.turnId
    SetTimeout(Config.Throw.betweenTurnsMs, function()
        if Matches[m.boardId] ~= m or m.state ~= 'playing' or m.turnId ~= tid then return end
        fn()
    end)
end

local function legWon(m, p)
    p.legs = p.legs + 1
    if m.mode.type == 'x01' and m.mode.start == 501 and (p.stats.bestLeg == 0 or p.legDarts < p.stats.bestLeg) then
        p.stats.bestLeg = p.legDarts
    end

    if p.legs >= m.legsToWin then
        m.event = { kind = 'match', name = p.name }
        queue(m, function() finishMatch(m, p) end)
        return
    end

    m.event = { kind = 'leg', name = p.name }
    queue(m, function()
        m.leg = m.leg + 1
        m.legStarter = m.legStarter % #m.players + 1
        m.turn = m.legStarter
        m.event = nil
        resetLeg(m)
        startTurn(m)
    end)
end

local function handleThrow(m, p, x, y)
    local tx, ty = Scoring.Scatter(x, y, Config.Throw.scatter)
    local seg, mult, value, label = Scoring.At(tx, ty)
    m.darts[#m.darts + 1] = { x = tx, y = ty, seg = seg, mult = mult, value = value, label = label }

    p.stats.darts = p.stats.darts + 1
    p.legDarts = p.legDarts + 1
    if seg == 25 and mult == 2 then p.stats.bulls = p.stats.bulls + 1 end
    m.event = { kind = 'dart', label = label, n = #m.darts }

    if m.mode.type == 'x01' then
        p.stats.x01Darts = p.stats.x01Darts + 1
        local rem = p.score - value

        if rem < 0 or (m.doubleOut and rem == 1) or (rem == 0 and m.doubleOut and mult ~= 2) then
            p.score = m.turnStart
            m.event = { kind = 'bust', label = label, name = p.name }
            queue(m, function() nextTurn(m) end)
            return
        end

        p.score = rem

        if rem == 0 then
            p.stats.x01Scored = p.stats.x01Scored + m.turnStart
            if m.turnStart > p.stats.highCheckout then p.stats.highCheckout = m.turnStart end
            m.event = { kind = 'checkout', value = m.turnStart, name = p.name }
            return legWon(m, p)
        end

        if #m.darts == 3 then
            local total = m.turnStart - p.score
            p.stats.x01Scored = p.stats.x01Scored + total
            if total == 180 then
                p.stats.ton80 = p.stats.ton80 + 1
                m.event = { kind = '180', name = p.name }
            end
        end
    elseif seg == p.target then
        if p.target == 25 then return legWon(m, p) end
        p.target = p.target + (Config.AroundTheClock.multiplierSkips and mult or 1)
        if p.target > 20 then p.target = 25 end
    end

    if #m.darts >= 3 then
        queue(m, function() nextTurn(m) end)
    else
        broadcast(m)
    end
end

finishMatch = function(m, winner)
    if m.state ~= 'playing' then return end
    m.state = 'finished'
    m.pending = true
    m.deadline = nil
    m.winner = winner and winner.name

    local payout = 0
    if winner and m.pot > 0 then
        payout = math.floor(m.pot * (1.0 - Config.Wager.houseCut))
        if not Core.AddMoney(winner.src, Config.Wager.account, payout, 'rsvx-darts-winnings') then
            print(('[RSVX_Darts] failed to pay %s%d to %s (%s)'):format(Config.Currency, payout, winner.name, winner.id))
        end
    end
    m.payout = payout

    if m.startedWith > 1 or Config.SoloStats then
        for _, p in ipairs(m.allPlayers) do
            local won = winner and p.id == winner.id
            local earnings = 0
            if m.wager > 0 then earnings = won and (payout - m.wager) or -m.wager end
            DB.SaveStats(p, won, earnings)
        end
        DB.SaveMatch(m, m.winner)
    end

    broadcast(m)
    for _, p in ipairs(m.players) do PlayerMatch[p.src] = nil end
    Matches[m.boardId] = nil
    setBoardStatus(m.boardId)
    clearBoardDarts(m.boardId, 6000)
end

local function removePlayer(src, dropped)
    local boardId = PlayerMatch[src]
    if not boardId then return end
    PlayerMatch[src] = nil

    local m = Matches[boardId]
    if not m then return end

    local idx
    for i, p in ipairs(m.players) do
        if p.src == src then idx = i break end
    end
    if not idx then return end

    local leaving = table.remove(m.players, idx)
    if not dropped then TriggerClientEvent('rsvx_darts:client:ended', src) end

    if m.state == 'lobby' then
        if src == m.host then
            for _, p in ipairs(m.players) do
                PlayerMatch[p.src] = nil
                TriggerClientEvent('rsvx_darts:client:ended', p.src)
                Core.Notify(p.src, 'The host closed the lobby.', 'error')
            end
            Matches[boardId] = nil
            setBoardStatus(boardId)
            return
        end
        for _, p in ipairs(m.players) do Core.Notify(p.src, leaving.name .. ' left the lobby.') end
        broadcast(m)
        return
    end

    if m.state ~= 'playing' then return end

    if #m.players == 0 then
        Matches[boardId] = nil
        setBoardStatus(boardId)
        clearBoardDarts(boardId)
        return
    end

    if m.host == src then m.host = m.players[1].src end

    if m.startedWith > 1 and #m.players == 1 then
        m.event = { kind = 'forfeit', name = leaving.name }
        finishMatch(m, m.players[1])
        return
    end

    for _, p in ipairs(m.players) do Core.Notify(p.src, leaving.name .. ' forfeited.', 'error') end

    if m.legStarter > idx then m.legStarter = m.legStarter - 1 end
    if m.legStarter > #m.players then m.legStarter = 1 end

    if idx < m.turn then
        m.turn = m.turn - 1
        broadcast(m)
    elseif idx == m.turn then
        if m.turn > #m.players then m.turn = 1 end
        m.event = nil
        startTurn(m)
    else
        broadcast(m)
    end
end

RegisterNetEvent('rsvx_darts:server:create', function(boardId, opts)
    local src = source
    local board = Boards[boardId]
    if not board or type(opts) ~= 'table' or not Core.GetIdentifier(src) then return end
    if PlayerMatch[src] then return Core.Notify(src, 'You are already in a darts game.', 'error') end
    if Matches[boardId] then return Core.Notify(src, 'This board is already in use.', 'error') end
    if not nearBoard(src, board) then return end

    local mode = modeById(opts.mode)
    local legs = tonumber(opts.legs)
    if not mode or not contains(Config.LegOptions, legs) then return end

    local wager = math.floor(tonumber(opts.wager) or 0)
    if wager < 0 or not Config.Wager.enabled then wager = 0 end
    if wager > 0 and (wager < Config.Wager.min or wager > Config.Wager.max) then
        return Core.Notify(src, ('Wagers must be between %s%d and %s%d.'):format(Config.Currency, Config.Wager.min, Config.Currency, Config.Wager.max), 'error')
    end
    if wager > 0 and Core.GetMoney(src, Config.Wager.account) < wager then
        return Core.Notify(src, 'You cannot cover that wager.', 'error')
    end

    local m = {
        boardId = boardId,
        host = src,
        mode = mode,
        legsToWin = legs,
        doubleOut = mode.type == 'x01' and opts.doubleOut == true,
        wager = wager,
        pot = 0,
        state = 'lobby',
        players = {},
        darts = {},
        turn = 1,
        leg = 1,
        legStarter = 1,
    }
    Matches[boardId] = m
    addPlayer(m, src)
    broadcast(m)
end)

RegisterNetEvent('rsvx_darts:server:join', function(boardId)
    local src = source
    local board = Boards[boardId]
    local m = Matches[boardId]
    if not board or not m or not Core.GetIdentifier(src) then return end
    if PlayerMatch[src] then return Core.Notify(src, 'You are already in a darts game.', 'error') end
    if m.state ~= 'lobby' then return Core.Notify(src, 'That game has already started.', 'error') end
    if #m.players >= Config.MaxPlayers then return Core.Notify(src, 'That game is full.', 'error') end
    if not nearBoard(src, board) then return end
    if m.wager > 0 and Core.GetMoney(src, Config.Wager.account) < m.wager then
        return Core.Notify(src, ('You need %s%d cash to join this game.'):format(Config.Currency, m.wager), 'error')
    end

    addPlayer(m, src)
    for _, p in ipairs(m.players) do
        if p.src ~= src then Core.Notify(p.src, m.players[#m.players].name .. ' joined the game.') end
    end
    broadcast(m)
end)

RegisterNetEvent('rsvx_darts:server:start', function()
    local src = source
    local m = Matches[PlayerMatch[src] or false]
    if not m or m.host ~= src or m.state ~= 'lobby' then return end
    local board = Boards[m.boardId]

    if m.wager > 0 and #m.players < 2 then
        return Core.Notify(src, 'Wagered games need at least two players.', 'error')
    end

    for _, p in ipairs(m.players) do
        if not nearBoard(p.src, board, Config.JoinRadius * 2) then
            return Core.Notify(src, p.name .. ' is too far from the board.', 'error')
        end
    end

    if m.wager > 0 then
        for _, p in ipairs(m.players) do
            if Core.GetMoney(p.src, Config.Wager.account) < m.wager then
                return Core.Notify(src, p.name .. ' cannot cover the wager.', 'error')
            end
        end
        local taken = {}
        for _, p in ipairs(m.players) do
            if Core.RemoveMoney(p.src, Config.Wager.account, m.wager, 'rsvx-darts-wager') then
                taken[#taken + 1] = p
            else
                for _, t in ipairs(taken) do Core.AddMoney(t.src, Config.Wager.account, m.wager, 'rsvx-darts-refund') end
                return Core.Notify(src, p.name .. ' cannot cover the wager.', 'error')
            end
        end
        m.pot = m.wager * #m.players
    end

    m.state = 'playing'
    m.startedWith = #m.players
    m.allPlayers = {}
    for i, p in ipairs(m.players) do m.allPlayers[i] = p end
    m.turn, m.legStarter, m.leg = 1, 1, 1
    resetLeg(m)
    startTurn(m)
end)

RegisterNetEvent('rsvx_darts:server:throw', function(x, y)
    local src = source
    local m = Matches[PlayerMatch[src] or false]
    if not m or m.state ~= 'playing' or m.pending then return end

    local p = m.players[m.turn]
    if not p or p.src ~= src or #m.darts >= 3 then return end

    x, y = tonumber(x), tonumber(y)
    if not x or not y or x ~= x or y ~= y then return end

    local now = GetGameTimer()
    if p.lastThrow and now - p.lastThrow < Config.Throw.cooldownMs then return end
    p.lastThrow = now

    local mag = math.sqrt(x * x + y * y)
    if mag > 1.5 then x, y = x / mag * 1.5, y / mag * 1.5 end

    handleThrow(m, p, x, y)
end)

RegisterNetEvent('rsvx_darts:server:leave', function()
    removePlayer(source)
end)

RegisterNetEvent('rsvx_darts:server:placeBoard', function(data)
    local src = source
    if not IsPlayerAceAllowed(src, adminAce()) or type(data) ~= 'table' then return end

    local x, y, z, heading = tonumber(data.x), tonumber(data.y), tonumber(data.z), tonumber(data.heading)
    if not x or not y or not z or not heading then return end

    local label = type(data.label) == 'string' and data.label:sub(1, 64) or 'Dartboard'
    if label == '' then label = 'Dartboard' end

    local row = { label = label, x = x, y = y, z = z, heading = heading % 360.0, prop = data.prop == true, createdBy = Core.GetIdentifier(src) }
    local id = DB.AddBoard(row)
    if not id then return Core.Notify(src, 'Could not save the board.', 'error') end

    Boards[id] = { id = id, label = row.label, coords = vec3(x, y, z), heading = row.heading, prop = row.prop }
    TriggerClientEvent('rsvx_darts:client:boardAdded', -1, publicBoard(Boards[id]))
    Core.Notify(src, ('Board #%d placed.'):format(id), 'success')
end)

RegisterNetEvent('rsvx_darts:server:removeBoard', function(id)
    local src = source
    id = tonumber(id)
    if not id or id < 1 or not IsPlayerAceAllowed(src, adminAce()) or not Boards[id] then return end
    if Matches[id] then return Core.Notify(src, 'A game is running on that board.', 'error') end

    DB.RemoveBoard(id)
    Boards[id] = nil
    TriggerClientEvent('rsvx_darts:client:boardRemoved', -1, id)
    Core.Notify(src, ('Board #%d removed.'):format(id), 'success')
end)

lib.callback.register('rsvx_darts:getBoards', function()
    while not ready do Wait(100) end
    local list = {}
    for _, b in pairs(Boards) do list[#list + 1] = publicBoard(b) end
    return list
end)

lib.callback.register('rsvx_darts:isAdmin', function(src)
    return IsPlayerAceAllowed(src, adminAce())
end)

lib.callback.register('rsvx_darts:leaderboard', function(src)
    return {
        top = DB.Leaderboard(10),
        me = DB.GetStats(Core.GetIdentifier(src)),
        currency = Config.Currency,
    }
end)

lib.addCommand(Config.AdminCommand, { help = 'Place a dartboard where you are looking', restricted = Config.AdminGroup }, function(src)
    TriggerClientEvent('rsvx_darts:client:place', src)
end)

lib.addCommand('dartsleave', { help = 'Leave your current darts game' }, function(src)
    removePlayer(src)
end)

AddEventHandler('playerDropped', function()
    removePlayer(source, true)
end)

CreateThread(function()
    while true do
        Wait(1000)
        local now = os.time()
        for _, m in pairs(Matches) do
            if m.state == 'playing' and not m.pending and m.deadline and now > m.deadline then
                local p = m.players[m.turn]
                local missing = 3 - #m.darts
                for _ = 1, missing do
                    m.darts[#m.darts + 1] = { x = 0, y = 0, seg = 0, mult = 0, value = 0, label = 'MISS', timeout = true }
                end
                p.stats.darts = p.stats.darts + missing
                p.legDarts = p.legDarts + missing
                if m.mode.type == 'x01' then
                    p.stats.x01Darts = p.stats.x01Darts + missing
                    p.stats.x01Scored = p.stats.x01Scored + (m.turnStart - p.score)
                end
                m.event = { kind = 'timeout', name = p.name }
                queue(m, function() nextTurn(m) end)
            end
        end
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for _, m in pairs(Matches) do
        if m.state == 'playing' and m.pot > 0 then
            for _, p in ipairs(m.players) do
                Core.AddMoney(p.src, Config.Wager.account, m.wager, 'rsvx-darts-refund')
            end
        end
        GlobalState['rsvx_darts:' .. m.boardId] = nil
    end
end)

CreateThread(function()
    DB.Init()
    for i, b in ipairs(Config.Boards) do
        Boards[-i] = { id = -i, label = b.label or 'Dartboard', coords = b.coords, heading = b.heading or 0.0, prop = b.prop == true }
    end
    for _, row in ipairs(DB.LoadBoards()) do
        Boards[row.id] = {
            id = row.id,
            label = row.label,
            coords = vec3(row.x + 0.0, row.y + 0.0, row.z + 0.0),
            heading = row.heading + 0.0,
            prop = row.spawn_prop == 1 or row.spawn_prop == true,
        }
    end
    ready = true
    local count = 0
    for _ in pairs(Boards) do count = count + 1 end
    print(('[RSVX_Darts] %d boards loaded'):format(count))
end)
