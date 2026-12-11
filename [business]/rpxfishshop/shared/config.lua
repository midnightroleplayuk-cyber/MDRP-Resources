Config = {}

Config.JobName      = 'fishshop'
Config.MinGrade     = 0
Config.ManagerGrade = 4
Config.BankAccount  = 'fishshop'

-- Only used if you're on tgiann-bank (Config.Banking = 'tgiann', must be changed) 
Config.TgiannIban = 'FSFISHSHOP001'
Config.Framework    = nil            -- nil = auto-detect | 'qbox' | 'qb'
Config.Banking      = 'apex'            -- nil = auto-detect | 'renewed' | 'tgiann' | 'qb' | 'lg' | 'tgg' | 'okok' | 'qs' | 'apex'
Config.TaxRate      = 0.08
Config.OrderStart   = 100

Config.Kiosks = {
    { coords = vec4(1484.59, 3562.21, 35.82, 25.37), label = 'Order at Kiosk', prop = 'touchscreen' },
--    { coords = vec4(-1270.23, -1202.88, 4.13, 111.98), label = 'Order at Kiosk', prop = 'touchscreen' },
}

Config.DutyLocation = {
    coords =vec3(1487.82, 3560.67, 38.32), heading = 218.26,
    label = 'Clock In / Out', radius = 1.5,
}

Config.KDSLocation = {
    coords = vec3(1485.77, 3562.7, 35.82), heading = 340.0,
    label = 'Kitchen Display System', radius = 1.5,
}

Config.Collection = {
    coords = vec3(1486.07, 3561.3, 35.82), heading = 163.0,
    label = 'Staff Till', radius = 1.5,
}

Config.Collection2 = {
    coords = vec3(1486.07, 3561.3, 35.82), heading = 163.0,
    label = 'Staff Till 2', radius = 1.5,
}

Config.Freezer = {
    coords = vec3(1490.48, 3560.59, 38.32), heading = 218.28,
    label = 'Freezer', radius = 1.5,
}

Config.IngredientsFridge = {
    coords = vec3(1490.48, 3560.59, 38.32), heading = 214.76,
    label = 'Ingredients Fridge', radius = 1.5,
}

Config.FizzyDrinksMachine = {
    coords = vec4(1486.5, 3562.6, 35.82, 300.39),
    label = 'Pour Fizzy Drinks', radius = 1.0,
    prop = 'prop_food_bs_soda_02',
}

Config.HotDrinksMachine = {
    coords = vec3(1486.5, 3562.6, 35.82), heading = 214.51,
    label = 'Pour Hot Drinks', radius = 1.0,
}

Config.Sink = {
    coords = vec3(1491.31, 3565.44, 35.82), heading = 340.0,
    label = 'Wash Hands', radius = 1.0,
}

Config.PrepStation = {
    coords = vec3(1488.95, 3561.94, 35.82), heading = 217.37,
    label = 'Prep Station', radius = 1.2,
}

Config.PieWarmer = {
    coords = vec3(1487.76, 3558.36, 35.82), heading = 340.0,
    label = 'Pie Warmer', radius = 1.2,
}

Config.Fryer = {
    coords = vec3(1486.36, 3561.42, 35.82), heading = 340.0,
    label = 'Use Fryer', radius = 1.2,
}

Config.AssemblyStation = {
    coords = vec3(1487.06, 3559.74, 35.82), heading = 340.0,
    label = 'Assemble', radius = 1.2,
}

Config.Hob = {
    coords = vec3(1486.86, 3560.52, 35.82), heading = 340.0,
    label = 'Use The Hob', radius = 1.2,
}

Config.TrayStation = {
    coords = vec3(1486.31, 3560.89, 35.82), heading = 163.0,
    label = 'Storage', radius = 1.5,
}
Config.TrayStashName = 'rpxfs_kitchen'

Config.FoodWarmer = {
    id = 'FSFoodWarmer', label = 'Fish & Chip Shop Food Warmer',
    coords = vec3(1487.02, 3559.76, 35.82), radius = 1.2,
    zoneLabel = 'Keep Food Warm',
}

Config.StockRoom = {
    coords = vec3(1490.28, 3560.72, 38.32), heading = 270.0,
    label = 'Stock Fridge', radius = 1.5,
}

