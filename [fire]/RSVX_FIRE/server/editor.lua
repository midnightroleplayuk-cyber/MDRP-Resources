Editor = { hosePoints = {} }
local defaults = Utils.ToPlain(Config.Stations)
local pointKeys = { 'duty', 'equipment', 'uniform', 'baService', 'training', 'noticeboard' }

local function publish(stations)
    Config.Stations = Utils.FromPlain(stations)
    GlobalState.rsvxFireStations = stations
end

local function load()
    local merged = Utils.ToPlain(defaults)
    for _, r in ipairs(MySQL.query.await('SELECT id, data, deleted FROM rsvx_fire_station_config') or {}) do
        if r.deleted == 1 or r.deleted == true then
            merged[r.id] = nil
        else
            merged[r.id] = DB.Decode(r.data, merged[r.id])
        end
    end
    publish(merged)
    local hp = {}
    for _, r in ipairs(MySQL.query.await('SELECT model, data FROM rsvx_fire_hose_points') or {}) do
        hp[r.model] = DB.Decode(r.data)
    end
    Editor.hosePoints = hp
    GlobalState.rsvxFireHosePoints = hp
end

CreateThread(function()
    DB.Await()
    load()
end)

local function vecOk(v, w)
    if type(v) ~= 'table' then return nil end
    local x, y, z = Security.Num(v.x, -20000, 20000), Security.Num(v.y, -20000, 20000), Security.Num(v.z, -500, 3000)
    if not x or not y or not z then return nil end
    local out = { x = Utils.round(x, 3), y = Utils.round(y, 3), z = Utils.round(z, 3) }
    if w then
        local h = Security.Num(v.w, -720, 720)
        if not h then return nil end
        out.w = Utils.round(h % 360, 2)
    end
    return out
end

