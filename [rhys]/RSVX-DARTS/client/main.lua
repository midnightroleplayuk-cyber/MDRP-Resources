local Boards, Zones, Props, BoardDarts = {}, {}, {}, {}
local isAdmin = false
local current
local uiOpen = false
local cam
local placing = false
local aiming = false
local throwLocked = false
local aim = { x = 0.0, y = 0.0 }
local breath = 100.0

local RINGS = { 6.35 / 170, 15.9 / 170, 99 / 170, 107 / 170, 162 / 170, 1.0 }

local function forward(h)
    local r = math.rad(h)
    return vec3(-math.sin(r), math.cos(r), 0.0)
end

local function viewerRight(h)
    local f = forward(h)
    return vec3(-f.y, f.x, 0.0)
end

local function boardPoint(b, x, y)
    local R = Config.BoardRadius
    return b.coords + viewerRight(b.heading) * (x * R) + vec3(0.0, 0.0, y * R) + forward(b.heading) * 0.004
end

local function propPosition(centre, heading)
    local f = forward(heading)
    local right = vec3(f.y, -f.x, 0.0)
    local o = Config.PropOffset
    return centre + right * o.x + f * o.y + vec3(0.0, 0.0, o.z)
end

local function nui(action, data)
    SendNUIMessage({ action = action, data = data })
end

local function setFocus(state)
    SetNuiFocus(state, state)
end

local function status(id)
    return GlobalState['rsvx_darts:' .. id]
end

local function myTurn()
    if not current or current.state ~= 'playing' then return false end
    local p = current.players[current.turn]
    return p and p.src == cache.serverId
end

local function clearDarts(boardId)
    local entry = BoardDarts[boardId]
    if not entry then return end
    for _, d in pairs(entry.items) do
        if d and d.obj and DoesEntityExist(d.obj) then DeleteEntity(d.obj) end
    end
    BoardDarts[boardId] = nil
end

local function placeDart(b, d, from)
    local target = boardPoint(b, d.x, d.y) + forward(b.heading) * Config.Darts.depth
    local model = joaat(Config.Darts.prop)
    if not IsModelInCdimage(model) or not lib.requestModel(model, 2000) then
        return { marker = target }
    end

    local start = from or target
    local obj = CreateObjectNoOffset(model, start.x, start.y, start.z, false, false, false)
    SetEntityCollision(obj, false, false)
    local rot = Config.Darts.rotation
    SetEntityRotation(obj, rot.x, rot.y, (b.heading + 180.0 + rot.z) % 360.0, 2, false)
    FreezeEntityPosition(obj, true)
    SetModelAsNoLongerNeeded(model)

    if from then
        CreateThread(function()
            local t0 = GetGameTimer()
            while DoesEntityExist(obj) do
                local k = math.min(1.0, (GetGameTimer() - t0) / Config.Darts.flightMs)
                local p = start + (target - start) * k + vec3(0.0, 0.0, math.sin(k * math.pi) * 0.06)
                SetEntityCoordsNoOffset(obj, p.x, p.y, p.z, false, false, false)
                if k >= 1.0 then break end
                Wait(0)
            end
        end)
    end

    return { obj = obj }
end

local function throwerHand(src)
    if not src then return end
    local player = GetPlayerFromServerId(src)
    if player == -1 then return end
    local ped = GetPlayerPed(player)
    if ped == 0 or #(GetEntityCoords(ped) - GetEntityCoords(cache.ped)) > Config.Darts.syncRadius then return end
    return GetPedBoneCoords(ped, 57005, 0.0, 0.0, 0.0)
end

local function drawReticle(wp)
    local ok, sx, sy = GetScreenCoordFromWorldCoord(wp.x, wp.y, wp.z)
    if not ok then return end
    local ar = GetAspectRatio(false)
    local len, th, gap = 0.011, 0.0016, 0.0045
    local lx, tx, gx = len / ar, th / ar, gap / ar
    DrawRect(sx - gx - lx / 2, sy, lx, th, 240, 238, 244, 235)
    DrawRect(sx + gx + lx / 2, sy, lx, th, 240, 238, 244, 235)
    DrawRect(sx, sy - gap - len / 2, tx, len, 240, 238, 244, 235)
    DrawRect(sx, sy + gap + len / 2, tx, len, 240, 238, 244, 235)
    DrawRect(sx, sy, tx * 2.2, th * 2.2, 155, 99, 242, 255)
end

