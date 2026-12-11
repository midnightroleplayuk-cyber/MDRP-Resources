Config = {}

-- Which framework to run on: 'auto' (detects kv-core or qb-core/qbx_core) | 'kv' | 'qbcore'. Set it by hand if both are installed.
Config.Framework = 'auto'

-- How the "press E" prompts work: 'auto' = kv-notify zones on kv, a built-in GTA help prompt ("Press E ...") on QBCore.
-- 'kv-notify' | 'builtin' to force one.
Config.Interact = 'auto'

-- /recyclepos prints your coords as a vec4 (F8 console + chat) so you can place peds / spots. Turn off when you are done.
Config.Debug = false

-- The rep system (centers 2-4 locked behind rep, rep gained per box) can be switched off and on by admins in the /recycleadmin panel.
-- That choice is saved in settings.json. Off = every center is open and no rep is gained.

-- When the rep circle (top right) pops up after handing in a box: 'levelup' = only when you reach a new rep level,
-- 'always' = after every box, 'never' = not at all (the level-up notification still shows),
-- 'every' = after every Config.RepPopupEvery boxes (a level up always shows it too).
Config.RepPopup = 'every'
Config.RepPopupEvery = 2

-- Opening hours of all 4 centers. Closed from `close` to `open` (24h clock): 20 -> 8 = closed 8pm to 8am. Players already inside can finish.
-- source = 'game' uses the GTA clock (what players see on their in-game clock), 'server' uses the real clock of the server machine.
Config.Hours = { enabled = true, open = 8, close = 20, source = 'game' }

Config.CollectSeconds = 10          -- length of the collecting progress bar
Config.RepPerDelivery = 1           -- rep gained (shared by all 4 centers) for every box handed in
Config.BoxModel = 'prop_cs_cardbox_01'

-- Config.Peds = {
   --  entry     = 's_m_y_garbage',        -- the ped you press E on outside
    -- clipboard = 's_m_m_dockwork_01',    -- the ped holding the clipboard inside
-- }
Config.Blip = { enabled = false, sprite = 365, colour = 2, scale = 0.8, label = 'Recycling Center' }  -- shared name of all 4 blips

