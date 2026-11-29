-- Track editor for admins, working on the active track:
--   tyres     grab, move, add and delete tyre stacks by hand
--   grid      place the starting grid slot by slot
--   attendant move the sign-on attendant
-- /kartedit, or Edit this track in the marshal and admin tools.

local E = nil

local KEY_E, KEY_G, KEY_H, KEY_X, KEY_ENTER = 38, 47, 74, 73, 191

local function notify(msg, kind)
    lib.notify({ title = 'Track editor', description = msg, type = kind or 'inform', duration = 6000 })
end

local function text(msg)
    if E.text ~= msg then
        E.text = msg
        lib.showTextUI(msg, { position = 'left-center' })
    end
end

local function close()
    lib.hideTextUI()
    if E and E.held and DoesEntityExist(E.held.obj) then
        SetEntityCoordsNoOffset(E.held.obj, E.held.x, E.held.y, E.held.z, false, false, false)
    end
    E = nil
end

local function copy(list)
    local out = {}
    for i, v in ipairs(list or {}) do
        local row = {}
        for k, x in ipairs(v) do row[k] = x end
        out[i] = row
    end
    return out
end

--- Where the camera is pointing on the ground, ignoring props and vehicles.
local function aim()
    local cam = GetGameplayCamCoord()
    local rot = GetGameplayCamRot(2)
    local rx, rz = math.rad(rot.x), math.rad(rot.z)
    local dir = vector3(-math.sin(rz) * math.abs(math.cos(rx)), math.cos(rz) * math.abs(math.cos(rx)), math.sin(rx))
    local to = cam + dir * 80.0
    local ray = StartExpensiveSynchronousShapeTestLosProbe(cam.x, cam.y, cam.z, to.x, to.y, to.z, 1, PlayerPedId(), 4)
    local _, hit, pos = GetShapeTestResult(ray)
    if hit == 1 or hit == true then return pos end
end

local function nearestStack(pos)
    local best, bd = nil, 1.6 * 1.6
    for _, o in ipairs(Track.objects) do
        if not o.removed and DoesEntityExist(o.obj) then
            local d = (o.x - pos.x) ^ 2 + (o.y - pos.y) ^ 2
            if d < bd and (o.gen or o.added) then best, bd = o, d end
        end
    end
    return best
end

local function modelBottom(hash)
    local mn = GetModelDimensions(hash)
    return mn.z
end

-- ---------------------------------------------------------------------------
-- tyres
-- ---------------------------------------------------------------------------

local function writeAdded(o)
    local pl = Track.placement
    local lx, ly = Geometry.toLocal(pl, o.x, o.y)
    E.added[o.added] = { lx, ly, (o.z + o.bottom) - pl.z, (o.h - pl.h) % 360.0 }
end

