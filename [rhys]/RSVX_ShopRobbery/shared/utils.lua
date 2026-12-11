Utils = {}

function Utils.hash(h)
    if type(h) ~= 'number' then return h end
    return (math.tointeger(h) or math.floor(h)) & 0xFFFFFFFF
end

function Utils.debug(...)
    if Config.Debug then print(('[%s]'):format(RESOURCE), ...) end
end

function Utils.vec3(t)
    if not t then return nil end
    return vec3(t.x + 0.0, t.y + 0.0, t.z + 0.0)
end

function Utils.tvec(v, h)
    local t = { x = v.x, y = v.y, z = v.z }
    if h then t.w = h end
    return t
end

function Utils.round(n, d)
    local m = 10 ^ (d or 2)
    return math.floor(n * m + 0.5) / m
end

function Utils.deepcopy(o)
    if type(o) ~= 'table' then return o end
    local r = {}
    for k, v in pairs(o) do r[k] = Utils.deepcopy(v) end
    return r
end

function Utils.pointInPoly(p, points)
    local inside, j = false, #points
    for i = 1, #points do
        local a, b = points[i], points[j]
        if ((a.y > p.y) ~= (b.y > p.y)) and (p.x < (b.x - a.x) * (p.y - a.y) / (b.y - a.y) + a.x) then
            inside = not inside
        end
        j = i
    end
    return inside
end

function Utils.inZone(zone, p)
    if not zone then return false end
    if zone.type == 'sphere' then
        return #(p - Utils.vec3(zone.coords)) <= (zone.radius or 10.0)
    elseif zone.type == 'box' then
        local c = Utils.vec3(zone.coords)
        local s = zone.size or { x = 10, y = 10, z = 4 }
        local r = math.rad(-(zone.rotation or 0.0))
        local dx, dy = p.x - c.x, p.y - c.y
        local lx = dx * math.cos(r) - dy * math.sin(r)
        local ly = dx * math.sin(r) + dy * math.cos(r)
        return math.abs(lx) <= s.x / 2 and math.abs(ly) <= s.y / 2 and math.abs(p.z - c.z) <= s.z / 2
    elseif zone.type == 'poly' then
        local t = zone.thickness or 4.0
        if not zone.points or #zone.points < 3 then return false end
        local z = zone.points[1].z
        return math.abs(p.z - z) <= t and Utils.pointInPoly(p, zone.points)
    end
    return false
end

function Utils.zoneCenter(zone)
    if zone.type == 'poly' then
        local x, y, z = 0, 0, 0
        for _, pt in ipairs(zone.points) do x, y, z = x + pt.x, y + pt.y, z + pt.z end
        local n = #zone.points
        return vec3(x / n, y / n, z / n)
    end
    return Utils.vec3(zone.coords)
end

function Utils.validId(id)
    return type(id) == 'string' and id:match('^[%w_%-]+$') ~= nil and #id <= 48
end

function Utils.weightedPick(map)
    local total = 0
    for _, v in pairs(map) do total = total + (v.weight or 1) end
    local roll, acc = math.random() * total, 0
    for k, v in pairs(map) do
        acc = acc + (v.weight or 1)
        if roll <= acc then return k end
    end
    return next(map)
end
