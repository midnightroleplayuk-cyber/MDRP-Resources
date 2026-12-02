Config = {}

-- Ace permission for /mapicon. Example in server.cfg:
--   add_ace group.admin rsvx_mapicons.admin allow
Config.AdminAce = 'rsvx_mapicons.admin'

-- One entry per icon. sprite is the GTA blip slot whose picture stream/minimap.ytd replaces,
-- so it must match the slot the art was pasted over. colour is the GTA blip colour id (the art
-- is white, so this is the colour it shows in). shortRange = only on the minimap when nearby.
-- The four badges are full colour: keep them on colour 0 (white) or the blip colour tints them.
Config.Icons = {
    lasertag = { label = 'Laser Quest', sprite = 761, colour = 1,  scale = 0.85, shortRange = true },
    karting  = { label = 'Go Karting',  sprite = 748, colour = 5,  scale = 0.85, shortRange = true },
    arcade   = { label = 'Arcade',      sprite = 740, colour = 27, scale = 0.85, shortRange = true },
    bowling  = { label = 'Bowling',     sprite = 752, colour = 3,  scale = 0.85, shortRange = true },
    bank     = { label = 'Bank',        sprite = 108, colour = 2,  scale = 0.80, shortRange = true },
    midnight = { label = 'Midnight RP', sprite = 738, colour = 0,  scale = 1.00, shortRange = true },
    police   = { label = 'Police',      sprite = 739, colour = 0,  scale = 1.00, shortRange = true },
    fire     = { label = 'Fire & Rescue', sprite = 743, colour = 0, scale = 1.00, shortRange = true },
    ambulance = { label = 'Ambulance',  sprite = 745, colour = 0,  scale = 1.00, shortRange = true },
}

-- Fixed locations. More can be added in game with /mapicon add, those are saved to SQL.
-- label is optional; without it the icon's label is used.
Config.Locations = {
    { icon = 'lasertag', label = 'Laser Quest, Humane Labs', coords = vec3(3619.7, 3731.5, 28.7) },
    { icon = 'karting',  label = 'Go Karting, Maze Bank Arena', coords = vec3(-254.0, -2026.0, 29.9) },
    { icon = 'bowling',  label = 'Bowling, Sandy Shores',  coords = vec3(1530.0, 3780.0, 34.5) },
    { icon = 'arcade',   label = 'Arcade, Sandy Shores',   coords = vec3(1534.0, 3790.0, 34.5) },

    { icon = 'bank', label = 'Pacific Standard Bank',      coords = vec3(235.0, 216.0, 106.3) },
    { icon = 'bank', label = 'Fleeca Bank, Legion Square', coords = vec3(149.9, -1040.5, 29.4) },
    { icon = 'bank', label = 'Fleeca Bank, Hawick',        coords = vec3(314.2, -278.6, 54.2) },
    { icon = 'bank', label = 'Fleeca Bank, Alta',          coords = vec3(-351.5, -49.5, 49.0) },
    { icon = 'bank', label = 'Fleeca Bank, Rockford Hills',coords = vec3(-1213.0, -330.8, 37.8) },
    { icon = 'bank', label = 'Fleeca Bank, Great Ocean',   coords = vec3(-2962.6, 482.6, 15.7) },
    { icon = 'bank', label = 'Fleeca Bank, Route 68',      coords = vec3(1175.1, 2706.6, 38.1) },
    { icon = 'bank', label = 'Blaine County Savings',      coords = vec3(-112.2, 6469.3, 31.6) },
}
