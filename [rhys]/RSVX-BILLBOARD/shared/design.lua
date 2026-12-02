Design = {}

local function clamp(v, lo, hi, fallback)
    v = tonumber(v)
    if not v or v ~= v then return fallback end
    if v < lo then return lo end
    if v > hi then return hi end
    return v
end

local function str(v, max, fallback)
    if type(v) ~= 'string' then return fallback end
    if #v > max then v = v:sub(1, max) end
    return v
end

local function colour(v, fallback)
    if type(v) == 'string' and (v:match('^#%x%x%x%x%x%x$') or v:match('^#%x%x%x%x%x%x%x%x$')) then return v end
    return fallback
end

local function oneOf(v, list, fallback)
    for i = 1, #list do if list[i] == v then return v end end
    return fallback
end

local function hostAllowed(url)
    local hosts = Config.Design.allowedImageHosts
    if not hosts or #hosts == 0 then return true end
    local host = url:match('^https://([^/:]+)')
    if not host then return false end
    host = host:lower()
    for i = 1, #hosts do
        local h = hosts[i]:lower()
        if host == h or host:sub(-#h - 1) == '.' .. h then return true end
    end
    return false
end

local function media(v)
    if type(v) ~= 'string' or v == '' then return '' end
    v = v:sub(1, 1000)
    if v:match('^assets/[%w_%-%.]+$') then return v end
    if v:match('^https://[%w%-%.]+') and not v:find('[\"<>\\]') and hostAllowed(v) then return v end
    return ''
end

function Design.sizeFor(width, height)
    local aspect = math.max(width, 0.01) / math.max(height, 0.01)
    local w = Config.Design.width
    local h = math.floor(w / aspect + 0.5)
    if h < 128 then
        h = 128
        w = math.min(4096, math.floor(h * aspect + 0.5))
    end
    return w, math.floor(clamp(h, 128, 4096, 512))
end

function Design.default(w, h)
    w, h = w or 1024, h or 512
    local logoW = math.floor(w * 0.6)
    local logoH = math.floor(logoW * 212 / 720)
    return {
        width = w,
        height = h,
        background = { type = 'color', color = '#000000', color2 = '#7d00fd', angle = 135, src = '', fit = 'cover' },
        layers = {
            { id = 'bar', type = 'rect', name = 'Accent bar', x = 0, y = h - math.floor(h * 0.06), w = w, h = math.floor(h * 0.06), rotation = 0, opacity = 1, color = '#7d00fd', borderColor = '#000000', borderWidth = 0 },
            { id = 'logo', type = 'image', name = 'Logo', x = math.floor((w - logoW) / 2), y = math.floor((h - logoH) / 2) - math.floor(h * 0.03), w = logoW, h = logoH, rotation = 0, opacity = 1, src = 'assets/logo.png', fit = 'contain' },
        },
    }
end

local ANIMS = { 'none', 'pulse', 'blink', 'fade', 'slide-left', 'slide-up', 'zoom', 'spin', 'float' }
local LAYER_TYPES = { 'text', 'image', 'video', 'rect' }
local FITS = { 'cover', 'contain', 'fill' }
local ALIGN = { 'left', 'center', 'right' }
local VALIGN = { 'top', 'middle', 'bottom' }

local function layer(l, w, h)
    if type(l) ~= 'table' then return nil end
    local t = oneOf(l.type, LAYER_TYPES, nil)
    if not t then return nil end
    local out = {
        id = str(l.id, 32, tostring(math.random(100000, 999999))),
        type = t,
        name = str(l.name, 48, t),
        x = clamp(l.x, -w * 2, w * 3, 0),
        y = clamp(l.y, -h * 2, h * 3, 0),
        w = clamp(l.w, 1, w * 4, 100),
        h = clamp(l.h, 1, h * 4, 100),
        rotation = clamp(l.rotation, -360, 360, 0),
        opacity = clamp(l.opacity, 0, 1, 1),
        hidden = l.hidden == true,
        anim = oneOf(l.anim, ANIMS, 'none'),
        animSpeed = clamp(l.animSpeed, 0.2, 60, 2),
    }
    if t == 'text' then
        out.text = str(l.text, Config.Design.maxTextLength, '')
        out.font = str(l.font, 48, 'Bahnschrift')
        out.size = clamp(l.size, 4, 1200, 64)
        out.color = colour(l.color, '#ffffff')
        out.weight = math.floor(clamp(l.weight, 100, 900, 700) / 100) * 100
        out.italic = l.italic == true
        out.align = oneOf(l.align, ALIGN, 'left')
        out.valign = oneOf(l.valign, VALIGN, 'top')
        out.lineHeight = clamp(l.lineHeight, 0.5, 3, 1.1)
        out.letterSpacing = clamp(l.letterSpacing, -20, 100, 0)
        out.uppercase = l.uppercase == true
        out.shadow = l.shadow == true
        out.strokeColor = colour(l.strokeColor, '#000000')
        out.strokeWidth = clamp(l.strokeWidth, 0, 40, 0)
        out.scroll = oneOf(l.scroll, { 'none', 'left', 'right' }, 'none')
        out.scrollSpeed = clamp(l.scrollSpeed, 10, 2000, 120)
    elseif t == 'image' or t == 'video' then
        out.src = media(l.src)
        out.fit = oneOf(l.fit, FITS, 'cover')
    elseif t == 'rect' then
        out.color = colour(l.color, '#7d00fd')
        out.borderColor = colour(l.borderColor, '#000000')
        out.borderWidth = clamp(l.borderWidth, 0, 200, 0)
    end
    return out
end

local function fitLayers(list, sx, sy, s)
    local out = {}
    for i = 1, #(list or {}) do
        local l = {}
        for k, v in pairs(list[i]) do l[k] = v end
        l.x, l.w = l.x * sx, l.w * sx
        l.y, l.h = l.y * sy, l.h * sy
        if l.size then l.size = l.size * s end
        out[i] = l
    end
    return out
end

function Design.fit(d, w, h)
    if d.width == w and d.height == h then return d end
    local sx, sy = w / d.width, h / d.height
    local s = math.min(sx, sy)
    local out = { width = w, height = h, background = d.background, layers = fitLayers(d.layers, sx, sy, s), scroll = d.scroll, extra = {} }
    for i = 1, #(d.extra or {}) do
        out.extra[i] = { background = d.extra[i].background, layers = fitLayers(d.extra[i].layers, sx, sy, s) }
    end
    return out
end

local DIRECTIONS = { 'up', 'down', 'left', 'right', 'fade' }

local function background(bg)
    bg = type(bg) == 'table' and bg or {}
    return {
        type = oneOf(bg.type, { 'color', 'gradient', 'image' }, 'color'),
        color = colour(bg.color, '#000000'),
        color2 = colour(bg.color2, '#7d00fd'),
        angle = clamp(bg.angle, 0, 360, 135),
        src = media(bg.src),
        fit = oneOf(bg.fit, FITS, 'cover'),
    }
end

local function layers(list, w, h)
    local out = {}
    if type(list) ~= 'table' then return out end
    for i = 1, math.min(#list, Config.Design.maxLayers) do
        local l = layer(list[i], w, h)
        if l then out[#out + 1] = l end
    end
    return out
end

function Design.sanitize(d, w, h)
    if type(d) ~= 'table' then return Design.default(w, h) end
    w = math.floor(clamp(w or d.width, 64, 4096, 1024))
    h = math.floor(clamp(h or d.height, 64, 4096, 512))
    local sc = type(d.scroll) == 'table' and d.scroll or {}
    local out = {
        width = w,
        height = h,
        background = background(d.background),
        layers = layers(d.layers, w, h),
        extra = {},
        scroll = {
            seconds = clamp(sc.seconds, 2, 600, 8),
            speed = clamp(sc.speed, 0.2, 10, 1.2),
            direction = oneOf(sc.direction, DIRECTIONS, 'up'),
            mode = oneOf(sc.mode, { 'slides', 'continuous' }, 'slides'),
            pps = clamp(sc.pps, 10, 2000, 120),
        },
    }
    if type(d.extra) == 'table' then
        for i = 1, math.min(#d.extra, Config.Design.maxSlides - 1) do
            local p = d.extra[i]
            if type(p) == 'table' then
                out.extra[#out.extra + 1] = { background = background(p.background), layers = layers(p.layers, w, h) }
            end
        end
    end
    return out
end
