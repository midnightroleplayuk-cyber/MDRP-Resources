local AC = HelmAC
local u32 = AC.u32

local counters = {}

local function count(src, key, windowMs)
    local now = GetGameTimer()
    local mine = counters[src]
    if not mine then mine = {}; counters[src] = mine end
    local c = mine[key]
    if not c or now - c.since > windowMs then c = { n = 0, since = now }; mine[key] = c end
    c.n = c.n + 1
    return c.n
end

AddEventHandler('playerDropped', function() counters[source] = nil end)

local function player(sender)
    local src = tonumber(sender)
    return src and src > 0 and GetPlayerName(src) and src or nil
end

local function target(src, netId)
    local ent = netId and netId ~= 0 and NetworkGetEntityFromNetworkId(netId) or 0
    if not ent or ent == 0 or not DoesEntityExist(ent) then return 0, false, false end
    local isPlayer = GetEntityType(ent) == 1 and IsPedAPlayer(ent)
    return ent, isPlayer, isPlayer and NetworkGetEntityOwner(ent) == src
end

local function withTarget(src, ev, netId)
    local ent, isPlayer, isSelf = target(src, netId)
    ev.targetIsPlayer, ev.targetIsSelf = isPlayer, isSelf
    return ent, isPlayer, isSelf
end

local KIND = { [1] = 'ped', [2] = 'vehicle', [3] = 'prop' }
local SPAM_KEY = { [1] = 'peds', [2] = 'vehicles', [3] = 'objects' }
local SPAM_DEFAULT = { peds = 30, vehicles = 15, objects = 80 }

AddEventHandler('entityCreating', function(entity)
    if not AC.active() then return end
    local owner = NetworkGetEntityOwner(entity)
    local src = player(owner)
    local etype = GetEntityType(entity)
    local model = GetEntityModel(entity)
    local pop = GetEntityPopulationType(entity)
    local scripted = pop == 7 or pop == 6

    if HelmRules.has('entityCreating') then
        local blocked = HelmRules.run('entityCreating', src, { model = model, entityType = etype, populationType = pop, owner = owner })
        if blocked then CancelEvent() return end
    end

    local lists = AC.lists()
    local hash = u32(model)
    if etype == 2 and AC.on('vehicle_blacklist') and lists.vehicles[hash] then
        if not scripted or not src then CancelEvent() return end
        if AC.flag(src, 'vehicle_blacklist', ('tried to spawn a blocked vehicle (%s)'):format(lists.vehicles[hash]), { model = lists.vehicles[hash] }, 'medium') then
            CancelEvent()
            return
        end
    elseif (etype == 1 or etype == 3) and AC.on('entity_blacklist') then
        local name = (etype == 1 and lists.peds or lists.objects)[hash]
        if name then
            if not scripted or not src then CancelEvent() return end
            if AC.flag(src, 'entity_blacklist', ('tried to spawn a blocked %s (%s)'):format(KIND[etype], name), { model = name, kind = KIND[etype] }, 'medium') then
                CancelEvent()
                return
            end
        end
    end

    if src and scripted and SPAM_KEY[etype] and AC.on('entity_spam') and not AC.bypass(src, 'entity_spam') then
        local key = SPAM_KEY[etype]
        local limit = AC.opt('entity_spam', key, SPAM_DEFAULT[key])
        local n = count(src, 'spawn:' .. key, 10000)
        if n > limit then
            CancelEvent()
            if n == limit + 1 then
                AC.flag(src, 'entity_spam', ('spawned more than %d %s in 10 seconds'):format(limit, key), { kind = key, limit = limit }, 'high')
                local action = AC.action('entity_spam')
                if (action == 'kick' or action == 'ban') and HelmCleanupSpawnsOf then SetTimeout(500, function() HelmCleanupSpawnsOf(src) end) end
            end
        end
    end
end)

AddEventHandler('entityCreated', function(entity)
    if not AC.on('illegal_entity') or not DoesEntityExist(entity) or GetEntityPopulationType(entity) ~= 7 then return end
    local src = player(NetworkGetEntityOwner(entity))
    if not src or not GetEntityScript then return end
    local script = GetEntityScript(entity)
    if script == nil or script == '' or GetResourceState(script) == 'missing' then
        AC.flag(src, 'illegal_entity', ('created a %s that no resource owns'):format(KIND[GetEntityType(entity)] or 'entity'),
            { model = GetEntityModel(entity), script = script }, 'medium')
    end
end)