-- ---------------------------------------------------------------------------
-- The inside. All 4 centers lead here.
-- Default = the vanilla LARGE warehouse interior. These are STARTING POINTS: walk around in game, use /recyclepos and
-- adjust them, or swap everything for your own MLO.
-- ---------------------------------------------------------------------------
Config.Interior = {
    -- IPL(s) to load for the inside. Only the LARGE warehouse is needed for the default spawn. They are streamed in when a player gets near
    -- a center and removed again when far away (unloadWhenFar = false keeps them loaded forever). Use ipls = {} for your own MLO.
    ipls = { 'ex_exec_warehouse_placement_interior_2_int_warehouse_l_dlc_milo' },
    unloadWhenFar = true,
    spawn     = vec4(992.4, -3097.8, -39.0, 270.0),    -- where you appear after pressing E on the entry ped (right at the exit door)
    exit      = vec3(992.4, -3097.8, -39.0),           -- the exit door ("!" prompt)
    clipboard = vec4(996.5430, -3103.5620, -39.9999, 272.7454),   -- the clipboard ped: starts the job and takes the box
    areas = {                                          -- DEFAULT collection spots (used until you Save in /recycleadmin; after that they live in crates.json and are edited in game)
        vec3(1010.0, -3105.0, -39.0),
        vec3(1015.0, -3090.0, -39.0),
        vec3(1025.0, -3100.0, -39.0),
        vec3(1030.0, -3088.0, -39.0),
        vec3(1038.0, -3106.0, -39.0),
        vec3(1020.0, -3112.0, -39.0),
    },

    -- The vanilla warehouse comes EMPTY, so crate props can be placed in it with /recycleadmin (Config.Admin).
    -- The warehouse starts with NO crates: you build the layout yourself in game. Crates are saved in crates.json and are the same
    -- in all 4 centers (they all lead to this one warehouse). "Purge all crates" in the menu clears everything.
    -- Local props only (each player's own game), removed when you leave. Set enabled = false if your MLO already has boxes.
    crates = {
        enabled = true,
        -- the crate styles the admin menu can pick from (the first ones that exist on your game build are used as a fallback)
        models = {
            { model = 'ex_prop_crate_closed_bc', label = 'Closed crate (BC)' },
            { model = 'ex_prop_crate_closed_ms', label = 'Closed crate (MS)' },
            { model = 'ex_prop_crate_closed_rw', label = 'Closed crate (RW)' },
            { model = 'ex_prop_crate_med_bc',    label = 'Medium crate' },
            { model = 'prop_box_wood05a',        label = 'Wooden box' },
        },
    },
}

-- ---------------------------------------------------------------------------
-- The 4 recycling centers, dotted around the map. They are ONE job with ONE rep and you work through them in order:
-- minRep = the rep (shared by all 4 centers) you need to be let in. Center 1 is open to everyone, center 2 needs 250, center 3 needs 700, center 4 needs 1200.
-- payMult multiplies the cash (higher centers pay more). All 4 lead to the same warehouse and the same crates.
-- All 4 blips use the same name (Config.Blip.label), so a map list that groups by name shows ONE "Recycling Center" entry.
-- items = what a box from THIS center gives (item name must exist in your framework's items (kv-core items or qb-core shared/items.lua, see QBCORE_INSTALL.md), chance = % to get it, at least one item is always given).
--         A center without `items` falls back to Config.Rewards.Items. Cash (Config.Rewards.Money) is shared; payMult scales it per center.
-- bucket = who can see who inside the warehouse. Players with the SAME bucket number see each other, different numbers are invisible
-- to each other (routing buckets). Now: centers 1 and 4 share a bucket, 2 has its own, 3 has its own. Remove the field for no separation.
-- Coordinates are approximate starting points (the ped is snapped to the ground automatically), move them with /recyclepos.
-- ---------------------------------------------------------------------------
Config.Centers = {
    {   -- Sheffield 810
        label = 'Recycling Center', entry = vec4(746.76, -1399.52, 25.61, 184.06), payMult = 1.00, minRep = 0, bucket = 5101,
        items = {
            { item = 'steel',      label = 'Steel',      min = 1, max = 2, chance = 60 },
            { item = 'scrap_metal',      label = 'Scrap Metal',      min = 1, max = 10, chance = 60 },
            { item = 'aluminum',   label = 'Aluminum',   min = 1, max = 2, chance = 60 },
            { item = 'iron',      label = 'iron',      min = 1, max = 3, chance = 40 },
        },
    },
    {   -- Wigan 115
        label = 'Recycling Center', entry = vec4(1696.19, 4785.37, 41.03, 92.83), payMult = 1.05, minRep = 250, bucket = 5102,
        items = {
            { item = 'steel',      label = 'Steel',      min = 2, max = 4, chance = 100 },
            { item = 'aluminum',   label = 'Aluminum',   min = 1, max = 4, chance = 60 },
            { item = 'scrap_metal',      label = 'Scrap Metal',      min = 1, max = 20, chance = 60 },
            { item = 'iron',      label = 'iron',      min = 1, max = 6, chance = 40 },
            { item = 'silver_ingot',      label = 'silver ingot',      min = 1, max = 3, chance = 40 },
        },
    },
    {   -- York 087
        label = 'Recycling Center', entry = vec4(2923.96, 4486.42, 47.06, 33.11), payMult = 1.10, minRep = 700, bucket = 5103,
        items = {
            { item = 'aluminum',   label = 'Aluminum',   min = 2, max = 8, chance = 100 },
            { item = 'copper',     label = 'Copper',     min = 1, max = 4, chance = 25 },
            { item = 'scrap_metal',      label = 'Scrap Metal',      min = 1, max = 25, chance = 60 },
            { item = 'iron',      label = 'iron',      min = 1, max = 3, chance = 50 },
            { item = 'silver_ingot',      label = 'silver ingot',      min = 1, max = 5, chance = 40 },
            { item = 'gold_ingot',      label = 'gold ingot',      min = 1, max = 3, chance = 40 },

        },
    },
    {   -- Chester 440
        label = 'Recycling Center', entry = vec4(-2953.24, 49.25, 10.61, 349.12), payMult = 1.15, minRep = 1200, bucket = 5101,
        items = {
            { item = 'copper',     label = 'Copper',     min = 2, max = 30, chance = 30 },
            { item = 'steel',      label = 'Steel',      min = 1, max = 3, chance = 20 },
            { item = 'aluminum',   label = 'Aluminum',   min = 1, max = 2, chance = 30 },
            { item = 'scrap_metal',      label = 'Scrap Metal',      min = 1, max = 35, chance = 60 },
            { item = 'rusty_blade',      label = 'rusty_blade',      min = 1, max = 1, chance = 130 },
            { item = 'silver_ingot',      label = 'silver ingot',      min = 1, max = 10, chance = 40 },
            { item = 'gold_ingot',      label = 'gold ingot',      min = 1, max = 7, chance = 40 },
        },
    },
}

-- ---------------------------------------------------------------------------
-- Rep levels (ONE rep shared by all 4 centers). xp = rep needed. rewardMult scales items + cash. zone = width of the green zone in the minigame
-- (0.2 = 20% of the bar, bigger = easier). speed = how fast the marker moves (higher = harder).
-- ---------------------------------------------------------------------------
Config.Levels = {
    { title = 'Trainee',   xp = 0,    rewardMult = 1.00, zone = 0.10, speed = 1.0 },
    { title = 'Sorter',    xp = 250,  rewardMult = 1.15, zone = 0.12, speed = 1.0 },    -- center 2 opens
    { title = 'Handler',   xp = 700,  rewardMult = 1.30, zone = 0.13, speed = 1.05 },   -- center 3 opens
    { title = 'Foreman',   xp = 1200, rewardMult = 1.50, zone = 0.15, speed = 1.1 },    -- center 4 opens
    { title = 'Yard Boss', xp = 2000, rewardMult = 1.80, zone = 0.17, speed = 1.15 },
}

-- The animation while sorting a pile (leaning over the pile). Any dict + clip works; flag 1 = loop, stay in place.
-- Other leaning clips you can try: { dict = 'timetable@maid@cleaning_surface@base', clip = 'base' }
Config.CollectAnim = { dict = 'mini@repair', clip = 'fixing_a_ped', flag = 1 }

Config.Minigame = { TimeoutMs = 9000 }   -- the marker sweeps until you press Enter; no press in this time = miss

-- ---------------------------------------------------------------------------
-- What a delivered box pays. Money is shared by all centers; Items below are only the DEFAULT, each center can have its own `items` list (see Config.Centers).
-- ---------------------------------------------------------------------------
Config.Rewards = {
    Money = { min = 10, max = 30 },
    Items = {
            { item = 'copper',     label = 'Copper',     min = 2, max = 3, chance = 100 },
            { item = 'steel',      label = 'Steel',      min = 1, max = 3, chance = 70 },
            { item = 'iron',      label = 'iron',      min = 1, max = 3, chance = 40 },
            { item = 'aluminum',   label = 'Aluminum',   min = 1, max = 2, chance = 50 },
            { item = 'scrap_metal',      label = 'Scrap Metal',      min = 1, max = 10, chance = 60 },
            { item = 'rusty_blade',      label = 'rusty_blade',      min = 1, max = 1, chance = 130 },
            { item = 'silver_ingot',      label = 'silver ingot',      min = 1, max = 3, chance = 40 },
            { item = 'gold_ingot',      label = 'gold ingot',      min = 1, max = 3, chance = 40 },

    },
}

-- /recycleadmin: opens the crate editor (add / remove crates, change styles). You must be inside the warehouse.
Config.Admin = {
    Command = 'recycleadmin',
    Permission = 'admin',      -- permission needed (kv-core permission, or QBCore ace permission: admin / god / mod)
    MaxCrates = 300,
    MaxPoints = 300,           -- max collection points (piles)
}

-- true when the centers are open at this hour (0-23)
function Config.IsOpenAt(hour)
    local h = Config.Hours
    if not (h and h.enabled) then return true end
    hour = tonumber(hour)
    if not hour then return true end
    if h.open == h.close then return true end
    if h.open < h.close then return hour >= h.open and hour < h.close end
    return hour >= h.open or hour < h.close      -- wraps past midnight
end

function Config.HourLabel(hour)
    return ('%d:00'):format(hour % 24)
end
