HelmStore = {}

local cache, dirty, listeners = {}, {}, {}
local sql = false

local function legacy(key)
    local ok, text = pcall(GetResourceKvpString, key)
    if ok and text then return text end
    local isInt, n = pcall(GetResourceKvpInt, key)
    return isInt and tostring(n) or nil
end

pcall(function()
    local handle = StartFindKvp('')
    if not handle or handle == -1 then return end
    while true do
        local key = FindKvp(handle)
        if not key then break end
        cache[key] = legacy(key)
    end
    EndFindKvp(handle)
end)

local function write(key, value)
    if not sql then
        if value == nil then DeleteResourceKvp(key) else SetResourceKvp(key, value) end
    elseif value == nil then
        MySQL.query('DELETE FROM helm_store WHERE k = ?', { key })
    else
        MySQL.query('INSERT INTO helm_store (k, v) VALUES (?, ?) ON DUPLICATE KEY UPDATE v = VALUES(v)', { key, value })
    end
end

function HelmStore.get(key) return cache[key] end

function HelmStore.set(key, value)
    if sql and cache[key] == value then return end
    cache[key] = value
    if not sql then dirty[key] = true end
    write(key, value)
end

-- Runs fn now, and again once the database copy has been read.
function HelmStore.onLoad(fn)
    listeners[#listeners + 1] = fn
    fn()
end

CreateThread(function()
    local ok, rows = pcall(function()
        MySQL.query.await('CREATE TABLE IF NOT EXISTS helm_store (k VARCHAR(100) NOT NULL PRIMARY KEY, v LONGTEXT NOT NULL, '
            .. 'updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP)')
        return MySQL.query.await('SELECT k, v FROM helm_store')
    end)
    if not ok or type(rows) ~= 'table' then
        print(('^3[helm]^7 no database to keep local data in (%s); using the server\'s own storage instead.'):format(tostring(rows)))
        return
    end

    local stored = {}
    for _, row in ipairs(rows) do
        stored[row.k] = true
        if not dirty[row.k] then cache[row.k] = row.v end
    end
    sql = true
    for key, value in pairs(cache) do
        if dirty[key] or not stored[key] then write(key, value) end
        DeleteResourceKvp(key)
    end
    for key in pairs(dirty) do
        if cache[key] == nil then write(key, nil) end
    end
    dirty = {}
    for _, fn in ipairs(listeners) do pcall(fn) end
end)

-- Cuts a string to n bytes without leaving half a UTF-8 character on the end.
function HelmTrim(s, n)
    if type(s) ~= 'string' or #s <= n then return s end
    s = s:sub(1, n)
    local tail = s:match('[\xC0-\xFF][\x80-\xBF]*$')
    if tail and not utf8.len(tail) then s = s:sub(1, #s - #tail) end
    return s
end

function HelmSlices(list, size)
    local out = {}
    for i = 1, #list, size do
        out[#out + 1] = table.move(list, i, math.min(i + size - 1, #list), 1, {})
    end
    return out
end
