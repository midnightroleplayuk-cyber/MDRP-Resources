Config.Incidents = {
    minDistance = 75.0,
    refFormat = '%s-%s-%04d',
}

-- Fire classes: ordinary, liquid, electrical, gas, vehicle, metal
-- kind: fire | rtc | rescue
Config.IncidentTypes = {
    domestic = {
        label = 'Domestic house fire', kind = 'fire', class = 'ordinary', priority = 2, weight = 10,
        intensity = 45, growth = 2.2, spreadChance = 0.35, maxFires = 14, structure = true,
        casualties = { 0, 2 }, hazards = { 'Possible persons reported', 'Gas supply' }, operations = { 'isolate_gas', 'isolate_power' },
        explosives = { { label = 'Gas boiler', chance = 0.3, threshold = 70 } }, secondary = { electrical = 0.2 },
        causes = { 'accidental_cooking', 'accidental_smoking', 'electrical_fault', 'deliberate_accelerant', 'undetermined' },
        locations = { vec3(-14.6, -1441.9, 31.1), vec3(1273.4, -1711.8, 54.8), vec3(-1150.3, -1520.6, 10.6), vec3(-1897.0, 642.8, 130.2), vec3(1960.4, 3741.3, 32.3) },
    },
    commercial = {
        label = 'Commercial building fire', kind = 'fire', class = 'ordinary', priority = 2, weight = 7,
        intensity = 50, growth = 2.5, spreadChance = 0.4, maxFires = 18, structure = true,
        casualties = { 0, 3 }, hazards = { 'Occupied premises', 'Live electrics' }, operations = { 'isolate_power' },
        explosives = {}, secondary = { electrical = 0.3 },
        causes = { 'electrical_fault', 'equipment_failure', 'deliberate_accelerant', 'accidental_smoking', 'undetermined' },
        locations = { vec3(25.7, -1347.3, 29.5), vec3(-47.3, -1757.5, 29.4), vec3(373.9, 326.5, 103.6), vec3(1135.7, -982.3, 46.4) },
    },
    industrial = {
        label = 'Industrial fire', kind = 'fire', class = 'ordinary', priority = 1, weight = 4,
        intensity = 60, growth = 3.0, spreadChance = 0.45, maxFires = 22, structure = true,
        casualties = { 0, 2 }, hazards = { 'Gas cylinders', 'Machinery', 'Live electrics' }, operations = { 'isolate_power', 'isolate_gas' },
        explosives = { { label = 'Acetylene cylinders', chance = 0.6, threshold = 65 } }, secondary = { electrical = 0.3, liquid = 0.2 },
        causes = { 'equipment_failure', 'electrical_fault', 'hot_works', 'deliberate_accelerant', 'undetermined' },
        locations = { vec3(717.4, -965.2, 30.4), vec3(2676.3, 1600.4, 24.5), vec3(1075.4, -1962.3, 31.0) },
    },
    vehicle = {
        label = 'Vehicle fire', kind = 'fire', class = 'vehicle', priority = 3, weight = 9,
        intensity = 50, growth = 2.0, spreadChance = 0.15, maxFires = 4, structure = false, wreck = true,
        casualties = { 0, 0 }, hazards = { 'Fuel tank', 'Airbags' }, operations = {},
        explosives = { { label = 'Fuel tank', chance = 0.4, threshold = 80 } }, secondary = { liquid = 0.4 },
        causes = { 'electrical_fault', 'deliberate_accelerant', 'equipment_failure', 'undetermined' },
        locations = { vec3(-73.6, -1105.9, 25.9), vec3(489.7, -1333.3, 29.3), vec3(-1158.4, -1762.1, 3.9), vec3(1185.3, 2652.0, 37.8) },
    },
    electrical = {
        label = 'Electrical fire', kind = 'fire', class = 'electrical', priority = 2, weight = 5,
        intensity = 40, growth = 1.8, spreadChance = 0.3, maxFires = 8, structure = true,
        casualties = { 0, 1 }, hazards = { 'Live electrics' }, operations = { 'isolate_power' },
        explosives = {}, secondary = {},
        causes = { 'electrical_fault', 'equipment_failure', 'undetermined' },
        locations = { vec3(706.5, 130.9, 80.8), vec3(2827.4, 1528.6, 24.6), vec3(-1162.6, -2027.9, 13.2) },
    },
    grass = {
        label = 'Grass and woodland fire', kind = 'fire', class = 'ordinary', priority = 3, weight = 8,
        intensity = 35, growth = 3.2, spreadChance = 0.6, maxFires = 24, structure = false, radius = 70.0,
        casualties = { 0, 0 }, hazards = { 'Rapid spread', 'Changing wind' }, operations = {},
        explosives = {}, secondary = {},
        causes = { 'accidental_smoking', 'deliberate_ignition', 'equipment_failure', 'undetermined' },
        locations = { vec3(-560.5, 5300.7, 70.2), vec3(2418.8, 4791.6, 34.2), vec3(-1588.2, 4499.8, 20.0), vec3(1445.2, 1120.7, 114.3) },
    },
    bin = {
        label = 'Bin fire', kind = 'fire', class = 'ordinary', priority = 4, weight = 9,
        intensity = 25, growth = 1.2, spreadChance = 0.1, maxFires = 3, structure = false,
        casualties = { 0, 0 }, hazards = {}, operations = {},
        explosives = {}, secondary = {},
        causes = { 'deliberate_ignition', 'accidental_smoking', 'undetermined' },
        locations = { vec3(-303.1, -1347.8, 31.3), vec3(147.6, -1050.4, 29.3), vec3(-617.4, -1600.8, 26.8), vec3(1148.6, -778.9, 57.6) },
    },
    aircraft = {
        label = 'Aircraft incident', kind = 'fire', class = 'liquid', priority = 1, weight = 2,
        intensity = 70, growth = 3.5, spreadChance = 0.4, maxFires = 18, structure = false, radius = 55.0,
        casualties = { 1, 3 }, hazards = { 'Aviation fuel', 'Persons on board' }, operations = {},
        explosives = { { label = 'Fuel cell', chance = 0.7, threshold = 75 } }, secondary = { vehicle = 0.3 },
        causes = { 'equipment_failure', 'undetermined' },
        locations = { vec3(-1336.1, -3044.3, 13.9), vec3(1700.4, 3279.6, 41.1), vec3(2126.3, 4805.5, 41.2) },
    },
    fuel_station = {
        label = 'Fuel station fire', kind = 'fire', class = 'liquid', priority = 1, weight = 3,
        intensity = 55, growth = 3.0, spreadChance = 0.4, maxFires = 14, structure = true,
        casualties = { 0, 2 }, hazards = { 'Fuel storage', 'Live electrics' }, operations = { 'isolate_power' },
        explosives = { { label = 'Underground tank vent', chance = 0.5, threshold = 75 } }, secondary = { electrical = 0.2, vehicle = 0.2 },
        causes = { 'accidental_smoking', 'equipment_failure', 'deliberate_accelerant', 'undetermined' },
        locations = { vec3(-70.2, -1761.1, 29.5), vec3(265.6, -1261.3, 29.3), vec3(1208.0, 2660.4, 37.9) },
    },
    warehouse = {
        label = 'Warehouse fire', kind = 'fire', class = 'ordinary', priority = 2, weight = 4,
        intensity = 55, growth = 2.8, spreadChance = 0.45, maxFires = 22, structure = true,
        casualties = { 0, 1 }, hazards = { 'Racking collapse', 'Stored chemicals' }, operations = { 'isolate_power' },
        explosives = { { label = 'Aerosol store', chance = 0.4, threshold = 70 } }, secondary = { liquid = 0.2 },
        causes = { 'electrical_fault', 'deliberate_accelerant', 'accidental_smoking', 'undetermined' },
        locations = { vec3(950.3, -2120.9, 30.5), vec3(-424.1, -2786.9, 6.0), vec3(152.6, -3092.4, 5.9) },
    },
    highrise = {
        label = 'High-rise building fire', kind = 'fire', class = 'ordinary', priority = 1, weight = 2,
        intensity = 55, growth = 2.6, spreadChance = 0.35, maxFires = 16, structure = true,
        casualties = { 1, 4 }, hazards = { 'Persons reported', 'Lift failure', 'Live electrics' }, operations = { 'isolate_power' },
        explosives = {}, secondary = { electrical = 0.2 },
        causes = { 'electrical_fault', 'accidental_cooking', 'accidental_smoking', 'undetermined' },
        locations = { vec3(-70.9, -800.6, 44.2), vec3(-1380.2, -477.6, 31.6), vec3(-266.8, -963.4, 31.2) },
    },
    chemical = {
        label = 'Chemical fire', kind = 'fire', class = 'liquid', priority = 1, weight = 2,
        intensity = 55, growth = 2.5, spreadChance = 0.35, maxFires = 12, structure = true,
        casualties = { 0, 2 }, hazards = { 'Toxic smoke', 'Unknown substance' }, operations = { 'isolate_power' },
        explosives = { { label = 'Pressurised drums', chance = 0.5, threshold = 70 } }, secondary = { metal = 0.15 },
        causes = { 'equipment_failure', 'deliberate_accelerant', 'undetermined' },
        locations = { vec3(3611.6, 3727.8, 29.7), vec3(2702.2, 1509.6, 24.5) },
    },
    gas_leak = {
        label = 'Gas leak / explosion', kind = 'fire', class = 'gas', priority = 1, weight = 3,
        intensity = 40, growth = 1.6, spreadChance = 0.25, maxFires = 8, structure = true,
        casualties = { 0, 2 }, hazards = { 'Escaping gas', 'Explosion risk' }, operations = { 'isolate_gas' },
        explosives = { { label = 'Gas build-up', chance = 0.8, threshold = 55 } }, secondary = {},
        causes = { 'gas_leak', 'equipment_failure', 'undetermined' },
        locations = { vec3(-9.5, -1823.7, 25.4), vec3(1243.4, -360.9, 69.1), vec3(-1101.4, -1641.8, 4.6) },
    },
    marine = {
        label = 'Marine fire', kind = 'fire', class = 'liquid', priority = 2, weight = 2,
        intensity = 50, growth = 2.4, spreadChance = 0.3, maxFires = 10, structure = false,
        casualties = { 0, 2 }, hazards = { 'Fuel on water', 'Persons in water' }, operations = {},
        explosives = { { label = 'Fuel tank', chance = 0.4, threshold = 75 } }, secondary = { vehicle = 0.3 },
        causes = { 'equipment_failure', 'electrical_fault', 'undetermined' },
        locations = { vec3(-797.6, -1426.5, 1.6), vec3(-1606.3, 5258.6, 2.1), vec3(3855.1, 4459.4, 2.8) },
    },
    rtc = {
        label = 'Road traffic collision', kind = 'rtc', priority = 2, weight = 8,
        scenarios = { 'collision', 'rollover', 'multi', 'hgv', 'bus', 'ev', 'fire' },
        hazards = { 'Fuel leak', 'Traffic' }, operations = {},
        causes = { 'undetermined' },
        locations = { vec4(230.6, -858.4, 29.9, 250.0), vec4(-540.4, -282.4, 35.0, 115.0), vec4(1180.7, -1405.8, 34.7, 270.0), vec4(-2245.9, -330.8, 13.2, 240.0), vec4(2416.6, 2896.1, 40.1, 45.0) },
    },
    water_rescue = { label = 'Water rescue', kind = 'rescue', rescue = 'water', priority = 1, weight = 2 },
    flood_rescue = { label = 'Flood rescue', kind = 'rescue', rescue = 'flood', priority = 1, weight = 1 },
    confined_space = { label = 'Confined space rescue', kind = 'rescue', rescue = 'confined', priority = 1, weight = 1 },
    rope_rescue = { label = 'Rope / height rescue', kind = 'rescue', rescue = 'rope', priority = 1, weight = 2 },
    animal_rescue = { label = 'Animal rescue', kind = 'rescue', rescue = 'animal', priority = 3, weight = 3 },
    industrial_rescue = { label = 'Industrial entrapment', kind = 'rescue', rescue = 'industrial', priority = 1, weight = 1 },
    hazmat = { label = 'Hazardous materials incident', kind = 'rescue', rescue = 'hazmat', priority = 1, weight = 2 },
}

