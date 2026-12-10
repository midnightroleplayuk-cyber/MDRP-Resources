Utils = {}

EVT = 'rsvx_garage'
RES = GetCurrentResourceName()

local IS_SERVER = IsDuplicityVersion()

-- ox_lib is optional. When it is running we load it so lib.* is available
-- (needed for vehicle properties on Qbox); when it is not, nothing breaks.
if GetResourceState('ox_lib') == 'started' and not lib then
    local chunk = LoadResourceFile('ox_lib', 'init.lua')
    if chunk then
        local fn = load(chunk, '@@ox_lib/init.lua')
        if fn then pcall(fn) end
    end
end

function Utils.debug(...)
    if not Config.Debug then return end
    local parts = { ... }
    for i = 1, #parts do
        local v = parts[i]
        parts[i] = type(v) == 'table' and json.encode(v) or tostring(v)
    end
    print(('[%s] %s'):format(RES, table.concat(parts, ' ')))
end

function Utils.trim(s)
    s = tostring(s or '')
    s = s:gsub('^%s+', '')
    s = s:gsub('%s+$', '')
    return s
end

--- Plates are compared trimmed and upper-case everywhere.
function Utils.plate(s)
    return Utils.trim(s):upper()
end

function Utils.num(v, default)
    v = tonumber(v)
    if not v or v ~= v or v == math.huge or v == -math.huge then return default end
    return v
end

function Utils.clamp(v, lo, hi, default)
    v = Utils.num(v, default)
    if not v then return default end
    if v < lo then return lo end
    if v > hi then return hi end
    return v
end

function Utils.round(v, places)
    local m = 10 ^ (places or 0)
    return math.floor(v * m + 0.5) / m
end

--- Model hashes arrive signed, unsigned or as floats depending on where they came from.
function Utils.u32(n)
    n = tonumber(n)
    if not n then return nil end
    n = math.tointeger(n) or math.floor(n)
    return n & 0xFFFFFFFF
end

function Utils.hash(model)
    if type(model) == 'number' then return Utils.u32(model) end
    if type(model) == 'string' and model ~= '' then
        local n = tonumber(model)
        if n then return Utils.u32(n) end
        return Utils.u32(joaat(model))
    end
    return nil
end

function Utils.sameModel(a, b)
    local x, y = Utils.hash(a), Utils.hash(b)
    return x ~= nil and x == y
end

--- vec3 / vec4 / plain tables all become { x, y, z, w } so they survive JSON and the network.
function Utils.point(v)
    if v == nil then return nil end
    local t = type(v)
    if t ~= 'table' and t ~= 'vector3' and t ~= 'vector4' then return nil end
    local x, y, z = Utils.num(v.x), Utils.num(v.y), Utils.num(v.z)
    if not x or not y or not z then return nil end
    local w = 0.0
    if t == 'vector4' or t == 'table' then
        w = Utils.num(v.w, Utils.num(v.h, Utils.num(v.heading, 0.0)))
    end
    return { x = Utils.round(x, 2), y = Utils.round(y, 2), z = Utils.round(z, 2), w = Utils.round(w % 360.0, 1) }
end

function Utils.v3(p)
    return vector3(p.x + 0.0, p.y + 0.0, p.z + 0.0)
end

function Utils.dist(a, b)
    local dx, dy, dz = a.x - b.x, a.y - b.y, a.z - b.z
    return math.sqrt(dx * dx + dy * dy + dz * dz)
end

function Utils.kindOf(vtype)
    if not vtype then return nil end
    for kind, types in pairs(Config.Kinds) do
        if types[vtype] then return kind end
    end
    return nil
end

local VALID_TYPES = {
    automobile = true, bike = true, boat = true, heli = true,
    plane = true, submarine = true, trailer = true,
}

function Utils.validType(vtype)
    return type(vtype) == 'string' and VALID_TYPES[vtype] == true
end

function Utils.copy(v)
    if type(v) ~= 'table' then return v end
    local out = {}
    for k, val in pairs(v) do out[k] = Utils.copy(val) end
    return out
end

function Utils.money(amount)
    local n = math.floor(tonumber(amount) or 0)
    local s = tostring(n)
    local formatted = s:reverse():gsub('(%d%d%d)', '%1,'):reverse()
    formatted = formatted:gsub('^,', '')
    return (Config.UI.currency or '') .. formatted
end

function Utils.duration(seconds)
    seconds = math.max(0, math.floor(seconds))
    if seconds >= 3600 then
        return ('%dh %dm'):format(seconds // 3600, (seconds % 3600) // 60)
    end
    if seconds >= 60 then
        return ('%dm %ds'):format(seconds // 60, seconds % 60)
    end
    return ('%ds'):format(seconds)
end

--- Turns a server reply into the message shown to the player.
function Utils.message(result)
    if type(result) ~= 'table' then return L('server_error') end
    local key = result.error or result.message
    if not key then return nil end
    local args = type(result.args) == 'table' and result.args or {}
    return L(key, table.unpack(args))
end

-- ---------------------------------------------------------------------------
-- Client -> server requests with a reply.
-- The server half (validation, rate limiting, dispatch) lives in server/security.lua.
-- ---------------------------------------------------------------------------
if not IS_SERVER then
    local pending, seq = {}, 0

    function Utils.request(name, payload, timeout)
        seq = seq + 1
        local id = seq
        local p = promise.new()
        pending[id] = p
        TriggerServerEvent(EVT .. ':req', id, name, payload or {})
        SetTimeout(timeout or 15000, function()
            if pending[id] then
                pending[id] = nil
                p:resolve({ ok = false, error = 'timeout' })
            end
        end)
        return Citizen.Await(p)
    end

    RegisterNetEvent(EVT .. ':res', function(id, result)
        local p = pending[id]
        if not p then return end
        pending[id] = nil
        if type(result) ~= 'table' then result = { ok = false, error = 'server_error' } end
        p:resolve(result)
    end)
end
