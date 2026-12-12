Config = {}

Config.Debug = true
Config.DebugZones = false -- draw ox_target zone outlines
Config.Locale = 'en'

-- Each key is a framework job name. Add more for multiple brigades.
Config.Departments = {
    fire = { label = 'Midnight Fire & Rescue', short = 'MFR', refPrefix = 'MFR', colour = '#de020f' },
}

Config.CallsignFormat = 'F%03d'

Config.Resources = {
    fuel = 'lc_fuel',
    keys = 'qbx_vehiclekeys',
    appearance = 'illenium-appearance',
    voice = 'pma-voice',
}

Config.Keys = {
    mdt = 'F6', -- incident command menu
    nozzle = 'G',
    foam = 'H',
    distress = 'K',
    status = 'F7',
}

Config.Radio = {
    enabled = true,
    autoJoin = true,
    restricted = { 401, 402, 403, 404 },
    names = { [401] = 'MFR Main', [402] = 'Fireground 1', [403] = 'Fireground 2', [404] = 'Command' },
}

Config.Fire = {
    tickMs = 4000,
    renderDistance = 180.0,
    maxIncidents = 6,
    maxFires = 24,
    spreadMin = 3.5,
    spreadMax = 8.0,
    maxRadius = 45.0,
    knockdownRate = 0.15,   -- how fast agents knock fire down (1.0 = old, very fast). A full fire under one jet takes ~40s
    dampingRate = 0.35,     -- how fast smouldering spots are damped down
    extinguisherRate = 0.6, -- extinguishers relative to hoses: good for small fires, poor on big ones
    reigniteSeconds = 90,
    reigniteChance = 0.35,
    heatRadius = 3.5,
    heatDamage = 6,
    ignitePlayers = true, -- standing in the flames without PPE sets you alight
    igniteAt = 0.8,
    smokeRadius = 14.0,
    smokeDamage = 2,
    integrityDecay = 0.6,
    collapseAt = 25,
    saveIntervalMs = 30000,
    weather = { RAIN = 0.55, THUNDER = 0.45, CLEARING = 0.8, SNOW = 0.6, XMAS = 0.6, BLIZZARD = 0.5, FOGGY = 0.9, EXTRASUNNY = 1.25, CLEAR = 1.1 },
}

-- Reads weather from common sync scripts; return an uppercase weather type.
Config.GetWeather = function()
    local w = GlobalState.weather
    if type(w) == 'table' then return (w.weather or 'CLEAR'):upper() end
    if type(w) == 'string' then return w:upper() end
    return 'CLEAR'
end

Config.Ptfx = {
    fire = { 'core', 'ent_ray_heli_aprtmnt_l_fire' },
    smoke = { 'core', 'ent_amb_smoke_foundry' },
    smoulder = { 'core', 'ent_amb_smoke_general' },
    water = { 'core', 'water_cannon_jet' },
    spray = { 'core', 'water_cannon_spray' },
    foam = { 'core', 'water_cannon_spray' },
    co2 = { 'core', 'ent_sht_steam' },
    powder = { 'core', 'ent_sht_steam' },
    collapse = { 'core', 'ent_dst_rocks' },
    jetRotation = vec3(0.0, 0.0, 0.0),
}

-- 1.0 = full knockdown power, 0 = useless, negative = makes it worse
Config.Effectiveness = {
    water  = { ordinary = 1.0, liquid = -0.4, electrical = 0.0, gas = 0.4, vehicle = 0.8, metal = -0.3 },
    foam   = { ordinary = 0.8, liquid = 1.25, electrical = 0.0, gas = 0.4, vehicle = 1.0, metal = 0.1 },
    co2    = { ordinary = 0.3, liquid = 0.7, electrical = 1.1, gas = 0.6, vehicle = 0.5, metal = 0.0 },
    powder = { ordinary = 0.7, liquid = 0.9, electrical = 0.9, gas = 0.9, vehicle = 0.8, metal = 1.0 },
}
Config.Conductive = { water = true, foam = true }

Config.Nozzle = {
    order = { 'jet', 'spray', 'fog' },
    jet = { label = 'Straight jet', range = 32.0, radius = 2.5, power = 1.0 },
    spray = { label = 'Spray', range = 16.0, radius = 4.5, power = 1.25 },
    fog = { label = 'Fog pattern', range = 8.0, radius = 6.5, power = 1.1 },
}

Config.Water = {
    litresPerSecond = 8.0,
    foamPerSecond = 1.5,
    hydrantRefillPerSecond = 30.0,
    stationRefillPerSecond = 120.0,
    nominalPressure = 7.0,
    lossPerMetre = 0.025,
    minPressure = 1.5,
    -- Every base-game hydrant. More models and placed hydrant points (UK pillar/underground hydrants, MLOs) are added in /fireadmin.
    hydrantModels = { 'prop_fire_hydrant_1', 'prop_fire_hydrant_2', 'prop_fire_hydrant_2_l1', 'prop_fire_hydrant_3', 'prop_fire_hydrant_4', 'prop_fire_hydrant_1_l1' },
    hydrantFeedLength = 60.0,
    -- Side outlet on a pillar hydrant, from the model's base. The side nearest the appliance is used.
    hydrantOutlet = vec3(0.19, 0.0, 0.42),
    -- Tanker to appliance transfer
    transferPerSecond = 60.0,
    transferLength = 45.0,
    -- Pump panel limits (bar)
    maxPumpPressure = 15.0,
    foamRatios = { 1, 3, 6 },
}

-- Foam / powder left on the ground where it lands.
Config.Decals = {
    agents = { foam = 1040, powder = 1040 }, -- GTA decal type (1040 = fire extinguisher foam)
    everyMs = 600,
    seconds = 180,
    size = { jet = 1.2, spray = 2.2, fog = 3.0, default = 1.4 },
}

