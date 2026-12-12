Investigation = { open = {} }
local Open = Investigation.open

local function load(row)
    Open[row.id] = {
        id = row.id, incidentId = row.incident_id, ref = row.ref, label = row.label,
        coords = vec3(row.x, row.y, row.z), origin = vec3(row.ox or row.x, row.oy or row.y, row.oz or row.z),
        trueCause = row.true_cause, originFound = row.origin_found == 1 or row.origin_found == true,
        evidence = DB.Decode(row.evidence, {}), photos = DB.Decode(row.photos, {}), statements = DB.Decode(row.statements, {}),
        notes = row.notes, ignition = row.ignition_source, cause = row.cause, investigator = row.investigator, status = row.status,
    }
    return Open[row.id]
end

local function save(inv)
    MySQL.update('UPDATE rsvx_fire_investigations SET investigator = ?, origin_found = ?, ignition_source = ?, cause = ?, notes = ?, evidence = ?, photos = ?, statements = ?, status = ? WHERE id = ?',
        { inv.investigator, inv.originFound and 1 or 0, inv.ignition, inv.cause, inv.notes, json.encode(inv.evidence), json.encode(inv.photos), json.encode(inv.statements), inv.status, inv.id })
end

local function public(inv)
    return {
        id = inv.id, incidentId = inv.incidentId, ref = inv.ref, label = inv.label, coords = { x = inv.coords.x, y = inv.coords.y, z = inv.coords.z },
        originFound = inv.originFound, origin = inv.originFound and { x = inv.origin.x, y = inv.origin.y, z = inv.origin.z } or nil,
        evidence = inv.evidence, photos = inv.photos, statements = inv.statements, notes = inv.notes, ignition = inv.ignition,
        cause = inv.cause, investigator = inv.investigator, status = inv.status,
    }
end
Investigation.Public = public

function Investigation.Open(inc)
    local origin = inc.coords
    local id = MySQL.insert.await('INSERT IGNORE INTO rsvx_fire_investigations (incident_id, true_cause, ox, oy, oz, evidence, photos, statements) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
        { inc.id, inc.cause or 'undetermined', origin.x, origin.y, origin.z, '[]', '[]', '[]' })
    if not id or id == 0 then return end
    local row = MySQL.single.await('SELECT v.*, i.ref, i.label, i.x, i.y, i.z FROM rsvx_fire_investigations v JOIN rsvx_fire_incidents i ON i.id = v.incident_id WHERE v.id = ?', { id })
    if row then load(row) end
end

CreateThread(function()
    DB.Await()
    local rows = MySQL.query.await("SELECT v.*, i.ref, i.label, i.x, i.y, i.z FROM rsvx_fire_investigations v JOIN rsvx_fire_incidents i ON i.id = v.incident_id WHERE v.status = 'open' AND v.created_at > (NOW() - INTERVAL ? HOUR)", { Config.Investigation.openHours }) or {}
    for _, r in ipairs(rows) do load(r) end
end)

local function ctx(src, id, needNear)
    local inv = Open[tonumber(id) or -1]
    if not inv or inv.status ~= 'open' then return nil end
    local ok = Perm.Require(src, 'investigate')
    if not ok or not Quals.Check(src, 'fire_investigation') then return nil end
    if needNear and not Security.Near(src, inv.coords, Config.Investigation.radius) then return nil, L('too_far') end
    return inv, Framework.GetData(src)
end

