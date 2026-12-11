local KV = Bridge.Core()   -- kv-core or QBCore (blocks until the framework has started, see bridge/shared.lua)

local I = Config.Interior

-- collection points: start from the config, then the server sends the real (edited) list
local areaList = {}
for i, a in ipairs(I.areas) do areaList[i] = { id = i, x = a.x, y = a.y, z = a.z } end
local function areaById(id)
    for _, a in ipairs(areaList) do
        if a.id == id then return a end
    end
end
local inside = nil          -- index of the center we are in (nil = outside)
local stage = 'idle'        -- idle | assigned | collecting | carrying
local areaIdx = nil
local info = nil            -- rep info of the current center (from the server)
local box = nil
local busy = false
local delivered = 0         -- boxes handed in during this visit (for the every-N-boxes rep popup)

local CARRY = { dict = 'anim@heists@box_carry@', clip = 'idle' }

-- ---------------------------------------------------------------------------
-- helpers
-- ---------------------------------------------------------------------------
local function notify(text, ntype, ms)
    Bridge.Notify(text, ntype or 'info', ms or 4500)
end

-- callback -> blocking call (use inside threads)
local function call(name, ...)
    local p = promise.new()
    KV.Functions.TriggerCallback(name, function(ok, data) if p.state == 0 then p:resolve({ ok, data }) end end, ...)
    SetTimeout(8000, function() if p.state == 0 then p:resolve({ false, 'No answer from the server (' .. name .. ')' }) end end)
    local r = Citizen.Await(p)
    return r[1], r[2]
end
local function isDown()
    return Bridge.IsDown()
end

-- the rep circle only pops up for a few seconds after a delivery
local function hideRep() SendNUIMessage({ action = 'repHide' }) end

local function fraction(i)
    if not i.to then return 1.0 end
    return math.max(0.0, math.min(1.0, (i.xp - i.from) / (i.to - i.from)))
end

local function showRep(prev, now, levelUp)
    SendNUIMessage({
        action = 'rep', center = Config.Centers[inside] and Config.Centers[inside].label or '',
        level = now.level, title = now.title, xp = now.xp, to = now.to,
        fromFrac = levelUp and 0.0 or fraction(prev), toFrac = fraction(now), levelUp = levelUp and true or false,
    })
end

local function teleport(x, y, z, h)
    local ped = PlayerPedId()
    RequestCollisionAtCoord(x, y, z)
    SetEntityCoords(ped, x, y, z, false, false, false, false)
    SetEntityHeading(ped, h or 0.0)
    local t = GetGameTimer()
    while not HasCollisionLoadedAroundEntity(ped) and GetGameTimer() - t < 3000 do Wait(50) end
end

-- ---------------------------------------------------------------------------
-- interaction zones (kv-notify on kv, a built-in E prompt on QBCore, see bridge/client.lua). Same as the bank on kv: a small "!" shows when you are close, E opens a small box with the text, Enter confirms.
-- ---------------------------------------------------------------------------
local function registerEntryZone(i, z)
    local c = Config.Centers[i]
    Bridge.AddZone('kv-recycle:entry:' .. i, {
        coords = vec3(c.entry.x, c.entry.y, z or c.entry.z), radius = 2.6,
        text = 'Enter ' .. (c.label or 'recycle center'), key = 'E', style = 'alert',
        canShow = function() return inside == nil and not busy end,
        onSelect = 'kv-recycle:ui:enter',
    })
end

local pileZones = {}
local function registerPileZones()
    for id in pairs(pileZones) do
        pcall(function() Bridge.RemoveZone('kv-recycle:pile:' .. id) end)   -- if kv-notify has no RemoveZone, AddZone below just replaces the zone
    end
    pileZones = {}
    for _, a in ipairs(areaList) do
        local id = a.id
        Bridge.AddZone('kv-recycle:pile:' .. id, {
            coords = vec3(a.x, a.y, a.z), radius = 2.0, text = 'Sort this pile', key = 'E', style = 'alert',
            canShow = function() return inside ~= nil and stage == 'assigned' and areaIdx == id and not busy end,
            onSelect = 'kv-recycle:ui:pile',
        })
        pileZones[id] = true
    end
end

-- a new point list from the server: re-register the pile zones only when something really changed
local lastAreasJson = nil
local function applyAreas(list)
    if type(list) ~= 'table' or #list == 0 then return end
    local j = json.encode(list)
    if j == lastAreasJson then return end
    lastAreasJson = j
    areaList = list
    registerPileZones()
end

