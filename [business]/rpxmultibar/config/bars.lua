Config.Bars = {}

Config.Bars['tequilala'] = {
    label = 'Tequi-La-LA',
    job = 'tequilala',
    society = 'tequilala',
    categories = { 'Cocktails', 'Beer', 'Spirits', 'Shots', 'Wine', 'Soft Drinks' },
    grades = { 'trainee', 'bartender', 'senior', 'manager', 'boss' },

    locations = {
        duty = {
            { coords = vec3(-564.94, 282.87, 82.62) }
        },
        crafting = {
            { coords = vec3(-563.03, 285.64, 82.33), label = 'Bar top' }
        },
        cashiers = {
            { coords = vec3(-562.94, 287.44, 82.38), label = 'Main cashier' }
        },
        storage = {
            { coords = vec3(-562.52, 289.22, 82.14), label = 'Bar Storage 1', slots = 50, maxWeight = 100000 },
            { coords = vec3(-561.61, 285.20, 82.05), label = 'Bar Storage 2', slots = 50, maxWeight = 100000 }
        },
        boss = {
            coords = vec3(-558.91, 280.09, 82.48)
        }
    },

    blip = { enabled = true, sprite = 93, colour = 27, scale = 0.8 }
}

Config.Bars['vanilla'] = {
    label = 'Vanilla Unicorn',
    job = 'vanilla',
    society = 'vanilla',
    categories = { 'Cocktails', 'Beer', 'Spirits', 'Shots', 'Wine', 'Soft Drinks' },
    grades = { 'trainee', 'bartender', 'senior', 'manager', 'boss' },

    locations = {
        duty = {
            { coords = vec3(130.80, -1282.33, 29.41) }
        },
        crafting = {
            { coords = vec3(128.60, -1283.51, 29.51), label = 'Bar top' }
        },
        cashiers = {
            { coords = vec3(129.38, -1284.86, 29.46), label = 'Main cashier' }
        },
        storage = {
            { coords = vec3(128.34, -1282.75, 29.09), label = 'Bar Storage 1', slots = 50, maxWeight = 100000 },
            { coords = vec3(132.15, -1285.19, 29.18), label = 'Bar Storage 2', slots = 50, maxWeight = 100000 }
        },
        boss = {
            coords = vec3(133.40, -1286.86, 29.41)
        }
    },

    blip = { enabled = true, sprite = 93, colour = 27, scale = 0.8 }
}

-- Add another bar by copying the block above with a new key — no core files change.
