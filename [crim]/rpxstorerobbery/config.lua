Config = {}

-- Framework is auto-detected (qb-core or qbx_core / Qbox).
-- Inventory is auto-detected (ox_inventory / qb-inventory / qs-inventory.


-- ////// Core //////

Config.RequiredCops    = 0
Config.Cooldown        = 600

-- Rewards (cash only by default)
Config.MinCash         = 200
Config.MaxCash         = 1200
Config.ExtraItemChance = 0.0
Config.RequiredItem    = nil          -- e.g. 'weapon_crowbar' or 'lockpick' (nil = none)

-- ////// Dispatch System //////
-- IMPORTANT:
-- This resource uses rpxstorerobbery/dispatch.lua which AUTO-DETECTS dispatch resources.
-- Supported dispatch systems (auto-detect order):
--   1) rcore_dispatch
--   2) redutzu-mdt
--   3) cd_dispatch
--   4) ps-dispatch
--   5) qs-dispatch
--   6) tk_dispatch
-- If none are found, it falls back to the built-in server blip/notify method.
--
-- Config.DispatchSystem options:
--   'auto' (recommended - detects rcore_dispatch or redutzu-mdt first, then others)
--   'rc'   (force rcore_dispatch)
--   'rm'   (force redutzu-mdt)
--   'cd'   (force cd_dispatch)
--   'ps'   (force ps-dispatch)
--   'qs'   (force qs-dispatch)
--   'tk'   (force tk_dispatch)
Config.DispatchSystem = 'auto'

-- Used by dispatch.lua for blip lifetime in SOME dispatch systems (qs/tk).
Config.Alert = {
  BlipSeconds = 60 -- seconds
}

-- ////// Target system selection //////
-- 'ox' | 'qb' | 'both'
Config.Target = 'ox'  -- Changed to ox for QBox (uses ox_target)

Config.UseOxLibProgress = true

-- ////// Minigame //////

Config.Minigame = {
  -- type:
  --   'rpx'          -> Custom NUI cash register hack (hit the moving bar)
  --   'memorygame'   -> pushkart2/memorygame
  --   'ps-circle'    -> ps-ui Circle
  --   'ox-skillcheck'-> ox_lib skillCheck
  --   'bl_ui'        -> Byte Labs UI skillchecks (CircleProgress/KeySpam/etc) (recommended)
  --   'auto'         -> memorygame if running, else bl_ui, else ps-ui, else ox_lib
  type = 'rpx',

  -- RPX custom minigame settings
  rpx = {
    rounds = 5,  -- how many hits required 
  },

  memorygame = {
    default  = { correctBlocks = 8, incorrectBlocks = 3, timeToShow = 3, timeToLose = 10 },
    till     = { correctBlocks = 10, incorrectBlocks = 3, timeToShow = 3, timeToLose = 10 },
    shoplift = { correctBlocks = 7,  incorrectBlocks = 3, timeToShow = 2, timeToLose = 8  }
  },

  -- Docs: https://docs.byte-labs.net/bl_ui/games
  -- Supported here:
  -- CircleProgress, Progress, KeySpam, KeyCircle, NumberSlide, RapidLines, CircleShake
  bl_ui = {
    default  = { game = 'CircleProgress', iterations = 2, difficulty = 50 },
    till     = { game = 'RapidLines',     iterations = 3, difficulty = 60 },
    shoplift = { game = 'CircleProgress', iterations = 2, difficulty = 55 },
  },

  secondStage = {
    enabled = false,
    ox = {
      difficulty = { 'medium', 'hard' },
      inputs = { 'w', 'a', 's', 'd' }
    },
    ps = { circles = 2, seconds = 8 }
  },

  circles = 2,
  seconds = 10,

  ox = {
    difficulty = { 'easy', 'medium' },
    inputs = { 'w', 'a', 's', 'd' }
  }
}

Config.Progress = {
  duration     = 10000,
  label        = 'Working the till...',
  position     = 'bottom',
  useWhileDead = false,
  canCancel    = false,
  disable      = { move = true, car = true, combat = true, mouse = false }
}

Config.BagLoop = {
  loops     = 2,
  grabMs    = 850,
  stashMs   = 820,
  betweenMs = 100
}

-- ////// Safe system //////

Config.Safe = {
  passwordLength      = 6,
  passwordTimeout     = 60 * 60,   -- seconds; 0 = never expire until used
  requiredCopsToOpen  = 0,
  openTimeMs          = 15000,
  cancelDistance      = 2.2,
  reward = {
    minCash = 1500,
    maxCash = 4000,
    giveItemChance = 0.0,
  }
}

-- ////// Police alerts //////
Config.NotifyTitle        = 'RPX Store Robbery'
Config.PoliceAlertMessage = 'Possible store robbery in progress at %s'
Config.BlipEnabled        = true
Config.BlipTime           = 120

