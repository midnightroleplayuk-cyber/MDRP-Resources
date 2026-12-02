Billboards = { boards = {}, previews = {}, hidden = {} }

local Boards = Billboards.boards
local Previews = Billboards.previews

local function position(b)
    if b.mode == 'overlay' and b.placement then
        return vector3(b.placement.x, b.placement.y, b.placement.z)
    end
    if b.mode == 'texture' and b.texture and b.texture.coords then
        local c = b.texture.coords
        return vector3(c.x, c.y, c.z)
    end
    return nil
end

local function designOf(b)
    return Previews[b.id] or b.design
end

local function show(b, slot, fresh)
    local design = designOf(b)
    if slot.tier == 'far' then
        local copy = {}
        for k, v in pairs(design) do copy[k] = v end
        copy.lod = true
        design = copy
    end
    Slots.send(slot, design)

    if fresh then
        local id = b.id
        slot.ready = false
        SetTimeout(Config.Streaming.swapDelay, function()
            if Slots.byBoard[id] ~= slot then return end
            Slots.finishRetire(id)
            slot.ready = true
            local cur = Boards[id]
            if cur and cur.mode == 'texture' then Slots.applyTargets(slot, cur.texture.targets) end
        end)
    elseif b.mode == 'texture' and slot.ready then
        Slots.clearTargets(slot)
        Slots.applyTargets(slot, b.texture.targets)
    end
end

function Billboards.refresh(id)
    local b = Boards[id]
    local slot = Slots.byBoard[id]
    if b and slot then show(b, slot) end
end

function Billboards.preview(id, design)
    Previews[id] = design
    Billboards.refresh(id)
end

function Billboards.clearPreview(id)
    if id then
        Previews[id] = nil
        Billboards.refresh(id)
        return
    end
    local ids = {}
    for k in pairs(Previews) do ids[#ids + 1] = k end
    for i = 1, #ids do
        Previews[ids[i]] = nil
        Billboards.refresh(ids[i])
    end
end

local function upsert(b)
    local old = Boards[b.id]
    Boards[b.id] = b
    if old and Slots.byBoard[b.id] then
        if not b.enabled then
            Slots.release(b.id)
        else
            show(b, Slots.byBoard[b.id])
        end
    end
end

local function remove(id)
    Slots.release(id)
    Boards[id] = nil
    Previews[id] = nil
end

local function load(list)
    for id in pairs(Boards) do
        if not list[id] and not list[tostring(id)] then remove(id) end
    end
    for _, b in pairs(list) do upsert(b) end
end

RegisterNetEvent('rsvx_billboards:sync', function(list) load(list) end)
RegisterNetEvent('rsvx_billboards:upsert', function(b) upsert(b) end)
RegisterNetEvent('rsvx_billboards:remove', function(id) remove(id) end)

CreateThread(function()
    load(lib.callback.await('rsvx_billboards:list', false) or {})

    while true do
        local me = GetEntityCoords(PlayerPedId())
        local lod = Config.Streaming.lod
        local near, far = {}, {}

        for id, b in pairs(Boards) do
            if b.enabled and not Billboards.hidden[id] then
                local pos = position(b)
                local dist = pos and #(me - pos) or 0.0
                local forced = Previews[id] ~= nil
                if forced or dist <= (b.distance or Config.Streaming.defaultDistance) then
                    near[#near + 1] = { id = id, dist = dist, forced = forced }
                elseif lod.enabled and dist <= lod.distance then
                    far[#far + 1] = { id = id, dist = dist }
                end
            end
        end

        table.sort(near, function(a, b)
            if a.forced ~= b.forced then return a.forced end
            return a.dist < b.dist
        end)

        local want = {}
        for i = 1, #near do
            if i <= Config.Streaming.maxActive then
                want[near[i].id] = 'near'
            elseif lod.enabled then
                far[#far + 1] = near[i]
            end
        end

        table.sort(far, function(a, b) return a.dist < b.dist end)
        for i = 1, math.min(#far, lod.maxActive) do want[far[i].id] = 'far' end

        local drop, swap = {}, {}
        for id, slot in pairs(Slots.byBoard) do
            if not want[id] then drop[#drop + 1] = id elseif slot.tier ~= want[id] then swap[#swap + 1] = id end
        end
        for id in pairs(Slots.retiring) do
            if not want[id] then drop[#drop + 1] = id end
        end
        for i = 1, #drop do Slots.release(drop[i]) end
        for i = 1, #swap do Slots.retire(swap[i]) end

        for id, tier in pairs(want) do
            if not Slots.byBoard[id] and Boards[id] then
                local slot = Slots.acquire(id, tier)
                if slot and Boards[id] then show(Boards[id], slot, true) end
            end
        end

        -- Both pools full mid-swap: give up the old slot so the next pass can place the board
        local stuck = {}
        for id in pairs(Slots.retiring) do
            if not Slots.byBoard[id] then stuck[#stuck + 1] = id end
        end
        for i = 1, #stuck do Slots.finishRetire(stuck[i]) end

        Wait(Config.Streaming.tick)
    end
end)

CreateThread(function()
    while true do
        Wait(Config.Streaming.reapplyEvery)
        for id, slot in pairs(Slots.byBoard) do
            local b = Boards[id]
            if b and b.mode == 'texture' and slot.ready and slot.targets then
                Slots.applyTargets(slot, slot.targets)
            end
        end
    end
end)

local function brightness(b)
    if b.lit then return 255 end
    local hour = GetClockHours()
    if hour >= 21 or hour < 6 then return Config.Overlay.nightBrightness end
    if hour >= 19 then return math.floor(255 - (255 - Config.Overlay.nightBrightness) * ((hour - 19) / 2)) end
    return 255
end

CreateThread(function()
    while true do
        local drew = false
        local cam = GetFinalRenderedCamCoord()
        local hour = GetClockHours()
        local night = hour >= 19 or hour < 6
        for id, b in pairs(Boards) do
            local slot = Slots.byBoard[id]
            if not (slot and slot.ready) then slot = Slots.retiring[id] end
            if slot and b.mode == 'overlay' and b.placement then
                drew = true
                if not b.faces then b.faces = Geometry.faces(b.placement, Config.Overlay.surfaceOffset) end
                local bright = brightness(b)
                local frame = b.placement.frame
                for i = 1, #b.faces do
                    local f = b.faces[i]
                    local c, n = f.c, f.n
                    local toCam = cam - c
                    if toCam.x * n.x + toCam.y * n.y + toCam.z * n.z > 0.0 then
                        Geometry.drawTextured(f.tl, f.tr, f.br, f.bl, slot.txd, slot.tex, bright, f.u0, f.u1)
                        if frame and frame > 0 then Geometry.drawFrame(f.tl, f.tr, f.br, f.bl, frame, Config.Overlay.frameColour, f.first, f.last) end
                        if night and b.placement.glow and slot.tier == 'near' then
                            local g = Config.Overlay.glow
                            local p = c + n * g.offset
                            local w = f.tr - f.tl
                            DrawLightWithRange(p.x, p.y, p.z, g.colour[1], g.colour[2], g.colour[3], math.max(#w, b.placement.height) * g.range, g.intensity)
                        end
                    end
                end
            end
        end
        Wait(drew and 0 or 250)
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() then Slots.destroyAll() end
end)