lib.callback.register('rsvx_fire:invest:list', function(src)
    if not Perm.Has(src, 'investigate') then return {} end
    local out = {}
    for _, inv in pairs(Open) do
        if inv.status == 'open' then out[#out + 1] = public(inv) end
    end
    return out
end)

local compass = { 'north', 'north-east', 'east', 'south-east', 'south', 'south-west', 'west', 'north-west' }

lib.callback.register('rsvx_fire:invest:examineBegin', function(src, id)
    local inv, why = ctx(src, id, true)
    if not inv then return false, why end
    Security.Begin(src, 'examine:' .. inv.id, 5)
    return true, 5
end)

lib.callback.register('rsvx_fire:invest:examineDone', function(src, id)
    local inv, d = ctx(src, id, true)
    if not inv or not Security.Complete(src, 'examine:' .. inv.id) then return false end
    local pos = Security.Coords(src)
    local dist = Utils.dist2d(pos, inv.origin)
    if dist <= Config.Investigation.originRadius then
        if not inv.originFound then
            inv.originFound = true
            inv.investigator = inv.investigator or d.name
            save(inv)
        end
        return true, 'This is the point of origin: deepest char, lowest burn and V-pattern converge here.', true
    end
    local bearing = (math.deg(math.atan(inv.origin.x - pos.x, inv.origin.y - pos.y)) + 360) % 360
    local dir = compass[math.floor(((bearing + 22.5) % 360) / 45) + 1]
    local band = dist < 8 and 'heavy' or dist < 20 and 'moderate' or 'light'
    return true, ('Burn damage here is %s. Char depth increases to the %s.'):format(band, dir), false
end)

lib.callback.register('rsvx_fire:invest:collect', function(src, id)
    local inv, d = ctx(src, id, true)
    if not inv then return false end
    if not inv.originFound then return false, 'Locate the point of origin first.' end
    if not Security.Near(src, inv.origin, Config.Investigation.originRadius + 2.0) then return false, L('too_far') end
    if not Security.HasItem(src, 'evidence_bag') then return false, L('missing_item', Config.ItemLabels.evidence_bag) end
    local pool = Config.Investigation.causes[inv.trueCause] or Config.Investigation.causes.undetermined
    local nextItem
    for _, e in ipairs(pool.evidence) do
        local taken = false
        for _, have in ipairs(inv.evidence) do if have.description == e then taken = true end end
        if not taken then nextItem = e break end
    end
    if not nextItem then return false, 'No further physical evidence at the origin.' end
    if not exports.ox_inventory:RemoveItem(src, 'evidence_bag', 1) then return false end
    local meta = { incident = inv.ref, description = nextItem, collected = os.date('%Y-%m-%d %H:%M'), by = d.name }
    exports.ox_inventory:AddItem(src, 'fire_evidence', 1, meta)
    table.insert(inv.evidence, meta)
    save(inv)
    return true, nextItem
end)

lib.callback.register('rsvx_fire:invest:photo', function(src, id, caption)
    local inv, d = ctx(src, id, true)
    if not inv then return false end
    if not Security.HasItem(src, 'evidence_camera') then return false, L('missing_item', Config.ItemLabels.evidence_camera) end
    if not Security.Rate(src, 'photo', 3000) then return false end
    local c = Security.Coords(src)
    table.insert(inv.photos, { caption = Security.Str(caption, 160) or 'Scene photograph', by = d.name, t = os.date('%Y-%m-%d %H:%M'), x = Utils.round(c.x, 1), y = Utils.round(c.y, 1), z = Utils.round(c.z, 1) })
    save(inv)
    return true, #inv.photos
end)

function Investigation.Statement(src, id, witness, text)
    local inv, d = ctx(src, id, false)
    witness, text = Security.Str(witness, 80), Security.Str(text, 1500)
    if not inv or not witness or not text then return false end
    table.insert(inv.statements, { witness = witness, statement = text, by = d.name, t = os.date('%Y-%m-%d %H:%M') })
    save(inv)
    return true
end
lib.callback.register('rsvx_fire:invest:statement', function(src, ...) return Investigation.Statement(src, ...) end)

function Investigation.Update(src, id, data)
    local inv, d = ctx(src, id, false)
    if not inv or type(data) ~= 'table' then return false end
    if data.cause ~= nil then
        if not Config.Investigation.categories[data.cause] then return false, 'Invalid cause' end
        inv.cause = data.cause
    end
    inv.notes = Security.Str(data.notes, 4000) or inv.notes
    inv.ignition = Security.Str(data.ignition, 120) or inv.ignition
    inv.investigator = inv.investigator or d.name
    if data.close then
        if not inv.cause then return false, 'Classify the cause before closing.' end
        inv.status = 'closed'
        Open[inv.id] = nil
        MySQL.update('UPDATE rsvx_fire_incidents SET classification = COALESCE(classification, ?) WHERE id = ?', { Config.Investigation.categories[inv.cause] .. ' fire', inv.incidentId })
        if inv.cause == 'deliberate' then
            Integrations.Notify('police', 'Fire investigation', ('%s classified as DELIBERATE - scene and evidence available'):format(inv.ref), inv.coords, inv.ref)
        end
    end
    save(inv)
    DB.Audit(d.name, 'investigation_update', { id = inv.id, cause = inv.cause, closed = data.close == true })
    return true
end
lib.callback.register('rsvx_fire:invest:update', function(src, ...) return Investigation.Update(src, ...) end)

function Investigation.History(limit)
    return MySQL.query.await('SELECT v.id, v.incident_id, v.investigator, v.origin_found, v.ignition_source, v.cause, v.notes, v.evidence, v.photos, v.statements, v.status, v.updated_at, i.ref, i.label FROM rsvx_fire_investigations v JOIN rsvx_fire_incidents i ON i.id = v.incident_id ORDER BY v.id DESC LIMIT ?', { limit or 50 }) or {}
end