-- ////// Stores //////

Config.Stores = {
  {
    name = '24/7 Downtown',
    coords = vector3(373.60, 328.53, 103.74),
    heading = 80.0, radius = 2.0,
    safeCoords = vector3(378.19, 333.70, 103.30),

    shopliftSpots = {
      vector3(376.16, 326.93, 103.48),
      vector3(378.1, 330.19, 103.77),
      vector3(379.18, 327.2, 103.5),
    },

    shopliftLoot = {
      { item = 'water_bottle', min = 1, max = 2, chance = 28 },
      { item = 'sandwich', min = 1, max = 2, chance = 25 },
      { item = 'tosti', min = 1, max = 2, chance = 20 },
      { item = 'kurkakola', min = 1, max = 2, chance = 15 },
      { item = 'bandage', min = 1, max = 2, chance = 10 },
      { item = 'lockpick', min = 1, max = 1, chance = 2 },
    },
  },

  {
    name = '24/7 Sandy',
    coords = vector3(1959.29, 3742.26, 32.52),
    heading = 80.0, radius = 2.0,
    safeCoords = vector3(1959.07, 3749.16, 32.16),

    shopliftSpots = {
      vector3(1961.71, 3746.74, 32.3),
      vector3(1962.58, 3743.77, 32.29),
      vector3(1964.43, 3744.96, 32.3),
    },

    shopliftLoot = {
      { item = 'tosti', min = 1, max = 2, chance = 26 },
      { item = 'kurkakola', min = 1, max = 2, chance = 21 },
      { item = 'sandwich', min = 1, max = 2, chance = 16 },
      { item = 'bandage', min = 1, max = 2, chance = 9 },
      { item = 'lockpick', min = 1, max = 1, chance = 3 },
      { item = 'water_bottle', min = 1, max = 2, chance = 31 },
    },
  },

  {
    name = '24/7 Grand Senora',
    coords = vector3(2676.19, 3280.92, 55.42),
    heading = 80.0, radius = 2.0,
    safeCoords = vector3(2672.50, 3286.79, 55.06),

    shopliftSpots = {
      vector3(2678.34, 3283.06, 55.55),
      vector3(2675.9, 3285.87, 55.2),
      vector3(2679.23, 3285.88, 55.51),
    },

    shopliftLoot = {
      { item = 'tosti', min = 1, max = 2, chance = 19 },
      { item = 'water_bottle', min = 1, max = 2, chance = 14 },
      { item = 'bandage', min = 1, max = 2, chance = 7 },
      { item = 'lockpick', min = 1, max = 1, chance = 1 },
      { item = 'kurkakola', min = 1, max = 2, chance = 29 },
      { item = 'sandwich', min = 1, max = 2, chance = 24 },
    },
  },

  {
    name = '24/7 Chumash',
    coords = vector3(-3244.59, 1000.59, 13.01),
    heading = 80.0, radius = 2.0,
    safeCoords = vector3(-3250.35, 1004.41, 12.63),

    shopliftSpots = {
      vector3(-3243.15, 1003.49, 12.95),
      vector3(-3246.86, 1005.1, 12.75),
      vector3(-3243.21, 1006.32, 13.1),
    },

    shopliftLoot = {
      { item = 'kurkakola', min = 1, max = 2, chance = 15 },
      { item = 'bandage', min = 1, max = 2, chance = 10 },
      { item = 'lockpick', min = 1, max = 1, chance = 2 },
      { item = 'water_bottle', min = 1, max = 2, chance = 28 },
      { item = 'sandwich', min = 1, max = 2, chance = 25 },
      { item = 'tosti', min = 1, max = 2, chance = 20 },
    },
  },

  {
    name = '24/7 Tatavium',
    coords = vector3(2554.88, 381.32, 108.80),
    heading = 80.0, radius = 2.0,
    safeCoords = vector3(2548.93, 384.87, 108.45),

    shopliftSpots = {
      vector3(2555.6, 384.23, 108.94),
      vector3(2552.39, 385.8, 108.56),
      vector3(2556.02, 387.1, 108.95),
    },

    shopliftLoot = {
      { item = 'bandage', min = 1, max = 2, chance = 9 },
      { item = 'lockpick', min = 1, max = 1, chance = 3 },
      { item = 'water_bottle', min = 1, max = 2, chance = 31 },
      { item = 'tosti', min = 1, max = 2, chance = 26 },
      { item = 'kurkakola', min = 1, max = 2, chance = 21 },
      { item = 'sandwich', min = 1, max = 2, chance = 16 },
    },
  },

  {
    name = '24/7 Harmony',
    coords = vector3(548.95, 2668.98, 42.33),
    heading = 80.0, radius = 2.0,
    safeCoords = vector3(546.52, 2662.48, 42.02),

    shopliftSpots = {
      vector3(545.93, 2669.55, 42.53),
      vector3(545.41, 2665.47, 42.29),
      vector3(542.9, 2669.46, 41.82),
    },

    shopliftLoot = {
      { item = 'lockpick', min = 1, max = 1, chance = 1 },
      { item = 'kurkakola', min = 1, max = 2, chance = 29 },
      { item = 'sandwich', min = 1, max = 2, chance = 24 },
      { item = 'tosti', min = 1, max = 2, chance = 19 },
      { item = 'water_bottle', min = 1, max = 2, chance = 14 },
      { item = 'bandage', min = 1, max = 2, chance = 7 },
    },
  },

  {
    name = '24/7 Inseno Road',
    coords = vector3(-3041.35, 584.25, 8.09),
    heading = 80.0, radius = 2.0,
    safeCoords = vector3(-3048.12, 585.47, 7.75),

    shopliftSpots = {
      vector3(-3041.63, 587.19, 8.27),
      vector3(-3045.21, 587.66, 8.15),
      vector3(-3042.38, 589.98, 8.12),
    },

    shopliftLoot = {
      { item = 'water_bottle', min = 1, max = 2, chance = 28 },
      { item = 'sandwich', min = 1, max = 2, chance = 25 },
      { item = 'tosti', min = 1, max = 2, chance = 20 },
      { item = 'kurkakola', min = 1, max = 2, chance = 15 },
      { item = 'bandage', min = 1, max = 2, chance = 10 },
      { item = 'lockpick', min = 1, max = 1, chance = 2 },
    },
  },

  {
    name = '24/7 Strawberry',
    coords = vector3(24.90, -1344.98, 29.67),
    heading = 80.0, radius = 2.0,
    safeCoords = vector3(28.21, -1338.85, 29.36),

    shopliftSpots = {
      vector3(28.18, -1345.94, 29.73),
      vector3(29.32, -1342.31, 29.72),
      vector3(30.7, -1345.49, 29.76),
    },

    shopliftLoot = {
      { item = 'tosti', min = 1, max = 2, chance = 26 },
      { item = 'kurkakola', min = 1, max = 2, chance = 21 },
      { item = 'sandwich', min = 1, max = 2, chance = 16 },
      { item = 'bandage', min = 1, max = 2, chance = 9 },
      { item = 'lockpick', min = 1, max = 1, chance = 3 },
      { item = 'water_bottle', min = 1, max = 2, chance = 31 },
    },
  },

  {
    name = '24/7 Paleto',
    coords = vector3(1729.27, 6417.13, 35.22),
    heading = 80.0, radius = 2.0,
    safeCoords = vector3(1734.92, 6421.13, 34.90),

    shopliftSpots = {
      vector3(1731.38, 6414.79, 35.44),
      vector3(1734.34, 6417.59, 35.29),
      vector3(1734.28, 6414.15, 35.29),
    },

    shopliftLoot = {
      { item = 'tosti', min = 1, max = 2, chance = 19 },
      { item = 'water_bottle', min = 1, max = 2, chance = 14 },
      { item = 'bandage', min = 1, max = 2, chance = 7 },
      { item = 'lockpick', min = 1, max = 1, chance = 1 },
      { item = 'kurkakola', min = 1, max = 2, chance = 29 },
      { item = 'sandwich', min = 1, max = 2, chance = 24 },
    },
  },

  {
    name = 'LTD Davis',
    coords = vector3(-48.24, -1758.96, 29.52),
    heading = 80.0, radius = 2.0,
    safeCoords = vector3(-43.69, -1748.19, 29.28),

    shopliftSpots = {
      vector3(-49.36, -1754.99, 29.42),
      vector3(-51.66, -1752.88, 29.38),
      vector3(-53.03, -1750.75, 29.35),
    },

    shopliftLoot = {
      { item = 'kurkakola', min = 1, max = 2, chance = 15 },
      { item = 'bandage', min = 1, max = 2, chance = 10 },
      { item = 'lockpick', min = 1, max = 1, chance = 2 },
      { item = 'water_bottle', min = 1, max = 2, chance = 28 },
      { item = 'sandwich', min = 1, max = 2, chance = 25 },
      { item = 'tosti', min = 1, max = 2, chance = 20 },
    },
  },

  {
    name = 'LTD Little Seoul',
    coords = vector3(-706.59, -915.34, 19.31),
    heading = 80.0, radius = 2.0,
    safeCoords = vector3(-710.03, -904.18, 19.08),

    shopliftSpots = {
      vector3(-709.42, -912.31, 19.48),
      vector3(-712.8, -912.56, 19.45),
      vector3(-715.32, -912.0, 19.54),
    },

    shopliftLoot = {
      { item = 'bandage', min = 1, max = 2, chance = 9 },
      { item = 'lockpick', min = 1, max = 1, chance = 3 },
      { item = 'water_bottle', min = 1, max = 2, chance = 31 },
      { item = 'tosti', min = 1, max = 2, chance = 26 },
      { item = 'kurkakola', min = 1, max = 2, chance = 21 },
      { item = 'sandwich', min = 1, max = 2, chance = 16 },
    },
  },

  {
    name = 'LTD Richman',
    coords = vector3(-1819.30, 792.63, 138.18),
    heading = 80.0, radius = 2.0,
    safeCoords = vector3(-1829.39, 798.53, 138.04),

    shopliftSpots = {
      vector3(-1823.42, 792.6, 138.4),
      vector3(-1825.76, 790.11, 138.46),
      vector3(-1828.01, 789.1, 138.6),
    },

    shopliftLoot = {
      { item = 'lockpick', min = 1, max = 1, chance = 1 },
      { item = 'kurkakola', min = 1, max = 2, chance = 29 },
      { item = 'sandwich', min = 1, max = 2, chance = 24 },
      { item = 'tosti', min = 1, max = 2, chance = 19 },
      { item = 'water_bottle', min = 1, max = 2, chance = 14 },
      { item = 'bandage', min = 1, max = 2, chance = 7 },
    },
  },

  {
    name = 'LTD Mirror Park',
    coords = vector3(1164.53, -324.53, 69.30),
    heading = 80.0, radius = 2.0,
    safeCoords = vector3(1159.21, -314.09, 69.04),

    shopliftSpots = {
      vector3(1161.09, -322.13, 69.41),
      vector3(1157.92, -322.9, 69.41),
      vector3(1155.12, -323.09, 69.52),
    },

    shopliftLoot = {
      { item = 'water_bottle', min = 1, max = 2, chance = 28 },
      { item = 'sandwich', min = 1, max = 2, chance = 25 },
      { item = 'tosti', min = 1, max = 2, chance = 20 },
      { item = 'kurkakola', min = 1, max = 2, chance = 15 },
      { item = 'bandage', min = 1, max = 2, chance = 10 },
      { item = 'lockpick', min = 1, max = 1, chance = 2 },
    },
  },

  {
    name = 'LTD Grapeseed',
    coords = vector3(1696.96, 4924.33, 42.17),
    heading = 80.0, radius = 2.0,
    safeCoords = vector3(1708.05, 4920.69, 41.90),

    shopliftSpots = {
      vector3(1700.99, 4924.91, 42.27),
      vector3(1702.78, 4927.71, 42.31),
      vector3(1704.66, 4929.55, 42.4),
    },

    shopliftLoot = {
      { item = 'tosti', min = 1, max = 2, chance = 26 },
      { item = 'kurkakola', min = 1, max = 2, chance = 21 },
      { item = 'sandwich', min = 1, max = 2, chance = 16 },
      { item = 'bandage', min = 1, max = 2, chance = 9 },
      { item = 'lockpick', min = 1, max = 1, chance = 3 },
      { item = 'water_bottle', min = 1, max = 2, chance = 31 },
    },
  },

  {
    name = '24/7 Legion Square',
    coords = vector3(209.13, -868.23, 30.29),
    heading = 80.0, radius = 2.0,

    shopliftLoot = {
      { item = 'water_bottle', min = 1, max = 2, chance = 28 },
      { item = 'sandwich', min = 1, max = 2, chance = 25 },
      { item = 'tosti', min = 1, max = 2, chance = 20 },
      { item = 'kurkakola', min = 1, max = 2, chance = 15 },
      { item = 'bandage', min = 1, max = 2, chance = 10 },
      { item = 'lockpick', min = 1, max = 1, chance = 2 },
    },
  },
}

-- ////// Shoplifting //////
Config.Shoplifting = {
  enabled   = true,
  cooldown  = 300,

  -- If store.shopliftSpots exists, those coords are used; otherwise store.coords + offset
  offset = vector3(1.2, 1.0, 0.0),
  radius = 1.2,

  defaultLoot = {
    { item = 'water_bottle', min = 1, max = 2, chance = 30 },
    { item = 'sandwich',     min = 1, max = 2, chance = 25 },
    { item = 'tosti',        min = 1, max = 2, chance = 20 },
    { item = 'kurkakola',    min = 1, max = 2, chance = 15 },
    { item = 'bandage',      min = 1, max = 2, chance = 8  },
    { item = 'lockpick',     min = 1, max = 1, chance = 2  },
  }
}

-- ////// Debug //////
Config.Debug = false
