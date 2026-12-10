Config = {}

-- Prints extra information to the console (F8 and server). Leave off on live.
Config.Debug = false

-- 'auto' | 'qbox' | 'qbcore' | 'esx'
Config.Framework = 'qbox'

Config.Database = {
    -- Creates the rsvx_* tables on start if they are missing.
    autoInstall = true,
    -- Framework ownership tables. Only change these if your server renamed them.
    tables = {
        qb = 'player_vehicles',
        esx = 'owned_vehicles',
    },
}

-- ---------------------------------------------------------------------------
-- Interaction
-- ---------------------------------------------------------------------------
Config.Interaction = {
    -- 'textui' (marker + 3D text + key) | 'ox_target' | 'qb-target'
    system = 'textui',
    -- How close you need to be on foot to open a garage.
    distance = 2.5,
    -- How far away markers and 3D text start drawing.
    drawDistance = 20.0,
    -- Draw the floating text above the access point (textui mode).
    text3d = true,
    -- Default keys. Players can rebind both in Settings > Key Bindings > FiveM.
    keybinds = {
        open = 'E',
        store = 'E',
    },
    -- Chat commands. Set to false to disable one.
    commands = {
        open = 'garage',
        store = 'storevehicle',
    },
}

-- 'auto' | 'ox_lib' | 'framework' | 'chat'
Config.Notify = 'auto'

-- 'auto' picks the first one running out of:
-- ox_fuel, lc_fuel, LegacyFuel, cdn-fuel, ps-fuel, qb-fuel, lj-fuel. Falls back to the GTA native.
-- You can also name the resource directly, or use 'native'.
Config.Fuel = 'auto'

-- 'auto' picks the first one running out of:
-- Renewed-Vehiclekeys, qbx_vehiclekeys, qb-vehiclekeys, wasabi_carlock, MrNewbVehicleKeys, qs-vehiclekeys.
-- 'none' hands out no keys.
Config.Keys = 'auto'

-- Which get/set vehicle properties functions are used.
-- 'auto' = ox_lib on Qbox, the framework's own on QBCore and ESX. 'ox' forces ox_lib.
Config.VehicleProperties = 'auto'

-- Optional overrides for servers running something not listed above.
-- Each one is only ever called on the client.
Config.Custom = {
    -- giveKeys = function(vehicle, plate) end,
    -- removeKeys = function(vehicle, plate) end,
    -- getFuel = function(vehicle) return 100.0 end,
    -- setFuel = function(vehicle, level) end,
    -- notify = function(message, kind) end,
}

-- ---------------------------------------------------------------------------
-- Spawning and storing
-- ---------------------------------------------------------------------------
Config.Spawn = {
    -- A spawn point counts as blocked if anything is within this many metres.
    clearRadius = 2.6,
    -- Put the player in the driver's seat once the vehicle is ready.
    warpIntoVehicle = true,
    -- How long the server waits for the vehicle to exist before giving up (ms).
    timeout = 8000,
}

Config.Storage = {
    -- true = any stored vehicle can be taken out of any public garage.
    -- false = vehicles come out of the garage they were put in.
    globalRetrieval = false,
    -- Vehicle must have nobody in it when it is stored.
    requireEmpty = true,
    -- Lets someone who is not the owner park a vehicle in a public garage for the owner.
    allowNonOwnerStore = false,
}

-- What happens to vehicles that were out when the server (or this resource) restarts.
-- 'store' = returned to the last garage they were in.
-- 'depot' = left as "out"; the owner recovers them at an impound lot for Config.Impound.recoveryFee.
-- Vehicles that still physically exist in the world are never touched.
Config.OnRestart = 'store'

-- Garage a vehicle falls back to when it has no usable garage on record
-- (bought before this resource was installed, garage deleted, released by an admin).
Config.DefaultGarages = {
    car = 'legion',
    air = 'lsia_hangar',
    sea = 'marina',
}

-- Shared job and gang vehicles (the fleet list on a job/gang garage).
Config.Fleet = {
    -- How many fleet vehicles one player can have out at once.
    maxPerPlayer = 1,
    -- Fleet vehicles are not removed when the player who took them out disconnects.
    deleteOnDisconnect = false,
}