AddEventHandler('entityRemoved', function(entity)
    if not HelmRules.has('entityRemoved') or not DoesEntityExist(entity) then return end
    local owner = NetworkGetEntityOwner(entity)
    HelmRules.run('entityRemoved', player(owner), { model = GetEntityModel(entity), entityType = GetEntityType(entity), owner = owner })
end)

local function guard(event, handler)
    AddEventHandler(event, function(sender, ev)
        if not AC.active() then return end
        local src = player(sender)
        if not src then return end
        ev = type(ev) == 'table' and ev or {}
        local ok, err = pcall(handler, src, ev)
        if not ok and Config.Debug then print('[helm] anticheat ' .. event .. ':', err) end
    end)
end

guard('giveWeaponEvent', function(src, ev)
    local _, isPlayer, isSelf = withTarget(src, ev, ev.pedId)
    if HelmRules.run('giveWeaponEvent', src, ev) then CancelEvent() return end
    if isPlayer and not isSelf and AC.flag(src, 'give_weapon', 'tried to give a weapon to another player', { weapon = ev.weaponType }, 'high') then
        CancelEvent()
    end
end)

local function stripping(event)
    guard(event, function(src, ev)
        local _, isPlayer, isSelf = withTarget(src, ev, ev.pedId)
        if HelmRules.run(event, src, ev) then CancelEvent() return end
        if isPlayer and not isSelf and AC.flag(src, 'remove_weapon', 'tried to take weapons from another player', { weapon = ev.weaponType }, 'high') then
            CancelEvent()
        end
    end)
end
stripping('removeWeaponEvent')
stripping('removeAllWeaponsEvent')

local MELEE = {}
for _, w in ipairs({
    'WEAPON_UNARMED', 'WEAPON_KNIFE', 'WEAPON_NIGHTSTICK', 'WEAPON_HAMMER', 'WEAPON_BAT', 'WEAPON_GOLFCLUB', 'WEAPON_CROWBAR',
    'WEAPON_BOTTLE', 'WEAPON_DAGGER', 'WEAPON_HATCHET', 'WEAPON_KNUCKLE', 'WEAPON_MACHETE', 'WEAPON_SWITCHBLADE',
    'WEAPON_WRENCH', 'WEAPON_BATTLEAXE', 'WEAPON_POOLCUE', 'WEAPON_STONE_HATCHET', 'WEAPON_FLASHLIGHT',
}) do MELEE[u32(GetHashKey(w))] = true end

local aim = {}
local victims = {}
AddEventHandler('playerDropped', function() aim[source], victims[source] = nil, nil end)

guard('weaponDamageEvent', function(src, ev)
    local ent, isPlayer, isSelf = withTarget(src, ev, ev.hitGlobalId)
    local ped = GetPlayerPed(src)
    local distance = ent ~= 0 and ped ~= 0 and #(GetEntityCoords(ped) - GetEntityCoords(ent)) or nil
    ev.distance = distance and math.floor(distance) or nil
    if HelmRules.run('weaponDamageEvent', src, ev) then CancelEvent() return end
    if not isPlayer or isSelf then return end
    local weapon = u32(ev.weaponType)

    if AC.on('weapon_damage') then
        local damage = tonumber(ev.weaponDamage) or 0
        if ev.overrideDefaultDamage and damage > AC.opt('weapon_damage', 'maxDamage', 600) then
            if AC.flag(src, 'weapon_damage', ('hit a player for %d damage in one shot'):format(damage), { damage = damage, weapon = ev.weaponType }, 'high') then
                CancelEvent()
                return
            end
        end
    end

    if AC.on('damage_spam') and not AC.bypass(src, 'damage_spam') then
        local range = AC.opt('damage_spam', 'meleeRange', 15)
        if MELEE[weapon] and distance and distance > range then
            CancelEvent()
            AC.flag(src, 'damage_spam', ('hit a player with a melee weapon from %d m away'):format(math.floor(distance)), { distance = math.floor(distance) }, 'high')
            return
        end
        local now = GetGameTimer()
        local mine = victims[src] or {}
        victims[src] = mine
        mine[NetworkGetEntityOwner(ent)] = now
        local n = 0
        for v, at in pairs(mine) do
            if now - at > 5000 then mine[v] = nil else n = n + 1 end
        end
        if n >= AC.opt('damage_spam', 'victims', 6) then
            CancelEvent()
            victims[src] = {}
            AC.flag(src, 'damage_spam', ('hit %d different players within 5 seconds'):format(n), { victims = n }, 'high')
            return
        end
    end

    if AC.on('aim') and not MELEE[weapon] and (tonumber(ev.weaponDamage) or 0) > 0 then
        local a = aim[src] or { hits = 0, heads = 0 }
        aim[src] = a
        a.hits = a.hits + 1
        if ev.hitComponent == 20 then a.heads = a.heads + 1 end
        local need = AC.opt('aim', 'hits', 30)
        if a.hits >= need then
            local share = math.floor(a.heads / a.hits * 100)
            aim[src] = nil
            if share >= AC.opt('aim', 'headshots', 85) then
                AC.flag(src, 'aim', ('landed %d%% headshots over %d hits on players'):format(share, a.hits), { headshots = share, hits = a.hits }, 'medium')
            end
        end
    end
end)

