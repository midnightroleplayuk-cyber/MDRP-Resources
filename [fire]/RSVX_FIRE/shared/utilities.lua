Utils = {}

function Utils.dist(a, b)
    local dx, dy, dz = a.x - b.x, a.y - b.y, (a.z or 0) - (b.z or 0)
    return math.sqrt(dx * dx + dy * dy + dz * dz)
end

function Utils.dist2d(a, b)
    local dx, dy = a.x - b.x, a.y - b.y
    return math.sqrt(dx * dx + dy * dy)
end

function Utils.clamp(v, lo, hi)
    if v < lo then return lo elseif v > hi then return hi end
    return v
end

function Utils.round(v, n)
    local m = 10 ^ (n or 0)
    return math.floor(v * m + 0.5) / m
end

function Utils.count(t)
    local n = 0
    for _ in pairs(t) do n = n + 1 end
    return n
end

-- Pure simulation maths, shared so it can be unit tested outside the game.
Sim = {}

function Sim.grow(intensity, growth, weatherFactor)
    return Utils.clamp(intensity + growth * weatherFactor * (1.15 - intensity / 100), 0, 100)
end

-- New fire point offset from `from`, biased downwind (wind = heading in degrees).
function Sim.spreadPoint(from, wind, minD, maxD, rnd)
    rnd = rnd or math.random
    local angle = math.rad(wind + (rnd() - 0.5) * 140)
    local d = minD + rnd() * (maxD - minD)
    return { x = from.x - math.sin(angle) * d, y = from.y + math.cos(angle) * d, z = from.z }
end

-- Intensity removed by one application. Negative effectiveness makes the fire worse.
function Sim.knockdown(effectiveness, power, flow, distance, radius)
    if distance > radius then return 0 end
    local falloff = 1 - (distance / radius) * 0.6
    return effectiveness * power * flow * falloff * 6
end

function Sim.pressure(nominal, lossPerMetre, metres)
    return math.max(0, nominal - lossPerMetre * metres)
end

function Sim.flowFactor(pressure, nominal, minPressure)
    if pressure < minPressure then return 0 end
    return Utils.clamp(pressure / nominal, 0, 1.2)
end

-- Seconds until the low-air whistle from the given pressure.
function Sim.timeToWhistle(pressure, whistle, perMin)
    if pressure <= whistle then return 0 end
    return math.floor((pressure - whistle) / perMin * 60)
end

function Sim.severity(totalIntensity, fires, maxFires)
    local s = math.ceil(totalIntensity / 160 + (fires / math.max(maxFires, 1)) * 2)
    return Utils.clamp(s, 1, 5)
end

-- World position of an offset from an entity, using heading only (server has no offset native).
function Utils.Offset(pos, heading, off)
    local h = math.rad(heading)
    local c, s = math.cos(h), math.sin(h)
    return { x = pos.x + off.x * c - off.y * s, y = pos.y + off.x * s + off.y * c, z = pos.z + off.z }
end

-- Vectors cannot be relied on in state bags or JSON, so stations travel as plain tables.
function Utils.ToPlain(v)
    local t = type(v)
    if t == 'vector3' then return { x = v.x, y = v.y, z = v.z } end
    if t == 'vector4' then return { x = v.x, y = v.y, z = v.z, w = v.w } end
    if t ~= 'table' then return v end
    local o = {}
    for k, x in pairs(v) do o[k] = Utils.ToPlain(x) end
    return o
end

function Utils.FromPlain(v)
    if type(v) ~= 'table' then return v end
    if type(v.x) == 'number' and type(v.y) == 'number' and type(v.z) == 'number' then
        return v.w and vec4(v.x, v.y, v.z, v.w) or vec3(v.x, v.y, v.z)
    end
    local o = {}
    for k, x in pairs(v) do o[k] = Utils.FromPlain(x) end
    return o
end

function Utils.PropModel(key)
    local p = Config.Props[key]
    if not p then return nil end
    return Config.CustomProps and p.model or p.fallback
end