local function registerZones()
    local oka, list = call('kv-recycle:getAreas')
    if oka and type(list) == 'table' and #list > 0 then areaList = list lastAreasJson = json.encode(list) end
    registerPileZones()
    for i = 1, #Config.Centers do registerEntryZone(i) end

    Bridge.AddZone('kv-recycle:exit', {
        coords = I.exit, radius = 1.5, text = 'Leave recycle center', key = 'E', style = 'alert',
        canShow = function() return inside ~= nil and not busy end,
        onSelect = 'kv-recycle:ui:exit',
    })
    Bridge.AddZone('kv-recycle:start', {
        coords = I.clipboard.xyz, radius = 2.4, text = 'Ask for a job', key = 'E', style = 'alert',
        canShow = function() return inside ~= nil and stage == 'idle' and not busy end,
        onSelect = 'kv-recycle:ui:start',
    })
    Bridge.AddZone('kv-recycle:handin', {
        coords = I.clipboard.xyz, radius = 2.4, text = 'Hand over the box', key = 'E', style = 'alert',
        canShow = function() return inside ~= nil and stage == 'carrying' and not busy end,
        onSelect = 'kv-recycle:ui:handin',
    })
    Bridge.AddZone('kv-recycle:endshift', {
        coords = I.clipboard.xyz, radius = 2.4, text = 'End your shift', key = 'E', style = 'alert',
        canShow = function() return inside ~= nil and stage == 'assigned' and not busy end,   -- carrying a box: E hands it in instead
        onSelect = 'kv-recycle:ui:endshift',
    })
    registerPileZones()
end

CreateThread(function()
    Bridge.WaitZones()
    Wait(500)
    for attempt = 1, 8 do
        local ok, err = pcall(registerZones)
        if ok then return end
        print(('^1[kv-recycle] registerZones failed (try %d): %s^7'):format(attempt, tostring(err)))
        Wait(2000)
    end
end)
AddEventHandler('onClientResourceStart', function(res)
    if Bridge.ZoneResource() and res == Bridge.ZoneResource() then Wait(500) registerZones() end   -- kv-notify restarted: its zones were wiped
end)

