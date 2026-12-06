Config = {}

Config.JobName      = 'cluckin'
Config.MinGrade     = 0
Config.ManagerGrade = 4
Config.BankAccount  = 'cluckin'      -- Job/society account identifier. For 'dhs' banking, set this to the DHS-BankingSim businessId (number) instead.
Config.MerchantId   = nil            -- DHS-BankingSim only: merchant record ID from GetMerchantByBusiness(Config.BankAccount). Leave nil if not using DHS-BankingSim POS.

-- Only used if you're on tgiann-bank (Config.Banking = 'tgiann', must be changed)
Config.TgiannIban  = 'CBCLUCKINJOB001'
Config.Framework    = nil            -- nil = auto-detect | 'qbox' | 'qb'
Config.Banking      = nil            -- nil = auto-detect | 'renewed' | 'tgiann' | 'qb' | 'lg' | 'tgg' | 'okok' | 'dhs' | 'qs'
Config.Target        = nil           -- nil = auto-detect | 'ox' | 'qb'
Config.TaxRate      = 0.08
Config.OrderStart   = 100

Config.Kiosks = {
    { coords = vec4(306.68, -2032.71, 19.22, 312.58), label = 'Order at Kiosk', prop = 'touchscreen' },
}

Config.DutyLocation = {
    coords = vec3(303.31, -2036.34, 19.27), heading = 218.26,
    label = 'Clock In / Out', radius = 1.5,
}

Config.KDSLocation = {
    coords = vec3(305.52, -2040.37, 19.27), heading = 340.0,
    label = 'Kitchen Display System', radius = 1.5,
}

Config.Collection = {
    coords = vec3(304.06, -2036.92, 19.27), heading = 163.0,
    label = 'Staff Till', radius = 1.5,
}

--Config.Collection2 = {
--    coords = vector3(265.57, -1016.66, 29.46), heading = 163.0,
--    label = 'Staff Till 2', radius = 1.5,
--}

Config.Freezer = {
    coords = vec3(301.27, -2042.7, 19.27), heading = 218.28,
    label = 'Freezer', radius = 1.5,
}

Config.IngredientsFridge = {
    coords = vec3(300.75, -2041.43, 19.27), heading = 214.76,
    label = 'Ingredients Fridge', radius = 1.5,
}

Config.DrinkMachine = {
    coords = vec3(301.75, -2036.99, 19.27), heading = 20.62,
    label = 'Pour Soft Drinks & Shakes', radius = 1.0,
}

Config.CoffeeMachine = {
    coords = vec3(301.74, -2036.99, 19.27), heading = 214.51,
    label = 'Pour Hot Drinks', radius = 1.0,
}

Config.Sink = {
    coords = vec3(305.62, -2040.26, 19.27), heading = 340.0,
    label = 'Wash Hands', radius = 1.0,
}

Config.PrepStation = {
    coords = vec3(303.52, -2041.88, 19.27), heading = 217.37,
    label = 'Prep Station', radius = 1.2,
}

Config.DessertStation = {
    coords = vec3(303.01, -2038.54, 19.27), heading = 340.0,
    label = 'Dessert Station', radius = 1.2,
}

Config.Fryer = {
    coords = vec3(304.53, -2039.97, 19.27), heading = 340.0,
    label = 'Use Fryer', radius = 1.2,
}

Config.AssemblyStation = {
    coords = vec3(305.56, -2040.36, 19.27), heading = 340.0,
    label = 'Assemble', radius = 1.2,
}

Config.TrayStation = {
    coords =vec3(303.75, -2036.62, 19.27), heading = 163.0,
    label = 'Storage', radius = 1.5,
}
Config.TrayStashName = 'rpxcb_kitchen'

Config.FoodWarmer = {
    id = 'CBFoodWarmer', label = "Cluckin' Bell Food Warmer",
    coords = vec3(305.31, -2038.16, 19.27), radius = 1.2,
    zoneLabel = 'Keep Food Warm',
}

Config.StockRoom = {
    coords = vec3(303.16, -2043.03, 19.27), heading = 270.0,
    label = 'Stock Fridge', radius = 1.5,
}

Config.Stashes = {
    kitchen = { id='rpxcb_kitchen',     label="Cluckin' Bell Kitchen",        slots=100, weight=500000   },
    stock   = { id='rpxcb_stock',       label="Cluckin' Bell Stock Room",     slots=200, weight=10000000 },
    warmer  = { id='CBFoodWarmer',      label="Cluckin' Bell Food Warmer",    slots=30,  weight=500000   },
    tray1   = { id='CBRestCollection1', label='Collection Tray 1',            slots=10,  weight=200000   },
    tray2   = { id='CBRestCollection2', label='Collection Tray 2',            slots=10,  weight=200000   },
}

