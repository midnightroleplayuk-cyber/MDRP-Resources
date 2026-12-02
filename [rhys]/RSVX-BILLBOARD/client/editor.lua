local Editor = { open = false, state = nil }

local function boardList()
    local me = GetEntityCoords(PlayerPedId())
    local out = {}
    for _, b in pairs(Billboards.boards) do
        local copy = {}
        for k, v in pairs(b) do copy[k] = v end
        local pos
        if b.mode == 'overlay' and b.placement then
            pos = vector3(b.placement.x, b.placement.y, b.placement.z)
        elseif b.texture and b.texture.coords then
            pos = vector3(b.texture.coords.x, b.texture.coords.y, b.texture.coords.z)
        end
        copy.dist = pos and math.floor(#(me - pos)) or nil
        out[#out + 1] = copy
    end
    table.sort(out, function(a, b) return a.id < b.id end)
    return out
end

local function focus(on)
    SetNuiFocus(on, on)
    SetNuiFocusKeepInput(false)
end

function Editor.show(select)
    if not Editor.state then
        Editor.state = lib.callback.await('rsvx_billboards:editorState', false)
        if not Editor.state then
            lib.notify({ title = 'Billboards', description = 'You do not have access to the billboard editor.', type = 'error' })
            return
        end
    end
    Editor.open = true
    SendNUIMessage({
        action = 'open',
        boards = boardList(),
        templates = Editor.state.templates,
        presets = Editor.state.presets,
        fonts = Editor.state.fonts,
        maxSlides = Editor.state.maxSlides,
        select = select,
    })
    focus(true)
end

function Editor.hide(keepPreviews)
    Editor.open = false
    SendNUIMessage({ action = 'close' })
    focus(false)
    if not keepPreviews then Billboards.clearPreview() end
end

RegisterCommand(Config.Command, function()
    if Placer.active then return end
    Editor.state = nil
    Editor.show()
end, false)

RegisterNetEvent('rsvx_billboards:upsert', function()
    if Editor.open then SendNUIMessage({ action = 'boards', boards = boardList() }) end
end)

RegisterNetEvent('rsvx_billboards:remove', function()
    if Editor.open then SendNUIMessage({ action = 'boards', boards = boardList() }) end
end)

RegisterNetEvent('rsvx_billboards:sync', function()
    if Editor.open then
        Wait(0)
        SendNUIMessage({ action = 'boards', boards = boardList() })
    end
end)

RegisterNUICallback('close', function(_, cb)
    Editor.hide(false)
    cb(true)
end)

RegisterNUICallback('preview', function(data, cb)
    local id = tonumber(data.id)
    if id and Billboards.boards[id] and type(data.design) == 'table' then
        Billboards.preview(id, data.design)
    end
    cb(true)
end)

RegisterNUICallback('revert', function(data, cb)
    local id = tonumber(data.id)
    if id then Billboards.clearPreview(id) end
    cb(true)
end)

RegisterNUICallback('save', function(data, cb)
    local ok = lib.callback.await('rsvx_billboards:save', false, data.board)
    if ok then Billboards.clearPreview(tonumber(data.board and data.board.id)) end
    cb(ok)
end)

RegisterNUICallback('placeNew', function(data, cb)
    cb(true)
    Editor.hide(true)
    CreateThread(function()
        local p = Placer.run(nil)
        local id
        if p then id = lib.callback.await('rsvx_billboards:createOverlay', false, p, data.label) end
        Wait(250)
        Editor.show(id or nil)
    end)
end)

RegisterNUICallback('reposition', function(data, cb)
    cb(true)
    local id = tonumber(data.id)
    local b = id and Billboards.boards[id]
    if not b or b.mode ~= 'overlay' then return end
    Editor.hide(true)
    CreateThread(function()
        Billboards.hidden[id] = true
        local p = Placer.run(b.placement)
        Billboards.hidden[id] = nil
        if p then lib.callback.await('rsvx_billboards:place', false, id, p) end
        Wait(250)
        Editor.show(id)
    end)
end)

RegisterNUICallback('createTexture', function(data, cb)
    cb(lib.callback.await('rsvx_billboards:createTexture', false, data) or false)
end)

RegisterNUICallback('delete', function(data, cb)
    cb(lib.callback.await('rsvx_billboards:delete', false, tonumber(data.id)) or false)
end)

RegisterNUICallback('applyAll', function(data, cb)
    cb(lib.callback.await('rsvx_billboards:applyAll', false, data.design) or false)
end)

RegisterNUICallback('saveTemplate', function(data, cb)
    local list = lib.callback.await('rsvx_billboards:saveTemplate', false, data.name, data.design)
    if list then Editor.state.templates = list end
    cb(list or false)
end)

RegisterNUICallback('deleteTemplate', function(data, cb)
    local list = lib.callback.await('rsvx_billboards:deleteTemplate', false, tonumber(data.id))
    if list then Editor.state.templates = list end
    cb(list or false)
end)

local function lookAt(id, after)
    Editor.hide(true)
    CreateThread(function()
        lib.showTextUI('[Backspace] Back to editor', { position = 'left-center' })
        while true do
            Wait(0)
            DisableControlAction(0, 177, true)
            DisableControlAction(0, 194, true)
            DisableControlAction(0, 200, true)
            if IsDisabledControlJustPressed(0, 177) or IsDisabledControlJustPressed(0, 194) or IsDisabledControlJustPressed(0, 200) then break end
        end
        lib.hideTextUI()
        Wait(150)
        Editor.show(id)
        if after then after() end
    end)
end

RegisterNUICallback('teleport', function(data, cb)
    cb(true)
    local id = tonumber(data.id)
    local p = lib.callback.await('rsvx_billboards:teleport', false, id)
    if not p then
        lib.notify({ title = 'Billboards', description = 'This board has no location set.', type = 'error' })
        return
    end
    local ped = PlayerPedId()
    local target = vector3(p.x, p.y, p.z)
    if p.heading then
        local n = Geometry.normal(p.heading)
        local back = math.max(10.0, (p.width or 8.0) * 1.5)
        target = target + n * back
    end
    local found, ground = GetGroundZFor_3dCoord(target.x, target.y, target.z + 50.0, false)
    SetEntityCoords(ped, target.x, target.y, found and ground or target.z, false, false, false, false)
    if p.heading then SetEntityHeading(ped, (p.heading + 180.0) % 360) end
    lookAt(id)
end)

RegisterNUICallback('look', function(data, cb)
    cb(true)
    lookAt(tonumber(data.id))
end)
