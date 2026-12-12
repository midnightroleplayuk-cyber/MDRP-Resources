-- Disable vanilla Barber Shop interiors

local vanillaLocations = {
    { coords = vector3(-278.324158,   6228.18164,    30.71217)   }, -- Paleto
    { coords = vector3(-33.0160065,      -152.317963, 56.0920944) }, -- Vinewood
    { coords = vector3(1212.29236,   -472.808533,      65.22362) }, -- Mirror Park
    { coords = vector3(-1282.87061,    -1117.27551,  6.005688)  }, -- Venice Beach
    { coords = vector3(1931.78516,     3730.23828,   31.8600159)   }, -- Sandy Shores
    { coords = vector3(136.937012,   -1708.16211,     28.3071842) }, -- South Side
}

CreateThread(function()
    for _, loc in ipairs(vanillaLocations) do
        local oldinterior = GetInteriorAtCoordsWithType(loc.coords.x, loc.coords.y, loc.coords.z, 'v_barbers')
        DisableInterior(oldinterior, true)
        UnpinInterior(oldinterior)
    end
end)