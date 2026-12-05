local KMH = 1 / 3.6

local me = {
    active = false,   -- seated in a session kart
    kart = nil,
    info = nil,
    nextGate = 1,
    lastGate = nil,
    held = false,     -- frozen on the grid / after a reset
    flag = 'green',
    cap = nil,        -- marshal speed limit, km/h
    finished = false,
    ghost = false,
    others = {},      -- net ids of the other karts
}

local watching = false

local function nui(action, data)
    data = data or {}
    data.a = action
    SendNUIMessage(data)
end

local function notify(msg, kind)
    lib.notify({ title = 'Karting', description = msg, type = kind or 'inform' })
end

local function applyLimit()
    local veh = me.kart
    if not veh or not DoesEntityExist(veh) then return end

    local limit = Config.Karts.maxSpeedKmh
    if me.cap and me.cap < limit then limit = me.cap end
    if me.flag == 'yellow' and Config.Karts.yellowSpeedKmh < limit then limit = Config.Karts.yellowSpeedKmh end
    if (me.flag == 'red' or me.finished) and Config.Karts.pitSpeedKmh < limit then limit = Config.Karts.pitSpeedKmh end

    SetEntityMaxSpeed(veh, limit * KMH)
end

local function fillTank(veh)
    if GetResourceState('lc_fuel') == 'started' then
        exports['lc_fuel']:SetFuel(veh, 100.0)
    elseif Config.Karts.fuelStateBag then
        Entity(veh).state:set(Config.Karts.fuelStateBag, 100.0, true)
    end
    SetVehicleFuelLevel(veh, 100.0)
end

local function hold(on)
    me.held = on
    if me.kart and DoesEntityExist(me.kart) then FreezeEntityPosition(me.kart, on) end
end

