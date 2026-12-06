Config.Tasks = {
    --Basic dealer reputation tasks
    ['basic'] = {
        ['get_meth'] = {--['your task name id'] = {}
            Type = 'item',--Task type, supported types are minigame and item
            Item = 'meth',--Item that is needed
            Amount = 10,--Item amount that is needed
            Rewards = {
                money = { 
                    chance = 50, 
                    account = 'cash', 
                    amount = { min = 100, max = 3000 } 
                },

                items = { 
                    --{ name = item spawn name, min = min amount, max = max amount, chance = the chance from 0-100 of getting this item },
                    { name = 'house_lockpick', min = 1, max = 3, chance = 100},
                },

                reputation = {--When a task is completed how much rep levels should be given to a player, min and max
                    min = 1,
                    max = 3,
                }
            },

            Penalty = {--If a task is not finished or canceled, how much rep levels should a player loose, min and max
                min = 1,
                max = 2,
            }
        },
        
        ['lockpick_five'] = { --['your task name id'] = {}
            Type = 'minigame',--Task type, supported types are minigame and item
            Minigame = 'lockpicking',--Minigame type, supported minigame name types are lockpicking and hacking
            Count = 3,--How many successfull minigames should a player do to complete this task
            Rewards = {
                money = { 
                    chance = 50, 
                    account = 'cash', 
                    amount = { min = 50, max = 2000 } 
                },

                items = { 
                    --{ name = item spawn name, min = min amount, max = max amount, chance = the chance from 0-100 of getting this item },
                    { name = 'house_lockpick', min = 1, max = 3, chance = 100},
                },

                reputation = {--When a task is completed how much rep levels should be given to a player, min and max
                    min = 1,
                    max = 3,
                }
            },
            Penalty = {--If a task is not finished or canceled, how much rep levels should a player loose, min and max
                min = 1,
                max = 2,
            }
        },

        ['hacking_five'] = { 
            Type = 'minigame',--Task type, supported types are minigame and item
            Minigame = 'hacking',--Minigame type, supported minigame name types are lockpicking and hacking
            Count = 3,--How many successfull minigames should a player do to complete this task
            Rewards = {
                money = { 
                    chance = 50, 
                    account = 'cash', 
                    amount = { min = 50, max = 2000 } 
                },

                items = { 
                    --{ name = item spawn name, min = min amount, max = max amount, chance = the chance from 0-100 of getting this item },
                    { name = 'house_lockpick', min = 1, max = 2, chance = 100},
                },

                reputation = {--When a task is completed how much rep levels should be given to a player, min and max
                    min = 1,
                    max = 3,
                }
            },
            Penalty = {--If a task is not finished or canceled, how much rep levels should a player loose, min and max
                min = 1,
                max = 2,
            }
        },
    },


    --Warehouse dealer reputation tasks
    ['warehouse'] = {
        ['get_meth'] = {--['your task name id'] = {}
            Type = 'item',--Task type, supported types are minigame and item
            Item = 'meth',--Item that is needed
            Amount = 10,--Item amount that is needed
            Rewards = {
                money = { 
                    chance = 50, 
                    account = 'cash', 
                    amount = { min = 100, max = 3000 } 
                },

                items = { 
                    --{ name = item spawn name, min = min amount, max = max amount, chance = the chance from 0-100 of getting this item },
                    { name = 'house_lockpick', min = 1, max = 3, chance = 100},
                },

                reputation = {--When a task is completed how much rep levels should be given to a player, min and max
                    min = 1,
                    max = 3,
                }
            },

            Penalty = {--If a task is not finished or canceled, how much rep levels should a player loose, min and max
                min = 1,
                max = 2,
            }
        },

        ['lockpick_five'] = {--['your task name id'] = {}
            Type = 'minigame',--Task type, supported types are minigame and item
            Minigame = 'lockpicking',--Minigame type, supported minigame name types are lockpicking and hacking
            Count = 3,--How many successfull minigames should a player do to complete this task
            Rewards = {
                money = { 
                    chance = 50, 
                    account = 'cash', 
                    amount = { min = 50, max = 2000 } 
                },

                items = { 
                    --{ name = item spawn name, min = min amount, max = max amount, chance = the chance from 0-100 of getting this item },
                    { name = 'house_lockpick', min = 1, max = 3, chance = 100},
                },

                reputation = {--When a task is completed how much rep levels should be given to a player, min and max
                    min = 1,
                    max = 3,
                }
            },
            Penalty = {--If a task is not finished or canceled, how much rep levels should a player loose, min and max
                min = 1,
                max = 2,
            }
        },

        ['hacking_five'] = {--['your task name id'] = {}
            Type = 'minigame',--Task type, supported types are minigame and item
            Minigame = 'hacking',--Minigame type, supported minigame name types are lockpicking and hacking
            Count = 1,--How many successfull minigames should a player do to complete this task
            Rewards = {
                money = { 
                    chance = 50, 
                    account = 'cash', 
                    amount = { min = 50, max = 2000 } 
                },

                items = { 
                    --{ name = item spawn name, min = min amount, max = max amount, chance = the chance from 0-100 of getting this item },
                    { name = 'house_lockpick', min = 1, max = 2, chance = 100},
                },

                reputation = {--When a task is completed how much rep levels should be given to a player, min and max
                    min = 1,
                    max = 3,
                }
            },
            Penalty = {--If a task is not finished or canceled, how much rep levels should a player loose, min and max
                min = 1,
                max = 2,
            }
        },
    },


    --Exclusive dealer reputation tasks
    ['exclusive'] = {
        ['get_goldbar'] = {--['your task name id'] = {}
            Type = 'item',--Task type, supported types are minigame and item
            Item = 'goldbar',--Item that is needed
            Amount = 10,--Item amount that is needed
            Rewards = {
                money = { 
                    chance = 50, 
                    account = 'cash', 
                    amount = { min = 100, max = 3000 } 
                },

                items = { 
                    --{ name = item spawn name, min = min amount, max = max amount, chance = the chance from 0-100 of getting this item },
                    { name = 'house_lockpick', min = 1, max = 3, chance = 100},
                },

                reputation = {--When a task is completed how much rep levels should be given to a player, min and max
                    min = 1,
                    max = 3,
                }
            },

            Penalty = {--If a task is not finished or canceled, how much rep levels should a player loose, min and max
                min = 1,
                max = 2,
            }
        },

        ['lockpick_five'] = {--['your task name id'] = {}
            Type = 'minigame',--Task type, supported types are minigame and item
            Minigame = 'lockpicking',--Minigame type, supported minigame name types are lockpicking and hacking
            Count = 5,--How many successfull minigames should a player do to complete this task
            Rewards = {
                money = { 
                    chance = 50, 
                    account = 'cash', 
                    amount = { min = 50, max = 2000 } 
                },

                items = { 
                    --{ name = item spawn name, min = min amount, max = max amount, chance = the chance from 0-100 of getting this item },
                    { name = 'house_lockpick', min = 1, max = 3, chance = 100},
                },

                reputation = {--When a task is completed how much rep levels should be given to a player, min and max
                    min = 1,
                    max = 3,
                }
            },
            Penalty = {--If a task is not finished or canceled, how much rep levels should a player loose, min and max
                min = 1,
                max = 2,
            }
        },

        ['hacking_five'] = {--['your task name id'] = {}
            Type = 'minigame',--Task type, supported types are minigame and item
            Minigame = 'hacking',--Minigame type, supported minigame name types are lockpicking and hacking
            Count = 1,--How many successfull minigames should a player do to complete this task
            Rewards = {
                money = { 
                    chance = 50, 
                    account = 'cash', 
                    amount = { min = 50, max = 2000 } 
                },

                items = { 
                    --{ name = item spawn name, min = min amount, max = max amount, chance = the chance from 0-100 of getting this item },
                    { name = 'house_lockpick', min = 1, max = 2, chance = 100},
                },

                reputation = {--When a task is completed how much rep levels should be given to a player, min and max
                    min = 1,
                    max = 3,
                }
            },
            Penalty = {--If a task is not finished or canceled, how much rep levels should a player loose, min and max
                min = 1,
                max = 2,
            }
        },
    }
}