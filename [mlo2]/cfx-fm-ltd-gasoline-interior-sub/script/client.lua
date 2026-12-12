-- Disable vanilla LTD interiors

local vanillaLocations = {
    { coords = vector3(-1827.53735,   791.0346,    137.244263) }, -- Vinewood
    { coords = vector3(1704.59216,      4927.60645, 41.0635872) }, -- Grapeseed
    { coords = vector3(1156.76648,   -321.440582,      68.20503) }, -- Mirror Park
    { coords = vector3(-713.713135,    -910.969238,  18.21553)  }, -- Little Seoul
    { coords = vector3(-50.8688354,     -1751.03833,   28.4209366)   }, -- South Side
}

CreateThread(function()
    for _, loc in ipairs(vanillaLocations) do
        local oldinterior = GetInteriorAtCoordsWithType(loc.coords.x, loc.coords.y, loc.coords.z, 'v_gasstation')
        DisableInterior(oldinterior, true)
        UnpinInterior(oldinterior)
    end
end)