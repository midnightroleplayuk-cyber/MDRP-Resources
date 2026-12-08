--[[
    Apex Boss Menu: Shared utilities
    Pure helpers usable on both sides.
]]

Utils = Utils or {}

function Utils.tlength(t)
    if type(t) ~= 'table' then return 0 end
    local n = 0
    for _ in pairs(t) do n = n + 1 end
    return n
end

function Utils.copy(t)
    if type(t) ~= 'table' then return t end
    local o = {}
    for k, v in pairs(t) do
        if type(v) == 'table' then o[k] = Utils.copy(v) else o[k] = v end
    end
    return o
end

function Utils.clamp(n, lo, hi)
    n = tonumber(n) or 0
    if n < lo then return lo end
    if n > hi then return hi end
    return n
end

function Utils.round(n)
    n = tonumber(n) or 0
    return math.floor(n + 0.5)
end

function Utils.fmtMoney(n)
    n = tonumber(n) or 0
    local sym = (Config and Config.currency and Config.currency.symbol) or '$'
    local s = tostring(math.floor(math.abs(n)))
    local r = ''
    while #s > 3 do
        r = ',' .. s:sub(-3) .. r
        s = s:sub(1, -4)
    end
    local out = s .. r
    if (Config and Config.currency and Config.currency.position) == 'after' then
        return (n < 0 and '-' or '') .. out .. ' ' .. sym
    end
    return (n < 0 and '-' or '') .. sym .. out
end

function Utils.now()
    return os.time()
end

function Utils.uuid()
    -- RFC4122 v4-ish
    math.randomseed(GetGameTimer and GetGameTimer() or os.time())
    local t = {}
    for i = 1, 32 do
        t[i] = ('%x'):format(math.random(0, 15))
    end
    return ('%s-%s-%s-%s-%s'):format(
        table.concat(t, '', 1, 8),
        table.concat(t, '', 9, 12),
        table.concat(t, '', 13, 16),
        table.concat(t, '', 17, 20),
        table.concat(t, '', 21, 32)
    )
end

function Utils.trim(s)
    if type(s) ~= 'string' then return '' end
    return (s:gsub('^%s+', ''):gsub('%s+$', ''))
end

function Utils.shorten(s, n)
    s = tostring(s or '')
    n = n or 32
    if #s <= n then return s end
    return s:sub(1, n - 1) .. '…'
end

function Utils.distance2D(a, b)
    if not a or not b then return 999999 end
    local dx = (a.x or a[1] or 0) - (b.x or b[1] or 0)
    local dy = (a.y or a[2] or 0) - (b.y or b[2] or 0)
    return math.sqrt(dx * dx + dy * dy)
end

function Utils.contains(t, value)
    if type(t) ~= 'table' then return false end
    for _, v in ipairs(t) do
        if v == value then return true end
    end
    return false
end

-- ─── Locale helpers ──────────────────────────────────────
Locales = Locales or {}

function Utils.t(key, ...)
    local lang = (Config and Config.locale) or 'en'
    local tbl  = Locales[lang] or Locales.en or {}
    local s    = tbl[key] or (Locales.en and Locales.en[key]) or key
    if select('#', ...) > 0 then
        local ok, fmt = pcall(string.format, s, ...)
        if ok then return fmt end
    end
    return s
end

-- ─── Error codes → readable text ─────────────────────────
-- Every server callback answers with a short machine code
-- ('too_big', 'not_boss', 'insufficient_treasury'). Those codes exist
-- for the CODE: a player must never read one. Everything that shows
-- an error routes through here first.

-- Does a locale actually define a sentence for this code?
local function _hasErrKey(code)
    local lang = (Config and Config.locale) or 'en'
    local key  = 'err_' .. code
    local tbl  = Locales[lang] or {}
    return (tbl[key] or (Locales.en and Locales.en[key])) ~= nil
end

-- Last-resort cosmetic pass for a code nobody translated yet:
-- 'some_new_code' → 'Some new code'. Ugly is fine, raw is not.
function Utils.humanize(code)
    local s = tostring(code or ''):gsub('[_%-]+', ' ')
    s = Utils.trim(s)
    if s == '' then return '' end
    return s:sub(1, 1):upper() .. s:sub(2)
end

-- True only for things that LOOK like a machine code (all lowercase,
-- no spaces) and that we can actually improve on: either the locale
-- knows it, or it carries an underscore. A normal sentence, a name or
-- a framework error string is left untouched.
function Utils.looksLikeErrCode(s)
    if type(s) ~= 'string' then return false end
    if not s:match('^%l[%l%d_]*$') then return false end
    return _hasErrKey(s) or s:find('_', 1, true) ~= nil
end

-- The sentence for an error code. `fallbackKey` is the locale key used
-- when there is no code at all (defaults to the generic 'failed').
function Utils.errText(code, fallbackKey)
    -- nil / true / '' all mean "it failed, no reason given"
    if (type(code) ~= 'string' and type(code) ~= 'number') or code == '' then
        return Utils.t(fallbackKey or 'failed')
    end
    code = tostring(code)
    if _hasErrKey(code) then return Utils.t('err_' .. code) end
    local human = Utils.humanize(code)
    if human == '' then return Utils.t(fallbackKey or 'failed') end
    return human
end

return Utils
