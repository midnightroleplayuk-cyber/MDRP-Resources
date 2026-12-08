Config = Config or {}

-- Target mode:
--   'auto' = prefer ox_target if present, then qb-target; else [E] prompt
--   'ox'   = force ox_target
--   'qb'   = force qb-target
--   'none' = always use [E] prompt
Config.TargetMode = 'auto'

-- How close to interact (used by target systems & fallback)
Config.ControlRange = 2.0

-- Fallback prompt (when no target is available or TargetMode='none')
Config.FallbackKeyPrompt = true
Config.KeyOpen = 'E'                -- label only (key is E)

-- Audio behavior (xsound is required)
Config.SpeakerRadius = 45.0         -- how far speakers carry
Config.DefaultVolume  = 0.6         -- 0.0 - 1.0

-- Queue
Config.QueueMax = 5                 -- <—  make it bigger if you like

-- Jobs allowed to control: nil for public, or a string, or a table of job names.
-- You can also override per-station with `restrictJobs`.
Config.GlobalRestrictJobs = nil     -- e.g. { 'vanilla', 'unicorn', 'police' }

-- DJ Stations
-- Each station:
--   id        : unique string
--   label     : shown in menus/targets
--   control   : vector3 location of the booth
--   controlRadius : target zone radius (ox/qb); optional
--   speakers  : { vector3(...) ... } where sound emits
--   restrictJobs : optional; overrides Config.GlobalRestrictJobs
Config.DJStations = {
  {
    id = 'legion',
    label = 'Legion DJ',
    control = vec3(202.69, -974.24, 33.14),
    controlRadius = 1.2,
    speakers = {
      vec3(205.5, -975.33, 33.14),
      vec3(183.59, -965.76, 33.14),
      vec3(195.88, -932.32, 33.14),
      vec3(213.0, -938.52, 33.14)
    },
    restrictJobs = nil
  },
  {
    id = 'tequila',
    label = 'Tequi-la-la Booth',
    control = vector3(-560.2, 286.3, 82.2),
    controlRadius = 1.2,
    speakers = {
      vector3(-560.8, 286.7, 82.2),
      vector3(-559.5, 285.9, 82.2),
      vector3(-558.8, 287.1, 82.2),
    },
    restrictJobs = { 'vanilla' }
  },
}

-- Command to open a booth’s menu directly: /dj <stationId>
Config.EnableDJCommand = true

-- UI Track History
Config.HistoryMax = Config.HistoryMax or 15