-- ---------------------------------------------------------------------------
-- peds (spawned when you are close, removed when you are far)
-- ---------------------------------------------------------------------------
local defs = {}
for i, c in ipairs(Config.Centers) do
    defs[#defs + 1] = { model = Config.Peds.entry, pos = c.entry, scenario = 'WORLD_HUMAN_STAND_IMPATIENT', snap = true, center = i }
end
defs[#defs + 1] = { model = Config.Peds.clipboard, pos = I.clipboard, scenario = 'WORLD_HUMAN_CLIPBOARD', snap = false }

local function spawnPed(d)
    local hash = joaat(d.model)
    RequestModel(hash)
    local t = GetGameTimer()
    while not HasModelLoaded(hash) and GetGameTimer() - t < 4000 do Wait(20) end
    if not HasModelLoaded(hash) then return end

    local z = d.pos.z
    if d.snap then
        RequestCollisionAtCoord(d.pos.x, d.pos.y, z)
        local found, gz = GetGroundZFor_3dCoord(d.pos.x, d.pos.y, z + 3.0, false)
        if found then z = gz end
    end
    d.z = z
    if d.center then registerEntryZone(d.center, z) end

    local ped = CreatePed(4, hash, d.pos.x, d.pos.y, z, d.pos.w, false, false)
    SetEntityInvincible(ped, true)
    FreezeEntityPosition(ped, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    SetPedCanRagdoll(ped, false)
    SetPedFleeAttributes(ped, 0, false)
    SetPedDiesWhenInjured(ped, false)
    TaskStartScenarioInPlace(ped, d.scenario, 0, true)
    SetModelAsNoLongerNeeded(hash)
    d.ped = ped
end

-- warehouse interior streaming: only loaded while the player is near a center (or already in the warehouse), unloaded when far away.
-- (before: 3 IPLs were requested + pinned in memory for EVERY player from the moment they joined)
local whState = 'off'        -- off | loading | on
local ownIpls = {}           -- IPLs this script requested itself (we never remove one somebody else loaded)
local loadWarehouse, unloadWarehouse

CreateThread(function()
    while true do
        local pos = GetEntityCoords(PlayerPedId())
        local nearest = #(pos - I.exit)
        for _, d in ipairs(defs) do
            local dist = #(pos - d.pos.xyz)
            if dist < nearest then nearest = dist end
            if dist < 70.0 and not (d.ped and DoesEntityExist(d.ped)) then
                spawnPed(d)
            elseif dist > 110.0 and d.ped then
                if DoesEntityExist(d.ped) then DeleteEntity(d.ped) end
                d.ped = nil
            end
        end
        if nearest < 250.0 then
            if whState == 'off' and loadWarehouse then CreateThread(loadWarehouse) end
        elseif nearest > 600.0 and whState == 'on' and not inside and not busy and I.unloadWhenFar ~= false then
            unloadWarehouse()
        end
        -- the farther away, the less often we look (walking speed never beats these margins)
        Wait(nearest > 400.0 and 3000 or (nearest > 150.0 and 1500 or 1000))
    end
end)

CreateThread(function()
    if not (Config.Blip and Config.Blip.enabled) then return end
    for _, c in ipairs(Config.Centers) do
        local b = AddBlipForCoord(c.entry.x, c.entry.y, c.entry.z)
        SetBlipSprite(b, Config.Blip.sprite)
        SetBlipColour(b, Config.Blip.colour)
        SetBlipScale(b, Config.Blip.scale)
        SetBlipAsShortRange(b, true)
        BeginTextCommandSetBlipName('STRING')
        AddTextComponentString(Config.Blip.label)   -- same name on all 4, so a list that groups by name shows one entry
        EndTextCommandSetBlipName(b)
    end
end)

-- ---------------------------------------------------------------------------
-- the box
-- ---------------------------------------------------------------------------
local function pickUpBox()
    local ped = PlayerPedId()
    local hash = joaat(Config.BoxModel)
    RequestModel(hash)
    while not HasModelLoaded(hash) do Wait(0) end
    box = CreateObject(hash, 0.0, 0.0, 0.0, true, true, false)
    AttachEntityToEntity(box, ped, GetPedBoneIndex(ped, 60309), 0.025, 0.08, 0.255, -145.0, 290.0, 0.0, true, true, false, true, 1, true)
    SetModelAsNoLongerNeeded(hash)
    if Bridge.LoadAnimDict(CARRY.dict) then
        TaskPlayAnim(ped, CARRY.dict, CARRY.clip, 4.0, -4.0, -1, 49, 0.0, false, false, false)
    end
end

local function dropBox()
    if box then
        DetachEntity(box, true, true)
        if DoesEntityExist(box) then DeleteEntity(box) end
        box = nil
    end
    ClearPedTasks(PlayerPedId())
end

local function resetJob()
    dropBox()
    stage = 'idle'
    areaIdx = nil
    SendNUIMessage({ action = 'progressStop' })
    SendNUIMessage({ action = 'mgClose' })
end

-- ---------------------------------------------------------------------------
-- crates: the vanilla warehouse is empty, so we put crate props in it (local to this player, removed on leave).
-- The layout comes from the server (crates.json) and is edited with /recycleadmin.
-- ---------------------------------------------------------------------------
local props = {}          -- every spawned object
local propsById = {}      -- [crate id] = { x, y, top }
local loaded = {}         -- [model name] = hash | false
local crateList = {}
local selected = nil      -- crate highlighted in the admin menu
local repEnabled = true   -- the admin switch (server owns it)
local crateDirty = false  -- crate edits not saved to crates.json yet
local selectedPoint = nil -- collection point highlighted in the admin menu
local propsVersion = 0
local spawnedJson = nil      -- json of the crate list that is currently spawned (identical list = nothing to respawn)
local dimsCache = {}         -- [model hash] = height
local adminOpen = false

local function clearProps()
    for _, o in ipairs(props) do
        if DoesEntityExist(o) then DeleteEntity(o) end
    end
    props, propsById = {}, {}
    spawnedJson = nil
    for _, h in pairs(loaded) do
        if h then SetModelAsNoLongerNeeded(h) end
    end
    loaded = {}
end

local function hashFor(name)
    if loaded[name] ~= nil then return loaded[name] or nil end
    local h = joaat(name)
    local ok = IsModelInCdimage(h)
    if ok then
        RequestModel(h)
        local t = GetGameTimer()
        while not HasModelLoaded(h) and GetGameTimer() - t < 3000 do Wait(10) end
        ok = HasModelLoaded(h)
    end
    loaded[name] = ok and h or false
    return loaded[name] or nil
end

local function fallbackHash()
    for _, st in ipairs(I.crates.models) do
        local h = hashFor(st.model)
        if h then return h end
    end
end

local function spawnCrates()
    local listJson = json.encode(crateList)
    clearProps()
    spawnedJson = listJson
    propsVersion = propsVersion + 1
    if not (I.crates and I.crates.enabled) then return end
    for i, cr in ipairs(crateList) do
        if not inside then break end
        if i % 20 == 0 then Wait(0) end      -- spread the spawning over several frames (300 crates in one frame = a hitch)
        local h = hashFor(cr.model) or fallbackHash()
        if h then
            local height = dimsCache[h]
            if not height then
                local mn, mx = GetModelDimensions(h)
                height = mx.z - mn.z
                dimsCache[h] = height
            end
            local n = cr.stack or 1
            local base
            local objs = {}
            for k = 1, n do
                local o = CreateObject(h, cr.x, cr.y, cr.z + 0.6 + (k - 1) * height, false, false, false)
                if k == 1 then
                    PlaceObjectOnGroundProperly(o)
                    base = GetEntityCoords(o).z
                else
                    SetEntityCoords(o, cr.x, cr.y, base + (k - 1) * height, false, false, false, false)
                end
                SetEntityHeading(o, cr.h or 0.0)
                FreezeEntityPosition(o, true)
                props[#props + 1] = o
                objs[#objs + 1] = o
            end
            propsById[cr.id] = { x = cr.x, y = cr.y, top = (base or cr.z) + n * height, objs = objs }
        end
    end
end

-- a change arrives while we are still spawning: run once more afterwards
local spawning, pendingSpawn = false, false
local function refreshCrates()
    if spawning then pendingSpawn = true return end
    if spawnedJson and inside and json.encode(crateList) == spawnedJson then return end   -- only collection points changed: keep the props
    spawning = true
    repeat
        pendingSpawn = false
        spawnCrates()
    until not pendingSpawn
    spawning = false
    if not inside then clearProps() end
end

-- ---------------------------------------------------------------------------
-- crate editor (/recycleadmin)
-- ---------------------------------------------------------------------------
local function pushAdmin()
    if not adminOpen then return end
    local pos = GetEntityCoords(PlayerPedId())
    local list = {}
    for _, cr in ipairs(crateList) do
        list[#list + 1] = { id = cr.id, model = cr.model, stack = cr.stack, dist = #(pos - vec3(cr.x, cr.y, cr.z)) }
    end
    table.sort(list, function(a, b) return a.dist < b.dist end)
    local out = {}
    for i = 1, math.min(#list, 40) do out[i] = list[i] end
    local styles = {}
    for _, st in ipairs(I.crates.models) do styles[#styles + 1] = { model = st.model, label = st.label } end
    local pts = {}
    for n, a in ipairs(areaList) do pts[n] = { id = a.id, n = n, dist = #(pos - vec3(a.x, a.y, a.z)) } end
    SendNUIMessage({ action = 'adminData', crates = out, total = #crateList, styles = styles, selected = selected, repEnabled = repEnabled, dirty = crateDirty, points = pts, selectedPoint = selectedPoint })
end

local function closeAdmin()
    if not adminOpen then return end
    adminOpen = false
    selected, selectedPoint = nil, nil
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'adminClose' })
end

RegisterNetEvent('kv-recycle:client:settings', function(st)
    if type(st) == 'table' and st.rep ~= nil then repEnabled = st.rep and true or false end
    pushAdmin()
end)

RegisterNetEvent('kv-recycle:client:newArea', function(id)
    if inside and stage == 'assigned' and id then
        areaIdx = id
        notify('Your pile was moved. Head for the new marked pile.', 'info')
    end
end)

RegisterNetEvent('kv-recycle:client:crates', function(list, dirty, areas)
    crateList = list or {}
    crateDirty = dirty and true or false
    if areas then applyAreas(areas) end
    if inside then CreateThread(refreshCrates) end
    pushAdmin()
end)

RegisterCommand((Config.Admin and Config.Admin.Command) or 'recycleadmin', function()
    if adminOpen then return closeAdmin() end
    CreateThread(function()
        if not inside then return notify('Go inside a recycling center first.', 'error') end
        local ok = call('kv-recycle:isAdmin')
        if not ok then return notify('You need admin permission.', 'error') end
        local oks, st = call('kv-recycle:getSettings')
        if oks and type(st) == 'table' then
            if st.rep ~= nil then repEnabled = st.rep and true or false end
            crateDirty = st.dirty and true or false
        end
        adminOpen = true
        SetNuiFocus(true, true)
        SendNUIMessage({ action = 'adminOpen' })
        pushAdmin()
    end)
end, false)

RegisterNUICallback('adminClose', function(_, cb) closeAdmin() cb({}) end)
RegisterNUICallback('adminSelect', function(d, cb) selected = tonumber(d.id) cb({}) end)
RegisterNUICallback('adminAdd', function(d, cb)
    local ped = PlayerPedId()
    local p = GetOffsetFromEntityInWorldCoords(ped, 0.0, 1.8, 0.0)
    TriggerServerEvent('kv-recycle:admin:add', { model = d.model, stack = tonumber(d.stack), x = p.x, y = p.y, z = p.z - 1.0, h = GetEntityHeading(ped) })
    cb({})
end)
RegisterNUICallback('adminRemove', function(d, cb)
    TriggerServerEvent('kv-recycle:admin:remove', tonumber(d.id))
    if selected == tonumber(d.id) then selected = nil end
    cb({})
end)
RegisterNUICallback('adminStyle', function(d, cb) TriggerServerEvent('kv-recycle:admin:setModel', tonumber(d.id), d.model) cb({}) end)
RegisterNUICallback('adminStack', function(d, cb) TriggerServerEvent('kv-recycle:admin:setStack', tonumber(d.id), tonumber(d.stack)) cb({}) end)
RegisterNUICallback('adminAll', function(d, cb) TriggerServerEvent('kv-recycle:admin:setAllModel', d.model) cb({}) end)
RegisterNUICallback('adminRep', function(d, cb) TriggerServerEvent('kv-recycle:admin:setRep', d.enabled and true or false) cb({}) end)
RegisterNUICallback('adminSave', function(_, cb) TriggerServerEvent('kv-recycle:admin:save') cb({}) end)
RegisterNUICallback('adminPointSelect', function(d, cb) selectedPoint = tonumber(d.id) cb({}) end)
RegisterNUICallback('adminPointAdd', function(_, cb) TriggerServerEvent('kv-recycle:admin:pointAdd') cb({}) end)
RegisterNUICallback('adminPointMove', function(d, cb) TriggerServerEvent('kv-recycle:admin:pointMove', tonumber(d.id)) cb({}) end)
RegisterNUICallback('adminPointRemove', function(d, cb)
    TriggerServerEvent('kv-recycle:admin:pointRemove', tonumber(d.id))
    if selectedPoint == tonumber(d.id) then selectedPoint = nil end
    cb({})
end)
RegisterNUICallback('adminPointGoto', function(d, cb)
    local a = areaById(tonumber(d.id))
    if a then SetEntityCoords(PlayerPedId(), a.x + 1.5, a.y, a.z, false, false, false, false) end
    cb({})
end)
RegisterNUICallback('adminPurge', function(_, cb) TriggerServerEvent('kv-recycle:admin:purge') selected = nil cb({}) end)
RegisterNUICallback('adminGoto', function(d, cb)
    for _, cr in ipairs(crateList) do
        if cr.id == tonumber(d.id) then
            SetEntityCoords(PlayerPedId(), cr.x + 1.8, cr.y, cr.z + 1.0, false, false, false, false)
            break
        end
    end
    cb({})
end)

-- ---------------------------------------------------------------------------
-- enter / leave
-- ---------------------------------------------------------------------------
-- the GTA Online warehouse is NOT loaded by default: without its IPL the spawn point is an empty void (black screen)
local DEFAULT_IPLS = { 'ex_exec_warehouse_placement_interior_2_int_warehouse_l_dlc_milo' }   -- the LARGE warehouse (the spawn point is in it)

loadWarehouse = function()
    if whState == 'on' then return end
    if whState == 'loading' then
        while whState == 'loading' do Wait(50) end
        return
    end
    whState = 'loading'
    for _, ipl in ipairs(I.ipls or DEFAULT_IPLS) do
        if not IsIplActive(ipl) then RequestIpl(ipl) ownIpls[ipl] = true end
    end
    local t = GetGameTimer()
    local int = 0
    while GetGameTimer() - t < 8000 do
        int = GetInteriorAtCoords(I.spawn.x, I.spawn.y, I.spawn.z)
        if int ~= 0 and IsValidInterior(int) then break end
        Wait(100)
    end
    if int == 0 then
        print('^1[kv-recycle] warehouse interior did not load at Config.Interior.spawn - check the IPL names / coords^7')
        whState = 'off'
        return
    end
    PinInteriorInMemory(int)
    t = GetGameTimer()
    while not IsInteriorReady(int) and GetGameTimer() - t < 6000 do Wait(50) end
    whState = 'on'
end

unloadWarehouse = function()
    local int = GetInteriorAtCoords(I.spawn.x, I.spawn.y, I.spawn.z)
    if int ~= 0 and IsValidInterior(int) then UnpinInterior(int) end
    for ipl in pairs(ownIpls) do RemoveIpl(ipl) end
    ownIpls = {}
    whState = 'off'
end

local function enter(idx)
    if busy then return end
    busy = true
    DoScreenFadeOut(450)
    local f0 = GetGameTimer()
    while not IsScreenFadedOut() and GetGameTimer() - f0 < 2000 do Wait(0) end

    local ok, data = call('kv-recycle:enter', idx, GetClockHours())
    if not ok then
        DoScreenFadeIn(300)
        notify(data or 'You cannot enter right now.', 'error')
        busy = false
        return
    end

    info, inside, stage = data, idx, 'idle'
    local good, err = pcall(function()
        loadWarehouse()
        teleport(I.spawn.x, I.spawn.y, I.spawn.z, I.spawn.w)
        local oka, alist = call('kv-recycle:getAreas')
        if oka then applyAreas(alist) end
        local okc, list = call('kv-recycle:getCrates')
        if okc and type(list) == 'table' then crateList = list end
        refreshCrates()
    end)
    if not good then
        print('^1[kv-recycle] enter failed: ' .. tostring(err) .. '^7')
    end
    DoScreenFadeIn(500)   -- always, even when something above failed
    busy = false
end

local function cleanupInside()
    closeAdmin()
    resetJob()
    clearProps()
    inside, info = nil, nil
    delivered = 0
    hideRep()
    TriggerServerEvent('kv-recycle:leave')
end

local function leave()
    if busy then return end
    busy = true
    local idx = inside
    DoScreenFadeOut(450)
    while not IsScreenFadedOut() do Wait(0) end
    if stage == 'carrying' then notify('You left the box behind.', 'info') end
    cleanupInside()

    local c = Config.Centers[idx]
    local rad = math.rad(c.entry.w)
    local x, y = c.entry.x - math.sin(rad) * 1.7, c.entry.y + math.cos(rad) * 1.7
    local z = c.entry.z
    for _, d in ipairs(defs) do if d.center == idx and d.z then z = d.z end end
    teleport(x, y, z, (c.entry.w + 180.0) % 360.0)
    DoScreenFadeIn(500)
    busy = false
end

-- ---------------------------------------------------------------------------
-- the script was restarted while we were standing in the warehouse: ask the server to rebuild our session,
-- then bring back the crates, the pile zones and the exit prompt
-- ---------------------------------------------------------------------------
local function resumeInside()
    local ok, data = call('kv-recycle:resume')
    if not (ok and type(data) == 'table') then return false end   -- character not loaded yet: try again later
    if data.inside and not inside and not busy then
        busy = true
        info, inside, stage = data.info, data.center, 'idle'
        local good, err = pcall(function()
            loadWarehouse()
            local oka, alist = call('kv-recycle:getAreas')
            if oka then applyAreas(alist) end
            local okc, list = call('kv-recycle:getCrates')
            if okc and type(list) == 'table' then crateList = list end
            refreshCrates()
        end)
        if not good then print('^1[kv-recycle] resume failed: ' .. tostring(err) .. '^7') end
        busy = false
        notify('The recycling center was reloaded.', 'info', 3000)
    end
    return true
end

-- Not a one-shot check any more: after a server restart the resource starts while the player is still on the
-- multicharacter screen, and the character only spawns inside the warehouse (last location) later.
-- So keep watching: whenever we are physically in the warehouse but have no session, rebuild it.
CreateThread(function()
    Wait(1500)
    while true do
        if inside == nil and not busy then
            local p = GetEntityCoords(PlayerPedId())
            if #(p - I.exit) < 150.0 then resumeInside() end
        end
        Wait(2000)
    end
end)

-- ---------------------------------------------------------------------------
-- the three steps of a collection
-- ---------------------------------------------------------------------------
local function runMinigame()
    busy = true
    local ok, err = call('kv-recycle:mgStart')
    if not ok then notify(err or 'Not now.', 'error') busy = false return end

    local zoneW = info.zone
    local zoneStart = math.random() * (1.0 - zoneW)
    local speed = info.speed
    local t0 = GetGameTimer()
    local deadline = t0 + Config.Minigame.TimeoutMs
    local result = false
    local cancelled = false
    local lastPos = 0.0
    -- the same triangle wave the NUI draws: 0 -> 1 -> 0 ...
    local function cursorAt(now)
        local phase = ((now - t0) / 1000.0 * speed) % 2.0
        return phase < 1.0 and phase or (2.0 - phase)
    end

    FreezeEntityPosition(PlayerPedId(), true)
    -- ONE message: the page animates the cursor with requestAnimationFrame (before: a NUI message every single frame)
    SendNUIMessage({ action = 'mgOpen', zoneStart = zoneStart, zoneW = zoneW, speed = speed })
    Wait(350)   -- a moment to read the bar before Enter counts
    local frame = 0
    while true do
        Wait(0)
        frame = frame + 1
        local now = GetGameTimer()
        if IsControlJustPressed(0, 191) or IsControlJustPressed(0, 201) then
            lastPos = cursorAt(now)
            result = lastPos >= zoneStart and lastPos <= zoneStart + zoneW
            break
        end
        if IsControlJustPressed(0, 177) or (frame % 10 == 0 and isDown()) then cancelled = true break end
        if now > deadline then lastPos = cursorAt(now) break end
    end
    FreezeEntityPosition(PlayerPedId(), false)

    if cancelled then
        SendNUIMessage({ action = 'mgClose' })
        TriggerServerEvent('kv-recycle:cancel')
        busy = false
        return
    end

    SendNUIMessage({ action = 'mgResult', ok = result, pos = lastPos })
    local accepted = call('kv-recycle:mgResult', result)
    Wait(700)
    SendNUIMessage({ action = 'mgClose' })

    if result and accepted then
        stage = 'collecting'
        busy = false
        CreateThread(function() Collect() end)
        return
    end
    notify('You missed. Try again.', 'error', 2500)
    busy = false
end

local sortAnimOn = false
function playSortAnim(ped)
    local an = Config.CollectAnim
    sortAnimOn = false
    if an and an.dict and DoesAnimDictExist(an.dict) then
        RequestAnimDict(an.dict)
        local t = GetGameTimer()
        while not HasAnimDictLoaded(an.dict) and GetGameTimer() - t < 3000 do Wait(10) end
        if HasAnimDictLoaded(an.dict) then
            TaskPlayAnim(ped, an.dict, an.clip, 4.0, -4.0, -1, an.flag or 1, 0.0, false, false, false)
            sortAnimOn = true
            return
        end
    end
    TaskStartScenarioInPlace(ped, 'WORLD_HUMAN_GARDENER_PLANT', 0, true)   -- fallback if the clip is missing
end

function Collect()
    busy = true
    local ped = PlayerPedId()
    local ok, err = call('kv-recycle:collectStart')
    if not ok then notify(err or 'Not now.', 'error') stage = 'assigned' busy = false return end

    local spot = areaById(areaIdx)
    if not spot then notify('That pile is gone. Check the new marker.', 'error') stage = 'assigned' busy = false return end
    local dur = Config.CollectSeconds * 1000
    playSortAnim(ped)
    SendNUIMessage({ action = 'progress', label = 'Sorting recyclables', duration = dur })

    local t0 = GetGameTimer()
    local cancelled = false
    local spotPos = vec3(spot.x, spot.y, spot.z)
    local frame = 0
    while GetGameTimer() - t0 < dur do
        Wait(0)
        frame = frame + 1
        DisableControlAction(0, 21, true)    -- these two have to be set every frame
        DisableControlAction(0, 22, true)
        if IsControlJustPressed(0, 177) or not inside then cancelled = true break end
        if frame % 10 == 0 then              -- the rest ~6x a second is plenty
            if isDown() or #(GetEntityCoords(ped) - spotPos) > 4.5 then cancelled = true break end
            if sortAnimOn and not IsEntityPlayingAnim(ped, Config.CollectAnim.dict, Config.CollectAnim.clip, 3) then playSortAnim(ped) end
        end
    end
    SendNUIMessage({ action = 'progressStop' })
    sortAnimOn = false
    ClearPedTasks(ped)

    if cancelled then
        TriggerServerEvent('kv-recycle:cancel')
        if inside then stage = 'assigned' end
        busy = false
        return
    end

    local ok2, err2 = call('kv-recycle:collected')
    if not ok2 then notify(err2 or 'Something went wrong.', 'error') stage = 'assigned' busy = false return end

    pickUpBox()
    stage = 'carrying'
    notify('Take the box back to the clipboard guy. No sprinting while you carry it.', 'info', 5000)
    busy = false
end

local function startJob()
    busy = true
    local ok, data = call('kv-recycle:startJob')
    if ok then
        stage, areaIdx = 'assigned', data
        notify('Head for the marked pile.', 'info')
    else
        notify(data or 'Not now.', 'error')
    end
    busy = false
end

local function handIn()
    busy = true
    local ok, data = call('kv-recycle:handIn')
    if not ok then notify(data or 'Not now.', 'error') busy = false return end
    dropBox()
    local prev = info
    stage, areaIdx, info = 'assigned', data.area, data.info
    if data.repEnabled ~= false then
        delivered = delivered + 1
        local mode = Config.RepPopup or 'levelup'     -- 'levelup' | 'always' | 'every' | 'never'
        local nth = math.max(1, tonumber(Config.RepPopupEvery) or 2)
        if mode == 'always' or (mode ~= 'never' and data.levelUp) or (mode == 'every' and delivered % nth == 0) then
            showRep(prev, info, data.levelUp)
        end
    end
    local got = #data.items > 0 and (table.concat(data.items, ', ') .. ' + ') or ''
    notify(('Handed in: %s$%d'):format(got, data.money), 'success', 6000)
    if data.repEnabled ~= false and data.levelUp then notify(('Rep level up: %s'):format(info.title), 'success', 5000) end
    for _, c in ipairs(data.repEnabled ~= false and Config.Centers or {}) do   -- a center opened with this delivery
        local need = c.minRep or 0
        if prev.xp < need and info.xp >= need then notify(('%s is now unlocked.'):format(c.label), 'success', 6000) end
    end
    notify('Next pile is marked.', 'info', 3000)
    busy = false
end

-- ---------------------------------------------------------------------------
-- zone events (kv-notify fires these when you confirm with Enter)
-- ---------------------------------------------------------------------------
AddEventHandler('kv-recycle:ui:enter', function(id)
    local idx = tonumber(tostring(id):match(':(%d+)$'))
    if idx and inside == nil and not busy then CreateThread(function() enter(idx) end) end
end)
AddEventHandler('kv-recycle:ui:exit',   function() if inside and not busy then CreateThread(leave) end end)
AddEventHandler('kv-recycle:ui:endshift', function()
    if not inside or stage ~= 'assigned' or busy then return end
    resetJob()
    TriggerServerEvent('kv-recycle:endShift')
    notify('Shift ended. Ask for a job any time.', 'info')
end)
AddEventHandler('kv-recycle:ui:start',  function() if inside and stage == 'idle' and not busy then CreateThread(startJob) end end)
AddEventHandler('kv-recycle:ui:handin', function() if inside and stage == 'carrying' and not busy then CreateThread(handIn) end end)
AddEventHandler('kv-recycle:ui:pile',   function() if inside and stage == 'assigned' and not busy then CreateThread(runMinigame) end end)

-- ---------------------------------------------------------------------------
-- main loop: markers, the box, clean-up
-- ---------------------------------------------------------------------------
-- Only runs every frame when something is really drawn / disabled that frame (carrying the box, admin editor open,
-- close to the marked pile). Idle inside the warehouse it ticks 4x a second.
local PILE_DRAW_DIST = 45.0
CreateThread(function()
    local tick = 0
    local lastSel, lastVer = nil, nil
    while true do
        local wait = 500
        if inside then
            wait = 250
            tick = tick + 1
            local ped = PlayerPedId()
            local pos = GetEntityCoords(ped)

            if not busy and #(pos - I.exit) > 150.0 then
                cleanupInside()   -- teleported / respawned away from the inside
            elseif not busy and stage ~= 'idle' and isDown() then
                closeAdmin()
                resetJob()
                clearProps()
                TriggerServerEvent('kv-recycle:leave')
                inside = nil
                hideRep()
            else
                -- the selected crate in the editor is outlined (no marker); updated only when the selection or the props change
                local sel = adminOpen and selected or 0
                if sel ~= lastSel or propsVersion ~= lastVer then
                    lastSel, lastVer = sel, propsVersion
                    for id, pr in pairs(propsById) do
                        for _, o in ipairs(pr.objs or {}) do
                            if DoesEntityExist(o) then SetEntityDrawOutline(o, adminOpen and id == selected or false) end
                        end
                    end
                end
                if adminOpen then   -- show where the collection points are while you edit them
                    wait = 0
                    if selected then SetEntityDrawOutlineColor(70, 200, 255, 255) end
                    for _, a in ipairs(areaList) do
                        local on = a.id == selectedPoint
                        DrawMarker(2, a.x, a.y, a.z + 1.25, 0, 0, 0, 0, 0, 0, 0.45, 0.45, 0.45,
                            on and 70 or 232, on and 200 or 185, on and 255 or 35, 220, true, false, 2, true, nil, nil, false)
                    end
                end
                if stage == 'carrying' then   -- the box makes you walk (needs to be set every frame)
                    wait = 0
                    DisableControlAction(0, 21, true)    -- sprint
                    DisableControlAction(0, 22, true)    -- jump
                    DisableControlAction(0, 23, true)    -- enter vehicle
                    DisableControlAction(0, 24, true)
                    DisableControlAction(0, 25, true)
                    DisableControlAction(0, 140, true)
                    DisableControlAction(0, 141, true)
                    DisableControlAction(0, 142, true)
                    if tick % 20 == 0 and not IsEntityPlayingAnim(ped, CARRY.dict, CARRY.clip, 3) then
                        TaskPlayAnim(ped, CARRY.dict, CARRY.clip, 4.0, -4.0, -1, 49, 0.0, false, false, false)
                    end
                elseif stage == 'assigned' and areaIdx then
                    local a = areaById(areaIdx)
                    -- arrow above the pile (only drawn, and only per frame, when you are close enough to see it)
                    if a and #(pos - vec3(a.x, a.y, a.z)) < PILE_DRAW_DIST then
                        wait = 0
                        DrawMarker(2, a.x, a.y, a.z + 1.25, 0, 0, 0, 0, 0, 0, 0.45, 0.45, 0.45, 232, 185, 35, 220, true, false, 2, true, nil, nil, false)
                    end
                end
            end
        else
            lastSel, lastVer = nil, nil
        end
        Wait(wait)
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    if adminOpen then SetNuiFocus(false, false) end
    dropBox()
    clearProps()
    hideRep()
    for _, d in ipairs(defs) do
        if d.ped and DoesEntityExist(d.ped) then DeleteEntity(d.ped) end
    end
end)

if Config.Debug then
    RegisterCommand('recyclepos', function()
        local p, h = GetEntityCoords(PlayerPedId()), GetEntityHeading(PlayerPedId())
        local s = ('vec4(%.2f, %.2f, %.2f, %.2f)'):format(p.x, p.y, p.z, h)
        print('[kv-recycle] ' .. s)
        TriggerEvent('chat:addMessage', { args = { 'kv-recycle', s } })
    end, false)
end
