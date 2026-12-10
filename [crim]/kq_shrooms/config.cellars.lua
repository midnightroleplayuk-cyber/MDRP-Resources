Config.cellars = {
    ['cellar_1'] = {
        model = 'kq_shroom_entry',

        -- Blip at each cellar's entrance
        blip = {
            enabled = false,
            sprite = 557,
            color = 31,
            scale = 0.8,
            alpha = 255,
            label = 'Shroom Cellar',
        },

        -- Interior shell offset above the entrance
        shellZOffset = 900.0,

        locations = {
            {
                coords = vec3(2339.27, 2602.60, 45.53),
                rotation = vec3(0, 0, -136),

                -- jobs = { 'gang1', 'mafia' }, -- You can limit the specific cellar location to certain jobs only
                 requiredItem = 'cellar_key', -- You can also set a required item for the cellar
                -- requireBoth = false, -- If both jobs and requiredItem are enabled, you can set whether just one of them is enough or both
            },
            {
                coords = vec3(-272.50, 6410.48, 29.9),
                rotation = vec3(0, 0, 30),
                requiredItem = 'key_blue',
            },
            {
                coords = vec3(1520.46, 6316.74, 23.08),
                rotation = vec3(0, 0, 240),
                requiredItem = 'key_green',
            },
            {
                coords = vec3(1664.08, 4683.77, 42.1),
                rotation = vec3(0, 0, 180),
                requiredItem = 'key_purple',
            },
            {
                coords = vec3(2636.0, 4233.65, 43.8),
                rotation = vec3(0, 0, 224),
                requiredItem = 'key_yellow',
            },
            {
                coords = vec3(788.31, 4189.45, 39.65),
                rotation = vec3(0, 0, 90),
                requiredItem = 'key_baby_blue',
            },
            {
                coords = vec3(-1102.64, 4893.50, 214.53),
                rotation = vec3(0, 0, 156),
                requiredItem = 'key_black',
            },
            {
                coords = vec3(-121.73, 2798.01, 52.15),
                rotation = vec3(0, 0, 97),
                requiredItem = 'key_orange',
            },
            {
                coords = vec3(1366.24, -1736.51, 64.2),
                rotation = vec3(0, 0, 286),
                requiredItem = 'key_pink',
            },
            {
                coords = vec3(-936.89, 845.38, 184.8),
                rotation = vec3(0, 0, 310),
                requiredItem = 'key_red',
            },
        },

        -- Decoration props inside the shell (offsets relative to the shell origin)
        props = {
            { chance = 100, model = 'prop_skid_box_07',        coords = vec3(-1.85, 1.6, 0.01),   rotation = vec3(0, 0, 93) },
            { chance = 100, model = 'prop_wooden_barrel',      coords = vec3(-1.8, -2.5, 0.01),   rotation = vec3(0, 0, 0) },
            { chance = 100, model = 'prop_wooden_barrel',      coords = vec3(-1.82, -3.27, 0.01), rotation = vec3(0, 0, 60) },
            { chance = 100, model = 'prop_ld_rubble_03',       coords = vec3(2.04, 1.98, 0.01),   rotation = vec3(0, 0, 80) },
            { chance = 100, model = 'prop_rub_binbag_06',      coords = vec3(2.12, 0.88, 0.01),   rotation = vec3(0, 0, 10) },
            { chance = 100, model = 'prop_dart_bd_01',         coords = vec3(2.04, -0.24, 1.45),  rotation = vec3(0, 0, 270) },
            { chance = 100, model = 'prop_bucket_01b',         coords = vec3(-2.0, -1.86, 0.03),  rotation = vec3(0, 0, 220) },
            { chance = 100, model = 'prop_rub_litter_07',      coords = vec3(-1.48, 0.8, 0.01),   rotation = vec3(0, 0, 0) },
            { chance = 100, model = 'proc_litter_02',          coords = vec3(-4.14, -2.93, 0.01), rotation = vec3(0, 0, 0) },
            { chance = 100, model = 'prop_wall_vent_03',       coords = vec3(-8.5, -6.95, 1.75),  rotation = vec3(0, 0, 180) },
            { chance = 100, model = 'prop_wall_vent_03',       coords = vec3(-8.5, -2.21, 1.75),  rotation = vec3(0, 0, 0) },
            { chance = 100, model = 'prop_fire_exting_3a',     coords = vec3(-2.9, -6.95, 0.2),   rotation = vec3(0, 0, 180) },

            { chance = 100, model = 'prop_rub_cabinet01',      coords = vec3(-2.95, -2.97, 0.01), rotation = vec3(0, 0, 270) },
            { chance = 50, model = 'bkr_prop_weed_spray_01a', coords = vec3(-2.82, -2.55, 1.12), rotation = vec3(0, 0, 10) },
            { chance = 50, model = 'bkr_prop_weed_spray_01a', coords = vec3(-2.93, -2.78, 1.12), rotation = vec3(0, 0, 255) },
            { chance = 50, model = 'bkr_prop_weed_spray_01a', coords = vec3(-3.15, -2.66, 1.12), rotation = vec3(0, 0, 140) },
            { chance = 100, model = 'prop_cs_trowel',          coords = vec3(-3.05, -3.3, 0.88),  rotation = vec3(270, 0, 340) },
            { chance = 50, model = 'ch_prop_ch_cockroach_tub_01a',          coords = vec3(2.25, -5.6, 0.02),  rotation = vec3(0, 0, 105) },
            { chance = 100, model = 'ng_proc_cigpak01c',          coords = vec3(-2.05, -0.91, 0.85),  rotation = vec3(0, 0, 20) },
        },

        -- Shroom objects (offsets relative to the shell origin)
        shelves = {
            { coords = vec3(2.17, -1.8, 0.01), rotation = vec3(0, 0, 270) },
            { coords = vec3(2.17, -3.6, 0.01), rotation = vec3(0, 0, 270) },
            { coords = vec3(2.17, -5.4, 0.01), rotation = vec3(0, 0, 270) },
        },

        tables = {
            { coords = vec3(-1.76, 0.0, 0.01), rotation = vec3(0, 0, 90) },
        },

        planters = {
            { coords = vec3(-5.05, -4.05, 0.01), rotation = vec3(0, 0, 180) },
            { coords = vec3(-5.06, -5.11, 0.01), rotation = vec3(0, 0, 0) },

            { coords = vec3(-6.59, -4.05, 0.01), rotation = vec3(0, 0, 180) },
            { coords = vec3(-6.60, -5.11, 0.01), rotation = vec3(0, 0, 0) },

            { coords = vec3(-8.13, -4.05, 0.01), rotation = vec3(0, 0, 180) },
            { coords = vec3(-8.14, -5.11, 0.01), rotation = vec3(0, 0, 0) },
        },

        dryingRacks = {
            { coords = vec3(-1.35, -6.0, 0.01), rotation = vec3(0, 0, 180) },
            { coords = vec3(0.07, -6.0, 0.01),  rotation = vec3(0, 0, 180) },
        },

    },
}
