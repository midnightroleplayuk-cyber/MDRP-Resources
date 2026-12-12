local hoseData, feedData, transferData = {}, {}, {}
local remoteFx = {}
local localFx, localFxKey
local pedOffset = vec3(0.2, 0.75, 0.35)
local branchTip = vec3(0.0, 0.19, 0.045) -- nozzle end of rsvx_branch in model space
local aimAnim = { 'weapons@misc@fire_ext', 'aim_low_loop' }
local holdAnim = { 'anim@heists@box_carry@', 'idle' } -- both hands forward at chest height

-- Spray offset from the ped, taken from the branch tip when the branch prop exists.
local function nozzleOffset(ped, prop)
    if not prop or prop == 0 or not DoesEntityExist(prop) then return pedOffset end
    local tip = GetOffsetFromEntityInWorldCoords(prop, branchTip.x, branchTip.y, branchTip.z)
    return GetOffsetFromEntityGivenWorldCoords(ped, tip.x, tip.y, tip.z)
end

local function stashId(plate) return 'rsvx_appl_' .. plate:gsub('%s', '') end

local function ptfxFor(agent, mode)
    if agent == 'water' then return mode == 'jet' and Config.Ptfx.water or Config.Ptfx.spray end
    return Config.Ptfx[agent] or Config.Ptfx.spray
end

local function fxRot(pitch, rel)
    local b = Config.Ptfx.jetRotation
    return vec3(pitch + b.x, b.y, (rel or 0.0) + b.z)
end

local function startFx(entity, info, off, rot)
    local def = ptfxFor(info.agent, info.mode)
    lib.requestNamedPtfxAsset(def[1])
    UseParticleFxAsset(def[1])
    return StartParticleFxLoopedOnEntity(def[2], entity, off.x, off.y, off.z, rot.x, rot.y, rot.z, info.kind == 'ext' and 0.6 or 1.0, false, false, false)
end

local function stopLocalFx()
    if localFx then StopParticleFxLooped(localFx, false) end
    localFx, localFxKey = nil, nil
end

local function cleanupLocal()
    SetPlayerForcedAim(cache.playerId, false)
    local s = FR.spray
    FR.spray = nil
    stopLocalFx()
    lib.hideTextUI()
    if s and s.prop and DoesEntityExist(s.prop) then
        DetachEntity(s.prop, true, false)
        DeleteEntity(s.prop)
    end
    ClearPedSecondaryTask(cache.ped)
end

function FR.StopSpray()
    lib.callback.await('rsvx_fire:hose:stow', false)
    cleanupLocal()
end

RegisterNetEvent('rsvx_fire:client:sprayStopped', function()
    if FR.spray then cleanupLocal() end
end)

local function statusText(st)
    local s = FR.spray
    if not s or not st then return end
    local lines
    if s.kind == 'ext' then
        lines = ('**Extinguisher** (%s)  \nCharge: %d%%  \n[RMB] aim + [LMB] discharge  [X] put away'):format(s.agent:upper(), st.charge or 0)
    else
        local head = s.kind == 'monitor' and 'Monitor' or s.label
        local tank = st.waterMax > 0 and ('%d / %d L'):format(st.water, st.waterMax) or (st.feed and 'Hydrant feed' or 'No supply')
        local len = s.kind == 'hose' and ('  \nHose: %d / %d m'):format(st.distance, st.length) or ''
        lines = ('**%s** - %s - %s  \nPressure: %.1f bar  \nTank: %s  \nFoam: %d L%s  \n[RMB] aim + [LMB] flow  [%s] nozzle  [%s] foam  [X] stow'):format(
            head, Config.Nozzle[st.mode] and Config.Nozzle[st.mode].label or st.mode, st.agent:upper(), st.pressure, tank, st.foam, len, Config.Keys.nozzle, Config.Keys.foam)
    end
    lib.showTextUI(lines, { position = 'right-center' })
end

local forcedAim = false
local heldPitch = nil

-- Re-attach the branch to the body at chest height, pointing along the given pitch.
local extPose
local function holdExt(ped, prop, pose, force)
    if not prop or not DoesEntityExist(prop) or (pose == extPose and not force) then return end
    extPose = pose
    local o = Config.Props.extHeld[pose]
    AttachEntityToEntity(prop, ped, o.bone and GetPedBoneIndex(ped, o.bone) or 0, o.pos.x, o.pos.y, o.pos.z, o.rot.x, o.rot.y, o.rot.z, true, true, false, true, 1, true)
end

local function holdBranch(ped, prop, pitch)
    if not prop or not DoesEntityExist(prop) then return end
    local h = Config.Props.branchHeld
    pitch = Utils.clamp(pitch, h.minPitch, h.maxPitch)
    if heldPitch and math.abs(pitch - heldPitch) < 3.0 then return end
    heldPitch = pitch
    AttachEntityToEntity(prop, ped, 0, h.pos.x, h.pos.y, h.pos.z, pitch, 0.0, 0.0, true, true, false, true, 1, true)
end

