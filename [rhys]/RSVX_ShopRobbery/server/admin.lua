Admin = {}

local function num(v, min, max, default)
    v = tonumber(v)
    if not v or v ~= v then return default end
    return math.min(max, math.max(min, v))
end

local function vec(t, withW)
    if type(t) ~= 'table' then return nil end
    local x, y, z = tonumber(t.x), tonumber(t.y), tonumber(t.z)
    if not x or not y or not z or math.abs(x) > 20000 or math.abs(y) > 20000 or math.abs(z) > 3000 then return nil end
    local out = { x = Utils.round(x, 3), y = Utils.round(y, 3), z = Utils.round(z, 3) }
    if withW then out.w = Utils.round(tonumber(t.w) or 0.0, 2) end
    return out
end

local function str(v, max)
    if type(v) ~= 'string' then return nil end
    v = v:gsub('^%s+', ''):gsub('%s+$', '')
    if v == '' or #v > (max or 64) then return nil end
    return v
end

function Admin.sanitize(def)
    if type(def) ~= 'table' then return nil, 'invalid payload' end
    if not Utils.validId(def.id) then return nil, 'id must be letters, numbers, _ or - (max 48)' end
    local label = str(def.label, 100)
    if not label then return nil, 'name is required' end
    local ped = type(def.ped) == 'table' and def.ped or {}
    local pedCoords = vec(ped.coords, true)
    local pedModel = str(ped.model, 64)
    if not pedCoords or not pedModel then return nil, 'shopkeeper model and position are required' end
    local zone = type(def.zone) == 'table' and def.zone or {}
    local cleanZone
    if zone.type == 'sphere' then
        local c = vec(zone.coords)
        if not c then return nil, 'zone centre required' end
        cleanZone = { type = 'sphere', coords = c, radius = num(zone.radius, 1, 100, 10) }
    elseif zone.type == 'box' then
        local c = vec(zone.coords)
        if not c then return nil, 'zone centre required' end
        local s = type(zone.size) == 'table' and zone.size or {}
        cleanZone = { type = 'box', coords = c, rotation = num(zone.rotation, -360, 360, 0),
            size = { x = num(s.x, 1, 200, 10), y = num(s.y, 1, 200, 10), z = num(s.z, 1, 50, 4) } }
    elseif zone.type == 'poly' then
        local pts = {}
        for _, p in ipairs(type(zone.points) == 'table' and zone.points or {}) do
            local v = vec(p)
            if v then pts[#pts + 1] = v end
        end
        if #pts < 3 or #pts > 64 then return nil, 'polygon zones need 3 to 64 points' end
        cleanZone = { type = 'poly', points = pts, thickness = num(zone.thickness, 1, 50, 4) }
    else
        return nil, 'zone type must be box, sphere or poly'
    end
    if not Utils.inZone(cleanZone, Utils.vec3(pedCoords)) then return nil, 'shopkeeper must stand inside the robbery zone' end

    local s = type(def.settings) == 'table' and def.settings or {}
    local d = Config.Defaults
    local groups = {}
    for _, g in ipairs(type(s.weaponGroups) == 'table' and s.weaponGroups or {}) do
        if Config.Weapons.groups[g] ~= nil then groups[#groups + 1] = g end
    end
    local settings = {
        difficulty = Config.Difficulty[s.difficulty] and s.difficulty or d.difficulty,
        minPolice = math.floor(num(s.minPolice, 0, 50, d.minPolice)),
        cooldown = math.floor(num(s.cooldown, 30, 86400, d.cooldown)),
        robberyDuration = math.floor(num(s.robberyDuration, 60, 7200, d.robberyDuration)),
        dispatchChance = math.floor(num(s.dispatchChance, 0, 100, d.dispatchChance)),
        dispatchDelay = math.floor(num(s.dispatchDelay, 0, 600, d.dispatchDelay)),
        silentAlarm = s.silentAlarm ~= false,
        intimidationMin = num(s.intimidationMin, 1, 300, d.intimidationMin),
        intimidationMax = num(s.intimidationMax, 1, 600, d.intimidationMax),
        intimidationSpeed = num(s.intimidationSpeed, 0.5, 100, d.intimidationSpeed),
        intimidationDecay = num(s.intimidationDecay, 0, 100, d.intimidationDecay),
        requireLos = s.requireLos ~= false,
        personality = (s.personality == 'random' or Config.Personalities[s.personality]) and s.personality or d.personality,
        weaponGroups = groups,
    }
    if settings.intimidationMax < settings.intimidationMin then
        settings.intimidationMax = settings.intimidationMin
    end

    local registers, safes = {}, {}
    for _, r in ipairs(type(def.registers) == 'table' and def.registers or {}) do
        local c = vec(r.coords, true)
        if not c then return nil, 'register position missing' end
        local loot = LootTables[r.lootTable] and r.lootTable or 'register_default'
        registers[#registers + 1] = { coords = c, model = str(r.model, 64), spawn = r.spawn == true and str(r.model, 64) ~= nil,
            lootTable = loot, duration = math.floor(num(r.duration, 2000, 60000, Config.Register.defaultDuration)) }
    end
    for _, sf in ipairs(type(def.safes) == 'table' and def.safes or {}) do
        local c = vec(sf.coords, true)
        if not c then return nil, 'safe position missing' end
        local loot = LootTables[sf.lootTable] and sf.lootTable or 'safe_default'
        safes[#safes + 1] = { coords = c, model = str(sf.model, 64), spawn = sf.spawn == true and str(sf.model, 64) ~= nil,
            comboLength = math.floor(num(sf.comboLength, 4, 6, Config.Safe.defaultLength)), lootTable = loot }
    end
    if #registers == 0 and #safes == 0 then return nil, 'add at least one register or safe' end
    if #registers > 16 or #safes > 8 then return nil, 'too many registers or safes' end

    local blip = type(def.blip) == 'table' and def.blip or {}

    local anim
    if type(ped.anim) == 'table' and str(ped.anim.dict, 96) and str(ped.anim.clip, 96) then
        anim = { dict = str(ped.anim.dict, 96), clip = str(ped.anim.clip, 96) }
    end

    return {
        id = def.id,
        label = label,
        enabled = def.enabled ~= false,
        type = str(def.type, 32) or 'convenience',
        blip = { enabled = blip.enabled == true, sprite = math.floor(num(blip.sprite, 1, 900, 52)),
            colour = math.floor(num(blip.colour, 0, 85, 27)), scale = num(blip.scale, 0.3, 2.0, 0.7) },
        ped = { model = pedModel, coords = pedCoords, anim = anim, scenario = not anim and str(ped.scenario, 64) or nil },
        zone = cleanZone,
        settings = settings,
        registers = registers,
        safes = safes,
    }
end

local function guard(src)
    if not Bridge.isAdmin(src) then
        Security.flag(src, 'admin callback without permission', { severe = true })
        return false
    end
    return true
end

local function log(src, action, target, details)
    DB.adminLog(Bridge.identifier(src), Bridge.name(src), action, target, details)
    Webhook.send('Admin: ' .. action, ('**%s** -> %s'):format(Bridge.name(src), target or '-'), 15844367)
end

local function summary()
    local list, stats = {}, { total = 0, active = 0, cooldown = 0, disabled = 0 }
    for id, loc in pairs(Locations) do
        if not loc.test then
            local rt = Runtime[id] or {}
            stats.total = stats.total + 1
            if States.isBusy(id) then stats.active = stats.active + 1 end
            if rt.state == States.COOLDOWN then stats.cooldown = stats.cooldown + 1 end
            if rt.state == States.DISABLED then stats.disabled = stats.disabled + 1 end
            local parts = {}
            for _, p in pairs(rt.participants or {}) do parts[#parts + 1] = p.name end
            list[#list + 1] = {
                id = id, label = loc.label, type = loc.type, enabled = loc.enabled, state = rt.state,
                cooldown = Cooldowns.remaining(id), progress = rt.progress and Utils.round(rt.progress, 0) or 0,
                registers = #loc.registers, safes = #loc.safes, difficulty = loc.settings.difficulty,
                participants = parts, minPolice = loc.settings.minPolice,
                coords = loc.ped.coords,
            }
        end
    end
    table.sort(list, function(a, b) return a.label < b.label end)
    return { locations = list, stats = stats, emergency = EmergencyDisabled, police = Bridge.policeCount(), policeOverride = PoliceOverride }
end

lib.addCommand(Config.AdminCommand, { help = 'Open the shop robbery administration panel' }, function(src)
    if not Bridge.isAdmin(src) then
        Bridge.notify(src, locale('no_permission'), 'error')
        return
    end
    TriggerClientEvent('rsvx_sr:admin:open', src)
end)

lib.callback.register('rsvx_sr:admin:bootstrap', function(src)
    if not guard(src) then return false end
    local groups = {}
    for g in pairs(Config.Weapons.groups) do groups[#groups + 1] = g end
    table.sort(groups)
    local loot = {}
    for name, l in pairs(LootTables) do loot[#loot + 1] = { name = name, label = l.label, data = l.data } end
    table.sort(loot, function(a, b) return a.name < b.name end)
    local pers, diff = {}, {}
    for k, v in pairs(Config.Personalities) do pers[#pers + 1] = { key = k, label = v.label } end
    for k, v in pairs(Config.Difficulty) do diff[#diff + 1] = { key = k, label = v.label } end
    return {
        summary = summary(),
        loot = loot,
        items = Bridge.itemList(),
        weaponGroups = groups,
        personalities = pers,
        difficulties = diff,
        defaults = Config.Defaults,
        registerModel = Config.Register.defaultModel,
        safeModel = Config.Safe.defaultModel,
        safeLength = Config.Safe.defaultLength,
        registerDuration = Config.Register.defaultDuration,
    }
end)

lib.callback.register('rsvx_sr:admin:summary', function(src)
    if not guard(src) then return false end
    return summary()
end)

lib.callback.register('rsvx_sr:admin:getLocation', function(src, id)
    if not guard(src) then return false end
    local loc = Locations[id]
    if not loc or loc.test then return false end
    local copy = Utils.deepcopy(loc)
    copy.test, copy.testAdmin = nil, nil
    return copy
end)

local function apply(id, clean)
    local wasBusy = Runtime[id] and States.isBusy(id)
    if wasBusy then Robbery.forceEnd(id, 'location edited') end
    Locations[id] = clean
    if Runtime[id] then
        local cd = Runtime[id].cooldownEnds
        Robbery.resetLocation(id)
        if cd and cd > os.time() and Runtime[id].state ~= States.DISABLED then
            Cooldowns.restore({ [id] = cd })
        end
    else
        States.init(id)
    end
    States.syncClients()
end

lib.callback.register('rsvx_sr:admin:saveLocation', function(src, def, isNew)
    if not guard(src) then return false end
    local clean, err = Admin.sanitize(def)
    if not clean then return false, err end
    if isNew and Locations[clean.id] then return false, 'a location with that id already exists' end
    if not DB.saveLocation(clean) then return false, 'database write failed' end
    apply(clean.id, clean)
    log(src, isNew and 'create' or 'edit', clean.id, { label = clean.label })
    return true
end)

lib.callback.register('rsvx_sr:admin:deleteLocation', function(src, id)
    if not guard(src) or not Locations[id] or Locations[id].test then return false end
    if States.isBusy(id) then Robbery.forceEnd(id, 'deleted') end
    DB.deleteLocation(id)
    States.remove(id)
    Locations[id] = nil
    States.syncClients()
    log(src, 'delete', id)
    return true
end)

lib.callback.register('rsvx_sr:admin:duplicate', function(src, id, newId, newLabel)
    if not guard(src) or not Locations[id] then return false end
    local def = Utils.deepcopy(Locations[id])
    def.id, def.label, def.enabled = newId, newLabel, false
    local clean, err = Admin.sanitize(def)
    if not clean then return false, err end
    if Locations[clean.id] then return false, 'a location with that id already exists' end
    if not DB.saveLocation(clean) then return false, 'database write failed' end
    apply(clean.id, clean)
    log(src, 'duplicate', clean.id, { from = id })
    return true
end)

lib.callback.register('rsvx_sr:admin:teleport', function(src, id)
    if not guard(src) or not Locations[id] then return false end
    local c = Locations[id].ped.coords
    local ped = GetPlayerPed(src)
    local h = c.w or 0.0
    local x, y = c.x - math.sin(math.rad(-h)) * 2.5, c.y + math.cos(math.rad(-h)) * 2.5
    SetEntityCoords(ped, x, y, c.z, false, false, false, false)
    log(src, 'teleport', id)
    return true
end)

lib.callback.register('rsvx_sr:admin:reset', function(src, id)
    if not guard(src) or not Locations[id] then return false end
    local rt = Runtime[id]
    if rt and States.isBusy(id) then DB.historyEnd(rt.historyId, 'RESET', {}, rt.payout) end
    Robbery.resetLocation(id)
    log(src, 'reset', id)
    return true
end)

lib.callback.register('rsvx_sr:admin:forceEnd', function(src, id)
    if not guard(src) or not Locations[id] or not States.isBusy(id) then return false end
    Robbery.forceEnd(id, 'admin')
    log(src, 'force_end', id)
    return true
end)

lib.callback.register('rsvx_sr:admin:setEnabled', function(src, id, enabled)
    if not guard(src) or not Locations[id] then return false end
    enabled = enabled == true
    Locations[id].enabled = enabled
    DB.setEnabled(id, enabled)
    if not enabled then
        if States.isBusy(id) then Robbery.forceEnd(id, 'disabled') end
        Shopkeeper.despawn(id)
        States.set(id, States.DISABLED, true)
    else
        local cd = Runtime[id].cooldownEnds
        Robbery.resetLocation(id)
        if cd > os.time() then Cooldowns.restore({ [id] = cd }) end
    end
    log(src, enabled and 'enable' or 'disable', id)
    return true
end)

lib.callback.register('rsvx_sr:admin:emergency', function(src, active)
    if not guard(src) then return false end
    EmergencyDisabled = active == true
    DB.setSetting('emergency_disable', EmergencyDisabled and 1 or 0)
    for id, loc in pairs(Locations) do
        if not loc.test then
            if EmergencyDisabled then
                if States.isBusy(id) then Robbery.forceEnd(id, 'emergency') end
                States.set(id, States.DISABLED, true)
            elseif loc.enabled then
                local cd = Runtime[id].cooldownEnds
                Robbery.resetLocation(id)
                if cd > os.time() then Cooldowns.restore({ [id] = cd }) end
            end
        end
    end
    log(src, EmergencyDisabled and 'emergency_on' or 'emergency_off', nil)
    return true
end)

lib.callback.register('rsvx_sr:admin:policeOverride', function(src, value)
    if not guard(src) then return false end
    value = tonumber(value)
    PoliceOverride = value and math.floor(math.min(50, math.max(0, value))) or -1
    DB.setSetting('police_override', PoliceOverride)
    log(src, 'police_override', nil, { value = PoliceOverride })
    return true
end)

lib.callback.register('rsvx_sr:admin:saveLoot', function(src, name, label, data)
    if not guard(src) then return false end
    if not Utils.validId(name) then return false, 'loot table id must be letters, numbers, _ or -' end
    label = str(label, 100) or name
    local clean, err = Rewards.validate(data)
    if not clean then return false, err end
    DB.saveLoot(name, label, clean)
    LootTables[name] = { label = label, data = clean }
    log(src, 'loot_save', name, clean)
    return true
end)

lib.callback.register('rsvx_sr:admin:deleteLoot', function(src, name)
    if not guard(src) or not LootTables[name] then return false end
    if name == 'register_default' or name == 'safe_default' then return false, 'default loot tables cannot be deleted' end
    for _, loc in pairs(Locations) do
        for _, r in ipairs(loc.registers) do if r.lootTable == name then return false, ('in use by %s'):format(loc.id) end end
        for _, s in ipairs(loc.safes) do if s.lootTable == name then return false, ('in use by %s'):format(loc.id) end end
    end
    DB.deleteLoot(name)
    LootTables[name] = nil
    log(src, 'loot_delete', name)
    return true
end)

lib.callback.register('rsvx_sr:admin:export', function(src, id)
    if not guard(src) then return false end
    local out = {}
    for lid, loc in pairs(Locations) do
        if not loc.test and (not id or id == lid) then
            local c = Utils.deepcopy(loc)
            out[#out + 1] = c
        end
    end
    log(src, 'export', id or 'all')
    return json.encode({ version = SCHEMA_VERSION, locations = out }, { indent = true })
end)

lib.callback.register('rsvx_sr:admin:import', function(src, raw, overwrite)
    if not guard(src) then return false end
    if type(raw) ~= 'string' or #raw > 512000 then return false, 'invalid JSON' end
    local ok, data = pcall(json.decode, raw)
    if not ok or type(data) ~= 'table' then return false, 'invalid JSON' end
    local list = data.locations or (data.id and { data }) or data
    local imported, skipped, errors = 0, 0, {}
    for _, def in ipairs(list) do
        local clean, err = Admin.sanitize(def)
        if not clean then
            errors[#errors + 1] = ('%s: %s'):format(tostring(def.id), err)
        elseif Locations[clean.id] and not overwrite then
            skipped = skipped + 1
        elseif DB.saveLocation(clean) then
            apply(clean.id, clean)
            imported = imported + 1
        end
    end
    log(src, 'import', nil, { imported = imported, skipped = skipped, errors = errors })
    return true, { imported = imported, skipped = skipped, errors = errors }
end)

lib.callback.register('rsvx_sr:admin:history', function(src, id)
    if not guard(src) then return false end
    return DB.history(100, id)
end)

lib.callback.register('rsvx_sr:admin:audit', function(src)
    if not guard(src) then return false end
    return DB.adminLogs(150)
end)

local tests = {}

function Admin.endTest(src, completed)
    local id = tests[src]
    if not id then return end
    tests[src] = nil
    if Locations[id] then
        States.remove(id)
        Locations[id] = nil
        States.syncClients()
    end
    if GetPlayerPed(src) ~= 0 then
        TriggerClientEvent('rsvx_sr:admin:testEnded', src, completed)
    end
end

lib.callback.register('rsvx_sr:admin:startTest', function(src, def)
    if not guard(src) then return false end
    if tests[src] then Admin.endTest(src) end
    if type(def) ~= 'table' then return false, 'invalid payload' end
    def.id = 'test_' .. src
    local clean, err = Admin.sanitize(def)
    if not clean then return false, err end
    clean.enabled = true
    clean.test, clean.testAdmin = true, src
    clean.label = clean.label .. ' (TEST)'
    clean.settings.cooldown = 30
    Locations[clean.id] = clean
    tests[src] = clean.id
    States.init(clean.id)
    States.syncClients()
    log(src, 'test_start', clean.id)
    return true
end)

lib.callback.register('rsvx_sr:admin:endTest', function(src)
    if not guard(src) then return false end
    Admin.endTest(src)
    return true
end)

AddEventHandler('playerDropped', function()
    Admin.endTest(source)
end)