local function resetToTrack()
    if not me.active or me.held or me.finished then return end
    local pos, heading = Track.gatePose(me.lastGate or #Track.gates)
    if not pos then return end

    local veh = me.kart
    SetEntityCoordsNoOffset(veh, pos.x, pos.y, pos.z, false, false, false)
    SetEntityHeading(veh, heading)
    SetVehicleOnGroundProperly(veh)
    SetEntityVelocity(veh, 0.0, 0.0, 0.0)
    hold(true)
    nui('toast', { text = 'RESET', sub = 'held for ' .. math.floor(Config.ResetPenaltyMs / 1000) .. 's' })
    SetTimeout(Config.ResetPenaltyMs, function()
        if me.active and me.kart == veh then hold(false) end
    end)
end

RegisterCommand('kartreset', resetToTrack, false)
RegisterKeyMapping('kartreset', 'Karting: reset to track', 'keyboard', Config.ResetKey)

local function driveLoop()
    local prev, prevT
    local gates = Track.gates
    local nextFuel = 0

    while me.active do
        local veh = me.kart
        if not DoesEntityExist(veh) then break end

        DisableControlAction(0, 75, true) -- no climbing out mid-session

        -- fuel is frozen: keep topping up so the fuel script never drains a kart
        if GetGameTimer() >= nextFuel then
            nextFuel = GetGameTimer() + 1000
            fillTank(veh)
        end

        if me.ghost then
            for i = 1, #me.others do
                local id = me.others[i]
                if NetworkDoesEntityExistWithNetworkId(id) then
                    local other = NetToVeh(id)
                    if other ~= veh then SetEntityNoCollisionEntity(veh, other, true) end
                end
            end
        end

        local pos, now = GetEntityCoords(veh), GetGameTimer()
        if prev and not me.finished then
            local g = gates[me.nextGate]
            local d0 = (prev.x - g.x) * g.tx + (prev.y - g.y) * g.ty
            local d1 = (pos.x - g.x) * g.tx + (pos.y - g.y) * g.ty
            if d0 < 0.0 and d1 >= 0.0 and d1 - d0 < 15.0 then
                local lateral = math.abs((pos.x - g.x) * -g.ty + (pos.y - g.y) * g.tx)
                if lateral <= g.w * 0.5 + 2.0 then
                    -- interpolate inside the frame so lap times are not locked to the frame rate
                    local t = math.floor(prevT + (now - prevT) * (d0 / (d0 - d1)) + 0.5)
                    TriggerServerEvent('rsvx_karting:gate', me.nextGate, t)
                    me.lastGate = me.nextGate
                    me.nextGate = me.nextGate % #gates + 1
                end
            end
        end
        prev, prevT = pos, now
        Wait(0)
    end
end

local function release()
    local ped = PlayerPedId()
    local wasActive = me.active
    me.active = false

    if wasActive then
        SetPedCanBeKnockedOffVehicle(ped, 0)
        SetEntityInvincible(ped, false)
        if me.kart and DoesEntityExist(me.kart) and GetVehiclePedIsIn(ped, false) == me.kart then
            TaskLeaveVehicle(ped, me.kart, 16)
        end
        if Track.desk then
            SetTimeout(600, function()
                local spot = Track.deskStand()
                SetEntityCoords(PlayerPedId(), spot.x, spot.y, spot.z + 0.1, false, false, false, false)
            end)
        end
    end

    me.kart, me.info, me.others = nil, nil, {}
    me.finished, me.held, me.flag, me.cap, me.ghost = false, false, 'green', nil, false
    if not watching then nui('hud', { show = false }) end
end

RegisterNetEvent('rsvx_karting:seat', function(netId, info)
    -- lib.waitFor throws on timeout, so catch it
    local ok, veh = pcall(lib.waitFor, function()
        if NetworkDoesEntityExistWithNetworkId(netId) then
            local e = NetToVeh(netId)
            if e ~= 0 and DoesEntityExist(e) then return e end
        end
    end, 'kart did not stream in', 10000)

    if not ok or not veh then
        notify('Your kart did not load in. Sign on again.', 'error')
        TriggerServerEvent('rsvx_karting:leave')
        return
    end

    if CloseKartingPanel then CloseKartingPanel() end

    local ped = PlayerPedId()
    fillTank(veh) -- before seating, or lc_fuel gives an unfuelled kart a random level
    SetPedIntoVehicle(ped, veh, -1)
    SetVehicleEngineOn(veh, true, true, false)
    SetVehicleRadioEnabled(veh, false)
    SetVehicleDoorsLocked(veh, 1)
    SetPedCanBeKnockedOffVehicle(ped, 1)

    if Config.Karts.invincible then
        SetEntityInvincible(veh, true)
        SetEntityInvincible(ped, true)
        SetVehicleTyresCanBurst(veh, false)
        SetVehicleCanBeVisiblyDamaged(veh, false)
    end

    me.active, me.kart, me.info = true, veh, info
    me.nextGate, me.lastGate, me.finished = 1, nil, false
    me.flag, me.cap = info.flag or 'green', info.cap

    hold(not info.go)
    applyLimit()

    nui('hud', { show = true, mode = info.mode, label = info.label, no = info.no, laps = info.laps, me = GetPlayerServerId(PlayerId()) })
    nui('flag', { flag = me.flag })
    if info.go then nui('toast', { text = 'TRACK OPEN', sub = 'your lap starts at the line' }) end

    CreateThread(driveLoop)
end)

RegisterNetEvent('rsvx_karting:karts', function(ids, ghost)
    me.others, me.ghost = ids or {}, ghost and true or false
    if not ghost then return end
    -- fade the others so it reads as a ghost session
    for i = 1, #me.others do
        local id = me.others[i]
        if NetworkDoesEntityExistWithNetworkId(id) then
            local other = NetToVeh(id)
            if other ~= me.kart then SetEntityAlpha(other, 150, false) end
        end
    end
end)

RegisterNetEvent('rsvx_karting:lights', function(n)
    nui('lights', { n = n })
    if n > 0 then PlaySoundFrontend(-1, 'Beep_Red', 'DLC_HEIST_HACKING_SNAKE_SOUNDS', true) end
end)

RegisterNetEvent('rsvx_karting:green', function()
    nui('lights', { go = true })
    PlaySoundFrontend(-1, 'GO', 'HUD_MINI_GAME_SOUNDSET', true)
    if me.active then hold(false) end
end)

RegisterNetEvent('rsvx_karting:flag', function(flag)
    nui('flag', { flag = flag })
    if flag == 'chequered' then return end
    me.flag = flag
    applyLimit()
    if me.active and flag == 'red' then
        PlaySoundFrontend(-1, 'CHECKPOINT_MISSED', 'HUD_MINI_GAME_SOUNDSET', true)
    end
end)

RegisterNetEvent('rsvx_karting:cap', function(kmh)
    me.cap = kmh
    applyLimit()
    if me.active then
        nui('toast', { text = kmh and ('LIMIT ' .. kmh .. ' KM/H') or 'LIMIT LIFTED', sub = 'race control' })
    end
end)

RegisterNetEvent('rsvx_karting:lapstart', function(lapNo)
    nui('lapstart', { no = lapNo })
end)

RegisterNetEvent('rsvx_karting:sector', function(k, ms, class)
    nui('sector', { k = k, ms = ms, class = class })
end)

RegisterNetEvent('rsvx_karting:lap', function(lap)
    nui('lap', { lap = lap })
    if lap.pb then PlaySoundFrontend(-1, 'CHECKPOINT_PERFECT', 'HUD_MINI_GAME_SOUNDSET', true) end
end)

RegisterNetEvent('rsvx_karting:resync', function(nextGate)
    me.nextGate = nextGate
end)

RegisterNetEvent('rsvx_karting:standings', function(snap)
    if me.active or watching then
        nui('standings', { data = snap, me = GetPlayerServerId(PlayerId()) })
    end
    if not snap and watching then
        watching = false
        if not me.active then nui('hud', { show = false }) end
    end
end)

RegisterNetEvent('rsvx_karting:finished', function()
    me.finished = true
    applyLimit()
    nui('flag', { flag = 'chequered' })
    nui('toast', { text = 'CHEQUERED FLAG', sub = 'slow down and hold position' })
    PlaySoundFrontend(-1, 'CHECKPOINT_UNDER_THE_BRIDGE', 'HUD_MINI_GAME_SOUNDSET', true)
end)

RegisterNetEvent('rsvx_karting:warning', function()
    nui('toast', { text = 'WARNING FLAG', sub = 'driving standards, last warning', warn = true })
    PlaySoundFrontend(-1, 'CHECKPOINT_MISSED', 'HUD_MINI_GAME_SOUNDSET', true)
end)

RegisterNetEvent('rsvx_karting:blackflag', function()
    me.finished = true
    nui('flag', { flag = 'black' })
    nui('toast', { text = 'BLACK FLAG', sub = 'you have been excluded', warn = true })
    if me.kart and DoesEntityExist(me.kart) then
        SetVehicleEngineOn(me.kart, false, true, true)
        SetEntityMaxSpeed(me.kart, 2.0)
    end
end)

RegisterNetEvent('rsvx_karting:results', function(data)
    nui('results', { data = data, me = GetPlayerServerId(PlayerId()), hold = Config.ResultsHoldMs })
    if me.active then
        me.finished = true
        applyLimit()
    end
end)

RegisterNetEvent('rsvx_karting:release', release)

-- used by the menu
function SetKartingWatch(on)
    watching = on
    TriggerServerEvent('rsvx_karting:watch', on)
    if on then
        nui('hud', { show = true, spectator = true, me = GetPlayerServerId(PlayerId()) })
    elseif not me.active then
        nui('hud', { show = false })
    end
end

function IsKartingWatching() return watching end
function IsKartingDriver() return me.active end

function ShowKartingRecords()
    local rows = lib.callback.await('rsvx_karting:records', false)
    nui('records', { rows = rows or {}, layout = Config.Track.id })
    SetNuiFocus(true, true)
end

RegisterNUICallback('close', function(_, cb)
    SetNuiFocus(false, false)
    cb(1)
end)

local function init()
    local p = lib.callback.await('rsvx_karting:layout', false)
    if p then
        Track.setLayout(p.layout)
        Track.deskOverride = p.desk
        Track.edits = p.edits or { grid = {}, removed = {}, added = {} }
        Track.setPlacement(p.placement)
    end
end

CreateThread(function()
    Wait(1000)
    if LocalPlayer.state.isLoggedIn then init() end
end)

RegisterNetEvent('QBCore:Client:OnPlayerLoaded', init)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    if me.active then
        local ped = PlayerPedId()
        SetEntityInvincible(ped, false)
        SetPedCanBeKnockedOffVehicle(ped, 0)
    end
    SetNuiFocus(false, false)
end)
