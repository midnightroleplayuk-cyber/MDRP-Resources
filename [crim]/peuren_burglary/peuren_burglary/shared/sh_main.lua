Config = {}--Don't touch this 

Config.UIImageSource = "ox_inventory/web/images"--Path of your inventory item images, examples:
    --QBCore: qb-inventory/html/images
    --Ox: ox_inventory/web/images

Config.Dispatch = {
    enabled = true, --Send alert to police
    dispatch_code = '10-90', -- Dispatch code added to the message.
    message = 'Burglary in progress', -- Dispatch message.
    color = 2, -- Blip Color, more info: https://docs.fivem.net/docs/game-references/blips/#blip-colors
    sprite = 500, -- Blip Sprite, more info: https://docs.fivem.net/docs/game-references/blips/#blips
    scale = 1.0, -- Blip Scale
    time = 300, -- Blip Seconds Visible in seconds.
    delay = 5, -- Dispatch delay after first interaction in seconds.
}

Config.Jobs = { 
    policeRequired = 0,--How many police officer have to be on, to get a job 
    policeJobs = { 'leo', 'police' }, --Police job names
    policeForceLock = true, --If this is enabled when police locks the door, all the players will be kicked out of the property
    enabled = false,--If this is set to true, then it will enable a time frame in which you need to find a given house and break into it
    timeToFind = { min = 10, sec = 0 },--How much time you have to find a given house and break into it
    decreaseRepOnExpiredTime = { min = 1, max = 2 },--How much reputation does a player loose on failing to find the given house ant breaking into it
    resetTime = { min = 10, sec = 30}--How much time does it have to pass after the alarm goes off to delete the house
}

Config.Kicking = {
    enabled = true,--Is kicking option enabled
    kickingTime = 5000,--Progress bar time in ms
    chance = 20,--Chance of kicking the door open
    cooldown = { min = 2, sec = 0 }--How much does a player need to wait before kicking again
}

Config.Hacking = {
    requiredItem = 'house_hacking_device',--Item used to hack the alarm inside the house
    hackingTime = 5000,--Progress bar time in ms
    chance = 50--Chance of breaking the hacking device item when failed to hack the security system
}

Config.Lockpicking = {
    requiredItem = 'house_lockpick',--Item used to lockpick the entrance door
    chance = 50--Chance of breaking the lockpick item when failed to lockpick the entrance door
}

Config.Alarm = {
    play = { min = 0, sec = 20 }, --How much time does players have to disable security system before it starts to go off
    cooldown = { min = 5, sec = 30 }, --How much time does players have before the alarm goes off and calls the police
    sendWarning = { min = 0, sec = 30 },--This will send a warning every set min and sec how much time is left till the alarm goes off
    warns = {
        hacked = true,--Send warnings how much time is left after hacking the alarm system
        notHacked = true,--Send warnings how much time is left when the alarm system is not yet been hacked
    }
}

Config.HouseLocationBlip = {
    sprite = 40,--Blip icon id
    color = 1,--Blip color id
    scale = 1.5,--Blip scale
    radius = {
        enabled = false,--If radius is enabled, players will have to find a house in that radius, otherwise it will add a blip directly on the house
        sprite = 9,--Radius id
        color = 1,--Radius color id
        offsets = math.random(-170.0, 170.0),--Radius offset,
        radius = 250--Radius size,
    }
}