local function enterOche()
    if cam or not current then return end
    local b = Boards[current.boardId]
    if not b then return end

    local f = forward(b.heading)
    local ped = cache.ped
    local oche = b.coords + f * Config.OcheDistance
    SetEntityCoordsNoOffset(ped, oche.x, oche.y, GetEntityCoords(ped).z, false, false, false)
    SetEntityHeading(ped, (b.heading + 180.0) % 360.0)
    FreezeEntityPosition(ped, true)

    local cp = b.coords + f * (Config.OcheDistance - 0.2) - vec3(0.0, 0.0, 0.1)
    cam = CreateCamWithParams('DEFAULT_SCRIPTED_CAMERA', cp.x, cp.y, cp.z, 0.0, 0.0, 0.0, Config.CameraFov, false, 0)
    PointCamAtCoord(cam, b.coords.x, b.coords.y, b.coords.z)
    SetCamActive(cam, true)
    RenderScriptCams(true, true, 500, true, true)
end

local function exitOche()
    aiming = false
    if not cam then return end
    RenderScriptCams(false, true, 500, true, true)
    DestroyCam(cam, false)
    cam = nil
    FreezeEntityPosition(cache.ped, false)
end

local function closeUI()
    nui('close')
    setFocus(false)
    exitOche()
    current = nil
    uiOpen = false
end

local function playThrow()
    local a = Config.ThrowAnim
    if not a or not DoesAnimDictExist(a.dict) then return end
    lib.requestAnimDict(a.dict, 1000)
    TaskPlayAnim(cache.ped, a.dict, a.clip, 8.0, -8.0, a.duration, 48, 0.0, false, false, false)
    RemoveAnimDict(a.dict)
end

local function confirmLeave()
    local ok = lib.alertDialog({ header = 'Leave game', content = 'Forfeit this game?', centered = true, cancel = true })
    if ok == 'confirm' then TriggerServerEvent('rsvx_darts:server:leave') end
end

local function startAiming()
    if aiming then return end
    aiming = true
    aim.x, aim.y = 0.0, 0.0
    local p1, p2, p3, p4 = math.random() * 6, math.random() * 6, math.random() * 6, math.random() * 6
    local lastSent = 0

    CreateThread(function()
        while aiming do
            DisableAllControlActions(0)
            EnableControlAction(0, 249, true)
            EnableControlAction(0, 245, true)
            HideHudAndRadarThisFrame()

            local b = current and Boards[current.boardId]
            if b then
                local dt = GetFrameTime()
                local A = Config.Aim
                aim.x = aim.x + GetDisabledControlNormal(0, 1) * A.speed
                aim.y = aim.y - GetDisabledControlNormal(0, 2) * A.speed
                local mag = math.sqrt(aim.x * aim.x + aim.y * aim.y)
                if mag > A.maxRadius then
                    aim.x, aim.y = aim.x / mag * A.maxRadius, aim.y / mag * A.maxRadius
                end

                local holding = (IsDisabledControlPressed(0, 21) or IsDisabledControlPressed(0, 25)) and breath > 0
                breath = math.max(0.0, math.min(100.0, breath + (holding and -A.drain or A.regen) * dt))

                local t = GetGameTimer() / 1000
                local amp = holding and A.steady or A.wobble
                local ax = aim.x + (math.sin(t * 1.35 + p1) * 0.62 + math.sin(t * 2.9 + p2) * 0.38) * amp
                local ay = aim.y + (math.sin(t * 1.1 + p3) * 0.58 + math.sin(t * 3.3 + p4) * 0.42) * amp

                drawReticle(boardPoint(b, ax, ay))

                local now = GetGameTimer()
                if now - lastSent > 100 then
                    lastSent = now
                    nui('breath', math.floor(breath))
                end

                if not throwLocked and IsDisabledControlJustPressed(0, 24) then
                    throwLocked = true
                    playThrow()
                    TriggerServerEvent('rsvx_darts:server:throw', ax, ay)
                    SetTimeout(1500, function() throwLocked = false end)
                end

                if IsDisabledControlJustPressed(0, 194) then CreateThread(confirmLeave) end
            end
            Wait(0)
        end
    end)
end

local function openSetup(id)
    local b = Boards[id]
    nui('setup', {
        boardId = id,
        label = b and b.label or 'Dartboard',
        modes = Config.Modes,
        legs = Config.LegOptions,
        wager = { enabled = Config.Wager.enabled, min = Config.Wager.min, max = Config.Wager.max },
        currency = Config.Currency,
        maxPlayers = Config.MaxPlayers,
    })
    setFocus(true)
    uiOpen = true
end

local function openLeaderboard()
    local data = lib.callback.await('rsvx_darts:leaderboard', false)
    if not data then return end
    nui('leaderboard', data)
    setFocus(true)
end

