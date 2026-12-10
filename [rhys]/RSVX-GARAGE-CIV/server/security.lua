--[[
    Every client request comes through one event and is checked here before
    any handler runs. Nothing a client sends is trusted: ownership, prices,
    permissions, plates and vehicle state are all looked up on the server.
]]

Security = {}

local handlers = {}
local windows = {}    -- [src] = { count, startedAt }
local lastCall = {}   -- [src] = { [name] = gameTimer }
local strikes = {}    -- [src] = count
local locks = {}      -- [key] = gameTimer

local LOCK_TTL = 30000

-- ---------------------------------------------------------------- sanitisers

--- Free text from a player: no control characters or markup, trimmed and cut to length.
function Security.text(v, maxLen)
    if type(v) ~= 'string' then return nil end
    v = v:gsub('[%c<>]', '')
    v = Utils.trim(v)
    if #v > (maxLen or 64) then v = v:sub(1, maxLen or 64) end
    return v
end

--- Garage ids, job names, model names: letters, numbers, underscore and dash only.
function Security.id(v, maxLen)
    if type(v) ~= 'string' then return nil end
    if #v == 0 or #v > (maxLen or 64) then return nil end
    if not v:match('^[%w_%-]+$') then return nil end
    return v
end

function Security.plate(v)
    if type(v) ~= 'string' or #v > 16 then return nil end
    local p = Utils.plate(v)
    if p == '' or not p:match('^[%w ]+$') then return nil end
    return p
end

function Security.int(v, lo, hi, default)
    local n = Utils.num(v)
    if not n then return default end
    n = math.floor(n)
    if n < lo then return lo end
    if n > hi then return hi end
    return n
end

-- --------------------------------------------------------------------- locks

--- One operation per vehicle at a time. Stops double clicks and replayed
--- requests from taking the same vehicle out twice.
function Security.lock(key)
    local now = GetGameTimer()
    local held = locks[key]
    if held and now - held < LOCK_TTL then return false end
    locks[key] = now
    return true
end

function Security.unlock(key)
    locks[key] = nil
end

--- Runs fn while holding the lock and always lets go of it afterwards.
function Security.withLock(key, fn)
    if not Security.lock(key) then return { ok = false, error = 'busy' } end
    local ok, result = pcall(fn)
    Security.unlock(key)
    if not ok then error(result, 0) end
    return result
end

-- ------------------------------------------------------------------ distance

function Security.coords(src)
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return nil end
    return GetEntityCoords(ped)
end

function Security.near(src, point, distance)
    local coords = Security.coords(src)
    if not coords or not point then return false end
    return Utils.dist(coords, point) <= distance + Config.Security.distanceSlack
end

-- ------------------------------------------------------------------- strikes

function Security.flag(src, reason, detail)
    strikes[src] = (strikes[src] or 0) + 1
    print(('^3[%s] flagged %s (%s): %s %s^0'):format(RES, GetPlayerName(src) or '?', src, reason, detail or ''))
    if Log then
        Log.add('security', src, nil, nil, { reason = reason, detail = detail, strikes = strikes[src] })
    end
    local limit = Config.Security.kickAfterStrikes or 0
    if limit > 0 and strikes[src] >= limit then
        DropPlayer(src, 'Garage: too many invalid requests.')
    end
end

-- --------------------------------------------------------------- rate limits

local function allowed(src, name, cooldown)
    local now = GetGameTimer()

    local w = windows[src]
    if not w or now - w.startedAt > Config.Security.windowSeconds * 1000 then
        w = { count = 0, startedAt = now }
        windows[src] = w
    end
    w.count = w.count + 1
    if w.count > Config.Security.maxRequests then
        if w.count == Config.Security.maxRequests + 15 then
            Security.flag(src, 'request spam', name)
        end
        return false
    end

    local calls = lastCall[src]
    if not calls then
        calls = {}
        lastCall[src] = calls
    end
    if calls[name] and now - calls[name] < cooldown then return false end
    calls[name] = now
    return true
end

--- Simple per-player throttle for plain net events that are not requests.
function Security.throttle(src, name, cooldown)
    local now = GetGameTimer()
    local calls = lastCall[src]
    if not calls then
        calls = {}
        lastCall[src] = calls
    end
    if calls[name] and now - calls[name] < cooldown then return false end
    calls[name] = now
    return true
end

-- ------------------------------------------------------------------ dispatch

--- @param opts table { cooldown = ms between calls, admin = true to require admin }
--- @param fn function(src, payload, identifier) -> table reply
function Security.register(name, opts, fn)
    handlers[name] = { cooldown = opts.cooldown or 400, admin = opts.admin == true, fn = fn }
end

RegisterNetEvent(EVT .. ':req', function(id, name, payload)
    local src = source
    if type(id) ~= 'number' or type(name) ~= 'string' or #name > 48 then
        return Security.flag(src, 'malformed request')
    end
    if payload ~= nil and type(payload) ~= 'table' then
        return Security.flag(src, 'malformed payload', name)
    end

    local function reply(result)
        TriggerClientEvent(EVT .. ':res', src, id, result)
    end

    local handler = handlers[name]
    if not handler then
        Security.flag(src, 'unknown request', name)
        return reply({ ok = false, error = 'bad_request' })
    end

    if not allowed(src, name, handler.cooldown) then
        return reply({ ok = false, error = 'rate_limited' })
    end

    if not Boot or not Boot.ready then
        return reply({ ok = false, error = 'not_loaded' })
    end

    local identifier = Framework.identifier(src)
    if not identifier then
        return reply({ ok = false, error = 'not_loaded' })
    end

    if handler.admin and not Framework.isAdmin(src) then
        Security.flag(src, 'admin request without permission', name)
        return reply({ ok = false, error = 'no_permission' })
    end

    local ok, result = pcall(handler.fn, src, payload or {}, identifier)
    if not ok then
        print(('^1[%s] %s failed for %s: %s^0'):format(RES, name, src, tostring(result)))
        return reply({ ok = false, error = 'server_error' })
    end
    if type(result) ~= 'table' then result = { ok = false, error = 'server_error' } end
    reply(result)
end)

AddEventHandler('playerDropped', function()
    local src = source
    windows[src] = nil
    lastCall[src] = nil
    strikes[src] = nil
end)
