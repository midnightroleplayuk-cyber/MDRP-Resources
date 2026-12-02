Geometry = {}

local UP = vector3(0.0, 0.0, 1.0)

function Geometry.normal(heading)
    local h = math.rad(heading)
    return vector3(-math.sin(h), math.cos(h), 0.0)
end

function Geometry.right(heading)
    local h = math.rad(heading)
    return vector3(-math.cos(h), -math.sin(h), 0.0)
end

function Geometry.headingFromNormal(n)
    return math.deg(math.atan(-n.x, n.y)) % 360
end

function Geometry.corners(p, offset)
    local n = Geometry.normal(p.heading)
    local r = Geometry.right(p.heading)
    local c = vector3(p.x, p.y, p.z) + n * (offset or 0.0)
    local hw, hh = r * (p.width / 2), UP * (p.height / 2)
    return c - hw + hh, c + hw + hh, c + hw - hh, c - hw - hh, c, n
end

function Geometry.camDirection()
    local rot = GetFinalRenderedCamRot(2)
    local rx, rz = math.rad(rot.x), math.rad(rot.z)
    local c = math.abs(math.cos(rx))
    return vector3(-math.sin(rz) * c, math.cos(rz) * c, math.sin(rx))
end

function Geometry.raycast(distance)
    local from = GetFinalRenderedCamCoord()
    local to = from + Geometry.camDirection() * distance
    local handle = StartExpensiveSynchronousShapeTestLosProbe(from.x, from.y, from.z, to.x, to.y, to.z, 1 | 16, PlayerPedId(), 4)
    local _, hit, coords, normal, entity = GetShapeTestResult(handle)
    return hit == 1, coords, normal, entity
end

local function tri(a, b, c, r, g, bl, al, txd, tex, ua, va, ub, vb, uc, vc)
    DrawSpritePoly(a.x, a.y, a.z, b.x, b.y, b.z, c.x, c.y, c.z, r, g, bl, al, txd, tex, ua, va, 1.0, ub, vb, 1.0, uc, vc, 1.0)
end

function Geometry.drawTextured(tl, tr, br, bl, txd, tex, bright, u0, u1)
    u0, u1 = u0 or 0.0, u1 or 1.0
    tri(tl, bl, br, bright, bright, bright, 255, txd, tex, u0, 0.0, u0, 1.0, u1, 1.0)
    tri(tl, br, tr, bright, bright, bright, 255, txd, tex, u0, 0.0, u1, 1.0, u1, 0.0)
    tri(tl, br, bl, bright, bright, bright, 255, txd, tex, u0, 0.0, u1, 1.0, u0, 1.0)
    tri(tl, tr, br, bright, bright, bright, 255, txd, tex, u0, 0.0, u1, 0.0, u1, 1.0)
end

-- The main face plus any wrap sections, each continuing from the right edge of the one before
function Geometry.faces(p, offset)
    local wrap = p.wrap or {}
    local total = p.width
    for i = 1, #wrap do total = total + wrap[i].width end
    local faces = {}
    local seg = p
    local u = 0.0
    for i = 0, #wrap do
        if i > 0 then
            local r = Geometry.right(seg.heading)
            local ex, ey = seg.x + r.x * seg.width / 2, seg.y + r.y * seg.width / 2
            local heading = seg.heading + wrap[i].turn
            local r2 = Geometry.right(heading)
            local w = wrap[i].width
            seg = { x = ex + r2.x * w / 2, y = ey + r2.y * w / 2, z = p.z, heading = heading, width = w, height = p.height }
        end
        local tl, tr, br, bl, c, n = Geometry.corners(seg, offset)
        local u1 = u + seg.width / total
        faces[#faces + 1] = { tl = tl, tr = tr, br = br, bl = bl, c = c, n = n, u0 = u, u1 = u1, first = i == 0, last = i == #wrap }
        u = u1
    end
    return faces
end

local function quad(a, b, c, d, r, g, bl)
    DrawPoly(a.x, a.y, a.z, b.x, b.y, b.z, c.x, c.y, c.z, r, g, bl, 255)
    DrawPoly(a.x, a.y, a.z, c.x, c.y, c.z, d.x, d.y, d.z, r, g, bl, 255)
    DrawPoly(a.x, a.y, a.z, c.x, c.y, c.z, b.x, b.y, b.z, r, g, bl, 255)
    DrawPoly(a.x, a.y, a.z, d.x, d.y, d.z, c.x, c.y, c.z, r, g, bl, 255)
end

function Geometry.drawFrame(tl, tr, br, bl, width, colour, left, right)
    local ex = (tr - tl) * (width / #(tr - tl))
    local ey = UP * width
    local lx, rx = left and ex or ex * 0.0, right and ex or ex * 0.0
    local otl, otr, obr, obl = tl - lx + ey, tr + rx + ey, br + rx - ey, bl - lx - ey
    local r, g, b = colour[1], colour[2], colour[3]
    quad(otl, otr, tr, tl, r, g, b)
    quad(bl, br, obr, obl, r, g, b)
    if right then quad(tr, otr, obr, br, r, g, b) end
    if left then quad(otl, tl, bl, obl, r, g, b) end
end

function Geometry.drawOutline(tl, tr, br, bl, r, g, b, a)
    DrawLine(tl.x, tl.y, tl.z, tr.x, tr.y, tr.z, r, g, b, 255)
    DrawLine(tr.x, tr.y, tr.z, br.x, br.y, br.z, r, g, b, 255)
    DrawLine(br.x, br.y, br.z, bl.x, bl.y, bl.z, r, g, b, 255)
    DrawLine(bl.x, bl.y, bl.z, tl.x, tl.y, tl.z, r, g, b, 255)
    DrawPoly(tl.x, tl.y, tl.z, bl.x, bl.y, bl.z, br.x, br.y, br.z, r, g, b, a)
    DrawPoly(tl.x, tl.y, tl.z, br.x, br.y, br.z, tr.x, tr.y, tr.z, r, g, b, a)
    DrawPoly(tl.x, tl.y, tl.z, br.x, br.y, br.z, bl.x, bl.y, bl.z, r, g, b, a)
    DrawPoly(tl.x, tl.y, tl.z, tr.x, tr.y, tr.z, br.x, br.y, br.z, r, g, b, a)
end