local function sprayLoop()
    CreateThread(function()
        local lastSend, lastFx, lastStatus, lastWarn = 0, 0, 0, 0
        local lastPitch, lastRel
        while FR.spray do
            local s, ped = FR.spray, cache.ped
            for _, c in ipairs({ 24, 25, 140, 141, 142, 257, 263 }) do DisableControlAction(0, c, true) end
            if IsDisabledControlJustPressed(0, 73) then
                FR.StopSpray()
                break
            end
            local free = not IsPedInAnyVehicle(ped, false) and not IsPedRagdoll(ped)
            local aiming = s.kind ~= 'monitor' and free and IsDisabledControlPressed(0, 25)
            local cam0 = GetGameplayCamRot(2).z
            local facing = s.kind == 'monitor' or math.abs((cam0 - GetEntityHeading(ped) + 540.0) % 360.0 - 180.0) < 30.0
            local pressing = free and IsDisabledControlPressed(0, 24) and (s.kind == 'monitor' or (aiming and facing))
            -- Forced aim makes the ped strafe facing the camera, so you can move side to side while flowing.
            if aiming ~= forcedAim then forcedAim = aiming SetPlayerForcedAim(cache.playerId, aiming) end
            if aiming then
                DisableAimCamThisUpdate() -- keep the normal follow camera, no over-the-shoulder snap
                ShowHudComponentThisFrame(14)
                DisablePlayerFiring(cache.playerId, true)
            end
            local cam = GetGameplayCamRot(2)
            local pitch = Utils.clamp(cam.x, -60.0, 60.0)
            local origin, entity, off, rel
            if s.kind == 'monitor' then
                if not DoesEntityExist(s.veh) or #(GetEntityCoords(ped) - GetEntityCoords(s.veh)) > 8.0 then
                    FR.StopSpray()
                    break
                end
                rel = cam.z - GetEntityHeading(s.veh)
                origin = GetOffsetFromEntityInWorldCoords(s.veh, s.off.x, s.off.y, s.off.z)
                entity, off = s.veh, s.off
            else
                if aiming then
                    -- turn towards the camera at up to ~360 degrees a second instead of snapping
                    local hdg = GetEntityHeading(ped)
                    local diff = (cam.z - hdg + 540.0) % 360.0 - 180.0
                    local step = 360.0 * GetFrameTime()
                    if math.abs(diff) > 1.0 then SetEntityHeading(ped, hdg + Utils.clamp(diff, -step, step)) end
                end
                if s.kind == 'hose' then
                    if not IsEntityPlayingAnim(ped, holdAnim[1], holdAnim[2], 3) then
                        lib.requestAnimDict(holdAnim[1])
                        TaskPlayAnim(ped, holdAnim[1], holdAnim[2], 8.0, -8.0, -1, 49, 0, false, false, false)
                    end
                    holdBranch(ped, s.prop, aiming and pitch or Config.Props.branchHeld.idlePitch)
                else
                    holdExt(ped, s.prop, aiming and 'aim' or 'carry')
                    if aiming and not IsEntityPlayingAnim(ped, aimAnim[1], aimAnim[2], 3) then
                        lib.requestAnimDict(aimAnim[1])
                        TaskPlayAnim(ped, aimAnim[1], aimAnim[2], 8.0, -8.0, -1, 49, 0, false, false, false)
                    elseif not aiming and IsEntityPlayingAnim(ped, aimAnim[1], aimAnim[2], 3) then
                        StopAnimTask(ped, aimAnim[1], aimAnim[2], 2.0)
                    end
                end
                off = nozzleOffset(ped, s.kind == 'hose' and s.prop or nil)
                origin = GetOffsetFromEntityInWorldCoords(ped, off.x, off.y, off.z)
                entity = ped
                if s.kind == 'hose' then
                    if not DoesEntityExist(s.veh) then FR.StopSpray() break end
                    local d = #(GetEntityCoords(ped) - GetOffsetFromEntityInWorldCoords(s.veh, s.off.x, s.off.y, s.off.z))
                    if d > s.length + 12.0 then
                        FR.Notify('The hose has pulled free of the appliance.', 'error')
                        FR.StopSpray()
                        break
                    elseif d > s.length and GetGameTimer() - lastWarn > 3000 then
                        lastWarn = GetGameTimer()
                        FR.Notify(L('hose_too_far'), 'warning')
                    end
                end
            end

            if pressing then
                local key = s.agent .. s.mode
                local rot = fxRot(pitch, rel)
                if localFxKey ~= key then
                    stopLocalFx()
                    localFx, localFxKey = startFx(entity, s, off, rot), key
                    lastPitch = nil
                else
                    SetParticleFxLoopedOffsets(localFx, off.x, off.y, off.z, rot.x, rot.y, rot.z)
                end
                if (not lastPitch or math.abs(pitch - lastPitch) > 4 or (rel and math.abs(rel - (lastRel or rel)) > 4)) and GetGameTimer() - lastFx > 200 then
                    TriggerServerEvent('rsvx_fire:server:sprayFx', true, pitch, rel)
                    lastFx, lastPitch, lastRel = GetGameTimer(), pitch, rel
                end
                if GetGameTimer() - lastSend >= 300 then
                    lastSend = GetGameTimer()
                    local range = (s.kind == 'hose') and Config.Nozzle[s.mode].range or s.range
                    TriggerServerEvent('rsvx_fire:server:spray', FR.Raycast(origin, FR.RotToDir(vec3(pitch, 0.0, cam.z)), range, ped))
                end
            elseif localFx then
                stopLocalFx()
                lastPitch = nil
                TriggerServerEvent('rsvx_fire:server:sprayFx', false)
            end

            if GetGameTimer() - lastStatus > 1500 then
                lastStatus = GetGameTimer()
                CreateThread(function() statusText(lib.callback.await('rsvx_fire:spray:status', false)) end)
            end
            Wait(0)
        end
        if forcedAim then forcedAim = false SetPlayerForcedAim(cache.playerId, false) end
        heldPitch, extPose = nil, nil
        stopLocalFx()
    end)
