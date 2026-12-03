Config = {}

Config.Debug = false

-- Marshals are optional. They get the flags, speed limit and black flag, and can
-- start or stop anyone's session. Either the ace or one of the jobs is enough.
Config.Marshal = {
    ace = 'rsvx.karting.marshal',
    jobs = {
        karting = 0,
    },
}

-- Who can place / move the track and export the ymap.
Config.AdminAce = 'rsvx.karting.admin'

-- Any player can create a session at the desk and start it as its host.
-- Set to false to go back to marshal-run sessions only.
Config.PlayersCanHost = true

Config.Command = 'karting'       -- opens the karting menu
Config.ResetKey = 'DELETE'       -- default key for "put me back on track"
Config.ResetPenaltyMs = 2000     -- kart is held this long after a reset

Config.Karts = {
    -- Alternated down the grid. These four ship inside this resource (stream/ and data/karts/).
    -- The stock GTA karts are 'veto' and 'veto2' if you would rather use those.
    models = { 'kart', 'shifter_kart', 'kart3', 'kart20' },
    -- Optional outside kart packs: the first one whose resource is running replaces the list above.
    packs = {},
    max = 10,                     -- grid size
    maxSpeedKmh = 75,
    pitSpeedKmh = 20,             -- used after the chequered flag and under red
    yellowSpeedKmh = 35,
    invincible = true,            -- karts and drivers take no damage on track
    fuelStateBag = 'fuel',        -- ox_fuel reads this; set to false to skip
}

Config.Modes = {
    race       = { label = 'Race',       timed = false, laps = 5,    blurb = 'Grid start under the lights. First to the flag wins.' },
    qualifying = { label = 'Qualifying', timed = true,  minutes = 4, blurb = 'Fastest lap sets the grid for the next race.' },
    practice   = { label = 'Practice',   timed = true,  minutes = 5, blurb = 'Open track. Drivers can sign on late.' },
    timetrial  = { label = 'Time Trial', timed = false, maxMinutes = 20, blurb = 'Ghost karts, no contact. Chase the lap record.' },
}

Config.MinLapMs = 20000          -- anything quicker is thrown out as impossible
Config.FinishGraceMs = 45000     -- time to reach the line once the chequered is out
Config.ResultsHoldMs = 15000     -- results stay up this long before karts are cleared
Config.LobbyTimeoutMs = 300000   -- an unstarted session closes itself after this

-- Gives the driver keys so key scripts do not block the engine. Renewed-Vehiclekeys first, then qbx_vehiclekeys.
---@param src number
---@param vehicle number server entity handle
---@param plate string
Config.GiveKeys = function(src, vehicle, plate)
    if GetResourceState('Renewed-Vehiclekeys') == 'started' then
        Entity(vehicle).state:set('vehicleLock', { lock = 1, sound = false }, true)
        exports['Renewed-Vehiclekeys']:addKey(src, plate)
    elseif GetResourceState('qbx_vehiclekeys') == 'started' then
        exports.qbx_vehiclekeys:GiveKeys(src, vehicle, true)
    end
end

-- Takes the keys back when the kart is cleared (retire, finish, black flag, session end, disconnect).
---@param src number
---@param vehicle number|nil server entity handle, nil if the kart is already gone
---@param plate string
Config.RemoveKeys = function(src, vehicle, plate)
    if GetResourceState('Renewed-Vehiclekeys') == 'started' then
        exports['Renewed-Vehiclekeys']:removeKey(src, plate)
    elseif GetResourceState('qbx_vehiclekeys') == 'started' and vehicle then
        exports.qbx_vehiclekeys:RemoveKeys(src, vehicle, true)
    end
end

-- ---------------------------------------------------------------------------
-- Track
-- Layouts live in layouts/*.lua. Lap records are kept per layout id.
--   maze_arena  both Maze Bank Arena car parks through the underpass (fixed position)
--   hall_a      small test circuit you can place anywhere flat
-- ---------------------------------------------------------------------------
Config.Track = Layouts.maze_arena   -- used until an admin picks another one in game

-- Track creator (admins): /karttrack, or Create a track in the admin tools.
Config.Creator = {
    width = 6.0,         -- starting width, changeable in the preview
    spacing = 1.5,       -- metres between recorded points
}

-- The sign-on point. Stand where you want it, face the way the attendant should
-- face and run /kartdesk (admin). That position is saved and overrides the layout's own.
Config.Desk = {
    ped = {
        enabled = true,
        model = 's_m_m_autoshop_01',
        scenario = 'WORLD_HUMAN_CLIPBOARD',   -- stands there with a clipboard
    },
    -- Third eye on the attendant (ox_target). If ox_target is not running, or the
    -- attendant is turned off, players press E at the sign-on point instead.
    target = {
        enabled = true,
        label = 'Race control',
        icon = 'fa-solid fa-flag-checkered',
        distance = 2.5,
    },
    prompt = '[E] Karting sign-on',
}

-- Keeps ambient life off the circuit: no parked cars from the map's car
-- generators, no traffic or peds spawning, no scenario peds wandering in.
Config.QuietZone = {
    enabled = true,
    margin = 12.0,     -- metres added round the track
    below = 4.0,       -- how far under the track surface the zone reaches
    above = 2.5,       -- and above it: kept low so the road over the underpass is left alone
    roads = false,     -- also switch off traffic paths inside the zone (affects any road that runs through it)
    -- Leave nil to cover the whole circuit with one box, or list your own:
    -- boxes = { { min = vec3(x, y, z), max = vec3(x, y, z) }, ... }
    boxes = nil,
}

-- Every list is tried in order and anything missing from the game build is
-- skipped, so a wrong name costs you a console warning, not the track.
Config.Props = {
    barrier = {
        models = { 'prop_offroad_tyres02' }, -- red and white tyre stack (base game)
        fallback = { 'prop_offroad_tyres01_tu' },
        gap = 0.25,      -- space left between stacks
        merge = nil,     -- rows closer than this become one; nil = one stack width plus a metre
        minRun = 6,      -- shorter fragments of a row are left out
        -- Stacks that land inside a wall, pillar or planter are removed once you are
        -- close enough for the map collision to be loaded, and the rest are sat on the ground.
        fitToMap = true,
    },
    endcap = {},

    -- A wall of stacked containers round the whole circuit. This is as close
    -- to a "hall" as props get: there is no roof. Turn it off if you put the
    -- track inside a real building or your own MLO.
    enclosure = {
        enabled = false,
        models = { 'prop_container_01a', 'prop_container_01b', 'prop_container_01c' },
        stack = 2,
        margin = 5.0,
        entrance = 6.0,          -- gap left on the desk side
    },
}
