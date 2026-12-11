Config = {}

Config.AlwaysLoaded = true
Config.LoadDistance = 2000.0
Config.IslandCentre = vec3(4840.57, -5174.42, 2.0)

Config.Blip = {
    enabled = false,
    sprite = 836,
    colour = 2,
    scale = 0.9,
    label = 'Cayo Perico'
}

Config.Teleports = {
    {
        label = 'Fly to Cayo Perico',
        ped = { model = 'a_m_y_business_02', coords = vec4(-1037.77, -2737.69, 20.17, 330.0) },
        destination = vec4(4446.21, -4444.67, 7.24, 290.0)
    },
    {
        label = 'Fly to Los Santos',
        ped = { model = 'a_m_y_business_02', coords = vec4(4443.98, -4448.86, 7.24, 20.0) },
        destination = vec4(-1042.04, -2745.78, 21.36, 330.0)
    }
}
