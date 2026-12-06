
Config.Rewards = {
    ---Basic dealer diffrent shell rewards
    ['basic'] = {
        ['trailer'] = {--Shell type that is in Config.Shells
            ["worddrobe"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "stolentv", min = 1, max = 1, chance = 20 },
                    { name = "stolenmusic", min = 1, max = 1, chance = 40 },
                    { name = "black_money", min = 100, max = 2000, chance = 100 },
                    { name = "clothe", min = 1, max = 3, chance = 100 },
                    { name = "matryoshka", min = 1, max = 3, chance = 100 },
                    { name = "money", min = 100, max = 1000, chance = 100 },
                    { name = "phone", min = 1, max = 2, chance = 20 },
                    { name = "radio", min = 1, max = 2, chance = 30 },
                    { name = "gold_chain", min = 1, max = 2, chance = 40 },
                    { name = "psp", min = 1, max = 2, chance = 50 },
                    { name = "weed_joint", min = 3, max = 25, chance = 30 },
                }
            },

            ["microwave"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Item = {
                    item = "stolenmicrowave",
                    amount = 1
                }
            },

            ["box"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "weed_seed", min = 1, max = 15, chance = 30 },
                    { name = "stolenmusic", min = 1, max = 1, chance = 40 },
                    { name = "black_money", min = 100, max = 2000, chance = 100 },
                    { name = "clothe", min = 1, max = 3, chance = 100 },
                    { name = "matryoshka", min = 1, max = 3, chance = 100 },
                    { name = "money", min = 100, max = 1000, chance = 100 },
                    { name = "phone", min = 1, max = 2, chance = 20 },
                    { name = "radio", min = 1, max = 2, chance = 30 },
                    { name = "gold_chain", min = 1, max = 2, chance = 40 },
                    { name = "psp", min = 1, max = 2, chance = 50 },
                    { name = "weed_joint", min = 3, max = 25, chance = 30 },
                }
            },

            ["computer"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Item = {--Item rewards
                    item = "laptop",
                    amount = 1
                }
            },   
            
            ["bong_cabinet"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "trophy", min = 1, max = 2, chance = 60 },
                    { name = "camera", min = 1, max = 1, chance = 50 },
                    { name = "necklace", min = 1, max = 2, chance = 30 },
                    { name = "clothe", min = 1, max = 3, chance = 100 },
                    { name = "rolex", min = 1, max = 1, chance = 30 },
                    { name = "black_money", min = 100, max = 2500, chance = 100 },
                }
            },

            ["tv_cabinet"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "money", min = 100, max = 1000, chance = 100 },
                    { name = "meth_brick", min = 1, max = 25, chance = 40 },
                    { name = "weed_seed", min = 1, max = 15, chance = 30 },
                    { name = "matryoshka", min = 1, max = 2, chance = 60 },
                    { name = "clothe", min = 1, max = 3, chance = 100 },
                    { name = "psp", min = 1, max = 2, chance = 50 },
                    { name = "gold_chain", min = 1, max = 2, chance = 30 },
                }
            },

            ["beer_fridge"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "burger", min = 1, max = 5, chance = 100 },
                    { name = "water", min = 1, max = 4, chance = 100 },
                    { name = "meth", min = 1, max = 55, chance = 100 },
                    { name = "coke_bag", min = 1, max = 20, chance = 100 },      
                    { name = "black_money", min = 100, max = 2500, chance = 100 },
                }
            },

            ["couch"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "money", min = 100, max = 1000, chance = 100 },
                    { name = "weed_joint", min = 1, max = 20, chance = 30 },
                    { name = "weed_seed", min = 1, max = 15, chance = 50 },
                    { name = "matryoshka", min = 1, max = 2, chance = 100 },
                    { name = "clothe", min = 1, max = 3, chance = 100 },     
                    { name = "psp", min = 1, max = 2, chance = 60 },
                    { name = "gold_chain", min = 1, max = 2, chance = 40 },
                }                
            },

            ["cabinet"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "ammo-9", min = 5, max = 40, chance = 60 },
                    { name = "ammo-50", min = 5, max = 20, chance = 50 },
                    { name = "ammo-rifle", min = 5, max = 30, chance = 40 },
                    { name = "machine_receiver", min = 1, max = 2, chance = 5 },
                    { name = "machine_receiver3", min = 1, max = 2, chance = 5 },
                    { name = "pistol_mk_part_1", min = 1, max = 2, chance = 5 },
                    { name = "pistol_mk_part_2", min = 1, max = 2, chance = 5 },
                    { name = "mini_smg_clip", min = 1, max = 2, chance = 5 },
                    { name = "mini_smg_trigger", min = 1, max = 2, chance = 5 },
                    { name = "shotgun_part", min = 1, max = 2, chance = 5 },
                    { name = "shotgun_part3", min = 1, max = 2, chance = 5 },
                    { name = "shotgun_parts", min = 1, max = 2, chance = 5 },
                }
            },
        },

        ['small'] = {--Shell type that is in Config.Shells
            ["worddrobe"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "stolentv", min = 1, max = 1, chance = 20 },
                    { name = "stolenmusic", min = 1, max = 1, chance = 40 },  
                    { name = "black_money", min = 100, max = 2500, chance = 100 },
                    { name = "clothe", min = 1, max = 5, chance = 100 },
                    { name = "matryoshka", min = 1, max = 5, chance = 100 },
                    { name = "money", min = 100, max = 1500, chance = 100 },
                    { name = "phone", min = 1, max = 3, chance = 20 },
                    { name = "radio", min = 1, max = 3, chance = 30 },
                    { name = "gold_chain", min = 1, max = 3, chance = 40 },
                    { name = "psp", min = 1, max = 3, chance = 50 },
                    { name = "weed_joint", min = 3, max = 30, chance = 30 },
                }
            },

            ["microwave"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Item = {--Item rewards
                    item = "stolenmicrowave",
                    amount = 1
                }
            },

            ["box"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "weed_seed", min = 1, max = 20, chance = 30 },
                    { name = "stolenmusic", min = 1, max = 1, chance = 40 },
                    { name = "black_money", min = 100, max = 2500, chance = 100 },
                    { name = "clothe", min = 1, max = 5, chance = 100 },
                    { name = "matryoshka", min = 1, max = 5, chance = 100 },
                    { name = "money", min = 100, max = 1500, chance = 100 },
                    { name = "phone", min = 1, max = 3, chance = 20 },
                    { name = "radio", min = 1, max = 3, chance = 30 },
                    { name = "gold_chain", min = 1, max = 3, chance = 40 },
                    { name = "psp", min = 1, max = 3, chance = 50 },
                    { name = "weed_joint", min = 3, max = 30, chance = 30 },
                }
            },

            ["computer"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Item = {--Item rewards
                    item = "laptop",
                    amount = 1
                }
            }, 
            
            ["bong_cabinet"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "trophy", min = 1, max = 3, chance = 60 },
                    { name = "camera", min = 1, max = 1, chance = 50 },
                    { name = "necklace", min = 1, max = 3, chance = 30 },   
                    { name = "clothe", min = 1, max = 5, chance = 100 },
                    { name = "rolex", min = 1, max = 2, chance = 30 },
                    { name = "black_money", min = 100, max = 2900, chance = 100 },
                }
            },

            ["tv_cabinet"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "money", min = 100, max = 1000, chance = 100 },
                    { name = "meth_brick", min = 1, max = 30, chance = 40 },
                    { name = "weed_seed", min = 1, max = 20, chance = 30 },
                    { name = "matryoshka", min = 1, max = 5, chance = 60 },
                    { name = "clothe", min = 1, max = 5, chance = 100 },
                    { name = "psp", min = 1, max = 3, chance = 50 },
                    { name = "gold_chain", min = 1, max = 3, chance = 30 },
                }
            },

            ["beer_fridge"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "burger", min = 1, max = 8, chance = 100 },
                    { name = "water", min = 1, max = 6, chance = 100 },
                    { name = "meth", min = 1, max = 65, chance = 100 },
                    { name = "coke_bag", min = 1, max = 30, chance = 100 },
                    { name = "black_money", min = 100, max = 2800, chance = 100 },
                }
            },

            ["couch"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "money", min = 100, max = 1500, chance = 100 },
                    { name = "weed_joint", min = 1, max = 30, chance = 30 },
                    { name = "weed_seed", min = 1, max = 20, chance = 50 },
                    { name = "matryoshka", min = 1, max = 5, chance = 100 },
                    { name = "clothe", min = 1, max = 5, chance = 100 },
                    { name = "psp", min = 1, max = 3, chance = 60 },
                    { name = "gold_chain", min = 1, max = 3, chance = 40 },
                }
            },
        },

        ['medium'] = {--Shell type that is in Config.Shells
            ["microwave"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Item = {--Item rewards
                    item = "stolenmicrowave",
                    amount = 1
                }
            },

            ["box"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "weed_seed", min = 1, max = 25, chance = 30 },
                    { name = "stolenmusic", min = 1, max = 1, chance = 40 },
                    { name = "black_money", min = 100, max = 2800, chance = 100 },
                    { name = "clothe", min = 1, max = 8, chance = 100 },
                    { name = "matryoshka", min = 1, max = 8, chance = 100 },
                    { name = "money", min = 100, max = 1800, chance = 100 },
                    { name = "phone", min = 1, max = 4, chance = 20 },
                    { name = "radio", min = 1, max = 4, chance = 30 },
                    { name = "gold_chain", min = 1, max = 4, chance = 40 },
                    { name = "psp", min = 1, max = 4, chance = 50 },
                    { name = "weed_joint", min = 3, max = 40, chance = 30 },
                }
            },

            ["computer"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = {x = 4, y = 4},--Size of the interaction box
                Item = {--Item rewards
                    item = "laptop",
                    amount = 1
                }
            },

            ["monitor"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Item = {--Item rewards
                    item = "monitor",
                    amount = 1
                }
            },

            ["bong_cabinet"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "trophy", min = 1, max = 4, chance = 60 },
                    { name = "camera", min = 1, max = 2, chance = 50 },
                    { name = "necklace", min = 1, max = 4, chance = 30 },
                    { name = "clothe", min = 1, max = 8, chance = 100 },
                    { name = "rolex", min = 1, max = 3, chance = 30 },
                    { name = "black_money", min = 100, max = 3200, chance = 100 },
                }
            },

            ["tv_cabinet"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    { name = "meth_brick", min = 1, max = 35, chance = 40 },
                    { name = "weed_seed", min = 1, max = 25, chance = 30 },
                    { name = "matryoshka", min = 1, max = 8, chance = 60 },
                    { name = "clothe", min = 1, max = 8, chance = 100 },
                    { name = "psp", min = 1, max = 4, chance = 50 },
                    { name = "gold_chain", min = 1, max = 4, chance = 30 },
                }
            },

            ["beer_fridge"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "burger", min = 1, max = 10, chance = 100 },
                    { name = "water", min = 1, max = 8, chance = 100 },
                    { name = "meth", min = 1, max = 75, chance = 100 },
                    { name = "coke_bag", min = 1, max = 40, chance = 100 },
                    { name = "black_money", min = 100, max = 3000, chance = 100 },
                }
            },
        },
    },


    ---Warehouse dealer diffrent shell rewards
    ['warehouse'] = {
        ['warehouse'] = {--Shell type that is in Config.Shells 
            ["shelf1"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "weed_seed", min = 1, max = 30, chance = 30 },
                    { name = "stolenmusic", min = 1, max = 2, chance = 40 },
                    { name = "black_money", min = 100, max = 3000, chance = 100 },
                    { name = "clothe", min = 1, max = 10, chance = 100 },
                    { name = "matryoshka", min = 1, max = 10, chance = 100 },
                    { name = "money", min = 100, max = 2000, chance = 100 },
                    { name = "phone", min = 1, max = 5, chance = 20 },
                    { name = "radio", min = 1, max = 5, chance = 30 },
                    { name = "gold_chain", min = 1, max = 4, chance = 40 },
                    { name = "psp", min = 1, max = 5, chance = 50 },
                    { name = "weed_joint", min = 3, max = 45, chance = 30 },
                }
            },

            ["shelf2"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "trophy", min = 1, max = 5, chance = 60 },
                    { name = "camera", min = 1, max = 3, chance = 50 },
                    { name = "necklace", min = 1, max = 5, chance = 30 },
                    { name = "clothe", min = 1, max = 10, chance = 100 },
                    { name = "rolex", min = 1, max = 3, chance = 30 },
                    { name = "black_money", min = 100, max = 3300, chance = 100 },
                }
            },

            ["shelf3"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "meth_brick", min = 1, max = 40, chance = 40 },
                    { name = "weed_seed", min = 1, max = 30, chance = 30 },
                    { name = "matryoshka", min = 1, max = 10, chance = 60 },
                    { name = "clothe", min = 1, max = 10, chance = 100 },
                    { name = "psp", min = 1, max = 5, chance = 50 },
                    { name = "gold_chain", min = 1, max = 4, chance = 30 },
                }
            },

            ["large_shelf"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "burger", min = 1, max = 12, chance = 100 },
                    { name = "water", min = 1, max = 10, chance = 100 },
                    { name = "meth", min = 1, max = 85, chance = 100 },
                    { name = "coke_bag", min = 1, max = 45, chance = 100 },     
                    { name = "black_money", min = 100, max = 3500, chance = 100 },
                }
            },

            ["statue"] = {
                Chance = 40,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Item = {--Item rewards
                    item = "pogo",
                    amount = 1
                }
            },

            ["toolbox"] = {
                Chance = 60,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "stolentv", min = 1, max = 1, chance = 20 },
                    { name = "stolenmusic", min = 1, max = 1, chance = 40 },        
                    { name = "black_money", min = 100, max = 2500, chance = 100 },
                    { name = "clothe", min = 1, max = 3, chance = 100 },
                    { name = "matryoshka", min = 1, max = 3, chance = 100 },
                    { name = "money", min = 100, max = 1500, chance = 100 },
                    { name = "phone", min = 1, max = 2, chance = 20 },
                    { name = "radio", min = 1, max = 2, chance = 30 },
                    { name = "gold_chain", min = 1, max = 4, chance = 40 },
                    { name = "psp", min = 1, max = 2, chance = 50 },
                    { name = "weed_joint", min = 3, max = 25, chance = 30 },
                }
            },

            ["large_toolbox"] = {
                Chance = 50,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "ammo-9", min = 5, max = 45, chance = 60 },
                    { name = "ammo-50", min = 5, max = 25, chance = 50 },
                    { name = "ammo-rifle", min = 5, max = 35, chance = 40 },
                    { name = "machine_receiver", min = 1, max = 3, chance = 5 },
                    { name = "machine_receiver3", min = 1, max = 3, chance = 5 },
                    { name = "pistol_mk_part_1", min = 1, max = 3, chance = 5 },
                    { name = "pistol_mk_part_2", min = 1, max = 3, chance = 5 },
                    { name = "mini_smg_clip", min = 1, max = 3, chance = 5 },
                    { name = "mini_smg_trigger", min = 1, max = 3, chance = 5 },
                    { name = "shotgun_part", min = 1, max = 3, chance = 5 },
                    { name = "shotgun_part3", min = 1, max = 3, chance = 5 },
                    { name = "shotgun_parts", min = 1, max = 3, chance = 5 },
                }
            },

            ["rusted_vehicle"] = {
                Chance = 50,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "ammo-9", min = 5, max = 45, chance = 60 },
                    { name = "ammo-50", min = 5, max = 25, chance = 50 },
                    { name = "ammo-rifle", min = 5, max = 35, chance = 40 },
                    { name = "machine_receiver", min = 1, max = 3, chance = 5 },
                    { name = "machine_receiver3", min = 1, max = 3, chance = 5 },
                    { name = "pistol_mk_part_1", min = 1, max = 3, chance = 5 },
                    { name = "pistol_mk_part_2", min = 1, max = 3, chance = 5 },
                    { name = "mini_smg_clip", min = 1, max = 3, chance = 5 },
                    { name = "mini_smg_trigger", min = 1, max = 3, chance = 5 },
                    { name = "shotgun_part", min = 1, max = 3, chance = 5 },
                    { name = "shotgun_part3", min = 1, max = 3, chance = 5 },
                    { name = "shotgun_parts", min = 1, max = 3, chance = 5 },
                }
            },

            ["missiles"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "money", min = 100, max = 2000, chance = 100 },
                    { name = "weed_joint", min = 1, max = 25, chance = 30 },
                    { name = "weed_seed", min = 1, max = 20, chance = 50 },
                    { name = "matryoshka", min = 1, max = 3, chance = 100 },
                    { name = "clothe", min = 1, max = 5, chance = 100 },
                    { name = "psp", min = 1, max = 3, chance = 60 },
                    { name = "gold_chain", min = 1, max = 2, chance = 40 },
                }
            },
        },

        ['garage'] = {--Shell type that is in Config.Shells                
            ["rusted_vehicle"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "stolentv", min = 1, max = 1, chance = 20 },
                    { name = "stolenmusic", min = 1, max = 1, chance = 40 },
                    { name = "black_money", min = 100, max = 2500, chance = 100 },
                    { name = "clothe", min = 1, max = 6, chance = 100 },
                    { name = "matryoshka", min = 1, max = 5, chance = 100 },
                    { name = "money", min = 100, max = 1500, chance = 100 },
                    { name = "phone", min = 1, max = 4, chance = 20 },
                    { name = "radio", min = 1, max = 4, chance = 30 },
                    { name = "gold_chain", min = 1, max = 3, chance = 40 },
                    { name = "psp", min = 1, max = 2, chance = 50 },
                    { name = "weed_joint", min = 3, max = 35, chance = 30 }
                }
            },

            ["engine"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Item = {--Item rewards
                    item = "metal_scrap",
                    amount = 10
                }
            },

            ["crates"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "weed_seed", min = 1, max = 25, chance = 30 },
                    { name = "stolenmusic", min = 1, max = 1, chance = 40 },
                    { name = "black_money", min = 100, max = 2500, chance = 100 },
                    { name = "clothe", min = 1, max = 5, chance = 100 },
                    { name = "matryoshka", min = 1, max = 4, chance = 100 },
                    { name = "money", min = 100, max = 1500, chance = 100 },
                    { name = "phone", min = 1, max = 4, chance = 20 },
                    { name = "radio", min = 1, max = 3, chance = 30 },
                    { name = "gold_chain", min = 1, max = 4, chance = 40 },
                    { name = "psp", min = 1, max = 2, chance = 50 },
                    { name = "weed_joint", min = 3, max = 45, chance = 30 },
                }
            },

            ["gearbox"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Item = {--Item rewards
                    item = "steel",
                    amount = 35
                }
            },

            ["part_shelf"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "trophy", min = 1, max = 4, chance = 60 },
                    { name = "camera", min = 1, max = 2, chance = 50 },
                    { name = "necklace", min = 1, max = 3, chance = 30 },
                    { name = "clothe", min = 1, max = 5, chance = 100 },
                    { name = "rolex", min = 1, max = 2, chance = 30 },
                    { name = "black_money", min = 100, max = 2800, chance = 100 },
                }
            },

            ["part_shelf2"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "money", min = 100, max = 2000, chance = 100 },
                    { name = "meth_brick", min = 1, max = 45, chance = 40 },
                    { name = "weed_seed", min = 1, max = 35, chance = 30 },
                    { name = "matryoshka", min = 1, max = 5, chance = 60 },
                    { name = "clothe", min = 1, max = 8, chance = 100 },
                    { name = "psp", min = 1, max = 3, chance = 50 },
                    { name = "gold_chain", min = 1, max = 3, chance = 30 },
                }
            },

            ["wheel_shelf"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "burger", min = 1, max = 10, chance = 100 },
                    { name = "water", min = 1, max = 8, chance = 100 },
                    { name = "meth", min = 1, max = 65, chance = 100 },
                    { name = "coke_bag", min = 1, max = 40, chance = 100 },
                    { name = "black_money", min = 100, max = 2800, chance = 100 },
                }
            },

            ["work_bench"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "money", min = 100, max = 2000, chance = 100 },
                    { name = "weed_joint", min = 1, max = 50, chance = 30 },
                    { name = "weed_seed", min = 1, max = 25, chance = 50 },
                    { name = "matryoshka", min = 1, max = 5, chance = 100 },
                    { name = "clothe", min = 1, max = 8, chance = 100 },
                    { name = "psp", min = 1, max = 3, chance = 60 },
                    { name = "gold_chain", min = 1, max = 3, chance = 40 },
                }
            },

            ["toolbox"] = {
                Chance = 50,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "trophy", min = 1, max = 2, chance = 60 },
                    { name = "camera", min = 1, max = 1, chance = 50 },
                    { name = "necklace", min = 1, max = 2, chance = 30 },
                    { name = "clothe", min = 1, max = 3, chance = 100 },
                    { name = "rolex", min = 1, max = 1, chance = 30 },
                    { name = "black_money", min = 100, max = 2500, chance = 100 },
                }
            },

            ["large_toolbox"] = {
                Chance = 50,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "ammo-9", min = 5, max = 40, chance = 60 },
                    { name = "ammo-50", min = 5, max = 20, chance = 50 },
                    { name = "ammo-rifle", min = 5, max = 30, chance = 40 },
                    { name = "machine_receiver", min = 1, max = 2, chance = 5 },
                    { name = "machine_receiver3", min = 1, max = 2, chance = 5 },
                    { name = "pistol_mk_part_1", min = 1, max = 2, chance = 5 },
                    { name = "pistol_mk_part_2", min = 1, max = 2, chance = 5 },
                    { name = "mini_smg_clip", min = 1, max = 2, chance = 5 },
                    { name = "mini_smg_trigger", min = 1, max = 2, chance = 5 },
                    { name = "shotgun_part", min = 1, max = 2, chance = 5 },
                    { name = "shotgun_part3", min = 1, max = 2, chance = 5 },
                    { name = "shotgun_parts", min = 1, max = 2, chance = 5 },
                }
            },

            ["covered_car"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "ammo-9", min = 5, max = 40, chance = 60 },
                    { name = "ammo-50", min = 5, max = 20, chance = 50 },
                    { name = "ammo-rifle", min = 5, max = 30, chance = 40 },
                    { name = "machine_receiver", min = 1, max = 2, chance = 5 },
                    { name = "machine_receiver3", min = 1, max = 2, chance = 5 },
                    { name = "pistol_mk_part_1", min = 1, max = 2, chance = 5 },
                    { name = "pistol_mk_part_2", min = 1, max = 2, chance = 5 },
                    { name = "mini_smg_clip", min = 1, max = 2, chance = 5 },
                    { name = "mini_smg_trigger", min = 1, max = 2, chance = 5 },
                    { name = "shotgun_part", min = 1, max = 2, chance = 5 },
                    { name = "shotgun_part3", min = 1, max = 2, chance = 5 },
                    { name = "shotgun_parts", min = 1, max = 2, chance = 5 },
                }
            },
        },

        ['container'] = {--Shell type that is in Config.Shells
            ["weed_plant"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Item = {--Item rewards
                    item = "weed_seed",
                    amount = 20
                }
            },

            ["speaker"] = {
                Chance = 60,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Item = {--Item rewards
                    item = "radiocar",
                    amount = 1
                }
            },

            ["computer"] = {
                Chance = 50,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Item = {--Item rewards
                    item = "loptop",
                    amount = 1
                }
            },
            
            ["crates"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "stolentv", min = 1, max = 1, chance = 20 },
                    { name = "stolenmusic", min = 1, max = 1, chance = 40 },
                    { name = "black_money", min = 100, max = 2500, chance = 100 },
                    { name = "clothe", min = 1, max = 8, chance = 100 },
                    { name = "matryoshka", min = 1, max = 5, chance = 100 },
                    { name = "money", min = 100, max = 2000, chance = 100 },
                    { name = "phone", min = 1, max = 4, chance = 20 },
                    { name = "radio", min = 1, max = 3, chance = 30 },
                    { name = "gold_chain", min = 1, max = 3, chance = 40 },
                    { name = "psp", min = 1, max = 3, chance = 50 },
                    { name = "weed_joint", min = 3, max = 55, chance = 30 },
                }
            },

            ["box"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "weed_seed", min = 1, max = 25, chance = 30 },
                    { name = "stolenmusic", min = 1, max = 1, chance = 40 },
                    { name = "black_money", min = 100, max = 2500, chance = 100 },
                    { name = "clothe", min = 1, max = 8, chance = 100 },
                    { name = "matryoshka", min = 1, max = 5, chance = 100 },
                    { name = "money", min = 100, max = 1500, chance = 100 },
                    { name = "phone", min = 1, max = 3, chance = 20 },
                    { name = "radio", min = 1, max = 2, chance = 30 },
                    { name = "gold_chain", min = 1, max = 3, chance = 40 },
                    { name = "psp", min = 1, max = 3, chance = 50 },
                    { name = "weed_joint", min = 3, max = 55, chance = 30 },
                }
            },
            
            ["large_crate"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "trophy", min = 1, max = 5, chance = 60 },
                    { name = "camera", min = 1, max = 2, chance = 50 },
                    { name = "necklace", min = 1, max = 3, chance = 30 },
                    { name = "clothe", min = 1, max = 8, chance = 100 },
                    { name = "rolex", min = 1, max = 2, chance = 30 },
                    { name = "black_money", min = 100, max = 2800, chance = 100 },
                }
            },

            ["open_safe"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "money", min = 100, max = 1900, chance = 100 },
                    { name = "meth_brick", min = 1, max = 45, chance = 40 },
                    { name = "weed_seed", min = 1, max = 25, chance = 30 },
                    { name = "matryoshka", min = 1, max = 5, chance = 60 },
                    { name = "clothe", min = 1, max = 8, chance = 100 },
                    { name = "psp", min = 1, max = 2, chance = 50 },
                    { name = "gold_chain", min = 1, max = 2, chance = 30 },
                }
            },

            ["ammo_box"] = {
                Chance = 70,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "ammo-9", min = 5, max = 60, chance = 60 },
                    { name = "ammo-50", min = 5, max = 40, chance = 50 },
                    { name = "ammo-rifle", min = 5, max = 50, chance = 40 },
                    { name = "machine_receiver", min = 1, max = 3, chance = 5 },
                    { name = "machine_receiver3", min = 1, max = 3, chance = 5 },
                    { name = "pistol_mk_part_1", min = 1, max = 3, chance = 5 },
                    { name = "pistol_mk_part_2", min = 1, max = 3, chance = 5 },
                    { name = "mini_smg_clip", min = 1, max = 3, chance = 5 },
                    { name = "mini_smg_trigger", min = 1, max = 3, chance = 5 },
                    { name = "shotgun_part", min = 1, max = 3, chance = 5 },
                    { name = "shotgun_part3", min = 1, max = 3, chance = 5 },
                    { name = "shotgun_parts", min = 1, max = 3, chance = 5 },
                }
            },

            ["paintings"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Item = {--Item rewards
                    item = "painting",
                    amount = 1
                }
            },

            ["old_tv"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Item = {--Item rewards
                    item = "stolentv",
                    amount = 1
                }
            },       
        },
    },


    ---Exclusive dealer diffrent shell rewards
    ['exclusive'] = {
        ['modern'] = {--Shell type that is in Config.Shells
            ["statue"] = {
                Chance = 40,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Item = {--Item rewards
                    item = "pogo",
                    amount = 1
                }
            },

            ["computer"] = {
                Chance = 50,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Item = {--Item rewards
                    item = "loptop",
                    amount = 1
                }
            },

            ["table"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "stolentv", min = 1, max = 1, chance = 20 },
                    { name = "stolenmusic", min = 1, max = 1, chance = 40 },
                    { name = "black_money", min = 100, max = 2800, chance = 100 },
                    { name = "clothe", min = 1, max = 8, chance = 100 },
                    { name = "matryoshka", min = 1, max = 5, chance = 100 },
                    { name = "money", min = 100, max = 2000, chance = 100 },
                    { name = "phone", min = 1, max = 3, chance = 20 },
                    { name = "radio", min = 1, max = 3, chance = 30 },
                    { name = "gold_chain", min = 1, max = 3, chance = 40 },
                    { name = "psp", min = 1, max = 3, chance = 50 },
                    { name = "weed_joint", min = 3, max = 55, chance = 30 },
                }
            },

            ["bong_cabinet"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "weed_seed", min = 1, max = 25, chance = 30 },
                    { name = "stolenmusic", min = 1, max = 1, chance = 40 },
                    { name = "black_money", min = 100, max = 3000, chance = 100 },
                    { name = "clothe", min = 1, max = 10, chance = 100 },
                    { name = "matryoshka", min = 1, max = 5, chance = 100 },
                    { name = "money", min = 100, max = 2000, chance = 100 },
                    { name = "phone", min = 1, max = 5, chance = 20 },
                    { name = "radio", min = 1, max = 4, chance = 30 },
                    { name = "gold_chain", min = 1, max = 3, chance = 40 },
                    { name = "psp", min = 1, max = 3, chance = 50 },
                    { name = "weed_joint", min = 3, max = 65, chance = 30 },
                }
            },

            ["tv_cabinet"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "trophy", min = 1, max = 5, chance = 60 },
                    { name = "camera", min = 1, max = 2, chance = 50 },
                    { name = "necklace", min = 1, max = 3, chance = 30 },
                    { name = "clothe", min = 1, max = 8, chance = 100 },
                    { name = "rolex", min = 1, max = 2, chance = 30 },
                    { name = "black_money", min = 100, max = 3500, chance = 100 },
                }
            },

            ["lamp"] = {
                Chance = 50,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Item = {--Item rewards
                    item = "stolenlamp",
                    amount = 1
                }
            },
        },

        ['large'] = {--Shell type that is in Config.Shells 
            ["tv"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Item = {--Item rewards
                    item = "stolentv",
                    amount = 1
                }
            },

            ["high_cabinet"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "stolenmusic", min = 1, max = 1, chance = 40 },
                    { name = "black_money", min = 100, max = 3000, chance = 100 },
                    { name = "clothe", min = 1, max = 8, chance = 100 },
                    { name = "matryoshka", min = 1, max = 5, chance = 100 },
                    { name = "money", min = 100, max = 3000, chance = 100 },
                    { name = "phone", min = 1, max = 4, chance = 20 },
                    { name = "radio", min = 1, max = 3, chance = 30 },
                    { name = "gold_chain", min = 1, max = 4, chance = 40 },
                    { name = "psp", min = 1, max = 3, chance = 50 },
                    { name = "weed_joint", min = 3, max = 75, chance = 30 },
                }
            },

            ["bed3"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "weed_seed", min = 1, max = 35, chance = 30 },
                    { name = "stolenmusic", min = 1, max = 1, chance = 40 },   
                    { name = "black_money", min = 100, max = 3000, chance = 100 },
                    { name = "clothe", min = 1, max = 9, chance = 100 },
                    { name = "matryoshka", min = 1, max = 6, chance = 100 },
                    { name = "money", min = 100, max = 3000, chance = 100 },
                    { name = "phone", min = 1, max = 4, chance = 20 },
                    { name = "radio", min = 1, max = 3, chance = 30 },
                    { name = "gold_chain", min = 1, max = 3, chance = 40 },
                    { name = "psp", min = 1, max = 2, chance = 50 },
                    { name = "weed_joint", min = 3, max = 55, chance = 30 },
                }
            },

            ["metal_cabinet"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "trophy", min = 1, max = 5, chance = 60 },
                    { name = "camera", min = 1, max = 2, chance = 50 },
                    { name = "necklace", min = 1, max = 3, chance = 30 },
                    { name = "clothe", min = 1, max = 5, chance = 100 },
                    { name = "rolex", min = 1, max = 2, chance = 30 },
                    { name = "black_money", min = 100, max = 3500, chance = 100 },
                }
            },

            ["tv_cabinet"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    { name = "money", min = 100, max = 1000, chance = 100 },
                    { name = "meth_brick", min = 1, max = 25, chance = 40 },
                    { name = "weed_seed", min = 1, max = 15, chance = 30 },
                    { name = "matryoshka", min = 1, max = 2, chance = 60 },
                    { name = "clothe", min = 1, max = 3, chance = 100 },
                    { name = "psp", min = 1, max = 2, chance = 50 },
                    { name = "gold_chain", min = 1, max = 2, chance = 30 },
                }
            },

            ["microwave"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Item = {--Item rewards
                    item = "stolenmicrowave",
                    amount = 1
                }
            },

            ["safe"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "ammo-9", min = 5, max = 60, chance = 60 },
                    { name = "ammo-50", min = 5, max = 50, chance = 50 },
                    { name = "ammo-rifle", min = 5, max = 50, chance = 40 },
                    { name = "machine_receiver", min = 1, max = 3, chance = 5 },
                    { name = "machine_receiver3", min = 1, max = 3, chance = 5 },
                    { name = "pistol_mk_part_1", min = 1, max = 3, chance = 5 },
                    { name = "pistol_mk_part_2", min = 1, max = 3, chance = 5 },
                    { name = "mini_smg_clip", min = 1, max = 3, chance = 5 },
                    { name = "mini_smg_trigger", min = 1, max = 3, chance = 5 },
                    { name = "shotgun_part", min = 1, max = 3, chance = 5 },
                    { name = "shotgun_part3", min = 1, max = 3, chance = 5 },
                    { name = "shotgun_parts", min = 1, max = 3, chance = 5 },
                }
            },

            ["table"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "burger", min = 1, max = 5, chance = 100 },
                    { name = "water", min = 1, max = 4, chance = 100 },
                    { name = "meth", min = 1, max = 55, chance = 100 },
                    { name = "coke_bag", min = 1, max = 20, chance = 100 },
                    { name = "black_money", min = 100, max = 2500, chance = 100 },
                }
            },

            ["statue"] = {
                Chance = 40,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Item = {--Item rewards
                    item = "pogo",
                    amount = 1
                }
            },

            ["couch"] = {
                Chance = 100,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "money", min = 100, max = 3000, chance = 100 },
                    { name = "weed_joint", min = 1, max = 80, chance = 30 },
                    { name = "weed_seed", min = 1, max = 25, chance = 50 },
                    { name = "matryoshka", min = 1, max = 5, chance = 100 },
                    { name = "clothe", min = 1, max = 10, chance = 100 },
                    { name = "psp", min = 1, max = 4, chance = 60 },
                    { name = "gold_chain", min = 1, max = 3, chance = 40 },
                }
            },

            ["bed"] = {
                Chance = 40,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "trophy", min = 1, max = 2, chance = 60 },
                    { name = "camera", min = 1, max = 1, chance = 50 },
                    { name = "necklace", min = 1, max = 2, chance = 30 },
                    { name = "clothe", min = 1, max = 3, chance = 100 },
                    { name = "rolex", min = 1, max = 1, chance = 30 },
                    { name = "black_money", min = 100, max = 2500, chance = 100 },
                }
            },

            ["bed2"] = {
                Chance = 40,--The chance of this being in the house, from 1 to 100
                Size = { x = 4, y = 4 },--Size of the interaction box
                Items = {--Item rewards
                    --{ name = "item spawn name", min = min amount, max = max amount, chance = from 0-100 the chance of finding this item }
                    { name = "clothe", min = 1, max = 3, chance = 100 },
                    { name = "matryoshka", min = 1, max = 3, chance = 100 },
                    { name = "money", min = 100, max = 1000, chance = 100 },
                    { name = "phone", min = 1, max = 2, chance = 20 },
                    { name = "radio", min = 1, max = 2, chance = 30 },
                    { name = "gold_chain", min = 1, max = 2, chance = 40 },
                    { name = "psp", min = 1, max = 2, chance = 50 },
                    { name = "weed_joint", min = 3, max = 25, chance = 30 },
                }
            },
        },
    }
}