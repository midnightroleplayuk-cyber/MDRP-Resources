local function fmt(ms)
    if not ms then return '-' end
    return ('%d:%06.3f'):format(math.floor(ms / 60000), (ms % 60000) / 1000)
end

local function placeHere()
    local ped = PlayerPedId()
    local pos = GetEntityCoords(ped)
    local found, ground = GetGroundZFor_3dCoord(pos.x, pos.y, pos.z + 0.5, false)
    TriggerServerEvent('rsvx_karting:savePlacement', {
        x = pos.x, y = pos.y, z = found and ground or pos.z - 1.0, h = GetEntityHeading(ped),
    })
end

local function adjustPlacement()
    local pl = Track.placement
    if not pl then return end
    local input = lib.inputDialog('Adjust track placement', {
        { type = 'number', label = 'X', default = pl.x, precision = 3, required = true },
        { type = 'number', label = 'Y', default = pl.y, precision = 3, required = true },
        { type = 'number', label = 'Floor Z', default = pl.z, precision = 3, required = true },
        { type = 'number', label = 'Heading', default = pl.h, precision = 2, min = 0, max = 360, required = true },
    })
    if not input then return end
    TriggerServerEvent('rsvx_karting:savePlacement', { x = input[1], y = input[2], z = input[3], h = input[4] })
end

local function exportYmap()
    if not Track.placement then return end
    -- exports what is standing, so anything removed for sitting in a wall stays out of the map
    local out = Track.standing()
    if #out == 0 then return lib.notify({ title = 'Karting', description = 'Stand at the track so its props are loaded, then export.', type = 'error' }) end
    TriggerLatentServerEvent('rsvx_karting:exportYmap', 100000, out)
end

RegisterNetEvent('rsvx_karting:ymap', function(name, count, xml)
    lib.setClipboard(xml)
    lib.notify({ title = 'Karting', type = 'success', duration = 10000,
        description = ('ymap with %d props copied to your clipboard. Paste it into a file called %s.ymap.xml and open that in CodeWalker.'):format(count, name) })
end)

local function driverMenu(session)
    local options = {}
    for _, row in ipairs(session.rows) do
        if not row.dsq then
            options[#options + 1] = {
                title = ('Kart %d  %s'):format(row.no, row.name),
                description = 'Best ' .. fmt(row.best),
                onSelect = function()
                    local pick = lib.inputDialog(('Kart %d'):format(row.no), {
                        { type = 'select', label = 'Action', required = true, default = 'warn', options = {
                            { value = 'warn', label = 'Warning flag' },
                            { value = 'black', label = 'Black flag (exclude)' },
                        } },
                    })
                    if pick then TriggerServerEvent('rsvx_karting:blackflag', row.src, pick[1] == 'warn') end
                end,
            }
        end
    end
    lib.registerContext({ id = 'rsvx_karting_drivers', title = 'Drivers', menu = 'rsvx_karting_main', options = options })
    lib.showContext('rsvx_karting_drivers')
end

-- ---------------------------------------------------------------------------
-- Marshal and admin tools. Everything a driver needs is on the race control
-- screen; this menu only holds the flags, penalties and track placement.
-- ---------------------------------------------------------------------------
local function trackActions(t, active)
    local options = {
        { title = 'Make this the active track', icon = 'circle-check', disabled = active, serverEvent = 'rsvx_karting:setTrack', args = t.id },
    }
    if t.custom then
        options[#options + 1] = {
            title = 'Delete this track', icon = 'trash', disabled = active,
            description = active and 'Switch to another track first' or 'Its lap records are kept',
            onSelect = function()
                local ok = lib.alertDialog({ header = ('Delete %s?'):format(t.label), content = 'This cannot be undone.', centered = true, cancel = true })
                if ok == 'confirm' then TriggerServerEvent('rsvx_karting:deleteTrack', t.id) end
            end,
        }
    end
    lib.registerContext({ id = 'rsvx_karting_track', title = t.label, menu = 'rsvx_karting_tracks', options = options })
    lib.showContext('rsvx_karting_track')
end

function tracksMenu()
    local data = lib.callback.await('rsvx_karting:tracks', false)
    if not data then return end
    local options = {}
    for _, t in ipairs(data.list) do
        local active = t.id == data.active
        local about
        if t.custom then
            about = ('%d m, made by %s on %s'):format(t.length or 0, t.createdBy or '?', t.createdAt or '?')
        else
            about = t.fixed and 'Built in' or 'Built in, placeable anywhere'
        end
        options[#options + 1] = {
            title = t.label .. (active and '  (active)' or ''), description = about,
            icon = active and 'circle-check' or (t.custom and 'route' or 'flag-checkered'),
            onSelect = function() trackActions(t, active) end,
        }
    end
    lib.registerContext({ id = 'rsvx_karting_tracks', title = 'Tracks', menu = 'rsvx_karting_main', options = options })
    lib.showContext('rsvx_karting_tracks')
