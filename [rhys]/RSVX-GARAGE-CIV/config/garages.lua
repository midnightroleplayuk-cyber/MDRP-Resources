--[[
    Garage definitions.

    Everything here can also be created, edited and removed in game with /rsvxgarageadmin.
    In-game changes are saved to the database and win over this file for the same id.

    Fields
      label         Name shown in the UI and on the map.
      type          'public' | 'personal' | 'job' | 'gang' | 'impound'
      kind          'car' | 'air' | 'sea'
      coords        Access point (where you open the garage on foot).
      radius        How far from the access point a vehicle can be stored from.
      spawns        One or more vec4 spawn points. The first free one is used.
      blip          false to hide, or { sprite =, colour =, scale = } to override the default.
      categories    Optional list of Config.Categories keys this garage accepts.
      blockedModels Optional { model = true } list this garage refuses.
      allowedModels Optional { model = true } list. If set, nothing else is accepted.
      transferable  Optional true/false override of Config.Transfer.types.

    Job and gang garages
      jobs / gangs  { name = minimum grade } allowed to use the garage.
      storage       'none'       fleet vehicles only
                    'individual' members can also park their own vehicles, each sees only theirs
                    'shared'     vehicles parked here can be taken out by any member
      platePrefix   Up to 4 characters put on the front of fleet vehicle plates.
      vehicles      Fleet list:
                    { model = 'police', label = 'Patrol car', minGrade = 0,
                      livery = 0, extras = { [1] = true, [2] = false }, props = { ... } }
                    `props` takes the same keys your framework's SetVehicleProperties uses.

    Personal garages
      property      Any string your housing script uses to identify the property.
                    Access is granted with /rsvxgarageadmin or the exports in the README.
]]

