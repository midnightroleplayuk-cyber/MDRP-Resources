Config = {}

Config.JobName      = 'maggies'
Config.MinGrade     = 0
Config.ManagerGrade = 4
Config.BankAccount  = 'maggies'      -- Job/society account identifier. For 'dhs' banking, set this to the DHS-BankingSim businessId (number) instead.
Config.MerchantId   = nil            -- DHS-BankingSim only: merchant record ID from GetMerchantByBusiness(Config.BankAccount). Leave nil if not using DHS-BankingSim POS.

-- Only used if you're on tgiann-bank (Config.Banking = 'tgiann', must be changed)
Config.TgiannIban  = 'PUBVINEWOODJOB001'
Config.Framework    = nil            -- nil = auto-detect | 'qbox' | 'qb'
Config.Banking      = 'apex'         -- nil = auto-detect | 'renewed' | 'tgiann' | 'qb' | 'qs' | 'apex' | 'lg' | 'tgg' | 'okok' | 'dhs'
Config.Target        = nil           -- nil = auto-detect | 'ox' | 'qb'
Config.TaxRate      = 0.08
Config.OrderStart   = 100

Config.Kiosks = {
    { coords = vec4(-78.09, 228.74, 99.56, 183.73), label = 'Order at Kiosk', prop = 'touchscreen' },
    { coords = vec4(-84.87, 229.01, 99.56, 91.07), label = 'Order at Kiosk', prop = 'touchscreen' },
}

Config.DutyLocation = {
    coords = vec3(1527.13, 3541.01, 35.75), heading = 218.26,
    label = 'Clock In / Out', radius = 1.5,
}

Config.Collection = {
    coords = vec3(1527.13, 3541.01, 35.75), heading = 163.0,
    label = 'Staff Till', radius = 1.5,
}

--Config.Collection2 = {
--    coords = vector3(-80.81, 224.53, 100.60), heading = 163.0,
--    label = 'Staff Till 2', radius = 1.5,
--}

Config.Freezer = {
    coords = vec3(1527.9, 3532.75, 35.75), heading = 218.28,
    label = 'Freezer', radius = 1.5,
}

Config.IngredientsFridge = {
    coords = vec3(1527.9, 3532.75, 35.75), heading = 214.76,
    label = 'Ingredients Fridge', radius = 1.5,
}

Config.DrinkMachine = {
    coords = vec3(1526.34, 3542.25, 35.75), heading = 20.62,
    label = 'Pour Soft Drinks', radius = 1.0,
}

Config.BarStation = {
    coords = vec3(1526.34, 3542.25, 35.75), heading = 20.62,
    label = 'The Bar — Ales, Wines & Spirits', radius = 1.0,
}

Config.CoffeeMachine = {
    coords = vec3(1525.8, 3531.0, 35.75), heading = 214.51,
    label = 'Pour Hot Drinks', radius = 1.0,
}

Config.Sink = {
    coords = vec3(1526.14, 3531.64, 35.75), heading = 340.0,
    label = 'Wash Hands', radius = 1.0,
}

Config.PrepStation = {
    coords = vec3(1524.92, 3531.67, 35.75), heading = 217.37,
    label = 'Prep Station', radius = 1.2,
}

Config.DessertStation = {
    coords = vec3(1526.39, 3535.49, 35.74), heading = 340.0,
    label = 'Dessert Station', radius = 1.2,
}

Config.Fryer = {
    coords = vec3(1529.43, 3533.19, 35.75), heading = 340.0,
    label = 'Use Grill', radius = 1.2,
}

Config.AssemblyStation = {
    coords = vec3(1527.92, 3533.39, 35.75), heading = 340.0,
    label = 'Assemble', radius = 1.2,
}

Config.TrayStation = {
    coords = vec3(1528.06, 3539.41, 35.75), heading = 163.0,
    label = 'Storage', radius = 1.5,
}
Config.TrayStashName = 'rpxrc_kitchen'

Config.FoodWarmer = {
    id = 'RCFoodWarmer', label = "Vinewood Pub Food Warmer",
    coords = vec3(1525.33, 3537.97, 35.74), radius = 1.2,
    zoneLabel = 'Keep Food Warm',
}

Config.StockRoom = {
    coords = vec3(1522.6, 3535.62, 35.74), heading = 270.0,
    label = 'Stock Fridge', radius = 1.5,
}

Config.Stashes = {
    kitchen = { id='rpxrc_kitchen',     label="Vinewood Pub Kitchen",        slots=100, weight=500000   },
    stock   = { id='rpxrc_stock',       label="Vinewood Pub Stock Room",     slots=200, weight=10000000 },
    warmer  = { id='RCFoodWarmer',      label="Vinewood Pub Food Warmer",    slots=30,  weight=500000   },
    tray1   = { id='RCRestCollection1', label='Collection Tray 1',            slots=10,  weight=200000   },
    tray2   = { id='RCRestCollection2', label='Collection Tray 2',            slots=10,  weight=200000   },
}

Config.TrayStashes = {
    {
        id = 'RCRestCollection1', label = "Vinewood Pub Collection Tray 1",
        coords = vec3(1528.06, 3539.41, 35.75), radius = 1.0,
        zoneLabel = 'Collect Order — Tray 1',
    },
}

Config.CookTimes = {
    wash      = 5000,
    dessert   = 5000,
    fryer     = 5000,
    assemble  = 5000,
    drink     = 3000,
    hot       = 4000,
}