local function validStation(p)
    if type(p) ~= 'table' then return nil, 'Invalid data' end
    local st = {
        label = Security.Str(p.label, 60),
        department = Config.Departments[p.department] and p.department or nil,
        radio = math.floor(Security.Num(p.radio, 0, 10000) or 0),
        blip = { sprite = math.floor(Security.Num(p.blip and p.blip.sprite, 1, 900) or 436), colour = math.floor(Security.Num(p.blip and p.blip.colour, 0, 85) or 1), scale = Security.Num(p.blip and p.blip.scale, 0.3, 2.0) or 0.8 },
        garage = { returnRadius = Security.Num(p.garage and p.garage.returnRadius, 3, 40) or 12.0, spawns = {} },
    }
    if not st.label then return nil, 'Station needs a name.' end
    if not st.department then return nil, 'Unknown department.' end
    for _, k in ipairs(pointKeys) do
        st[k] = vecOk(p[k])
        if not st[k] then return nil, ('Place the %s point.'):format(k) end
    end
    local g = p.garage or {}
    st.garage.menu, st.garage.returnPoint, st.garage.refill = vecOk(g.menu), vecOk(g.returnPoint), vecOk(g.refill)
    if not st.garage.menu or not st.garage.returnPoint or not st.garage.refill then return nil, 'Place the garage menu, return and refill points.' end
    for i, sp in ipairs(type(g.spawns) == 'table' and g.spawns or {}) do
        if i > 8 then break end
        local v = vecOk(sp, true)
        if v then st.garage.spawns[#st.garage.spawns + 1] = v end
    end
    if #st.garage.spawns == 0 then return nil, 'Add at least one appliance bay.' end
    st.blip.coords = vecOk(p.blip and p.blip.coords) or st.duty
    st.alarm = { lights = {}, speakers = {} }
    local al = type(p.alarm) == 'table' and p.alarm or {}
    for _, kind in ipairs({ 'lights', 'speakers' }) do
        for i, v in ipairs(type(al[kind]) == 'table' and al[kind] or {}) do
            if i > 12 then break end
            local c = vecOk(v)
            if c and Utils.dist(c, st.duty) <= 250 then st.alarm[kind][#st.alarm[kind] + 1] = c end
        end
    end
    -- everything must sit together, so a stray point cannot open a locker across the map
    for _, k in ipairs(pointKeys) do
        if Utils.dist(st[k], st.duty) > 250 then return nil, ('The %s point is too far from the station.'):format(k) end
    end
    return st
end

local function admin(src)
    if Perm.IsAdmin(src) then return true end
    Security.Flag(src, 'station/hose editor without permission')
    return false
end

lib.callback.register('rsvx_fire:editor:open', function(src)
    if not admin(src) then return false end
    local inConfig = {}
    for id in pairs(defaults) do inConfig[id] = true end
    return true, { inConfig = inConfig }
end)

lib.callback.register('rsvx_fire:editor:saveStation', function(src, id, data)
    if not admin(src) or not Security.Rate(src, 'editor', 1500) then return false end
    id = type(id) == 'string' and id:lower() or nil
    if not id or not id:match('^[a-z0-9_]+$') or #id > 30 then return false, 'Station id must be letters, numbers or underscores.' end
    local st, err = validStation(data)
    if not st then return false, err end
    MySQL.query.await('INSERT INTO rsvx_fire_station_config (id, data, deleted, updated_by) VALUES (?, ?, 0, ?) ON DUPLICATE KEY UPDATE data = VALUES(data), deleted = 0, updated_by = VALUES(updated_by)',
        { id, json.encode(st), GetPlayerName(src) })
    local stations = Utils.ToPlain(Config.Stations)
    stations[id] = st
    publish(stations)
    DB.Audit(GetPlayerName(src), 'editor_station_save', { id = id, label = st.label })
    return true
end)

lib.callback.register('rsvx_fire:editor:deleteStation', function(src, id, revert)
    if not admin(src) or type(id) ~= 'string' then return false end
    if revert then
        MySQL.query.await('DELETE FROM rsvx_fire_station_config WHERE id = ?', { id })
    else
        MySQL.query.await('INSERT INTO rsvx_fire_station_config (id, data, deleted, updated_by) VALUES (?, NULL, 1, ?) ON DUPLICATE KEY UPDATE data = NULL, deleted = 1, updated_by = VALUES(updated_by)', { id, GetPlayerName(src) })
    end
    local stations = Utils.ToPlain(Config.Stations)
    stations[id] = revert and Utils.ToPlain(defaults[id]) or nil
    publish(stations)
    DB.Audit(GetPlayerName(src), revert and 'editor_station_revert' or 'editor_station_delete', id)
    return true
end)

local function modelKnown(model)
    for _, a in pairs(Config.Appliances) do
        if a.model:lower() == model then return true end
    end
    return false
end

local function offsetOk(v, maxZ)
    local o = vecOk(v)
    if not o or math.abs(o.x) > 15 or math.abs(o.y) > 20 or o.z < -3 or o.z > (maxZ or 8) then return nil end
    return o
end

lib.callback.register('rsvx_fire:editor:saveHosePoints', function(src, model, data)
    if not admin(src) or not Security.Rate(src, 'editor', 1500) then return false end
    model = type(model) == 'string' and model:lower() or nil
    if not model or not modelKnown(model) or type(data) ~= 'table' then return false, 'That vehicle is not a configured appliance.' end
    local out = { outlets = {} }
    for i, v in ipairs(type(data.outlets) == 'table' and data.outlets or {}) do
        if i > 8 then break end
        local o = offsetOk(v)
        if o then out.outlets[#out.outlets + 1] = o end
    end
    out.reel, out.inlet, out.monitor = offsetOk(data.reel), offsetOk(data.inlet), offsetOk(data.monitor, 40)
    out.panel, out.locker, out.transfer = offsetOk(data.panel), offsetOk(data.locker), offsetOk(data.transfer)
    MySQL.query.await('INSERT INTO rsvx_fire_hose_points (model, data, updated_by) VALUES (?, ?, ?) ON DUPLICATE KEY UPDATE data = VALUES(data), updated_by = VALUES(updated_by)',
        { model, json.encode(out), GetPlayerName(src) })
    Editor.hosePoints[model] = out
    GlobalState.rsvxFireHosePoints = Editor.hosePoints
    DB.Audit(GetPlayerName(src), 'editor_hose_points', { model = model, outlets = #out.outlets })
    return true
end)

-- Offset on an appliance for a hose point kind ('outlet', 'reel', 'inlet', 'monitor').
function Editor.Offset(key, kind, idx)
    local a = Config.Appliances[key]
    local hp = Editor.hosePoints[a.model:lower()]
    local off = hp and (kind == 'outlet' and hp.outlets[idx] or hp[kind])
    if off then return off end
    if kind == 'monitor' and a.monitor then return { x = 0.0, y = 0.0, z = a.monitor.height } end
    return { x = 0.0, y = 0.0, z = 0.0 }
end

function Editor.Outlets(key)
    local hp = Editor.hosePoints[Config.Appliances[key].model:lower()]
    return hp and #hp.outlets > 0 and hp.outlets or { { x = 0.0, y = 0.0, z = 0.0 } }
end
