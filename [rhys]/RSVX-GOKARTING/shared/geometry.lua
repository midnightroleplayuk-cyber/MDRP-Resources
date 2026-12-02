-- Pure maths, no natives: used by client and server, and safe to run outside FiveM.
Geometry = {}

local sqrt, floor, atan, cos, sin, rad, deg = math.sqrt, math.floor, math.atan, math.cos, math.sin, math.rad, math.deg

local STEP = 0.5 -- metres between centre-line samples

local function catmull(a, b, c, d, t)
    local t2, t3 = t * t, t * t * t
    return 0.5 * ((2 * b) + (-a + c) * t + (2 * a - 5 * b + 4 * c - d) * t2 + (-a + 3 * b - 3 * c + d) * t3)
end

--- Smooths the control points into a closed centre line sampled every ~0.5 m.
function Geometry.build(cfg)
    local cp, n = cfg.controlPoints, #cfg.controlPoints
    local dense, steps = {}, 24
    local base, widest = cfg.width, cfg.width

    for i = 1, n do
        local p0, p1, p2, p3 = cp[(i - 2) % n + 1], cp[i], cp[i % n + 1], cp[(i + 1) % n + 1]
        if (p1[4] or base) > widest then widest = p1[4] end
        for k = 0, steps - 1 do
            local t = k / steps
            dense[#dense + 1] = {
                x = catmull(p0[1], p1[1], p2[1], p3[1], t),
                y = catmull(p0[2], p1[2], p2[2], p3[2], t),
                z = (p1[3] or 0.0) + ((p2[3] or 0.0) - (p1[3] or 0.0)) * t,
                w = (p1[4] or base) + ((p2[4] or base) - (p1[4] or base)) * t,
                bare = p1[5] == 'bare',
            }
        end
    end

    local m, cum, total = #dense, { 0.0 }, 0.0
    for i = 1, m do
        local a, b = dense[i], dense[i % m + 1]
        total = total + sqrt((b.x - a.x) ^ 2 + (b.y - a.y) ^ 2)
        cum[i + 1] = total
    end

    local count = floor(total / STEP + 0.5)
    local step = total / count
    local pts, seg = {}, 1

    for j = 0, count - 1 do
        local target = j * step
        while cum[seg + 1] < target do seg = seg + 1 end
        local a, b = dense[seg], dense[seg % m + 1]
        local span = cum[seg + 1] - cum[seg]
        local f = span > 0 and (target - cum[seg]) / span or 0
        pts[j + 1] = { x = a.x + (b.x - a.x) * f, y = a.y + (b.y - a.y) * f, z = a.z + (b.z - a.z) * f, w = a.w + (b.w - a.w) * f, bare = a.bare }
    end

    for i = 1, count do
        local a, b = pts[(i - 2) % count + 1], pts[i % count + 1]
        local dx, dy = b.x - a.x, b.y - a.y
        local len = sqrt(dx * dx + dy * dy)
        pts[i].tx, pts[i].ty = dx / len, dy / len
    end

    return { pts = pts, n = count, step = step, length = total, maxWidth = widest }
end

--- Position, direction, height and track width at distance s along the lap (wraps, negative is fine).
function Geometry.at(track, s)
    s = s % track.length
    local f = s / track.step
    local i = floor(f)
    local frac = f - i
    local a, b = track.pts[i % track.n + 1], track.pts[(i + 1) % track.n + 1]
    local tx, ty = a.tx + (b.tx - a.tx) * frac, a.ty + (b.ty - a.ty) * frac
    local len = sqrt(tx * tx + ty * ty)
    return a.x + (b.x - a.x) * frac, a.y + (b.y - a.y) * frac, tx / len, ty / len, a.z + (b.z - a.z) * frac, a.w + (b.w - a.w) * frac
end

function Geometry.gates(track, count)
    local out = {}
    for g = 1, count do
        local x, y, tx, ty, z, w = Geometry.at(track, (g - 1) * track.length / count)
        out[g] = { x = x, y = y, z = z, w = w, tx = tx, ty = ty }
    end
    return out
end

function Geometry.grid(track, slots, cfg)
    local out = {}
    for k = 1, slots do
        local x, y, tx, ty, z = Geometry.at(track, -(cfg.gridOffset + (k - 1) * cfg.gridSpacing))
        local lat = (k % 2 == 1) and cfg.gridLateral or -cfg.gridLateral
        out[k] = { x = x - ty * lat, y = y + tx * lat, z = z, tx = tx, ty = ty }
    end
    return out
end

