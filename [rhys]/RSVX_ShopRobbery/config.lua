Config = {}

Config.Debug = false
Config.Locale = 'en'

Config.AdminCommand = 'shoprobberyadmin'
Config.AdminAce = 'rsvx_shoprobbery.admin'
Config.AdminQbxPermissions = { 'admin', 'god' }

Config.Branding = {
    name = 'MIDNIGHT RP',
    subtitle = 'Shop Robbery',
    logo = 'img/logo.png',
    accent = '#9b4dff',
    accent2 = '#e0379e',
}

Config.Framework = 'qbx'
Config.Inventory = 'ox_inventory'

Config.Police = {
    jobs = { 'police' },
    jobTypes = { 'leo' },
    requireOnDuty = true,
}

Config.Dispatch = {
    system = 'vinewood-dispatch', -- vinewood-dispatch | builtin | ps-dispatch | cd_dispatch | event | none
    services = { 'police' },
    code = '10-90',
    title = 'Store Robbery',
    blip = { sprite = 156, colour = 27, scale = 1.1, time = 180 },
    shotsFiredChance = 100,
    shotsFiredCooldown = 30,
}

Config.Weapons = {
    groups = {
        GROUP_PISTOL = true,
        GROUP_SMG = true,
        GROUP_RIFLE = true,
        GROUP_SHOTGUN = true,
        GROUP_MG = true,
        GROUP_SNIPER = false,
        GROUP_MELEE = false,
        GROUP_STUNGUN = false,
    },
    whitelist = {},
    addonGroups = {}, -- e.g. WEAPON_GLOCK17 = 'GROUP_PISTOL'
    blacklist = { 'WEAPON_FLAREGUN', 'WEAPON_STUNGUN' },
}

Config.Intimidation = {
    tickMs = 250,
    heartbeatMs = 400,
    maxDistance = 9.0,
    graceMs = 900,
}

Config.Personalities = {
    calm = { label = 'Calm', weight = 40, speed = 1.0, decay = 1.0, refuseChance = 5, fleeChance = 3, panicChance = 10 },
    nervous = { label = 'Nervous', weight = 30, speed = 1.4, decay = 1.5, refuseChance = 0, fleeChance = 8, panicChance = 25 },
    stubborn = { label = 'Stubborn', weight = 20, speed = 0.7, decay = 0.8, refuseChance = 30, fleeChance = 2, panicChance = 15 },
    hero = { label = 'Hero', weight = 10, speed = 0.8, decay = 1.2, refuseChance = 15, fleeChance = 0, panicChance = 60 },
}

Config.Difficulty = {
    easy = { label = 'Easy', speed = 1.25, reward = 0.8 },
    normal = { label = 'Normal', speed = 1.0, reward = 1.0 },
    hard = { label = 'Hard', speed = 0.75, reward = 1.3 },
}

Config.Shopkeeper = {
    fearAnims = {
        { dict = 'missminuteman_1ig_2', clip = 'handsup_base', flag = 49 },
        { dict = 'random@mugging3', clip = 'handsup_standing_base', flag = 49 },
        { dict = 'mp_am_hold_up', clip = 'handsup_base', flag = 49 },
    },
    cowerAnim = { dict = 'anim@heists@ornate_bank@hostages@hit', clip = 'hit_loop_ped_b', flag = 1 },
    speech = {
        threatened = { 'GENERIC_FRIGHTENED_HIGH', 'GENERIC_SHOCKED_HIGH' },
        comply = { 'GENERIC_FRIGHTENED_MED', 'APOLOGY_NO_TROUBLE' },
        refuse = { 'GENERIC_INSULT_HIGH', 'GENERIC_CURSE_HIGH' },
        flee = { 'GENERIC_FRIGHTENED_HIGH' },
    },
    speechParams = 'SPEECH_PARAMS_FORCE_SHOUTED',
    customAudio = false, -- true plays web/dist/sounds/<event>.ogg instead of GTA speech
    revealMethod = 'both', -- subtitle | notify | both
    spawnRadius = 60.0,
    despawnRadius = 90.0,
}

Config.Participants = {
    radius = 25.0,
    requireInZone = true,
    allowedJobsBlocked = { 'police', 'ambulance' },
    maxParticipants = 4,
    lateJoin = true,
    abandonSeconds = 90,
}

Config.Safe = {
    maxAttempts = 3,
    lockoutSeconds = 120,
    defaultLength = 4,
    openDuration = 6000,
    collectDuration = 5000,
    defaultModel = `p_v_43_safe_s`,
    openAnim = { dict = 'mini@safe_cracking', clip = 'dial_turn_anti_fast_1', flag = 1 },
    collectAnim = { dict = 'anim@heists@ornate_bank@grab_cash', clip = 'grab', flag = 1 },
}

Config.Register = {
    defaultModel = `prop_till_01`,
    defaultDuration = 12000,
    anim = { dict = 'oddjobs@shop_robbery@rob_till', clip = 'loop', flag = 1 },
    openAnim = { dict = 'oddjobs@shop_robbery@rob_till', clip = 'enter', duration = 1200 },
}

Config.CashReward = {
    as = 'money', -- money | item
    account = 'cash',
    item = 'markedbills',
}

Config.Security = {
    rateLimit = { window = 2000, max = 12 },
    interactDistance = 2.5,
    tokenTtl = 60,
    kickOnSevereExploit = false,
}

Config.Defaults = {
    difficulty = 'normal',
    minPolice = 4,
    cooldown = 1800,
    robberyDuration = 600,
    dispatchChance = 75,
    dispatchDelay = 15,
    silentAlarm = true,
    intimidationMin = 10,
    intimidationMax = 30,
    intimidationSpeed = 6.0,
    intimidationDecay = 8.0,
    requireLos = true,
    personality = 'random',
}

Config.Optional = {
    panicButton = true,
    webhook = '',
    webhookName = 'RSVX Shop Robbery',
}

Config.SeedExample = true
