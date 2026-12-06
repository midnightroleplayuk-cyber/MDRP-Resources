Config = {}

Config.JobName      = 'burgershot'
Config.MinGrade     = 0
Config.ManagerGrade = 2
Config.BankAccount  = 'burgershot'
Config.Framework    = nil            -- nil = auto-detect | 'qbox' | 'qb'
Config.Banking      = nil            -- nil = auto-detect | 'renewed' | 'tgiann' | 'qb' | 'lg' | 'tgg' | 'okok'
Config.TaxRate      = 0.08
Config.OrderStart   = 100

Config.Kiosks = {
    { coords = vector3(-1180.13, -888.69, 14.81), heading = 163.0, label = 'Order at Kiosk' },
    { coords = vector3(-1182.94, -884.53, 14.82), heading = 163.0, label = 'Order at Kiosk' },
}

Config.DutyLocation = {
    coords = vector3(-1196.06, -900.10, 14.97), heading = 218.26,
    label = 'Clock In / Out', radius = 1.5,
}

Config.KDSLocation = {
    coords = vector3(-1190.66, -897.20, 14.66), heading = 340.0,
    label = 'Kitchen Display System', radius = 1.5,
}

Config.Collection = {
    coords = vector3(-1187.33, -895.21, 14.46), heading = 163.0,
    label = 'Staff Till', radius = 1.5,
}

Config.Collection2 = {
    coords = vector3(-1191.07, -897.69, 14.48), heading = 163.0,
    label = 'Staff Till 2', radius = 1.5,
}

Config.MeatFridge = {
    coords = vector3(-1197.75, -903.38, 14.76), heading = 218.28,
    label = 'Meat Fridge', radius = 1.5,
}

Config.IngredientsFridge = {
    coords = vector3(-1196.84, -904.73, 14.78), heading = 214.76,
    label = 'Ingredients Fridge', radius = 1.5,
}

Config.FizzyDrinksMachine = {
    coords = vector3(-1193.12, -899.02, 14.80), heading = 124.08,
    label = 'Pour Fizzy Drinks & Get Ice', radius = 1.0,
}

Config.HotDrinksMachine = {
    coords = vector3(-1196.74, -888.45, 14.60), heading = 214.51,
    label = 'Pour Hot Drinks', radius = 1.0,
}

Config.SlushieMachine = {
    coords = vector3(-1185.50, -901.15, 14.69), heading = 124.08,
    label = 'Slushie Machine', radius = 1.0,
}

Config.MilkshakeMachine = {
    coords = vector3(-1185.05, -893.59, 14.79), heading = 214.51,
    label = 'Milkshake Machine', radius = 1.0,
}

Config.DrinksFridge = {
    coords = vector3(-1183.64, -899.66, 14.51), heading = 218.28,
    label = 'Drinks Fridge', radius = 1.5,
}

Config.Sink = {
    coords = vector3(-1186.07, -901.61, 14.32), heading = 340.0,
    label = 'Wash Hands', radius = 1.0,
}

Config.PrepStation = {
    coords = vector3(-1183.37, -897.26, 14.47), heading = 217.37,
    label = 'Prep Station', radius = 1.2,
}

Config.Grill = {
    coords = vector3(-1187.03, -902.21, 14.28), heading = 340.0,
    label = 'Use Grill', radius = 1.2,
}

Config.Fryer = {
    coords = vector3(-1188.47, -902.92, 14.27), heading = 340.0,
    label = 'Use Fryer', radius = 1.2,
}

Config.AssemblyStation = {
    coords = vector3(-1182.57, -898.45, 14.48), heading = 340.0,
    label = 'Assemble Burger', radius = 1.2,
}

Config.TrayStation = {
    coords = vector3(-1189.46, -896.77, 14.53), heading = 163.0,
    label = 'Food Collection', radius = 1.5,
}
Config.TrayStashName = 'rpxbs_kitchen'

Config.FoodWarmer = {
    id = 'BSFoodWarmer', label = 'BurgerShot Food Warmer',
    coords = vector3(-1184.85, -900.36, 14.54), radius = 1.2,
    zoneLabel = 'Food Warmer',
}

