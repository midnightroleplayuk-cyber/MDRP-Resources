Config = {}

-- Framework/Inventory/Target autodetect
Config.Framework = 'auto' -- auto | qb | qbox
Config.Inventory = 'auto' -- auto | qb | qs | ox
Config.Target = 'auto'    -- auto | qb | ox

-- Toggle each activity
Config.Enable = {
    Parcel = true,
    Grave = true,
    ParkingMeter = true,
    Pickpocket = false,
    SmashGrab = false,
    Payphone = true,
    Shoplifting = true,
    Vending = true,
}

Config.PoliceJobs = { 'police', 'sheriff' }
Config.MinPolice = 0

Config.Alert = {
    ParcelSteal = 50,
    ParcelOpen  = 10,
    GraveDig    = 45,
    ParkingMeter= 35,
    Pickpocket  = 25,
    SmashGrab   = 65,
    Payphone    = 30,
    Shoplifting = 70,
    Vending     = 20,
    BlipSeconds = 60,
}

Config.Cooldowns = {
    ParcelSpot = 600,
    GraveSpot = 1800, -- cooldown on each individual grave hole (in seconds)
    ParkingMeter = 900,
    PickpocketPed = 300,
    SmashGrabVeh = 600,
    Payphone = 900,
    ShopSpot = 300,
    Vending = 180,
}

-- XP system
Config.XP = {
    PerSuccess = {
        ParcelSteal = 6,
        ParcelOpen  = 3,
        GraveDig    = 10,
        ParkingMeter= 5,
        Pickpocket  = 6,
        SmashGrab   = 8,
        Payphone    = 5,
        Shoplifting = 5,
        Vending     = 2,
        Sell        = 1,
    },
    Levels = { 0, 50, 125, 250, 450, 700, 1000 },
    PayoutMultPerLevel = 0.03,
    AlertReductionPerLevel = 1.0,
}

-- NPCs
Config.NPC = {
    Parcel = {
        enabled = true,
        model = `g_m_m_chicold_01`,
        coords = vec4(288.44, -1204.37, 29.29, 263.84),
        label = 'Parcel Theft',
    },
    Grave = {
        enabled = true,
        model = `u_m_m_streetart_01`,
        coords = vec4(-1312.56, -765.39, 20.17, 153.07),
        label = 'Grave Digging',
    },
}

-- Grave spots
Config.GraveSpots = {
    vec3(-1732.12, -286.72, 49.88),
    vec3(-1732.73, -278.18, 50.57),
    vec3(-1739.53, -279.96, 49.55),
    vec3(-1741.29, -288.28, 49.12),
}

-- Items
Config.Items = {
    SealedParcel = 'sealed_parcel',
    Shovel = 'shovel',
}

-- Parcel Settings
Config.Parcel = {
    StealSeconds = 8,
    OpenSeconds = 6,
    BoxProp = `prop_cs_cardbox_01`,
    PlaceAnim = { dict = 'anim@heists@box_carry@', name = 'idle' },
}


Config.ParcelAreas = {
    {
        name = 'Mirror Park',
        center = vec3(1217.88, -490.12, 66.21),
        spots = {
            vec3(1207.42, -620.31, 66.44),
            vec3(1248.64, -349.17, 69.21),
            vec3(1260.89, -458.74, 70.52),
            vec3(1103.52, -411.26, 67.56),
        }
    },
    {
        name = 'Vespucci / Del Perro',
        center = vec3(-1187.41, -886.12, 13.89),
        spots = {
            vec3(-1225.61, -1208.31, 8.33),
            vec3(-1132.78, -1456.41, 4.47),
            vec3(-1073.02, -1640.22, 4.50),
            vec3(-1296.34, -1158.28, 4.31),
        }
    },
    {
        name = 'Richman',
        center = vec3(-1582.24, 162.61, 59.29),
        spots = {
            vec3(-1499.12, 80.61, 54.65),
            vec3(-1584.73, 185.43, 58.84),
            vec3(-1714.36, 467.61, 128.11),
            vec3(-1898.21, 132.47, 81.98),
        }
    },
    {
        name = 'East Vinewood',
        center = vec3(894.55, -95.33, 78.76),
        spots = {
            vec3(979.14, -117.91, 74.35),
            vec3(856.88, -106.11, 79.60),
            vec3(970.34, -199.41, 73.21),
            vec3(787.61, -172.48, 74.34),
        }
    },
}

-- Grave Settings
Config.Grave = {
    ShovelPrice = 250,
    DigSeconds = 12,
    DigScenario = 'WORLD_HUMAN_GARDENER_PLANT',
}