-- ---------------------------------------------------------------------------
-- Transfers
-- ---------------------------------------------------------------------------
Config.Transfer = {
    enabled = true,
    -- 'bank' or 'cash'. Falls back to the other one if the first is short.
    account = 'bank',
    baseFee = 250,
    -- Added per kilometre between the two garages.
    perKm = 75,
    -- Seconds a vehicle has to wait between transfers.
    cooldown = 300,
    -- Which kinds of vehicle can be transferred at all.
    kinds = { car = true, air = false, sea = false },
    -- Which garage types can send or receive a transfer.
    -- A single garage can override this with `transferable = true/false`.
    types = { public = true, personal = true, job = false, gang = false, impound = false },
}

-- ---------------------------------------------------------------------------
-- Impound
-- ---------------------------------------------------------------------------
Config.Impound = {
    account = 'bank',
    defaultFee = 500,
    maxFee = 25000,
    -- Longest hold an officer can set, in hours.
    maxHours = 168,
    -- Fee to recover a vehicle that is marked out but no longer exists in the world.
    recoveryFee = 350,
    -- Unowned (NPC) vehicles are simply deleted when impounded.
    deleteUnowned = true,
    -- Quick-pick reasons shown in the impound form.
    reasons = {
        'No insurance',
        'No valid MOT',
        'Driving without a licence',
        'Dangerous or careless driving',
        'Obstruction of the highway',
        'Used in the commission of a crime',
        'Abandoned vehicle',
    },
}

-- ---------------------------------------------------------------------------
-- Abandoned vehicle clean-up
-- ---------------------------------------------------------------------------
Config.Cleanup = {
    -- Minutes between automatic sweeps. 0 = only when an admin runs it.
    intervalMinutes = 0,
    -- 'store' puts the vehicle back in its last garage, 'depot' sends it to the impound lot for recovery.
    action = 'depot',
    -- Only vehicles whose owner is offline are swept.
    ownerOfflineOnly = true,
}

-- ---------------------------------------------------------------------------
-- Blips and markers
-- ---------------------------------------------------------------------------
-- Defaults per garage type and kind. A garage can override with its own `blip = { ... }` or `blip = false`.
Config.Blips = {
    enabled = true,
    public   = { sprite = 357, colour = 3,  scale = 0.7 },
    personal = { sprite = 357, colour = 2,  scale = 0.65 },
    job      = { sprite = 357, colour = 38, scale = 0.7 },
    gang     = { sprite = 357, colour = 27, scale = 0.65 },
    impound  = { sprite = 68,  colour = 47, scale = 0.75 },
    air      = { sprite = 359, colour = 3,  scale = 0.75 },
    sea      = { sprite = 356, colour = 3,  scale = 0.75 },
}

Config.Markers = {
    enabled = true,
    type = 36,
    scale = { x = 0.7, y = 0.7, z = 0.7 },
    colour = { r = 109, g = 40, b = 255, a = 190 },
    bob = false,
    rotate = true,
}

-- ---------------------------------------------------------------------------
-- UI
-- ---------------------------------------------------------------------------
Config.UI = {
    currency = '£',
    -- 'mi' or 'km'
    distanceUnit = 'mi',
    -- %s is replaced with the lower-case spawn name. Set to false to always use the built-in silhouette.
    imageUrl = 'https://docs.fivem.net/vehicles/%s.webp',
    accent = '#9d5aff',
    allowRename = true,
    allowFavourite = true,
    allowTrack = true,
    allowPreview = true,
    -- Seconds a track blip stays on the map.
    trackSeconds = 90,
}

-- ---------------------------------------------------------------------------
-- Security
-- ---------------------------------------------------------------------------
Config.Security = {
    -- Requests allowed per player inside the window below, across every action.
    maxRequests = 25,
    windowSeconds = 10,
    -- Largest vehicle properties payload accepted from a client, in bytes of JSON.
    maxPropsBytes = 24000,
    -- Strikes (bad payloads, forged requests, spam) before the player is kicked. 0 = log only.
    kickAfterStrikes = 0,
    -- Extra metres of slack on every server-side distance check.
    distanceSlack = 6.0,
}

Config.Logging = {
    -- Writes every action to rsvx_civ_garage_logs.
    database = true,
    console = false,
    -- The Discord webhook is read from a server convar so it never reaches clients:
    --   set rsvx_garage_webhook "https://discord.com/api/webhooks/..."
}
