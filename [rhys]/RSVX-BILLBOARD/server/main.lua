local Boards = {}
local Ready = false

local function num(v, lo, hi)
    v = tonumber(v)
    if not v or v ~= v or v < lo or v > hi then return nil end
    return v
end

local function who(src)
    local id = GetPlayerIdentifierByType(src, 'license') or GetPlayerIdentifierByType(src, 'fivem') or ('src:' .. src)
    return (GetPlayerName(src) or '?'):sub(1, 32) .. ' ' .. id:sub(1, 30)
end

local function label(v, fallback)
    if type(v) ~= 'string' then return fallback end
    v = v:gsub('[%c<>]', ''):sub(1, 64)
    return v ~= '' and v or fallback
end

local function placement(p)
    if type(p) ~= 'table' then return nil end
    local s = Config.Placer
    local out = {
        x = num(p.x, -10000, 10000), y = num(p.y, -10000, 10000), z = num(p.z, -500, 3000),
        heading = num(p.heading, -720, 720),
        width = num(p.width, s.minSize, s.maxSize), height = num(p.height, s.minSize, s.maxSize),
    }
    for _, v in pairs(out) do if v == nil then return nil end end
    out.heading = out.heading % 360
    return out
end

local function texture(t)
    if type(t) ~= 'table' or type(t.targets) ~= 'table' then return nil end
    local out = {
        preset = type(t.preset) == 'string' and t.preset:sub(1, 48) or nil,
        width = num(t.width, 16, 4096) or 1024,
        height = num(t.height, 16, 4096) or 1024,
        targets = {},
    }
    for i = 1, math.min(#t.targets, 16) do
        local pair = t.targets[i]
        if type(pair) == 'table' and type(pair[1]) == 'string' and type(pair[2]) == 'string' then
            local txd, tex = pair[1]:match('^%s*(.-)%s*$'), pair[2]:match('^%s*(.-)%s*$')
            if txd ~= '' and tex ~= '' and #txd <= 64 and #tex <= 64 then
                out.targets[#out.targets + 1] = { txd, tex }
            end
        end
    end
    if #out.targets == 0 then return nil end
    if type(t.coords) == 'table' then
        local x, y, z = num(t.coords.x, -10000, 10000), num(t.coords.y, -10000, 10000), num(t.coords.z, -500, 3000)
        if x and y and z then out.coords = { x = x, y = y, z = z } end
    end
    return out
end

local function wrap(list)
    local out = {}
    if type(list) ~= 'table' then return out end
    for i = 1, math.min(#list, 6) do
        local s = list[i]
        if type(s) == 'table' then
            local w, t = num(s.width, Config.Placer.minSize, Config.Placer.maxSize), num(s.turn, -170, 170)
            if w and t then out[#out + 1] = { width = w, turn = t } end
        end
    end
    return out
end

local function sizeOf(b)
    if b.mode == 'texture' then return b.texture.width, b.texture.height end
    local p = b.placement
    local width = p.width
    for i = 1, #(p.wrap or {}) do width = width + p.wrap[i].width end
    return Design.sizeFor(width, p.height)
end

local function broadcast(b)
    Boards[b.id] = b
    TriggerClientEvent('rsvx_billboards:upsert', -1, b)
end

local function guard(src)
    return Ready and Permissions.canEdit(src)
end

CreateThread(function()
    Storage.init()
    for _, b in ipairs(Storage.all()) do
        if b.design then Boards[b.id] = b end
    end
    Ready = true
    TriggerClientEvent('rsvx_billboards:sync', -1, Boards)
end)

lib.callback.register('rsvx_billboards:list', function()
    while not Ready do Wait(100) end
    return Boards
end)

lib.callback.register('rsvx_billboards:canEdit', function(src)
    return Permissions.canEdit(src)
end)

lib.callback.register('rsvx_billboards:editorState', function(src)
    if not guard(src) then return nil end
    local presets = {}
    for i = 1, #Presets do
        local p = Presets[i]
        presets[i] = { key = p.key, label = p.label, width = p.width, height = p.height, targets = p.targets, coords = p.coords }
    end
    return { templates = Storage.templates(), presets = presets, fonts = Config.Fonts, maxSlides = Config.Design.maxSlides }
end)

lib.callback.register('rsvx_billboards:createOverlay', function(src, p, name)
    if not guard(src) then return false end
    p = placement(p)
    if not p then return false end
    local w, h = Design.sizeFor(p.width, p.height)
    local b = {
        label = label(name, 'Billboard'), mode = 'overlay', enabled = true, lit = true,
        distance = Config.Streaming.defaultDistance, placement = p, design = Design.default(w, h),
    }
    b.id = Storage.insert(b, who(src))
    if not b.id then return false end
    b.label = b.label == 'Billboard' and ('Billboard #' .. b.id) or b.label
    Storage.update(b, who(src))
    broadcast(b)
    return b.id
end)

lib.callback.register('rsvx_billboards:createTexture', function(src, data)
    if not guard(src) or type(data) ~= 'table' then return false end
    local t
    if data.preset then
        for i = 1, #Presets do
            if Presets[i].key == data.preset then t = texture({ preset = Presets[i].key, width = Presets[i].width, height = Presets[i].height, targets = Presets[i].targets, coords = Presets[i].coords }) end
        end
    else
        t = texture(data)
    end
    if not t then return false end
    local b = {
        label = label(data.label, 'Texture board'), mode = 'texture', enabled = true, lit = true,
        distance = Config.Streaming.defaultDistance, texture = t, design = Design.default(t.width, t.height),
    }
    b.id = Storage.insert(b, who(src))
    if not b.id then return false end
    broadcast(b)
    return b.id
end)

lib.callback.register('rsvx_billboards:save', function(src, data)
    if not guard(src) or type(data) ~= 'table' then return false end
    local b = Boards[tonumber(data.id)]
    if not b then return false end
    b.label = label(data.label, b.label)
    b.enabled = data.enabled ~= false
    b.lit = data.lit ~= false
    b.distance = num(data.distance, 25, 2000) or b.distance
    if b.mode == 'overlay' then
        b.placement.frame = num(data.frame, 0, 3) or 0
        b.placement.glow = data.glow == true
        b.placement.wrap = wrap(data.wrap)
    end
    if b.mode == 'texture' and data.texture then
        b.texture = texture(data.texture) or b.texture
    end
    local w, h = sizeOf(b)
    b.design = Design.sanitize(Design.fit(Design.sanitize(data.design), w, h), w, h)
    Storage.update(b, who(src))
    broadcast(b)
    return true
end)

lib.callback.register('rsvx_billboards:place', function(src, id, p)
    if not guard(src) then return false end
    local b = Boards[tonumber(id)]
    p = placement(p)
    if not b or b.mode ~= 'overlay' or not p then return false end
    p.frame, p.glow, p.wrap = b.placement.frame, b.placement.glow, b.placement.wrap
    b.placement = p
    local w, h = sizeOf(b)
    b.design = Design.sanitize(Design.fit(b.design, w, h), w, h)
    Storage.update(b, who(src))
    broadcast(b)
    return true
end)

lib.callback.register('rsvx_billboards:delete', function(src, id)
    if not guard(src) then return false end
    id = tonumber(id)
    if not Boards[id] then return false end
    Storage.delete(id)
    Boards[id] = nil
    TriggerClientEvent('rsvx_billboards:remove', -1, id)
    return true
end)

lib.callback.register('rsvx_billboards:applyAll', function(src, design)
    if not guard(src) then return false end
    local clean = Design.sanitize(design)
    local by, count = who(src), 0
    for _, b in pairs(Boards) do
        local w, h = sizeOf(b)
        b.design = Design.sanitize(Design.fit(clean, w, h), w, h)
        Storage.update(b, by)
        count = count + 1
    end
    TriggerClientEvent('rsvx_billboards:sync', -1, Boards)
    return count
end)

lib.callback.register('rsvx_billboards:saveTemplate', function(src, name, design)
    if not guard(src) then return false end
    local id = Storage.addTemplate(label(name, 'Template'), Design.sanitize(design), who(src))
    return id and Storage.templates() or false
end)

lib.callback.register('rsvx_billboards:deleteTemplate', function(src, id)
    if not guard(src) then return false end
    Storage.deleteTemplate(tonumber(id))
    return Storage.templates()
end)

lib.callback.register('rsvx_billboards:teleport', function(src, id)
    if not guard(src) then return false end
    local b = Boards[tonumber(id)]
    if not b then return false end
    if b.mode == 'overlay' then return b.placement end
    return b.texture and b.texture.coords or false
end)