-- A generated stack that is touched becomes a hand-placed one: its original
-- spot goes on the removed list and it is added back where it is put down.
local function adopt(o)
    if o.added then return end
    local pl = Track.placement
    E.removed[#E.removed + 1] = { o.lx, o.ly }
    o.gen = false
    o.bottom = modelBottom(o.hash)
    E.added[#E.added + 1] = false
    o.added = #E.added
    writeAdded(o)
end

local function tyresFrame()
    local pos = aim()
    if E.held then
        local o = E.held
        if pos then
            o.x, o.y, o.z = pos.x, pos.y, pos.z - o.bottom
            SetEntityCoordsNoOffset(o.obj, o.x, o.y, o.z, false, false, false)
        end
        text('**Tyres**: moving a stack  \n[E] put it down  \n[H] delete it  \n[X] drop it back where it was')
        if IsControlJustReleased(0, KEY_E) then
            writeAdded(o)
            E.held, E.dirty = nil, true
        elseif IsDisabledControlJustReleased(0, KEY_H) then
            if DoesEntityExist(o.obj) then DeleteEntity(o.obj) end
            E.added[o.added] = false -- compacted on save
            o.removed, E.held, E.dirty = true, nil, true
        elseif IsControlJustReleased(0, KEY_X) then
            SetEntityCoordsNoOffset(o.obj, E.heldFrom.x, E.heldFrom.y, E.heldFrom.z, false, false, false)
            o.x, o.y, o.z = E.heldFrom.x, E.heldFrom.y, E.heldFrom.z
            writeAdded(o)
            E.held = nil
        end
        return
    end

    local o = pos and nearestStack(pos)
    if pos then
        DrawMarker(25, pos.x, pos.y, pos.z + 0.03, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.8, 0.8, 0.8, 255, 255, 255, 160, false, false, 2, false, nil, nil, false)
    end
    if o then
        DrawMarker(0, o.x, o.y, o.z + 1.6, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.4, 0.4, 0.4, 127, 0, 253, 230, true, true, 2, false, nil, nil, false)
    end
    text('**Tyres**: aim at a stack  \n[E] pick it up  \n[G] new stack where you aim  \n[H] delete the stack you aim at  \n[ENTER] save    [X] leave without saving')

    if o and IsControlJustReleased(0, KEY_E) then
        adopt(o)
        E.held, E.heldFrom = o, vector3(o.x, o.y, o.z)
    elseif o and IsDisabledControlJustReleased(0, KEY_H) then
        if o.added then E.added[o.added] = false else E.removed[#E.removed + 1] = { o.lx, o.ly } end
        if DoesEntityExist(o.obj) then DeleteEntity(o.obj) end
        o.removed, E.dirty = true, true
    elseif pos and IsControlJustReleased(0, KEY_G) then
        local m = joaat(Config.Props.barrier.models[1])
        lib.requestModel(m, 5000)
        local bottom = modelBottom(m)
        local obj = CreateObjectNoOffset(m, pos.x, pos.y, pos.z - bottom, false, false, false)
        FreezeEntityPosition(obj, true)
        local n = { obj = obj, model = Config.Props.barrier.models[1], hash = m, x = pos.x, y = pos.y, z = pos.z - bottom, h = 0.0, bottom = bottom }
        E.added[#E.added + 1] = false
        n.added = #E.added
        writeAdded(n)
        Track.objects[#Track.objects + 1] = n
        E.dirty = true
    end
end

-- ---------------------------------------------------------------------------
-- grid
-- ---------------------------------------------------------------------------

local function gridFrame()
    local ped = PlayerPedId()
    local veh = GetVehiclePedIsIn(ped, false)
    local ent = veh ~= 0 and veh or ped
    local pos, fwd = GetEntityCoords(ent), GetEntityForwardVector(ent)
    local pl = Track.placement

    for i, g in ipairs(E.grid) do
        local x, y = Geometry.toWorld(pl, g[1], g[2])
        local tx, ty = Geometry.dirWorld(pl, g[4], g[5])
        local z = pl.z + g[3]
        DrawMarker(43, x, y, z + 0.05, 0.0, 0.0, 0.0, 0.0, 0.0, math.deg(math.atan(-tx, ty)), 1.1, 1.9, 0.05, 242, 157, 29, 170, false, false, 2, false, nil, nil, false)
        DrawMarker(2, x + tx * 1.2, y + ty * 1.2, z + 0.4, 0.0, 0.0, 0.0, 90.0, 0.0, math.deg(math.atan(-tx, ty)), 0.3, 0.3, 0.3, 255, 255, 255, 200, false, false, 2, false, nil, nil, false)
        if #(pos.xy - vector2(x, y)) < 25.0 then
            SetDrawOrigin(x, y, z + 1.0, 0)
            SetTextScale(0.0, 0.45)
            SetTextFont(4)
            SetTextCentre(true)
            SetTextOutline()
            BeginTextCommandDisplayText('STRING')
            AddTextComponentSubstringPlayerName(tostring(i))
            EndTextCommandDisplayText(0.0, 0.0)
            ClearDrawOrigin()
        end
    end

    text(('**Grid**: %d slots  \nPark where the next slot goes, facing the start line.  \n[E] set slot %d here  \n[H] remove the last slot  \n[ENTER] save    [X] leave without saving'):format(#E.grid, #E.grid + 1))

    if IsControlJustReleased(0, KEY_E) then
        if #E.grid >= 24 then return notify('24 slots is the most a grid can have.', 'error') end
        local found, ground = GetGroundZFor_3dCoord(pos.x, pos.y, pos.z + 1.0, false)
        local lx, ly = Geometry.toLocal(pl, pos.x, pos.y)
        local tx, ty = Geometry.dirLocal(pl, fwd.x, fwd.y)
        local len = math.sqrt(tx * tx + ty * ty)
        E.grid[#E.grid + 1] = { lx, ly, (found and ground or pos.z - 0.5) - pl.z, tx / len, ty / len }
        E.gridDirty = true
    elseif IsDisabledControlJustReleased(0, KEY_H) and #E.grid > 0 then
        E.grid[#E.grid] = nil
        E.gridDirty = true
    end
end

-- ---------------------------------------------------------------------------

local function save()
    local payload = {}
    if E.mode == 'tyres' and E.dirty then
        local added = {}
        for _, a in ipairs(E.added) do
            if a then added[#added + 1] = a end
        end
        payload.removed, payload.added = E.removed, added
    elseif E.mode == 'grid' and E.gridDirty then
        payload.grid = E.grid
    end
    if next(payload) then
        TriggerLatentServerEvent('rsvx_karting:saveEdits', 100000, payload)
    else
        notify('Nothing had changed.')
    end
    close()
end

local function run()
    while E do
        DisableControlAction(0, 86, true) -- horn on E
        DisableControlAction(0, 74, true) -- headlights on H
        if E.mode == 'tyres' then tyresFrame() else gridFrame() end

        if E and not E.held then
            if IsControlJustReleased(0, KEY_ENTER) then
                save()
            elseif IsControlJustReleased(0, KEY_X) then
                local dirty = E.dirty or E.gridDirty
                close()
                if dirty then
                    -- put the props back as they were
                    local p = lib.callback.await('rsvx_karting:layout', false)
                    if p then TriggerEvent('rsvx_karting:layout', p) end
                end
                notify('Left the editor. Nothing was saved.')
            end
        end
        Wait(0)
    end
end

local function begin(mode)
    if E then return end
    if not Track.placement then return notify('The track has not been placed yet.', 'error') end
    local ed = Track.edits or {}
    E = { mode = mode, removed = copy(ed.removed), added = copy(ed.added), grid = copy(ed.grid) }

    if mode == 'grid' and #E.grid == 0 then
        notify('This track uses the automatic grid. Each slot you set replaces it, starting from pole.')
    elseif mode == 'grid' then
        notify('Showing the current grid. [H] takes slots off the back; set new ones with [E].')
    elseif mode == 'tyres' and not Track.spawned then
        close()
        return notify('Go to the track first so its tyres are loaded.', 'error')
    end
    CreateThread(run)
end

function OpenTrackEditor()
    local state = lib.callback.await('rsvx_karting:state', false)
    if not state or not state.admin then return notify('You need the karting admin permission.', 'error') end
    local session = state.session
    lib.registerContext({
        id = 'rsvx_karting_editor',
        title = ('Edit %s'):format(Config.Track.label or Config.Track.id),
        menu = 'rsvx_karting_main',
        options = {
            { title = 'Move tyres', icon = 'hand', description = 'Pick up, move, add or delete tyre stacks by aiming at them', onSelect = function() begin('tyres') end },
            {
                title = 'Set the starting grid', icon = 'table-cells', description = session and 'Not while a session is running' or 'Park on each slot in turn, pole first',
                disabled = session ~= nil, onSelect = function() begin('grid') end,
            },
            {
                title = 'Use the automatic grid', icon = 'wand-magic-sparkles', description = 'Throws away a hand-placed grid',
                disabled = session ~= nil or #(Track.edits.grid or {}) == 0,
                onSelect = function() TriggerLatentServerEvent('rsvx_karting:saveEdits', 10000, { grid = {} }) end,
            },
            {
                title = 'Move the sign-on attendant here', icon = 'person', description = 'Where you stand, facing the way you face',
                onSelect = function() ExecuteCommand('kartdesk') end,
            },
            {
                title = 'Put every tyre back', icon = 'rotate-left', description = 'Undoes all hand edits to the tyres on this track',
                disabled = #(Track.edits.removed or {}) == 0 and #(Track.edits.added or {}) == 0,
                onSelect = function()
                    local ok = lib.alertDialog({ header = 'Put every tyre back?', content = 'All moved, added and deleted stacks go back to how the layout places them.', centered = true, cancel = true })
                    if ok == 'confirm' then TriggerLatentServerEvent('rsvx_karting:saveEdits', 10000, { removed = {}, added = {} }) end
                end,
            },
        },
    })
    lib.showContext('rsvx_karting_editor')
end

RegisterCommand('kartedit', OpenTrackEditor, false)

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() and E then lib.hideTextUI() end
end)