local function buildOptions(id)
    local dist = Config.InteractDistance
    return {
        {
            name = 'rsvx_darts_create',
            icon = 'fa-solid fa-bullseye',
            label = 'Start a darts game',
            distance = dist,
            canInteract = function() return not current and not status(id) end,
            onSelect = function() openSetup(id) end,
        },
        {
            name = 'rsvx_darts_join',
            icon = 'fa-solid fa-user-plus',
            label = 'Join darts game',
            distance = dist,
            canInteract = function()
                local s = status(id)
                return not current and s and s.state == 'lobby' and s.count < s.max
            end,
            onSelect = function() TriggerServerEvent('rsvx_darts:server:join', id) end,
        },
        {
            name = 'rsvx_darts_lobby',
            icon = 'fa-solid fa-list',
            label = 'Open lobby',
            distance = dist,
            canInteract = function() return current and current.boardId == id and current.state == 'lobby' end,
            onSelect = function()
                nui('lobby', { state = current, me = cache.serverId, open = true })
                setFocus(true)
            end,
        },
        {
            name = 'rsvx_darts_leaderboard',
            icon = 'fa-solid fa-trophy',
            label = 'Darts leaderboard',
            distance = dist,
            onSelect = openLeaderboard,
        },
        {
            name = 'rsvx_darts_remove',
            icon = 'fa-solid fa-trash',
            label = 'Remove dartboard',
            distance = dist,
            canInteract = function() return isAdmin and id > 0 and not status(id) end,
            onSelect = function()
                local ok = lib.alertDialog({ header = 'Remove dartboard', content = 'Delete this board permanently?', centered = true, cancel = true })
                if ok == 'confirm' then TriggerServerEvent('rsvx_darts:server:removeBoard', id) end
            end,
        },
    }
end

local function addBoard(b)
    b.coords = vec3(b.coords.x, b.coords.y, b.coords.z)
    Boards[b.id] = b

    if b.prop then
        local model = joaat(Config.BoardProp)
        if lib.requestModel(model, 5000) then
            local pos = propPosition(b.coords, b.heading)
            local obj = CreateObjectNoOffset(model, pos.x, pos.y, pos.z, false, false, false)
            SetEntityHeading(obj, b.heading + Config.PropHeadingOffset)
            FreezeEntityPosition(obj, true)
            SetModelAsNoLongerNeeded(model)
            Props[b.id] = obj
        end
    end

    Zones[b.id] = exports.ox_target:addSphereZone({
        coords = b.coords,
        radius = 0.5,
        debug = Config.Debug,
        options = buildOptions(b.id),
    })
end

local function removeBoard(id)
    clearDarts(id)
    if Zones[id] then exports.ox_target:removeZone(Zones[id]) end
    if Props[id] and DoesEntityExist(Props[id]) then DeleteEntity(Props[id]) end
    Zones[id], Props[id], Boards[id] = nil, nil, nil
end

