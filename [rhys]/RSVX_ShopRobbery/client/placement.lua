Placement = {}

local active = false

local function camDirection()
    local rot = GetGameplayCamRot(2)
    local rx, rz = math.rad(rot.x), math.rad(rot.z)
    local c = math.abs(math.cos(rx))
    return vec3(-math.sin(rz) * c, math.cos(rz) * c, math.sin(rx))
end

local function raycast(flags, ignore)
    local origin = GetGameplayCamCoord()
    local dest = origin + camDirection() * 40.0
    local ray = StartShapeTestLosProbe(origin.x, origin.y, origin.z, dest.x, dest.y, dest.z, flags or -1, ignore or cache.ped, 4)
    local result, hit, coords, _, entity = GetShapeTestResult(ray)
    while result == 1 do
        Wait(0)
        result, hit, coords, _, entity = GetShapeTestResult(ray)
    end
    return hit == 1, coords, entity
end

local function help(lines)
    lib.showTextUI(table.concat(lines, '  \n'), { position = 'left-center' })
end

local function drawText3D(c, text)
    SetDrawOrigin(c.x, c.y, c.z, 0)
    SetTextScale(0.3, 0.3)
    SetTextFont(4)
    SetTextCentre(true)
    SetTextOutline()
    BeginTextCommandDisplayText('STRING')
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(0.0, 0.0)
    ClearDrawOrigin()
end

local function ghost(kind, model)
    local hash = Client.model(model)
    if not hash or not IsModelValid(hash) then return nil end
    lib.requestModel(hash, 5000)
    local pos = GetEntityCoords(cache.ped)
    local ent
    if kind == 'ped' then
        ent = CreatePed(4, hash, pos.x, pos.y, pos.z - 5.0, 0.0, false, false)
        FreezeEntityPosition(ent, true)
        SetBlockingOfNonTemporaryEvents(ent, true)
    else
        ent = CreateObjectNoOffset(hash, pos.x, pos.y, pos.z - 5.0, false, false, false)
        FreezeEntityPosition(ent, true)
    end
    SetEntityAlpha(ent, 170, false)
    SetEntityCollision(ent, false, false)
    SetModelAsNoLongerNeeded(hash)
    return ent
end

local function controls()
    DisableControlAction(0, 24, true)
    DisableControlAction(0, 25, true)
    DisableControlAction(0, 14, true)
    DisableControlAction(0, 15, true)
    DisableControlAction(0, 16, true)
    DisableControlAction(0, 17, true)
    DisableControlAction(0, 140, true)
    DisableControlAction(0, 141, true)
    DisableControlAction(0, 142, true)
    DisableControlAction(0, 200, true)
end