end

local function attachProp(model, bone, pos, rot, networked)
    if not model then return nil end
    local hash = joaat(model)
    lib.requestModel(hash)
    local c = GetEntityCoords(cache.ped)
    local prop = CreateObject(hash, c.x, c.y, c.z, networked, true, false)
    AttachEntityToEntity(prop, cache.ped, GetPedBoneIndex(cache.ped, bone), pos.x, pos.y, pos.z, rot.x, rot.y, rot.z, true, true, false, true, 1, true)
    SetModelAsNoLongerNeeded(hash)
    return prop
end

function FR.TakeHose(veh, hoseType)
    if FR.spray then return FR.Notify('Stow your current equipment first.', 'error') end
    local prop = FR.AttachProp('branch')
    if not prop then return FR.Notify('Branch model missing - check Config.Props.branch.', 'error') end
    local timeout = GetGameTimer() + 2000
    while not NetworkGetEntityIsNetworked(prop) and GetGameTimer() < timeout do Wait(10) end
    if Config.Debug then print(('[rsvx_fire] branch prop %s networked=%s net=%s veh net=%s'):format(prop, NetworkGetEntityIsNetworked(prop), ObjToNet(prop), VehToNet(veh))) end
    local ok, info = lib.callback.await('rsvx_fire:hose:take', false, VehToNet(veh), hoseType, ObjToNet(prop))
    if not ok then
        DeleteEntity(prop)
        if info then FR.Notify(info, 'error') end
        return
    end
    FR.spray = { kind = 'hose', veh = veh, prop = prop, mode = 'jet', agent = 'water', length = info.length, foam = info.foam, label = info.label, off = vec3(info.off.x, info.off.y, info.off.z) }
    FR.Notify(L('hose_taken', info.label, info.plate), 'success')
    sprayLoop()
end

function FR.UseMonitor(veh)
    if FR.spray then return FR.Notify('Stow your current equipment first.', 'error') end
    local ok, info = lib.callback.await('rsvx_fire:monitor:take', false, VehToNet(veh))
    if not ok then return info and FR.Notify(info, 'error') end
    FR.spray = { kind = 'monitor', veh = veh, off = vec3(info.off.x, info.off.y, info.off.z), range = info.range, agent = 'water', mode = 'jet' }
    FR.Notify('Monitor controls - aim with the camera.', 'success')
    sprayLoop()
end

function FR.ToggleExtinguisher(slot)
    if FR.spray and FR.spray.kind ~= 'ext' then return FR.Notify('Stow your current equipment first.', 'error') end
    local ok, info = lib.callback.await('rsvx_fire:ext:equip', false, slot)
    if not ok then return info and FR.Notify(info, 'error') end
    if not info then return cleanupLocal() end
    local prop = attachProp(info.prop, 0, vec3(0.0, 0.0, 0.0), vec3(0.0, 0.0, 0.0), true)
    holdExt(cache.ped, prop, 'carry', true)
    FR.spray = { kind = 'ext', prop = prop, agent = info.agent, mode = 'jet', range = info.range }
    sprayLoop()
end

-- Debug: /fireextpos carry|aim x y z [rx ry rz] to line the extinguisher up in game, then copy the values into Config.Props.extHeld.
if Config.Debug then
    RegisterCommand('fireextpos', function(_, a)
        local o = Config.Props.extHeld[a[1]]
        local s = FR.spray
        if not o or not s or s.kind ~= 'ext' or #a < 4 then return print('usage: /fireextpos carry|aim x y z [rx ry rz] while holding an extinguisher') end
        o.pos = vec3(tonumber(a[2]) or 0.0, tonumber(a[3]) or 0.0, tonumber(a[4]) or 0.0)
        if a[5] then o.rot = vec3(tonumber(a[5]) or 0.0, tonumber(a[6]) or 0.0, tonumber(a[7]) or 0.0) end
        holdExt(cache.ped, s.prop, a[1], true)
        print(('%s = { pos = vec3(%.2f, %.2f, %.2f), rot = vec3(%.1f, %.1f, %.1f) },'):format(a[1], o.pos.x, o.pos.y, o.pos.z, o.rot.x, o.rot.y, o.rot.z))
    end, false)
