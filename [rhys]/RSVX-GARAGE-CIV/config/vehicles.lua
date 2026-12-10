-- Which engine vehicle types belong to which kind of garage.
-- The engine type is read from the vehicle on the server, so a client cannot lie about it.
Config.Kinds = {
    car = { automobile = true, bike = true, trailer = true },
    air = { heli = true, plane = true },
    sea = { boat = true, submarine = true },
}

-- Vehicle categories shown as filters in the UI and usable in a garage's `categories` list.
-- Each one maps to engine vehicle types.
Config.Categories = {
    cars       = { label = 'Cars',        types = { automobile = true } },
    bikes      = { label = 'Motorcycles', types = { bike = true } },
    trailers   = { label = 'Trailers',    types = { trailer = true } },
    helicopters = { label = 'Helicopters', types = { heli = true } },
    planes     = { label = 'Planes',      types = { plane = true } },
    boats      = { label = 'Boats',       types = { boat = true, submarine = true } },
}

-- Models that can never be stored in any garage.
Config.BlacklistedModels = {
    -- rhino = true,
    -- hydra = true,
}

-- Force the engine type for a model the server cannot work out by itself.
-- Only needed for add-on vehicles on ESX that fail to spawn the first time.
-- Types: automobile, bike, boat, heli, plane, submarine, trailer
Config.VehicleTypes = {
    -- mybike = 'bike',
}

-- Display name overrides, by spawn name.
Config.ModelLabels = {
    -- sultanrs = 'Karin Sultan RS',
}

-- GTA vehicle class names shown on cards and in the class filter.
Config.ClassLabels = {
    [0] = 'Compact',
    [1] = 'Saloon',
    [2] = 'SUV',
    [3] = 'Coupé',
    [4] = 'Muscle',
    [5] = 'Sports Classic',
    [6] = 'Sports',
    [7] = 'Super',
    [8] = 'Motorcycle',
    [9] = 'Off-road',
    [10] = 'Industrial',
    [11] = 'Utility',
    [12] = 'Van',
    [13] = 'Cycle',
    [14] = 'Boat',
    [15] = 'Helicopter',
    [16] = 'Plane',
    [17] = 'Service',
    [18] = 'Emergency',
    [19] = 'Military',
    [20] = 'Commercial',
    [21] = 'Train',
    [22] = 'Open Wheel',
}