Config.Operations = {
    isolate_power = { label = 'Isolate electrical supply', duration = 8, item = nil, convert = { electrical = 'ordinary' }, hazard = 'Live electrics' },
    isolate_gas = { label = 'Isolate gas supply', duration = 10, item = nil, convert = { gas = 'ordinary' }, hazard = 'Gas supply' },
}

-- Staged RTC procedure. Order of the `requires` lists is enforced server-side.
Config.RTC = {
    models = { car = { 'asterope', 'premier', 'tailgater', 'fugitive', 'washington' }, ev = { 'neon', 'raiden', 'voltic' }, hgv = { 'mule', 'benson' }, bus = { 'bus', 'coach' } },
    scenarios = {
        collision = { vehicles = { { class = 'car', casualties = { { seat = -1, entrap = 'door' } } }, { class = 'car', offset = vec3(3.5, 2.0, 0.0), casualties = { { seat = -1, entrap = 'none' } } } } },
        rollover = { vehicles = { { class = 'car', roll = 180.0, casualties = { { seat = -1, entrap = 'roof' } } } } },
        multi = { vehicles = { { class = 'car', casualties = { { seat = -1, entrap = 'dash' } } }, { class = 'car', offset = vec3(4.0, -3.0, 0.0), casualties = { { seat = 0, entrap = 'door' } } }, { class = 'car', offset = vec3(-4.0, 3.5, 0.0), casualties = { { seat = -1, entrap = 'none' } } } } },
        hgv = { vehicles = { { class = 'hgv', casualties = { { seat = -1, entrap = 'dash' } } }, { class = 'car', offset = vec3(0.0, 7.0, 0.0), casualties = { { seat = -1, entrap = 'roof' } } } } },
        bus = { vehicles = { { class = 'bus', casualties = { { seat = -1, entrap = 'none' }, { seat = 0, entrap = 'none' } } } } },
        ev = { vehicles = { { class = 'ev', ev = true, casualties = { { seat = -1, entrap = 'door' } } } } },
        fire = { vehicles = { { class = 'car', onFire = true, casualties = { { seat = -1, entrap = 'door' } } } } },
    },
    actions = {
        assess = { label = 'Scene safety and hazard identification', duration = 6, anim = { 'amb@code_human_police_investigate@idle_a', 'idle_b' } },
        stabilise = { label = 'Stabilise vehicle', duration = 10, item = 'stabilisation_blocks', requires = { 'assess' }, anim = { 'mini@repair', 'fixing_a_ped' } },
        isolate = { label = 'Isolate high-voltage battery', duration = 12, item = 'hv_gloves', qualification = 'rtc', requires = { 'assess' }, onlyEV = true, anim = { 'mini@repair', 'fixing_a_ped' } },
        spill = { label = 'Contain fuel spill', duration = 8, item = 'spill_kit', requires = { 'assess' }, onlyLeak = true, anim = { 'amb@world_human_gardener_plant@male@base', 'base' } },
        glass = { label = 'Glass management', duration = 8, item = 'glass_punch', requires = { 'stabilise' }, anim = { 'melee@small_wpn@streamed_core', 'car_down_attack' } },
        door = { label = 'Remove door (spread and cut)', duration = 14, item = 'hydraulic_spreader', item2 = 'hydraulic_cutter', qualification = 'rtc', requires = { 'stabilise', 'glass' }, anim = { 'anim@heists@box_carry@', 'idle' } },
        pillar = { label = 'Cut pillar', duration = 8, item = 'hydraulic_cutter', qualification = 'rtc', requires = { 'stabilise', 'glass' }, anim = { 'anim@heists@box_carry@', 'idle' } },
        roof = { label = 'Remove roof', duration = 10, qualification = 'rtc', requires = { 'pillars' }, helpers = 2, anim = { 'anim@heists@box_carry@', 'idle' } },
        dash = { label = 'Dash roll', duration = 14, item = 'hydraulic_ram', qualification = 'rtc', requires = { 'door0' }, anim = { 'anim@heists@box_carry@', 'idle' } },
        extricate = { label = 'Extricate casualty', duration = 16, helpers = 2, anim = { 'missfinale_c2ig_11', 'pushcar_offcliff_f' } },
    },
    pillars = { 'A-post (driver)', 'A-post (passenger)', 'B-post (driver)', 'B-post (passenger)', 'C-post (driver)', 'C-post (passenger)' },
    leakChance = 0.5,
}