-- PICKPOCKET SETTINGS
Config.Pickpocket = {
    WaitMs = 650,

    Reaction = {
        DoNothing = 55,
        RunAway   = 30,
        FightBack = 15,
    },

    CallPoliceOnFailChance = 35,

    BlacklistModels = {
        `s_m_y_cop_01`,
        `s_f_y_cop_01`,
        `s_m_y_hwaycop_01`,
        `s_m_y_sheriff_01`,
        `s_f_y_sheriff_01`,
        `s_m_m_security_01`,
        `s_m_m_paramedic_01`,
        `s_m_y_swat_01`,
        `s_m_m_ciasec_01`,
        `s_m_m_fiboffice_01`,
        `s_m_m_highsec_01`,
        `s_m_m_highsec_02`,
        `mp_s_m_armoured_01`,
        `ig_fbisuit_01`
    },

    BlacklistTypes = {
        [6] = true,
        [27] = true,
        [28] = true
    },

    Anim = {
        dict = 'amb@medic@standing@kneel@idle_a',
        clip = 'idle_a'
    }
}

-- Loot tables
Config.Loot = {}

Config.Loot.Parcel = {
    rolls = 2,
    pool = {
        { item = 'rolex', min = 1, max = 2, chance = 25 },
        { item = 'pnecklace', min = 1, max = 2, chance = 25 },
        { item = 'phone', min = 1, max = 1, chance = 8 },
        { item = 'luxury_watch', min = 1, max = 1, chance = 10 },
        { item = 'gold_bar', min = 1, max = 3, chance = 20 },
        { item = 'pmonkey', min = 1, max = 1, chance = 4 },
    },
    cash = { min = 10, max = 80, chance = 35 },
}

Config.Loot.Grave = {
    rolls = 2,
    pool = {
        { item = 'necklace', min = 1, max = 1, chance = 10 },
        { item = 'rolex', min = 1, max = 1, chance = 4 },
        { item = 'pinkdiamond', min = 1, max = 1, chance = 2 },
        { item = 'pbottle', min = 1, max = 4, chance = 20 },
    },
    cash = { min = 20, max = 140, chance = 30 },
}

Config.Loot.ParkingMeter = {
    cash = { min = 10, max = 60 },
}

Config.Loot.Pickpocket = {
    cash = { min = 15, max = 120 },
}

Config.Loot.SmashGrab = {
    cash = { min = 20, max = 120 },
}

Config.Loot.Payphone = {
    cash = { min = 10, max = 70 },
}

Config.Loot.Vending = {
    pool = {
        { item = 'water_bottle', min = 1, max = 1, chance = 45 },
        { item = 'sandwich', min = 1, max = 1, chance = 45 },
    },
    failRagdollChance = 10
}



Config.Loot.Shoplifting = {
    rolls = 2,
    pool = {
        { item = 'phone', min = 1, max = 1, chance = 35 },
        { item = 'radio', min = 1, max = 1, chance = 25 },
        { item = 'goldchain', min = 1, max = 2, chance = 20 },
        { item = 'rolex', min = 1, max = 1, chance = 10 },
    },
    cash = { min = 5, max = 40, chance = 25 },
}

Config.ShopZones = {
    {
        label = '24/7 Shelf',
        coords = vec3(25.74, -1346.68, 29.50),
        radius = 1.2,
        loot = {
            rolls = 2,
            pool = {
                { item = 'phone', min = 1, max = 1, chance = 35 },
                { item = 'radio', min = 1, max = 1, chance = 25 },
                { item = 'goldchain', min = 1, max = 2, chance = 20 },
                { item = 'rolex', min = 1, max = 1, chance = 10 },
            },
            cash = { min = 5, max = 40, chance = 25 },
        }
    },
}

Config.Sell = {
    Locations = {
        {
            label = 'Fence',
            coords = vec3(124.87, -3193.44, 5.58),
            radius = 1.5,
        },
    },
    Prices = {
        phone = 120,
        radio = 80,
        lockpick = 35,
        goldchain = 160,
        rolex = 320,
        diamond_ring = 450,
        metalscrap = 8,
        bandage = 8,
    }
}

Config.TargetModels = {
    ParkingMeters = {
        `prop_parknmeter_01`,
        `prop_parknmeter_02`,
    },
    Payphones = {
        `prop_phonebox_03`,
        `prop_phonebox_04`,
        `prop_phonebox_01a`,
        `prop_phonebox_01b`,
        `p_phonebox_02_s`,
    },
    Vending = {
        `prop_vend_soda_01`,
        `prop_vend_soda_02`,
        `prop_vend_snak_01`,
        `prop_vend_coffe_01`,
    }
}