---House robbery dealers
Config.Dealers = {
    ["basic"] = {
        GlobalCooldown = { min = 20, sec = 5 },--Dealers cooldown, if don't need this, make it to false, GlobalCooldown = false
        PersonalCooldown = { min = 25, sec = 10 },--Your personal cooldown with the dealer, if don't need this, make it to false, GlobalCooldown = false

        Dealer = {
            name = 'Basic dealer',--Dealers name
            model = 'a_m_m_eastsa_02',--Dealers ped model, model names can be found @ https://docs.fivem.net/docs/game-references/ped-models/
            pos = vec3(1515.5446, -2137.5049, 75.7),--Dealers positions
            heading = 172.1174,--Dealers heading
            animation = {--This controls dealer animation, if you don't want this, make it to: animation = false
                --Supported anim data format:
                    -- anim = ''
                    -- dict = ''
                    -- scenario = ''
                --Examples:
                    -- anim = 'missexile3'
                    -- dict = 'ex03_dingy_search_case_base_michael'
                scenario = 'WORLD_HUMAN_SMOKING'
            }
        },

        AvailableHouses = {
            ['trailer'] = 0,--Minimum reputation level required to get this type of houses, ['shel type name'] = min rep required
            ['small'] = 10,--Minimum reputation level required to get this type of houses, ['shel type name'] = min rep required
            ['medium'] = 10--Minimum reputation level required to get this type of houses, ['shel type name'] = min rep required
        },

        RequiredRep = {
            ["warehouse"] = 0,--How much reputation level you need have with this dealer so basic dealer becomes available  
            ["exclusive"] = 0,--How much reputation level you need have with this dealer so basic dealer becomes available             
        }
    },

    ["warehouse"] = {
        GlobalCooldown = { min = 20, sec = 5 },--Dealers cooldown, if don't need this, make it to false, GlobalCooldown = false
        PersonalCooldown = { min = 25, sec = 10 },--Your personal cooldown with the dealer, if don't need this, make it to false, GlobalCooldown = false

        Dealer = {
            name = 'Warehouse dealer',--Dealers name
            model = 'a_m_m_eastsa_02',--Dealers ped model, model names can be found @ https://docs.fivem.net/docs/game-references/ped-models/
            pos = vec3(958.9042, -2448.8782, 30.23),--Dealers positions
            heading = 239.8914,--Dealers heading
            animation = {--This controls dealer animation, if you don't want this, make it to: animation = false
                --Supported anim data format:
                    -- anim = ''
                    -- dict = ''
                    -- scenario = ''
                --Examples:
                    -- anim = 'missexile3'
                    -- dict = 'ex03_dingy_search_case_base_michael'
                scenario = 'WORLD_HUMAN_SMOKING'
            }
        },

        AvailableHouses = {
            ['container'] = 0,--Minimum reputation level required to get this type of houses, ['shel type name'] = min rep required
            ['warehouse'] = 10,--Minimum reputation level required to get this type of houses, ['shel type name'] = min rep required
            ['garage'] = 20--Minimum reputation level required to get this type of houses, ['shel type name'] = min rep required
        },

        RequiredRep = {
            ["basic"] = 10,--How much reputation level you need have with this dealer so basic dealer becomes available  
            ["exclusive"] = 10,--How much reputation level you need have with this dealer so basic dealer becomes available             
        }
    },

    ["exclusive"] = {
        GlobalCooldown = { min = 20, sec = 5 },--Dealers cooldown, if don't need this, make it to false, GlobalCooldown = false
        PersonalCooldown = { min = 25, sec = 10 },--Your personal cooldown with the dealer, if don't need this, make it to false, GlobalCooldown = false

        Dealer = {
            name = 'Exclusive dealer',--Dealers name
            model = 'a_m_m_eastsa_02',--Dealers ped model, model names can be found @ https://docs.fivem.net/docs/game-references/ped-models/
            pos = vec3(126.2340, -2241.4905, 5.1),--Dealers positions
            heading = 180.0425,--Dealers heading
            animation = {--This controls dealer animation, if you don't want this, make it to: animation = false
                --Supported anim data format:
                    -- anim = ''
                    -- dict = ''
                    -- scenario = ''
                --Examples:
                    -- anim = 'missexile3'
                    -- dict = 'ex03_dingy_search_case_base_michael'
                scenario = 'WORLD_HUMAN_SMOKING'
            }
        },

        AvailableHouses = {
            ['modern'] = 0,--Minimum reputation level required to get this type of houses, ['shel type name'] = min rep required
            ['large'] = 10,--Minimum reputation level required to get this type of houses, ['shel type name'] = min rep required
        },

        RequiredRep = {
            ["basic"] = 10,--How much reputation level you need have with this dealer so basic dealer becomes available  
            ["warehouse"] = 10,--How much reputation level you need have with this dealer so basic dealer becomes available             
        }
    }
}

--Reputation data with dealers
Config.Reputation = {
    DecreaseCooldown = { --Set to false if disabled
        minRep = 15, --The amount of rep required for the dealer for the personal cooldown to be lowered
        cooldownMultiplier = 1 --How much to lower to personal cooldown in percentage (Calculated by (Dealer Rep - Min Rep) * multiplier)
    },
    GainPerAction = { min = 50, max = 100 }, --XP you get after succesfully hacking (completing the minigame) -Use false to disable
    DecreaseOnFail = { min = 10, max = 30 }, --Remove XP after failing the hack (failing the minigame) -Use false to disable.
    LoseOverTime = { minHours = 48, amount = 1 } --How much hours required to pass before you start losing XP. Amount = the amount of XP lost each hour. --  -Use false to disable
}

