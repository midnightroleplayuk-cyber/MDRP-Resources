-- Track creator for admins: drive one lap, check the preview, name it, save.
-- /karttrack, or Create a track in the marshal and admin tools.

local C = nil -- creator state while it is running

local KEY_E, KEY_G, KEY_X, HORN = 38, 47, 73, 86

local function notify(msg, kind)
    lib.notify({ title = 'Track creator', description = msg, type = kind or 'inform', duration = 7000 })
end

local function text(msg)
    if C.text ~= msg then
        C.text = msg
        lib.showTextUI(msg, { position = 'left-center' })
    end
end

local function stop()
    lib.hideTextUI()
    if lib.getOpenContextMenu() == 'rsvx_karting_creator' then lib.hideContext(false) end
    C = nil
end

local function groundAt(pos)
    local found, z = GetGroundZFor_3dCoord(pos.x, pos.y, pos.z + 1.0, false)
    if found and math.abs(z - pos.z) < 3.0 then return z end
    return pos.z - 0.5
end

local function buildPreview()
    local layout = { width = C.width, gates = 12, controlPoints = Geometry.fromRecording(C.points, C.width),
        gridOffset = 3.0, gridSpacing = 2.4, gridLateral = math.min(1.6, C.width * 0.22) }
    C.preview = Geometry.build(layout)
    C.grid = Geometry.grid(C.preview, Config.Karts.max, layout)
    local sep, at = Geometry.minSeparation(C.preview)
    C.overlap = sep < C.width * 0.95 and at or nil
end

local function drawPreview()
    local g, step = C.preview, 4
    for i = 1, g.n, step do
        local a, b = g.pts[i], g.pts[(i + step - 1) % g.n + 1]
        local ha, hb = a.w * 0.5, b.w * 0.5
        for _, side in ipairs({ 1, -1 }) do
            DrawLine(a.x - side * a.ty * ha, a.y + side * a.tx * ha, a.z + 0.25,
                b.x - side * b.ty * hb, b.y + side * b.tx * hb, b.z + 0.25, 127, 0, 253, 255)
        end
    end
    local s = g.pts[1]
    local h = s.w * 0.5
    DrawLine(s.x - s.ty * h, s.y + s.tx * h, s.z + 0.25, s.x + s.ty * h, s.y - s.tx * h, s.z + 0.25, 255, 255, 255, 255)
    for _, slot in ipairs(C.grid) do
        DrawMarker(43, slot.x, slot.y, slot.z + 0.05, 0.0, 0.0, 0.0, 0.0, 0.0, math.deg(math.atan(-slot.tx, slot.ty)),
            1.0, 1.8, 0.05, 242, 157, 29, 150, false, false, 2, false, nil, nil, false)
    end
    for _, o in ipairs(C.obstacles) do
        DrawMarker(1, o[1], o[2], o[3], 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.9, 0.9, 1.0, 216, 53, 42, 200, false, false, 2, false, nil, nil, false)
    end
    if C.overlap then
        local o = C.overlap
        DrawMarker(0, o.x, o.y, o.z + 2.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.2, 1.2, 1.2, 216, 53, 42, 230, true, true, 2, false, nil, nil, false)
    end
end

local openOptions

local function saveDialog()
    local input = lib.inputDialog('Save track', {
        { type = 'input', label = 'Track name', required = true, min = 3, max = 32 },
        { type = 'checkbox', label = 'Make it the active track now', checked = true },
    })
    if not input then return openOptions() end

    local pts = {}
    for i, p in ipairs(C.points) do
        pts[i] = { math.floor(p[1] * 10 + 0.5) / 10, math.floor(p[2] * 10 + 0.5) / 10, math.floor(p[3] * 10 + 0.5) / 10 }
    end
    TriggerLatentServerEvent('rsvx_karting:saveTrack', 200000, {
        label = input[1], width = C.width, points = pts, obstacles = C.obstacles, activate = input[2],
    })
    stop()
    notify('Saving the track...')
end

