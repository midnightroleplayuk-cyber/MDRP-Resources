Placer = { active = false }

local BLOCK = { 14, 15, 16, 17, 24, 25, 37, 38, 44, 140, 141, 142, 172, 173, 174, 175, 10, 11, 19, 81, 82, 99, 100, 177, 191, 194, 199, 200, 201, 241, 242, 257, 263 }

local HELP = table.concat({
    '[LMB] Lock / unlock to surface',
    '[Scroll] Resize  [Shift+Scroll] Width  [Alt+Scroll] Height',
    '[Arrows] Move  [PgUp/PgDn] Push in / out  [Q/E] Rotate',
    '[Ctrl] Fine adjust  [Enter] Confirm  [Backspace] Cancel',
}, '  \n')

local function pressed(c) return IsDisabledControlJustPressed(0, c) end
local function held(c) return IsDisabledControlPressed(0, c) end

local function clampSize(v)
    return math.max(Config.Placer.minSize, math.min(Config.Placer.maxSize, v))
end

function Placer.run(initial)
    if Placer.active then return nil end
    Placer.active = true

    local p = initial and {
        x = initial.x, y = initial.y, z = initial.z, heading = initial.heading,
        width = initial.width, height = initial.height,
    } or {
        x = 0.0, y = 0.0, z = 0.0, heading = GetEntityHeading(PlayerPedId()) + 180.0,
        width = Config.Placer.defaultWidth, height = Config.Placer.defaultHeight,
    }
    local locked = initial ~= nil
    local valid = initial ~= nil
    local result

    lib.showTextUI(HELP, { position = 'left-center' })

    while true do
        Wait(0)
        for i = 1, #BLOCK do DisableControlAction(0, BLOCK[i], true) end

        if not locked then
            local hit, coords, normal = Geometry.raycast(Config.Placer.maxDistance)
            if hit then
                valid = true
                p.x, p.y, p.z = coords.x, coords.y, coords.z
                if math.abs(normal.z) < 0.75 then
                    p.heading = Geometry.headingFromNormal(normal)
                end
            end
        end

        if pressed(24) and valid then locked = not locked end

        local fine = held(36)
        local move = fine and 0.01 or 0.05
        local scale = fine and 1.01 or 1.06
        local turn = fine and 0.1 or 1.0

        local up, down = pressed(241), pressed(242)
        if up or down then
            local f = up and scale or (1 / scale)
            if held(21) then
                p.width = clampSize(p.width * f)
            elseif held(19) then
                p.height = clampSize(p.height * f)
            else
                local nw, nh = p.width * f, p.height * f
                if nw == clampSize(nw) and nh == clampSize(nh) then p.width, p.height = nw, nh end
            end
        end

        if locked then
            local r = Geometry.right(p.heading)
            local n = Geometry.normal(p.heading)
            if held(174) then p.x, p.y = p.x - r.x * move, p.y - r.y * move end
            if held(175) then p.x, p.y = p.x + r.x * move, p.y + r.y * move end
            if held(172) then p.z = p.z + move end
            if held(173) then p.z = p.z - move end
            if held(10) then p.x, p.y = p.x + n.x * move, p.y + n.y * move end
            if held(11) then p.x, p.y = p.x - n.x * move, p.y - n.y * move end
            if held(44) then p.heading = (p.heading + turn) % 360 end
            if held(38) then p.heading = (p.heading - turn) % 360 end
        end

        if valid then
            local tl, tr, br, bl, c, n = Geometry.corners(p, Config.Overlay.surfaceOffset)
            Geometry.drawOutline(tl, tr, br, bl, 125, 0, 253, locked and 90 or 50)
            local tip = c + n * 1.0
            DrawLine(c.x, c.y, c.z, tip.x, tip.y, tip.z, 255, 255, 255, 255)
        end

        if (pressed(191) or pressed(201)) and valid then
            result = p
            break
        end
        if pressed(194) or pressed(177) or pressed(200) then
            break
        end
    end

    lib.hideTextUI()
    Wait(150)
    Placer.active = false
    return result
end
