-- Base-game models as defaults. Swap `model` for your UK appliance packs.
Config.Appliances = {
    pump = {
        label = 'Fire Engine (Pump)', model = 'firetruk', category = 'engine',
        minGrade = 0, qualification = nil, livery = 0, extras = {},
        water = 1800, foam = 200, hoses = 6, reels = true, pumpPressure = 7.0, monitor = nil,
        stations = { 'davis', 'rockford', 'sandy', 'paleto' },
        stock = { extinguisher_water = 1, extinguisher_co2 = 1, extinguisher_powder = 1, glass_punch = 1, stabilisation_blocks = 1, thermal_camera = 1, ba_set = 4 },
    },
    tender = {
        label = 'Water Tender', model = 'firetruk', category = 'tender',
        minGrade = 1, qualification = 'pump_operator', livery = 0, extras = {},
        water = 4500, foam = 400, hoses = 8, reels = true, pumpPressure = 8.0, monitor = { height = 3.2, range = 40.0, flow = 2.0 },
        stations = { 'sandy', 'paleto' },
        stock = { extinguisher_foam = 1, ba_set = 2 },
    },
    tanker = {
        label = 'Water Carrier', model = 'firetruk', category = 'tanker',
        minGrade = 1, qualification = 'pump_operator', livery = 0, extras = {},
        water = 12000, foam = 0, hoses = 2, reels = false, pumpPressure = 6.0, monitor = nil,
        stations = { 'davis', 'sandy' },
        stock = {},
    },
    alp = {
        label = 'Aerial Ladder Platform', model = 'firetruk', category = 'aerial',
        minGrade = 1, qualification = 'aerial', livery = 0, extras = {},
        water = 0, foam = 0, hoses = 2, reels = false, pumpPressure = 8.0, monitor = { height = 28.0, range = 45.0, flow = 2.5, needsFeed = true },
        stations = { 'davis', 'rockford' },
        stock = { rescue_rope = 2, harness = 2 },
    },
    hru = {
        label = 'Heavy Rescue Unit', model = 'ambulance', category = 'rescue',
        minGrade = 1, qualification = 'rtc', livery = 0, extras = {},
        water = 0, foam = 0, hoses = 0, reels = false, pumpPressure = 0, monitor = nil,
        stations = { 'davis', 'sandy' },
        stock = { hydraulic_cutter = 1, hydraulic_spreader = 1, hydraulic_ram = 1, glass_punch = 2, stabilisation_blocks = 2, hv_gloves = 1, spill_kit = 1, machinery_kit = 1 },
    },
    icu = {
        label = 'Incident Command Unit', model = 'fbi2', category = 'command',
        minGrade = 3, qualification = 'incident_command', livery = 0, extras = {},
        water = 0, foam = 0, hoses = 0, reels = false, pumpPressure = 0, monitor = nil,
        stations = { 'davis', 'rockford' },
        stock = { evidence_camera = 1, evidence_bag = 5 },
    },
    hazmat = {
        label = 'Hazardous Materials Unit', model = 'boxville', category = 'hazmat',
        minGrade = 1, qualification = 'hazmat', livery = 0, extras = {},
        water = 0, foam = 0, hoses = 0, reels = false, pumpPressure = 0, monitor = nil,
        stations = { 'davis' },
        stock = { gas_monitor = 2, spill_kit = 2, decon_kit = 1 },
    },
    tru = {
        label = 'Technical Rescue Unit', model = 'riot', category = 'technical',
        minGrade = 1, qualification = nil, livery = 0, extras = {},
        water = 0, foam = 0, hoses = 0, reels = false, pumpPressure = 0, monitor = nil,
        stations = { 'rockford', 'paleto' },
        stock = { rescue_rope = 2, harness = 2, water_rescue_kit = 2, gas_monitor = 1, animal_kit = 1 },
    },
    wildfire = {
        label = 'Wildfire Unit', model = 'sandking', category = 'wildfire',
        minGrade = 0, qualification = nil, livery = 0, extras = {},
        water = 900, foam = 100, hoses = 4, reels = true, pumpPressure = 6.0, monitor = nil,
        stations = { 'sandy', 'paleto' },
        stock = { extinguisher_water = 2, extinguisher_powder = 1 },
    },
}

Config.Garage = {
    platePrefix = 'MFR',
    maintainSeconds = 20,
    refillSeconds = 15,
}