-- kind: point | prop | ped | entity | pedEntity
function Placement.single(kind, model, heading)
    if active then return nil end
    active = true
    local ent = (kind == 'prop' or kind == 'ped') and ghost(kind, model) or nil
    local h = heading or GetEntityHeading(cache.ped)
    local zOff = 0.0
    local result, outlined
    local picking = kind == 'entity' or kind == 'pedEntity'
    if picking then
        help({ locale(kind == 'pedEntity' and 'place_ped_aim' or 'place_entity_aim'), '[E] ' .. locale('place_select'), '[Backspace] ' .. locale('place_cancel') })
    else
        help({ '[Scroll] ' .. locale('place_rotate'), '[PgUp/PgDn] ' .. locale('place_height'), '[E] ' .. locale('place_confirm'), '[Backspace] ' .. locale('place_cancel') })
    end
    while true do
        Wait(0)
        controls()
        local hit, coords, entity = raycast(kind == 'entity' and 16 or kind == 'pedEntity' and 12 or -1, ent)
        local fine = IsControlPressed(0, 21)
        local step = fine and 1.0 or 5.0
        if IsDisabledControlPressed(0, 15) or IsDisabledControlJustPressed(0, 15) then h = (h + step) % 360 end
        if IsDisabledControlPressed(0, 14) or IsDisabledControlJustPressed(0, 14) then h = (h - step) % 360 end
        if IsControlJustPressed(0, 10) then zOff = zOff + (fine and 0.01 or 0.05) end
        if IsControlJustPressed(0, 11) then zOff = zOff - (fine and 0.01 or 0.05) end
        if picking then
            local valid = hit and entity ~= 0 and DoesEntityExist(entity)
                and (kind == 'pedEntity' and GetEntityType(entity) == 1 and not IsPedAPlayer(entity) or kind == 'entity' and GetEntityType(entity) == 3)
            if outlined and outlined ~= entity then
                if DoesEntityExist(outlined) then SetEntityDrawOutline(outlined, false) end
                outlined = nil
            end
            if valid then
                local ec = GetEntityCoords(entity)
                if outlined ~= entity then
                    SetEntityDrawOutline(entity, true)
                    SetEntityDrawOutlineColor(155, 77, 255, 255)
                    outlined = entity
                end
                drawText3D(ec + vec3(0, 0, 0.6), ('%s'):format(GetEntityArchetypeName(entity) ~= '' and GetEntityArchetypeName(entity) or GetEntityModel(entity)))
                if IsControlJustPressed(0, 38) then
                    SetEntityDrawOutline(entity, false)
                    local name = GetEntityArchetypeName(entity)
                    result = {
                        coords = { x = ec.x, y = ec.y, z = ec.z, w = GetEntityHeading(entity) },
                        model = (name and name ~= '') and name or tostring(GetEntityModel(entity)),
                    }
                    break
                end
            end
        elseif hit then
            local p = coords + vec3(0, 0, zOff)
            if ent then
                local z = kind == 'ped' and p.z + 1.0 or p.z
                SetEntityCoordsNoOffset(ent, p.x, p.y, z, false, false, false)
                SetEntityHeading(ent, h)
            else
                DrawMarker(28, p.x, p.y, p.z, 0, 0, 0, 0, 0, 0, 0.15, 0.15, 0.15, 155, 77, 255, 200, false, false, 2, false, nil, nil, false)
                local fwd = vec3(-math.sin(math.rad(h)), math.cos(math.rad(h)), 0) * 0.6
                DrawLine(p.x, p.y, p.z, p.x + fwd.x, p.y + fwd.y, p.z, 224, 55, 158, 255)
            end
            if IsControlJustPressed(0, 38) then
                local z = kind == 'ped' and p.z + 1.0 or p.z
                result = { coords = { x = p.x, y = p.y, z = z, w = h }, model = model }
                break
            end
        end
        if IsControlJustPressed(0, 177) or IsDisabledControlJustPressed(0, 200) then break end
    end
    lib.hideTextUI()
    if outlined and DoesEntityExist(outlined) then SetEntityDrawOutline(outlined, false) end
    if ent and DoesEntityExist(ent) then DeleteEntity(ent) end
    active = false
    return result
end

