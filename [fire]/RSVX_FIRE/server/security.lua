Security = {}

local buckets = {}
local actions = {}

function Security.Rate(src, key, ms)
    local now = GetGameTimer()
    local b = buckets[src]
    if not b then b = {}; buckets[src] = b end
    if b[key] and now - b[key] < ms then return false end
    b[key] = now
    return true
end

function Security.Flag(src, reason)
    DB.Audit(('player:%s'):format(src), 'security_flag', ('%s (%s)'):format(reason, GetPlayerName(src) or '?'))
    if Config.Security.kickOnExploit then DropPlayer(src, 'rsvx_firerescue: invalid request') end
end

function Security.Coords(src)
    local ped = GetPlayerPed(src)
    if ped == 0 then return nil end
    return GetEntityCoords(ped)
end

function Security.Near(src, coords, dist)
    local c = Security.Coords(src)
    return c ~= nil and #(c - vec3(coords.x, coords.y, coords.z)) <= dist
end

function Security.Entity(netId)
    if type(netId) ~= 'number' then return nil end
    local e = NetworkGetEntityFromNetworkId(netId)
    if not e or e == 0 or not DoesEntityExist(e) then return nil end
    return e
end

function Security.Str(s, max)
    if type(s) ~= 'string' then return nil end
    s = s:gsub('[%c]', ' '):gsub('^%s+', ''):gsub('%s+$', '')
    if s == '' then return nil end
    return s:sub(1, max or 255)
end

function Security.Num(n, lo, hi)
    n = tonumber(n)
    if not n or n ~= n then return nil end
    if lo and n < lo then return nil end
    if hi and n > hi then return nil end
    return n
end

function Security.Vec(v)
    if type(v) ~= 'table' and type(v) ~= 'vector3' then return nil end
    local x, y, z = tonumber(v.x), tonumber(v.y), tonumber(v.z)
    if not x or not y or not z then return nil end
    return vec3(x, y, z)
end

function Security.HasItem(src, item, count)
    if not item then return true end
    return (exports.ox_inventory:Search(src, 'count', item) or 0) >= (count or 1)
end

-- Timed actions: the client must call Begin, wait out the progress bar, then Complete.
function Security.Begin(src, key, seconds)
    actions[src] = { key = key, started = GetGameTimer(), needed = seconds * 900 }
end

function Security.Complete(src, key)
    local a = actions[src]
    actions[src] = nil
    if not a or a.key ~= key then return false end
    if GetGameTimer() - a.started < a.needed then
        Security.Flag(src, 'action completed too fast: ' .. key)
        return false
    end
    return true
end

function Security.Cancel(src)
    actions[src] = nil
end

AddEventHandler('playerDropped', function()
    buckets[source] = nil
    actions[source] = nil
end)

RegisterNetEvent('rsvx_fire:server:cancelAction', function()
    Security.Cancel(source)
end)
