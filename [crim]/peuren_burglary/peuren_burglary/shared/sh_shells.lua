
Config.ShellOffset = 150 --This value changes how low under the map shells spawn.

Config.Shells = {
    ['trailer'] = {--Shell type name
        model = 'shell_trailer',--Shell model spawn name
        coords = {
            ["exit"] = {
                pos = vec4(1.36, 1.77, -2.68, 0.0)--Exit offset, only vector4 type
            },
            ["alarm"] = {
                pos = vec4(2.30, 2.34, -3.1, 185.79),--Alarm security offset, only vector4 type
                prop = 'hei_prop_hei_keypad_01'--Alarm security prop name
            }
        },
        Loot = {--Shell type name
            ["worddrobe"] = {--[Loot interactable location name] = {}
                coords = vec4(5.85, 1.46, -2.68, 0.0),--Loot interactable location offset
            },

            ["microwave"] = {--[Loot interactable location name] = {}
                coords = vec4(-2.57, 1.31, -2.90, 58.84),--Loot interactable location offset
                prop = "prop_microwave_1",--Loot interactable prop
                removeOnLoot = true,--Delete the prop when looted
            },

            ["box"] = {--[Loot interactable location name] = {}
                coords = vec4(-3.53, 1.97, -2.13, 0.0),--Loot interactable location offset
                prop = "hei_prop_drug_statue_box_big",--Loot interactable prop
                removeOnLoot = false,--Delete the prop when looted
            },

            ["computer"] = {--[Loot interactable location name] = {}
                coords = vec4(5.27, 1.98, -1.90, 158.94),--Loot interactable location offset
                prop = "prop_pc_02a",--Loot interactable prop
                removeOnLoot = true,--Delete the prop when looted
            },

            ["bong_cabinet"] = {--[Loot interactable location name] = {}
                coords = vec4(5.77, -2.04, -1.99, 0.0),--Loot interactable location offset
                prop = "prop_disp_cabinet_01",--Loot interactable prop
                removeOnLoot = false,--Delete the prop when looted
            },

            ["tv_cabinet"] = {--[Loot interactable location name] = {}
                coords = vec4(5.98, -0.41, -1.90, 89.64),--Loot interactable location offset
                prop = "prop_tv_cabinet_03",--Loot interactable prop
                removeOnLoot = false,--Delete the prop when looted
            },

            ["beer_fridge"] = {--[Loot interactable location name] = {}
                coords = vec4(4.29, -1.87, -1.90, 0.0),--Loot interactable location offset
                prop = "prop_bar_beerfridge_01",--Loot interactable prop
                removeOnLoot = false,--Delete the prop when looted
            },

            ["couch"] = {--[Loot interactable location name] = {}
                coords = vec4(-1.64, -1.82, -1.87, 0.0),--Loot interactable location offset
                prop = "prop_rub_couch02",--Loot interactable prop
                removeOnLoot = false,--Delete the prop when looted
            },

            ["cabinet"] = {--[Loot interactable location name] = {}
                coords = vec4(-0.74, 1.55, -2.68, 6.13),--Loot interactable location offset
            },
        }
    },    

    ['small'] = {--Shell type name
        model = 'shell_v16low',--Shell model spawn name
        coords = {
            ["exit"] = {
                pos = vec4(-4.64, 6.21, -0.03, 0.0)--Exit offset, only vector4 type
            },
            ["alarm"] = { 
                pos = vec4(-4.84, -2.72, -3.10, 0.0),--Alarm security offset, only vector4 type
                prop = 'hei_prop_hei_keypad_01'--Alarm security prop name
            }
        },
        Loot = {--Shell type name
            ["worddrobe"] = {--[Loot interactable location name] = {}
                coords = vec4(3.36, -0.40, -2.81, 0.0),--Loot interactable location offset
            },

            ["microwave"] = {--[Loot interactable location name] = {}
                coords = vec4(-2.80, -6.08, -2.99, 0.0),--Loot interactable location offset
                prop = "prop_microwave_1",--Loot interactable prop
                removeOnLoot = true,--Delete the prop when looted
            },

            ["box"] = {--[Loot interactable location name] = {}
                coords = vec4(-1.38, 0.09, -2.03, 0.0),--Loot interactable location offset
                prop = "hei_prop_drug_statue_box_big",--Loot interactable prop
                removeOnLoot = false,--Delete the prop when looted
            },

            ["computer"] = {--[Loot interactable location name] = {}
                coords = vec4(-5.15, 0.28, -2.03, 271.45),--Loot interactable location offset
                prop = "prop_pc_02a",--Loot interactable prop
                removeOnLoot = true,--Delete the prop when looted
            },

            ["bong_cabinet"] = {--[Loot interactable location name] = {}
                coords = vec4(5.16, -2.32, -2.0, 265.95),--Loot interactable location offset
                prop = "prop_disp_cabinet_01",--Loot interactable prop
                removeOnLoot = false,--Delete the prop when looted
            },

            ["tv_cabinet"] = {--[Loot interactable location name] = {}
                coords = vec4(-1.14, -4.97, -2.03, 269.80),--Loot interactable location offset
                prop = "prop_tv_cabinet_03",----Loot interactable prop
                removeOnLoot = false,----Delete the prop when looted
            },

            ["beer_fridge"] = {--[Loot interactable location name] = {}
                coords = vec4(-5.08, -0.91, -2.03, 269.25),--Loot interactable location offset
                prop = "prop_bar_beerfridge_01",--Loot interactable prop
                removeOnLoot = false,--Delete the prop when looted
            },
        }
    },    

    ['medium'] = {--Shell type name
        model = 'furnitured_midapart',--Shell model spawn name
        coords = {
            ["exit"] = {
                pos = vec4(-1.45, 10.04, 0.072, 0.39)--Exit offset, only vector4 type
            },
            ["alarm"] = {
                pos = vec4(-0.22, 8.78, -1.41, 94.59),--Alarm security offset, only vector4 type
                prop = 'hei_prop_hei_keypad_01'--Alarm security prop name
            }
        },
        Loot = {--Shell type name
            ["bedtable"] = {--[Loot interactable location name] = {}
                coords = vec3(-7.45, -3.96, -0.41),--Loot interactable location offset
            },

            ["chest"] = {--[Loot interactable location name] = {}
                coords = vec4(-7.49, -8.89, -0.05, 0.0),--Loot interactable location offset
                prop = "v_res_mdchest",--Loot interactable prop
                removeOnLoot = true,--Delete the prop when looted
            },

            ["microwave"] = {--[Loot interactable location name] = {}
                coords = vec4(0.43, 0.82, -1.03, 122.62675),--Loot interactable location offset
                prop = "prop_microwave_1",--Loot interactable prop
                removeOnLoot = true,--Delete the prop when looted
            },

            ["box"] = {--[Loot interactable location name] = {}
                coords = vec4(-4.01, 3.53, -0.0, 357.25),--Loot interactable location offset
                prop = "hei_prop_drug_statue_box_big",--Loot interactable prop
                removeOnLoot = false,--Delete the prop when looted
            },

            ["computer"] = {--[Loot interactable location name] = {}
                coords = vec4(-7.146, -3.04, -0.05, 218.08),--Loot interactable location offset
                prop = "prop_pc_02a",--Loot interactable prop
                removeOnLoot = true,--Delete the prop when looted
            },

            ["monitor"] = {--[Loot interactable location name] = {}
                coords = vec4(-5.96, -3.02, -1, 192.76),--Loot interactable location offset
                prop = "ba_prop_battle_club_computer_01",--Loot interactable prop
                removeOnLoot = true,--Delete the prop when looted
            },

            ["bong_cabinet"] = {--[Loot interactable location name] = {}
                coords = vec4(7.52, -2.80, -0.0, 90.19),--Loot interactable location offset
                prop = "prop_disp_cabinet_01",--Loot interactable prop
                removeOnLoot = false,--Delete the prop when looted
            },

            ["tv_cabinet"] = {--[Loot interactable location name] = {}
                coords = vec4(-3.04, 7.63, -0.05, 270.35),--Loot interactable location offset
                prop = "prop_tv_cabinet_03",--Loot interactable prop
                removeOnLoot = false,--Delete the prop when looted
            },

            ["beer_fridge"] = {--[Loot interactable location name] = {}
                coords = vec4(-5.55, 4.43, -0.05, 270.75),--Loot interactable location offset
                prop = "prop_bar_beerfridge_01",--Loot interactable prop
                removeOnLoot = false,--Delete the prop when looted
            },
        }
    },    
    
    ['warehouse'] = {--Shell type name
        model = 'shell_warehouse1',--Shell model spawn name
        coords = {
            ["exit"] = {
                pos = vec4(8.73, -0.04, -0.81, 0.0)--Exit offset, only vector4 type
            },
            ["alarm"] = {
                pos = vec4(3.31, 3.81, -1.36, 271.70),--Alarm security offset, only vector4 type
                prop = 'hei_prop_hei_keypad_01'--Alarm security prop name
            }
        },
        Loot = {--Shell type name
            ["shelf1"] = {--[Loot interactable location name] = {}
                coords = vec4(6.56, -3.93, -0.04, 179.60),--Loot interactable location offset
                prop = "v_ret_fh_shelf_01",--Loot interactable prop
                removeOnLoot = false,--Delete the prop when looted
            },

            ["shelf2"] = {--[Loot interactable location name] = {}
                coords = vec4(-0.05, -4.01, -0.044, 182.59),--Loot interactable location offset
                prop = "v_ret_fh_shelf_04",--Loot interactable prop
                removeOnLoot = false,--Delete the prop when looted
            },

            ["shelf3"] = {--[Loot interactable location name] = {}
                coords = vec4(3.81, 0.13, -0.03, 0.0),--Loot interactable location offset
                prop = "prop_shelves_02",--Loot interactable prop
                removeOnLoot = false,--Delete the prop when looted
            },

            ["large_shelf"] = {--[Loot interactable location name] = {}
                coords = vec4(-5.06, 2.15, -0.03, 89.73),--Loot interactable location offset
                prop = "prop_warehseshelf03",--Loot interactable prop
                removeOnLoot = false,--Delete the prop when looted
            },

            ["statue"] = {--[Loot interactable location name] = {}
                coords = vec4(-8.75, 3.32, -0.03, 270.35),--Loot interactable location offset
                prop = "vw_prop_casino_art_statue_02a",--Loot interactable prop
                removeOnLoot = true,--Delete the prop when looted
            },

            ["toolbox"] = {--[Loot interactable location name] = {}
                coords = vec4(4.44, 3.47, -0.03, 180.94),--Loot interactable location offset
                prop = "prop_toolchest_05",--Loot interactable prop
                removeOnLoot = false,--Delete the prop when looted
            },

            ["large_toolbox"] = {--[Loot interactable location name] = {}
                coords = vec4(0.70, 3.60, -0.03, 179.60),--Loot interactable location offset
                prop = "xs_prop_x18_tool_draw_01e",--Loot interactable prop
                removeOnLoot = false,--Delete the prop when looted
            },

            ["rusted_vehicle"] = {--[Loot interactable location name] = {}
                coords = vec4(-5.66, -2.90, -0.03, 91.84),--Loot interactable location offset
                prop = "prop_rub_carwreck_8",--Loot interactable prop
                removeOnLoot = false,--Delete the prop when looted
            },

            ["missiles"] = {--[Loot interactable location name] = {}
                coords = vec4(0.15, 0.12, -0.03, 91.29),--Loot interactable location offset
                prop = "hei_prop_carrier_bombs_1",--Loot interactable prop
                removeOnLoot = false,--Delete the prop when looted
            },
        }
    },

    ['garage'] = {--Shell type name
        model = 'shell_garagem',--Shell model spawn name
        coords = {
            ["exit"] = {
                pos = vec4(-3.90, 6.83, -0.77, 0.0)--Exit offset, only vector4 type
            },
            ["alarm"] = {
                pos = vec4(-9.73, -2.39, -1.34, 359.35),--Alarm security offset, only vector4 type
                prop = 'hei_prop_hei_keypad_01'--Alarm security prop name
            }
        },
        Loot = {--Shell type name
            ["rusted_vehicle"] = {--[Loot interactable location name] = {}
                coords = vec4(3.74, -0.46, 0.0, 357.25),--Loot interactable location offset
                prop = "prop_rub_carwreck_14",--Loot interactable prop
                removeOnLoot = false,--Delete the prop when looted
            },

            ["engine"] = {--[Loot interactable location name] = {}
                coords = vec4(8.46, 6.80, -0.00, 272.55),--Loot interactable location offset
                prop = "prop_car_engine_01",--Loot interactable prop
                removeOnLoot = true,--Delete the prop when looted
            },

            ["crates"] = {--[Loot interactable location name] = {}
                coords = vec4(-8.05, 6.49, 0.0, 0.0),--Loot interactable location offset
                prop = "hei_prop_carrier_crate_01b_s",--Loot interactable prop
                removeOnLoot = false,--Delete the prop when looted
            },

            ["part_shelf"] = {--[Loot interactable location name] = {}
                coords = vec4(7.56, -3.83, -0.0, 1.09),--Loot interactable location offset
                prop = "imp_prop_impexp_parts_rack_04a",--Loot interactable prop
                removeOnLoot = false,--Delete the prop when looted
            },

            ["covered_car"] = {--[Loot interactable location name] = {}
                coords = vec4(-2.72, 0.07, -0.00, 1.65),--Loot interactable location offset
                prop = "imp_prop_covered_vehicle_07a",--Loot interactable prop
                removeOnLoot = false,--Delete the prop when looted
            },

            ["gearbox"] = {--[Loot interactable location name] = {}
                coords = vec4(7.24, 6.61, -0.00, 40.69),--Loot interactable location offset
                prop = "imp_prop_impexp_gearbox_01",--Loot interactable prop
                removeOnLoot = true,--Delete the prop when looted
            },

            ["wheel_shelf"] = {--[Loot interactable location name] = {}
                coords = vec4(8.53, 3.21, 0.0, 2.19),--Loot interactable location offset
                prop = "imp_prop_impexp_hub_rack_01a",--Loot interactable prop
                removeOnLoot = false,--Delete the prop when looted
            },

            ["work_bench"] = {--[Loot interactable location name] = {}
                coords = vec4(4.93, -6.55, 0.0, 0.0),--Loot interactable location offset
                prop = "imp_prop_impexp_mechbench",--Loot interactable prop
                removeOnLoot = false,--Delete the prop when looted
            },

            ["part_shelf2"] = {--[Loot interactable location name] = {}
                coords = vec4(-3.94, -6.23, -3.05, 269.80),--Loot interactable location offset
                prop = "imp_prop_impexp_parts_rack_03a",--Loot interactable prop
                removeOnLoot = false,--Delete the prop when looted
            },

            ["toolbox"] = {--[Loot interactable location name] = {}
                coords = vec4(0.38, -6.86, 0.00, 0.0),--Loot interactable location offset
                prop = "prop_toolchest_05",--Loot interactable prop
                removeOnLoot = false,--Delete the prop when looted
            },

            ["large_toolbox"] = {--[Loot interactable location name] = {}
                coords = vec4(-8.45, -4.38, -0.00, 269.80),--Loot interactable location offset
                prop = "xs_prop_x18_tool_draw_01e",--Loot interactable prop
                removeOnLoot = false,--Delete the prop when looted
            },
        }
    },

    ['container'] = {--Shell type name
        model = 'container_shell',--Shell model spawn name
        coords = {
            ["exit"] = {
                pos = vec4(-0.06, 5.53, -0.90, 0.0)--Exit offset, only vector4 type
            },
            ["alarm"] = {
                pos = vec4(1.27, 4.94, -1.37, 89.64),--Alarm security offset, only vector4 type
                prop = 'hei_prop_hei_keypad_01'--Alarm security prop name
            }
        },
        Loot = {--Shell type name
            ["weed_plant"] = {--[Loot interactable location name] = {}
                coords = vec4(0.94, -5.42, -0.12, 0.0),--Loot interactable location offset
                prop = "bkr_prop_weed_01_small_01c",--Loot interactable prop
                removeOnLoot = true,--Delete the prop when looted
            },

            ["box"] = {--[Loot interactable location name] = {}
                coords = vec4(-0.24, -5.37, -0.0, 0.0),--Loot interactable location offset
                prop = "prop_weed_tub_01b",--Loot interactable prop
                removeOnLoot = false,--Delete the prop when looted
            },

            ["crates"] = {--[Loot interactable location name] = {}
                coords = vec4(-0.54, -3.30, -0.0, 14.29),--Loot interactable location offset
                prop = "prop_drop_crate_01_set",--Loot interactable prop
                removeOnLoot = false,--Delete the prop when looted
            },

            ["computer"] = {--[Loot interactable location name] = {}
                coords = vec4(1.10, -2.80, -0.12, 0.0),--Loot interactable location offset
                prop = "prop_pc_02a",--Loot interactable prop
                removeOnLoot = true,--Delete the prop when looted
            },

            ["speaker"] = {--[Loot interactable location name] = {}
                coords = vec4(-1.10, -1.03, -0.12, 270.90),--Loot interactable location offset
                prop = "v_res_pcwoofer",--Loot interactable prop
                removeOnLoot = true,--Delete the prop when looted
            },

            ["large_crate"] = {--[Loot interactable location name] = {}
                coords = vec4(0.76, 2.51, -0.12, 90.74),--Loot interactable location offset
                prop = "xm_prop_rsply_crate04b",--Loot interactable prop
                removeOnLoot = false,--Delete the prop when looted
            },

            ["open_safe"] = {--[Loot interactable location name] = {}
                coords = vec4(0.78, 0.84, -0.12, 142.99),--Loot interactable location offset
                prop = "h4_prop_h4_safe_01b",--Loot interactable prop
                removeOnLoot = false,--Delete the prop when looted
            },

            ["ammo_box"] = {--[Loot interactable location name] = {}
                coords = vec4(0.79, 3.49, -0.12, 272.00),--Loot interactable location offset
                prop = "h4_prop_h4_box_ammo_01a",--Loot interactable prop
                removeOnLoot = false,--Delete the prop when looted
            },

            ["paintings"] = {--[Loot interactable location name] = {}
                coords = vec4(-1.16, 0.56, -0.12, 270.35),--Loot interactable location offset
                prop = "ex_office_swag_paintings02",--Loot interactable prop
                removeOnLoot = true,--Delete the prop when looted
            },

            ["old_tv"] = {--[Loot interactable location name] = {}
                coords = vec4(-0.66, -1.52, -0.0, 327.00),--Loot interactable location offset
                prop = "prop_tv_test",--Loot interactable prop
                removeOnLoot = true,--Delete the prop when looted
            },
        }
    },

    ['modern'] = {--Shell type name
        model = 'modernhotel_shell',--Shell model spawn name
        coords = {
            ["exit"] = {
                pos = vec4(-4.99, -4.18, -0.16, 0.0)--Exit offset, only vector4 type
            },
            ["alarm"] = {
                pos = vec4(-6.52, -3.52, -1.43, 269.80),--Alarm security offset, only vector4 type
                prop = 'hei_prop_hei_keypad_01'--Alarm security prop name
            }
        },
        Loot = {--Shell type name
            ["statue"] = {--[Loot interactable location name] = {}
                coords = vec4(-5.98, 2.22, -0.16, 89.64),--Loot interactable location offset
                prop = "vw_prop_casino_art_statue_02a",--Loot interactable prop
                removeOnLoot = true,--Delete the prop when looted
            },

            ["computer"] = {--[Loot interactable location name] = {}
                coords = vec4(-6.26, 0.52, -1.12, 207.65),--Loot interactable location offset
                prop = "prop_pc_02a",--Loot interactable prop
                removeOnLoot = true,--Delete the prop when looted
            },

            ["table"] = {--[Loot interactable location name] = {}
                coords = vec4(-3.42, -4.32, -0.0, 360.0),--Loot interactable location offset
                prop = "v_res_d_smallsidetable",--Loot interactable prop
                removeOnLoot = false,--Delete the prop when looted
            },

            ["bong_cabinet"] = {--[Loot interactable location name] = {}
                coords = vec4(6.13, 2.86, -0.0, 91.04),--Loot interactable location offset
                prop = "prop_disp_cabinet_002",--Loot interactable prop
                removeOnLoot = false,--Delete the prop when looted
            },

            ["tv_cabinet"] = {--[Loot interactable location name] = {}
                coords = vec4(6.19, -3.25, -0.16, 89.10),--Loot interactable location offset
                prop = "prop_tv_cabinet_03",--Loot interactable prop
                removeOnLoot = false,--Delete the prop when looted
            },

            ["lamp"] = {--[Loot interactable location name] = {}
                coords = vec4(4.03, -4.26, -1.13, 23.09),--Loot interactable location offset
                prop = "v_res_fh_lampa_on",--Loot interactable prop
                removeOnLoot = true,--Delete the prop when looted
            },
        }
    },

    ['large'] = {--Shell type name
        model = 'shell_michael',--Shell model spawn name
        coords = {
            ["exit"] = {
                pos = vec4(9.21, -5.54, -8.91, 0.0)--Exit offset, only vector4 type
            },
            ["alarm"] = { 
                pos = vec4(7.53, -8.95, -10.25, 354.60),--Alarm security offset, only vector4 type
                prop = 'hei_prop_hei_keypad_01'--Alarm security prop name
            }
        },
        Loot = {--Shell type name
            ["bed"] = {--[Loot interactable location name] = {}
                coords = vec4(-2.87, 8.03, -13.50, 273.10),--Loot interactable location offset
                prop = "v_res_msonbed",--Loot interactable prop
                removeOnLoot = false,--Delete the prop when looted
            }, 

            ["bed2"] = {--[Loot interactable location name] = {}
                coords = vec4(3.77, 5.69, -13.51, 268.40),--Loot interactable location offset
                prop = "v_res_tt_bed",--Loot interactable prop
                removeOnLoot = false,--Delete the prop when looted
            },  

            ["couch"] = {--[Loot interactable location name] = {}
                coords = vec4(-2.25, 6.76, -0.70, 93.49),--Loot interactable location offset
                prop = "prop_couch_03",--Loot interactable prop
                removeOnLoot = false,--Delete the prop when looted
            }, 

            ["statue"] = {--[Loot interactable location name] = {}
                coords = vec4(-0.87, 7.87, -9.59, 179.84),--Loot interactable location offset
                prop = "sf_prop_sf_art_statue_02a",--Loot interactable prop
                removeOnLoot = true,--Delete the prop when looted
            }, 

            ["table"] = {--[Loot interactable location name] = {}
                coords = vec4(-0.83, 5.62, -13.50, 87.19),--Loot interactable location offset
                prop = "v_res_mdbedtable",--Loot interactable prop
                removeOnLoot = false,--Delete the prop when looted
            }, 

            ["safe"] = {--[Loot interactable location name] = {}
                coords = vec4(-5.64, 1.72, -10.34, 270.90),--Loot interactable location offset
                prop = "p_v_43_safe_s",--Loot interactable prop
                removeOnLoot = false,--Delete the prop when looted
            }, 

            ["microwave"] = {--[Loot interactable location name] = {}
                coords = vec4(-7.27, -6.02, -10.43, 15.39),--Loot interactable location offset
                prop = "prop_microwave_1",--Loot interactable prop
                removeOnLoot = true,--Delete the prop when looted
            }, 

            ["tv_cabinet"] = {--[Loot interactable location name] = {}
                coords = vec4(7.22, 4.54, -13.50, 89.09),--Loot interactable location offset
                prop = "prop_tv_cabinet_03",--Loot interactable prop
                removeOnLoot = false,--Delete the prop when looted
            }, 

            ["metal_cabinet"] = {--[Loot interactable location name] = {}
                coords = vec4(2.49, -4.20, -13.38, 269.40),--Loot interactable location offset
                prop = "prop_cabinet_01b",--Loot interactable prop
                removeOnLoot = false,--Delete the prop when looted
            },

            ["bed3"] = {--[Loot interactable location name] = {}
                coords = vec4(7.01, -7.58, -13.50, 0.0),--Loot interactable location offset
                prop = "p_mbbed_s",--Loot interactable prop
                removeOnLoot = false,--Delete the prop when looted
            },

            ["high_cabinet"] = {--[Loot interactable location name] = {}
                coords = vec4(6.21, -2.90, -14.10, 179.84),--Loot interactable location offset
                prop = "apa_mp_h_bed_chestdrawer_02",--Loot interactable prop
                removeOnLoot = false,--Delete the prop when looted
            },
            
            ["tv"] = {--[Loot interactable location name] = {}
                coords = vec4(-8.83, -6.24, -10.56, 130.65),--Loot interactable location offset
                prop = "prop_tv_06",--Loot interactable prop
                removeOnLoot = false,--Delete the prop when looted
            },
        }
    },

}