-- Specialist rescue procedures. Each stage runs in order at the operation point.
Config.Specialist = {
    water = {
        label = 'Water rescue',
        locations = { { op = vec3(-1850.4, -1250.2, 8.6), casualty = vec3(-1862.0, -1266.0, 0.5) }, { op = vec3(-200.6, 4223.4, 44.8), casualty = vec3(-212.0, 4235.0, 30.6) } },
        casualty = 'person', finish = 'swim',
        stages = {
            { key = 'assess', label = 'Talk and assess from the bank', duration = 6 },
            { key = 'throwline', label = 'Deploy throw line', duration = 8, item = 'water_rescue_kit', qualification = 'water_rescue' },
            { key = 'recover', label = 'Recover casualty to bank', duration = 10, qualification = 'water_rescue', uniform = 'water' },
        },
    },
    flood = {
        label = 'Flood rescue',
        locations = { { op = vec3(-1101.0, -1003.0, 2.2), casualty = vec3(-1112.0, -1012.0, 0.8) } },
        casualty = 'person', finish = 'swim',
        stages = {
            { key = 'assess', label = 'Dynamic risk assessment', duration = 6 },
            { key = 'ppe', label = 'Don water rescue PPE and tether', duration = 8, item = 'water_rescue_kit', uniform = 'water' },
            { key = 'wade', label = 'Wading rescue', duration = 14, qualification = 'water_rescue', helpers = 2 },
        },
    },
    confined = {
        label = 'Confined space rescue',
        locations = { { op = vec3(1018.2, -2509.5, 28.3), casualty = vec3(1022.0, -2514.0, 27.0) }, { op = vec3(-1038.8, -1150.3, 2.2), casualty = vec3(-1042.0, -1156.0, 1.0) } },
        casualty = 'person', finish = 'walk',
        stages = {
            { key = 'atmosphere', label = 'Atmospheric monitoring', duration = 8, item = 'gas_monitor' },
            { key = 'ba', label = 'Commit BA team', duration = 6, ba = true },
            { key = 'package', label = 'Package casualty', duration = 12, qualification = 'first_aid' },
            { key = 'extract', label = 'Extract casualty', duration = 12, helpers = 2 },
        },
    },
    rope = {
        label = 'Rope rescue',
        locations = { { op = vec3(-1530.7, 4975.9, 62.2), casualty = vec3(-1536.0, 4970.0, 50.0) }, { op = vec3(-791.4, -219.6, 37.1), casualty = vec3(-791.4, -214.0, 23.0) } },
        casualty = 'person', finish = 'lower',
        stages = {
            { key = 'anchor', label = 'Establish anchor system', duration = 10, item = 'rescue_rope', qualification = 'height' },
            { key = 'rig', label = 'Rig lowering system', duration = 10, item = 'harness', qualification = 'height', uniform = 'height' },
            { key = 'lower', label = 'Lower casualty', duration = 14, qualification = 'height', helpers = 2 },
        },
    },
    animal = {
        label = 'Animal rescue',
        locations = { { op = vec3(2440.0, 4972.0, 46.8), casualty = vec3(2445.0, 4976.0, 46.8) }, { op = vec3(-1180.0, -1500.0, 4.4), casualty = vec3(-1183.0, -1504.0, 4.4) } },
        casualty = 'animal', finish = 'walk', models = { 'a_c_cow', 'a_c_retriever', 'a_c_cat_01', 'a_c_deer' },
        stages = {
            { key = 'calm', label = 'Approach and calm the animal', duration = 8 },
            { key = 'secure', label = 'Secure with animal grasper', duration = 10, item = 'animal_kit' },
            { key = 'free', label = 'Free the animal', duration = 12, helpers = 2 },
        },
    },
    industrial = {
        label = 'Industrial entrapment',
        locations = { { op = vec3(1091.0, -2001.0, 30.9), casualty = vec3(1094.0, -2004.0, 30.9) } },
        casualty = 'person', finish = 'walk',
        stages = {
            { key = 'isolate', label = 'Isolate machinery (lock-out / tag-out)', duration = 10, item = 'machinery_kit' },
            { key = 'spread', label = 'Spread machinery', duration = 14, item = 'hydraulic_spreader', qualification = 'rtc' },
            { key = 'release', label = 'Release casualty', duration = 12, helpers = 2 },
        },
    },
    hazmat = {
        label = 'Hazardous materials',
        locations = { { op = vec3(2671.0, 1640.0, 24.5), casualty = vec3(2680.0, 1648.0, 24.5) }, { op = vec3(-1105.0, -2000.0, 13.2), casualty = vec3(-1112.0, -2010.0, 13.2) } },
        casualty = nil, finish = 'none',
        stages = {
            { key = 'identify', label = 'Identify substance (UN number)', duration = 10, item = 'gas_monitor', qualification = 'hazmat' },
            { key = 'cordon', label = 'Establish inner cordon', duration = 6 },
            { key = 'contain', label = 'Contain the release', duration = 16, item = 'spill_kit', qualification = 'hazmat', uniform = 'hazmat' },
            { key = 'decon', label = 'Decontamination', duration = 12, item = 'decon_kit', qualification = 'hazmat' },
        },
    },
}