RegisterNetEvent('rsvx_darts:client:boardDarts', function(boardId, darts, thrower)
    local b = Boards[boardId]
    if not b or type(darts) ~= 'table' then return end

    local entry = BoardDarts[boardId]
    if entry and #darts < entry.n then
        clearDarts(boardId)
        entry = nil
    end
    if #darts == 0 then return end
    if not entry then
        entry = { n = 0, items = {} }
        BoardDarts[boardId] = entry
    end

    for i = entry.n + 1, #darts do
        local d = darts[i]
        if d.timeout then
            entry.items[i] = false
        else
            local from = (i == #darts and i == entry.n + 1) and throwerHand(thrower) or nil
            entry.items[i] = placeDart(b, d, from)
        end
    end
    entry.n = #darts
end)

RegisterNetEvent('rsvx_darts:client:state', function(snap)
    current = snap
    throwLocked = false
    local me = cache.serverId

    if snap.state == 'lobby' then
        local first = not uiOpen
        uiOpen = true
        nui('lobby', { state = snap, me = me, open = first })
        if first then setFocus(true) end
        return
    end

    if snap.state == 'playing' then
        uiOpen = true
        local mine = myTurn()
        nui('game', { state = snap, me = me, myTurn = mine })
        setFocus(false)
        if mine then
            enterOche()
            if snap.pending then aiming = false else startAiming() end
        else
            exitOche()
        end
        return
    end

    if snap.state == 'finished' then
        nui('game', { state = snap, me = me, myTurn = false })
        setFocus(true)
        exitOche()
        current = nil
    end
end)

RegisterNetEvent('rsvx_darts:client:ended', function()
    closeUI()
end)

RegisterNetEvent('rsvx_darts:client:boardAdded', function(b)
    if Boards[b.id] then removeBoard(b.id) end
    addBoard(b)
end)

RegisterNetEvent('rsvx_darts:client:boardRemoved', function(id)
    removeBoard(id)
end)

RegisterNetEvent('rsvx_darts:client:place', function()
    if placing then return end
    placing = true

    local model = joaat(Config.BoardProp)
    lib.requestModel(model, 5000)
    lib.showTextUI('[E] Place with board prop  \n[G] Use existing board on wall  \n[BACKSPACE] Cancel')

    local ghost
    local result

    while placing do
        local hit, _, coords, normal = lib.raycast.cam(1 | 16, 4, 6.0)
        if hit and normal and math.abs(normal.z) < 0.6 then
            local heading = GetHeadingFromVector_2d(normal.x, normal.y)
            local centre = coords + normal * 0.03
            local pos = propPosition(centre, heading)

            if not ghost then
                ghost = CreateObjectNoOffset(model, pos.x, pos.y, pos.z, false, false, false)
                SetEntityAlpha(ghost, 150, false)
                SetEntityCollision(ghost, false, false)
            end
            SetEntityCoordsNoOffset(ghost, pos.x, pos.y, pos.z, false, false, false)
            SetEntityHeading(ghost, heading + Config.PropHeadingOffset)

            DrawMarker(28, centre.x, centre.y, centre.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.025, 0.025, 0.025, 155, 99, 242, 220, false, false, 2, false, nil, nil, false)

            if IsControlJustPressed(0, 38) then
                result = { centre = centre, heading = heading, prop = true }
                placing = false
            elseif IsControlJustPressed(0, 47) then
                result = { centre = centre, heading = heading, prop = false }
                placing = false
            end
        elseif ghost then
            DeleteEntity(ghost)
            ghost = nil
        end

        if IsControlJustPressed(0, 177) then placing = false end
        Wait(0)
    end

    if ghost then DeleteEntity(ghost) end
    SetModelAsNoLongerNeeded(model)
    lib.hideTextUI()

    if not result then return end

    local input = lib.inputDialog('New dartboard', {
        { type = 'input', label = 'Label', default = 'Dartboard', max = 64 },
    })
    if not input then return end

    TriggerServerEvent('rsvx_darts:server:placeBoard', {
        x = result.centre.x,
        y = result.centre.y,
        z = result.centre.z,
        heading = result.heading,
        prop = result.prop,
        label = input[1],
    })
end)

RegisterNUICallback('ready', function(_, cb)
    cb(1)
    nui('brand', Config.Brand)
end)

RegisterNUICallback('create', function(data, cb)
    cb(1)
    if type(data) ~= 'table' then return end
    TriggerServerEvent('rsvx_darts:server:create', tonumber(data.boardId), {
        mode = data.mode,
        legs = tonumber(data.legs),
        doubleOut = data.doubleOut == true,
        wager = tonumber(data.wager) or 0,
    })
end)

RegisterNUICallback('start', function(_, cb)
    cb(1)
    TriggerServerEvent('rsvx_darts:server:start')
end)

RegisterNUICallback('leave', function(_, cb)
    cb(1)
    TriggerServerEvent('rsvx_darts:server:leave')
end)

RegisterNUICallback('close', function(_, cb)
    cb(1)
    setFocus(false)
    if not current then
        nui('close')
        uiOpen = false
    end
end)

RegisterNUICallback('closeResult', function(_, cb)
    cb(1)
    closeUI()
end)

CreateThread(function()
    while true do
        local sleep = 500
        local me = GetEntityCoords(cache.ped)
        for _, entry in pairs(BoardDarts) do
            for _, d in pairs(entry.items) do
                if d and d.marker then
                    sleep = 0
                    DrawMarker(28, d.marker.x, d.marker.y, d.marker.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.012, 0.012, 0.012, 155, 99, 242, 255, false, false, 2, false, nil, nil, false)
                end
            end
        end
        if Config.Debug then
            for _, b in pairs(Boards) do
                if #(me - b.coords) < 10.0 then
                    sleep = 0
                    for _, r in ipairs(RINGS) do
                        local last
                        for i = 0, 48 do
                            local a = i / 48 * math.pi * 2
                            local p = boardPoint(b, math.sin(a) * r, math.cos(a) * r)
                            if last then DrawLine(last.x, last.y, last.z, p.x, p.y, p.z, 155, 99, 242, 255) end
                            last = p
                        end
                    end
                    for i = 0, 19 do
                        local a = math.rad(i * 18 - 9)
                        local p1 = boardPoint(b, math.sin(a) * RINGS[2], math.cos(a) * RINGS[2])
                        local p2 = boardPoint(b, math.sin(a), math.cos(a))
                        DrawLine(p1.x, p1.y, p1.z, p2.x, p2.y, p2.z, 155, 99, 242, 255)
                    end
                end
            end
        end
        Wait(sleep)
    end
end)

CreateThread(function()
    local boards = lib.callback.await('rsvx_darts:getBoards', false) or {}
    for _, b in ipairs(boards) do addBoard(b) end
    isAdmin = lib.callback.await('rsvx_darts:isAdmin', false) == true
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    exitOche()
    setFocus(false)
    for id in pairs(Boards) do removeBoard(id) end
    lib.hideTextUI()
end)
