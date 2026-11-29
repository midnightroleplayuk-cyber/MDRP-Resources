-- Every track the server knows about: the built-in layouts in layouts/*.lua plus the
-- ones admins make in game with the track creator (stored in SQL, see store.lua).
Tracks = {}

local saved, order = {}, {}

--- Reads the created tracks from the database. Called once the store has loaded.
function Tracks.load()
    saved, order = {}, {}
    for _, id in ipairs(Store.get('tracks') or {}) do
        local t = Store.get('track:' .. id)
        if type(t) == 'table' and type(t.controlPoints) == 'table' then
            t.id = id
            saved[id] = t
            order[#order + 1] = id
        end
    end
end

function Tracks.get(id)
    return saved[id] or Layouts[id]
end

function Tracks.list()
    local out = {}
    for id, l in pairs(Layouts) do
        out[#out + 1] = { id = id, label = l.label or id, custom = false, fixed = l.fixed or false }
    end
    table.sort(out, function(a, b) return a.label < b.label end)
    for _, id in ipairs(order) do
        local l = saved[id]
        out[#out + 1] = { id = id, label = l.label, custom = true, fixed = true, length = l.length, createdBy = l.createdBy, createdAt = l.createdAt }
    end
    return out
end

function Tracks.uniqueId(label)
    local slug = label:lower():gsub('[^%w]+', '_')
    slug = slug:gsub('^_+', ''):gsub('_+$', ''):sub(1, 20)
    if slug == '' then slug = 'track' end
    local id, n = 'c_' .. slug, 1
    while Tracks.get(id) do
        n = n + 1
        id = ('c_%s_%d'):format(slug, n)
    end
    return id
end

function Tracks.save(layout)
    if not saved[layout.id] then order[#order + 1] = layout.id end
    saved[layout.id] = layout
    Store.set('track:' .. layout.id, layout)
    Store.set('tracks', order)
end

function Tracks.delete(id)
    if not saved[id] then return false end
    saved[id] = nil
    for i = #order, 1, -1 do
        if order[i] == id then table.remove(order, i) end
    end
    Store.set('track:' .. id, nil)
    Store.set('tracks', order)
    return true
end

function Tracks.activeId()
    return Store.get('active_track')
end

function Tracks.setActive(id)
    Store.set('active_track', id)
end
