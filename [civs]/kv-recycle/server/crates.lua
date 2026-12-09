-- The crate layout of the warehouse lives here (saved in crates.json) and is edited by admins with /recycleadmin.
-- Everything an admin asks for is checked again on the server and then sent to every player.
local KV = Bridge.Core()   -- kv-core or QBCore, see bridge/shared.lua

local RES, FILE = GetCurrentResourceName(), 'crates.json'
local CFG = Config.Interior.crates
local crates, nextId = {}, 1
local areas, nextAreaId = RecycleAreas, 1     -- collection points (same table main.lua reads; edited in place)
local dirty = false      -- edits made in game that are not in crates.json yet (the Save buttons writes them)

local function isAdmin(src)
    return Bridge.HasPermission(src, (Config.Admin and Config.Admin.Permission) or 'admin')
end

local function say(src, text, t) Bridge.Notify(src, text, t or 'info') end
local function r2(n) return math.floor(n * 100 + 0.5) / 100 end

local function validModel(m)
    for _, st in ipairs(CFG.models) do
        if st.model == m then return true end
    end
    return false
end

local function setAreas(list, nxt)
    for k in pairs(areas) do areas[k] = nil end
    for _, a in ipairs(list) do
        local x, y, z, id = tonumber(a.x), tonumber(a.y), tonumber(a.z), tonumber(a.id)
        if x and y and z and id then areas[#areas + 1] = { id = id, x = x, y = y, z = z } end
    end
    local top = 0
    for _, a in ipairs(areas) do top = math.max(top, a.id) end
    nextAreaId = math.max(tonumber(nxt) or 1, top + 1)
end

local function seedAreas()
    local list = {}
    for i, a in ipairs(Config.Interior.areas) do list[i] = { id = i, x = a.x, y = a.y, z = a.z } end
    setAreas(list, #list + 1)
end

local function save()
    SaveResourceFile(RES, FILE, json.encode({ next = nextId, crates = crates, areas = areas, nextArea = nextAreaId }), -1)
end

local function load()
    local raw = LoadResourceFile(RES, FILE)
    if raw and raw ~= '' then
        local ok, d = pcall(json.decode, raw)
        if ok and type(d) == 'table' and type(d.crates) == 'table' then
            crates, nextId = d.crates, tonumber(d.next) or (#d.crates + 1)
            if type(d.areas) == 'table' and #d.areas > 0 then setAreas(d.areas, d.nextArea) else seedAreas() end
            return
        end
    end
    crates, nextId = {}, 1      -- first start: an empty warehouse, you place every crate yourself
    seedAreas()
    save()
end
load()

-- only players inside a warehouse need the layout (everybody else fetches it with the callbacks when they walk in)
local function broadcast()
    for _, src in ipairs(RecycleInsideList()) do
        TriggerClientEvent('kv-recycle:client:crates', src, crates, dirty, areas)
    end
end

local function commit(src, msg)
    dirty = true     -- live for everyone now, written to crates.json only when an admin presses a Save button
    broadcast()
    if msg then say(src, msg, 'success') end
end

local function find(id)
    id = tonumber(id)
    for _, c in ipairs(crates) do
        if c.id == id then return c end
    end
end

KV.Functions.CreateCallback('kv-recycle:getCrates', function(src, cb) cb(true, crates) end)
KV.Functions.CreateCallback('kv-recycle:getAreas', function(src, cb) cb(true, areas) end)
KV.Functions.CreateCallback('kv-recycle:isAdmin', function(src, cb) cb(isAdmin(src)) end)

RegisterNetEvent('kv-recycle:admin:add', function(d)
    local src = source
    if not isAdmin(src) or type(d) ~= 'table' then return end
    local x, y, z, h = tonumber(d.x), tonumber(d.y), tonumber(d.z), tonumber(d.h) or 0.0
    if not (x and y and z) then return end
    if not validModel(d.model) then return say(src, 'Unknown crate style.', 'error') end
    if #crates >= ((Config.Admin and Config.Admin.MaxCrates) or 300) then return say(src, 'Crate limit reached.', 'error') end

    local pos = GetEntityCoords(GetPlayerPed(src))
    if #(pos - vec3(Config.Interior.exit.x, Config.Interior.exit.y, Config.Interior.exit.z)) > 120.0 then
        return say(src, 'You can only place crates inside the warehouse.', 'error')
    end
    if #(pos - vec3(x, y, z)) > 8.0 then return end    -- the crate goes where the admin is standing

    local stack = math.max(1, math.min(4, math.floor(tonumber(d.stack) or 1)))
    crates[#crates + 1] = { id = nextId, model = d.model, x = r2(x), y = r2(y), z = r2(z), h = r2(h), stack = stack }
    nextId = nextId + 1
    commit(src, 'Crate added.')
end)

RegisterNetEvent('kv-recycle:admin:remove', function(id)
    local src = source
    if not isAdmin(src) then return end
    local c = find(id)
    if not c then return end
    for i, v in ipairs(crates) do
        if v == c then table.remove(crates, i) break end
    end
    commit(src, 'Crate removed.')
end)

RegisterNetEvent('kv-recycle:admin:setModel', function(id, model)
    local src = source
    if not isAdmin(src) then return end
    local c = find(id)
    if not c or not validModel(model) then return end
    c.model = model
    commit(src, 'Style changed.')
end)

RegisterNetEvent('kv-recycle:admin:setStack', function(id, n)
    local src = source
    if not isAdmin(src) then return end
    local c = find(id)
    if not c then return end
    c.stack = math.max(1, math.min(4, math.floor(tonumber(n) or 1)))
    commit(src)
end)

RegisterNetEvent('kv-recycle:admin:setAllModel', function(model)
    local src = source
    if not isAdmin(src) or not validModel(model) then return end
    for _, c in ipairs(crates) do c.model = model end
    commit(src, ('All %d crates changed.'):format(#crates))
end)

RegisterNetEvent('kv-recycle:admin:purge', function()
    local src = source
    if not isAdmin(src) then return end
    local n = #crates
    crates, nextId = {}, 1
    commit(src, ('Purged %d crates.'):format(n))
end)

KV.Functions.CreateCallback('kv-recycle:getSettings', function(src, cb) cb(true, { rep = RecycleSettings.rep, dirty = dirty }) end)

RegisterNetEvent('kv-recycle:admin:setRep', function(enabled)
    local src = source
    if not isAdmin(src) then return end
    RecycleSettings.rep = enabled and true or false
    RecycleSettingsSave()
    for _, target in ipairs(RecycleInsideList()) do
        TriggerClientEvent('kv-recycle:client:settings', target, { rep = RecycleSettings.rep })
    end
    say(src, RecycleSettings.rep and 'Rep system enabled.' or 'Rep system disabled: every center is open and no rep is gained.', 'success')
end)

RegisterNetEvent('kv-recycle:admin:save', function()
    local src = source
    if not isAdmin(src) then return end
    save()
    dirty = false
    broadcast()
    say(src, ('Saved %d crates and %d collection points.'):format(#crates, #areas), 'success')
end)

-- ---------------------------------------------------------------------------
-- collection points (where the piles are sorted): edited in the panel, saved with the Save button
-- ---------------------------------------------------------------------------
local function adminPos(src)
    local pos = GetEntityCoords(GetPlayerPed(src))
    if #(pos - vec3(Config.Interior.exit.x, Config.Interior.exit.y, Config.Interior.exit.z)) > 120.0 then
        say(src, 'You can only edit collection points inside the warehouse.', 'error')
        return nil
    end
    return pos
end

local function findArea(id)
    id = tonumber(id)
    for i, a in ipairs(areas) do
        if a.id == id then return a, i end
    end
end

RegisterNetEvent('kv-recycle:admin:pointAdd', function()
    local src = source
    if not isAdmin(src) then return end
    local pos = adminPos(src)
    if not pos then return end
    if #areas >= ((Config.Admin and Config.Admin.MaxPoints) or 300) then return say(src, 'Collection point limit reached.', 'error') end
    areas[#areas + 1] = { id = nextAreaId, x = r2(pos.x), y = r2(pos.y), z = r2(pos.z) }
    nextAreaId = nextAreaId + 1
    commit(src, 'Collection point added.')
end)

RegisterNetEvent('kv-recycle:admin:pointMove', function(id)
    local src = source
    if not isAdmin(src) then return end
    local a = findArea(id)
    if not a then return end
    local pos = adminPos(src)
    if not pos then return end
    a.x, a.y, a.z = r2(pos.x), r2(pos.y), r2(pos.z)
    commit(src, 'Collection point moved here.')
end)

RegisterNetEvent('kv-recycle:admin:pointRemove', function(id)
    local src = source
    if not isAdmin(src) then return end
    local a, i = findArea(id)
    if not a then return end
    if #areas <= 1 then return say(src, 'You need at least one collection point.', 'error') end
    table.remove(areas, i)
    commit(src, 'Collection point removed.')
    if RecycleOnAreasChanged then RecycleOnAreasChanged() end
end)