Config.TrayStashes = {
    {
        id = 'CBRestCollection1', label = "Cluckin' Bell Collection Tray 1",
        coords = vec3(307.93, -2038.42, 19.27), radius = 1.0,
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
    -- Burgers & wraps
    cb_chickenburger        = { hunger = 45, thirst = 0  },
    cb_spicychickenburger   = { hunger = 45, thirst = 0  },
    cb_doublechickenburger  = { hunger = 60, thirst = 0  },
    cb_chickenwrap          = { hunger = 40, thirst = 0  },
    cb_spicywrap            = { hunger = 40, thirst = 0  },
    -- Fried chicken
    cb_nuggets               = { hunger = 30, thirst = 5  },
    cb_strips                = { hunger = 35, thirst = 5  },
    cb_hotwings               = { hunger = 30, thirst = 5  },
    cb_popcornchicken         = { hunger = 25, thirst = 5  },
    cb_bucket                 = { hunger = 70, thirst = 5  },
    -- Sides
    cb_fries                  = { hunger = 30, thirst = -5 },
    cb_largefries             = { hunger = 45, thirst = -5 },
    cb_curlyfries              = { hunger = 35, thirst = -5 },
    cb_loadedfries             = { hunger = 45, thirst = -5 },
    cb_onionrings              = { hunger = 25, thirst = -5 },
    cb_mozzsticks               = { hunger = 30, thirst = 0  },
    cb_coleslaw                 = { hunger = 15, thirst = 0  },
    cb_corn                     = { hunger = 20, thirst = 0  },
    -- Desserts
    cb_chocsundae               = { hunger = 15, thirst = 10 },
    cb_vanillasundae             = { hunger = 15, thirst = 10 },
    cb_strawsundae                = { hunger = 15, thirst = 10 },
    cb_brownie                    = { hunger = 20, thirst = 0  },
    cb_applepie                   = { hunger = 25, thirst = 0  },
    cb_cookie                     = { hunger = 15, thirst = 0  },
    cb_donut                      = { hunger = 15, thirst = 0  },
    -- Cold drinks
    cb_cola                       = { hunger = 0,  thirst = 40 },
    cb_dietcola                    = { hunger = 0,  thirst = 40 },
    cb_orangepop                   = { hunger = 0,  thirst = 40 },
    cb_lemonlime                   = { hunger = 0,  thirst = 40 },
    cb_cherrysoda                  = { hunger = 0,  thirst = 40 },
    cb_rootbeer                    = { hunger = 0,  thirst = 40 },
    cb_lemonade                    = { hunger = 0,  thirst = 40 },
    cb_icedtea                     = { hunger = 0,  thirst = 40 },
    cb_orangejuice                 = { hunger = 0,  thirst = 40 },
    cb_applejuice                  = { hunger = 0,  thirst = 40 },
    cb_water                       = { hunger = 0,  thirst = 35 },
    -- Milkshakes
    cb_chocshake                   = { hunger = 10, thirst = 35 },
    cb_vanillashake                = { hunger = 10, thirst = 35 },
    cb_strawshake                  = { hunger = 10, thirst = 35 },
    -- Hot drinks
    cb_coffee                      = { hunger = 0,  thirst = 30 },
    cb_tea                         = { hunger = 0,  thirst = 30 },
    cb_hotchoc                     = { hunger = 5,  thirst = 30 },
    -- Combo meals
    cb_chickenburgermeal           = { hunger = 85, thirst = 40 },
    cb_spicychickenburgermeal      = { hunger = 85, thirst = 40 },
    cb_doublechickenburgermeal     = { hunger = 95, thirst = 40 },
    cb_chickenwrapmeal             = { hunger = 80, thirst = 40 },
    cb_spicywrapmeal               = { hunger = 80, thirst = 40 },
    cb_bucketmeal                  = { hunger = 95, thirst = 40 },
    cb_hotwingsmeal                = { hunger = 75, thirst = 40 },
    cb_stripsmeal                  = { hunger = 75, thirst = 40 },
    cb_nuggetsmeal                 = { hunger = 70, thirst = 40 },
}

Config.Blip = {
    coords = vec3(303.16, -2043.03, 19.27),
    sprite = 106, color = 47, scale = 0.8,
    label = "Cluckin' Bell", display = 4, short = true,
}

Config.Notify = function(src, msg, ntype, duration)
    TriggerClientEvent('rpxcluckinjob:client:notify', src, {
        title    = "Cluckin' Bell",
        message  = msg,
        type     = ntype   or 'info',
        duration = duration or 4000,
    })
end
