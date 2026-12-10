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
    mannys   = { label = "Manny's",     sprite = 767, colour = 0,  scale = 1.00, shortRange = true },
    burger   = { label = 'Burger Bar',  sprite = 770, colour = 0,  scale = 1.00, shortRange = true },
    fookyus  = { label = 'Fook Yus Chip Shop', sprite = 773, colour = 0, scale = 1.00, shortRange = true },
    dvla     = { label = 'DVLA Driving School', sprite = 771, colour = 0, scale = 1.00, shortRange = true },
}

-- Fixed locations. More can be added in game with /mapicon add, those are saved to SQL.
-- label is optional; without it the icon's label is used.
Config.Locations = {

}
