-- Everything the karting resource saves lives in one SQL table, as JSON values by key:
--   tracks              list of tracks made with the track creator
--   track:<id>          one created track
--   active_track        which track is in use
--   edits:<id>          hand edits to a track: grid slots, tyres moved/added/removed
--   desk:<id>           where the sign-on attendant stands on a track
--   placement:<id>      where a placeable track (the test circuit) has been put
--   rec:<name>          outlines recorded with /kartrecord
--   export:ymap         the last ymap export
-- The whole table is read once at start and kept in memory; writes go straight to SQL.
Store = { ready = false }

local cache, waiting = {}, {}

local function decode(raw)
    if type(raw) ~= 'string' or raw == '' then return nil end
    local ok, data = pcall(json.decode, raw)
    return ok and data or nil
end

function Store.get(key)
    return cache[key]
end

function Store.set(key, value)
    cache[key] = value
    if value == nil then
        MySQL.prepare('DELETE FROM rsvx_karting_store WHERE k = ?', { key })
    else
        MySQL.prepare('INSERT INTO rsvx_karting_store (k, v) VALUES (?, ?) ON DUPLICATE KEY UPDATE v = VALUES(v)', { key, json.encode(value) })
    end
end

--- Runs fn once the stored data has been loaded (straight away if it already has).
function Store.onReady(fn)
    if Store.ready then return fn() end
    waiting[#waiting + 1] = fn
end

MySQL.ready(function()
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS rsvx_karting_store (
            k VARCHAR(80) NOT NULL,
            v LONGTEXT NOT NULL,
            updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
            PRIMARY KEY (k)
        )
    ]])
    for _, row in ipairs(MySQL.query.await('SELECT k, v FROM rsvx_karting_store') or {}) do
        cache[row.k] = decode(row.v)
    end
    Store.ready = true
    for _, fn in ipairs(waiting) do fn() end
    waiting = nil
end)
