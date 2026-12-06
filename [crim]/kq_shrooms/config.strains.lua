-- Syringe prop used during the spore injection minigame
Config.syringeProp = 'kq_shroom_syringe'

-- Raw substrates
-- You can use this to add more substrate types if you wish
Config.substrates = {
    ['grain'] = {
        label = 'Grain substrate',

        item = 'kq_shroom_substrate_grain',

        prop = 'kq_grain_bag',
        soilProp = 'kq_shroom_planter_soil_grain',
        colonizedTint = 0,
        uncolonizedTint = 1,
    },
    ['compost'] = {
        label = 'Compost substrate',

        item = 'kq_shroom_substrate_compost',

        prop = 'kq_compost_bag',
        soilProp = 'kq_shroom_planter_soil_compost',
        colonizedTint = 0,
        uncolonizedTint = 2,
    },
    ['sawdust'] = {
        label = 'Sawdust substrate',

        item = 'kq_shroom_substrate_sawdust',

        prop = 'kq_sawdust_bag',
        soilProp = 'kq_shroom_planter_soil_sawdust',
        colonizedTint = 0,
        uncolonizedTint = 3,
    },
}

-- Strains
-- You can modify, remove and add new strains. Make sure that all strains have definitions for all existing substrates
Config.strains = {
    ['golden_teacher'] = {
        label = 'Golden Teacher',

        item = 'kq_shroom_spores_golden_teacher',

        -- Syringe texture variation used during the injection minigame
        color = 1,

        -- Spores of this strain recovered when its used soil is cleared out (random min..max)
        sporeRefund = { min = 0, max = 1 },

        shroom = {
            yield = { min = 8, max = 14 }, -- base shroom count per one grow

            harvestItem = 'kq_shroom_golden_teacher', -- given per fully grown shroom harvested
            driedItem = 'kq_shroom_golden_teacher_dried', -- given per dried shroom collected off a drying rack

            growthDuration = 15, -- growth time in minutes (planter)

            dryingDuration = 20, -- drying time in minutes (drying rack)

            baseMoldChance = 15, -- chance for each shroom to get moldy during the entire growth process
            overMoisturizedMoldChance = 60, -- mold chance for each shroom while the planter is over-moisturized (moisture > 100)
            moldSpreadChance = 40, -- % chance a full-mold shroom infects its nearest neighbour when it's due to spread

            -- rackRotation = lay angle on the drying rack
            models = {
                growing = {
                    { model = 'kq_shroom_1', moldHalf = 'kq_shroom_mold_1', moldFull = 'kq_shroom_mold_full_1' },
                    { model = 'kq_shroom_2', moldHalf = 'kq_shroom_mold_2', moldFull = 'kq_shroom_mold_full_2' },
                },
                grown = {
                    { model = 'kq_shroom_3', moldHalf = 'kq_shroom_mold_3', moldFull = 'kq_shroom_mold_full_3', rackRotation = vec3(55.0, 0.0, 180.0) },
                },
                dried = {
                    { model = 'kq_shroom_dried_1', rackRotation = vec3(80.0, 0.0, 180.0) },
                    { model = 'kq_shroom_dried_2', rackRotation = vec3(80.0, 0.0, 180.0) },
                },
            },

            -- Duration and intensity of the high effect after eating the dried shroom
            effect = {
                duration = 120, -- time in seconds
                intensity = 0.4, -- intensity of the shroom effect (0 - 1)
            },
        },

        substrates = {
            ['grain'] = {
                item = 'kq_shroom_substrate_grain_golden_teacher',
                colonizedItem = 'kq_shroom_substrate_grain_golden_teacher_colonized',

                growthSpeed = 1.0,
                moldRatio = 1.0,
                yield = 1.0,

                colonizationDuration = 15, -- time in minutes

                bagsRequired = 3, -- colonized bags needed in a planter to start growing
            },
            ['compost'] = {
                item = 'kq_shroom_substrate_compost_golden_teacher',
                colonizedItem = 'kq_shroom_substrate_compost_golden_teacher_colonized',

                growthSpeed = 1.3,
                moldRatio = 1.15,
                yield = 1.0,

                colonizationDuration = 10, -- time in minutes

                bagsRequired = 3, -- colonized bags needed in a planter to start growing
            },
            ['sawdust'] = {
                item = 'kq_shroom_substrate_sawdust_golden_teacher',
                colonizedItem = 'kq_shroom_substrate_sawdust_golden_teacher_colonized',

                growthSpeed = 0.7,
                moldRatio = 1.0,
                yield = 1.25,

                colonizationDuration = 12, -- time in minutes

                bagsRequired = 3, -- colonized bags needed in a planter to start growing
            },
        }
    },

    ['blue_meanies'] = {
        label = 'Blue Meanies',

        item = 'kq_shroom_spores_blue_meanies',

        -- Syringe texture variation used during the injection minigame
        color = 3,

        -- Spores of this strain recovered when its used soil is cleared out (random min..max)
        sporeRefund = { min = 0, max = 1 },

        shroom = {
            yield = { min = 7, max = 13 }, -- base shroom count range, rolled per plant (then * substrate yield)

            harvestItem = 'kq_shroom_blue_meanies', -- given per fully grown shroom harvested
            driedItem = 'kq_shroom_blue_meanies_dried', -- given per dried shroom collected off a drying rack

            growthDuration = 22, -- growth time in minutes (planter)

            dryingDuration = 20, -- drying time in minutes (drying rack)

            baseMoldChance = 10, -- chance for each shroom to get moldy during the entire growth process
            overMoisturizedMoldChance = 60, -- mold chance for each shroom while the planter is over-moisturized (moisture > 100)
            moldSpreadChance = 40, -- % chance a full-mold shroom infects its nearest neighbour when it's due to spread

            models = {
                growing = {
                    { model = 'kq_shroom_1', moldHalf = 'kq_shroom_mold_1', moldFull = 'kq_shroom_mold_full_1', tintColor = 3 },
                    { model = 'kq_shroom_2', moldHalf = 'kq_shroom_mold_2', moldFull = 'kq_shroom_mold_full_2', tintColor = 3 },
                },
                grown = {
                    { model = 'kq_shroom_3', moldHalf = 'kq_shroom_mold_3', moldFull = 'kq_shroom_mold_full_3', rackRotation = vec3(55.0, 0.0, 180.0), tintColor = 3 },
                },
                dried = {
                    { model = 'kq_shroom_dried_1', rackRotation = vec3(80.0, 0.0, 180.0), tintColor = 3 },
                    { model = 'kq_shroom_dried_2', rackRotation = vec3(80.0, 0.0, 180.0), tintColor = 3 },
                },
            },

            effect = {
                duration = 120, -- time in seconds
                intensity = 0.5,
            },
        },

        substrates = {
            ['grain'] = {
                item = 'kq_shroom_substrate_grain_blue_meanies',
                colonizedItem = 'kq_shroom_substrate_grain_blue_meanies_colonized',

                growthSpeed = 1.0,
                moldRatio = 1.0,
                yield = 1.0,

                colonizationDuration = 15, -- time in minutes

                bagsRequired = 3, -- colonized bags needed in a planter to start growing
            },
            ['compost'] = {
                item = 'kq_shroom_substrate_compost_blue_meanies',
                colonizedItem = 'kq_shroom_substrate_compost_blue_meanies_colonized',

                growthSpeed = 1.3,
                moldRatio = 1.15,
                yield = 1.0,

                colonizationDuration = 10, -- time in minutes

                bagsRequired = 3, -- colonized bags needed in a planter to start growing
            },
            ['sawdust'] = {
                item = 'kq_shroom_substrate_sawdust_blue_meanies',
                colonizedItem = 'kq_shroom_substrate_sawdust_blue_meanies_colonized',

                growthSpeed = 0.7,
                moldRatio = 1.0,
                yield = 1.25,

                colonizationDuration = 12, -- time in minutes

                bagsRequired = 3, -- colonized bags needed in a planter to start growing
            },
        }
    },

    ['penis_envy'] = {
        label = 'Penis Envy',

        item = 'kq_shroom_spores_penis_envy',

        -- Syringe texture variation used during the injection minigame
        color = 7,

        sporeRefund = { min = 0, max = 1 },

        shroom = {
            yield = { min = 12, max = 15 },

            harvestItem = 'kq_shroom_penis_envy',
            driedItem = 'kq_shroom_penis_envy_dried',

            growthDuration = 20,
            dryingDuration = 30,

            baseMoldChance = 10,
            overMoisturizedMoldChance = 60,
            moldSpreadChance = 60,

            -- Own model set (kq_shroom2_*): _1 growing, _2 grown, _dried_1/2 dried
            models = {
                growing = {
                    { model = 'kq_shroom2_1', moldHalf = 'kq_shroom2_mold_1', moldFull = 'kq_shroom2_mold_full_1', tintColor = 0 },
                },
                grown = {
                    { model = 'kq_shroom2_2', moldHalf = 'kq_shroom2_mold_2', moldFull = 'kq_shroom2_mold_full_2', rackRotation = vec3(88.0, 0.0, 180.0), tintColor = 0 },
                },
                dried = {
                    { model = 'kq_shroom2_dried_1', rackRotation = vec3(88.0, 0.0, 180.0), tintColor = 0 },
                    { model = 'kq_shroom2_dried_2', rackRotation = vec3(88.0, 0.0, 180.0), tintColor = 0 },
                },
            },

            effect = {
                duration = 120,
                intensity = 0.6,
            },
        },

        substrates = {
            ['grain'] = {
                item = 'kq_shroom_substrate_grain_penis_envy',
                colonizedItem = 'kq_shroom_substrate_grain_penis_envy_colonized',

                growthSpeed = 1.0,
                moldRatio = 1.0,
                yield = 1.0,

                colonizationDuration = 15,

                bagsRequired = 3,
            },
            ['compost'] = {
                item = 'kq_shroom_substrate_compost_penis_envy',
                colonizedItem = 'kq_shroom_substrate_compost_penis_envy_colonized',

                growthSpeed = 1.3,
                moldRatio = 1.15,
                yield = 1.0,

                colonizationDuration = 10,

                bagsRequired = 3,
            },
            ['sawdust'] = {
                item = 'kq_shroom_substrate_sawdust_penis_envy',
                colonizedItem = 'kq_shroom_substrate_sawdust_penis_envy_colonized',

                growthSpeed = 0.7,
                moldRatio = 1.0,
                yield = 1.25,

                colonizationDuration = 12,

                bagsRequired = 3,
            },
        }
    },

    ['pink_penis_envy'] = {
        label = 'Pink Penis Envy',

        item = 'kq_shroom_spores_pink_penis_envy',

        -- Syringe texture variation used during the injection minigame
        color = 8,

        sporeRefund = { min = 0, max = 1 },

        shroom = {
            yield = { min = 11, max = 14 },

            harvestItem = 'kq_shroom_pink_penis_envy',
            driedItem = 'kq_shroom_pink_penis_envy_dried',

            growthDuration = 26,
            dryingDuration = 30,

            baseMoldChance = 10,
            overMoisturizedMoldChance = 60,
            moldSpreadChance = 60,

            -- Same models as Penis Envy, tinted pink (tintColor = 8)
            models = {
                growing = {
                    { model = 'kq_shroom2_1', moldHalf = 'kq_shroom2_mold_1', moldFull = 'kq_shroom2_mold_full_1', tintColor = 8 },
                },
                grown = {
                    { model = 'kq_shroom2_2', moldHalf = 'kq_shroom2_mold_2', moldFull = 'kq_shroom2_mold_full_2', rackRotation = vec3(88.0, 0.0, 180.0), tintColor = 8 },
                },
                dried = {
                    { model = 'kq_shroom2_dried_1', rackRotation = vec3(88.0, 0.0, 180.0), tintColor = 8 },
                    { model = 'kq_shroom2_dried_2', rackRotation = vec3(88.0, 0.0, 180.0), tintColor = 8 },
                },
            },

            effect = {
                duration = 120,
                intensity = 0.6,
            },
        },

        substrates = {
            ['grain'] = {
                item = 'kq_shroom_substrate_grain_pink_penis_envy',
                colonizedItem = 'kq_shroom_substrate_grain_pink_penis_envy_colonized',

                growthSpeed = 1.0,
                moldRatio = 1.0,
                yield = 1.0,

                colonizationDuration = 15,

                bagsRequired = 3,
            },
            ['compost'] = {
                item = 'kq_shroom_substrate_compost_pink_penis_envy',
                colonizedItem = 'kq_shroom_substrate_compost_pink_penis_envy_colonized',

                growthSpeed = 1.3,
                moldRatio = 1.15,
                yield = 1.0,

                colonizationDuration = 10,

                bagsRequired = 3,
            },
            ['sawdust'] = {
                item = 'kq_shroom_substrate_sawdust_pink_penis_envy',
                colonizedItem = 'kq_shroom_substrate_sawdust_pink_penis_envy_colonized',

                growthSpeed = 0.7,
                moldRatio = 1.0,
                yield = 1.25,

                colonizationDuration = 12,

                bagsRequired = 3,
            },
        }
    },

    ['enigma'] = {
        label = 'Enigma',

        item = 'kq_shroom_spores_enigma',

        -- Syringe texture variation used during the injection minigame
        color = 14,

        sporeRefund = { min = 0, max = 1 },

        shroom = {
            yield = { min = 7, max = 11 },

            harvestItem = 'kq_shroom_enigma',
            driedItem = 'kq_shroom_enigma_dried',

            growthDuration = 35,
            dryingDuration = 40,

            baseMoldChance = 10,
            overMoisturizedMoldChance = 50,
            moldSpreadChance = 70,

            -- Same models as Penis Envy, tinted pink (tintColor = 8)
            models = {
                growing = {
                    { model = 'kq_shroom3_1', moldHalf = 'kq_shroom3_mold_1', moldFull = 'kq_shroom3_mold_full_1' },
                    { model = 'kq_shroom3_2', moldHalf = 'kq_shroom3_mold_2', moldFull = 'kq_shroom3_mold_full_2' },
                    { model = 'kq_shroom3_3', moldHalf = 'kq_shroom3_mold_3', moldFull = 'kq_shroom3_mold_full_3' },
                },
                grown = {
                    { model = 'kq_shroom3_1', moldHalf = 'kq_shroom3_mold_1', moldFull = 'kq_shroom3_mold_full_1', rackRotation = vec3(0, 0, 0) },
                    { model = 'kq_shroom3_2', moldHalf = 'kq_shroom3_mold_2', moldFull = 'kq_shroom3_mold_full_2', rackRotation = vec3(0, 0, 0) },
                    { model = 'kq_shroom3_3', moldHalf = 'kq_shroom3_mold_3', moldFull = 'kq_shroom3_mold_full_3', rackRotation = vec3(0, 0, 0) },
                },
                dried = {
                    { model = 'kq_shroom3_dried_1', rackRotation = vec3(0, 0, 0) },
                    { model = 'kq_shroom3_dried_2', rackRotation = vec3(0, 0, 0) },
                },
            },

            effect = {
                duration = 240,
                intensity = 1.0,
            },
        },

        substrates = {
            ['grain'] = {
                item = 'kq_shroom_substrate_grain_enigma',
                colonizedItem = 'kq_shroom_substrate_grain_enigma_colonized',

                growthSpeed = 1.0,
                moldRatio = 1.0,
                yield = 1.0,

                colonizationDuration = 20,

                bagsRequired = 3,
            },
            ['compost'] = {
                item = 'kq_shroom_substrate_compost_enigma',
                colonizedItem = 'kq_shroom_substrate_compost_enigma_colonized',

                growthSpeed = 1.3,
                moldRatio = 1.15,
                yield = 1.0,

                colonizationDuration = 15,

                bagsRequired = 3,
            },
            ['sawdust'] = {
                item = 'kq_shroom_substrate_sawdust_enigma',
                colonizedItem = 'kq_shroom_substrate_sawdust_enigma_colonized',

                growthSpeed = 0.7,
                moldRatio = 1.0,
                yield = 1.25,

                colonizationDuration = 18,

                bagsRequired = 3,
            },
        }
    },
}

--- TINT COLORS
--- Colors are the same for the shrooms and syringe
-- 0 = white
-- 1 = Light Yellow
-- 2 = Gold
-- 3 = Blue
-- 4 = Light red
-- 5 = Light green
-- 6 = Gray
-- 7 = Grayish Blue
-- 8 = Light purple
-- 9 = Cyan
-- 10 = Pink
-- 11 = Green
-- 12 = Red
-- 13 = Lime
-- 14 = Deep Purple
-- 15 = Yellow