Config.Hoses = {
    reel = { label = 'Hose reel', length = 60.0, flow = 0.6, foam = false, usesLength = false },
    main = { label = '45mm main line', length = 75.0, flow = 1.0, foam = true, usesLength = true },
    hp = { label = '70mm high-pressure line', length = 100.0, flow = 1.5, foam = true, usesLength = true },
}

Config.BA = {
    item = 'ba_set',
    capacity = 300,
    whistle = 55,
    consumptionPerMin = 10.0,
    exertionMultiplier = 1.6,
    enforceZones = true,
    blockEntry = false,
    autoDistressSeconds = 30,
    ecoRadius = 4.0,
    -- Optional clothing changes on top of the BA set prop, e.g. { component = 8, drawable = 0, texture = 0 }
    clothing = { male = {}, female = {} },
}

Config.Casualty = {
    models = { 'a_m_m_business_01', 'a_f_y_business_02', 'a_m_y_genstreet_01', 'a_f_m_bevhills_01', 'a_m_m_farmer_01' },
    decayPerMin = 4.0,
    fireDecayPerMin = 10.0,
    spawnDistance = 200.0,
    safeDistance = 25.0,
    rescuersRequired = 2,
}

Config.Dispatch = {
    autoEnabled = true,
    autoMinutes = { 12, 25 },
    minOnDuty = 2,
    maxActive = 4,
    arriveDistance = 60.0,
    publicReportCooldown = 120,
    publicCommand = false, -- Vinewood Dispatch /999 calls create incidents; set a command name to also allow /reportfire
    blipSprite = 436,
    blipColour = 1,
    applianceTrackMs = 5000,
    statuses = {
        mobile = { label = 'Mobile', colour = '#f59e0b' },
        on_scene = { label = 'On scene', colour = '#ef4444' },
        dealing = { label = 'Dealing', colour = '#dc2626' },
        available = { label = 'Available', colour = '#22c55e' },
        returning = { label = 'Returning', colour = '#3b82f6' },
        unavailable = { label = 'Unavailable', colour = '#6b7280' },
    },
}

-- Vinewood Dispatch (resource 'vinewood-dispatch'). Police and ambulance requests also go through it.
Config.Vinewood = {
    resource = 'vinewood-dispatch',
    code = 'FIRE',
    blip = { sprite = 436, colour = 1, scale = 1.0 },
    -- true: Vinewood fire alerts from other sources (calls, vehicle fires) also spawn a fire at the caller's position.
    linkIncoming = false,
    -- First keyword found in the alert title/description picks the incident type.
    incomingTypes = {
        { match = { 'vehicle', 'car fire', 'van', 'lorry', 'bike' }, type = 'vehicle' },
        { match = { 'rtc', 'collision', 'crash', 'trapped' }, type = 'rtc' },
        { match = { 'grass', 'wildfire', 'brush', 'field' }, type = 'grass' },
        { match = { 'bin' }, type = 'bin' },
        { match = { 'gas' }, type = 'gas_leak' },
        { match = { 'water', 'drowning', 'river', 'lake' }, type = 'water_rescue' },
        { match = { 'shop', 'store', 'business', 'office' }, type = 'commercial' },
    },
    defaultType = 'domestic',
    notes = true, -- status changes, requests and closure are added as notes on the alert
}

-- Apex Banking (resource 'apex_banking'). Personal pay goes into the player's Qbox bank account.
Config.Pay = {
    enabled = true,
    minMinutesOnScene = 2,       -- must have been in attendance this long
    individual = 250,            -- per closed incident, per firefighter in attendance
    perSeverity = 75,            -- added per severity level (1-5)
    commanderBonus = 150,
    knockdownPool = 300,         -- split between crews by how much fire each of them put out
    types = { rtc = 300, highrise = 450, chemical = 400, aircraft = 450 }, -- overrides `individual` by incident type
    fundFromSociety = false,     -- true: crew pay is taken from the department account; nobody is paid if it is short
    societyIncome = 500,         -- paid into the department account per closed incident (0 to disable)
}
Config.Banking = {
    resource = 'apex_banking',
}

-- Station turnout alarm: tones, flashing lights and a turnout timer at the station nearest the incident.
Config.Alarms = {
    enabled = true,
    hearDistance = 90.0,
    seconds = 25,
    lightColour = { 255, 30, 20 },
    turnoutTarget = 120, -- seconds; turnout time is logged on the incident
}

-- Explosions in the world open fire incidents.
Config.Explosions = {
    enabled = true,
    cooldown = 60, -- seconds between incidents from explosions
    -- explosion type id = incident type
    types = { [3] = 'domestic', [7] = 'vehicle', [8] = 'aircraft', [9] = 'fuel_station', [10] = 'vehicle', [12] = 'industrial', [15] = 'marine', [17] = 'vehicle', [37] = 'vehicle' },
}

Config.Integrations = {
    police = { jobs = { 'police' }, label = 'Police', service = 'police' },
    ambulance = { jobs = { 'ambulance' }, label = 'Ambulance Service', service = 'ambulance' },
    -- Fired on every incident create/update/close. Hook your control room here.
    onIncident = function(event, incident) end,
}

Config.Security = {
    kickOnExploit = false,
    logToConsole = true,
}

Config.Admin = {
    group = 'group.admin',      -- principal allowed to use the admin commands (/fireincident etc.)
    ace = 'rsvx_fire.admin',    -- permission checked for /fireadmin and /fireeditor; anyone with the `command` ace (Qbox admins) also passes
}
