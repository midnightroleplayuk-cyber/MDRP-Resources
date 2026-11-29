-- Builds the circuit out of props around the saved placement and keeps the
-- world-space timing gates the driver loop needs.

Track = {
    placement = nil,
    gates = {},      -- world space: { x, y, tx, ty }
    desk = nil,      -- vector3
    deskHeading = 0.0,
    deskOverride = nil, -- { x, y, z, h } set in game with /kartdesk
    edits = { grid = {}, removed = {}, added = {} }, -- hand edits from the track editor (local coords)
    objects = {},    -- { obj, model, x, y, z, h, base, ix, iy, checked, removed }
    spawned = false,
}

local geo, localGates

--- Swaps the circuit geometry. Call setPlacement afterwards to rebuild the props.
function Track.setLayout(layout)
    Config.Track = layout
    geo = Geometry.build(layout)
    localGates = Geometry.gates(geo, layout.gates)
end

Track.setLayout(Config.Track)
local streamPoint, deskPoint
local spawnToken = 0

local function warn(msg)
    print(('^3[RSVX_GoKarting] %s^7'):format(msg))
end

--- Returns every model in the list that exists in this game build.
local function resolve(list)
    local out = {}
    for i = 1, #(list or {}) do
        local hash = joaat(list[i])
        if IsModelInCdimage(hash) and IsModelValid(hash) then
            out[#out + 1] = { name = list[i], hash = hash }
        end
    end
    return out
end

local function size(hash)
    lib.requestModel(hash, 10000)
    local mn, mx = GetModelDimensions(hash)
    return mx.x - mn.x, mx.y - mn.y, mx.z - mn.z, mn.z
end

--- Every prop of the circuit in world space: { model, hash, x, y, z, h }.
function Track.placements()
    local pl = Track.placement
    local out = {}
    if not pl then return out end

    -- base = height of the ground the prop should stand on; ix, iy = unit vector pointing back onto the track
    -- lx, ly = the prop's spot in layout coordinates, used to match hand edits
    local function add(m, x, y, z, h, base, ix, iy, lx, ly)
        out[#out + 1] = { model = m.name, hash = m.hash, x = x, y = y, z = z, h = h, base = base, ix = ix, iy = iy, lx = lx, ly = ly, gen = lx ~= nil }
    end

    -- barriers down both edges
    local cfg = Config.Props.barrier
    local models = resolve(cfg.models)
    if #models == 0 then models = resolve(cfg.fallback) end

    if #models == 0 then
        warn('none of the barrier models exist in this game build, check Config.Props.barrier')
    else
        local dx, dy, _, minZ = size(models[1].hash)
        local long, depth, alongX = dx, dy, true
        if dy > dx then long, depth, alongX = dy, dx, false end

        local caps = resolve(Config.Props.endcap)
        local capMinZ = caps[1] and select(4, size(caps[1].hash)) or 0.0

        local rows, loose = {}, {}
        for r, side in ipairs({ 1, -1 }) do
            rows[r], loose[r] = Geometry.barriers(geo, side, depth * 0.5, long, cfg.gap or 0.0)
        end
        -- neighbouring straights share one tyre row instead of two
        rows = Geometry.mergeRows(geo, rows, cfg.merge or (long + 1.0))
        rows = Geometry.dropStubs(rows, (long + (cfg.gap or 0.0)) * 2.2, cfg.minRun or 6)

        for r = 1, 2 do
            for i, p in ipairs(rows[r]) do
                local x, y = Geometry.toWorld(pl, p.x, p.y)
                local h = alongX and Geometry.headingAlongX(pl, p.tx, p.ty) or Geometry.headingForward(pl, p.tx, p.ty)
                local side = r == 1 and 1 or -1
                local ix, iy = Geometry.dirWorld(pl, side * p.ty, -side * p.tx)
                add(models[(i - 1) % #models + 1], x, y, pl.z + p.z - minZ, h, pl.z + p.z, ix, iy, p.x, p.y)
            end
            if caps[1] then
                for _, e in ipairs(loose[r]) do
                    local x, y = Geometry.toWorld(pl, e.x, e.y)
                    add(caps[1], x, y, pl.z + e.z - capMinZ, 0.0, nil, nil, nil, e.x, e.y)
                end
            end
        end

        -- loose stacks on the racing surface (slaloms, chicanes)
        for _, o in ipairs(Config.Track.obstacles or {}) do
            local x, y = Geometry.toWorld(pl, o[1], o[2])
            add(models[1], x, y, pl.z + (o[3] or 0.0) - minZ, 0.0, pl.z + (o[3] or 0.0), nil, nil, o[1], o[2])
        end
    end

    -- hand edits: stacks taken out in the editor, then the ones placed by hand
    local removed = Track.edits.removed or {}
    if #removed > 0 then
        local kept = {}
        for _, e in ipairs(out) do
            local gone = false
            if e.lx then
                for _, r in ipairs(removed) do
                    if (e.lx - r[1]) ^ 2 + (e.ly - r[2]) ^ 2 < 0.16 then gone = true break end
                end
            end
            if not gone then kept[#kept + 1] = e end
        end
        out = kept
    end
    if #(Track.edits.added or {}) > 0 and #models > 0 then
        local m = models[1]
        local _, _, _, mz = size(m.hash)
        for i, a in ipairs(Track.edits.added) do
            local x, y = Geometry.toWorld(pl, a[1], a[2])
            out[#out + 1] = { model = m.name, hash = m.hash, x = x, y = y, z = pl.z + a[3] - mz, h = (pl.h + a[4]) % 360.0, added = i, bottom = mz }
        end
    end

    -- container wall round the outside
    local enc = Config.Props.enclosure
    if enc and enc.enabled then
        local boxes = resolve(enc.models)
        if #boxes == 0 then
            warn('none of the enclosure models exist in this game build, skipping the wall')
        else
            local dx, dy, dz, minZ = size(boxes[1].hash)
            local long, alongX = dx, true
            if dy > dx then long, alongX = dy, false end

            local minX, minY, maxX, maxY = Geometry.bounds(geo)
            local m = enc.margin + Config.Track.width * 0.5
            local desk = Config.Track.desk
            minX, maxX, maxY = minX - m, maxX + m, maxY + m
            minY = math.min(minY - m, desk.y - 3.0)

            local n = 0
            local function wall(ax, ay, bx, by, entrance)
                local len = math.sqrt((bx - ax) ^ 2 + (by - ay) ^ 2)
                local tx, ty = (bx - ax) / len, (by - ay) / len
                local count = math.max(1, math.ceil(len / long))
                local pitch = len / count
                for i = 0, count - 1 do
                    local cx, cy = ax + tx * (i + 0.5) * pitch, ay + ty * (i + 0.5) * pitch
                    local skip = entrance and math.abs(cx - desk.x) < (long + enc.entrance) * 0.5
                    if not skip then
                        local x, y = Geometry.toWorld(pl, cx, cy)
                        local h = alongX and Geometry.headingAlongX(pl, tx, ty) or Geometry.headingForward(pl, tx, ty)
                        for level = 0, (enc.stack or 1) - 1 do
                            n = n + 1
                            add(boxes[(n - 1) % #boxes + 1], x, y, pl.z - minZ + level * dz, h)
                        end
                    end
                end
            end

            wall(minX, minY, maxX, minY, true)
            wall(maxX, minY, maxX, maxY)
            wall(maxX, maxY, minX, maxY)
            wall(minX, maxY, minX, minY)
        end
    end

    return out
end

function Track.despawn()
    spawnToken = spawnToken + 1
    for i = 1, #Track.objects do
        local o = Track.objects[i]
        if not o.removed and DoesEntityExist(o.obj) then DeleteEntity(o.obj) end
    end
    Track.objects, Track.spawned = {}, false
end

--- Works through the props near the player: anything standing in a wall, pillar or
--- planter is taken out (the map is the barrier there) and the rest are sat on the ground.
--- It waits for collision to be loaded, which is why it runs as you get close and not at spawn.
local function fitToMap(token)
    while token == spawnToken and Track.spawned do
        local me, budget, left = GetEntityCoords(PlayerPedId()), 30, 0
        for i = 1, #Track.objects do
            local o = Track.objects[i]
            if not o.checked and o.base then
                left = left + 1
                local dx, dy = o.x - me.x, o.y - me.y
                if budget > 0 and dx * dx + dy * dy < 4900.0 then
                    local found, ground = GetGroundZFor_3dCoord(o.x, o.y, o.base + 1.3, false)
                    if found then
                        o.checked, budget = true, budget - 1
                        local blocked = ground - o.base > 0.45 -- standing on top of a wall
                        if not blocked and o.ix then
                            -- anything solid between the track and just behind the stack?
                            local z = o.base + 0.5
                            local ray = StartExpensiveSynchronousShapeTestLosProbe(
                                o.x + o.ix * 1.4, o.y + o.iy * 1.4, z, o.x - o.ix * 0.8, o.y - o.iy * 0.8, z, 1, 0, 4)
                            local _, hit = GetShapeTestResult(ray)
                            blocked = hit == 1 or hit == true
                        end
                        if blocked then
                            o.removed = true
                            if DoesEntityExist(o.obj) then DeleteEntity(o.obj) end
                        elseif math.abs(ground - o.base) > 0.03 and ground - o.base > -0.6 then
                            o.z = o.z + (ground - o.base)
                            SetEntityCoordsNoOffset(o.obj, o.x, o.y, o.z, false, false, false)
                        end
                    end
                end
            end
        end
        if left == 0 then return end
        Wait(budget == 30 and 1000 or 100)
    end
end

function Track.spawn()
    if Track.spawned or not Track.placement then return end
    Track.spawned = true
    spawnToken = spawnToken + 1
    local token = spawnToken

    local list = Track.placements()
    for i = 1, #list do
        if token ~= spawnToken then return end
        local e = list[i]
        lib.requestModel(e.hash, 10000)
        e.obj = CreateObjectNoOffset(e.hash, e.x, e.y, e.z, false, false, false)
        SetEntityHeading(e.obj, e.h)
        FreezeEntityPosition(e.obj, true)
        SetEntityInvincible(e.obj, true)
        Track.objects[#Track.objects + 1] = e
        if i % 20 == 0 then Wait(0) end
    end

    if Config.Props.barrier.fitToMap then CreateThread(function() fitToMap(token) end) end
end

--- What is actually standing right now, for the ymap export.
function Track.standing()
    local out = {}
    for i = 1, #Track.objects do
        local o = Track.objects[i]
        if not o.removed then out[#out + 1] = { model = o.model, x = o.x, y = o.y, z = o.z, h = o.h } end
    end
    return out
end

-- ---------------------------------------------------------------------------
-- quiet zone: no ambient peds, traffic or parked cars on the circuit
-- ---------------------------------------------------------------------------
local quiet = {}

local function quietBoxes()
    local cfg = Config.QuietZone
    if cfg.boxes then return cfg.boxes end
    local pl = Track.placement
    local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
    local a, b, c, d, lowZ, highZ = Geometry.bounds(geo)
    for _, corner in ipairs({ { a, b }, { c, b }, { c, d }, { a, d } }) do
        local x, y = Geometry.toWorld(pl, corner[1], corner[2])
        minX, minY, maxX, maxY = math.min(minX, x), math.min(minY, y), math.max(maxX, x), math.max(maxY, y)
    end
    local m = cfg.margin
    return { { min = vector3(minX - m, minY - m, pl.z + lowZ - cfg.below), max = vector3(maxX + m, maxY + m, pl.z + highZ + cfg.above) } }
end

local function quietOn()
    if not Config.QuietZone.enabled or #quiet > 0 or not Track.placement then return end
    for _, box in ipairs(quietBoxes()) do
        local a, b = box.min, box.max
        SetAllVehicleGeneratorsActiveInArea(a.x, a.y, a.z, b.x, b.y, b.z, false, false)
        RemoveVehiclesFromGeneratorsInArea(a.x, a.y, a.z, b.x, b.y, b.z, 0)
        SetPedPathsInArea(a.x, a.y, a.z, b.x, b.y, b.z, false, false)
        if Config.QuietZone.roads then SetRoadsInArea(a.x, a.y, a.z, b.x, b.y, b.z, false, false) end
        quiet[#quiet + 1] = {
            box = box,
            pop = AddPopMultiplierArea(a.x, a.y, a.z, b.x, b.y, b.z, 0.0, 0.0, false, true),
            scenario = AddScenarioBlockingArea(a.x, a.y, a.z, b.x, b.y, b.z, false, true, true, true),
        }
    end
end

local function quietOff()
    for _, q in ipairs(quiet) do
        local a, b = q.box.min, q.box.max
        SetAllVehicleGeneratorsActiveInArea(a.x, a.y, a.z, b.x, b.y, b.z, true, false)
        SetPedPathsBackToOriginal(a.x, a.y, a.z, b.x, b.y, b.z, 0)
        if Config.QuietZone.roads then SetRoadsBackToOriginal(a.x, a.y, a.z, b.x, b.y, b.z, 0) end
        if DoesPopMultiplierAreaExist(q.pop) then RemovePopMultiplierArea(q.pop, false) end
        RemoveScenarioBlockingArea(q.scenario, false)
    end
    quiet = {}
end

-- ---------------------------------------------------------------------------
-- sign-on attendant
-- ---------------------------------------------------------------------------
local attendant

local targeted = false -- the attendant has a third-eye option on him

local function useTarget()
    return Config.Desk.target and Config.Desk.target.enabled and GetResourceState('ox_target') == 'started'
end

local function removeAttendant()
    if attendant and targeted then
        pcall(function() exports.ox_target:removeLocalEntity(attendant, 'rsvx_karting_desk') end)
    end
    targeted = false
    if attendant and DoesEntityExist(attendant) then DeleteEntity(attendant) end
    attendant = nil
end

local function spawnAttendant()
    local cfg = Config.Desk.ped
    if attendant or not cfg.enabled or not Track.desk then return end
    local hash = joaat(cfg.model)
    if not IsModelInCdimage(hash) then return warn(('attendant model %s does not exist in this game build'):format(cfg.model)) end

    lib.requestModel(hash, 10000)
    local d = Track.desk
    attendant = CreatePed(4, hash, d.x, d.y, d.z, Track.deskHeading, false, false)
    SetEntityInvincible(attendant, true)
    SetBlockingOfNonTemporaryEvents(attendant, true)
    SetPedCanRagdoll(attendant, false)
    FreezeEntityPosition(attendant, true)
    if cfg.scenario then TaskStartScenarioInPlace(attendant, cfg.scenario, 0, true) end
    SetModelAsNoLongerNeeded(hash)

    if useTarget() then
        local t = Config.Desk.target
        targeted = pcall(function()
            exports.ox_target:addLocalEntity(attendant, {
                {
                    name = 'rsvx_karting_desk',
                    label = t.label,
                    icon = t.icon,
                    distance = t.distance,
                    onSelect = function() OpenKartingMenu() end,
                },
            })
        end)
    end
end

--- Where a driver is dropped after a session: a step in front of the attendant.
function Track.deskStand()
    local d, h = Track.desk, math.rad(Track.deskHeading)
    return vector3(d.x - math.sin(h) * 1.4, d.y + math.cos(h) * 1.4, d.z)
end

local function drawStartLine()
    local g = Track.gates[1]
    local half, z = g.w * 0.5, g.z + 0.03
    local nx, ny = -g.ty, g.tx
    local ax, ay = g.x + nx * half, g.y + ny * half
    local bx, by = g.x - nx * half, g.y - ny * half
    local t = 0.25
    local a1, a2 = vector3(ax - g.tx * t, ay - g.ty * t, z), vector3(ax + g.tx * t, ay + g.ty * t, z)
    local b1, b2 = vector3(bx - g.tx * t, by - g.ty * t, z), vector3(bx + g.tx * t, by + g.ty * t, z)
    for _, tri in ipairs({ { a1, b1, a2 }, { a2, b1, b2 }, { a1, a2, b1 }, { a2, b2, b1 } }) do
        DrawPoly(tri[1].x, tri[1].y, tri[1].z, tri[2].x, tri[2].y, tri[2].z, tri[3].x, tri[3].y, tri[3].z, 240, 240, 236, 255)
    end
end

function Track.setPlacement(pl)
    Track.despawn()
    quietOff()
    removeAttendant()
    if streamPoint then streamPoint:remove() streamPoint = nil end
    if deskPoint then deskPoint:remove() deskPoint = nil end
    lib.hideTextUI()

    Track.placement = pl
    Track.gates, Track.desk = {}, nil
    if not pl then return end

    for i = 1, #localGates do
        local g = localGates[i]
        local x, y = Geometry.toWorld(pl, g.x, g.y)
        local tx, ty = Geometry.dirWorld(pl, g.tx, g.ty)
        Track.gates[i] = { x = x, y = y, z = pl.z + g.z, w = g.w, tx = tx, ty = ty }
    end

    local over = Track.deskOverride
    if over then
        Track.desk, Track.deskHeading = vector3(over.x, over.y, over.z), over.h
    else
        local dx, dy = Geometry.toWorld(pl, Config.Track.desk.x, Config.Track.desk.y)
        Track.desk = vector3(dx, dy, pl.z + (Config.Track.desk.z or 0.0))
        Track.deskHeading = (pl.h + (Config.Track.desk.h or 0.0)) % 360.0
    end

    local bx1, by1, bx2, by2, bz1, bz2 = Geometry.bounds(geo)
    local cx, cy = Geometry.toWorld(pl, (bx1 + bx2) * 0.5, (by1 + by2) * 0.5)

    streamPoint = lib.points.new({
        coords = vector3(cx, cy, pl.z + (bz1 + bz2) * 0.5),
        distance = Config.Track.streamDistance,
        onEnter = function()
            quietOn()
            CreateThread(Track.spawn)
            CreateThread(spawnAttendant)
        end,
        onExit = function()
            Track.despawn()
            quietOff()
            removeAttendant()
        end,
        nearby = function(self)
            if self.currentDistance < 90.0 then drawStartLine() end
        end,
    })

    deskPoint = lib.points.new({
        coords = Track.desk + vector3(0.0, 0.0, 1.0),
        distance = 12.0,
        nearby = function(self)
            if not attendant then
                DrawMarker(2, self.coords.x, self.coords.y, self.coords.z + 0.2, 0.0, 0.0, 0.0, 0.0, 180.0, 0.0,
                    0.35, 0.35, 0.35, 127, 0, 253, 220, true, true, 2, false, nil, nil, false)
            end
            if attendant and not self.settled and self.currentDistance < 10.0 then
                local d = Track.desk
                local found, ground = GetGroundZFor_3dCoord(d.x, d.y, d.z + 1.5, false)
                if found then
                    self.settled = true
                    FreezeEntityPosition(attendant, false)
                    SetEntityCoordsNoOffset(attendant, d.x, d.y, ground + 1.0, false, false, false)
                    FreezeEntityPosition(attendant, true)
                    if Config.Desk.ped.scenario then TaskStartScenarioInPlace(attendant, Config.Desk.ped.scenario, 0, true) end
                end
            end
            -- third eye on the attendant replaces the E prompt
            local close = not targeted and self.currentDistance < 2.6
            if close ~= self.prompt then
                self.prompt = close
                if close then lib.showTextUI(Config.Desk.prompt) else lib.hideTextUI() end
            end
            if close and IsControlJustReleased(0, 38) then OpenKartingMenu() end
        end,
        onExit = function(self)
            if self.prompt then lib.hideTextUI() end
            self.prompt = false
        end,
    })
end

--- World position and heading of a timing gate, for putting a kart back on track.
function Track.gatePose(index)
    local g = Track.gates[index]
    if not g then return nil end
    return vector3(g.x, g.y, g.z + 0.35), math.deg(math.atan(-g.tx, g.ty)) % 360.0
end

RegisterNetEvent('rsvx_karting:placement', function(pl)
    Track.setPlacement(pl)
end)

RegisterNetEvent('rsvx_karting:layout', function(p)
    Track.setLayout(p.layout)
    Track.deskOverride = p.desk
    Track.edits = p.edits or { grid = {}, removed = {}, added = {} }
    Track.setPlacement(p.placement)
end)

RegisterNetEvent('rsvx_karting:desk', function(desk)
    Track.deskOverride = desk
    Track.setPlacement(Track.placement)
end)

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() then
        Track.despawn()
        quietOff()
        removeAttendant()
        lib.hideTextUI()
    end
end)