Config.Garages = {

    -- ------------------------------------------------------------------ public
    legion = {
        label = 'Legion Square',
        type = 'public',
        kind = 'car',
        coords = vec3(215.95, -809.70, 30.73),
        radius = 14.0,
        spawns = {
            vec4(234.19, -787.07, 30.19, 159.6),
            vec4(231.06, -785.92, 30.21, 159.6),
            vec4(227.93, -784.75, 30.23, 159.6),
        },
    },

    motel = {
        label = 'Pink Cage Motel',
        type = 'public',
        kind = 'car',
        coords = vec3(273.43, -343.99, 44.91),
        radius = 14.0,
        spawns = {
            vec4(270.94, -342.96, 43.97, 161.5),
            vec4(274.29, -344.26, 43.97, 161.5),
        },
    },

    san_andreas = {
        label = 'San Andreas Avenue',
        type = 'public',
        kind = 'car',
        coords = vec3(-330.01, -780.33, 33.96),
        radius = 14.0,
        spawns = {
            vec4(-334.44, -780.75, 33.96, 137.5),
            vec4(-337.02, -778.27, 33.96, 137.5),
        },
    },

    spanish_ave = {
        label = 'Spanish Avenue',
        type = 'public',
        kind = 'car',
        coords = vec3(-1160.86, -741.41, 19.63),
        radius = 14.0,
        spawns = {
            vec4(-1163.88, -749.32, 18.42, 35.5),
        },
    },

    caears = {
        label = 'Caesars Car Park',
        type = 'public',
        kind = 'car',
        coords = vec3(69.84, 12.60, 68.96),
        radius = 14.0,
        spawns = {
            vec4(73.21, 10.72, 68.83, 163.5),
        },
    },

    sandy = {
        label = 'Sandy Shores',
        type = 'public',
        kind = 'car',
        coords = vec3(1737.03, 3718.88, 34.05),
        radius = 14.0,
        spawns = {
            vec4(1737.59, 3710.20, 34.14, 20.5),
        },
    },

    paleto = {
        label = 'Paleto Bay',
        type = 'public',
        kind = 'car',
        coords = vec3(105.36, 6613.59, 32.40),
        radius = 14.0,
        spawns = {
            vec4(110.84, 6607.82, 31.86, 265.3),
        },
    },

    -- ---------------------------------------------------------------- aircraft
    lsia_hangar = {
        label = 'LSIA Hangar',
        type = 'public',
        kind = 'air',
        coords = vec3(-1025.34, -3017.54, 13.95),
        radius = 60.0,
        spawns = {
            vec4(-979.20, -2995.51, 13.95, 52.2),
        },
    },

    sandy_airfield = {
        label = 'Sandy Shores Airfield',
        type = 'public',
        kind = 'air',
        coords = vec3(1758.19, 3296.66, 41.14),
        radius = 60.0,
        spawns = {
            vec4(1740.88, 3278.99, 41.09, 189.5),
        },
    },

    -- ------------------------------------------------------------------- boats
    marina = {
        label = 'La Puerta Marina',
        type = 'public',
        kind = 'sea',
        coords = vec3(-794.66, -1510.83, 1.59),
        radius = 40.0,
        spawns = {
            vec4(-793.58, -1501.40, 0.12, 111.5),
        },
    },

    paleto_dock = {
        label = 'Paleto Cove Dock',
        type = 'public',
        kind = 'sea',
        coords = vec3(-277.46, 6637.20, 7.48),
        radius = 40.0,
        spawns = {
            vec4(-289.20, 6637.96, 1.01, 45.5),
        },
    },

    alamo = {
        label = 'Alamo Sea Jetty',
        type = 'public',
        kind = 'sea',
        coords = vec3(1299.24, 4216.69, 33.90),
        radius = 40.0,
        spawns = {
            vec4(1297.82, 4209.61, 30.12, 253.5),
        },
    },

    -- ----------------------------------------------------------------- impound
    impound_davis = {
        label = 'Davis Vehicle Pound',
        type = 'impound',
        kind = 'car',
        coords = vec3(400.45, -1630.87, 29.29),
        radius = 20.0,
        spawns = {
            vec4(407.20, -1645.58, 29.31, 228.8),
            vec4(404.87, -1647.52, 29.29, 228.8),
        },
    },

    -- --------------------------------------------------------------------- job
    police_mrpd = {
        label = 'Mission Row Police',
        type = 'job',
        kind = 'car',
        coords = vec3(454.60, -1017.40, 28.43),
        radius = 18.0,
        jobs = { police = 0 },
        storage = 'individual',
        platePrefix = 'PD',
        spawns = {
            vec4(446.03, -1025.61, 28.65, 4.5),
            vec4(442.26, -1025.89, 28.72, 4.5),
        },
        vehicles = {
            { model = 'police',  label = 'Response Car',   minGrade = 0, livery = 0 },
            { model = 'police2', label = 'Area Car',       minGrade = 1, livery = 0 },
            { model = 'police3', label = 'Traffic Car',    minGrade = 2, livery = 0 },
            { model = 'policet', label = 'Prisoner Van',   minGrade = 1 },
            { model = 'policeb', label = 'Motorcycle',     minGrade = 2 },
            { model = 'police4', label = 'Unmarked Car',   minGrade = 3 },
        },
    },

    police_mrpd_air = {
        label = 'Mission Row Helipad',
        type = 'job',
        kind = 'air',
        coords = vec3(463.00, -982.30, 43.69),
        radius = 25.0,
        jobs = { police = 2 },
        storage = 'none',
        platePrefix = 'NPAS',
        blip = false,
        spawns = {
            vec4(449.17, -981.33, 43.69, 87.2),
        },
        vehicles = {
            { model = 'polmav', label = 'Police Helicopter', minGrade = 2, livery = 0 },
        },
    },

    ambulance_pillbox = {
        label = 'Pillbox Hill Hospital',
        type = 'job',
        kind = 'car',
        coords = vec3(294.58, -574.76, 43.18),
        radius = 18.0,
        jobs = { ambulance = 0 },
        storage = 'individual',
        platePrefix = 'AMB',
        spawns = {
            vec4(290.94, -587.86, 43.19, 340.0),
        },
        vehicles = {
            { model = 'ambulance', label = 'Ambulance', minGrade = 0 },
        },
    },

    fire_davis = {
        label = 'Davis Fire Station',
        type = 'job',
        kind = 'car',
        coords = vec3(201.36, -1656.30, 29.80),
        radius = 20.0,
        jobs = { fire = 0 },
        storage = 'individual',
        platePrefix = 'FRS',
        spawns = {
            vec4(213.20, -1640.52, 29.51, 320.0),
        },
        vehicles = {
            { model = 'firetruk', label = 'Fire Appliance', minGrade = 0 },
        },
    },

    mechanic_bennys = {
        label = "Benny's Workshop",
        type = 'job',
        kind = 'car',
        coords = vec3(-190.62, -1290.26, 31.30),
        radius = 16.0,
        jobs = { mechanic = 0 },
        storage = 'individual',
        platePrefix = 'MECH',
        spawns = {
            vec4(-188.04, -1284.92, 31.30, 270.0),
        },
        vehicles = {
            { model = 'towtruck',  label = 'Recovery Truck', minGrade = 0 },
            { model = 'flatbed',   label = 'Flatbed',        minGrade = 1 },
        },
    },

    -- -------------------------------------------------------------------- gang
    ballas = {
        label = 'Grove Street Lock-up',
        type = 'gang',
        kind = 'car',
        coords = vec3(98.50, -1954.49, 20.84),
        radius = 14.0,
        gangs = { ballas = 0 },
        storage = 'shared',
        blip = false,
        spawns = {
            vec4(93.78, -1961.73, 20.75, 322.0),
        },
        vehicles = {},
    },

    lostmc = {
        label = 'Lost MC Clubhouse',
        type = 'gang',
        kind = 'car',
        coords = vec3(957.25, -129.63, 74.39),
        radius = 14.0,
        gangs = { lostmc = 0 },
        storage = 'individual',
        blip = false,
        spawns = {
            vec4(964.03, -122.57, 74.35, 219.0),
        },
        vehicles = {
            { model = 'daemon', label = 'Club Bike', minGrade = 0 },
        },
    },
}