Config.Stashes = {
    kitchen = { id='rpxfs_kitchen',     label='Fish & Chip Shop Kitchen',        slots=100, weight=500000   },
    stock   = { id='rpxfs_stock',       label='Fish & Chip Shop Stock Room',     slots=200, weight=10000000 },
    warmer  = { id='FSFoodWarmer',      label='Fish & Chip Shop Food Warmer',    slots=30,  weight=500000   },
    tray1   = { id='FSRestCollection1', label='Collection Tray 1',         slots=10,  weight=200000   },
    tray2   = { id='FSRestCollection2', label='Collection Tray 2',         slots=10,  weight=200000   },
}

Config.TrayStashes = {
    {
        id = 'FSRestCollection1', label = 'Fish & Chip Shop Collection Tray 1',
        coords = vec3(1486.31, 3560.89, 35.82), radius = 1.0,
        zoneLabel = 'Collect Order \226\128\148 Tray 1',
    },
}

Config.CookTimes = {
    wash      = 5000,
    warmer    = 5000,
    fryer     = 5000,
    assemble  = 5000,
    fizzy     = 3000,
    hot       = 4000,
}

Config.Consumables = {
    fs_cod                 = { hunger = 45, thirst = 0  },
    fs_haddock              = { hunger = 45, thirst = 0  },
    fs_plaice               = { hunger = 40, thirst = 0  },
    fs_scampi               = { hunger = 35, thirst = 0  },
    fs_fishcake             = { hunger = 25, thirst = 0  },
    fs_chips                = { hunger = 30, thirst = -5 },
    fs_largechips           = { hunger = 45, thirst = -5 },
    fs_chipbutty            = { hunger = 40, thirst = -5 },
    fs_jumbosausage         = { hunger = 30, thirst = 0  },
    fs_batteredsausage      = { hunger = 30, thirst = 0  },
    fs_saveloy               = { hunger = 30, thirst = 0 },
    fs_steakpie             = { hunger = 50, thirst = 0  },
    fs_chickenmushroompie   = { hunger = 50, thirst = 0  },
    fs_cheeseonionpie       = { hunger = 45, thirst = 0  },
    fs_chickennuggets       = { hunger = 35, thirst = 5  },
    fs_chickenstrips        = { hunger = 40, thirst = 5  },
    fs_cola                 = { hunger = 0,  thirst = 40 },
    fs_orangepop            = { hunger = 0,  thirst = 40 },
    fs_lemonade             = { hunger = 0,  thirst = 40 },
    fs_water                = { hunger = 0,  thirst = 35 },
    fs_orangejuice          = { hunger = 0,  thirst = 40 },
    fs_applejuice           = { hunger = 0,  thirst = 40 },
    fs_tea                  = { hunger = 0,  thirst = 35 },
    fs_coffee               = { hunger = 0,  thirst = 30 },
    fs_whitecoffee          = { hunger = 0,  thirst = 35 },
    fs_hotchocolate         = { hunger = 5,  thirst = 35 },
    fs_codmeal               = { hunger = 75, thirst = 0 },
    fs_haddockmeal            = { hunger = 75, thirst = 0 },
    fs_plaicemeal             = { hunger = 70, thirst = 0 },
    fs_scampimeal             = { hunger = 70, thirst = 0 },
    fs_steakpiemeal           = { hunger = 80, thirst = 0 },
    fs_chickenmushroompiemeal = { hunger = 80, thirst = 0 },
    fs_cheeseonionpiemeal     = { hunger = 75, thirst = 0 },
    fs_jumbosausagemeal       = { hunger = 65, thirst = 0 },
    fs_batteredsausagemeal    = { hunger = 65, thirst = 0 },
    fs_mushypeas    = { hunger = 15, thirst = 0 },
    fs_currysauce   = { hunger = 5,  thirst = 0 },
    fs_gravy        = { hunger = 5,  thirst = 0 },
    fs_bakedbeans   = { hunger = 15, thirst = 0 },
    fs_pickledonion = { hunger = 5,  thirst = 0 },
    fs_pickledegg   = { hunger = 10, thirst = 0 },
}

Config.Blip = {
    coords = vec3(1486.31, 3560.89, 35.82),
    sprite = 86, color = 1, scale = 0.8,
    label = 'Fish & Chip Shop', display = 4, short = true,
}

Config.Notify = function(src, msg, ntype, duration)
    TriggerClientEvent('rpxfishshop:client:notify', src, {
        title    = 'Fish & Chip Shop',
        message  = msg,
        type     = ntype   or 'info',
        duration = duration or 4000,
    })
end

-- Phone app (optional) - install the separate resource `rpxfishshopapp`.
-- Nothing to configure here; the app auto-detects lb-phone / qs-smartphone / yseries / sky_phone.
