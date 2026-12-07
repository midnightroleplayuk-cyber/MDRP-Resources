Config.Bars = {}

Config.Bars['crownpub'] = {
    label = 'Crowm & Anchor',
    job = 'crownpub',
    society = 'crownpub',
    categories = { 'Cocktails', 'Beer', 'Spirits', 'Shots', 'Wine', 'Soft Drinks' },
    grades = { 'trainee', 'bartender', 'senior', 'manager', 'boss' },

    locations = {
        duty = {
            { coords = vec3(354.85, -2132.29, 15.96) }
        },
        crafting = {
            { coords = vec3(357.21, -2132.35, 15.96), label = 'Bar top' }
        },
        cashiers = {
            { coords = vec3(354.85, -2132.29, 15.96), label = 'Main cashier' }
        },
        storage = {
            { coords = vec3(354.6, -2136.3, 15.96), label = 'Bar Storage 1', slots = 50, maxWeight = 100000 },
            { coords = vec3(359.25, -2136.18, 15.96), label = 'Bar Storage 2', slots = 50, maxWeight = 100000 }
        },
        boss = {
            coords = vec3(354.8, -2132.42, 15.96)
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