Config.Consumables = {
    -- Pub Classics (mains)
    rc_piemash              = { hunger = 55, thirst = 0  },
    rc_fishchips             = { hunger = 55, thirst = 0  },
    rc_sundayroast            = { hunger = 70, thirst = 0  },
    rc_ploughmans              = { hunger = 40, thirst = 0  },
    rc_bangersmash              = { hunger = 55, thirst = 0  },
    -- Bar Snacks
    rc_scampi                    = { hunger = 30, thirst = 5  },
    rc_fishgoujons                = { hunger = 30, thirst = 5  },
    rc_buffalowings                = { hunger = 30, thirst = 5  },
    rc_cornishpasty                  = { hunger = 35, thirst = 0  },
    rc_sharingplatter                  = { hunger = 75, thirst = 5  },
    -- Sides
    rc_chips                            = { hunger = 30, thirst = -5 },
    rc_largechips                        = { hunger = 45, thirst = -5 },
    rc_curlyfries                         = { hunger = 35, thirst = -5 },
    rc_cheesychips                         = { hunger = 45, thirst = -5 },
    rc_onionrings                           = { hunger = 25, thirst = -5 },
    rc_scotchegg                             = { hunger = 30, thirst = 0  },
    rc_mushypeas                              = { hunger = 15, thirst = 0  },
    rc_porkscratchings                         = { hunger = 15, thirst = -10 },
    -- Puddings
    rc_stickytoffeepudding                      = { hunger = 25, thirst = 0  },
    rc_spotteddick                               = { hunger = 25, thirst = 0  },
    rc_jamrolypoly                                = { hunger = 25, thirst = 0  },
    rc_applecrumble                                = { hunger = 20, thirst = 0  },
    rc_applepie                                     = { hunger = 25, thirst = 0  },
    rc_cheesecake                                    = { hunger = 20, thirst = 0  },
    rc_jamdoughnut                                    = { hunger = 15, thirst = 0  },
    -- Soft drinks
    rc_cola                                            = { hunger = 0,  thirst = 40 },
    rc_dietcola                                         = { hunger = 0,  thirst = 40 },
    rc_orangefizz                                       = { hunger = 0,  thirst = 40 },
    rc_bitterlemon                                        = { hunger = 0,  thirst = 40 },
    rc_dandelionburdock                                    = { hunger = 0,  thirst = 40 },
    rc_gingerbeer                                           = { hunger = 0,  thirst = 40 },
    rc_lemonade                                              = { hunger = 0,  thirst = 40 },
    rc_icedtea                                                = { hunger = 0,  thirst = 40 },
    rc_orangejuice                                             = { hunger = 0,  thirst = 40 },
    rc_applejuice                                               = { hunger = 0,  thirst = 40 },
    rc_water                                                     = { hunger = 0,  thirst = 35 },
    -- Hot drinks
    rc_coffee                                                     = { hunger = 0,  thirst = 30 },
    rc_tea                                                         = { hunger = 0,  thirst = 30 },
    rc_hotchoc                                                      = { hunger = 5,  thirst = 30 },
    -- Ales & Ciders
    rc_houseale                                                      = { hunger = 5,  thirst = 35 },
    rc_lager                                                          = { hunger = 5,  thirst = 35 },
    rc_cider                                                           = { hunger = 5,  thirst = 35 },
    rc_stout                                                            = { hunger = 5,  thirst = 35 },
    rc_paleale                                                           = { hunger = 5,  thirst = 35 },
    rc_ipa                                                                = { hunger = 5,  thirst = 35 },
    rc_redwine                                                             = { hunger = 0,  thirst = 25 },
    rc_whitewine                                                            = { hunger = 0,  thirst = 25 },
    rc_prosecco                                                              = { hunger = 0,  thirst = 25 },
    rc_whisky                                                                 = { hunger = 0,  thirst = 15 },
    rc_vodka                                                                   = { hunger = 0,  thirst = 15 },
    rc_gintonic                                                                 = { hunger = 0,  thirst = 25 },
    rc_rumcola                                                                   = { hunger = 0,  thirst = 25 },
    -- Meal Deals
    rc_piemashmeal                                                     = { hunger = 90, thirst = 40 },
    rc_fishchipsmeal                                                    = { hunger = 90, thirst = 40 },
    rc_sundayroastmeal                                                   = { hunger = 100,thirst = 40 },
    rc_ploughmansmeal                                                     = { hunger = 75, thirst = 40 },
    rc_bangersmashmeal                                                     = { hunger = 90, thirst = 40 },
    rc_sharingplattermeal                                                   = { hunger = 100,thirst = 40 },
    rc_buffalowingsmeal                                                      = { hunger = 75, thirst = 40 },
    rc_fishgoujonsmeal                                                        = { hunger = 75, thirst = 40 },
    rc_scampimeal                                                              = { hunger = 75, thirst = 40 },
}

-- Purely decorative props (no interaction, no station logic) — spawned once
-- on resource start and frozen in place. Get the vector4 for each one with
-- /placeprop [model] in-game, then just paste it in here.
--
-- Example:
-- Config.DecorProps = {
--     { model = 'v_med_cor_ceilingmonitor', coords = vector4(-75.10, 220.30, 103.20, 340.0), kdsTarget = true },
-- }
-- kdsTarget = true makes that specific prop targetable — interacting with it
-- opens a "View Kitchen Orders" menu showing the live order queue. No other
-- setup needed for that; just the one coordinate.
Config.DecorProps = {
    { model = 'v_med_cor_ceilingmonitor', coords = vec4(1524.32, 3538.41, 37.00, 172.66), kdsTarget = true },
}

Config.Blip = {
    coords = vec3(1525.33, 3537.97, 35.74),
    sprite = 871, color = 47, scale = 0.8,
    label = "Vinewood Pub", display = 4, short = true,
}

Config.Notify = function(src, msg, ntype, duration)
    TriggerClientEvent('rpxpubjob:client:notify', src, {
        title    = "Vinewood Pub",
        message  = msg,
        type     = ntype   or 'info',
        duration = duration or 4000,
    })
end