--Burglary skills
Config.Skills = {
    ["hacking"] = {--Alarm hacking skills 
        Levels = {
            [1] = {-- [level number] = {}
                minXP = 0,--The required minimum xp to unlock this level
                numbers = { min = 10, max = 20 },--How many numbers ar displayed on the alarm security hacking minigame
                rememberTime = 4000,--The time in ms that you have to remember the number layout
                completeTime = 3000--The time in ms that you have to input numbers
            },
            [2] = {-- [level number] = {}
                minXP = 1000,--The required minimum xp to unlock this level
                numbers = { min = 9, max = 19 },--How many numbers ar displayed on the alarm security hacking minigame
                rememberTime = 4050,--The time in ms that you have to remember the number layout
                completeTime = 3050--The time in ms that you have to input numbers
            },
            [3] = {-- [level number] = {}
                minXP = 5000,--The required minimum xp to unlock this level
                numbers = { min = 9, max = 18 },--How many numbers ar displayed on the alarm security hacking minigame
                rememberTime = 4100,--The time in ms that you have to remember the number layout
                completeTime = 3100--The time in ms that you have to input numbers
            },
            [4] = {-- [level number] = {}
                minXP = 9000,--The required minimum xp to unlock this level
                numbers = { min = 9, max = 17 },--How many numbers ar displayed on the alarm security hacking minigame
                rememberTime = 4150,--The time in ms that you have to remember the number layout
                completeTime = 3150--The time in ms that you have to input numbers
            },
            [5] = {-- [level number] = {}
                minXP = 16000,--The required minimum xp to unlock this level
                numbers = { min = 7, max = 16 },--How many numbers ar displayed on the alarm security hacking minigame
                rememberTime = 4150,--The time in ms that you have to remember the number layout
                completeTime = 3150--The time in ms that you have to input numbers
            },
            [6] = {-- [level number] = {}
                minXP = 21000,--The required minimum xp to unlock this level
                numbers = { min = 7, max = 15 },--How many numbers ar displayed on the alarm security hacking minigame
                rememberTime = 4150,--The time in ms that you have to remember the number layout
                completeTime = 3150--The time in ms that you have to input numbers
            },
            [7] = {-- [level number] = {}
                minXP = 26000,--The required minimum xp to unlock this level
                numbers = { min = 7, max = 14 },--How many numbers ar displayed on the alarm security hacking minigame
                rememberTime = 4250,--The time in ms that you have to remember the number layout
                completeTime = 3250--The time in ms that you have to input numbers
            },
            [8] = {-- [level number] = {}
                minXP = 31000,--The required minimum xp to unlock this level
                numbers = { min = 6, max = 13 },--How many numbers ar displayed on the alarm security hacking minigame
                rememberTime = 4350,--The time in ms that you have to remember the number layout
                completeTime = 3350--The time in ms that you have to input numbers
            },
            [9] = {-- [level number] = {}
                minXP = 36000,--The required minimum xp to unlock this level
                numbers = { min = 6, max = 12 },--How many numbers ar displayed on the alarm security hacking minigame
                rememberTime = 4450,--The time in ms that you have to remember the number layout
                completeTime = 3450--The time in ms that you have to input numbers
            },
            [10] = {-- [level number] = {}
                minXP = 41000,--The required minimum xp to unlock this level
                numbers = { min = 5, max = 10 },--How many numbers ar displayed on the alarm security hacking minigame
                rememberTime = 4550,--The time in ms that you have to remember the number layout
                completeTime = 3550--The time in ms that you have to input numbers
            },
        },
        GainPerAction = {min = 50, max = 100}, --XP you get after succesfully hacking (completing the minigame) -Use false to disable
        DecreaseOnFail = {min = 10, max = 30}, --Remove XP after failing the hack (failing the minigame) -Use false to disable.
        LoseOverTime = {minHours = 48, amount = 20} --How much hours required to pass before you start losing XP. Amount = the amount of XP lost each hour. --  -Use false to disable
    },

    ["looting"] = {--Looting skills 
        Levels = {
            [1] = {-- [level number] = {}
                minXP = 0,--The required minimum xp to unlock this level
                searchTime = 7000--The time in ms that you have to wait until you search a slot in the looting minigame
            },
            [2] = {-- [level number] = {}
                minXP = 2000,--The required minimum xp to unlock this level
                searchTime = 6500--The time in ms that you have to wait until you search a slot in the looting minigame
            },
            [3] = {-- [level number] = {}
                minXP = 6000,--The required minimum xp to unlock this level
                searchTime = 6000--The time in ms that you have to wait until you search a slot in the looting minigame
            },
            [4] = {-- [level number] = {}
                minXP = 10000,--The required minimum xp to unlock this level
                searchTime = 5500--The time in ms that you have to wait until you search a slot in the looting minigame
            },
            [5] = {-- [level number] = {}
                minXP = 15000,--The required minimum xp to unlock this level
                searchTime = 5000--The time in ms that you have to wait until you search a slot in the looting minigame
            },
            [6] = {-- [level number] = {}
                minXP = 20000,--The required minimum xp to unlock this level
                searchTime = 4500--The time in ms that you have to wait until you search a slot in the looting minigame
            },
            [7] = {-- [level number] = {}
                minXP = 25000,--The required minimum xp to unlock this level
                searchTime = 4000--The time in ms that you have to wait until you search a slot in the looting minigame
            },
            [8] = {-- [level number] = {}
                minXP = 30000,--The required minimum xp to unlock this level
                searchTime = 3500--The time in ms that you have to wait until you search a slot in the looting minigame
            },
            [9] = {-- [level number] = {}
                minXP = 35000,--The required minimum xp to unlock this level
                searchTime = 3000--The time in ms that you have to wait until you search a slot in the looting minigame
            },
            [10] = {-- [level number] = {}
                minXP = 40000,--The required minimum xp to unlock this level
                searchTime = 2500--The time in ms that you have to wait until you search a slot in the looting minigame
            },
        },
        GainPerAction = {min = 150, max = 200}, --XP you get after succesfully hacking (completing the minigame) -Use false to disable
        DecreaseOnFail = {min = 100, max = 180}, --Remove XP after failing the hack (failing the minigame) -Use false to disable.
        LoseOverTime = {minHours = 10, amount = 50} --How much hours required to pass before you start losing XP. Amount = the amount of XP lost each hour. --  -Use false to disable
    },

    ["lockpicking"] = {--Lockpicking skills 
        Levels = {
            [1] = {-- [level number] = {}
                minXP = 0,--The required minimum xp to unlock this level
                steps = { min = 5, max = 8 }, --How many steps can a pin travel
                count = { min = 4, max = 8 }, --How many picks you need to lockpick before unlocking               
            },
            [2] = {-- [level number] = {}
                minXP = 2000,--The required minimum xp to unlock this level
                steps = { min = 4, max = 8 }, --How many steps can a pin travel
                count = { min = 4, max = 8 }, --How many picks you need to lockpick before unlocking 
            },
            [3] = {-- [level number] = {}
                minXP = 5000,--The required minimum xp to unlock this level
                steps = { min = 4, max = 7 }, --How many steps can a pin travel
                count = { min = 4, max = 7 }, --How many picks you need to lockpick before unlocking 
            },
            [4] = {-- [level number] = {}
                minXP = 9000,--The required minimum xp to unlock this level
                steps = { min = 4, max = 6 }, --How many steps can a pin travel
                count = { min = 4, max = 6 }, --How many picks you need to lockpick before unlocking 
            },
            [5] = {-- [level number] = {}
                minXP = 15000,--The required minimum xp to unlock this level
                steps = { min = 4, max = 6 }, --How many steps can a pin travel
                count = { min = 4, max = 6 }, --How many picks you need to lockpick before unlocking 
            },
            [6] = {-- [level number] = {}
                minXP = 20000,--The required minimum xp to unlock this level
                steps = { min = 4, max = 5 }, --How many steps can a pin travel
                count = { min = 4, max = 5 }, --How many picks you need to lockpick before unlocking 
            },
            [7] = {-- [level number] = {}
                minXP = 25000,--The required minimum xp to unlock this level
                steps = { min = 4, max = 5 }, --How many steps can a pin travel
                count = { min = 4, max = 5 }, --How many picks you need to lockpick before unlocking 
            },
            [8] = {-- [level number] = {}
                minXP = 30000,--The required minimum xp to unlock this level
                steps = { min = 3, max = 4 }, --How many steps can a pin travel
                count = { min = 3, max = 4 }, --How many picks you need to lockpick before unlocking 
            },
            [9] = {-- [level number] = {}
                minXP = 40000,--The required minimum xp to unlock this level
                steps = { min = 3, max = 4 }, --How many steps can a pin travel
                count = { min = 3, max = 4 }, --How many picks you need to lockpick before unlocking 
            },
            [10] = {-- [level number] = {}
                minXP = 45000,--The required minimum xp to unlock this level
                steps = { min = 2, max = 3 }, --How many steps can a pin travel
                count = { min = 2, max = 3 }, --How many picks you need to lockpick before unlocking 
            },
        },
        GainPerAction = {min = 150, max = 200}, --XP you get after succesfully hacking (completing the minigame) -Use false to disable
        DecreaseOnFail = {min = 100, max = 150}, --Remove XP after failing the hack (failing the minigame) -Use false to disable.
        LoseOverTime = {minHours = 50, amount = 100}, --How much hours required to pass before you start losing XP. Amount = the amount of XP lost each hour. --  -Use false to disable
    },
}

