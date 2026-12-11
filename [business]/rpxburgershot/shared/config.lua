Config = {}

Config.JobName      = 'burgershot'
Config.MinGrade     = 0
Config.ManagerGrade = 2
Config.BankAccount  = 'burgershot'
Config.Framework    = nil            -- nil = auto-detect | 'qbox' | 'qb'
Config.Banking      = 'apex'            -- nil = auto-detect | 'renewed' | 'tgiann' | 'qb' | 'lg' | 'tgg' | 'okok' | 'qs' | 'apex'
Config.TaxRate      = 0.08
Config.OrderStart   = 100

Config.Kiosks = {
    { coords = vec4(-585.98, -890.02, 25.0, 182.8), label = 'Order at Kiosk' },
--    { coords = vector3(-1182.94, -884.53, 14.82), heading = 163.0, label = 'Order at Kiosk' },
}

Config.DutyLocation = {
    coords = vec3(-579.97, -880.63, 25.0),
    label = 'Clock In / Out', radius = 1.5,
}

Config.KDSLocation = {
    coords =vec3(-582.54, -881.89, 25.0),
    label = 'Kitchen Display System', radius = 1.5,
}

Config.Collection = {
    coords = vec3(-582.54, -881.89, 25.0),
    label = 'Staff Till', radius = 1.5,
}

--[[ Config.Collection2 = {
    coords = vector3(-1191.07, -897.69, 14.48), heading = 163.0,
    label = 'Staff Till 2', radius = 1.5,
} ]]

Config.MeatFridge = {
    coords = vec3(-580.47, -895.0, 25.0),
    label = 'Meat Fridge', radius = 1.5,
}

Config.IngredientsFridge = {
    coords = vec3(-582.12, -895.34, 25.0),
    label = 'Ingredients Fridge', radius = 1.5,
}

Config.FizzyDrinksMachine = {
    coords = vec3(-580.71, -882.2, 25.0),
    label = 'Pour Fizzy Drinks & Get Ice', radius = 1.0,
}

Config.HotDrinksMachine = {
    coords =vec3(-580.71, -882.2, 25.0),
    label = 'Pour Hot Drinks', radius = 1.0,
}

Config.SlushieMachine = {
    coords = vec3(-582.68, -888.57, 25.0),
    label = 'Slushie Machine', radius = 1.0,
}

Config.MilkshakeMachine = {
    coords = vec3(-582.68, -888.57, 25.0),
    label = 'Milkshake Machine', radius = 1.0,
}

Config.DrinksFridge = {
    coords = vec3(-585.31, -892.33, 25.0),
    label = 'Drinks Fridge', radius = 1.5,
}

Config.Sink = {
    coords = vec3(-584.17, -894.47, 25.0),
    label = 'Wash Hands', radius = 1.0,
}

Config.PrepStation = {
    coords = vec3(-580.81, -886.97, 25.0),
    label = 'Prep Station', radius = 1.2,
}

Config.Grill = {
    coords = vec3(-580.77, -883.71, 25.0),
    label = 'Use Grill', radius = 1.2,
}

Config.Fryer = {
    coords = vec3(-580.99, -891.57, 25.0),
    label = 'Use Fryer', radius = 1.2,
}

Config.AssemblyStation = {
    coords = vec3(-580.75, -889.94, 25.0),
    label = 'Assemble Burger', radius = 1.2,
}

Config.TrayStation = {
    coords = vec3(-582.59, -884.94, 25.0),
    label = 'Food Collection', radius = 1.5,
}
Config.TrayStashName = 'rpxbs_kitchen'

Config.FoodWarmer = {
    id = 'BSFoodWarmer', label = 'BurgerShot Food Warmer',
    coords = vec3(-581.21, -880.74, 25.0),
    zoneLabel = 'Food Warmer',
}

Config.StockRoom = {
    coords = vec3(-581.28, -895.35, 25.0),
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
        coords = vec3(-582.59, -884.94, 25.0), radius = 1.0,
        zoneLabel = 'Collect Order - Tray 1',
    },
--    {
--        id = 'BSRestCollection2', label = 'BurgerShot Collection Tray 2',
--        coords = vector3(-1191.64, -898.35, 14.57), radius = 1.0,
--        zoneLabel = 'Collect Order - Tray 2',
--    },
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