openOptions = function()
    if not C then return end
    lib.registerContext({
        id = 'rsvx_karting_creator',
        title = 'New track',
        canClose = true,
        options = {
            {
                title = ('%d m lap, %.1f m wide'):format(math.floor(C.preview.length), C.width),
                description = C.overlap
                    and 'Two parts of the track overlap at the red arrow. Make it narrower or drive that bit further apart.'
                    or 'Purple lines are the track edges, the tyres go just outside them. Orange boxes are the grid.',
                icon = C.overlap and 'triangle-exclamation' or 'circle-info',
                iconColor = C.overlap and '#d8352a' or nil,
                disabled = true,
            },
            { title = 'Save this track', icon = 'floppy-disk', onSelect = saveDialog },
            {
                title = 'Change the width', icon = 'left-right',
                onSelect = function()
                    local input = lib.inputDialog('Track width', {
                        { type = 'number', label = 'Metres', default = C.width, min = 3.5, max = 12, step = 0.5, precision = 1 },
                    })
                    if input and input[1] then
                        C.width = input[1]
                        buildPreview()
                    end
                    openOptions()
                end,
            },
            {
                title = 'Drive it again', icon = 'rotate-left', description = 'Throws this lap away and starts over',
                onSelect = function()
                    C.phase, C.points, C.obstacles, C.preview = 'ready', {}, {}, nil
                end,
            },
            { title = 'Cancel', icon = 'xmark', onSelect = stop },
        },
    })
    lib.showContext('rsvx_karting_creator')
end

local function finishLap()
    if C.travelled < 100 then
        return notify(('Keep going: a lap has to be at least 100 m (%d m so far).'):format(math.floor(C.travelled)), 'error')
    end
    C.phase = 'preview'
    buildPreview()
    openOptions()
end

local function run()
    while C do
        local ped = PlayerPedId()
        local veh = GetVehiclePedIsIn(ped, false)
        local ent = veh ~= 0 and veh or ped
        local pos = GetEntityCoords(ent)
        DisableControlAction(0, HORN, true)
        local menuOpen = lib.getOpenContextMenu() ~= nil

        if C.phase == 'ready' then
            text('**Track creator**  \nDrive to where the start line goes, on a straight, facing the way the race runs.  \n[E] start recording  \n[X] cancel')
            if not menuOpen and IsControlJustReleased(0, KEY_E) then
                if veh == 0 then
                    notify('Get in a vehicle first: the lap is recorded as you drive it.', 'error')
                else
                    local fwd = GetEntityForwardVector(ent)
                    C.phase, C.travelled = 'recording', 0.0
                    C.start, C.startDir = vector3(pos.x, pos.y, groundAt(pos)), fwd
                    C.points = { { pos.x, pos.y, C.start.z } }
                    C.last = pos
                end
            end
        elseif C.phase == 'recording' then
            local step = #(pos.xy - C.last.xy)
            if step >= Config.Creator.spacing then
                C.travelled = C.travelled + step
                C.last = pos
                C.points[#C.points + 1] = { pos.x, pos.y, groundAt(pos) }
            end

            text(('**Recording** %d m  \nDrive the racing line in the middle of the track.  \n[E] finish the lap  \n[G] drop a tyre stack here (slalom, chicane)  \n[X] cancel'):format(math.floor(C.travelled)))

            local st = C.start
            DrawMarker(1, st.x, st.y, st.z - 0.2, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 6.0, 6.0, 1.2, 255, 255, 255, 90, false, false, 2, false, nil, nil, false)
            for i = math.max(1, #C.points - 80), #C.points do
                local p = C.points[i]
                DrawMarker(28, p[1], p[2], p[3] + 0.15, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.18, 0.18, 0.18, 127, 0, 253, 200, false, false, 2, false, nil, nil, false)
            end
            for _, o in ipairs(C.obstacles) do
                DrawMarker(1, o[1], o[2], o[3], 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.9, 0.9, 1.0, 216, 53, 42, 200, false, false, 2, false, nil, nil, false)
            end

            if IsControlJustReleased(0, KEY_G) then
                C.obstacles[#C.obstacles + 1] = { pos.x, pos.y, groundAt(pos) }
            end

            -- back at the start line, heading the right way: that is the lap done
            local fwd = GetEntityForwardVector(ent)
            if C.travelled > 120 and #(pos.xy - st.xy) < 7.0 and fwd.x * C.startDir.x + fwd.y * C.startDir.y > 0.3 then
                finishLap()
            elseif IsControlJustReleased(0, KEY_E) then
                finishLap()
            end
        elseif C.phase == 'preview' then
            drawPreview()
            text('**Preview**  \n[E] track options  \n[X] discard')
            if not menuOpen and IsControlJustReleased(0, KEY_E) then openOptions() end
        end

        if C and not menuOpen and IsControlJustReleased(0, KEY_X) then
            stop()
            notify('Track creator closed. Nothing was saved.')
        end
        Wait(0)
    end
end

function StartTrackCreator()
    if C then return end
    if IsKartingDriver() then return notify('Leave the karting session first.', 'error') end
    local state = lib.callback.await('rsvx_karting:state', false)
    if not state or not state.admin then return notify('You need the karting admin permission.', 'error') end
    C = { phase = 'ready', points = {}, obstacles = {}, width = Config.Creator.width }
    CreateThread(run)
end

RegisterCommand('karttrack', StartTrackCreator, false)

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() and C then lib.hideTextUI() end
end)