Config.PawnShop = {
    ["basic"] = {--Basic dealer pawnshop
        Currency = {--Currency that is used to pay/purchase things at the dealers pawnshop
            account = 'cash',-- Supported types: black_money, bank, cash
            accountItem = {
                enabled = false,--Is currency to pay/purchase an item?
                itemName = 'markedbills'--The currency item that is used to pay/purchase things in the pawnshop
            }
        },

        Reputation = { --How much to lower the price for the items that they're buying or increase the price for the items that they're selling. Use false to disable
            minRep = 3, --Minimum reputation required.
            multiplier = 1 --How much to change the price in percentage. Final Price = actual price +- actual price * ((reputation - minimumReputation) * multiplier / 100) 
        },

        Market = {
            SaleAge = 86400, --In seconds. How long sales affect the item prices.
            MarketCycle = 600,--In seconds. How frequently item prices are updated.
            PriceChangeFactor = 0.5, --Intesnity of the price fluctuations.
        },

        Buy = {
            -- {name = "item spawn name", price = item price },
            { name = "house_hacking_device", price = 600 },
        },

        Sell = {
            -- {name = "item spawn name", min = item min price, max = item max price },

            { name = "ring", min = 800, max = 1000 },
            { name = "bracelet", min = 1500, max = 2000 },
            { name = "watch", min = 4000, max = 4500 },
            { name = "monitor", min = 400, max = 600 },
            { name = "ring", min = 800, max = 1000 },
            { name = "keyboard", min = 50, max = 150 },
            { name = "stolenmicrowave", min = 50, max = 100 },
            { name = "stolencomputer", min = 500, max = 800 },
            { name = "bong", min = 50, max = 100 },
            { name = "stolentv", min = 200, max = 400 },
            { name = "rolex", min = 200, max = 300 },
            { name = "stolenmusic", min = 80, max = 120 },
            { name = "necklace", min = 250, max = 450 },
            { name = "camera", min = 200, max = 350 },
            { name = "trophy", min = 5, max = 10 },
            { name = "gold_chain", min = 150, max = 200 },
            { name = "psp", min = 100, max = 150 },
            { name = "stolencoffee", min = 100, max = 200 },
            { name = "radio", min = 10, max = 50 },
            { name = "matryoshka", min = 2, max = 5 },
            { name = "phone", min = 200, max = 250 },
            { name = "goldbar", min = 2000, max = 2500 },
            { name = "ruby_necklace", min = 8000, max = 8500 },
            { name = "pogo", min = 10, max = 50 },
        }
    },

    ["warehouse"] = {--Warehouse dealer pawnshop
        Currency = {--Currency that is used to pay/purchase things at the dealers pawnshop
            account = 'bank',-- Supported types: black_money, bank, cash
            accountItem = {
                enabled = false,--Is currency to pay/purchase an item?
                itemName = 'markedbills'--The currency item that is used to pay/purchase things in the pawnshop
            }
        },

        Reputation = { --How much to lower the price for the items that they're buying or increase the price for the items that they're selling. Use false to disable
            minRep = 30, --Minimum reputation required.
            multiplier = 1 --How much to change the price in percentage. Final Price = actual price +- actual price * ((reputation - minimumReputation) * multiplier / 100) 
        },

        Market = {
            SaleAge = 86400, --In seconds. How long sales affect the item prices.
            MarketCycle = 600,--In seconds. How frequently item prices are updated.
            PriceChangeFactor = 0.5, --Intesnity of the price fluctuations.
        },

        Buy = {
            -- {name = "item spawn name", price = item price },
            { name = "house_hacking_device", price = 500 },
        },

        Sell = {
            -- {name = "item spawn name", min = item min price, max = item max price },

            { name = "ring", min = 1000, max = 1200 },
            { name = "bracelet", min = 1800, max = 2200 },
            { name = "watch", min = 4500, max = 5000 },
            { name = "monitor", min = 500, max = 700 },
            { name = "ring", min = 800, max = 1000 },
            { name = "keyboard", min = 80, max = 180 },
            { name = "stolenmicrowave", min = 80, max = 150 },
            { name = "stolencomputer", min = 800, max = 1000 },
            { name = "bong", min = 80, max = 150 },
            { name = "stolentv", min = 400, max = 600 },
            { name = "rolex", min = 300, max = 400 },
            { name = "stolenmusic", min = 120, max = 150 },
            { name = "necklace", min = 450, max = 650 },
            { name = "camera", min = 300, max = 450 },
            { name = "trophy", min = 10, max = 20 },
            { name = "gold_chain", min = 250, max = 350 },
            { name = "psp", min = 150, max = 250 },
            { name = "stolencoffee", min = 150, max = 280 },
            { name = "radio", min = 40, max = 80 },
            { name = "matryoshka", min = 5, max = 10 },
            { name = "phone", min = 300, max = 350 },
            { name = "goldbar", min = 2500, max = 3000 },
            { name = "ruby_necklace", min = 9000, max = 9500 },
            { name = "pogo", min = 9000, max = 9500 },
        }
    },

    ["exclusive"] = {--Exclusive dealer pawnshop
        Currency = {--Currency that is used to pay/purchase things at the dealers pawnshop
            account = 'bank',-- Supported types: black_money, bank, cash
            accountItem = {
                enabled = false,--Is currency to pay/purchase an item?
                itemName = 'markedbills'--The currency item that is used to pay/purchase things in the pawnshop
            }
        },

        Reputation = { --How much to lower the price for the items that they're buying or increase the price for the items that they're selling. Use false to disable
            minRep = 60, --Minimum reputation required.
            multiplier = 1 --How much to change the price in percentage. Final Price = actual price +- actual price * ((reputation - minimumReputation) * multiplier / 100) 
        },

        Market = {
            SaleAge = 86400, --In seconds. How long sales affect the item prices.
            MarketCycle = 600,--In seconds. How frequently item prices are updated.
            PriceChangeFactor = 0.5, --Intesnity of the price fluctuations.
        },

        Buy = {
            -- {name = "item spawn name", price = item price },
            { name = "house_hacking_device", price = 400 },
        },

        Sell = {
            -- {name = "item spawn name", min = item min price, max = item max price },

            { name = "ring", min = 1200, max = 1400 },
            { name = "bracelet", min = 2200, max = 2500 },
            { name = "watch", min = 5000, max = 5500 },
            { name = "monitor", min = 700, max = 800 },
            { name = "ring", min = 800, max = 1000 },
            { name = "keyboard", min = 100, max = 220 },
            { name = "stolenmicrowave", min = 150, max = 200 },
            { name = "stolencomputer", min = 1000, max = 1200 },
            { name = "bong", min = 100, max = 180 },
            { name = "stolentv", min = 600, max = 800 },
            { name = "rolex", min = 400, max = 600 },
            { name = "stolenmusic", min = 200, max = 300 },
            { name = "necklace", min = 650, max = 850 },
            { name = "camera", min = 400, max = 560 },
            { name = "trophy", min = 15, max = 25 },
            { name = "gold_chain", min = 350, max = 450 },
            { name = "psp", min = 250, max = 320 },
            { name = "stolencoffee", min = 200, max = 320 },
            { name = "radio", min = 60, max = 120 },
            { name = "matryoshka", min = 10, max = 15 },
            { name = "phone", min = 400, max = 450 },
            { name = "goldbar", min = 3200, max = 3500 },
            { name = "ruby_necklace", min = 9500, max = 10500 },
            { name = "pogo", min = 9500, max = 10500 },
        }
    },
}