end

lib.addKeybind({
    name = 'rsvx_fire_nozzle',
    description = 'Fire & Rescue: change nozzle pattern',
    defaultKey = Config.Keys.nozzle,
    onPressed = function()
        local s = FR.spray
        if not s or s.kind ~= 'hose' then return end
        local order = Config.Nozzle.order
        local idx = 1
        for i, m in ipairs(order) do if m == s.mode then idx = i end end
        local nextMode = order[idx % #order + 1]
        if lib.callback.await('rsvx_fire:nozzle', false, nextMode) then
            s.mode = nextMode
            FR.Notify('Nozzle: ' .. Config.Nozzle[nextMode].label)
        end
    end,
})

lib.addKeybind({
    name = 'rsvx_fire_foam',
    description = 'Fire & Rescue: toggle foam induction',
    defaultKey = Config.Keys.foam,
    onPressed = function()
        local s = FR.spray
        if not s or s.kind == 'ext' then return end
        local on = s.agent ~= 'foam'
        local ok, err = lib.callback.await('rsvx_fire:foam', false, on)
        if ok then
            s.agent = on and 'foam' or 'water'
            FR.Notify(on and 'Foam induction on' or 'Water only')
        elseif err then
            FR.Notify(err, 'error')
        end
    end,
})

RegisterNetEvent('rsvx_fire:client:sprayFx', function(src, data)
    if src == cache.serverId then return end
    local r = remoteFx[src]
    if not data then
        if r then StopParticleFxLooped(r.h, false) remoteFx[src] = nil end
        return
    end
    local player = GetPlayerFromServerId(src)
    if player == -1 then return end
    local ped = GetPlayerPed(player)
    if not DoesEntityExist(ped) or #(GetEntityCoords(ped) - GetEntityCoords(cache.ped)) > 150.0 then return end
    local h = hoseData[src]
    local entity, off, rot = ped, nozzleOffset(ped, data.kind == 'hose' and h and FR.NetEntity(h.prop) or nil), fxRot(data.pitch)
    if data.kind == 'monitor' then
        entity = FR.NetEntity(data.veh)
        if entity == 0 then return end
        off, rot = vec3(data.off.x, data.off.y, data.off.z), fxRot(data.pitch, data.rel)
    end
    local key = data.kind .. data.agent .. data.mode
    if r and r.key == key then
        SetParticleFxLoopedOffsets(r.h, off.x, off.y, off.z, rot.x, rot.y, rot.z)
        return
    end
    if r then StopParticleFxLooped(r.h, false) end
    remoteFx[src] = { h = startFx(entity, data, off, rot), key = key }
end)

RegisterNetEvent('rsvx_fire:client:decal', function(hit, agent, mode)
    local D = Config.Decals
    local p = vec3(hit.x, hit.y, hit.z)
    if #(GetEntityCoords(cache.ped) - p) > 150.0 then return end
    local size = (D.size[mode] or D.size.default) * (0.8 + math.random() * 0.4)
    local a = math.random() * math.pi * 2
    AddDecal(D.agents[agent], p.x, p.y, p.z + 0.05, 0.0, 0.0, -1.0, math.cos(a), math.sin(a), 0.0, size, size, 1.0, 1.0, 1.0, 1.0, D.seconds + 0.0, false, false, false)
end)

-- Hose and hydrant feed ropes for every client in range.
RegisterNetEvent('rsvx_fire:client:hoses', function(hoses, feeds, transfers)
    hoseData, feedData, transferData = hoses or {}, feeds or {}, transfers or {}
    if Config.Debug then
        local n = 0
        for src, h in pairs(hoseData) do n = n + 1 print(('[rsvx_fire] hose data: player %s veh net %s prop net %s type %s'):format(src, h.veh, h.prop, h.type)) end
        print(('[rsvx_fire] hose sync received: %d hoses'):format(n))
    end
end)

-- Hoses are drawn as a chain of 0.5 m rsvx_hose_seg props lying on the ground. A firefighter's line follows
-- the route they actually walked from the outlet; hydrant and transfer lines lie straight between their ends.
local SEG = 0.5
local MAX_SEGS = 260
local segModel = joaat('rsvx_hose_seg')
local branchTail = vec3(0.0, -0.115, 0.045) -- hose coupling end of rsvx_branch
local hoseLines, feedLines, transferLines = {}, {}, {}

local function ground(p)
    local ok, z = GetGroundZFor_3dCoord(p.x, p.y, p.z + 1.0, false)
    return vec3(p.x, p.y, (ok and z or p.z - 0.95) + 0.036)
end

local function clearLine(t, k)
    local l = t[k]
    if not l then return end
    for _, o in ipairs(l.segs) do if DoesEntityExist(o) then DeleteEntity(o) end end
    t[k] = nil
end

local function layout(l, pts)
    local n = 0
    for i = 1, #pts - 1 do
        local a, b = pts[i], pts[i + 1]
        local d = b - a
        local len = #d
        if len > 0.02 then
            local count = math.ceil(len / SEG)
            local heading = GetHeadingFromVector_2d(d.x, d.y)
            local pitch = math.deg(math.atan(d.z, math.sqrt(d.x * d.x + d.y * d.y)))
            for k = 1, count do
                n = n + 1
                if n > MAX_SEGS then break end
                local c = a + d * ((k - 0.5) / count)
                local o = l.segs[n]
                if not o or not DoesEntityExist(o) then
                    o = CreateObjectNoOffset(segModel, c.x, c.y, c.z, false, false, false)
                    SetEntityCollision(o, false, false)
                    FreezeEntityPosition(o, true)
                    l.segs[n] = o
                end
                SetEntityCoordsNoOffset(o, c.x, c.y, c.z, false, false, false)
                SetEntityRotation(o, pitch, 0.0, heading, 2, false)
            end
        end
    end
    for i = #l.segs, n + 1, -1 do
        if DoesEntityExist(l.segs[i]) then DeleteEntity(l.segs[i]) end
        l.segs[i] = nil
    end
end

local function flat(v)
    local l = math.sqrt(v.x * v.x + v.y * v.y)
    return l > 0.01 and vec3(v.x / l, v.y / l, 0.0) or vec3(0.0, 0.0, 0.0)
end

-- Where a line joins an appliance: dropped to the bottom of the bodywork, then out onto the ground.
local function vehEnd(veh, off)
    local p = GetOffsetFromEntityInWorldCoords(veh, off.x, off.y, off.z)
    local g = ground(p)
    local at = vec3(p.x, p.y, math.min(p.z, g.z + 0.35))
    return at, ground(at + flat(p - GetEntityCoords(veh)) * 0.35)
end

local hydrantHashes
local function hydrantEnd(f, veh)
    local h = vec3(f.x, f.y, f.z)
    if f.standpipe then
        local top = h + vec3(0.0, 0.0, 0.8)
        return top, ground(top + flat(GetEntityCoords(veh) - h) * 0.4)
    end
    if not hydrantHashes then
        hydrantHashes = {}
        for _, m in ipairs(Config.Water.hydrantModels) do hydrantHashes[#hydrantHashes + 1] = joaat(m) end
    end
    local o = Config.Water.hydrantOutlet
    local vpos = GetEntityCoords(veh)
    for _, hash in ipairs(hydrantHashes) do
        local e = GetClosestObjectOfType(h.x, h.y, h.z, 1.5, hash, false, false, false)
        if e ~= 0 then
            local a = GetOffsetFromEntityInWorldCoords(e, o.x, o.y, o.z)
            local b = GetOffsetFromEntityInWorldCoords(e, -o.x, o.y, o.z)
            local outlet = #(a - vpos) <= #(b - vpos) and a or b
            return outlet, ground(outlet + flat(outlet - GetEntityCoords(e)) * 0.35)
        end
    end
    local outlet = h + flat(vpos - h) * 0.22 + vec3(0.0, 0.0, 0.45)
    return outlet, ground(outlet + flat(vpos - h) * 0.35)
end

-- Line from one raised end, along the ground, to the other.
local function run(aAt, aOut, bOut, bAt)
    local pts = { aAt }
    local d = bOut - aOut
    local steps = math.max(1, math.floor(#d / 2.0))
    for k = 0, steps do pts[#pts + 1] = ground(aOut + d * (k / steps)) end
    pts[#pts + 1] = bAt
    return pts
end

CreateThread(function()
    if not IsModelInCdimage(segModel) then
        print('^1[rsvx_fire] rsvx_hose_seg is not streamed - hoses will not be drawn. Check stream/ and the data_file line in fxmanifest.lua.^0')
        return
    end
    lib.requestModel(segModel)
    local lastStatic = 0
    while true do
        local pos = GetEntityCoords(cache.ped)
        local busy = false

        for src, h in pairs(hoseData) do
            local veh, prop = FR.NetEntity(h.veh), FR.NetEntity(h.prop)
            local player = GetPlayerFromServerId(src)
            local ped = player ~= -1 and GetPlayerPed(player) or 0
            if veh ~= 0 and prop ~= 0 and ped ~= 0 and #(GetEntityCoords(veh) - pos) < 150.0 then
                busy = true
                local l = hoseLines[src]
                local outlet, out = vehEnd(veh, h.off)
                if not l then
                    l = { segs = {}, path = { out } }
                    hoseLines[src] = l
                end
                local feet = ground(GetEntityCoords(ped))
                -- walking back over the line gathers it up again
                for k = math.max(1, #l.path - 60), #l.path - 1 do
                    if #(feet - l.path[k]) < 0.7 then
                        for r = #l.path, k + 1, -1 do l.path[r] = nil end
                        break
                    end
                end
                if #(feet - l.path[#l.path]) > 0.8 then l.path[#l.path + 1] = feet end
                local pts = { outlet }
                for _, p in ipairs(l.path) do pts[#pts + 1] = p end
                pts[#pts + 1] = GetOffsetFromEntityInWorldCoords(prop, branchTail.x, branchTail.y, branchTail.z)
                layout(l, pts)
            elseif hoseLines[src] then
                clearLine(hoseLines, src)
            end
        end
        for src in pairs(hoseLines) do if not hoseData[src] then clearLine(hoseLines, src) end end

        if GetGameTimer() - lastStatic > 1000 then
            lastStatic = GetGameTimer()
            for plate, f in pairs(feedData) do
                local veh = FR.NetEntity(f.veh)
                if veh ~= 0 and #(vec3(f.x, f.y, f.z) - pos) < 150.0 then
                    feedLines[plate] = feedLines[plate] or { segs = {} }
                    local hAt, hOut = hydrantEnd(f, veh)
                    local vAt, vOut = vehEnd(veh, f.off)
                    layout(feedLines[plate], run(hAt, hOut, vOut, vAt))
                else
                    clearLine(feedLines, plate)
                end
            end
            for plate in pairs(feedLines) do if not feedData[plate] then clearLine(feedLines, plate) end end

            for plate, t in pairs(transferData) do
                local a, b = FR.NetEntity(t.from), FR.NetEntity(t.to)
                if a ~= 0 and b ~= 0 and #(GetEntityCoords(a) - pos) < 150.0 then
                    transferLines[plate] = transferLines[plate] or { segs = {} }
                    local aAt, aOut = vehEnd(a, t.offA)
                    local bAt, bOut = vehEnd(b, t.offB)
                    layout(transferLines[plate], run(aAt, aOut, bOut, bAt))
                else
                    clearLine(transferLines, plate)
                end
            end
            for plate in pairs(transferLines) do if not transferData[plate] then clearLine(transferLines, plate) end end
        end
        Wait(busy and 100 or 500)
    end
end)

-- Appliance and hydrant targets ------------------------------------------------

local function applianceAt(veh)
    local st = Entity(veh).state.rsvxAppliance
    return st and Config.Appliances[st.key], st
end

local function pointOf(veh, kind)
    local a = applianceAt(veh)
    local hp = a and (GlobalState.rsvxFireHosePoints or {})[a.model:lower()]
    return hp and hp[kind]
end

local function closeTo(veh, off, coords)
    local p = GetOffsetFromEntityInWorldCoords(veh, off.x, off.y, off.z)
    return #(p - coords) < 1.4 or #(p - GetEntityCoords(cache.ped)) < 1.8
end

local function usable(veh)
    return FR.onDuty and Entity(veh).state.rsvxAppliance ~= nil and not IsPedInAnyVehicle(cache.ped, false)
end

-- Target only near the configured point; without one, anywhere on the vehicle when fallback is set.
local function at(kind, fallback, extra)
    return function(veh, _, coords)
        if not usable(veh) or (extra and not extra(veh)) then return false end
        if kind == 'outlet' then
            local hp = pointOf(veh, 'outlets')
            if not hp or #hp == 0 then return fallback end
            for _, o in ipairs(hp) do if closeTo(veh, o, coords) then return true end end
            return false
        end
        local off = pointOf(veh, kind)
        if not off then return fallback end
        return closeTo(veh, off, coords)
    end
end

local function nearestAppliance(pos, maxDist, needFeed, except)
    local best, bd
    for _, v in ipairs(GetGamePool('CVehicle')) do
        local st = Entity(v).state.rsvxAppliance
        if st and v ~= except then
            local d = #(GetEntityCoords(v) - pos)
            if d < maxDist and (not bd or d < bd) and (not needFeed or feedData[st.plate]) then best, bd = v, d end
        end
    end
    return best
end

-- Nearest hydrant prop or placed hydrant point within reach of a position.
local function nearestHydrant(pos, maxDist)
    local best, bd
    for _, m in ipairs(Config.Water.hydrantModels) do
        local obj = GetClosestObjectOfType(pos.x, pos.y, pos.z, maxDist, type(m) == 'number' and m or joaat(m), false, false, false)
        if obj ~= 0 then
            local c = GetEntityCoords(obj)
            local d = #(c - pos)
            if not bd or d < bd then best, bd = c, d end
        end
    end
    for _, c in ipairs(Config.HydrantPoints) do
        local d = #(c - pos)
        if d <= maxDist and (not bd or d < bd) then best, bd = c, d end
    end
    return best, bd
end

local function connectHydrant(veh, hc)
    if not hc then return FR.Notify('No hydrant within reach.', 'error') end
    if #(GetEntityCoords(cache.ped) - hc) > 3.0 then
        SetNewWaypoint(hc.x, hc.y)
        return FR.Notify(('Nearest hydrant is %dm away - go to it and connect from there.'):format(math.floor(#(GetEntityCoords(cache.ped) - hc))), 'inform')
    end
    if not FR.Progress('Shipping standpipe and connecting', 6, { 'mini@repair', 'fixing_a_ped' }) then return end
    local ok, err = lib.callback.await('rsvx_fire:appliance:hydrant', false, VehToNet(veh), hc)
    FR.Notify(ok and 'Hydrant feed established.' or err or 'Unable to connect', ok and 'success' or 'error')
end

local function transfer(veh)
    local target = nearestAppliance(GetEntityCoords(veh), Config.Water.transferLength, false, veh)
    if not target then return FR.Notify('No appliance within reach of the transfer line.', 'error') end
    if not FR.Progress('Running out the transfer line', 5, { 'mini@repair', 'fixing_a_ped' }) then return end
    local ok, info = lib.callback.await('rsvx_fire:appliance:transfer', false, VehToNet(veh), VehToNet(target))
    FR.Notify(ok and ('Transferring water to %s.'):format(info) or info or 'Unable', ok and 'success' or 'error')
end

-- Pump control panel (NUI) --------------------------------------------------------

local panel = nil

local function panelPush()
    if not panel then return end
    local info = lib.callback.await('rsvx_fire:appliance:info', false, VehToNet(panel))
    if not info then return FR.ClosePanel() end
    info.hydrant = nearestHydrant(GetEntityCoords(panel), Config.Water.hydrantFeedLength) ~= nil
    info.spraying = FR.spray ~= nil and FR.spray.kind ~= 'ext'
    FR.Nui({ type = 'pump', show = true, info = info })
end

function FR.ClosePanel()
    panel = nil
    SetNuiFocus(false, false)
    FR.Nui({ type = 'pump', show = false })
end

function FR.AppliancePanel(veh)
    if panel then return end
    panel = veh
    SetNuiFocus(true, true)
    panelPush()
    CreateThread(function()
        while panel do
            Wait(1000)
            if not DoesEntityExist(panel) or #(GetEntityCoords(panel) - GetEntityCoords(cache.ped)) > 8.0 or not FR.onDuty then return FR.ClosePanel() end
            panelPush()
        end
    end)
end

RegisterNUICallback('pump', function(b, cb)
    local veh = panel
    if not veh then return cb(false) end
    local net, act = VehToNet(veh), b.act
    local ok, err = true, nil
    if act == 'close' then FR.ClosePanel()
    elseif act == 'pump' then ok, err = lib.callback.await('rsvx_fire:appliance:pump', false, net, b.value == true)
    elseif act == 'pressure' or act == 'tankFill' or act == 'foamRatio' then ok, err = lib.callback.await('rsvx_fire:appliance:set', false, net, act, b.value)
    elseif act == 'hose' or act == 'monitor' or act == 'stow' or act == 'hydrant' or act == 'transfer' then
        FR.ClosePanel()
        if act == 'hose' then FR.TakeHose(veh, b.value)
        elseif act == 'monitor' then FR.UseMonitor(veh)
        elseif act == 'stow' then FR.StopSpray()
        elseif act == 'hydrant' then connectHydrant(veh, (nearestHydrant(GetEntityCoords(cache.ped), Config.Water.hydrantFeedLength)))
        elseif act == 'transfer' then transfer(veh) end
    elseif act == 'hydrantOff' then ok = lib.callback.await('rsvx_fire:appliance:hydrant', false, net, nil)
    elseif act == 'transferOff' then ok = lib.callback.await('rsvx_fire:appliance:transfer', false, net, nil)
    elseif act == 'lockers' then
        FR.ClosePanel()
        exports.ox_inventory:openInventory('stash', stashId(Entity(veh).state.rsvxAppliance.plate))
    end
    if err then FR.Notify(err, 'error') end
    if panel then panelPush() end
    cb(ok ~= false)
end)

CreateThread(function()
    local function hasPump(veh) local a = applianceAt(veh) return a and a.pumpPressure > 0 end
    local function hasReel(veh) local a = applianceAt(veh) return a and a.reels end
    local function hasWater(veh) local a = applianceAt(veh) return a and a.water > 0 end
    local function canTransfer(veh) local a = applianceAt(veh) return a and (a.category == 'tanker' or a.category == 'tender') end

    exports.ox_target:addGlobalVehicle({
        {
            name = 'rsvx_fire_panel', icon = 'fa-solid fa-gauge-high', label = 'Pump control panel', distance = 4.0,
            canInteract = at('panel', true), onSelect = function(data) FR.AppliancePanel(data.entity) end,
        },
        {
            name = 'rsvx_fire_lockers', icon = 'fa-solid fa-toolbox', label = 'Appliance equipment lockers', distance = 4.0,
            canInteract = at('locker', true),
            onSelect = function(data) exports.ox_inventory:openInventory('stash', stashId(Entity(data.entity).state.rsvxAppliance.plate)) end,
        },
        {
            name = 'rsvx_fire_out_main', icon = 'fa-solid fa-grip-lines', label = 'Run out 45mm main line', distance = 3.0,
            canInteract = at('outlet', false, function(v) return hasPump(v) and not FR.spray end), onSelect = function(data) FR.TakeHose(data.entity, 'main') end,
        },
        {
            name = 'rsvx_fire_out_hp', icon = 'fa-solid fa-grip-lines-vertical', label = 'Run out 70mm high-pressure line', distance = 3.0,
            canInteract = at('outlet', false, function(v) return hasPump(v) and not FR.spray end), onSelect = function(data) FR.TakeHose(data.entity, 'hp') end,
        },
        {
            name = 'rsvx_fire_reel', icon = 'fa-solid fa-circle-dot', label = 'Run out hose reel', distance = 3.0,
            canInteract = at('reel', false, function(v) return hasReel(v) and not FR.spray end), onSelect = function(data) FR.TakeHose(data.entity, 'reel') end,
        },
        {
            name = 'rsvx_fire_stow', icon = 'fa-solid fa-rotate-left', label = 'Make up and stow hose', distance = 3.0,
            canInteract = function(veh) return usable(veh) and FR.spray and FR.spray.kind ~= 'ext' and FR.spray.veh == veh end, onSelect = function() FR.StopSpray() end,
        },
        {
            name = 'rsvx_fire_inlet', icon = 'fa-solid fa-faucet-drip', label = 'Connect to nearest hydrant', distance = 3.0,
            canInteract = at('inlet', false, function(v) return hasWater(v) and not feedData[Entity(v).state.rsvxAppliance.plate] end),
            onSelect = function(data) connectHydrant(data.entity, (nearestHydrant(GetEntityCoords(cache.ped), Config.Water.hydrantFeedLength))) end,
        },
        {
            name = 'rsvx_fire_inlet_off', icon = 'fa-solid fa-ban', label = 'Disconnect hydrant feed', distance = 3.0,
            canInteract = at('inlet', false, function(v) return feedData[Entity(v).state.rsvxAppliance.plate] ~= nil end),
            onSelect = function(data) lib.callback.await('rsvx_fire:appliance:hydrant', false, VehToNet(data.entity), nil) FR.Notify('Hydrant feed disconnected.') end,
        },
        {
            name = 'rsvx_fire_transfer', icon = 'fa-solid fa-right-left', label = 'Transfer water to nearest appliance', distance = 3.0,
            canInteract = at('transfer', true, function(v) return canTransfer(v) and not transferData[Entity(v).state.rsvxAppliance.plate] end),
            onSelect = function(data) transfer(data.entity) end,
        },
        {
            name = 'rsvx_fire_transfer_off', icon = 'fa-solid fa-ban', label = 'Stop water transfer', distance = 3.0,
            canInteract = at('transfer', true, function(v) return transferData[Entity(v).state.rsvxAppliance.plate] ~= nil end),
            onSelect = function(data) lib.callback.await('rsvx_fire:appliance:transfer', false, VehToNet(data.entity), nil) FR.Notify('Water transfer stopped.') end,
        },
    })
end)

-- Hydrants: every hydrant model plus placed hydrant points (rebuilt when /fireadmin changes them).
local hydrantModels, hydrantZones = nil, {}

local function hydrantOptions()
    return {
        {
            name = 'rsvx_fire_hydrant', icon = 'fa-solid fa-faucet-drip', label = 'Connect hydrant to appliance', distance = 2.5,
            canInteract = function() return FR.onDuty end,
            onSelect = function(data)
                local hc = data.entity and data.entity ~= 0 and GetEntityCoords(data.entity) or data.coords
                local veh = nearestAppliance(hc, Config.Water.hydrantFeedLength)
                if not veh then return FR.Notify('No appliance within reach of this hydrant.', 'error') end
                connectHydrant(veh, hc)
            end,
        },
        {
            name = 'rsvx_fire_hydrant_off', icon = 'fa-solid fa-ban', label = 'Disconnect hydrant feed', distance = 2.5,
            canInteract = function() return FR.onDuty and next(feedData) ~= nil end,
            onSelect = function(data)
                local hc = data.entity and data.entity ~= 0 and GetEntityCoords(data.entity) or data.coords
                local veh = nearestAppliance(hc, Config.Water.hydrantFeedLength + 10.0, true)
                if not veh then return end
                lib.callback.await('rsvx_fire:appliance:hydrant', false, VehToNet(veh), nil)
                FR.Notify('Hydrant feed disconnected.')
            end,
        },
    }
end

function FR.BuildHydrants()
    if hydrantModels then exports.ox_target:removeModel(hydrantModels, { 'rsvx_fire_hydrant', 'rsvx_fire_hydrant_off' }) end
    for _, z in ipairs(hydrantZones) do exports.ox_target:removeZone(z) end
    hydrantModels, hydrantZones = Config.Water.hydrantModels, {}
    exports.ox_target:addModel(hydrantModels, hydrantOptions())
    for _, c in ipairs(Config.HydrantPoints) do
        hydrantZones[#hydrantZones + 1] = exports.ox_target:addSphereZone({ coords = c, radius = 0.8, options = hydrantOptions() })
    end
end

CreateThread(FR.BuildHydrants)

AddEventHandler('rsvx_fire:client:offDuty', function()
    if FR.spray then cleanupLocal() end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    cleanupLocal()
    for k in pairs(hoseLines) do clearLine(hoseLines, k) end
    for k in pairs(feedLines) do clearLine(feedLines, k) end
    for k in pairs(transferLines) do clearLine(transferLines, k) end
    if panel then FR.ClosePanel() end
    for _, r in pairs(remoteFx) do StopParticleFxLooped(r.h, false) end
end)