guard('startProjectileEvent', function(src, ev)
    if HelmRules.run('startProjectileEvent', src, ev) then CancelEvent() return end
    if not AC.on('projectile') or AC.bypass(src, 'projectile') then return end
    local name = AC.lists().weapons[u32(ev.weaponHash)]
    if name then
        CancelEvent()
        AC.flag(src, 'projectile', ('fired a projectile from a blocked weapon (%s)'):format(name), { weapon = name }, 'high')
        return
    end
    local limit = AC.opt('projectile', 'maxPer10s', 25)
    local n = count(src, 'projectile', 10000)
    if n > limit then
        CancelEvent()
        if n == limit + 1 then AC.flag(src, 'projectile', ('fired more than %d projectiles in 10 seconds'):format(limit), { limit = limit }, 'high') end
    end
end)

guard('explosionEvent', function(src, ev)
    if HelmRules.run('explosionEvent', src, ev) then CancelEvent() return end
    if not AC.on('explosion') or AC.bypass(src, 'explosion') then return end
    local kind = tonumber(ev.explosionType) or -1
    local why
    if AC.lists().explosions[kind] then
        why = ('caused a blocked explosion (type %d)'):format(kind)
    elseif ev.isInvisible == true then
        why = ('caused an invisible explosion (type %d)'):format(kind)
    elseif (tonumber(ev.damageScale) or 1.0) > 1.0 then
        why = ('caused an explosion with %.1fx damage (type %d)'):format(tonumber(ev.damageScale), kind)
    end
    if why then
        CancelEvent()
        AC.flag(src, 'explosion', why, { explosionType = kind, damageScale = tonumber(ev.damageScale), pos = { x = math.floor(ev.posX or 0), y = math.floor(ev.posY or 0), z = math.floor(ev.posZ or 0) } }, 'high')
        return
    end
    local limit = AC.opt('explosion', 'maxPer10s', 10)
    local n = count(src, 'explosion', 10000)
    if n > limit then
        CancelEvent()
        if n == limit + 1 then AC.flag(src, 'explosion', ('caused more than %d explosions in 10 seconds'):format(limit), { limit = limit }, 'high') end
    end
end)

local function limited(event, module, what, default)
    guard(event, function(src, ev)
        if HelmRules.run(event, src, ev) then CancelEvent() return end
        if not AC.on(module) or AC.bypass(src, module) then return end
        local limit = AC.opt(module, 'maxPer10s', default)
        local n = count(src, module, 10000)
        if n > limit then
            CancelEvent()
            if n == limit + 1 then AC.flag(src, module, ('%s more than %d times in 10 seconds'):format(what, limit), { limit = limit }, 'medium') end
        end
    end)
end
limited('ptfxEvent', 'particles', 'played particle effects', 60)
limited('fireEvent', 'fire', 'started fires', 40)
limited('startNetworkSyncedSceneEvent', 'sync_scene', 'started synced scenes', 30)

guard('clearPedTasksEvent', function(src, ev)
    local _, isPlayer, isSelf = withTarget(src, ev, ev.pedId)
    if HelmRules.run('clearPedTasksEvent', src, ev) then CancelEvent() return end
    if isPlayer and not isSelf and AC.flag(src, 'clear_tasks', 'tried to cancel what another player was doing', nil, 'high') then
        CancelEvent()
    end
end)

guard('givePedScriptedTaskEvent', function(src, ev)
    local _, isPlayer, isSelf = withTarget(src, ev, ev.entityNetId)
    if HelmRules.run('givePedScriptedTaskEvent', src, ev) then CancelEvent() return end
    if isPlayer and not isSelf and AC.flag(src, 'ped_tasks', 'tried to control another player\'s character', { task = ev.taskId }, 'high') then
        CancelEvent()
    end
end)