function Placement.poly()
    if active then return nil end
    active = true
    local points = {}
    help({ '[E] ' .. locale('place_add_point'), '[Enter] ' .. locale('place_finish'), '[Backspace] ' .. locale('place_undo') })
    local result
    while true do
        Wait(0)
        controls()
        local hit, coords = raycast(1)
        for i, p in ipairs(points) do
            local n = points[i + 1] or points[1]
            DrawLine(p.x, p.y, p.z, n.x, n.y, n.z, 224, 55, 158, 255)
            DrawLine(p.x, p.y, p.z, p.x, p.y, p.z + 3.0, 155, 77, 255, 200)
        end
        if hit then
            DrawMarker(28, coords.x, coords.y, coords.z, 0, 0, 0, 0, 0, 0, 0.2, 0.2, 0.2, 155, 77, 255, 200, false, false, 2, false, nil, nil, false)
            if IsControlJustPressed(0, 38) then points[#points + 1] = coords end
        end
        if IsControlJustPressed(0, 191) and #points >= 3 then
            result = {}
            for i, p in ipairs(points) do result[i] = { x = p.x, y = p.y, z = p.z } end
            break
        end
        if IsControlJustPressed(0, 177) or IsDisabledControlJustPressed(0, 200) then
            if #points == 0 then break end
            points[#points] = nil
        end
    end
    lib.hideTextUI()
    active = false
    return result
end

local function boxCorners(zone)
    local c, s = Utils.vec3(zone.coords), zone.size
    local r = math.rad(zone.rotation or 0.0)
    local cos, sin = math.cos(r), math.sin(r)
    local out = {}
    for _, o in ipairs({ { -1, -1 }, { 1, -1 }, { 1, 1 }, { -1, 1 } }) do
        local lx, ly = o[1] * s.x / 2, o[2] * s.y / 2
        out[#out + 1] = vec3(c.x + lx * cos - ly * sin, c.y + lx * sin + ly * cos, c.z - s.z / 2)
    end
    return out, s.z
end

function Placement.drawZone(zone)
    if zone.type == 'sphere' then
        local c = Utils.vec3(zone.coords)
        local d = zone.radius * 2
        DrawMarker(28, c.x, c.y, c.z, 0, 0, 0, 0, 0, 0, d, d, d, 155, 77, 255, 60, false, false, 2, false, nil, nil, false)
        return
    end
    local pts, height
    if zone.type == 'box' then
        pts, height = boxCorners(zone)
    else
        pts, height = {}, zone.thickness * 2
        for i, p in ipairs(zone.points) do pts[i] = vec3(p.x, p.y, p.z - zone.thickness) end
    end
    for i, p in ipairs(pts) do
        local n = pts[i + 1] or pts[1]
        DrawLine(p.x, p.y, p.z, n.x, n.y, n.z, 224, 55, 158, 255)
        DrawLine(p.x, p.y, p.z + height, n.x, n.y, n.z + height, 224, 55, 158, 255)
        DrawLine(p.x, p.y, p.z, p.x, p.y, p.z + height, 155, 77, 255, 255)
    end
end

function Placement.previewZone(zone, seconds)
    if active or type(zone) ~= 'table' or not zone.type then return end
    active = true
    help({ locale('preview_zone'), '[Backspace] ' .. locale('place_done') })
    local untilAt = GetGameTimer() + (seconds or 20) * 1000
    while GetGameTimer() < untilAt do
        Wait(0)
        Placement.drawZone(zone)
        local inside = Utils.inZone(zone, GetEntityCoords(cache.ped))
        drawText3D(GetEntityCoords(cache.ped) + vec3(0, 0, 1.1), inside and locale('preview_inside') or locale('preview_outside'))
        if IsControlJustPressed(0, 177) or IsDisabledControlJustPressed(0, 200) then break end
        DisableControlAction(0, 200, true)
    end
    lib.hideTextUI()
    active = false
end

function Placement.previewLocation(def, seconds)
    if active then return end
    active = true
    local spawned = {}
    if def.ped and def.ped.coords and def.ped.model then
        local c = def.ped.coords
        local hash = Client.model(def.ped.model)
        if IsModelValid(hash) then
            lib.requestModel(hash, 5000)
            local ped = CreatePed(4, hash, c.x, c.y, c.z - 1.0, c.w or 0.0, false, false)
            FreezeEntityPosition(ped, true)
            SetEntityInvincible(ped, true)
            SetBlockingOfNonTemporaryEvents(ped, true)
            spawned[#spawned + 1] = ped
        end
    end
    for _, list in ipairs({ def.registers or {}, def.safes or {} }) do
        for _, item in ipairs(list) do
            if item.spawn and item.model then
                local obj = Props.spawn(item.model, item.coords)
                if obj then spawned[#spawned + 1] = obj end
            end
        end
    end
    help({ locale('preview_location'), '[Backspace] ' .. locale('place_done') })
    local untilAt = GetGameTimer() + (seconds or 30) * 1000
    while GetGameTimer() < untilAt do
        Wait(0)
        if def.zone and def.zone.type then Placement.drawZone(def.zone) end
        for i, r in ipairs(def.registers or {}) do drawText3D(Utils.vec3(r.coords) + vec3(0, 0, 0.3), ('~p~%s %d'):format(locale('register'), i)) end
        for i, s in ipairs(def.safes or {}) do drawText3D(Utils.vec3(s.coords) + vec3(0, 0, 0.5), ('~p~%s %d'):format(locale('safe'), i)) end
        if IsControlJustPressed(0, 177) or IsDisabledControlJustPressed(0, 200) then break end
        DisableControlAction(0, 200, true)
    end
    for _, e in ipairs(spawned) do if DoesEntityExist(e) then DeleteEntity(e) end end
    lib.hideTextUI()
    active = false
end