local function walk(run, pieceLen, gap, out)
    local ax, ay = run[1].x, run[1].y
    local i, need, placing = 2, pieceLen, true

    while i <= #run do
        local b = run[i]
        local dx, dy = b.x - ax, b.y - ay
        local d = sqrt(dx * dx + dy * dy)
        if d >= need and d > 0 then
            local f = need / d
            local ex, ey = ax + dx * f, ay + dy * f
            if placing then
                out[#out + 1] = { x = (ax + ex) * 0.5, y = (ay + ey) * 0.5, z = b.z, tx = dx / d, ty = dy / d, i = b.i }
            end
            ax, ay = ex, ey
            if gap > 0 then
                placing = not placing
                need = placing and pieceLen or gap
            end
        else
            i = i + 1
        end
    end
end

--- Barrier pieces down one side of the track (side 1 = left of travel, -1 = right),
--- set `extra` metres outside the edge of the racing surface.
--- Anything that would sit inside the racing surface on a tight bend is dropped,
--- and nothing is placed along sections marked 'bare'.
--- Returns the pieces and the loose ends of each run.
function Geometry.barriers(track, side, extra, pieceLen, gap)
    local pts, n = track.pts, track.n
    local off, keep, kept = {}, {}, 0

    for i = 1, n do
        local p = pts[i]
        local offset = p.w * 0.5 + extra
        local qx, qy = p.x - side * p.ty * offset, p.y + side * p.tx * offset
        local ok = true
        for j = 1, n do
            local c = pts[j]
            local dx, dy = c.x - qx, c.y - qy
            local reach = c.w * 0.5 + extra - 0.15
            if dx * dx + dy * dy < reach * reach then ok = false break end
        end
        ok = ok and not p.bare
        off[i], keep[i] = { x = qx, y = qy, z = p.z, i = i }, ok
        if ok then kept = kept + 1 end
    end

    local pieces, ends = {}, {}
    if kept == 0 then return pieces, ends end

    if kept == n then
        local run = {}
        for i = 1, n do run[i] = off[i] end
        run[n + 1] = off[1]
        walk(run, pieceLen, gap or 0, pieces)
        return pieces, ends
    end

    local start
    for i = 1, n do
        if keep[i] and not keep[(i - 2) % n + 1] then start = i break end
    end

    local run
    for k = 0, n - 1 do
        local i = (start - 1 + k) % n + 1
        if keep[i] then
            run = run or {}
            run[#run + 1] = off[i]
        elseif run then
            ends[#ends + 1], ends[#ends + 2] = run[1], run[#run]
            walk(run, pieceLen, gap or 0, pieces)
            run = nil
        end
    end
    if run then
        ends[#ends + 1], ends[#ends + 2] = run[1], run[#run]
        walk(run, pieceLen, gap or 0, pieces)
    end

    return pieces, ends
end

--- Where two parts of the circuit run side by side their barriers end up as a
--- double row. This thins them to a single shared row: a piece is dropped when a
--- piece already kept from a different stretch of track sits within `dist` of it.
function Geometry.mergeRows(track, rows, dist)
    local cell, grid, out = dist, {}, {}
    local along = math.max(8.0, dist * 4) / track.step -- samples; closer than this along the lap is the same stretch
    local n, d2 = track.n, dist * dist

    for r = 1, #rows do
        local kept = {}
        for _, p in ipairs(rows[r]) do
            local gx, gy = floor(p.x / cell), floor(p.y / cell)
            local clash = false
            for ix = gx - 1, gx + 1 do
                for iy = gy - 1, gy + 1 do
                    local bucket = grid[ix .. ':' .. iy]
                    if bucket then
                        for _, q in ipairs(bucket) do
                            local gap = math.abs(p.i - q.i)
                            if gap > n / 2 then gap = n - gap end
                            if (q.row ~= r or gap > along) and (p.x - q.x) ^ 2 + (p.y - q.y) ^ 2 < d2 then
                                clash = true
                                break
                            end
                        end
                    end
                    if clash then break end
                end
                if clash then break end
            end
            if not clash then
                p.row = r
                local key = gx .. ':' .. gy
                grid[key] = grid[key] or {}
                grid[key][#grid[key] + 1] = p
                kept[#kept + 1] = p
            end
        end
        out[r] = kept
    end
    return out
end

--- Removes leftover fragments: a handful of pieces cut off from the rest of their row
--- (they end up poking into the track at junctions and tight corners).
function Geometry.dropStubs(rows, maxGap, minCount)
    local out, g2 = {}, maxGap * maxGap
    for r = 1, #rows do
        local kept, run = {}, {}
        local function flush()
            if #run >= minCount then
                for i = 1, #run do kept[#kept + 1] = run[i] end
            end
            run = {}
        end
        for i, p in ipairs(rows[r]) do
            local q = rows[r][i - 1]
            if q and (p.x - q.x) ^ 2 + (p.y - q.y) ^ 2 > g2 then flush() end
            run[#run + 1] = p
        end
        flush()
        out[r] = kept
    end
    return out
end

function Geometry.bounds(track)
    local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
    local minZ, maxZ = math.huge, -math.huge
    for i = 1, track.n do
        local p = track.pts[i]
        if p.z < minZ then minZ = p.z end
        if p.z > maxZ then maxZ = p.z end
        if p.x < minX then minX = p.x end
        if p.x > maxX then maxX = p.x end
        if p.y < minY then minY = p.y end
        if p.y > maxY then maxY = p.y end
    end
    return minX, minY, maxX, maxY, minZ, maxZ
end

-- Local -> world. A placement is { x, y, z, h } with h in GTA heading degrees.
function Geometry.toWorld(pl, x, y)
    local c, s = cos(rad(pl.h)), sin(rad(pl.h))
    return pl.x + x * c - y * s, pl.y + x * s + y * c
end

function Geometry.toLocal(pl, wx, wy)
    local c, s = cos(rad(pl.h)), sin(rad(pl.h))
    local dx, dy = wx - pl.x, wy - pl.y
    return dx * c + dy * s, -dx * s + dy * c
end

function Geometry.dirLocal(pl, wx, wy)
    local c, s = cos(rad(pl.h)), sin(rad(pl.h))
    return wx * c + wy * s, -wx * s + wy * c
end

function Geometry.dirWorld(pl, tx, ty)
    local c, s = cos(rad(pl.h)), sin(rad(pl.h))
    return tx * c - ty * s, tx * s + ty * c
end

--- Heading that points an entity's nose (model +Y) along the direction.
function Geometry.headingForward(pl, tx, ty)
    local wx, wy = Geometry.dirWorld(pl, tx, ty)
    return deg(atan(-wx, wy)) % 360.0
end

--- Heading that lays an entity's side (model +X) along the direction.
function Geometry.headingAlongX(pl, tx, ty)
    local wx, wy = Geometry.dirWorld(pl, tx, ty)
    return deg(atan(wy, wx)) % 360.0
end

-- ---------------------------------------------------------------------------
-- Track creator helpers
-- ---------------------------------------------------------------------------

-- Even spacing round a closed loop of { x, y, z } points.
local function resampleLoop(P, step)
    local n, cum, total = #P, { 0.0 }, 0.0
    for i = 1, n do
        local a, b = P[i], P[i % n + 1]
        total = total + sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2)
        cum[i + 1] = total
    end
    local count = math.max(8, floor(total / step + 0.5))
    local s, out, seg = total / count, {}, 1
    for j = 0, count - 1 do
        local target = j * s
        while cum[seg + 1] < target do seg = seg + 1 end
        local a, b = P[seg], P[seg % n + 1]
        local span = cum[seg + 1] - cum[seg]
        local f = span > 0 and (target - cum[seg]) / span or 0
        out[j + 1] = { a[1] + (b[1] - a[1]) * f, a[2] + (b[2] - a[2]) * f, a[3] + (b[3] - a[3]) * f }
    end
    return out, total, s
end

-- Gaussian smoothing round a closed loop; c picks the coordinate.
local function smoothLoop(P, sigma, spacing, coords)
    local n, k = #P, math.ceil(4 * sigma / spacing)
    local w, sum = {}, 0.0
    for i = -k, k do
        w[i] = math.exp(-0.5 * (i * spacing / sigma) ^ 2)
        sum = sum + w[i]
    end
    local out = {}
    for i = 1, n do
        local q = { P[i][1], P[i][2], P[i][3] }
        for _, c in ipairs(coords) do
            local acc = 0.0
            for j = -k, k do acc = acc + P[(i - 1 + j) % n + 1][c] * w[j] end
            q[c] = acc / sum
        end
        out[i] = q
    end
    return out
end

--- Turns a driven lap ({ {x, y, z}, ... } in driving order, first point on the start
--- line) into control points { x, y, z, width } for a fixed layout. The wobble of
--- the driven line is smoothed out; the start line stays where the lap began.
function Geometry.fromRecording(points, width)
    local P = {}
    for i = 1, #points do P[i] = { points[i][1], points[i][2], points[i][3] } end

    -- the end of the lap overlaps the start: drop it so the loop closes cleanly
    while #P > 12 do
        local a, b = P[#P], P[1]
        if (a[1] - b[1]) ^ 2 + (a[2] - b[2]) ^ 2 < 9.0 then table.remove(P) else break end
    end

    local fine, _, s = resampleLoop(P, 0.5)
    fine = smoothLoop(fine, 1.4, s, { 1, 2 })
    fine = smoothLoop(fine, 3.0, s, { 3 })
    local coarse = resampleLoop(fine, 3.0)

    local cp = {}
    for i = 1, #coarse do
        local q = coarse[i]
        cp[i] = { floor(q[1] * 100 + 0.5) / 100, floor(q[2] * 100 + 0.5) / 100, floor(q[3] * 100 + 0.5) / 100, width }
    end
    return cp
end

--- Closest that two separate stretches of the circuit come to each other (centre to
--- centre, ignoring anything more than 3 m apart in height, so bridges are fine).
function Geometry.minSeparation(track)
    local pts, n = track.pts, track.n
    local skip = math.max(20, floor(20.0 / track.step))
    local best, at = math.huge, nil
    for i = 1, n, 2 do
        local a = pts[i]
        for j = i + skip, n, 2 do
            if (i - j) % n >= skip and (j - i) % n >= skip then
                local b = pts[j]
                if math.abs(a.z - b.z) < 3.0 then
                    local d = (a.x - b.x) ^ 2 + (a.y - b.y) ^ 2
                    if d < best then best, at = d, { x = (a.x + b.x) * 0.5, y = (a.y + b.y) * 0.5, z = a.z } end
                end
            end
        end
    end
    return sqrt(best), at
end
