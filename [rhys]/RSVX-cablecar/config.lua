Config = {}

Config.Speed = 17.5         -- metres per second
Config.RampTime = 6.0       -- seconds accelerating / braking
Config.StationWait = 30.0   -- seconds at a station with doors open
Config.DoorTime = 1.5
Config.DepartDelay = 1.5    -- seconds between doors shut and moving

Config.ActiveDistance = 900.0 -- cars only update while the player is this close to the line

Config.Sounds = true
Config.HookAnimations = true
Config.CableSag = 0.25

Config.Blips = {
    enabled = true,
    sprite = 36,
    colour = 2,
    scale = 0.8,
    label = 'Pala Springs Aerial Tramway',
}

-- Tuning, only change if something sits wrong in game
Config.CarOffset = vec3(-0.2, 0.0, 0.0)
Config.FloorOffset = -5.3   -- cabin floor relative to the car origin
Config.CabinMargin = 0.15
Config.DoorClosed = 0.95
Config.DoorTravel = 0.9
