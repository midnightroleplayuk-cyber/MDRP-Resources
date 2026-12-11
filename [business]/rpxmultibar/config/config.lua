Config = {}

-- ==========================================================
-- CORE INTEGRATIONS — change these
-- ==========================================================
Config.Framework = 'qbox'          -- 'qb' | 'qbox'
Config.Target    = 'ox_target'   -- 'ox_target' | 'qb-target'
Config.Inventory = 'ox_inventory' -- 'ox_inventory' | 'qb-inventory' | 'qs-inventory'
Config.Banking   = 'apex'     -- 'renewed' | 'tgiann' | 'qb' | 'okok' | 'lgmods' | 'tgg' | 'nn' | 'qs' | 'apex'

-- ONLY needed for Config.Banking = 'nn' (Nano Banking). Nano works on
-- real account numbers, not arbitrary society names, and has no
-- "create business account" export — create these accounts yourself
-- in-game first, then map each bar's society key to its real account
-- number here.
Config.NanoBankingAccounts = {
    -- tequilala = 'NN-XXXX-XXXX',
    -- vu  = 'NN-7107-1771',
}

Config.Debug = false

-- ==========================================================
-- ALCOHOL / DRUNK SYSTEM
-- ==========================================================
Config.AlcoholDecay = 1              
Config.AlcoholDecayInterval = 60000  

Config.DrunkLevels = {
    { name = 'Sober',      min = 0,   max = 9,   cameraShake = 0.0, movement = 1.0,  stumble = false },
    { name = 'Tipsy',      min = 10,  max = 25,  cameraShake = 0.1, movement = 1.0,  stumble = false },
    { name = 'Buzzed',     min = 26,  max = 50,  cameraShake = 0.2, movement = 0.95, stumble = false },
    { name = 'Drunk',      min = 51,  max = 75,  cameraShake = 0.4, movement = 0.85, stumble = true },
    { name = 'Very Drunk', min = 76,  max = 100, cameraShake = 0.6, movement = 0.7,  stumble = true },
    { name = 'Wasted',     min = 101, max = 999, cameraShake = 1.0, movement = 0.5,  stumble = true }
}

Config.AlcoholStrength = {
    beer = 5,
    lager = 6,
    cider = 5,
    vodka = 20,
    whiskey = 25,
    rum = 18,
    gin = 20,
    tequila = 22
}

Config.SoberingItems = {
    water_bottle = 5,
    coffee = 10,
    energy_drink = 8,
    milk = 7
}

Config.SoberingPrices = {
    water_bottle = 4,
    coffee = 5,
    energy_drink = 7,
    milk = 5
}

Config.SoberingSalePrices = {
    water_bottle = 6,
    coffee = 7,
    energy_drink = 10,
    milk = 7
}

Config.ThirstBoost = 15

Config.DrinkProgressMs = 3500

Config.CraftAnim = {
    dict = 'mini@repair',
    clip = 'fixing_a_ped',
    flag = 49
}

Config.DrinkAnim = {
    dict = 'amb@world_human_drinking@coffee@male@idle_a',
    clip = 'idle_c',
    flag = 49
}

Config.DrinkProp = {
    model = 'p_ing_coffeecup_02',
    bone = 28422, 
    pos = vec3(0.01, -0.01, 0.0),
    rot = vec3(0.0, 0.0, 0.0)
}

Config.Supplier = {
    coords = vec3(462.46, -694.05, 27.42),
    heading = 00.0,
    label = 'Wholesale Drinks Supplier',
    pedModel = `s_m_y_barman_01`,
    blip = {
        enabled = true,
        sprite = 478,
        colour = 5,
        scale = 0.75,
        minGrade = 0
    }
}

Config.IngredientPrices = {
    whiskey = 15, vodka = 15, rum = 15, gin = 15, tequila = 15,
    cola = 3, ice = 1, lime = 2, mint = 2, sugar = 2, salt = 1,
    pineapple = 4, coconut = 4, orange = 3,
    lager_keg = 20, ale_keg = 22, cider_keg = 20, stout_keg = 24,
    sambuca = 15, red_wine_bottle = 12, white_wine_bottle = 12, champagne_bottle = 25
}

Config.IngredientYield = {
    lager_keg = 15, ale_keg = 15, cider_keg = 15, stout_keg = 15,
    red_wine_bottle = 8, white_wine_bottle = 8,
    champagne_bottle = 6
}
