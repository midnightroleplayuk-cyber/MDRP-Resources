lib.locale()

local ready = false

local example = {
    id = 'innocence_247',
    label = '24/7 Innocence Boulevard',
    enabled = true,
    type = 'convenience',
    blip = { enabled = false, sprite = 52, colour = 27, scale = 0.7 },
    ped = { model = 'mp_m_shopkeep_01', coords = { x = 24.47, y = -1346.62, z = 29.5, w = 271.66 } },
    zone = { type = 'box', coords = { x = 28.5, y = -1342.8, z = 29.5 }, size = { x = 15.0, y = 14.0, z = 5.0 }, rotation = 0.0 },
    settings = {},
    registers = {
        { coords = { x = 24.95, y = -1344.95, z = 29.5, w = 270.0 }, model = 'prop_till_01', spawn = false, lootTable = 'register_default', duration = 12000 },
        { coords = { x = 24.95, y = -1347.3, z = 29.5, w = 270.0 }, model = 'prop_till_01', spawn = false, lootTable = 'register_default', duration = 12000 },
    },
    safes = {
        { coords = { x = 28.25, y = -1338.6, z = 29.5, w = 0.0 }, model = 'p_v_43_safe_s', spawn = false, comboLength = 4, lootTable = 'safe_default' },
    },
}

local function seed()
    if not Config.SeedExample or DB.getSetting('seeded') then return end
    local clean, err = Admin.sanitize(example)
    if clean and DB.saveLocation(clean) then
        print(('[%s] seeded example location %s'):format(RESOURCE, clean.id))
    elseif err then
        print(('[%s] example seed skipped: %s'):format(RESOURCE, err))
    end
    DB.setSetting('seeded', 1)
end

CreateThread(function()
    DB.migrate()
    LootTables = DB.loadLoot()
    seed()
    DB.closeInterrupted()
    EmergencyDisabled = DB.getSetting('emergency_disable') == '1'
    PoliceOverride = tonumber(DB.getSetting('police_override')) or -1
    Locations = DB.loadLocations()
    for id in pairs(Locations) do States.init(id) end
    Cooldowns.restore(DB.loadCooldowns())
    ready = true
    States.syncClients()
    local n = 0
    for _ in pairs(Locations) do n = n + 1 end
    print(('[%s] loaded %d robbery location(s)%s'):format(RESOURCE, n, EmergencyDisabled and ' - EMERGENCY DISABLE ACTIVE' or ''))
end)

lib.callback.register('rsvx_sr:getLocations', function()
    while not ready do Wait(100) end
    return States.publicAll()
end)

AddEventHandler('playerDropped', function()
    Robbery.dropPlayer(source)
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= RESOURCE then return end
    for id, rt in pairs(Runtime) do
        if States.isBusy(id) then DB.historyEnd(rt.historyId, 'INTERRUPTED', {}, rt.payout) end
        Shopkeeper.despawn(id)
        GlobalState['rsvx_sr:' .. id] = nil
    end
end)

exports('GetLocationState', function(id) return States.get(id) end)
exports('IsRobberyActive', function(id) return States.isBusy(id) end)
exports('GetLocations', function() return States.publicAll() end)
exports('ResetLocation', function(id) Robbery.resetLocation(id) end)
exports('IsEmergencyDisabled', function() return EmergencyDisabled end)