Config.Investigation = {
    radius = 45.0,
    originRadius = 3.0,
    openHours = 48,
    causes = {
        accidental_cooking = { category = 'accidental', label = 'Unattended cooking', evidence = { 'Carbonised pan residue', 'Burnt-out hob controls' } },
        accidental_smoking = { category = 'accidental', label = 'Discarded smoking materials', evidence = { 'Cigarette remains', 'Localised char pattern' } },
        electrical_fault = { category = 'equipment', label = 'Electrical fault', evidence = { 'Arc-beaded copper wiring', 'Melted socket outlet' } },
        equipment_failure = { category = 'equipment', label = 'Equipment failure', evidence = { 'Failed appliance component', 'Overheated motor housing' } },
        hot_works = { category = 'accidental', label = 'Hot works', evidence = { 'Welding slag', 'Grinder discs' } },
        gas_leak = { category = 'equipment', label = 'Gas leak', evidence = { 'Fractured gas pipe', 'Displaced fittings' } },
        deliberate_accelerant = { category = 'deliberate', label = 'Deliberate - accelerant', evidence = { 'Accelerant residue sample', 'Pour pattern', 'Fuel container' } },
        deliberate_ignition = { category = 'deliberate', label = 'Deliberate ignition', evidence = { 'Multiple seats of fire', 'Lighter' } },
        undetermined = { category = 'undetermined', label = 'Undetermined', evidence = { 'Severely fire-damaged debris' } },
    },
    categories = { accidental = 'Accidental', deliberate = 'Deliberate', undetermined = 'Undetermined', equipment = 'Equipment-related' },
}

Config.ReportClassifications = { 'Primary fire', 'Secondary fire', 'Chimney fire', 'Special service - RTC', 'Special service - Rescue', 'Special service - Hazmat', 'False alarm - good intent', 'False alarm - malicious', 'False alarm - AFA' }