Config.StockRoom = {
    coords = vector3(-1189.84, -903.56, 14.77), heading = 270.0,
    label = 'Stock Fridge', radius = 1.5,
}

Config.Stashes = {
    kitchen = { id='rpxbs_kitchen',     label='BurgerShot Kitchen',        slots=100, weight=500000   },
    stock   = { id='rpxbs_stock',       label='BurgerShot Stock Room',     slots=200, weight=10000000 },
    warmer  = { id='BSFoodWarmer',      label='BurgerShot Food Warmer',    slots=30,  weight=500000   },
    tray1   = { id='BSRestCollection1', label='Collection Tray 1',         slots=10,  weight=200000   },
    tray2   = { id='BSRestCollection2', label='Collection Tray 2',         slots=10,  weight=200000   },
}

Config.TrayStashes = {
    {
        id = 'BSRestCollection1', label = 'BurgerShot Collection Tray 1',
        coords = vector3(-1186.54, -894.96, 14.48), radius = 1.0,
        zoneLabel = 'Collect Order - Tray 1',
    },
    {
        id = 'BSRestCollection2', label = 'BurgerShot Collection Tray 2',
        coords = vector3(-1191.64, -898.35, 14.57), radius = 1.0,
        zoneLabel = 'Collect Order - Tray 2',
    },
}

Config.CookTimes = {
    wash      = 5000,
    grill     = 5000,
    fryer     = 5000,
    assemble  = 5000,
    slushie   = 5000,
    milkshake = 8000,
    softdrink = 3000,
}

Config.Consumables = {
    bs_heartstopper      = { hunger = 65, thirst = 10 },
    bs_bleeder           = { hunger = 55, thirst = 10 },
    bs_torpedo           = { hunger = 75, thirst = 10 },
    bs_fries             = { hunger = 30, thirst = -5 },
    bs_nuggets           = { hunger = 40, thirst = 5  },
    bs_onion_rings       = { hunger = 25, thirst = 5  },
    bs_chicken_wrap      = { hunger = 50, thirst = 10 },
    bs_cola_small        = { hunger = 0,  thirst = 30 },
    bs_cola_medium       = { hunger = 0,  thirst = 45 },
    bs_cola_large        = { hunger = 0,  thirst = 60 },
    bs_latte             = { hunger = 0,  thirst = 40 },
    bs_cappuccino        = { hunger = 0,  thirst = 40 },
    bs_hot_chocolate     = { hunger = 5,  thirst = 35 },
    bs_espresso          = { hunger = 0,  thirst = 25 },
    bs_tea               = { hunger = 0,  thirst = 35 },
    bs_heartstopper_meal = { hunger = 90, thirst = 65 },
    bs_bleeder_meal      = { hunger = 80, thirst = 60 },
    bs_torpedo_meal      = { hunger = 95, thirst = 65 },
    bs_slushie_blue      = { hunger = 0,  thirst = 45 },
    bs_slushie_red       = { hunger = 0,  thirst = 45 },
    bs_slushie_green     = { hunger = 0,  thirst = 45 },
    bs_milkshake_choc    = { hunger = 10, thirst = 50 },
    bs_milkshake_straw   = { hunger = 10, thirst = 50 },
    bs_milkshake_van     = { hunger = 10, thirst = 50 },
    bs_orange_juice      = { hunger = 0,  thirst = 40 },
    bs_apple_juice       = { hunger = 0,  thirst = 40 },
    bs_lemonade          = { hunger = 0,  thirst = 40 },
    bs_water             = { hunger = 0,  thirst = 35 },
}

Config.Blip = {
    coords = vector3(-1191.21, -890.68, 13.38),
    sprite = 106, color = 1, scale = 0.8,
    label = 'BurgerShot', display = 4, short = true,
}

Config.Notify = function(src, msg, ntype, duration)
    TriggerClientEvent('rpxburgershot:client:notify', src, {
        title    = 'BurgerShot',
        message  = msg,
        type     = ntype   or 'info',
        duration = duration or 4000,
    })
end