end

function OpenKartingTools()
    local state = lib.callback.await('rsvx_karting:state', false)
    if not state then return end

    local s, options = state.session, {}
    local placed = state.placement ~= nil

    if state.marshal and s and s.state == 'green' then
        options[#options + 1] = { title = 'Green flag', icon = 'flag', iconColor = '#3fae4a', disabled = s.flag == 'green', serverEvent = 'rsvx_karting:flag', args = 'green' }
        options[#options + 1] = { title = 'Yellow flag', icon = 'flag', iconColor = '#e6c229', description = ('Karts held to %d km/h'):format(Config.Karts.yellowSpeedKmh), disabled = s.flag == 'yellow', serverEvent = 'rsvx_karting:flag', args = 'yellow' }
        options[#options + 1] = { title = 'Red flag', icon = 'flag', iconColor = '#d8352a', description = 'Pit speed, session clock stops', disabled = s.flag == 'red', serverEvent = 'rsvx_karting:flag', args = 'red' }
        options[#options + 1] = {
            title = 'Kart speed limit', icon = 'gauge',
            onSelect = function()
                local input = lib.inputDialog('Kart speed limit', {
                    { type = 'number', label = 'km/h (0 lifts the limit)', default = 0, min = 0, max = Config.Karts.maxSpeedKmh },
                })
                if input then TriggerServerEvent('rsvx_karting:cap', input[1]) end
            end,
        }
        options[#options + 1] = { title = 'Warn or exclude a driver', icon = 'user-slash', onSelect = function() driverMenu(s) end }
    end
    if state.marshal and s and s.state ~= 'lobby' then
        options[#options + 1] = { title = 'Stop the session now', icon = 'ban', description = 'Clears every kart, no results', serverEvent = 'rsvx_karting:abort' }
    end

    if state.admin then
        options[#options + 1] = { title = 'Change track', icon = 'route', description = ('Now: %s'):format(Config.Track.label or Config.Track.id), onSelect = tracksMenu }
        options[#options + 1] = { title = 'Edit this track', icon = 'screwdriver-wrench', description = 'Grid, tyres and the sign-on attendant', onSelect = OpenTrackEditor }
        options[#options + 1] = { title = 'Create a track', icon = 'pen-ruler', description = 'Drive a lap to make a new circuit', onSelect = StartTrackCreator }
        if not Config.Track.fixed then
            options[#options + 1] = { title = 'Place track here', icon = 'location-crosshairs', description = 'Centres the circuit on you, facing the way you face', onSelect = placeHere }
        end
        if placed then
            if not Config.Track.fixed then
                options[#options + 1] = { title = 'Adjust placement', icon = 'up-down-left-right', onSelect = adjustPlacement }
                options[#options + 1] = { title = 'Remove track', icon = 'trash', onSelect = function() TriggerServerEvent('rsvx_karting:savePlacement', false) end }
            end
            options[#options + 1] = { title = 'Export ymap', icon = 'file-export', description = 'Copies a CodeWalker ymap of the track to your clipboard', onSelect = exportYmap }
        end
    end

    if #options == 0 then
        options[1] = { title = 'Nothing to do right now', description = 'Flags and penalties appear here once a session is on track.', disabled = true }
    end

    lib.registerContext({ id = 'rsvx_karting_main', title = 'Marshal and admin tools', options = options })
    lib.showContext('rsvx_karting_main')
end

-- ---------------------------------------------------------------------------
-- Race control screen (NUI)
-- ---------------------------------------------------------------------------
local panelOpen = false

local function modeList()
    local out = {}
    for _, key in ipairs({ 'race', 'qualifying', 'practice', 'timetrial' }) do
        local m = Config.Modes[key]
        out[#out + 1] = { key = key, label = m.label, blurb = m.blurb, timed = m.timed, laps = m.laps, minutes = m.minutes }
    end
    return out
end

local function decorate(state)
    state.me = GetPlayerServerId(PlayerId())
    state.watching = IsKartingWatching()
    state.driving = IsKartingDriver()
    state.placed = state.placement ~= nil
    state.placement = nil
    return state
end

function CloseKartingPanel()
    if not panelOpen then return end
    panelOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ a = 'panel', show = false })
    TriggerServerEvent('rsvx_karting:panel', false)
end

function OpenKartingMenu()
    local state = lib.callback.await('rsvx_karting:state', false)
    if not state then return end
    panelOpen = true
    TriggerServerEvent('rsvx_karting:panel', true)
    SendNUIMessage({ a = 'panel', show = true, state = decorate(state), modes = modeList() })
    SetNuiFocus(true, true)
end

RegisterNetEvent('rsvx_karting:panelState', function(state)
    if panelOpen then SendNUIMessage({ a = 'panel', show = true, state = decorate(state) }) end
end)

RegisterNUICallback('panel', function(data, cb)
    cb(1)
    local action = data.action
    if action == 'close' then
        CloseKartingPanel()
    elseif action == 'create' and type(data.opts) == 'table' then
        TriggerServerEvent('rsvx_karting:open', data.opts)
    elseif action == 'join' or action == 'leave' or action == 'start' or action == 'finish' then
        TriggerServerEvent('rsvx_karting:' .. action)
    elseif action == 'watch' then
        SetKartingWatch(not IsKartingWatching())
        CloseKartingPanel()
    elseif action == 'records' then
        CloseKartingPanel()
        ShowKartingRecords()
    elseif action == 'tools' then
        CloseKartingPanel()
        OpenKartingTools()
    end
end)

RegisterCommand(Config.Command, function()
    local state = lib.callback.await('rsvx_karting:state', false)
    if not state then return end
    local near = Track.desk and #(GetEntityCoords(PlayerPedId()) - Track.desk) < 120.0
    if near or IsKartingDriver() then
        OpenKartingMenu()
    elseif state.marshal or state.admin then
        OpenKartingTools()
    else
        lib.notify({ title = 'Karting', description = 'Head to the karting desk to set up a race.', type = 'inform' })
    end
end, false)

-- Moves the sign-on point and its attendant to where you stand, facing the way you face.
-- /kartdesk reset puts it back to the layout default.
RegisterCommand('kartdesk', function(_, args)
    if args[1] == 'reset' then return TriggerServerEvent('rsvx_karting:saveDesk', false) end
    local ped = PlayerPedId()
    local pos = GetEntityCoords(ped)
    local found, ground = GetGroundZFor_3dCoord(pos.x, pos.y, pos.z + 0.5, false)
    TriggerServerEvent('rsvx_karting:saveDesk', { x = pos.x, y = pos.y, z = found and ground or pos.z - 1.0, h = GetEntityHeading(ped) })
end, false)

-- Copies where you are standing to the clipboard, for setting up layouts.
RegisterCommand('kartcoords', function(_, args)
    local ped = PlayerPedId()
    local pos = GetEntityCoords(ped)
    local found, ground = GetGroundZFor_3dCoord(pos.x, pos.y, pos.z + 0.5, false)
    local text = ('%s: %.2f, %.2f, %.2f (heading %.1f)'):format(args[1] or 'point', pos.x, pos.y, found and ground or pos.z - 1.0, GetEntityHeading(ped))
    lib.setClipboard(text)
    print(text)
    lib.notify({ title = 'Karting', description = 'Copied: ' .. text, type = 'success', duration = 8000 })
end, false)

-- Records the path you walk or drive, a point every 1.5 m, for tracing car park edges and tunnels.
-- /kartrecord left   -> starts recording "left"      /kartrecord -> stops, copies it to the clipboard
local recording

RegisterCommand('kartrecord', function(_, args)
    if recording then
        local rec = recording
        recording = nil
        local parts = {}
        for i = 1, #rec.points do
            local p = rec.points[i]
            parts[i] = ('%.1f,%.1f,%.1f'):format(p[1], p[2], p[3])
        end
        local text = rec.name .. ': ' .. table.concat(parts, '; ')
        lib.setClipboard(text)
        print(text)
        TriggerLatentServerEvent('rsvx_karting:saveRecording', 100000, rec.name, rec.points)
        lib.notify({ title = 'Karting', description = ('Recording "%s" stopped: %d points copied to the clipboard and saved to the database.'):format(rec.name, #rec.points), type = 'success', duration = 8000 })
        return
    end

    recording = { name = (args[1] or 'outline'):gsub('[^%w_]', ''), points = {} }
    local rec = recording
    lib.notify({ title = 'Karting', description = ('Recording "%s". Run /kartrecord again to stop.'):format(rec.name), type = 'inform', duration = 8000 })

    CreateThread(function()
        local last
        while recording == rec do
            local ped = PlayerPedId()
            local veh = GetVehiclePedIsIn(ped, false)
            local pos = GetEntityCoords(veh ~= 0 and veh or ped)
            if not last or #(pos - last) >= 1.5 then
                last = pos
                local found, ground = GetGroundZFor_3dCoord(pos.x, pos.y, pos.z + 0.5, false)
                rec.points[#rec.points + 1] = { pos.x, pos.y, found and ground or pos.z - 1.0 }
            end
            -- breadcrumb trail so you can see what has been captured
            for i = math.max(1, #rec.points - 60), #rec.points do
                local p = rec.points[i]
                DrawMarker(28, p[1], p[2], p[3] + 0.15, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.15, 0.15, 0.15, 127, 0, 253, 200, false, false, 2, false, nil, nil, false)
            end
            Wait(0)
        end
    end)
end, false)
