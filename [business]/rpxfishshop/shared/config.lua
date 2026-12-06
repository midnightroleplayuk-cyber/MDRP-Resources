Config = {}

Config.JobName      = 'fishshop'
Config.MinGrade     = 0
Config.ManagerGrade = 4
Config.BankAccount  = 'fishshop'

-- Only used if you're on tgiann-bank (Config.Banking = 'tgiann', must be changed) 
Config.TgiannIban = 'FSFISHSHOP001'
Config.Framework    = nil            -- nil = auto-detect | 'qbox' | 'qb'
Config.Banking      = nil            -- nil = auto-detect | 'renewed' | 'tgiann' | 'qb' | 'lg' | 'tgg' | 'okok' | 'qs'
Config.TaxRate      = 0.08
Config.OrderStart   = 100

Config.Kiosks = {
    { coords = vec4(-1268.53, -1207.13, 4.13, 109.56), label = 'Order at Kiosk', prop = 'touchscreen' },
    { coords = vec4(-1270.23, -1202.88, 4.13, 111.98), label = 'Order at Kiosk', prop = 'touchscreen' },
}

Config.DutyLocation = {
    coords = vector3(-1259.11, -1217.33, 5.17), heading = 218.26,
    label = 'Clock In / Out', radius = 1.5,
}

Config.KDSLocation = {
    coords = vector3(-1262.36, -1210.98, 6.32), heading = 340.0,
    label = 'Kitchen Display System', radius = 1.5,
}

Config.Collection = {
    coords = vector3(-1261.88, -1208.63, 5.10), heading = 163.0,
    label = 'Staff Till', radius = 1.5,
}

Config.Collection2 = {
    coords = vector3(-1264.98, -1209.96, 4.83), heading = 163.0,
    label = 'Staff Till 2', radius = 1.5,
}

Config.Freezer = {
    coords = vector3(-1258.87, -1216.00, 5.04), heading = 218.28,
    label = 'Freezer', radius = 1.5,
}

Config.IngredientsFridge = {
    coords = vector3(-1265.58, -1212.33, 5.18), heading = 214.76,
    label = 'Ingredients Fridge', radius = 1.5,
}

Config.FizzyDrinksMachine = {
    coords = vector4(-1260.29, -1210.97, 5.13, 20.62),
    label = 'Pour Fizzy Drinks', radius = 1.0,
    prop = 'prop_food_bs_soda_02',
}

Config.HotDrinksMachine = {
    coords = vector3(-1258.27, -1209.28, 5.21), heading = 214.51,
    label = 'Pour Hot Drinks', radius = 1.0,
}

Config.Sink = {
    coords = vector3(-1260.54, -1213.73, 5.12), heading = 340.0,
    label = 'Wash Hands', radius = 1.0,
}

Config.PrepStation = {
    coords = vector3(-1262.47, -1214.92, 5.18), heading = 217.37,
    label = 'Prep Station', radius = 1.2,
}

Config.PieWarmer = {
    coords = vector3(-1257.03, -1212.66, 5.22), heading = 340.0,
    label = 'Pie Warmer', radius = 1.2,
}

Config.Fryer = {
    coords = vector3(-1256.61, -1213.87, 5.05), heading = 340.0,
    label = 'Use Fryer', radius = 1.2,
}

Config.AssemblyStation = {
    coords = vector3(-1262.16, -1213.67, 5.12), heading = 340.0,
    label = 'Assemble', radius = 1.2,
}

Config.Hob = {
    coords = vector3(-1262.06, -1217.05, 5.05), heading = 340.0,
    label = 'Use The Hob', radius = 1.2,
}

Config.TrayStation = {
    coords = vector3(-1262.58, -1218.66, 5.17), heading = 163.0,
    label = 'Storage', radius = 1.5,
}
Config.TrayStashName = 'rpxfs_kitchen'

Config.FoodWarmer = {
    id = 'FSFoodWarmer', label = 'Fish & Chip Shop Food Warmer',
    coords = vector3(-1263.29, -1217.26, 4.89), radius = 1.2,
    zoneLabel = 'Keep Food Warm',
}

Config.StockRoom = {
    coords = vector3(-1264.75, -1212.03, 5.25), heading = 270.0,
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
        coords = vector3(-1263.01, -1209.19, 4.89), radius = 1.0,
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
    coords = vector3(-1272.95, -1204.33, 4.13),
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
