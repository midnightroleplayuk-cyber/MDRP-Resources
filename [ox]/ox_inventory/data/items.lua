return {
    ['testburger'] = {
        label = 'Test Burger',
        weight = 220,
        degrade = 60,
        client = {
            image = 'burger_chicken.png',
            status = { hunger = 200000 },
            anim = 'eating',
            prop = 'burger',
            usetime = 2500,
            export = 'ox_inventory_examples.testburger'
        },
        server = {
            export = 'ox_inventory_examples.testburger',
            test = 'what an amazingly delicious burger, amirite?'
        },
        buttons = {
            {
                label = 'Lick it',
                action = function(slot)
                    print('You licked the burger')
                end
            },
            {
                label = 'Squeeze it',
                action = function(slot)
                    print('You squeezed the burger :(')
                end
            },
            {
                label = 'What do you call a vegan burger?',
                group = 'Hamburger Puns',
                action = function(slot)
                    print('A misteak.')
                end
            },
            {
                label = 'What do frogs like to eat with their hamburgers?',
                group = 'Hamburger Puns',
                action = function(slot)
                    print('French flies.')
                end
            },
            {
                label = 'Why were the burger and fries running?',
                group = 'Hamburger Puns',
                action = function(slot)
                    print('Because they\'re fast food.')
                end
            }
        },
        consume = 0.3
    },
	
	-- Vinewood Gang ITEMS
	['burner_phone'] = {
    label = 'Burner phone',
    weight = 150,
    stack = false,
    close = true,
    description = 'One number saved. No name.',
    client = {
        export = 'vinewood_gangs.useBurner',
    },
},

    ['gang_tablet'] = {
    label = 'Gang tablet',
    weight = 500,
    stack = false,
    close = true,
    description = 'Keeps the business running.',
    client = {
        export = 'vinewood_gangs.openTablet',
    },
},

    ['burger'] = {
        label = 'Burger',
        weight = 220,
        client = {
            status = { hunger = 200000 },
            anim = 'eating',
            prop = 'burger',
            usetime = 2500,
            notification = 'You ate a delicious burger'
        },
    },

    ['sprunk'] = {
        label = 'Sprunk',
        weight = 350,
        client = {
            status = { thirst = 200000 },
            anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
            prop = { model = `prop_ld_can_01`, pos = vec3(0.01, 0.01, 0.06), rot = vec3(5.0, 5.0, -180.5) },
            usetime = 2500,
            notification = 'You quenched your thirst with a sprunk'
        }
    },

    ['parachute'] = {
        label = 'Parachute',
        weight = 8000,
        stack = false,
        client = {
            anim = { dict = 'clothingshirt', clip = 'try_shirt_positive_d' },
            usetime = 1500
        }
    },

    ['garbage'] = {
        label = 'Garbage',
    },

    ['paperbag'] = {
        label = 'Paper Bag',
        weight = 1,
        stack = false,
        close = false,
        consume = 0
    },

    ['panties'] = {
        label = 'Knickers',
        weight = 10,
        consume = 0,
        client = {
            status = { thirst = -100000, stress = -25000 },
            anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
            prop = { model = `prop_cs_panties_02`, pos = vec3(0.03, 0.0, 0.02), rot = vec3(0.0, -13.5, -1.5) },
            usetime = 2500,
        }
    },

['lockpick'] = {
	label = 'Lockpick',
	weight = 160,
	client = {
		event = 'lockpick:use'
	}
},
-- LB PHONE
["phone"] = {
    label = "Phone",
    weight = 190,
    stack = false,
    consume = 0
},

    ['mustard'] = {
        label = 'Mustard',
        weight = 500,
        client = {
            status = { hunger = 25000, thirst = 25000 },
            anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
            prop = { model = `prop_food_mustard`, pos = vec3(0.01, 0.0, -0.07), rot = vec3(1.0, 1.0, -1.5) },
            usetime = 2500,
            notification = 'You... drank mustard'
        }
    },

    ['water'] = {
        label = 'Water',
        weight = 500,
        client = {
            status = { thirst = 200000 },
            anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
            prop = { model = `prop_ld_flow_bottle`, pos = vec3(0.03, 0.03, 0.02), rot = vec3(0.0, 0.0, -1.5) },
            usetime = 2500,
            cancel = true,
            notification = 'You drank some refreshing water'
        }
    },

    ['armour'] = {
        label = 'Bulletproof Vest',
        weight = 3000,
        stack = false,
        client = {
            anim = { dict = 'clothingshirt', clip = 'try_shirt_positive_d' },
            usetime = 3500
        }
    },

    ['clothing'] = {
        label = 'Clothing',
        consume = 0,
    },

    ['money'] = {
        label = 'Money',
    },

    ['black_money'] = {
        label = 'Dirty Money',
    },

    ['id_card'] = {
        label = 'Identification Card',
    },

    ['driver_license'] = {
        label = 'Drivers License',
    },

    ['weaponlicense'] = {
        label = 'Weapon License',
    },

    ['lawyerpass'] = {
        label = 'Lawyer Pass',
    },

    ['radio'] = {
        label = 'Radio',
        weight = 1000,
        allowArmed = true,
        consume = 0,
        client = {
            event = 'mm_radio:client:use'
        }
    },

    ['jammer'] = {
        label = 'Radio Jammer',
        weight = 10000,
        allowArmed = true,
        client = {
            event = 'mm_radio:client:usejammer'
        }
    },

    ['radiocell'] = {
        label = 'AAA Cells',
        weight = 1000,
        stack = true,
        allowArmed = true,
        client = {
            event = 'mm_radio:client:recharge'
        }
    },

    ['advancedlockpick'] = {
        label = 'Advanced Lockpick',
        weight = 500,
        client = {
            event = 'lockpick:useAdvanced'
        }
    },

    -- RENEWED KEYS
    ['vehiclekey'] = {
	label = 'Vehicle Key'
},
    ['keyring'] = {
	label = 'Key Ring',
	weight = 1,
	stack = false,
	close = false,
	consume = 0
},

['pawnshop_keys'] = {
	label = 'Pawnshop Keys',
	weight = 5,
	stack = false,
	close = false,
	consume = 0
},


    ['screwdriverset'] = {
        label = 'Screwdriver Set',
        weight = 500,
    },

    ['electronickit'] = {
        label = 'Electronic Kit',
        weight = 500,
    },

    ['cleaningkit'] = {
        label = 'Cleaning Kit',
        weight = 500,
    },

    ['repairkit'] = {
        label = 'Repair Kit',
        weight = 2500,
    },

    ['advancedrepairkit'] = {
        label = 'Advanced Repair Kit',
        weight = 4000,
    },

    ['diamond_ring'] = {
        label = 'Diamond',
        weight = 1500,
    },

    ['rolex'] = {
        label = 'Golden Watch',
        weight = 1500,
    },

    ['goldbar'] = {
        label = 'Gold Bar',
        weight = 1500,
    },

    ['goldchain'] = {
        label = 'Golden Chain',
        weight = 1500,
    },

    ['crack_baggy'] = {
        label = 'Crack Baggy',
        weight = 100,
    },

    ['cokebaggy'] = {
        label = 'Bag of Coke',
        weight = 100,
    },

    ['coke_brick'] = {
        label = 'Coke Brick',
        weight = 2000,
    },

    ['coke_small_brick'] = {
        label = 'Coke Package',
        weight = 1000,
    },

    ['xtcbaggy'] = {
        label = 'Bag of Ecstasy',
        weight = 100,
    },

    ['meth'] = {
        label = 'Methamphetamine',
        weight = 100,
    },

    ['oxy'] = {
        label = 'Oxycodone',
        weight = 100,
    },

    ['weed_ak47'] = {
        label = 'AK47 2g',
        weight = 200,
    },

    ['weed_ak47_seed'] = {
        label = 'AK47 Seed',
        weight = 1,
    },

    ['weed_skunk'] = {
        label = 'Skunk 2g',
        weight = 200,
    },

    ['weed_skunk_seed'] = {
        label = 'Skunk Seed',
        weight = 1,
    },

    ['weed_amnesia'] = {
        label = 'Amnesia 2g',
        weight = 200,
    },

    ['weed_amnesia_seed'] = {
        label = 'Amnesia Seed',
        weight = 1,
    },

    ['weed_og-kush'] = {
        label = 'OGKush 2g',
        weight = 200,
    },

    ['weed_og-kush_seed'] = {
        label = 'OGKush Seed',
        weight = 1,
    },

    ['weed_white-widow'] = {
        label = 'OGKush 2g',
        weight = 200,
    },

    ['weed_white-widow_seed'] = {
        label = 'White Widow Seed',
        weight = 1,
    },

    ['weed_purple-haze'] = {
        label = 'Purple Haze 2g',
        weight = 200,
    },

    ['weed_purple-haze_seed'] = {
        label = 'Purple Haze Seed',
        weight = 1,
    },

    ['weed_brick'] = {
        label = 'Weed Brick',
        weight = 2000,
    },

    ['weed_nutrition'] = {
        label = 'Plant Fertilizer',
        weight = 2000,
    },

    ['joint'] = {
        label = 'Joint',
        weight = 200,
    },

    ['rolling_paper'] = {
        label = 'Rolling Paper',
        weight = 0,
    },

    ['empty_weed_bag'] = {
        label = 'Empty Weed Bag',
        weight = 0,
    },

    ['firstaid'] = {
        label = 'First Aid',
        weight = 2500,
    },

    ['ifaks'] = {
        label = 'Individual First Aid Kit',
        weight = 2500,
    },

    ['firework1'] = {
        label = '2Brothers',
        weight = 1000,
    },

    ['firework2'] = {
        label = 'Poppelers',
        weight = 1000,
    },

    ['firework3'] = {
        label = 'WipeOut',
        weight = 1000,
    },

    ['firework4'] = {
        label = 'Weeping Willow',
        weight = 1000,
    },

    ['steel'] = {
        label = 'Steel',
        weight = 100,
    },

    ['rubber'] = {
        label = 'Rubber',
        weight = 100,
    },

    ['metalscrap'] = {
        label = 'Metal Scrap',
        weight = 100,
    },

    ['iron'] = {
        label = 'Iron',
        weight = 100,
    },

    ['copper'] = {
        label = 'Copper',
        weight = 100,
    },

    ['aluminum'] = {
        label = 'Aluminium',
        weight = 100,
    },

    ['plastic'] = {
        label = 'Plastic',
        weight = 100,
    },

    ['glass'] = {
        label = 'Glass',
        weight = 100,
    },

    ['gatecrack'] = {
        label = 'Gatecrack',
        weight = 1000,
    },

    ['cryptostick'] = {
        label = 'Crypto Stick',
        weight = 100,
    },

    ['trojan_usb'] = {
        label = 'Trojan USB',
        weight = 100,
    },

    ['toaster'] = {
        label = 'Toaster',
        weight = 5000,
    },

    ['small_tv'] = {
        label = 'Small TV',
        weight = 100,
    },

    ['security_card_01'] = {
        label = 'Security Card A',
        weight = 100,
    },

    ['security_card_02'] = {
        label = 'Security Card B',
        weight = 100,
    },

    ['drill'] = {
        label = 'Drill',
        weight = 5000,
    },

    ['thermite'] = {
        label = 'Thermite',
        weight = 1000,
    },

    ['diving_gear'] = {
        label = 'Diving Gear',
        weight = 30000,
    },

    ['diving_fill'] = {
        label = 'Diving Tube',
        weight = 3000,
    },

    ['antipatharia_coral'] = {
        label = 'Antipatharia',
        weight = 1000,
    },

    ['dendrogyra_coral'] = {
        label = 'Dendrogyra',
        weight = 1000,
    },

    ['jerry_can'] = {
        label = 'Jerrycan',
        weight = 3000,
    },

    ['nitrous'] = {
        label = 'Nitrous',
        weight = 1000,
    },

    ['wine'] = {
        label = 'Wine',
        weight = 500,
    },

    ['grape'] = {
        label = 'Grape',
        weight = 10,
    },

    ['grapejuice'] = {
        label = 'Grape Juice',
        weight = 200,
    },

    ['coffee'] = {
        label = 'Coffee',
        weight = 200,
    },

    ['vodka'] = {
        label = 'Vodka',
        weight = 500,
    },

    ['whiskey'] = {
        label = 'Whiskey',
        weight = 200,
    },

    ['beer'] = {
        label = 'Beer',
        weight = 200,
    },

    ['sandwich'] = {
        label = 'Sandwich',
        weight = 200,
    },

    ['walking_stick'] = {
        label = 'Walking Stick',
        weight = 1000,
    },

    ['lighter'] = {
        label = 'Lighter',
        weight = 200,
    },

    ['binoculars'] = {
        label = 'Binoculars',
        weight = 800,
    },

    ['stickynote'] = {
        label = 'Sticky Note',
        weight = 0,
    },

    ['empty_evidence_bag'] = {
        label = 'Empty Evidence Bag',
        weight = 200,
    },

    ['filled_evidence_bag'] = {
        label = 'Filled Evidence Bag',
        weight = 200,
    },

    ['harness'] = {
        label = 'Harness',
        weight = 200,
    },

 --[[    ['handcuffs'] = {
        label = 'Handcuffs',
        weight = 200,
    }, ]]

--VINEWOOD MDT
['mdt'] = {
    label = 'MPD PNC',
    weight = 400,
    stack = false,
    close = true,
    description = 'Police National Computer Tablet',
    client = {
        image = 'mdt.png',
    }
},
['mhs_mdt'] = {
    label = 'MHS MDT',
    weight = 400,
    stack = false,
    close = true,
    description = 'Medical Tablet for MHS Staff',
    client = {
        image = 'mhs_mdt.png',
        export = 'vinewood-emsmdt.openMDT',
    }
},
['driving_licence'] = {
    label = 'Driving Licence',
    weight = 10,
    stack = false,
    close = true,
    description = 'UK DVLA style photocard driving licence.',
    client = {
        image = 'driving_licence.png',
        status = { 'expiry' },
        export = 'vinewood_licensing.useLicence'
    }
},
    ['provisional_licence'] = {
        label = 'Provisional Driving Licence',
        weight = 10,
        stack = false,
        close = true,
        consume = 0,          -- REQUIRED: a licence is not used up when shown
        consume = 0,          -- REQUIRED: a licence is not used up when shown
        description = 'Provisional entitlement - must be accompanied',
        client = {
            image = 'provisional_licence.png',
            export = 'vinewood_licensing.useLicence'
        }
    },
-- OP MECHANIC
-- Tools & install parts
['repair_kit'] = {
    label = 'Repair Kit',
    weight = 1000,
    stack = true,
    close = true,
    consume = 0,
    client = { export = 'op-mechanic.useRepairKit' },
},
['mechanic_tablet'] = {
    label = 'Mechanic Tablet',
    weight = 900,
    stack = false,
    close = true,
    description = 'Shop tablet - work orders, invoices, parts, fleet and finances.',
    client = {
        export = 'op-mechanic.useMechanicTablet',
    },
},
['mechanic_tools'] = {
    label = 'Mechanic Tools',
    weight = 1500,
    stack = false,
    close = true,
    description = 'Toolkit required to install workshop modifications.',
},
['wheel_parts'] = {
    label = 'Wheel Parts',
    weight = 500,
    stack = true,
    close = true,
    description = 'Parts used for wheel and rim installations.',
},
['tire_parts'] = {
    label = 'Tire Parts',
    weight = 400,
    stack = true,
    close = true,
    description = 'Parts used for tires, smoke and related work.',
},
['paint_supplies'] = {
    label = 'Paint Supplies',
    weight = 350,
    stack = true,
    close = true,
    description = 'Paint, finish and pearlescent supplies.',
},
['engine_parts'] = {
    label = 'Engine Parts',
    weight = 800,
    stack = true,
    close = true,
    description = 'Parts used for engine and turbo upgrades.',
},
['brake_parts'] = {
    label = 'Brake Parts',
    weight = 450,
    stack = true,
    close = true,
    description = 'Parts used for brake upgrades.',
},
['transmission_parts'] = {
    label = 'Transmission Parts',
    weight = 700,
    stack = true,
    close = true,
    description = 'Parts used for transmission upgrades.',
},
['suspension_parts'] = {
    label = 'Suspension Parts',
    weight = 550,
    stack = true,
    close = true,
    description = 'Parts used for suspension and stance work.',
},
['body_parts'] = {
    label = 'Body Parts',
    weight = 600,
    stack = true,
    close = true,
    description = 'Body panels, armor and general bodywork parts.',
},
['exhaust_parts'] = {
    label = 'Exhaust Parts',
    weight = 500,
    stack = true,
    close = true,
    description = 'Parts used for exhaust installations.',
},
['lighting_parts'] = {
    label = 'Lighting Parts',
    weight = 300,
    stack = true,
    close = true,
    description = 'Parts used for lights, neon and xenon.',
},
['rgb_controller'] = {
    label = 'RGB Controller',
    weight = 400,
    stack = true,
    close = true,
    description = 'Controls fitted underglow strips - colour, RGB fade, flash and per-side.',
    client = {
        export = 'op-mechanic.useRgbController',
    },
},
['interior_parts'] = {
    label = 'Interior Parts',
    weight = 350,
    stack = true,
    close = true,
    description = 'Parts used for interior and dashboard colours.',
},

-- Maintenance
['engine_oil'] = {
    label = 'Engine Oil',
    weight = 250,
    stack = true,
    close = true,
    description = 'Service oil for combustion engines.',
},
['clutch_kit'] = {
    label = 'Clutch Kit',
    weight = 900,
    stack = true,
    close = true,
    description = 'Clutch assembly for workshop maintenance.',
},
['air_filter'] = {
    label = 'Air Filter',
    weight = 120,
    stack = true,
    close = true,
    description = 'Intake air filter element.',
},
['spark_plugs'] = {
    label = 'Spark Plugs',
    weight = 80,
    stack = true,
    close = true,
    description = 'Ignition plugs (usually used in sets of 4).',
},
['brake_pads'] = {
    label = 'Brake Pads',
    weight = 400,
    stack = true,
    close = true,
    description = 'Friction pads for a full axle set.',
},
['service_suspension'] = {
    label = 'Suspension Service Kit',
    weight = 700,
    stack = true,
    close = true,
    description = 'Bushings and dampers for suspension service.',
},
['tyre_set'] = {
    label = 'Tyre Set',
    weight = 1200,
    stack = true,
    close = true,
    description = 'Set of road tyres for maintenance swaps.',
},
['alternator'] = {
    label = 'Alternator',
    weight = 850,
    stack = true,
    close = true,
    description = 'Charging system alternator for ICE vehicles.',
},
['ev_motor'] = {
    label = 'EV Drive Motor',
    weight = 2500,
    stack = true,
    close = true,
    description = 'Electric drive unit service part.',
},
['ev_battery'] = {
    label = 'EV Battery Pack',
    weight = 3000,
    stack = true,
    close = true,
    description = 'Traction battery module for EV service.',
},
['ev_coolant'] = {
    label = 'EV Coolant',
    weight = 200,
    stack = true,
    close = true,
    description = 'Coolant for EV battery thermal systems.',
},

-- Nitro
['nitrous_install_kit'] = {
    label = 'Nitrous Install Kit',
    weight = 1200,
    stack = true,
    close = true,
    description = 'Workshop kit that enables NOS bottles on a vehicle.',
},
['nitrous_bottle'] = {
    label = 'Nitrous Bottle',
    weight = 2000,
    stack = true,
    close = true,
    description = 'Full NOS bottle. Use near the front of a kit-equipped vehicle to refill.',
    client = {
        event = 'opm:client:nitro:useBottle',
    },
},
['empty_nitrous_bottle'] = {
    label = 'Empty Nitrous Bottle',
    weight = 800,
    stack = true,
    close = true,
    description = 'Spent NOS bottle.',
},

-- Field kits & care (usable)
['engine_kit'] = {
    label = 'Engine Kit',
    weight = 2000,
    stack = true,
    close = true,
    description = 'Field kit to repair a vehicle engine (F6 or use item).',
    client = {
        export = 'op-mechanic.useEngineKit',
    },
},
['body_kit'] = {
    label = 'Body Kit',
    weight = 1800,
    stack = true,
    close = true,
    description = 'Field kit to repair vehicle bodywork (F6 or use item).',
    client = {
        export = 'op-mechanic.useBodyKit',
    },
},
['cleaning_kit'] = {
    label = 'Cleaning Kit',
    weight = 500,
    stack = true,
    close = true,
    description = 'Sponge and cleaner to wash a vehicle (F6 or use item).',
    client = {
        export = 'op-mechanic.useCleaningKit',
    },
},
['car_wax'] = {
    label = 'Car Wax',
    weight = 200,
    stack = true,
    close = true,
    description = 'Protective wax - vehicle gets dirty slower for a while.',
    client = {
        export = 'op-mechanic.useCarWax',
    },
},

-- Tuning kits
['engine_swap_i4'] = {
    label = 'I4 Engine Swap',
    weight = 3500,
    stack = true,
    close = true,
    description = 'Twin-scroll I4 crate engine for workshop swaps.',
},
['engine_swap_v6'] = {
    label = 'V6 Engine Swap',
    weight = 4200,
    stack = true,
    close = true,
    description = 'Street V6 crate engine for workshop swaps.',
},
['engine_swap_v8'] = {
    label = 'V8 Engine Swap',
    weight = 5000,
    stack = true,
    close = true,
    description = 'Forged V8 crate engine for workshop swaps.',
},
['engine_swap_v12'] = {
    label = 'V12 Engine Swap',
    weight = 5800,
    stack = true,
    close = true,
    description = 'Motorsport V12 crate engine for workshop swaps.',
},
['tyre_track_slick'] = {
    label = 'Track Slick Tires',
    weight = 1600,
    stack = true,
    close = true,
    description = 'Dry-track slick compound set.',
},
['tyre_street_semi'] = {
    label = 'Street Semi-Slick Tires',
    weight = 1400,
    stack = true,
    close = true,
    description = 'Sticky road-legal semi-slick set.',
},
['tyre_trail_mud'] = {
    label = 'Trail Mud Tires',
    weight = 1500,
    stack = true,
    close = true,
    description = 'Soft-surface trail / mud tire set.',
},
['brake_race_ceramic'] = {
    label = 'Race Ceramic Brakes',
    weight = 900,
    stack = true,
    close = true,
    description = 'High-friction ceramic brake package.',
},
['brake_endurance'] = {
    label = 'Endurance Brake Kit',
    weight = 850,
    stack = true,
    close = true,
    description = 'Fade-resistant endurance brake package.',
},
['drivetrain_awd'] = {
    label = 'AWD Drivetrain Kit',
    weight = 2200,
    stack = true,
    close = true,
    description = 'All-wheel-drive conversion hardware.',
},
['drivetrain_rwd'] = {
    label = 'RWD Drivetrain Kit',
    weight = 1800,
    stack = true,
    close = true,
    description = 'Rear-wheel-drive conversion hardware.',
},
['drivetrain_fwd'] = {
    label = 'FWD Drivetrain Kit',
    weight = 1800,
    stack = true,
    close = true,
    description = 'Front-wheel-drive conversion hardware.',
},


-- TX AMBO JOB
	['bandage'] = {
		label = 'Bandage',
		weight = 50,
		stack = true,
		close = true,
        consume = 1,
	},

	['ifak'] = {
		label = 'IFAK',
		weight = 200,
		stack = true,
		close = true,
	},

	['gauze'] = {
		label = 'Gauze',
		weight = 50,
		stack = true,
		close = true,
	},

	['burn_gel'] = {
		label = 'Burn Gel',
		weight = 100,
		stack = true,
		close = true,
	},

	['surgical_kit'] = {
		label = 'Surgical Kit',
		weight = 500,
		stack = true,
		close = true,
	},

	['saline_bag'] = {
		label = 'Saline Bag',
		weight = 300,
		stack = true,
		close = true,
	},

	['leg_brace'] = {
		label = 'Leg Brace',
		weight = 300,
		stack = true,
		close = true,
	},

	['arm_brace'] = {
		label = 'Arm Brace',
		weight = 300,
		stack = true,
		close = true,
	},

	['body_brace'] = {
		label = 'Body Brace',
		weight = 1000,
		stack = true,
		close = true,
	},

	['neck_brace'] = {
		label = 'Neck Brace',
		weight = 300,
		stack = true,
		close = true,
	},

	['ice_pack'] = {
		label = 'Ice Pack',
		weight = 150,
		stack = true,
		close = true,
	},

	['defibrillator'] = {
		label = 'Defibrillator',
		weight = 1000,
		stack = true,
		close = true,
	},

	['adrenaline_syringe'] = {
		label = 'Adrenaline Syringe',
		weight = 100,
		stack = true,
		close = true,
	},

	['walking_stick'] = {
		label = 'Walking Stick',
		weight = 1000,
		stack = false,
		close = true,
	},

	['med_bag'] = {
		label = 'Medical Bag',
		weight = 500,
		stack = false,
		close = true,
	},

	['body_bag'] = {
		label = 'Body Bag',
		weight = 500,
		stack = true,
		close = true,
	},

    -- TX EVIDENCE
    	["gsr_cloth"] = {
		label = "GSR Cloth",
		weight = 100,
		stack = true,
		close = true,
	},

	["gsr_test_kit"] = {
		label = "GSR Test Kit",
		weight = 100,
		stack = true,
		close = true,
	},

	["uv_light"] = {
		label = "UV Flashlight",
		weight = 250,
		stack = true,
		close = true,
	},

	["evidence_camera"] = {
		label = "Evidence Camera",
		weight = 500,
		stack = true,
		close = true,
	},

	["fingerprint_scanner"] = {
		label = "Fingerprint Scanner",
		weight = 250,
		stack = true,
		close = true,
	},

	["bullet_casing"] = {
		label = "Bullet Casing",
		weight = 1,
		stack = false,
	},

	["bullet_fragment"] = {
		label = "Bullet Fragment",
		weight = 1,
		stack = false,
	},

	["blood_sample"] = {
		label = "Blood Sample",
		weight = 1,
		stack = false,
	},

	["fingerprint"] = {
		label = "Fingerprint Sample",
		weight = 1,
		stack = false,
	},

	["evidence"] = {
		label = "Evidence",
		weight = 1,
		stack = false,
	},

	["bullet_hole"] = {
		label = "Impact Sample",
		weight = 1,
		stack = false,
	},


    -- TK POLICE
       ['cone'] = {
		label = 'Cone',
		weight = 100,
		stack = true,
		close = true,
	},

	['barrier'] = {
		label = 'Barrier',
		weight = 100,
		stack = true,
		close = true,
	},

	['worklight'] = {
		label = 'Worklight',
		weight = 100,
		stack = true,
		close = true,
	},

	['spike_strips'] = {
		label = 'Spike Strips',
		weight = 100,
		stack = true,
		close = true,
	},

	['speed_camera'] = {
		label = 'Speed Camera',
		weight = 1000,
		stack = true,
		close = true,
	},

	['breathalyzer'] = {
		label = 'Breathalyzer',
		weight = 100,
		stack = true,
		close = true,
	},

	['fingerprint_scanner'] = {
		label = 'Fingerprint Scanner',
		weight = 100,
		stack = true,
		close = true,
	},

--[[ 	['handcuffs'] = {
		label = 'Handcuffs',
		weight = 100,
		stack = true,
		close = true,
	}, ]]

	['bodycam'] = {
		label = 'Bodycam',
		weight = 100,
		stack = true,
		close = true,
	},

	['dash_cam'] = {
		label = 'Dashcam',
		weight = 100,
		stack = true,
		close = true,
	},

	['glass_riot_shield'] = {
		label = 'Glass Riot Shield',
		weight = 1000,
		stack = true,
		close = true,
		allowArmed = true,
	},

	['metal_riot_shield'] = {
		label = 'Metal Riot Shield',
		weight = 1000,
		stack = true,
		close = true,
		allowArmed = true,
	},

	['night_vision_goggles'] = {
		label = 'Night Vision Goggles',
		weight = 250,
		stack = true,
		close = true,
	},

	['thermal_vision_goggles'] = {
		label = 'Thermal Vision Goggles',
		weight = 250,
		stack = true,
		close = true,
	},

    --LG Banking
        ['debitcard'] = {
        label = 'Debit Card',
        weight = 3,
        type = 'item',
        image = 'bank_card.png',
        unique = true,
        useable = true,
        shouldClose = true,
        combinable = nil,
        description = 'A Personal Debit Card.',
    },


    --TK DRUGS
    ['og_kush_seed'] = {
        label = 'OG Kush Seed',
        weight = 1,
        stack = true,
    },

    ['northern_lights_seed'] = {
        label = 'Northern Lights Seed',
        weight = 1,
        stack = true,
    },

    ['dosidos_seed'] = {
        label = 'Do-Si-Dos Seed',
        weight = 1,
        stack = true,
    },

    ['acapulco_gold_seed'] = {
        label = 'Acapulco Gold Seed',
        weight = 1,
        stack = true,
    },

    ['low_quality_og_kush'] = {
        label = 'Low-Quality OG Kush',
        weight = 1,
        stack = true,
    },

    ['medium_quality_og_kush'] = {
        label = 'Medium-Quality OG Kush',
        weight = 1,
        stack = true,
    },

    ['high_quality_og_kush'] = {
        label = 'High-Quality OG Kush',
        weight = 1,
        stack = true,
    },

    ['exotic_quality_og_kush'] = {
        label = 'Exotic-Quality OG Kush',
        weight = 1,
        stack = true,
    },

    ['low_quality_northern_lights'] = {
        label = 'Low-Quality Northern Lights',
        weight = 1,
        stack = true,
    },

    ['medium_quality_northern_lights'] = {
        label = 'Medium-Quality Northern Lights',
        weight = 1,
        stack = true,
    },

    ['high_quality_northern_lights'] = {
        label = 'High-Quality Northern Lights',
        weight = 1,
        stack = true,
    },

    ['exotic_quality_northern_lights'] = {
        label = 'Exotic-Quality Northern Lights',
        weight = 1,
        stack = true,
    },

    ['low_quality_dosidos'] = {
        label = 'Low-Quality Do-Si-Dos',
        weight = 1,
        stack = true,
    },

    ['medium_quality_dosidos'] = {
        label = 'Medium-Quality Do-Si-Dos',
        weight = 1,
        stack = true,
    },

    ['high_quality_dosidos'] = {
        label = 'High-Quality Do-Si-Dos',
        weight = 1,
        stack = true,
    },

    ['exotic_quality_dosidos'] = {
        label = 'Exotic-Quality Do-Si-Dos',
        weight = 1,
        stack = true,
    },

    ['low_quality_acapulco_gold'] = {
        label = 'Low-Quality Acapulco Gold',
        weight = 1,
        stack = true,
    },

    ['medium_quality_acapulco_gold'] = {
        label = 'Medium-Quality Acapulco Gold',
        weight = 1,
        stack = true,
    },

    ['high_quality_acapulco_gold'] = {
        label = 'High-Quality Acapulco Gold',
        weight = 1,
        stack = true,
    },

    ['exotic_quality_acapulco_gold'] = {
        label = 'Exotic-Quality Acapulco Gold',
        weight = 1,
        stack = true,
    },

    ['liquid_meth'] = {
        label = 'Liquid Meth',
        weight = 1,
        stack = true,
    },

    ['baggy'] = {
        label = 'Baggy',
        weight = 1,
        stack = true,
    },

    ['empty_tray'] = {
        label = 'Empty Tray',
        weight = 5,
        stack = true,
    },

    ['liquid_meth_tray'] = {
        label = 'Liquid Meth Tray',
        weight = 20,
        stack = true,
    },

    ['meth_tray'] = {
        label = 'Meth Tray',
        weight = 20,
        stack = true,
    },

    ['low_quality_bagged_og_kush'] = {
        label = 'Bagged Low-Quality OG Kush',
        weight = 20,
        stack = true,
    },

    ['medium_quality_bagged_og_kush'] = {
        label = 'Bagged Medium-Quality OG Kush',
        weight = 20,
        stack = true,
    },

    ['high_quality_bagged_og_kush'] = {
        label = 'Bagged High-Quality OG Kush',
        weight = 20,
        stack = true,
    },

    ['exotic_quality_bagged_og_kush'] = {
        label = 'Bagged Exotic-Quality OG Kush',
        weight = 20,
        stack = true,
    },

    ['low_quality_bagged_northern_lights'] = {
        label = 'Bagged Low-Quality Northern Lights',
        weight = 20,
        stack = true,
    },

    ['medium_quality_bagged_northern_lights'] = {
        label = 'Bagged Medium-Quality Northern Lights',
        weight = 20,
        stack = true,
    },

    ['high_quality_bagged_northern_lights'] = {
        label = 'Bagged High-Quality Northern Lights',
        weight = 20,
        stack = true,
    },

    ['exotic_quality_bagged_northern_lights'] = {
        label = 'Bagged Exotic-Quality Northern Lights',
        weight = 20,
        stack = true,
    },

    ['low_quality_bagged_dosidos'] = {
        label = 'Bagged Low-Quality Do-Si-Dos',
        weight = 20,
        stack = true,
    },

    ['medium_quality_bagged_dosidos'] = {
        label = 'Bagged Medium-Quality Do-Si-Dos',
        weight = 20,
        stack = true,
    },

    ['high_quality_bagged_dosidos'] = {
        label = 'Bagged High-Quality Do-Si-Dos',
        weight = 20,
        stack = true,
    },

    ['exotic_quality_bagged_dosidos'] = {
        label = 'Bagged Exotic-Quality Do-Si-Dos',
        weight = 20,
        stack = true,
    },

    ['low_quality_bagged_acapulco_gold'] = {
        label = 'Bagged Low-Quality Acapulco Gold',
        weight = 20,
        stack = true,
    },

    ['medium_quality_bagged_acapulco_gold'] = {
        label = 'Bagged Medium-Quality Acapulco Gold',
        weight = 20,
        stack = true,
    },

    ['high_quality_bagged_acapulco_gold'] = {
        label = 'Bagged High-Quality Acapulco Gold',
        weight = 20,
        stack = true,
    },

    ['exotic_quality_bagged_acapulco_gold'] = {
        label = 'Bagged Exotic-Quality Acapulco Gold',
        weight = 20,
        stack = true,
    },

    ['bagged_meth'] = {
        label = 'Bagged Meth',
        weight = 20,
        stack = true,
    },

    ['bagging_table'] = {
        label = 'Bagging Table',
        weight = 1000,
        stack = true,
    },

    ['cauldron'] = {
        label = 'Cauldron',
        weight = 500,
        stack = true,
    },

    ['low_quality_coca_leaf'] = {
        label = 'Low-Quality Coca Leaf',
        weight = 5,
        stack = true,
    },

    ['medium_quality_coca_leaf'] = {
        label = 'Medium-Quality Coca Leaf',
        weight = 5,
        stack = true,
    },

    ['high_quality_coca_leaf'] = {
        label = 'High-Quality Coca Leaf',
        weight = 5,
        stack = true,
    },

    ['exotic_quality_coca_leaf'] = {
        label = 'Exotic-Quality Coca Leaf',
        weight = 5,
        stack = true,
    },

    ['low_quality_coke_base'] = {
        label = 'Low-Quality Cocaine Base',
        weight = 1,
        stack = true,
    },

    ['medium_quality_coke_base'] = {
        label = 'Medium-Quality Cocaine Base',
        weight = 1,
        stack = true,
    },

    ['high_quality_coke_base'] = {
        label = 'High-Quality Cocaine Base',
        weight = 1,
        stack = true,
    },

    ['exotic_quality_coke_base'] = {
        label = 'Exotic-Quality Cocaine Base',
        weight = 1,
        stack = true,
    },

    ['meth_cooking_table'] = {
        label = 'Meth Cooking Table',
        weight = 1000,
        stack = true,
    },

    ['phos'] = {
        label = 'Phos',
        weight = 1,
        stack = true,
    },

    ['acid'] = {
        label = 'Acid',
        weight = 1,
        stack = true,
    },

    ['pseudo'] = {
        label = 'Pseudo',
        weight = 1,
        stack = true,
    },

    ['explosive_meth'] = {
        label = 'Explosive Meth',
        weight = 1,
        stack = true,
    },

    ['mixer'] = {
        label = 'Mixer',
        weight = 1,
        stack = true,
    },

    ['petrol_can'] = {
        label = 'Petrol Can',
        weight = 500,
        stack = true,
    },

    ['meth_oven'] = {
        label = 'Meth Oven',
        weight = 2500,
        stack = true,
    },

    ['coke_oven'] = {
        label = 'Coke Oven',
        weight = 2500,
        stack = true,
    },

    ['low_quality_cocaine'] = {
        label = 'Low-Quality Cocaine',
        weight = 1,
        stack = true,
    },

    ['medium_quality_cocaine'] = {
        label = 'Medium-Quality Cocaine',
        weight = 1,
        stack = true,
    },

    ['high_quality_cocaine'] = {
        label = 'High-Quality Cocaine',
        weight = 1,
        stack = true,
    },

    ['exotic_quality_cocaine'] = {
        label = 'Exotic-Quality Cocaine',
        weight = 1,
        stack = true,
    },

    ['low_quality_bagged_cocaine'] = {
        label = 'Bagged Low-Quality Cocaine',
        weight = 20,
        stack = true,
    },

    ['medium_quality_bagged_cocaine'] = {
        label = 'Bagged Medium-Quality Cocaine',
        weight = 20,
        stack = true,
    },

    ['high_quality_bagged_cocaine'] = {
        label = 'Bagged High-Quality Cocaine',
        weight = 20,
        stack = true,
    },

    ['exotic_quality_bagged_cocaine'] = {
        label = 'Bagged Exotic-Quality Cocaine',
        weight = 20,
        stack = true,
    },

    ['meth'] = {
        label = 'Meth',
        weight = 1,
        stack = true,
    },

    ['coca_seed'] = {
        label = 'Coca Seed',
        weight = 1,
        stack = true,
    },

    ['plant_pot'] = {
        label = 'Plant Pot',
        weight = 100,
        stack = true,
    },

    ['fertilizer'] = {
        label = 'Fertilizer',
        weight = 10,
        stack = true,
    },

   -- ['water_bottle'] = {
   --     label = 'Water Bottle',
   --     weight = 100,
   --     stack = true,
  --      close = true,
  --      description = '350 kcal',
  --  },

    ['default_lamp'] = {
        label = 'Lamp',
        weight = 200,
        stack = true,
    },

    ['press'] = {
        label = 'Press',
        weight = 2500,
        stack = true,
    },

    ['low_quality_coke_brick'] = {
        label = 'Low-Quality Coke Brick',
        weight = 100,
        stack = true,
    },

    ['medium_quality_coke_brick'] = {
        label = 'Medium-Quality Coke Brick',
        weight = 100,
        stack = true,
    },

    ['high_quality_coke_brick'] = {
        label = 'High-Quality Coke Brick',
        weight = 100,
        stack = true,
    },

    ['exotic_quality_coke_brick'] = {
        label = 'Exotic-Quality Coke Brick',
        weight = 100,
        stack = true,
    },

    ['cubensis'] = {
        label = 'Cubensis',
        weight = 1,
        stack = true,
    },

    ['liberty_cap'] = {
        label = 'Liberty Cap',
        weight = 1,
        stack = true,
    },

    ['fly_agaric'] = {
        label = 'Fly Agaric',
        weight = 1,
        stack = true,
    },

    ['dried_cubensis'] = {
        label = 'Dried Cubensis',
        weight = 1,
        stack = true,
    },

    ['dried_liberty_cap'] = {
        label = 'Dried Liberty Cap',
        weight = 1,
        stack = true,
    },

    ['dried_fly_agaric'] = {
        label = 'Dried Fly Agaric',
        weight = 1,
        stack = true,
    },

    ['bagged_cubensis'] = {
        label = 'Bagged Cooked Cubensis',
        weight = 20,
        stack = true,
    },

    ['bagged_liberty_cap'] = {
        label = 'Bagged Cooked Liberty Cap',
        weight = 20,
        stack = true,
    },

    ['bagged_fly_agaric'] = {
        label = 'Bagged Cooked Fly Agaric',
        weight = 20,
        stack = true,
    },

    ['cooked_cubensis'] = {
        label = 'Cooked Cubensis',
        weight = 1,
        stack = true,
    },

    ['cooked_liberty_cap'] = {
        label = 'Cooked Liberty Cap',
        weight = 1,
        stack = true,
    },

    ['cooked_fly_agaric'] = {
        label = 'Cooked Fly Agaric',
        weight = 1,
        stack = true,
    },

    ['poppy_resin'] = {
        label = 'Poppy Resin',
        weight = 1,
        stack = true,
    },

    ['acetic_anhydride'] = {
        label = 'Acetic Anhydride',
        weight = 1,
        stack = true,
    },

    ['empty_syringe'] = {
        label = 'Empty Syringe',
        weight = 1,
        stack = true,
    },

    ['heroin_syringe'] = {
        label = 'Heroin Syringe',
        weight = 1,
        stack = true,
    },

    ['rye_ergot'] = {
        label = 'Rye Ergot',
        weight = 1,
        stack = true,
    },

    ['diethylamine'] = {
        label = 'Diethylamine',
        weight = 1,
        stack = true,
    },

    ['paper_sheet'] = {
        label = 'Paper Sheet',
        weight = 1,
        stack = true,
    },

    ['lsd_sheet'] = {
        label = 'LSD Sheet',
        weight = 5,
        stack = true,
    },

    ['heroin_cooking_table'] = {
        label = 'Heroin Cooking Table',
        weight = 1500,
        stack = true,
    },

    ['lsd_table'] = {
        label = 'LSD Table',
        weight = 1500,
        stack = true,
    },

    ['joint_roller_table'] = {
        label = 'Joint Roller Table',
        weight = 1500,
        stack = true,
    },

    ['rolling_paper'] = {
        label = 'Rolling Paper',
        weight = 1,
        stack = true,
    },

    ['low_quality_og_kush_joint'] = {
        label = 'Low-Quality OG Kush Joint',
        weight = 1,
        stack = true,
    },

    ['medium_quality_og_kush_joint'] = {
        label = 'Medium-Quality OG Kush Joint',
        weight = 1,
        stack = true,
    },

    ['high_quality_og_kush_joint'] = {
        label = 'High-Quality OG Kush Joint',
        weight = 1,
        stack = true,
    },

    ['exotic_quality_og_kush_joint'] = {
        label = 'Exotic-Quality OG Kush Joint',
        weight = 1,
        stack = true,
    },

    ['low_quality_northern_lights_joint'] = {
        label = 'Low-Quality Northern Lights Joint',
        weight = 1,
        stack = true,
    },

    ['medium_quality_northern_lights_joint'] = {
        label = 'Medium-Quality Northern Lights Joint',
        weight = 1,
        stack = true,
    },

    ['high_quality_northern_lights_joint'] = {
        label = 'High-Quality Northern Lights Joint',
        weight = 1,
        stack = true,
    },

    ['exotic_quality_northern_lights_joint'] = {
        label = 'Exotic-Quality Northern Lights Joint',
        weight = 1,
        stack = true,
    },

    ['low_quality_dosidos_joint'] = {
        label = 'Low-Quality Do-Si-Dos Joint',
        weight = 1,
        stack = true,
    },

    ['medium_quality_dosidos_joint'] = {
        label = 'Medium-Quality Do-Si-Dos Joint',
        weight = 1,
        stack = true,
    },

    ['high_quality_dosidos_joint'] = {
        label = 'High-Quality Do-Si-Dos Joint',
        weight = 1,
        stack = true,
    },

    ['exotic_quality_dosidos_joint'] = {
        label = 'Exotic-Quality Do-Si-Dos Joint',
        weight = 1,
        stack = true,
    },

    ['low_quality_acapulco_gold_joint'] = {
        label = 'Low-Quality Acapulco Gold Joint',
        weight = 1,
        stack = true,
    },

    ['medium_quality_acapulco_gold_joint'] = {
        label = 'Medium-Quality Acapulco Gold Joint',
        weight = 1,
        stack = true,
    },

    ['high_quality_acapulco_gold_joint'] = {
        label = 'High-Quality Acapulco Gold Joint',
        weight = 1,
        stack = true,
    },

    ['exotic_quality_acapulco_gold_joint'] = {
        label = 'Exotic-Quality Acapulco Gold Joint',
        weight = 1,
        stack = true,
    },

    ['trap_phone'] = {
        label = 'Trap Phone',
        weight = 250,
        stack = true,
    },

    ['drug_shelf'] = {
        label = 'Drug Shelf',
        weight = 1000,
        stack = true,
    },

    ['drying_rack'] = {
        label = 'Drying Rack',
        weight = 500,
        stack = true,
    },

    ['meth_chiller'] = {
        label = 'Meth Chiller',
        weight = 1000,
        stack = true,
    },

    ['ac_unit'] = {
        label = 'AC Unit',
        weight = 500,
        stack = true,
    },

    ['methadone'] = {
        label = 'Methadone',
        weight = 1,
        stack = true,
    },

    ['addiction_meds'] = {
        label = 'Addiction Meds',
        weight = 1,
        stack = true,
    },

    ['banana'] = {
        label = 'Banana',
        weight = 1,
        stack = true,
    },

    ['caffeine_powder'] = {
        label = 'Caffeine Powder',
        weight = 1,
        stack = true,
    },

    ['glitter_powder'] = {
        label = 'Glitter Powder',
        weight = 1,
        stack = true,
    },

    ['speedball_syringe'] = {
        label = 'Speedball Syringe',
        weight = 1,
        stack = true,
    },

    ['wet_joint'] = {
        label = 'Wet Joint',
        weight = 1,
        stack = true,
    },

    ['glitter_bomb_meth'] = {
        label = 'Glitter Bomb Meth',
        weight = 1,
        stack = true,
    },

-- GANG TABLET
['crime_tablet'] = {
    label = 'Crime Tablet',
    weight = 1,
    type = 'item',
    image = 'tablet.png', -- Optional, if you want an image for it
    useable = true,
    description = 'A tablet for various crime-related tasks.',
    client = {
	event = 'op-crime:openCrimeTablet'
    }
},
['rope'] = {
    label = "Rope",
    weight = 250,
    client = {
      event = "op-crime:openHandcuffsMenu",
    }
},
['spray_remover'] = {
    label = "Spray Remover",
    weight = 250,
    client = {
      event = "op-crime:useRemover",
    }
},
['spray_can'] = {
    label = "Gang Spray Can",
    weight = 1500,
    client = {
      event = "op-crime:useSpray",
    }
},
['spy_binoculars'] = {
	label = "Tactical Binoculars",
	weight = 1500,
	client = {
		event = "op-crime:spybinoculars:client:toggle",
	}
},
['spy_gps']= {
	label = "GPS Tracker",
	weight = 1500,
	client = {
		event = "op-crime:spy-gps:placeGps",
	}
},
['spy_cam']= {
	label = "Hidden Camera",
	weight = 1500,
	client = {
		event = "op-crime:addSpyItem:SpyCam",
	}
},
['spy_motionsensor']= {
	label = "Motion Sensor",
	weight = 1500,
	client = {
		event = "op-crime:addSpyItem:MotionSensor",
	}
},
['spy_cam_terminal']= {
	label = "Camera Terminal",
	weight = 1500,
	client = {
		event = "op-crime:openSpyCamTerminal",
	}
},
['spy_detector']= {
	label = "Signal Detector",
	weight = 1500,
	client = {
		event = "op-crime:detectorItem",
	}
},
['cocaine'] = {
    label = "Cocaine 1g",
    weight = 1,
},
['meth'] = {
    label = "Crystal Meth 1g",
    weight = 1,
},
['weed'] = {
    label = "Weed 1g",
    weight = 1,
},

-- HOUSE ROBBERY
["silver_coin"] = {
		label = 'Silver Coin',
		weight = 50,
	},

	["gold_coin"] = {
		label = 'Gold Coin',
		weight = 50,
	},

	["charlotte_ring"] = {
		label = 'Charlotte Ring',
		weight = 50,
	},

	["simbolos_chain"] = {
		label = 'Simbolos Chain',
		weight = 100,
	},

	["action_figure"] = {
		label = 'Action Figure',
		weight = 100,
	},

	["nominos_ring"] = {
		label = 'Nominos Ring',
		weight = 50,
	},

	["boss_chain"] = {
		label = 'BOSS Chain',
		weight = 200,
	},

	["branded_cigarette"] = {
		label = 'Branded Cigarette',
		weight = 10,
	},

	["branded_cigarette_box"] = {
		label = 'Branded Cigarette Box',
		weight = 200,
	},

	["ninja_figure"] = {
		label = 'Ninja Figure',
		weight = 50,
	},

	["painting"] = {
		label = 'Painting',
		weight = 100,
	},

	["statue"] = {
		label = 'Statue',
		weight = 200,
	},

	["ancient_egypt_artifact"] = {
		label = 'Ancient Egypt Artifact',
		weight = 200,
	},

	["ruby"] = {
		label = 'Ruby',
		weight = 100,
	},

	["diamond"] = {
		label = 'Diamond',
		weight = 100,
	},

	["danburite"] = {
		label = 'Danburite',
		weight = 100,
	},

	["television"] = {
		label = 'Television',
		weight = 5000,
		stack = false
	},

   ["coffee_machine"] = {
		label = 'Coffee Machine',
		weight = 1000,
		stack = false
	},

	["computer"] = {
		label = 'Computer',
		weight = 2500,
		stack = false
	},

	["microwave"] = {
		label = 'Microwave',
		weight = 3500,
		stack = false
	},

	["music_player"] = {
		label = 'Music Player',
		weight = 2000,
		stack = false
	},

	["lockpick"] = {
		label = 'Lockpick',
		weight = 10,
		stack = true
	},

	["cutter"] = {
		label = 'Cutter',
		weight = 1000,
		stack = true
	},

-- KQ WEED
['kq_weed_pot'] = {
        label = "Weed pot",
        weight = 2000,
        stack = true,
        consume = 0,
        server = {
            export = 'kq_weed.UsePot',
        },
    },

    ['kq_weed_table'] = {
        label = "Weed Packing Table",
        weight = 8000,
        stack = true,
        consume = 0,
        server = {
            export = 'kq_weed.UseTable',
        },
    },

    ['kq_weed_press'] = {
        label = "Weed Press",
        weight = 10000,
        stack = true,
        consume = 0,
        server = {
            export = 'kq_weed.UsePress',
        },
    },

    ['kq_weed_tent'] = {
        label = "Grow tent",
        weight = 4000,
        stack = true,
        consume = 0,
    },

    ['kq_weed_watering_system'] = {
        label = "Plant watering system",
        weight = 3000,
        stack = true,
        consume = 0,
    },

    ['kq_weed_bag_empty'] = {
        label = "Plastic baggie",
        weight = 1,
        stack = true,
        consume = 0,
    },

    ['kq_weed_paper'] = {
        label = "Rolling paper",
        weight = 1,
        stack = true,
        consume = 0,
    },

    ['kq_weed_pesticide_spray'] = {
        label = "Pesticide Spray",
        weight = 500,
        stack = true,
        consume = 0,
    },

    ['kq_weed_fertilizer_speed'] = {
        label = "Fertilizer (Growth Speed)",
        weight = 500,
        stack = true,
        consume = 0,
    },

    ['kq_weed_fertilizer_yield'] = {
        label = "Fertilizer (Yield Amount)",
        weight = 500,
        stack = true,
        consume = 0,
    },

    ['kq_weed_fertilizer_resistance'] = {
        label = "Fertilizer (Resistance Booster)",
        weight = 500,
        stack = true,
        consume = 0,
    },

    ['kq_weed_fertilizer_blackmarket'] = {
        label = "Fertilizer (Blackmarket)",
        weight = 500,
        stack = true,
        consume = 0,
    },

    ['kq_weed_bud_og_kush'] = {
        label = "Weed bud (OG Kush)",
        weight = 5,
        stack = true,
        consume = 0,
    },

    ['kq_weed_seed_og_kush'] = {
        label = "Weed seed (OG Kush)",
        weight = 1,
        stack = true,
        consume = 0,
    },

    ['kq_weed_bag_og_kush'] = {
        label = "Weed baggie (OG Kush)",
        weight = 5,
        stack = true,
        consume = 0,
    },

    ['kq_weed_joint_og_kush'] = {
        label = "Joint (OG Kush)",
        weight = 3,
        stack = true,
        close = true,
        consume = 0,
        server = {
            export = 'kq_weed.SmokeJoint',
        },
    },

    ['kq_weed_brick_og_kush'] = {
        label = "Weed brick (OG Kush)",
        weight = 100,
        stack = true,
        consume = 0,
    },



    ['kq_weed_bud_purple_haze'] = {
        label = "Weed bud (Purple Haze)",
        weight = 5,
        stack = true,
        consume = 0,
    },

    ['kq_weed_seed_purple_haze'] = {
        label = "Weed seed (Purple Haze)",
        weight = 1,
        stack = true,
        consume = 0,
    },

    ['kq_weed_bag_purple_haze'] = {
        label = "Weed baggie (Purple Haze)",
        weight = 5,
        stack = true,
        consume = 0,
    },

    ['kq_weed_joint_purple_haze'] = {
        label = "Joint (Purple Haze)",
        weight = 3,
        stack = true,
        close = true,
        consume = 0,
        server = {
            export = 'kq_weed.SmokeJoint',
        },
    },

    ['kq_weed_brick_purple_haze'] = {
        label = "Weed brick (Purple Haze)",
        weight = 100,
        stack = true,
        consume = 0,
    },



    ['kq_weed_bud_white_widow'] = {
        label = "Weed bud (White widow)",
        weight = 5,
        stack = true,
        consume = 0,
    },

    ['kq_weed_seed_white_widow'] = {
        label = "Weed seed (White widow)",
        weight = 1,
        stack = true,
        consume = 0,
    },

    ['kq_weed_bag_white_widow'] = {
        label = "Weed baggie (White widow)",
        weight = 5,
        stack = true,
        consume = 0,
    },

    ['kq_weed_joint_white_widow'] = {
        label = "Joint (White widow)",
        weight = 3,
        stack = true,
        close = true,
        consume = 0,
        server = {
            export = 'kq_weed.SmokeJoint',
        },
    },

    ['kq_weed_brick_white_widow'] = {
        label = "Weed brick (White widow)",
        weight = 100,
        stack = true,
        consume = 0,
    },


    ['kq_weed_bud_blue_dream'] = {
        label = "Weed bud (Blue dream)",
        weight = 5,
        stack = true,
        consume = 0,
    },

    ['kq_weed_seed_blue_dream'] = {
        label = "Weed seed (Blue dream)",
        weight = 1,
        stack = true,
        consume = 0,
    },

    ['kq_weed_bag_blue_dream'] = {
        label = "Weed baggie (Blue dream)",
        weight = 5,
        stack = true,
        consume = 0,
    },

    ['kq_weed_joint_blue_dream'] = {
        label = "Joint (Blue dream)",
        weight = 3,
        stack = true,
        close = true,
        consume = 0,
        server = {
            export = 'kq_weed.SmokeJoint',
        },
    },

    ['kq_weed_brick_blue_dream'] = {
        label = "Weed brick (Blue dream)",
        weight = 100,
        stack = true,
        consume = 0,
    },
    ['watering_can'] = {
        label = "Watering Can",
        weight = 1,
        stack = false,
        consume = 0,
    },  
    
    
-- WHITEBOARDS
  ['place_poster'] = {
      label = 'Poster',
      server = {
        export = "of_whiteboard.place_image"  
      },
      weight = 100,
  },
  ['edit_poster'] = {
      label = 'Marker set',
      server = {
        export = "of_whiteboard.edit_image"  
      },
      weight = 100,
  },
  ['remove_poster'] = {
      label = 'Clean tools',
      server = {
        export = "of_whiteboard.remove_image"  
      },
      weight = 100,
  },

-- KQ_COCAINE
    ["coke"] = {
        label = "Cocaine",
        weight = 500,
        stack = true,
        close = true,
    },

    ["cement"] = {
        label = "Cement",
        weight = 500,
        stack = true,
        close = true,
        consume = 0,
        server = {
            export = 'kq_cocaine.UseCement',
        },
    },

    ["hydrochloric_acid"] = {
        label = "Hydrochloric acid",
        weight = 1000,
        stack = true,
        close = true,
    },

    ["coca_blend"] = {
        label = "Coca blend",
        weight = 200,
        stack = true,
        close = true,
    },

    ["coca_leaf"] = {
        label = "Coca leaf",
        weight = 100,
        stack = true,
        close = true,
        consume = 0,
        server = {
            export = 'kq_cocaine.UseLeaf',
        },
    },

    ["coca_paste"] = {
        label = "Coca paste",
        weight = 100,
        stack = true,
        close = true,
    },

    ["gasoline"] = {
        label = "Gasoline",
        weight = 3000,
        stack = true,
        close = true,
    },



-- KQ OutfitBag V2
    ["kq_outfitbag"] = {
        label = "Outfit bag",
        weight = 4,
        stack = true,
        close = true,
        consume = 0,
        server = {
            export = 'kq_outfitbag2.UseBag',
        },
    },

-- KQ DEALING    
    ['kq_plugphone'] = {
        label = "Plug Phone",
        weight = 250,
        stack = false,
        consume = 0,
        server = {
            export = 'kq_drugdeals.UsePlugPhone',
        },
    },

    ['kq_trapphone'] = {
        label = "Trap Phone",
        weight = 150,
        stack = false,
        consume = 0,
        server = {
            export = 'kq_drugdeals.UseTrapPhone',
        },
    },

    ['kq_stingphone'] = {
        label = "Sting Phone",
        weight = 250,
        stack = false,
        consume = 0,
        server = {
            export = 'kq_drugdeals.UseStingPhone',
        },
    },

    ['kq_drugpackage'] = {
        label = "Sealed Drug Package",
        weight = 1000,
        stack = true,
        consume = 0,
    },

-- KQ SMASH N GRAB 
["cement"] = {
        label = "Cement",
        weight = 5000,
        stack = true,
        close = true,
        consume = 0,
    },

    ["expensive_sneakers"] = {
        label = "Designer sneakers",
        weight = 1000,
        stack = true,
        close = true,
    },

    ["expensive_bag"] = {
        label = "Designer bag",
        weight = 1000,
        stack = true,
        close = true,
    },
    ["copper"] = {
        label = "Copper ingot",
        weight = 1000,
        stack = true,
        close = true,
    },

    ["stolen_weapon_case"] = {
        label = "Stolen weapon case",
        weight = 2000,
        stack = true,
        close = true,
        consume = 0,
        server = {
            export = 'kq_smash_n_grab2.LootItem',
        },
    },

    ["stolen_bag"] = {
        label = "Stolen bag",
        weight = 2000,
        stack = true,
        close = true,
        consume = 0,
        server = {
            export = 'kq_smash_n_grab2.LootItem',
        },
    },    

-- LS TRUCKING
['ls_package'] = {
    label = 'Delivery Package',
    image = 'ls_package.png',
    weight = 2500,
    stack = true,
    close = true,
    description = 'A package assigned to a Los Santos Freight Co. delivery route.'
},

['ls_package2'] = {
    label = 'Delivery Package',
    image = 'ls_package2.png',
    weight = 2500,
    stack = true,
    close = true,
    description = 'A boxed package assigned to a Los Santos Freight Co. delivery route.'
},

['ls_package3'] = {
    label = 'Delivery Package',
    image = 'ls_package3.png',
    weight = 2500,
    stack = true,
    close = true,
    description = 'A sealed package assigned to a Los Santos Freight Co. delivery route.'
},

['ls_package4'] = {
    label = 'Delivery Package',
    image = 'ls_package4.png',
    weight = 2500,
    stack = true,
    close = true,
    description = 'A heavy package assigned to a Los Santos Freight Co. delivery route.'
},

['ls_gift_package'] = {
    label = 'Gift Package',
    image = 'ls_gift_package.png',
    weight = 2500,
    stack = true,
    close = true,
    description = 'A special gift package for a Los Santos Freight Co. delivery route.'
},

['ls_crate'] = {
    label = 'Freight Crate',
    image = 'ls_crate.png',
    weight = 6000,
    stack = true,
    close = true,
    description = 'A heavy freight crate assigned to a box truck delivery route.'
},

['ls_ammo_crate'] = {
    label = 'Ammo Crate',
    image = 'ls_ammo_crate.png',
    weight = 7000,
    stack = true,
    close = true,
    description = 'A secured ammunition crate assigned to a restricted delivery route.'
},

['ls_secure_crate'] = {
    label = 'Secure Government Crate',
    image = 'ls_secure_crate.png',
    weight = 7000,
    stack = true,
    close = true,
    description = 'A secured government crate assigned to a Los Santos Freight Co. route.'
},

['ls_military_crate'] = {
    label = 'Merryweather Crate',
    image = 'ls_military_crate.png',
    weight = 8000,
    stack = true,
    close = true,
    description = 'A restricted military freight crate.'
},

['ls_military_crate2'] = {
    label = 'Military Crate',
    image = 'ls_military_crate2.png',
    weight = 8000,
    stack = true,
    close = true,
    description = 'A military freight crate assigned to a restricted route.'
},

['ls_delivery_manifest'] = {
    label = 'Delivery Manifest',
    image = 'ls_delivery_manifest.png',
    weight = 100,
    stack = false,
    close = true,
    description = 'A Los Santos Freight Co. package delivery manifest.'
},

['ls_trailer_manifest'] = {
    label = 'Trailer Manifest',
    image = 'ls_trailer_manifest.png',
    weight = 100,
    stack = false,
    close = true,
    description = 'A Los Santos Freight Co. trailer delivery manifest.'
},
    

-- OSP AMBULANCE ITEMS
['pager'] = {
    label = 'Pager',
    weight = 10,
    stack = true,
},

['tourniquet'] = {
    label = 'Tourniquet',
    weight = 10,
    stack = true,
},

['field_dressing'] = {
    label = 'Field Dressing',
    weight = 10,
    stack = true,
},

['elastic_bandage'] = {
    label = 'Elastic Bandage',
    weight = 50,
    stack = true,
    close = true,
    consume = 0,
    description = 'Wrap up your wounds to slowly heal 10 HP',
    client = {
        export = 'osp_ambulance.useElasticBandage',
    },
},

['quick_clot'] = {
    label = 'Quick Clot',
    weight = 10,
    stack = true,
},

['packing_bandage'] = {
    label = 'Packing Bandage',
    weight = 10,
    stack = true,
},

['sewing_kit'] = {
    label = 'Sewing Kit',
    weight = 10,
    stack = true,
},

['epinephrine'] = {
    label = 'Epinephrine',
    weight = 10,
    stack = true,
},

['morphine'] = {
    label = 'Morphine',
    weight = 10,
    stack = true,
},

['propofol'] = {
    label = 'Propofol',
    weight = 10,
    stack = true,
},

['saline250ml'] = {
    label = 'Saline 250ml',
    weight = 10,
    stack = true,
},

['saline500ml'] = {
    label = 'Saline 500ml',
    weight = 10,
    stack = true,
},

['revivekit'] = {
    label = 'Emergency Revive Kit',
    weight = 10,
    stack = true,
},

['stretcher'] = {
    label = 'Stretcher',
    weight = 1000,
    stack = true,
},

['wheelchair'] = {
    label = 'wheelchair',
    weight = 1000,
    stack = true,
},

['crutch'] = {
    label = 'Crutch',
    weight = 1000,
    stack = true,
},

['bodybag'] = {
    label = 'Bodybag',
    weight = 1000,
    stack = true,
},

['ecg'] = {
    label = 'ECG',
    weight = 200,
    stack = true,
},

['neckbrace'] = {
    label = 'Neck Brace',
    weight = 200,
    stack = true,
},

['neckcast'] = {
    label = 'Neck Cast',
    weight = 200,
    stack = true,
},

['legsplint'] = {
    label = 'Leg Splint',
    weight = 200,
    stack = true,
},

['legcast'] = {
    label = 'Leg Cast',
    weight = 200,
    stack = true,
},

['armsplint'] = {
    label = 'Arm Splint',
    weight = 200,
    stack = true,
},

['armcast'] = {
    label = 'Arm Cast',
    weight = 200,
    stack = true,
},

['castsaw'] = {
    label = 'Cast Saw',
    weight = 200,
    stack = true,
},

['bloodsample'] = {
    label = 'Blood Sample',
    weight = 200,
    stack = true,
},

['blood500ml_ominus'] = {
    label = 'Blood Pack 500ml O-',
    weight = 200,
    stack = true,
},

['blood500ml_oplus'] = {
    label = 'Blood Pack 500ml O+',
    weight = 200,
    stack = true,
},

['blood500ml_bminus'] = {
    label = 'Blood Pack 500ml B-',
    weight = 200,
    stack = true,
},

['blood500ml_bplus'] = {
    label = 'Blood Pack 500ml B+',
    weight = 200,
    stack = true,
},

['blood500ml_aminus'] = {
    label = 'Blood Pack 500ml A-',
    weight = 200,
    stack = true,
},

['blood500ml_aplus'] = {
    label = 'Blood Pack 500ml A+',
    weight = 200,
    stack = true,
},

['blood500ml_abminus'] = {
    label = 'Blood Pack 500ml AB-',
    weight = 200,
    stack = true,
},

['blood500ml_abplus'] = {
    label = 'Blood Pack 500ml AB+',
    weight = 200,
    stack = true,
},

['expiredblood'] = {
    label = 'Expired Blood',
    weight = 200,
    stack = true,
},

['prescription'] = {
    label = 'Prescription',
    weight = 10,
    stack = false,
    close = true,
    consume = 0,
    description = 'A medical prescription to redeem at the pharmacy',
},

['prescription_pad'] = {
    label = 'Prescription Pad',
    weight = 80,
    stack = false,
    close = true,
    consume = 0,
    description = 'Used by MHS to issue prescriptions to nearby patients',
},

['glucose'] = {
    label = 'Glucose Tablet',
    weight = 10,
    stack = true,
    close = true,
    consume = 0,
    description = 'Used by MHS to revive patients who collapsed from hunger or thirst',
},

['txa'] = {
    label = 'TXA',
    weight = 30,
    stack = true,
    close = true,
    consume = 0,
    description = 'Tranexamic acid 1g. Used by MHS to slow major bleeding',
},

['atropine'] = {
    label = 'Atropine',
    weight = 20,
    stack = true,
    close = true,
    consume = 0,
    description = 'Atropine 600mcg. Used by MHS to raise a slow heart rate',
},

['amiodarone'] = {
    label = 'Amiodarone',
    weight = 30,
    stack = true,
    close = true,
    consume = 0,
    description = 'Amiodarone 300mg. Used by MHS to treat shockable heart rhythms',
},

['painkillers'] = {
    label = 'Painkillers',
    weight = 20,
    stack = true,
    close = true,
    consume = 0,
    description = 'Over-the-counter pain relief',
    client = {
        export = 'osp_ambulance.usePainkillers',
    },
},

['cough_syrup'] = {
    label = 'Cough Syrup',
    weight = 10,
    stack = true,
    close = true,
    consume = 0,
    description = 'Used to treat coughs and respiratory infection',
    client = {
        export = 'osp_ambulance.usePrescriptionMedication',
    },
},

['paracetamol'] = {
    label = 'Paracetamol',
    weight = 100,
    stack = true,
},

['tramadol'] = {
    label = 'Tramadol',
    weight = 100,
    stack = true,
},

['vicodin'] = {
    label = 'Vicodin',
    weight = 100,
    stack = true,
},

['xanax'] = {
    label = 'Xanax',
    weight = 100,
    stack = true,
},

['melatonin'] = {
    label = 'Melatonin',
    weight = 100,
    stack = true,
},

['narcan'] = {
    label = 'Narcan',
    weight = 100,
    stack = true,
},

['medical_bag'] = {
    label = 'Medical Bag',
    weight = 2000,
    stack = false,
},
['bvm'] = {
    label = 'BVM',
    weight = 400,
    stack = false,
    close = true,
    consume = 0,
    description = 'Bag valve mask used to ventilate patients with low oxygen',
    client = {
        export = 'MDXBvm.useBvm',
    },
},

['backboard'] = {
    label = 'Backboard',
    weight = 3,
    stack = false,
    close = true,
    consume = 0,
    description = 'Spinal backboard. A patient on it can only be placed on a folded stretcher.',
    client = {
        export = 'MDXBackboard.useBackboard',
    },
},

    
-- CAR RENTAL 
['rental_paper'] = {
    label = 'Rental Paper',
    weight = 10,
    stack = false,
    close = true,
    description = 'A Rental Paper for your vehicle'
},

-- PLUTO AMBO JOB
	['plt_medkit'] = {
		label = 'Medkit',
		weight = 500,
		stack = true,
		close = true,
		consume = 0,
		client = { export = 'plt_ambulance_job.plt_use_medication' },
		description = 'Standard Med Kit for treatment.',
	},

	['plt_bandage'] = {
		label = 'Bandage',
		weight = 100,
		stack = true,
		close = true,
		consume = 0,
		client = { export = 'plt_ambulance_job.plt_use_medication' },
		description = 'A Bandage',
	},

	['plt_painkillers'] = {
		label = 'Painkillers',
		weight = 50,
		stack = true,
		close = true,
		consume = 0,
		client = { export = 'plt_ambulance_job.plt_use_medication' },
		description = 'Painkillers',
	},

	['plt_painkillers_adv'] = {
		label = 'Advanced Painkillers',
		weight = 50,
		stack = true,
		close = true,
		consume = 0,
		client = { export = 'plt_ambulance_job.plt_use_medication' },
		description = 'Opioids can be addictive.',
	},

	['plt_antibiotics'] = {
		label = 'Antibiotics',
		weight = 50,
		stack = true,
		close = true,
		consume = 0,
		client = { export = 'plt_ambulance_job.plt_use_medication' },
		description = 'Use as directed.',
	},

	['plt_surgical_kit'] = {
		label = 'Surgical Kit',
		weight = 1000,
		stack = true,
		close = true,
		description = 'Surgical Tools',
	},

	['plt_stretcher'] = {
		label = 'Stretcher',
		weight = 5000,
		stack = false,
		close = true,
		description = 'Used to transport patients safely.',
	},

	['plt_oxygen_mask'] = {
		label = 'Oxygen Mask',
		weight = 300,
		stack = true,
		close = true,
		description = 'Helps patients breathe',
	},

	['plt_surgical_scissors'] = {
		label = 'Surgical Scissors',
		weight = 200,
		stack = true,
		close = true,
		description = 'Careful, They\'re sharp!',
	},

	['plt_radio'] = {
		label = 'Radio',
		weight = 200,
		stack = false,
		close = true,
		description = 'Radio for EMS',
	},

	['plt_medical_bag'] = {
		label = 'Medical Bag',
		weight = 2000,
		stack = false,
		close = true,
		consume = 0,
		client = { export = 'plt_ambulance_job.plt_medical_bag' },
		description = 'A Medical Bag for Paramedics',
	},

	['plt_bp_monitor'] = {
		label = 'BP Monitor',
		weight = 500,
		stack = true,
		close = true,
		description = 'Takes an accurate Blood Pressure Reading',
	},

	['plt_flashlight'] = {
		label = 'Flashlight',
		weight = 500,
		stack = false,
		close = true,
		description = 'DAMN! That\'s Bright',
	},

	['plt_fireextinguisher'] = {
		label = 'Fire Extinguisher',
		weight = 2000,
		stack = false,
		close = true,
		description = 'Used to put out small fires.',
	},

	['plt_prescription'] = {
		label = 'Medical Prescription',
		weight = 50,
		stack = true,
		close = true,
		description = 'Prescription - MHS Use ONLY',
	},

	['iak_wheelchair'] = {
		label = 'Wheelchair',
		weight = 5000,
		stack = false,
		close = true,
		consume = 0,
		client = { export = 'plt_ambulance_job.plt_use_medication' },
		description = 'It\'s Wheely-Fun!',
	},

	['plt_walking_stick'] = {
		label = 'Walking Stick',
		weight = 800,
		stack = false,
		close = true,
		consume = 0,
		client = { export = 'plt_ambulance_job.plt_use_medication' },
		description = 'Mobility Aid',
	},

	['plt_cane'] = {
		label = 'Cane',
		weight = 800,
		stack = false,
		close = true,
		consume = 0,
		client = { export = 'plt_ambulance_job.plt_use_medication' },
		description = 'A Simple Cane',
	},

	['plt_crutches'] = {
		label = 'Crutches',
		weight = 1200,
		stack = false,
		close = true,
		consume = 0,
		client = { export = 'plt_ambulance_job.plt_use_medication' },
		description = 'Crutches',
	},

	['plt_ems_certificate'] = {
		label = 'EMS Certificate',
		weight = 50,
		stack = false,
		close = true,
		description = 'Official MHD medical certificate signed by staff.',
        client = {
            image = 'prescription.png',
        }
	},

	['as_xray_clipboard_01'] = {
		label = 'X-Ray Clipboard #01',
		weight = 200,
		stack = false,
		close = true,
		consume = 0,
		client = { export = 'plt_ambulance_job.plt_use_xray_clipboard' },
		description = 'View X-Ray Images',
	},

	['as_xray_clipboard_02'] = {
		label = 'X-Ray Clipboard #02',
		weight = 200,
		stack = false,
		close = true,
		consume = 0,
		client = { export = 'plt_ambulance_job.plt_use_xray_clipboard' },
		description = 'View X-Ray Images',
	},

	['as_xray_clipboard_03'] = {
		label = 'X-Ray Clipboard #03',
		weight = 200,
		stack = false,
		close = true,
		consume = 0,
		client = { export = 'plt_ambulance_job.plt_use_xray_clipboard' },
		description = 'View X-Ray Images',
	},

	['as_xray_clipboard_04'] = {
		label = 'X-Ray Clipboard #04',
		weight = 200,
		stack = false,
		close = true,
		consume = 0,
		client = { export = 'plt_ambulance_job.plt_use_xray_clipboard' },
		description = 'View X-Ray Images',
	},

   -- POLICE JOB
   ['radar_camera'] = {
    label = 'Radar Camera',
    weight = 500,
    stack = true,
    close = true,
    usable = true,
    description = 'Portable speed radar for traffic enforcement.',
    client = {
        image = 'radar_camera.png',
    }
},
    ['breathalyzer'] = {
    label = 'Breathalyzer',
    weight = 500,
    stack = true,
    close = true,
    usable = true,
    description = 'Standard issue department breathalyzer.',
    client = {
        image = 'breathalyzer.png',
    }
},
    ['megaphone'] = {
    label = 'Megaphone',
    weight = 500,
    stack = true,
    close = true,
    usable = true,
    description = 'Handheld megaphone for public address.',
    client = {
        image = 'megaphone.png',
    }
},
    ['evidence_bag'] = {
    label = 'Evidence Bag',
    weight = 100,
    stack = true,
    close = true,
    usable = true,
    description = 'Sealable bag for collecting forensic evidence.',
    client = {
        image = 'evidence_bag.png',
    }
},
['filled_evidence_bag'] = {
    label = 'Collected Evidence',
    weight = 200,
    stack = false,
    close = true,
    usable = true,
    description = 'A bag containing forensic evidence for analysis.',
    client = {
        image = 'filled_evidence_bag.png',
    }
},
['forensic_report'] = {
    label = 'Forensic Lab Report',
    weight = 50,
    stack = false,
    close = true,
    usable = true,
    description = 'A certified forensic report from the ballistics lab.',
    client = {
        image = 'forensic_report.png',
    }
},
['gps_tracker'] = {
    label = 'GPS Tracker',
    weight = 500,
    stack = false,
    close = true,
    usable = true,
    description = 'A hidden GPS tracking device.',
    client = {
        image = 'gps_tracker.png',
    }
},    

-- DEVHUB CRIME SCENE CLEANUP
['devhub_bodybag'] = {
    label = 'Body Bag',
    weight = 300,
    stack = true,
    close = true,
    description = "Bag used for transporting bodies"
},

['devhub_binbag'] = {
    label = 'Bin Bag',
    weight = 100,
    stack = true,
    close = true,
    description = "Plastic garbage bag"
},

['devhub_cleaningkit'] = {
    label = 'Cleaning Kit',
    weight = 150,
    stack = true,
    close = true,
    description = "Kit for cleaning traces"
},

['devhub_antiquevase'] = {
    label = 'Antique Vase',
    weight = 250,
    stack = true,
    close = true,
    description = "Valuable antique vase"
},

-- DEVHUB CAR THIEF
['devhub_car_checker'] = {
    label = 'Car Checker',
    weight = 120,
    stack = true,
    close = true,
    description = "Device used to scan vehicle information"
},

['devhub_key_cloner'] = {
    label = 'Key Cloner',
    weight = 180,
    stack = true,
    close = true,
    description = "Device used to clone vehicle keys"
},


-- DEVHUB PETTY CRIMES
-- ── Postal box theft ──
['devhub_pc_stolen_letter'] = {
    label = 'Stolen Letter',
    weight = 20,
    stack = true,
    close = true,
    description = "A sealed envelope lifted from a postal box."
},
['devhub_pc_mail_parcel'] = {
    label = 'Mail Parcel',
    weight = 800,
    stack = true,
    close = true,
    description = "A small parcel snatched before it reached its owner."
},
['devhub_pc_sheet_of_stamps'] = {
    label = 'Sheet of Stamps',
    weight = 10,
    stack = true,
    close = true,
    description = "A sheet of collectible postage stamps. Worth something to the right buyer."
},

-- ── Phone booth theft ──
['devhub_pc_phone_coin_box'] = {
    label = 'Payphone Coin Box',
    weight = 1200,
    stack = true,
    close = true,
    description = "The coin tray pried out of a payphone, still rattling with change."
},

-- ── Parking meter theft ──
['devhub_pc_meter_coin_vault'] = {
    label = 'Meter Coin Vault',
    weight = 1500,
    stack = true,
    close = true,
    description = "The locked coin canister from a parking meter, packed with change."
},
['devhub_pc_parking_tokens'] = {
    label = 'Parking Tokens',
    weight = 80,
    stack = true,
    close = true,
    description = "A mix of coins and parking tokens."
},

-- ── Car radio theft ──
['devhub_pc_car_radio'] = {
    label = 'Car Radio',
    weight = 1500,
    stack = true,
    close = true,
    description = "A head unit ripped straight out of a dashboard."
},

-- ── Smash & grab ──
['devhub_pc_stolen_laptop'] = {
    label = 'Stolen Laptop',
    weight = 2200,
    stack = true,
    close = true,
    description = "A laptop grabbed off a car seat."
},
['devhub_pc_handbag'] = {
    label = 'Handbag',
    weight = 700,
    stack = true,
    close = true,
    description = "A designer handbag - no telling what's inside."
},
['devhub_pc_duffel_bag'] = {
    label = 'Duffel Bag',
    weight = 2500,
    stack = true,
    close = true,
    description = "A heavy duffel bag snatched from the back seat."
},
['devhub_pc_designer_sunglasses'] = {
    label = 'Designer Sunglasses',
    weight = 90,
    stack = true,
    close = true,
    description = "A pair of pricey shades. Easy to flip."
},
['devhub_pc_satnav_unit'] = {
    label = 'Sat-Nav Unit',
    weight = 400,
    stack = true,
    close = true,
    description = "A portable GPS yanked off the windshield."
},

-- ── NPC pickpocket ──
['devhub_pc_worn_wallet'] = {
    label = 'Worn Wallet',
    weight = 120,
    stack = true,
    close = true,
    description = "A worn-out wallet with a few notes left in it."
},
['devhub_pc_pocket_change'] = {
    label = 'Pocket Change',
    weight = 50,
    stack = true,
    close = true,
    description = "A small handful of coins."
},
['devhub_pc_cigarette_pack'] = {
    label = 'Pack of Cigarettes',
    weight = 30,
    stack = true,
    close = true,
    description = "A half-empty pack of smokes."
},
['devhub_pc_chewing_gum'] = {
    label = 'Chewing Gum',
    weight = 10,
    stack = true,
    close = true,
    description = "A strip of chewing gum. Hardly worth the effort."
},
['devhub_pc_spare_keys'] = {
    label = 'Spare Keys',
    weight = 40,
    stack = true,
    close = true,
    description = "Someone's keys. Useless to you - a fence might still bite."
},

-- ── NPC mugging ──
['devhub_pc_fat_wallet'] = {
    label = 'Fat Wallet',
    weight = 150,
    stack = true,
    close = true,
    description = "A wallet stuffed with cash and cards."
},
['devhub_pc_gold_chain'] = {
    label = 'Gold Chain',
    weight = 200,
    stack = true,
    close = true,
    description = "A heavy gold chain. A fence will love this."
},
['devhub_pc_luxury_watch'] = {
    label = 'Luxury Watch',
    weight = 180,
    stack = true,
    close = true,
    description = "A high-end wristwatch worth a small fortune."
},
['devhub_pc_smartphone'] = {
    label = 'Smartphone',
    weight = 190,
    stack = true,
    close = true,
    description = "A late-model smartphone, still unlocked."
},
['devhub_pc_diamond_ring'] = {
    label = 'Diamond Ring',
    weight = 60,
    stack = true,
    close = true,
    description = "A sparkling ring pulled off someone's finger."
},

-- ── Porch theft ──
['devhub_pc_porch_package'] = {
    label = 'Delivery Package',
    weight = 1500,
    stack = true,
    close = true,
    description = "A delivery box swiped off a porch. Could be anything inside."
},
['devhub_pc_cardboard_parcel'] = {
    label = 'Cardboard Parcel',
    weight = 1000,
    stack = true,
    close = true,
    description = "A taped-up cardboard parcel left at the door."
},

-- ── Tools ──
['devhub_pc_car_radio_tools'] = {
    label = 'Car Radio Tools',
    weight = 500,
    stack = true,
    close = true,
    description = "A set of tools for disabling car radios."
},

-- ADVANCED STORE ROBBERY
['thermite'] = {
    label = 'Thermite',
    weight = 1000,
    stack = true,
    close = true,
    description = 'An incendiary compound.'
},
['scratch_ticket'] = {
    label = 'Scratch Ticket',
    weight = 10,
    stack = true,
    close = true
},
['drill'] = {
    label = 'Drill',
    weight = 3500,
    stack = false,
    close = true,
    description = 'A heavy-duty drill.'
},    
['beer'] = {
    label = 'Beer',
    weight = 500,
    stack = true,
    close = true
},

-- FISHING
-- ── Bait ───────────────────────────────────────────────
['fishing_bait'] = { label = 'Fishing Bait', stack = true, weight = 30 },

-- ── Rods (4 tiers, model swaps on the player as the tier rises) ──
['fishing_rod_basic']  = { label = 'Basic Rod',     stack = false, weight = 250 },
['fishing_rod_pro']    = { label = 'Pro Rod',       stack = false, weight = 280 },
['fishing_rod_carbon'] = { label = 'Carbon Rod',    stack = false, weight = 300 },
['fishing_rod_master'] = { label = 'Master Rod',    stack = false, weight = 320 },

-- ── Fish ───────────────────────────────────────────────
['fish_sardine']    = { label = 'Sardine',      stack = true, weight =  150 },
['fish_anchovy']    = { label = 'Anchovy',      stack = true, weight =  120 },
['fish_mackerel']   = { label = 'Mackerel',     stack = true, weight =  400 },
['fish_herring']    = { label = 'Herring',      stack = true, weight =  350 },
['fish_bass']       = { label = 'Sea Bass',     stack = true, weight = 1400 },
['fish_trout']      = { label = 'Trout',        stack = true, weight = 1200 },
['fish_salmon']     = { label = 'Salmon',       stack = true, weight = 2200 },
['fish_tuna']       = { label = 'Bluefin Tuna', stack = true, weight = 6500 },
['fish_grouper']    = { label = 'Grouper',      stack = true, weight = 5500 },
['fish_swordfish']  = { label = 'Swordfish',    stack = true, weight = 9000 },
['fish_marlin']     = { label = 'Blue Marlin',  stack = true, weight =11000 },
['fish_mahi']       = { label = 'Mahi-Mahi',    stack = true, weight = 7500 },
['fish_shark']      = { label = 'Tiger Shark',  stack = true, weight =25000 },
['fish_giantsquid'] = { label = 'Giant Squid',  stack = true, weight =18000 },
['fish_leviathan']  = { label = 'Leviathan',    stack = true, weight =75000 },
['fish_kraken']     = { label = 'Young Kraken', stack = true, weight =95000 },

-- ── Junk ───────────────────────────────────────────────
['old_shoe']        = { label = 'Old Shoe',         stack = true, weight =  200 },
['tin_can']         = { label = 'Rusty Tin Can',    stack = true, weight =  150 },
['plastic_bottle']  = { label = 'Plastic Bottle',   stack = true, weight =   80 },
['seaweed']         = { label = 'Tangled Seaweed',  stack = true, weight =  100 },
['money_briefcase'] = { label = 'Sunken Briefcase', stack = false, weight = 3500 },
['rolex_watch']     = { label = 'Antique Watch',    stack = true, weight =  100 },


-- DEVHUB MINING
['dh_drill'] = {
    label = 'Drill',
    weight = 0,
    stack = true,
    close = true,
    description = ""
},


-- DEVHUB HOUSEROBBERY
    ['dh_hr_tv'] = {
        label = 'TV',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_table'] = {
        label = 'Table',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_plant'] = {
        label = 'Plant',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_soap'] = {
        label = 'Soap',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_soap_2'] = {
        label = 'Soap 2',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_painting'] = {
        label = 'Painting',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_plant_2'] = {
        label = 'Plant 2',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_passport'] = {
        label = 'Passport',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_champagne'] = {
        label = 'Champagne',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_skull'] = {
        label = 'Skull',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_casino_car'] = {
        label = 'Casino Car',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_dress'] = {
        label = 'Dress',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_teddy_bear'] = {
        label = 'Teddy Bear',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_bedside_clock'] = {
        label = 'Bedside Clock',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_headphones'] = {
        label = 'Headphones',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_iron'] = {
        label = 'Iron',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_doll'] = {
        label = 'Doll',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_tiger'] = {
        label = 'Tiger',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_gold_cd'] = {
        label = 'Gold CD',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_hairdryer'] = {
        label = 'Hairdryer',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_coffee'] = {
        label = 'Coffee',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_mixer'] = {
        label = 'Mixer',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_fan'] = {
        label = 'Fan',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_pestle'] = {
        label = 'Pestle',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_chopboard'] = {
        label = 'Chopboard',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_scales'] = {
        label = 'Scales',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_knife'] = {
        label = 'Knife',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_tiger_2'] = {
        label = 'Tiger 2',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_shoe_box'] = {
        label = 'Shoe Box',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_laptop'] = {
        label = 'Laptop',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_hard_disc'] = {
        label = 'Hard Disc',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_luggage'] = {
        label = 'Luggage',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_doll_2'] = {
        label = 'Doll 2',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_drone'] = {
        label = 'Drone',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_shovel'] = {
        label = 'Shovel',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_desk_lamp'] = {
        label = 'Desk Lamp',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_tablet'] = {
        label = 'Tablet',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_statue'] = {
        label = 'Statue',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_shirt'] = {
        label = 'Shirt',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_umbrella'] = {
        label = 'Umbrella',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_bong'] = {
        label = 'Bong',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_clock'] = {
        label = 'Clock',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_statue_2'] = {
        label = 'Statue 2',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_perfume'] = {
        label = 'Perfume',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_shave_box'] = {
        label = 'Shave Box',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_bed_dog'] = {
        label = 'Bed Dog',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_statue_3'] = {
        label = 'Statue 3',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_statue_4'] = {
        label = 'Statue 4',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_radio'] = {
        label = 'Radio',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_pc'] = {
        label = 'PC',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_monitor'] = {
        label = 'Monitor',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_keyboard'] = {
        label = 'Keyboard',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_mouse'] = {
        label = 'Mouse',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_trophy'] = {
        label = 'Trophy',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_bike'] = {
        label = 'Bike',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_guitar'] = {
        label = 'Guitar',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_remote'] = {
        label = 'Remote',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_mug'] = {
        label = 'Mug',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_golf'] = {
        label = 'Golf',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_bottle'] = {
        label = 'Bottle',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_statue_5'] = {
        label = 'Statue 5',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_rope'] = {
        label = 'Rope',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_speaker'] = {
        label = 'Speaker',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_sarcophagus'] = {
        label = 'Sarcophagus',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_pot'] = {
        label = 'Pot',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_toaster'] = {
        label = 'Toaster',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_bike_2'] = {
        label = 'Bike 2',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_basket'] = {
        label = 'Basket',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_plunger'] = {
        label = 'Plunger',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_scales_2'] = {
        label = 'Scales 2',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_teapot'] = {
        label = 'Teapot',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_toilet_bag'] = {
        label = 'Toilet Bag',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_necklace'] = {
        label = 'Necklace',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_luggage_2'] = {
        label = 'Luggage 2',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_wheel'] = {
        label = 'Wheel',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_brush_pot'] = {
        label = 'Brush Pot',
        weight = 0,
        stack = true,
        close = true,
    },
    ['dh_hr_tool_box'] = {
        label = 'Tool Box',
        weight = 0,
        stack = true,
        close = true,
    },

 -- APEX GANGS    
 ['spraycan'] = {
    label = 'Spray Can', weight = 400, stack = true, close = true,
    description = 'Tag walls with your gang colours.',
    client = { export = 'apex_gangs.useSprayItem' },
},
['spray_remover'] = {
    label = 'Spray Remover', weight = 500, stack = true, close = true,
    description = 'Scrub rival tags off the wall.',
},
['gang_supplies'] = { label = 'Gang Supplies', weight = 1000, stack = true, close = false },
['weapon_parts']  = { label = 'Weapon Parts',  weight = 800,  stack = true, close = false },

 -- MONEY WASH
 ['cleaning_kit'] = {
    label = 'Cleaning Kit',
    weight = 200,
    stack = true,
    close = true,
    description = 'Industrial detergent and solvents for a laundromat machine.',
},

-- POLARS REALISTIC GANG SHIT
["lgbtqandbandana"] = {
    label = "Lgbtq Bandana",
    weight = 1,
    stack = true,
    close = true,
},
["greygandbandana"] = {
    label = "Grey Bandana",
    weight = 1,
    stack = true,
    close = true,
},
["blackgandbandana"] = {
    label = "Black Bandana",
    weight = 1,
    stack = true,
    close = true,
},
["bluegandbandana"] = {
    label = "Blue Bandana",
    weight = 1,
    stack = true,
    close = true,
},
["browngandbandana"] = {
    label = "Brown Bandana",
    weight = 1,
    stack = true,
    close = true,
},
["greengandbandana"] = {
    label = "Green Bandana",
    weight = 1,
    stack = true,
    close = true,
},
["lightbluegandbandana"] = {
    label = "Light Blue Bandana",
    weight = 1,
    stack = true,
    close = true,
},
["olivegandbandana"] = {
    label = "Olive Bandana",
    weight = 1,
    stack = true,
    close = true,
},
["orangegandbandana"] = {
    label = "Orange Bandana",
    weight = 1,
    stack = true,
    close = true,
},
["pinkgandbandana"] = {
    label = "Pink Bandana",
    weight = 1,
    stack = true,
    close = true,
},
["purplegandbandana"] = {
    label = "Purple Bandana",
    weight = 1,
    stack = true,
    close = true,
},
["redgandbandana"] = {
    label = "Red Bandana",
    weight = 1,
    stack = true,
    close = true,
},
["whitegandbandana"] = {
    label = "White Bandana",
    weight = 1,
    stack = true,
    close = true,
},
["yellowgandbandana"] = {
    label = "Yellow Bandana",
    weight = 1,
    stack = true,
    close = true,
},
["batnails"] = {
    label = "Nails",
    weight = 1,
    stack = true,
    close = true,
},
["pobeerbottle"] = {
    label = "Beer Bottle",
    weight = 1,
    stack = true,
    close = true,
},
["popetrolbottle"] = {
    label = "Petrol Bottle",
    weight = 1,
    stack = true,
    close = true,
},

-- CHOP SHOP 
['ls_impact_drill'] = {
    label = 'Impact Drill',
    weight = 250,
},

['ls_car_jack'] = {
    label = 'Car Jack',
    weight = 300,
},

['ls_salvaged_wheel'] = {
    label = 'Salvaged Wheel',
    weight = 120,
},

['ls_chop_contract'] = {
    label = 'Chop Contract',
    weight = 50,
},

['ls_salvaged_battery'] = {
    label = 'Salvaged Battery',
    weight = 200,
},

['ls_salvaged_radiator'] = {
    label = 'Salvaged Radiator',
    weight = 180,
},

['ls_salvaged_alternator'] = {
    label = 'Salvaged Alternator',
    weight = 150,
},

['ls_salvaged_ecu'] = {
    label = 'Salvaged ECU',
    weight = 50,
},

['ls_salvaged_turbo'] = {
    label = 'Salvaged Turbocharger',
    weight = 220,
},

['ls_salvaged_door'] = {
    label = 'Salvaged Door',
    weight = 180,
},
-- PLUTO ILLEGAL
-- ─── Tablet / VPN ─────────────────────────────────────────────────────────────
['darknet_tablet'] = {
    label = 'Darknet Tablet',
    weight = 1200,
    stack = false,
    close = true,
    consume = 0,
    description = 'Encrypted tablet with access to the darknet OS',
    client = {
        export = 'plt-illegal-jobs.useTablet',
    },
},

['darknet_vpn'] = {
    label = 'Darknet VPN',
    weight = 200,
    stack = false,
    close = false,
    consume = 0,
    description = 'USB dongle required to connect the Shadowline VPN relay',
},

-- ─── Fraud job ────────────────────────────────────────────────────────────────
['atm_hack_device'] = {
    label = 'ATM Hack Device',
    weight = 500,
    stack = false,
    close = true,
    consume = 0,
    description = 'A skimmer for capturing ATM card data',
    client = {
        export = 'plt-illegal-jobs.useAtmHackDevice',
    },
},

['blank_card'] = {
    label = 'Blank Card',
    weight = 10,
    stack = true,
    close = false,
    consume = 0,
    description = 'A blank magnetic card for cloning',
},

['fake_credit_card'] = {
    label = 'Fake Credit Card',
    weight = 10,
    stack = true,
    close = false,
    consume = 1,
    description = 'A cloned credit card',
},

-- ─── Car theft / Gun smuggling / Cargo jobs ───────────────────────────────────
['lockpick'] = {
    label = 'Lockpick',
    weight = 100,
    stack = true,
    close = false,
    consume = 0,
    description = 'Used to lockpick vehicles and cargo locks',
},

['digiscanner'] = {
    label = 'Digi Scanner',
    weight = 250,
    stack = false,
    close = true,
    consume = 0,
    description = 'Tracks vehicle key fob signals (optional / legacy)',
},

-- ─── Illegal delivery products ────────────────────────────────────────────────
['meth'] = {
    label = 'Meth Brick',
    weight = 500,
    stack = true,
    close = true,
    consume = 0,
    description = 'Sealed brick of methamphetamine',
},

['oxy'] = {
    label = 'Oxy Pills',
    weight = 50,
    stack = true,
    close = true,
    consume = 0,
    description = 'Bottle of prescription pills',
},

['weed'] = {
    label = 'Weed Bags',
    weight = 100,
    stack = true,
    close = true,
    consume = 0,
    description = 'Vacuum-sealed bags of cannabis',
},

['coke'] = {
    label = 'Cocaine Package',
    weight = 200,
    stack = true,
    close = true,
    consume = 0,
    description = 'Sealed cocaine package for delivery runs',
},

-- ─── Corner deal products ─────────────────────────────────────────────────────
['packed_meth'] = {
    label = 'Packed Meth',
    weight = 100,
    stack = true,
    close = true,
    consume = 0,
    description = 'Street-ready meth bags',
},

['packed_weed'] = {
    label = 'Packed Weed',
    weight = 50,
    stack = true,
    close = true,
    consume = 0,
    description = 'Street-ready weed bags',
},

['packed_coke'] = {
    label = 'Packed Coke',
    weight = 100,
    stack = true,
    close = true,
    consume = 0,
    description = 'Street-ready coke bags',
},

-- ─── Diving job ───────────────────────────────────────────────────────────────
['anchor'] = {
    label = 'Boat Anchor',
    weight = 1500,
    stack = false,
    close = true,
    consume = 0,
    description = 'Anchor a boat in place while diving',
    client = {
        export = 'plt-illegal-jobs.useAnchor',
    },
},

['scrapmetal'] = {
    label = 'Scrap Metal',
    weight = 300,
    stack = true,
    close = false,
    consume = 0,
    description = 'Salvaged metal from underwater wrecks',
},

-- ─── Bootlegging / Moonshine ──────────────────────────────────────────────────
['moonshine_pack'] = {
    label = 'Moonshine Pack',
    weight = 2000,
    stack = false,
    close = true,
    consume = 0,
    description = 'A packed case of moonshine bottles',
    client = {
        export = 'plt-illegal-jobs.useMoonshinePack',
    },
},

['moonshine_still'] = {
    label = 'Moonshine Still',
    weight = 5000,
    stack = false,
    close = true,
    consume = 0,
    description = 'Portable still for distilling moonshine',
    client = {
        export = 'plt-illegal-jobs.useMoonshineStill',
    },
},

['old_corn'] = {
    label = 'Old Corn',
    weight = 200,
    stack = true,
    close = false,
    consume = 0,
    description = 'Fermentation ingredient',
},

['old_fruit'] = {
    label = 'Old Fruit',
    weight = 200,
    stack = true,
    close = false,
    consume = 0,
    description = 'Fermentation ingredient',
},

['tap_water'] = {
    label = 'Tap Water',
    weight = 300,
    stack = true,
    close = false,
    consume = 0,
    description = 'Distillation ingredient',
},

['crushed_ingredients'] = {
    label = 'Crushed Ingredients',
    weight = 400,
    stack = true,
    close = false,
    consume = 0,
    description = 'Crushed and ready for blending',
},

['blended_ingredients'] = {
    label = 'Blended Ingredients',
    weight = 400,
    stack = true,
    close = false,
    consume = 0,
    description = 'Ready for distillation',
},

['moonshine'] = {
    label = 'Moonshine',
    weight = 500,
    stack = true,
    close = false,
    consume = 0,
    description = 'Illegally distilled alcohol',
},

-- ─── Dam sabotage / Market tools ──────────────────────────────────────────────
['drill'] = {
    label = 'Drill',
    weight = 2500,
    stack = false,
    close = true,
    consume = 0,
    description = 'Heavy drill (Black Market / ATM kit)',
},

['thermite'] = {
    label = 'Thermite',
    weight = 500,
    stack = true,
    close = true,
    consume = 0,
    description = 'High-temperature charge for structural sabotage',
},

['c4'] = {
    label = 'C4',
    weight = 750,
    stack = true,
    close = true,
    consume = 0,
    description = 'Plastic explosive brick — plant on structural weak points',
},

['grinder'] = {
    label = 'Angle Grinder',
    weight = 2000,
    stack = false,
    close = true,
    consume = 0,
    description = 'Cuts freight container locks during train heists',
},

['gold_ingot'] = {
    label = 'Gold Ingot',
    weight = 200,
    stack = true,
    close = false,
    consume = 0,
    description = 'Stolen freight gold — fence it to a buyer',
},

-- ─── Counterfeit money ────────────────────────────────────────────────────────
['money_sheet'] = {
    label = 'Money Sheet',
    weight = 50,
    stack = true,
    close = false,
    consume = 0,
    description = 'Blank paper stock for counterfeit presses',
},

['uncutted_money'] = {
    label = 'Uncutted Money',
    weight = 50,
    stack = true,
    close = false,
    consume = 0,
    description = 'Printed sheets awaiting cutting',
},

['cutted_money'] = {
    label = 'Cutted Money',
    weight = 50,
    stack = true,
    close = false,
    consume = 0,
    description = 'Cut bills ready to pack',
},

-- ─── Document forgery ─────────────────────────────────────────────────────────
['paper'] = {
    label = 'Blank Paper',
    weight = 50,
    stack = true,
    close = false,
    consume = 0,
    description = 'Blank stock for forged documents',
},

['id_card'] = {
    label = 'ID Card',
    weight = 10,
    stack = true,
    close = false,
    consume = 0,
    description = 'Forged identification document',
},

-- ─── Currency / Reward items ──────────────────────────────────────────────────
['black_money'] = {
    label = 'Black Money',
    weight = 0,
    stack = true,
    close = false,
    consume = 0,
    description = 'Dirty money from illegal activities',
},

-- Skip if your framework already defines cash as money/account
['cash'] = {
    label = 'Cash',
    weight = 0,
    stack = true,
    close = false,
    consume = 0,
    description = 'Clean cash (laundry output / clean payouts)',
},

-- ─── Black Market extras (skip if already defined on your server) ─────────────
['fake_id'] = {
    label = 'Fake ID',
    weight = 10,
    stack = true,
    close = false,
    consume = 0,
    description = 'Forged personal ID',
},

['blank_passport'] = {
    label = 'Blank Passport',
    weight = 50,
    stack = true,
    close = false,
    consume = 0,
    description = 'Blank passport booklet',
},

['gloves'] = {
    label = 'Ghost Gloves',
    weight = 50,
    stack = true,
    close = false,
    consume = 0,
    description = 'Gloves that leave no prints',
},

['armor'] = {
    label = 'Armor Vest',
    weight = 3000,
    stack = false,
    close = true,
    consume = 0,
    description = 'Ballistic vest',
},

['radio'] = {
    label = 'Septra Radio',
    weight = 400,
    stack = false,
    close = true,
    description = 'TETRA terminal. Emergency services only.',
    client = {
        export = 'vinewood_radio.useRadio',
    },
},

['walkie'] = {
    label = 'Handheld Radio',
    weight = 300,
    stack = false,
    close = true,
    description = 'Cheap handheld radio. Loud unless you have an earpiece.',
    client = {
        export = 'vinewood_radio.useWalkie',
    },
},

['earpiece'] = {
    label = 'Radio Earpiece',
    weight = 50,
    stack = true,
    close = true,
    description = 'Keeps your handheld radio quiet.',
},


-- ─── Money laundering lab equipment ───────────────────────────────────────────
['washer_basic'] = {
    label = 'Basic Washer',
    weight = 5000,
    stack = false,
    close = true,
    description = 'Placeable money washing unit',
    client = { export = 'plt-illegal-jobs.usePlaceable' },
},
['washer_industrial'] = {
    label = 'Industrial Washer',
    weight = 7500,
    stack = false,
    close = true,
    description = 'Mid-tier washing unit',
    client = { export = 'plt-illegal-jobs.usePlaceable' },
},
['washer_heavy'] = {
    label = 'Heavy Washer',
    weight = 10000,
    stack = false,
    close = true,
    description = 'Heavy-duty washing unit',
    client = { export = 'plt-illegal-jobs.usePlaceable' },
},
['generator_small'] = {
    label = 'Small Generator',
    weight = 8000,
    stack = false,
    close = true,
    description = 'Powers lab equipment',
    client = { export = 'plt-illegal-jobs.usePlaceable' },
},
['generator_large'] = {
    label = 'Large Generator',
    weight = 12000,
    stack = false,
    close = true,
    description = 'Industrial generator',
    client = { export = 'plt-illegal-jobs.usePlaceable' },
},
['cooling_fan'] = {
    label = 'Cooling Fan',
    weight = 3000,
    stack = false,
    close = true,
    description = 'Cools nearby washers',
    client = { export = 'plt-illegal-jobs.usePlaceable' },
},
['cash_press'] = {
    label = 'Money Printing Press',
    weight = 6000,
    stack = false,
    close = true,
    description = 'Placeable money printing press / clean cash vault',
    client = { export = 'plt-illegal-jobs.usePlaceable' },
},
['launder_chem_basic'] = {
    label = 'Basic Solvent',
    weight = 200,
    stack = true,
    close = true,
    description = '80% wash efficiency',
},
['launder_chem_premium'] = {
    label = 'Premium Solvent',
    weight = 200,
    stack = true,
    close = true,
    description = '95% wash efficiency',
},
['fuel_can'] = {
    label = 'Fuel Can',
    weight = 1000,
    stack = true,
    close = true,
    description = 'Refuels generators',
},
['repair_kit'] = {
    label = 'Repair Kit',
    weight = 500,
    stack = true,
    close = true,
    description = 'Repairs lab equipment',
},

-- Apex Restaurant
-- ─── RAW INGREDIENTS ───
    ['fish'] = { label = 'Raw Fish', weight = 800, stack = true, close = false, description = '180 kcal', client = { image = 'fish.png' } },
    ['meat'] = { label = 'Raw Meat', weight = 800, stack = true, close = false, description = '250 kcal', client = { image = 'meat.png' } },

    -- ─── VEGETABLES ───
    ['bread_bun'] = { label = 'Burger Bun', weight = 120, stack = true, close = false, description = '220 kcal', client = { image = 'bread_bun.png' } },
    ['carrot'] = { label = 'Carrot', weight = 150, stack = true, close = false, description = '40 kcal', client = { image = 'carrot.png' } },
    ['corn'] = { label = 'Corn', weight = 150, stack = true, close = false, description = '90 kcal', client = { image = 'corn.png' } },
    ['cucumber'] = { label = 'Cucumber', weight = 150, stack = true, close = false, description = '15 kcal', client = { image = 'cucumber.png' } },
    ['lettuce'] = { label = 'Lettuce', weight = 150, stack = true, close = false, description = '15 kcal', client = { image = 'lettuce.png' } },
    ['onion'] = { label = 'Onion', weight = 150, stack = true, close = false, description = '40 kcal', client = { image = 'onion.png' } },
    ['potato'] = { label = 'Potato', weight = 150, stack = true, close = false, description = '80 kcal', client = { image = 'potato.png' } },
    ['soya'] = { label = 'Soya', weight = 150, stack = true, close = false, description = '170 kcal', client = { image = 'soya.png' } },
    ['tomato'] = { label = 'Tomato', weight = 150, stack = true, close = false, description = '20 kcal', client = { image = 'tomato.png' } },
    ['wheat'] = { label = 'Wheat', weight = 150, stack = true, close = false, description = '340 kcal', client = { image = 'wheat.png' } },

    -- ─── FRUITS ───
    ['apple'] = { label = 'Apple', weight = 150, stack = true, close = false, description = '50 kcal', client = { image = 'apple.png' } },
    ['banana'] = { label = 'Banana', weight = 150, stack = true, close = false, description = '90 kcal', client = { image = 'banana.png' } },
    ['lemon'] = { label = 'Lemon', weight = 150, stack = true, close = false, description = '30 kcal', client = { image = 'lemon.png' } },
    ['mango'] = { label = 'Mango', weight = 150, stack = true, close = false, description = '60 kcal', client = { image = 'mango.png' } },
    ['orange'] = { label = 'Orange', weight = 150, stack = true, close = false, description = '50 kcal', client = { image = 'orange.png' } },
    ['peach'] = { label = 'Peach', weight = 150, stack = true, close = false, description = '40 kcal', client = { image = 'peach.png' } },
    ['pear'] = { label = 'Pear', weight = 150, stack = true, close = false, description = '60 kcal', client = { image = 'pear.png' } },
    ['pineapple'] = { label = 'Pineapple', weight = 150, stack = true, close = false, description = '50 kcal', client = { image = 'pineapple.png' } },
    ['strawberry'] = { label = 'Strawberry', weight = 150, stack = true, close = false, description = '35 kcal', client = { image = 'strawberry.png' } },
    ['watermelon'] = { label = 'Watermelon', weight = 150, stack = true, close = false, description = '30 kcal', client = { image = 'watermelon.png' } },

    -- ─── PREPARED / GRILLED (station outputs) ───
    ['cutted_apple'] = { label = 'Cut Apple', weight = 150, stack = true, close = false, description = '50 kcal', client = { image = 'cutted_apple.png' } },
    ['cutted_banana'] = { label = 'Cut Banana', weight = 150, stack = true, close = false, description = '90 kcal', client = { image = 'cutted_banana.png' } },
    ['cutted_carrot'] = { label = 'Cut Carrot', weight = 150, stack = true, close = false, description = '40 kcal', client = { image = 'cutted_carrot.png' } },
    ['cutted_cucumber'] = { label = 'Cut Cucumber', weight = 150, stack = true, close = false, description = '15 kcal', client = { image = 'cutted_cucumber.png' } },
    ['cutted_fish'] = { label = 'Cut Fish', weight = 150, stack = true, close = false, description = '180 kcal', client = { image = 'cutted_fish.png' } },
    ['cutted_lemon'] = { label = 'Cut Lemon', weight = 150, stack = true, close = false, description = '30 kcal', client = { image = 'cutted_lemon.png' } },
    ['cutted_lettuce'] = { label = 'Cut Lettuce', weight = 150, stack = true, close = false, description = '15 kcal', client = { image = 'cutted_lettuce.png' } },
    ['cutted_mango'] = { label = 'Cut Mango', weight = 150, stack = true, close = false, description = '60 kcal', client = { image = 'cutted_mango.png' } },
    ['cutted_meat'] = { label = 'Cut Meat', weight = 150, stack = true, close = false, description = '250 kcal', client = { image = 'cutted_meat.png' } },
    ['cutted_onion'] = { label = 'Cut Onion', weight = 150, stack = true, close = false, description = '40 kcal', client = { image = 'cutted_onion.png' } },
    ['cutted_orange'] = { label = 'Cut Orange', weight = 150, stack = true, close = false, description = '50 kcal', client = { image = 'cutted_orange.png' } },
    ['cutted_peach'] = { label = 'Cut Peach', weight = 150, stack = true, close = false, description = '40 kcal', client = { image = 'cutted_peach.png' } },
    ['cutted_pear'] = { label = 'Cut Pear', weight = 150, stack = true, close = false, description = '60 kcal', client = { image = 'cutted_pear.png' } },
    ['cutted_pineapple'] = { label = 'Cut Pineapple', weight = 150, stack = true, close = false, description = '50 kcal', client = { image = 'cutted_pineapple.png' } },
    ['cutted_potato'] = { label = 'Cut Potato', weight = 150, stack = true, close = false, description = '80 kcal', client = { image = 'cutted_potato.png' } },
    ['cutted_soya'] = { label = 'Cut Soya', weight = 150, stack = true, close = false, description = '170 kcal', client = { image = 'cutted_soya.png' } },
    ['cutted_strawberry'] = { label = 'Cut Strawberry', weight = 150, stack = true, close = false, description = '35 kcal', client = { image = 'cutted_strawberry.png' } },
    ['cutted_tomato'] = { label = 'Cut Tomato', weight = 150, stack = true, close = false, description = '20 kcal', client = { image = 'cutted_tomato.png' } },
    ['cutted_watermelon'] = { label = 'Cut Watermelon', weight = 150, stack = true, close = false, description = '30 kcal', client = { image = 'cutted_watermelon.png' } },
    ['cutted_wheat'] = { label = 'Cut Wheat', weight = 150, stack = true, close = false, description = '340 kcal', client = { image = 'cutted_wheat.png' } },
    ['grilled_burger'] = { label = 'Grilled Patty', weight = 150, stack = true, close = false, description = '280 kcal', client = { image = 'grilled_burger.png' } },
    ['grilled_chicken_burger'] = { label = 'Grilled Chicken Patty', weight = 150, stack = true, close = false, description = '240 kcal', client = { image = 'grilled_chicken_burger.png' } },
    ['grilled_fish'] = { label = 'Grilled Fish Fillet', weight = 150, stack = true, close = false, description = '220 kcal', client = { image = 'grilled_fish.png' } },

    -- ─── DRINKS ───
    ['apple_juice'] = { label = 'Apple Juice', weight = 350, stack = true, close = true, description = '115 kcal', client = { image = 'apple_juice.png' } },
    ['coffe'] = { label = 'Coffee', weight = 350, stack = true, close = true, description = '200 kcal', client = { image = 'coffe.png' } },
    ['coffee_beans'] = { label = 'Coffee Beans', weight = 100, stack = true, close = true, description = '5 kcal', client = { image = 'coffee_beans.png' } },
    ['cola'] = { label = 'Cola', weight = 350, stack = true, close = true, description = '140 kcal', client = { image = 'cola.png' } },
    ['empty_cup'] = { label = 'Empty Cup', weight = 50, stack = true, close = true, description = '0 kcal', client = { image = 'empty_cup.png' } },
    ['milkshake'] = { label = 'Milkshake', weight = 350, stack = true, close = true, description = '350 kcal', client = { image = 'milkshake.png' } },
    ['orange_juice'] = { label = 'Orange Juice', weight = 350, stack = true, close = true, description = '110 kcal', client = { image = 'orange_juice.png' } },
  --  ['water'] = { label = 'Water', weight = 350, stack = true, close = true, description = '350 kcal', client = { image = 'water.png' } },

    -- ─── COOKED DISHES ───
    ['cheeseburger'] = { label = 'Cheeseburger', weight = 400, stack = true, close = true, description = '500 kcal', client = { image = 'cheeseburger.png' } },
    ['chicken_burger'] = { label = 'Chicken Burger', weight = 400, stack = true, close = true, description = '450 kcal', client = { image = 'chicken_burger.png' } },
    ['chicken_nuggets'] = { label = 'Chicken Nuggets', weight = 400, stack = true, close = true, description = '280 kcal', client = { image = 'chicken_nuggets.png' } },
    ['double_burger'] = { label = 'Double Burger', weight = 400, stack = true, close = true, description = '720 kcal', client = { image = 'double_burger.png' } },
    ['fish_burger'] = { label = 'Fish Burger', weight = 400, stack = true, close = true, description = '400 kcal', client = { image = 'fish_burger.png' } },
    ['fries'] = { label = 'Fries', weight = 400, stack = true, close = true, description = '320 kcal', client = { image = 'fries.png' } },
    ['onion_rings'] = { label = 'Onion Rings', weight = 400, stack = true, close = true, description = '280 kcal', client = { image = 'onion_rings.png' } },
    ['veggie_burger'] = { label = 'Veggie Burger', weight = 400, stack = true, close = true, description = '350 kcal', client = { image = 'veggie_burger.png' } },

    -- ─── UNIVERSAL (single-item shortcuts) ───
    ['restaurant_box'] = { label = 'Food Box', weight = 100, stack = true, close = false, description = '500 kcal', client = { image = 'restaurant_box.png' } },
    ['restaurant_food'] = { label = 'Food', weight = 100, stack = true, close = false, description = '300 kcal', client = { image = 'restaurant_food.png' } },
    ['restaurant_menu'] = { label = 'Menu', weight = 100, stack = true, close = false, description = '0 kcal', client = { image = 'restaurant_menu.png' } },


-- HF1 Scratchcard System
['scratchcard'] = {
    label = 'Scratchcard',
    weight = 5,
    stack = false,
    close = true,
    consume = 0,
    description = 'Scratch it & claim any winnings at a scratchcard stand.',
    client = {
        export = 'hf1_scratchcard.useScratchcard'
    }
},

-- SMART TASER LONDON STUDIOS
['taser_cartridge'] = {
        label = 'Taser cartridge',
        weight = 220,
        allowArmed = true,
        server = {
            export = 'SmartTaser.OxUseTaserCart',
        },
},

-- LATION LAUNDERING
['warehouse_key'] = {
	label = 'Warehouse Key',
	weight = 25,
},

['uncounted_money'] = {
	label = 'Uncounted Money',
},

-- TWORST CIV JOBS
['dendrogyra_coral'] = {
    label = 'Dendrogyra Coral',
    weight = 1000,
    stack = true,
    close = true,
    description = 'Also known as pillar coral',
},
['antipatharia_coral'] = {
    label = 'Antipatharia Coral',
    weight = 1000,
    stack = true,
    close = true,
    description = 'Also known as black coral or thorn coral',
},

-- Fishing — Fish
['fish_anchovy'] = {
    label = 'Anchovy',
    weight = 100,
    stack = true,
    description = 'Fresh anchovy',
},
['fish_trout'] = {
    label = 'Trout',
    weight = 200,
    stack = true,
    description = 'Fresh trout',
},
['fish_mackerel'] = {
    label = 'Mackerel',
    weight = 150,
    stack = true,
    description = 'Fresh mackerel',
},
['fish_salmon'] = {
    label = 'Salmon',
    weight = 300,
    stack = true,
    description = 'Fresh salmon',
},
['fish_snapper'] = {
    label = 'Snapper',
    weight = 250,
    stack = true,
    description = 'Fresh snapper',
},
['fish_tuna'] = {
    label = 'Tuna',
    weight = 500,
    stack = true,
    description = 'Fresh tuna',
},
['fish_grouper'] = {
    label = 'Grouper',
    weight = 400,
    stack = true,
    description = 'Fresh grouper',
},
['fish_swordfish'] = {
    label = 'Swordfish',
    weight = 600,
    stack = true,
    description = 'Fresh swordfish',
},
['fish_shark'] = {
    label = 'Shark',
    weight = 1000,
    stack = true,
    description = 'Shark meat',
},

-- Fishing — Rods
-- consume = 0 keeps the rod in the inventory after use (rods are reusable tools).
-- Do NOT add server.export / client.export — tw-litejobpack listens to
-- `ox_inventory:usedItem` globally and runs the guarded fishing callback
-- (free-cast lock, active-job check, bait check) automatically.
['standartrod'] = {
    label = 'Standard Rod',
    weight = 100,
    stack = false,
    close = true,
    consume = 0,
    description = 'A basic fishing rod',
},
['carbonrod'] = {
    label = 'Carbon Rod',
    weight = 200,
    stack = false,
    close = true,
    consume = 0,
    description = 'A carbon fiber fishing rod',
},
['prorod'] = {
    label = 'Pro Rod',
    weight = 300,
    stack = false,
    close = true,
    consume = 0,
    description = 'A professional fishing rod',
},

-- Fishing — Baits
['basicbait'] = {
    label = 'Worm Bait',
    weight = 50,
    stack = true,
    description = 'Basic fishing bait',
},
['spoonlure'] = {
    label = 'Spoon Lure',
    weight = 100,
    stack = true,
    description = 'A spoon-shaped fishing lure',
},
['threesided'] = {
    label = 'Three-Sided Lure',
    weight = 100,
    stack = true,
    description = 'A three-sided fishing lure',
},
['tailfish'] = {
    label = 'Tail Fish Lure',
    weight = 100,
    stack = true,
    description = 'A tail fish fishing lure',
},
['doublehook'] = {
    label = 'Double Hook Lure',
    weight = 100,
    stack = true,
    description = 'A double hook fishing lure',
},
['triplehook'] = {
    label = 'Triple Hook Lure',
    weight = 100,
    stack = true,
    description = 'A triple hook fishing lure',
},

-- Metal Detector — OPTIONAL, only when lootAsItem.enabled = true in shared/jobs/metaldetector.lua
['md_scrap'] = {
    label = 'Scrap Metal',
    weight = 500,
    stack = true,
    description = 'A chunk of rusty scrap metal dug from the sand',
},
['md_coin'] = {
    label = 'Old Coin',
    weight = 50,
    stack = true,
    description = 'A weathered old coin',
},
['md_silver'] = {
    label = 'Silver Piece',
    weight = 100,
    stack = true,
    description = 'A tarnished piece of silver',
},
['md_gold'] = {
    label = 'Gold Nugget',
    weight = 200,
    stack = true,
    description = 'A small gold nugget',
},
['md_relic'] = {
    label = 'Rare Relic',
    weight = 300,
    stack = true,
    description = 'A rare relic of unknown origin',
},

-- New Tape
['police_tape'] = {
    label = 'Police tape',
    weight = 200,
    stack = true,
    close = true,
    consume = 0,
    client = { export = 'night_police_tape.StartPlacement' },
},

-- Rsvx_safe

['rsvx_safe'] = {
    label = 'Safe',
    weight = 15000,
    stack = false,
    close = true,
    consume = 0, -- the server removes it only after a successful placement
    description = 'A heavy-duty safe. Use it to place it down and store your valuables.',
    client = {
        image = 'nui://rsvx_safe/ui/rsvx_safe.png',
        event = 'rsvx_safe:use',
    },
},

-- Needed to crack other players' safes (Config.Robbery.item).
['safecracker'] = {
    label = 'Safe Cracker',
    weight = 1500,
    stack = true,
    close = true,
    description = 'A stethoscope and a set of picks. Not for honest work.',
    client = { image = 'nui://rsvx_safe/ui/safecracker.png' },
},

--TR BREATHALYZER
	['breathalyzer'] = {
		label = 'Breathalyzer',
		weight = 350,
		stack = false,
		close = true,
		description = 'A police breath alcohol tester. Use it to take it out or put it away.',
	},

	['breathalyzer_mouthpiece'] = {
		label = 'Mouthpiece',
		weight = 5,
		stack = true,
		close = false,
		description = 'A sealed single-use mouthpiece for the breathalyzer.',
	},

	['breathalyzer_slip'] = {
		label = 'Breath test slip',
		weight = 1,
		stack = false,
		close = true,
		description = 'The printed record of a breath test. Use it to read it.',
	},

   -- PICKLE CASINO 
   ['casino_chips'] = {
    label = 'Casino Chips',
    weight = 0,
    stack = true,
    close = true,
    description = nil
},
   ['blackjack_table'] = {
    label = 'Blackjack Table',
    weight = 1,
    stack = true,
    close = true,
    description = nil
},
['baccarat_table'] = {
    label = 'Baccarat Table',
    weight = 1,
    stack = true,
    close = true,
    description = nil
},
['poker_table'] = {
    label = 'Poker Table',
    weight = 1,
    stack = true,
    close = true,
    description = nil
},
['roulette_table'] = {
    label = 'Roulette Table',
    weight = 1,
    stack = true,
    close = true,
    description = nil
},
['thunder_roulette_table'] = {
    label = 'Thunder Roulette Table',
    weight = 1,
    stack = true,
    close = true,
    description = nil
},
['wheel_machine'] = {
    label = 'Wheel',
    weight = 1,
    stack = true,
    close = true,
    description = nil
},
['slot_machine'] = {
    label = 'Slot Machine',
    weight = 1,
    stack = true,
    close = true,
    description = nil
},
['horseracing_machine'] = {
    label = 'Horseracing Machine',
    weight = 1,
    stack = true,
    close = true,
    description = nil
},

-- PICKLE RESTAURANTS

['restaurant_bag'] = {
        label  = 'Restaurant Bag',
        weight = 800,
        stack  = false,
        close  = true,
        consume = 0,
        server = { export = 'pickle_restaurants.useItem' },
    },
    ['meal'] = {
        label  = 'Meal',
        weight = 800,
        stack  = false,
        close  = true,
        consume = 0,
        server = { export = 'pickle_restaurants.useItem' },
    },
    ['takeout_box'] = {
        label  = 'Takeout Box',
        weight = 500,
        stack  = false,
        close  = true,
        consume = 0,
        server = { export = 'pickle_restaurants.useItem' },
    },
    ['restaurant_item'] = {
        label  = 'Restaurant Item',
        weight = 300,
        stack  = false,
        close  = true,
        consume = 0,
        server = { export = 'pickle_restaurants.useItem' },
    },
    ['restaurant_receipt'] = {
        label  = 'Receipt',
        weight = 10,
        stack  = true,
        close  = true,
    },

    -- ── raw cook inputs (bought as supplies, cooked at a station) ─────────────
    ['raw_beef_patty']    = { label = 'Raw Beef Patty',    weight = 220, stack = true, close = true },
    ['raw_chicken_patty'] = { label = 'Raw Chicken Patty', weight = 220, stack = true, close = true },
    ['raw_drumstick']     = { label = 'Raw Drumstick',     weight = 220, stack = true, close = true },
    ['raw_fries']         = { label = 'Raw Cut Fries',     weight = 180, stack = true, close = true },
    ['raw_nuggets']       = { label = 'Raw Nuggets',       weight = 180, stack = true, close = true },
    ['raw_doughnut']      = { label = 'Raw Doughnut',      weight = 150, stack = true, close = true },
    ['empty_cup']         = { label = 'Empty Cup',         weight = 100, stack = true, close = true },
    ['baking_mix']        = { label = 'Baking Mix',        weight = 400, stack = true, close = true },

    -- ── assembly ingredients (dropped onto builds at the prep table) ──────────
    ['bun']          = { label = 'Burger Bun',     weight = 120, stack = true, close = true },
    ['cheese']       = { label = 'Cheese Slice',   weight = 60,  stack = true, close = true },
    ['lettuce']      = { label = 'Lettuce',        weight = 80,  stack = true, close = true },
    ['tomato']       = { label = 'Tomato',         weight = 90,  stack = true, close = true },
    ['pickle']       = { label = 'Pickle',         weight = 40,  stack = true, close = true },
    ['pizza_dough']  = { label = 'Pizza Dough',    weight = 300, stack = true, close = true },
    ['pizza_sauce']  = { label = 'Pizza Sauce',    weight = 100, stack = true, close = true },
    ['pizza_cheese'] = { label = 'Shredded Cheese', weight = 120, stack = true, close = true },
    ['pepperoni']    = { label = 'Pepperoni',      weight = 80,  stack = true, close = true },

    -- ── tools (squeeze bottles, decorating tubes — consumed as applied) ───────
    ['frosting']  = { label = 'Frosting',  weight = 100, stack = true, close = true },
    ['sprinkles'] = { label = 'Sprinkles', weight = 40,  stack = true, close = true },
    ['ketchup']   = { label = 'Ketchup',   weight = 100, stack = true, close = true },
    ['mustard']   = { label = 'Mustard',   weight = 100, stack = true, close = true },
    ['mayo']      = { label = 'Mayo',      weight = 100, stack = true, close = true },

-- GG'S BOOSTING 

["gg_boosting_tablet"] = {
    label = "Boosting Tablet",
    weight = 1000,
    stack = false,
    close = true,
    description = "Boosting What In the Heck is That!!",
},

["gg_tracker_scrambler"] = {
    label = "Tracker Scrambler",
    weight = 1000,
    stack = false,
    close = true,
    description = "Tracker scrambler",
},

["gg_rattle_can"] = {
    label = "Rattle Can",
    weight = 100,
    stack = true,
    close = true,
    description = "Quickly give your boost a new coat.",
},

["gg_signal_jammer"] = {
    label = "Signal Jammer",
    weight = 1000,
    stack = false,
    close = true,
    description = "Block tower signals by using this item near a tower.",
},

["gg_wire_cutters"] = {
    label = "Wire Cutters",
    weight = 1000,
    stack = false,
    close = true,
    description = "Cut the wires within the vehicle to stop alarms.",
},

["gg_boost_plate"] = {
    label = "Stolen Plate",
    weight = 1000,
    stack = false,
    close = true,
    description = "Plate from locals vehicle.",
},
-- Blueprint/crafting item
['blueprint_gang_baseball_bat'] = {
    label = 'Baseball Bat Blueprint',
    weight = 10,
    stack = false,
    close = true,
    description = 'Used to craft a baseball bat',
},
['blueprint_gang_butterfly_knife'] = {
    label = 'Butterfly Knife Blueprint',
    weight = 10,
    stack = false,
    close = true,
    description = 'Used to craft a butterfly knife',
},
['blueprint_gang_hatchet'] = {
    label = 'Hatchet Blueprint',
    weight = 10,
    stack = false,
    close = true,
    description = 'Used to craft a hatchet',
},
['blueprint_gang_knife'] = {
    label = 'Knife Blueprint',
    weight = 10,
    stack = false,
    close = true,
    description = 'Used to craft a knife',
},
['blueprint_gang_katana'] = {
    label = 'Katana Blueprint',
    weight = 10,
    stack = false,
    close = true,
    description = 'Used to craft a katana',
},
['blueprint_gang_machete'] = {
    label = 'Machete Blueprint',
    weight = 10,
    stack = false,
    close = true,
    description = 'Used to craft a machete',
},
['blueprint_gang_sledgehammer'] = {
    label = 'Sledgehammer OCG Blueprint',
    weight = 10,
    stack = false,
    close = true,
    description = 'Used to craft a sledgehammer',
},
['blueprint_gang_spikey_baseball_bat'] = {
    label = 'Spikey Baseball Bat Blueprint',
    weight = 10,
    stack = false,
    close = true,
    description = 'Used to craft a spikey baseball bat',
},
['blueprint_kitchen_knife'] = {
    label = 'Kitchen Knife Blueprint',
    weight = 10,
    stack = false,
    close = true,
    description = 'Used to craft a kitchen knife',
},
['blueprint_sledgehammer'] = {
    label = 'Sledgehammer Blueprint',
    weight = 10,
    stack = false,
    close = true,
    description = 'Used to craft a sledgehammer',
},
['blueprint_spiked_knuckles'] = {
    label = 'Spiked Knuckles Blueprint',
    weight = 10,
    stack = false,
    close = true,
    description = 'Used to craft spiked knuckles',
},
['blueprint_spikey_bat'] = {
    label = 'Spikey Bat Blueprint',
    weight = 10,
    stack = false,
    close = true,
    description = 'Used to craft a spikey bat',
},
['blueprint_tactical_cleaver'] = {
    label = 'Tactical Cleaver Blueprint',
    weight = 10,
    stack = false,
    close = true,
    description = 'Used to craft a tactical cleaver',
},
['blueprint_tactical_hatchet'] = {
    label = 'Tactical Hatchet Blueprint',
    weight = 10,
    stack = false,
    close = true,
    description = 'Used to craft a tactical hatchet',
},
['knife_handle'] = {
    label = 'Knife Handle',
    weight = 50,
    stack = false,
    close = true,
    description = 'Handle used to craft a Knife',
},
['sledgehammer_handle'] = {
    label = 'Sledgehammer Handle',
    weight = 50,
    stack = false,
    close = true,
    description = 'Handle used to craft a sledgehammer',
},
['ali_pole'] = {
    label = 'Aluminium Pole',
    weight = 50,
    stack = false,
    close = true,
    description = 'Used to craft weapons',
},
['hatchet_handle'] = {
    label = 'Hatchet Handle',
    weight = 50,
    stack = false,
    close = true,
    description = 'Used to craft a hatchet',
},
['kp_coin'] = {
    label = 'Golden Coin',
    weight = 10,
    stack = true,
    close = true,
    description = 'A rare coin used for currency',
},
['usb_blue'] = {
    label = 'Blue USB',
    weight = 50,
    stack = false,
    close = true,
    description = 'Random USB.',
},
['usb_red'] = {
    label = 'Red USB',
    weight = 50,
    stack = false,
    close = true,
    description = 'Random USB.',
},
['usb_green'] = {
    label = 'Green USB',
    weight = 50,
    stack = false,
    close = true,
    description = 'Random USB.',
},
['aluminium_filings'] = {
    label = 'Aluminium Filings',
    weight = 25,
    stack = true,
    close = true,
    description = 'Used to craft Thermite.',
},
['rust_filings'] = {
    label = 'Rust Filings',
    weight = 25,
    stack = true,
    close = true,
    description = 'Used to craft Thermite.',
},
['wood'] = {
    label = 'Wood',
    weight = 25,
    stack = true,
    close = true,
    description = 'Used to craft various items.',
},
['rusty_scrap'] = {
    label = 'Rusty Metal',
    weight = 25,
    stack = true,
    close = true,
    description = 'Rusty scrap metal.',
},
['rusty_chain'] = {
    label = 'Rusty Chain',
    weight = 25,
    stack = true,
    close = true,
    description = 'Rusty chain.',
},
['key_blue'] = {
    label = 'Cellar Key',
    weight = 50,
    stack = false,
    close = true,
    description = 'A key used to access a cellar.',
},
['key_green'] = {
    label = 'Cellar Key',
    weight = 50,
    stack = false,
    close = true,
    description = 'A key used to access a cellar.',
},
['key_purple'] = {
    label = 'Cellar Key',
    weight = 50,
    stack = false,
    close = true,
    description = 'A key used to access a cellar.',
},
['key_yellow'] = {
    label = 'Cellar Key',
    weight = 50,
    stack = false,
    close = true,
    description = 'A key used to access a cellar.',
},
['key_baby_blue'] = {
    label = 'Cellar Key',
    weight = 50,
    stack = false,
    close = true,
    description = 'A key used to access a cellar.',
},
['key_black'] = {
    label = 'Cellar Key',
    weight = 50,
    stack = false,
    close = true,
    description = 'A key used to access a cellar.',
},
['key_orange'] = {
    label = 'Cellar Key',
    weight = 50,
    stack = false,
    close = true,
    description = 'A key used to access a cellar.',
},
['key_pink'] = {
    label = 'Cellar Key',
    weight = 50,
    stack = false,
    close = true,
    description = 'A key used to access a cellar.',
},
['key_red'] = {
    label = 'Cellar Key',
    weight = 50,
    stack = false,
    close = true,
    description = 'A key used to access a cellar.',
},
['key_white'] = {
    label = 'Cellar Key',
    weight = 50,
    stack = false,
    close = true,
    description = 'A key used to access a cellar.',
},
['red_access_card'] = {
    label = 'Access Card',
    weight = 50,
    stack = false,
    close = true,
    description = 'A card used to access restricted areas.',
},
['gold_access_card'] = {
    label = 'Access Card',
    weight = 50,
    stack = false,
    close = true,
    description = 'A card used to access restricted areas.',
},
['white_access_card'] = {
    label = 'Access Card',
    weight = 50,
    stack = false,
    close = true,
    description = 'A card used to access restricted areas.',
},
['purple_access_card'] = {
    label = 'Access Card',
    weight = 50,
    stack = false,
    close = true,
    description = 'A card used to access restricted areas.',
},
['green_access_card'] = {
    label = 'Access Card',
    weight = 50,
    stack = false,
    close = true,
    description = 'A card used to access restricted areas.',
},
['pink_access_card'] = {
    label = 'Access Card',
    weight = 50,
    stack = false,
    close = true,
    description = 'A card used to access restricted areas.',
},
['grey_access_card'] = {
    label = 'Access Card',
    weight = 50,
    stack = false,
    close = true,
    description = 'A card used to access restricted areas.',
},
['orange_access_card'] = {
    label = 'Access Card',
    weight = 50,
    stack = false,
    close = true,
    description = 'A card used to access restricted areas.',
},
['access_card'] = {
    label = 'Access Card',
    weight = 50,
    stack = false,
    close = true,
    description = 'A card used to access restricted areas.',
},

-- KQ_Shrooms
    ['kq_shroom_shelf'] = {
        label = "Shroom Shelf",
        weight = 8000,
        stack = true,
        consume = 0,
        server = {
            export = 'kq_shrooms.UseShelf',
        },
    },

    ['kq_shroom_table'] = {
        label = "Shroom Table",
        weight = 8000,
        stack = true,
        consume = 0,
        server = {
            export = 'kq_shrooms.UseTable',
        },
    },

    ['kq_shroom_planter'] = {
        label = "Shroom Planter",
        weight = 6000,
        stack = true,
        consume = 0,
        server = {
            export = 'kq_shrooms.UsePlanter',
        },
    },

    ['kq_shroom_drying_rack'] = {
        label = "Shroom Drying Rack",
        weight = 8000,
        stack = true,
        consume = 0,
        server = {
            export = 'kq_shrooms.UseDryingRack',
        },
    },

    ['kq_shroom_soil'] = {
        label = "Shroom Soil",
        weight = 2000,
        stack = true,
        consume = 0,
    },

    ['kq_shroom_spores_golden_teacher'] = {
        label = "Golden Teacher Spores",
        weight = 100,
        stack = true,
        consume = 0,
    },

    ['kq_shroom_spores_blue_meanies'] = {
        label = "Blue Meanies Spores",
        weight = 100,
        stack = true,
        consume = 0,
    },

    ['kq_shroom_substrate_grain'] = {
        label = "Grain Substrate Bag",
        weight = 1500,
        stack = true,
        consume = 0,
    },

    ['kq_shroom_substrate_compost'] = {
        label = "Compost Substrate Bag",
        weight = 1500,
        stack = true,
        consume = 0,
    },

    ['kq_shroom_substrate_sawdust'] = {
        label = "Sawdust Substrate Bag",
        weight = 1500,
        stack = true,
        consume = 0,
    },

    ['kq_shroom_substrate_grain_golden_teacher'] = {
        label = "Inoculated Grain Bag (Golden Teacher)",
        weight = 1500,
        stack = true,
        consume = 0,
    },

    ['kq_shroom_substrate_compost_golden_teacher'] = {
        label = "Inoculated Compost Bag (Golden Teacher)",
        weight = 1500,
        stack = true,
        consume = 0,
    },

    ['kq_shroom_substrate_sawdust_golden_teacher'] = {
        label = "Inoculated Sawdust Bag (Golden Teacher)",
        weight = 1500,
        stack = true,
        consume = 0,
    },

    ['kq_shroom_substrate_grain_blue_meanies'] = {
        label = "Inoculated Grain Bag (Blue Meanies)",
        weight = 1500,
        stack = true,
        consume = 0,
    },

    ['kq_shroom_substrate_compost_blue_meanies'] = {
        label = "Inoculated Compost Bag (Blue Meanies)",
        weight = 1500,
        stack = true,
        consume = 0,
    },

    ['kq_shroom_substrate_sawdust_blue_meanies'] = {
        label = "Inoculated Sawdust Bag (Blue Meanies)",
        weight = 1500,
        stack = true,
        consume = 0,
    },

    ['kq_shroom_substrate_grain_golden_teacher_colonized'] = {
        label = "Colonized Grain Bag (Golden Teacher)",
        weight = 1500,
        stack = true,
        consume = 0,
    },

    ['kq_shroom_substrate_compost_golden_teacher_colonized'] = {
        label = "Colonized Compost Bag (Golden Teacher)",
        weight = 1500,
        stack = true,
        consume = 0,
    },

    ['kq_shroom_substrate_sawdust_golden_teacher_colonized'] = {
        label = "Colonized Sawdust Bag (Golden Teacher)",
        weight = 1500,
        stack = true,
        consume = 0,
    },

    ['kq_shroom_substrate_grain_blue_meanies_colonized'] = {
        label = "Colonized Grain Bag (Blue Meanies)",
        weight = 1500,
        stack = true,
        consume = 0,
    },

    ['kq_shroom_substrate_compost_blue_meanies_colonized'] = {
        label = "Colonized Compost Bag (Blue Meanies)",
        weight = 1500,
        stack = true,
        consume = 0,
    },

    ['kq_shroom_substrate_sawdust_blue_meanies_colonized'] = {
        label = "Colonized Sawdust Bag (Blue Meanies)",
        weight = 1500,
        stack = true,
        consume = 0,
    },

    ['kq_shroom_golden_teacher'] = {
        label = "Golden Teacher Mushrooms",
        weight = 100,
        stack = true,
        consume = 0,
    },

    ['kq_shroom_blue_meanies'] = {
        label = "Blue Meanies Mushrooms",
        weight = 100,
        stack = true,
        consume = 0,
    },

    ['kq_shroom_golden_teacher_dried'] = {
        label = "Dried Golden Teacher",
        weight = 50,
        stack = true,
        consume = 1,
        server = {
            export = 'kq_shrooms.ConsumeShroom',
        },
    },

    ['kq_shroom_blue_meanies_dried'] = {
        label = "Dried Blue Meanies",
        weight = 50,
        stack = true,
        consume = 1,
        server = {
            export = 'kq_shrooms.ConsumeShroom',
        },
    },

    ['kq_shroom_spores_penis_envy'] = {
        label = "Penis Envy Spores",
        weight = 100,
        stack = true,
        consume = 0,
    },

    ['kq_shroom_substrate_grain_penis_envy'] = {
        label = "Inoculated Grain Bag (Penis Envy)",
        weight = 1500,
        stack = true,
        consume = 0,
    },

    ['kq_shroom_substrate_compost_penis_envy'] = {
        label = "Inoculated Compost Bag (Penis Envy)",
        weight = 1500,
        stack = true,
        consume = 0,
    },

    ['kq_shroom_substrate_sawdust_penis_envy'] = {
        label = "Inoculated Sawdust Bag (Penis Envy)",
        weight = 1500,
        stack = true,
        consume = 0,
    },

    ['kq_shroom_substrate_grain_penis_envy_colonized'] = {
        label = "Colonized Grain Bag (Penis Envy)",
        weight = 1500,
        stack = true,
        consume = 0,
    },

    ['kq_shroom_substrate_compost_penis_envy_colonized'] = {
        label = "Colonized Compost Bag (Penis Envy)",
        weight = 1500,
        stack = true,
        consume = 0,
    },

    ['kq_shroom_substrate_sawdust_penis_envy_colonized'] = {
        label = "Colonized Sawdust Bag (Penis Envy)",
        weight = 1500,
        stack = true,
        consume = 0,
    },

    ['kq_shroom_penis_envy'] = {
        label = "Penis Envy Mushrooms",
        weight = 100,
        stack = true,
        consume = 0,
    },

    ['kq_shroom_penis_envy_dried'] = {
        label = "Dried Penis Envy",
        weight = 50,
        stack = true,
        consume = 1,
        server = {
            export = 'kq_shrooms.ConsumeShroom',
        },
    },

    ['kq_shroom_spores_pink_penis_envy'] = {
        label = "Pink Penis Envy Spores",
        weight = 100,
        stack = true,
        consume = 0,
    },

    ['kq_shroom_substrate_grain_pink_penis_envy'] = {
        label = "Inoculated Grain Bag (Pink Penis Envy)",
        weight = 1500,
        stack = true,
        consume = 0,
    },

    ['kq_shroom_substrate_compost_pink_penis_envy'] = {
        label = "Inoculated Compost Bag (Pink Penis Envy)",
        weight = 1500,
        stack = true,
        consume = 0,
    },

    ['kq_shroom_substrate_sawdust_pink_penis_envy'] = {
        label = "Inoculated Sawdust Bag (Pink Penis Envy)",
        weight = 1500,
        stack = true,
        consume = 0,
    },

    ['kq_shroom_substrate_grain_pink_penis_envy_colonized'] = {
        label = "Colonized Grain Bag (Pink Penis Envy)",
        weight = 1500,
        stack = true,
        consume = 0,
    },

    ['kq_shroom_substrate_compost_pink_penis_envy_colonized'] = {
        label = "Colonized Compost Bag (Pink Penis Envy)",
        weight = 1500,
        stack = true,
        consume = 0,
    },

    ['kq_shroom_substrate_sawdust_pink_penis_envy_colonized'] = {
        label = "Colonized Sawdust Bag (Pink Penis Envy)",
        weight = 1500,
        stack = true,
        consume = 0,
    },

    ['kq_shroom_pink_penis_envy'] = {
        label = "Pink Penis Envy Mushrooms",
        weight = 100,
        stack = true,
        consume = 0,
    },

    ['kq_shroom_pink_penis_envy_dried'] = {
        label = "Dried Pink Penis Envy",
        weight = 50,
        stack = true,
        consume = 1,
        server = {
            export = 'kq_shrooms.ConsumeShroom',
        },
    },

    ['kq_shroom_spores_enigma'] = {
        label = "Enigma Spores",
        weight = 100,
        stack = true,
        consume = 0,
    },

    ['kq_shroom_substrate_grain_enigma'] = {
        label = "Inoculated Grain Bag (Enigma)",
        weight = 1500,
        stack = true,
        consume = 0,
    },

    ['kq_shroom_substrate_compost_enigma'] = {
        label = "Inoculated Compost Bag (Enigma)",
        weight = 1500,
        stack = true,
        consume = 0,
    },

    ['kq_shroom_substrate_sawdust_enigma'] = {
        label = "Inoculated Sawdust Bag (Enigma)",
        weight = 1500,
        stack = true,
        consume = 0,
    },

    ['kq_shroom_substrate_grain_enigma_colonized'] = {
        label = "Colonized Grain Bag (Enigma)",
        weight = 1500,
        stack = true,
        consume = 0,
    },

    ['kq_shroom_substrate_compost_enigma_colonized'] = {
        label = "Colonized Compost Bag (Enigma)",
        weight = 1500,
        stack = true,
        consume = 0,
    },

    ['kq_shroom_substrate_sawdust_enigma_colonized'] = {
        label = "Colonized Sawdust Bag (Enigma)",
        weight = 1500,
        stack = true,
        consume = 0,
    },

    ['kq_shroom_enigma'] = {
        label = "Enigma Mushrooms",
        weight = 100,
        stack = true,
        consume = 0,
    },

    ['kq_shroom_enigma_dried'] = {
        label = "Dried Enigma",
        weight = 50,
        stack = true,
        consume = 1,
        server = {
            export = 'kq_shrooms.ConsumeShroom',
        },
    },

    ['kq_shroom_wild'] = {
        label = "Wild Mushroom",
        weight = 50,
        stack = true,
        consume = 1,
        server = {
            export = 'kq_shrooms.ConsumeShroom',
        },
    },

-- VINEWOOD PD JOB
['handcuffs'] = {
    label = 'Handcuffs', weight = 300, stack = true, close = true,
    description = 'Rigid handcuffs. Use to take them out, then cuff the person in front.',
    server = { export = 'vinewood_police.useItem' },
},
['police_notice'] = {
    label = 'Police notice', weight = 10, stack = false, close = true,
    description = 'A notice handed to you by the police. Use to read it.',
    server = { export = 'vinewood_police.useItem' },
},
['mobile_id'] = {  -- only needed if Config.NPC.FingerprintItem = 'mobile_id'
    label = 'Mobile fingerprint scanner', weight = 250, stack = false, close = true,
    description = 'Checks fingerprints against the national database.',
},

-- vinewood-mdt (2.19.2+)
['bail_notice'] = { 
    label = 'Bail notice', weight = 10, stack = false, close = true, 
    server = { export = 'vinewood-mdt.useDocument' } 
},
['stop_search_record'] = { 
    label = 'Stop and search record', weight = 10, stack = false, close = true, 
    server = { export = 'vinewood-mdt.useDocument' } 
},


-- VINEWOOD PRISON
['prison_tablet'] = {
    label = 'Prison tablet',
    weight = 500,
    stack = false,
    client = { export = 'vinewood_prison.useTablet' },
},
['prison_keycard'] = {
    label = 'Prison keycard',
    weight = 10,
    stack = false,
    -- give with metadata = { level = 1-5 }
},



-- AV LAPTOP 

['laptop'] = {
        label = 'Laptop',
        weight = 1,
        stack = false,
        close = true,
        description = '',
        buttons = {
            {
                label = "Devices",
                action = function(slot)
                    exports['av_laptop']:openContainer(slot)
                end,
            }
        }
    },
    ['decrypter'] = {
        label = 'Decrypter',
        weight = 1,
        stack = true,
        close = true,
        description = ''
    },
    ['black_usb'] = {
        label = 'Black USB',
        weight = 1,
        stack = true,
        close = true,
        description = ''
    },
    ['pendrive'] = {
        label = 'Pendrive',
        weight = 1,
        stack = false,
        close = false,
        description = 'Can store personal data'
    },
--[[     ['citizenid'] = {
        label = 'Citizen ID',
        weight = 1,
        stack = false,
        close = true,
        description = 'Official ID card'
    },
    ['driver_license'] = {
        label = 'Driver License',
        weight = 1,
        stack = false,
        close = true,
        description = 'Issued by the DMV'
    },
    ['firearm_license'] = {
        label = 'Firearm License',
        weight = 1,
        stack = false,
        close = true,
        description = 'Issued by the police department'
    }, ]]

    -- AV GANGS
    ['spray'] = {
        label = 'Spray',
        weight = 1,
        stack = true,
        close = true,
        description = ''
},
    ['spray_remover'] = {
        label = 'Spray Remover',
        weight = 1,
        stack = true,
        close = true,
        description = ''
},

-- AV BANKING
    ['debit_standard'] = {
        label = 'Debit - Neon Standard',
        weight = 10,
        stack = false,
        close = true,
        description = 'A Fleeca card linked to a bank account'
    },
    ['debit_premium'] = {
        label = 'Debit - Neon Premium',
        weight = 10,
        stack = false,
        close = true,
        description = 'A Fleeca card linked to a bank account'
    },
    ['credit_gold'] = {
        label = 'Credit - Neon Gold',
        weight = 10,
        stack = false,
        close = true,
        description = 'A Fleeca card linked to a bank account'
    },
    ['credit_black'] = {
        label = 'Credit - Neon Black',
        weight = 10,
        stack = false,
        close = true,
        description = 'A Fleeca card linked to a bank account'
    },

    --REX STUFF
        ['dartboard'] = {
        label = 'Dartboard',
        weight = 2500,
        stack = false,
        close = true,
        description = 'Hang it on a wall and challenge the room.',
        server = { export = 'rex_darts.useItem' },
    },


    --HF1 TV
    ['tv'] = {
    label = 'Television',
    weight = 5000,
    stack = false,
    close = true,
    consume = 0,
    client = { export = 'hf1_tv.useTelevision' },
    },


    -- Coversheet Convert
    ['cover_sheet'] = {
    label = 'Cover Sheet',
    weight = 100,
    stack = false,
    close = true,
    consume = 0,
    description = 'A sheet for Privacy.',
    client = {
        export = 'hf1_coversheet.useCoverSheet'
    }
},


-- APEX PHONE LET'S GO!
['airpods'] = {
        label = 'AirPods Pro 3',
        weight = 60, stack = false, close = true, consume = 0,
        description = 'White wireless earbuds. Use to put them on, then connect them in the phone via Bluetooth.',
        client = { export = 'apex_phone.useEarbuds', image = 'nui://apex_phone/inventory_images/airpods.png' },
    },
    ['slate_buds'] = {
        label = 'NOVA Buds 4 Pro',
        weight = 60, stack = false, close = true, consume = 0,
        description = 'Black wireless earbuds with a matching charging case. Use to put them on, then connect them in the phone via Bluetooth.',
        client = { export = 'apex_phone.useSlateBuds', image = 'nui://apex_phone/inventory_images/slate_buds.png' },
    },

    -- eSIM card: use = open the phone camera and scan the QR code to add a line (Config.Sim)
    ['esim'] = {
        label = 'eSIM Card',
        weight = 5, stack = true, close = true,
        description = 'Prepaid eSIM card. Use it and scan the QR code with your phone to add a new number.',
        client = { export = 'apex_phone.useEsim', image = 'nui://apex_phone/inventory_images/esim.png' },
    },

    -- PearPhone 18 Pro Max (PearOS, iOS style)
    ['pear18_black'] = {
        label = 'PearPhone 18 Pro Max · Black',
        weight = 231, stack = false, close = true, consume = 0,
        description = 'PearPhone 18 Pro Max smartphone in black.',
        client = { export = 'apex_phone.useDevice', image = 'nui://apex_phone/inventory_images/pear18_black.png' },
    },
    ['pear18_white'] = {
        label = 'PearPhone 18 Pro Max · White',
        weight = 231, stack = false, close = true, consume = 0,
        description = 'PearPhone 18 Pro Max smartphone in white.',
        client = { export = 'apex_phone.useDevice', image = 'nui://apex_phone/inventory_images/pear18_white.png' },
    },
    ['pear18_ice'] = {
        label = 'PearPhone 18 Pro Max · Ice Blue',
        weight = 231, stack = false, close = true, consume = 0,
        description = 'PearPhone 18 Pro Max smartphone in ice blue.',
        client = { export = 'apex_phone.useDevice', image = 'nui://apex_phone/inventory_images/pear18_ice.png' },
    },
    ['pear18_wine'] = {
        label = 'PearPhone 18 Pro Max · Wine',
        weight = 231, stack = false, close = true, consume = 0,
        description = 'PearPhone 18 Pro Max smartphone in wine.',
        client = { export = 'apex_phone.useDevice', image = 'nui://apex_phone/inventory_images/pear18_wine.png' },
    },

    -- NOVA S26 Ultra (Nova UI, Android style): same apps and data as the PearPhone, they talk to each other
    ['s26_black'] = {
        label = 'NOVA S26 Ultra · Black',
        weight = 214, stack = false, close = true, consume = 0,
        description = 'NOVA S26 Ultra Android smartphone in black.',
        client = { export = 'apex_phone.useDevice', image = 'nui://apex_phone/inventory_images/s26_black.png' },
    },
    ['s26_white'] = {
        label = 'NOVA S26 Ultra · White',
        weight = 214, stack = false, close = true, consume = 0,
        description = 'NOVA S26 Ultra Android smartphone in white.',
        client = { export = 'apex_phone.useDevice', image = 'nui://apex_phone/inventory_images/s26_white.png' },
    },
    ['s26_violet'] = {
        label = 'NOVA S26 Ultra · Violet',
        weight = 214, stack = false, close = true, consume = 0,
        description = 'NOVA S26 Ultra Android smartphone in violet.',
        client = { export = 'apex_phone.useDevice', image = 'nui://apex_phone/inventory_images/s26_violet.png' },
    },
    ['s26_sky'] = {
        label = 'NOVA S26 Ultra · Sky Blue',
        weight = 214, stack = false, close = true, consume = 0,
        description = 'NOVA S26 Ultra Android smartphone in sky blue.',
        client = { export = 'apex_phone.useDevice', image = 'nui://apex_phone/inventory_images/s26_sky.png' },
    },

    -- Foldables: PearPhone Fold (PearOS) and NOVA Fold8 (Nova UI), both open like a book
    ['pearfold_night'] = {
        label = 'PearPhone Fold · Night Sky',
        weight = 239, stack = false, close = true, consume = 0,
        description = 'PearPhone Fold foldable smartphone in night sky. Opens like a book into a wide inner screen.',
        client = { export = 'apex_phone.useDevice', image = 'nui://apex_phone/inventory_images/pearfold_night.png' },
    },
    ['pearfold_star'] = {
        label = 'PearPhone Fold · Star White',
        weight = 239, stack = false, close = true, consume = 0,
        description = 'PearPhone Fold foldable smartphone in star white. Opens like a book into a wide inner screen.',
        client = { export = 'apex_phone.useDevice', image = 'nui://apex_phone/inventory_images/pearfold_star.png' },
    },
    ['novaflip_lavender'] = {
        label = 'NOVA Fold8 · Lavender',
        weight = 188, stack = false, close = true, consume = 0,
        description = 'NOVA Fold8 foldable Android smartphone in lavender. Opens like a book into a wide inner screen.',
        client = { export = 'apex_phone.useDevice', image = 'nui://apex_phone/inventory_images/novaflip_lavender.png' },
    },
    ['novaflip_grey'] = {
        label = 'NOVA Fold8 · Grey',
        weight = 188, stack = false, close = true, consume = 0,
        description = 'NOVA Fold8 foldable Android smartphone in grey. Opens like a book into a wide inner screen.',
        client = { export = 'apex_phone.useDevice', image = 'nui://apex_phone/inventory_images/novaflip_grey.png' },
    },
    ['novaflip_cream'] = {
        label = 'NOVA Fold8 · Cream',
        weight = 188, stack = false, close = true, consume = 0,
        description = 'NOVA Fold8 foldable Android smartphone in cream. Opens like a book into a wide inner screen.',
        client = { export = 'apex_phone.useDevice', image = 'nui://apex_phone/inventory_images/novaflip_cream.png' },
    },
    ['novaflip_pistachio'] = {
        label = 'NOVA Fold8 · Pistachio',
        weight = 188, stack = false, close = true, consume = 0,
        description = 'NOVA Fold8 foldable Android smartphone in pistachio. Opens like a book into a wide inner screen.',
        client = { export = 'apex_phone.useDevice', image = 'nui://apex_phone/inventory_images/novaflip_pistachio.png' },
    },

    -- Physical SIM card (only used when Config.PhysicalSim.enabled = true).
    -- The phone NUMBER lives on this card: metadata { iccid, number } (the tooltip shows "Number: 555-1234").
    -- Using it puts it in the phone in your hand (if that phone already has a SIM, they swap). stack = false: every card
    -- is a different number. Cards given without metadata (/giveitem) get a new number the first time they are inserted.
    -- Optional: an "Eject SIM" button on the phones (works without unlocking the phone, like pulling the tray). Add to
    -- each phone item above:  buttons = { { label = 'Eject SIM', action = function(slot) exports.apex_phone:ejectSim(slot) end } },
    ['sim_card'] = {
        label = 'SIM Card',
        weight = 5, stack = false, close = true, consume = 0,
        description = 'A phone number on a card. Use it to put it in the phone in your hand.',
        client = { export = 'apex_phone.useSimCard', image = 'nui://apex_phone/inventory_images/sim_card.png' },
    },


-- APEX BANKING
    ['apex_atm_card'] = { 
    label = 'Debit Card', 
    weight = 20,
     stack = false, 
     close = true 
    },
    ['apex_atm_receipt'] = {
    label = 'ATM Receipt',
    weight = 10, 
    stack = false, 
    close = true,
    server = { export = 'apex_banking.use_atm_receipt' } 
},
-- APEX BILLING
['apex_invoice'] = {
    label       = 'Invoice',
    weight      = 25,
    stack       = true,
    close       = true,
    description = 'A printed invoice. Inspect it to view details and pay.',
},

-- PAWN SHOP 
['pawn_shipment_box'] = {
   label = 'Shipment Box',
   weight = 5000,
   stack = false,
   close = true,
   consume = 0,
   description = 'A sealed shipment box. Deliver it to the truck.',
},

-- Some Food

['sausage_roll'] = {
    label = 'Sausage Roll',
    weight = 120,
    stack = true,
    close = true,
    description = 'Flaky pastry, still warm from the cabinet.',
    client = {
        status = { hunger = 200000 },
        anim = 'eating',
        prop = 'burger',
        usetime = 2500,
        notification = 'You ate a sausage roll'
    },
},

['cornish_pasty'] = {
    label = 'Cornish Pasty',
    weight = 280,
    stack = true,
    close = true,
    description = 'Beef, potato, swede and onion. A proper meal in a crust.',
    client = {
        status = { hunger = 350000 },
        anim = 'eating',
        prop = 'burger',
        usetime = 4000,
        notification = 'You ate a Cornish pasty'
    },
},

['pork_pie'] = {
    label = 'Pork Pie',
    weight = 150,
    stack = true,
    close = true,
    description = 'Pork and a bit of jelly.',
    client = {
        status = { hunger = 250000 },
        anim = 'eating',
        prop = 'burger',
        usetime = 3000,
        notification = 'You ate a pork pie'
    },
},

['scotch_egg'] = {
    label = 'Scotch Egg',
    weight = 115,
    stack = true,
    close = true,
    description = 'Boiled egg wrapped in sausage meat and breadcrumbs.',
    client = {
        status = { hunger = 200000 },
        anim = 'eating',
        prop = 'burger',
        usetime = 2500,
        notification = 'You ate a scotch egg'
    },
},

['cheese_onion_crisps'] = {
    label = 'Cheese & Onion Crisps',
    weight = 35,
    stack = true,
    close = true,
    description = 'More air than crisps, as is tradition.',
    client = {
        status = { hunger = 100000 },
        anim = 'eating',
        prop = 'burger',
        usetime = 2500,
        notification = 'You ate a bag of crisps'
    },
},

['flapjack'] = {
    label = 'Flapjack',
    weight = 80,
    stack = true,
    close = true,
    description = 'Oats, butter and golden syrup.',
    client = {
        status = { hunger = 150000 },
        anim = 'eating',
        prop = 'burger',
        usetime = 2500,
        notification = 'You ate a flapjack'
    },
},

['jam_doughnut'] = {
    label = 'Jam Doughnut',
    weight = 75,
    stack = true,
    close = true,
    description = 'Sugar-dusted with a raspberry jam middle.',
    client = {
        status = { hunger = 150000 },
        anim = 'eating',
        prop = { model = 'prop_amb_donut', pos = vec3(0.02, 0.02, -0.02), rot = vec3(0.0, 0.0, 0.0) },
        usetime = 2500,
        notification = 'You ate a jam doughnut'
    },
},

['choc_bar'] = {
    label = 'Chocolate Bar',
    weight = 45,
    stack = true,
    close = true,
    description = 'Milk chocolate, six chunks.',
    client = {
        status = { hunger = 100000 },
        anim = 'eating',
        prop = 'burger',
        usetime = 2000,
        notification = 'You ate a chocolate bar'
    },
},

['noodle_pot'] = {
    label = 'Noodle Pot',
    weight = 90,
    stack = true,
    close = true,
    description = 'Just add boiling water. Chicken flavour, allegedly.',
    client = {
        status = { hunger = 300000 },
        anim = 'eating',
        prop = 'burger',
        usetime = 4000,
        notification = 'You ate a noodle pot'
    },
},

['pot_noodle_sandwich'] = {
    label = 'Pot Noodle Sandwich',
    weight = 250,
    stack = true,
    close = true,
    description = 'A Pot Noodle stuffed between two slices of bread. Surprisingly satisfying.',
    client = {
        status = { hunger = 300000 },
        anim = 'eating',
        prop = 'sandwich',
        usetime = 5000,
        notification = 'You ate a Pot Noodle Sandwich'
    }
}, 


-- Emergency services ID Cards 

['mpd_warrant_card'] = {
    label = 'Warrant Card',
    weight = 50,
    stack = false,
    close = true,
    consume = 0,
    description = 'Midnight Police Department warrant card',
    client = { image = 'mpd_warrant_card.png' },
    server = { export = 'RSVX_EmergencyID.mpd_warrant_card' },
},

['mhs_id_card'] = {
    label = 'MHS Staff ID',
    weight = 20,
    stack = false,
    close = true,
    consume = 0,
    description = 'Midnight Health Service staff identification',
    client = { image = 'mhs_id_card.png' },
    server = { export = 'RSVX_EmergencyID.mhs_id_card' },
},

['mfr_id_card'] = {
    label = 'MFR Service ID',
    weight = 20,
    stack = false,
    close = true,
    consume = 0,
    description = 'Midnight Fire & Rescue service identification',
    client = { image = 'mfr_id_card.png' },
    server = { export = 'RSVX_EmergencyID.mfr_id_card' },
},


-- cHIX SHOP ITEMS 

['cb_raw_chicken'] = {
    label = 'Raw Chicken Fillets',
    weight = 300,
    stack = true,
    close = true,
    client = {
        image = 'cb_raw_chicken.png',
    },
},
['cb_raw_fries'] = {
    label = 'Frozen Fries',
    weight = 250,
    stack = true,
    close = true,
    client = {
        image = 'cb_raw_fries.png',
    },
},
['cb_raw_curlyfries'] = {
    label = 'Frozen Curly Fries',
    weight = 250,
    stack = true,
    close = true,
    client = {
        image = 'cb_raw_curlyfries.png',
    },
},
['cb_raw_nuggets'] = {
    label = 'Frozen Chicken Nuggets',
    weight = 250,
    stack = true,
    close = true,
    client = {
        image = 'cb_raw_nuggets.png',
    },
},
['cb_raw_strips'] = {
    label = 'Frozen Chicken Strips',
    weight = 250,
    stack = true,
    close = true,
    client = {
        image = 'cb_raw_strips.png',
    },
},
['cb_raw_wings'] = {
    label = 'Frozen Chicken Wings',
    weight = 250,
    stack = true,
    close = true,
    client = {
        image = 'cb_raw_wings.png',
    },
},
['cb_raw_popcorn'] = {
    label = 'Frozen Popcorn Chicken',
    weight = 250,
    stack = true,
    close = true,
    client = {
        image = 'cb_raw_popcorn.png',
    },
},
['cb_raw_onionrings'] = {
    label = 'Frozen Onion Rings',
    weight = 200,
    stack = true,
    close = true,
    client = {
        image = 'cb_raw_onionrings.png',
    },
},
['cb_raw_mozzsticks'] = {
    label = 'Frozen Mozzarella Sticks',
    weight = 200,
    stack = true,
    close = true,
    client = {
        image = 'cb_raw_mozzsticks.png',
    },
},
['cb_raw_brownie'] = {
    label = 'Frozen Brownies',
    weight = 150,
    stack = true,
    close = true,
    client = {
        image = 'cb_raw_brownie.png',
    },
},
['cb_raw_applepie'] = {
    label = 'Frozen Apple Pies',
    weight = 150,
    stack = true,
    close = true,
    client = {
        image = 'cb_raw_applepie.png',
    },
},
['cb_raw_cookie'] = {
    label = 'Frozen Cookie Dough',
    weight = 150,
    stack = true,
    close = true,
    client = {
        image = 'cb_raw_cookie.png',
    },
},
['cb_raw_donut'] = {
    label = 'Frozen Donuts',
    weight = 100,
    stack = true,
    close = true,
    client = {
        image = 'cb_raw_donut.png',
    },
},
['cb_raw_buns'] = {
    label = 'Burger Buns',
    weight = 100,
    stack = true,
    close = true,
    client = {
        image = 'cb_raw_buns.png',
    },
},
['cb_raw_lettuce'] = {
    label = 'Lettuce',
    weight = 100,
    stack = true,
    close = true,
    client = {
        image = 'cb_raw_lettuce.png',
    },
},
['cb_raw_tomato'] = {
    label = 'Tomato',
    weight = 100,
    stack = true,
    close = true,
    client = {
        image = 'cb_raw_tomato.png',
    },
},
['cb_raw_cheese'] = {
    label = 'Cheese Block',
    weight = 150,
    stack = true,
    close = true,
    client = {
        image = 'cb_raw_cheese.png',
    },
},
['cb_raw_tortilla'] = {
    label = 'Tortilla Wraps',
    weight = 100,
    stack = true,
    close = true,
    client = {
        image = 'cb_raw_tortilla.png',
    },
},
['cb_raw_spicysauce'] = {
    label = 'Spicy Sauce',
    weight = 100,
    stack = true,
    close = true,
    client = {
        image = 'cb_raw_spicysauce.png',
    },
},
['cb_raw_coleslawmix'] = {
    label = 'Coleslaw Mix',
    weight = 150,
    stack = true,
    close = true,
    client = {
        image = 'cb_raw_coleslawmix.png',
    },
},
['cb_raw_corn'] = {
    label = 'Corn on the Cob',
    weight = 150,
    stack = true,
    close = true,
    client = {
        image = 'cb_raw_corn.png',
    },
},
['cb_raw_icecream'] = {
    label = 'Soft-Serve Mix',
    weight = 200,
    stack = true,
    close = true,
    client = {
        image = 'cb_raw_icecream.png',
    },
},
['cb_raw_chocsyrup'] = {
    label = 'Chocolate Syrup',
    weight = 100,
    stack = true,
    close = true,
    client = {
        image = 'cb_raw_chocsyrup.png',
    },
},
['cb_raw_vanillasyrup'] = {
    label = 'Vanilla Syrup',
    weight = 100,
    stack = true,
    close = true,
    client = {
        image = 'cb_raw_vanillasyrup.png',
    },
},
['cb_raw_strawsyrup'] = {
    label = 'Strawberry Syrup',
    weight = 100,
    stack = true,
    close = true,
    client = {
        image = 'cb_raw_strawsyrup.png',
    },
},

['cb_buns'] = {
    label = 'Burger Bun (Prepped)',
    weight = 100,
    stack = true,
    close = true,
    client = {
        image = 'cb_buns.png',
    },
},
['cb_breadedfillet'] = {
    label = 'Breaded Chicken Fillet',
    weight = 300,
    stack = true,
    close = true,
    client = {
        image = 'cb_breadedfillet.png',
    },
},
['cb_friedfillet'] = {
    label = 'Fried Chicken Fillet',
    weight = 280,
    stack = true,
    close = true,
    client = {
        image = 'cb_friedfillet.png',
    },
},
['cb_lettuce'] = {
    label = 'Lettuce (Prepped)',
    weight = 30,
    stack = true,
    close = true,
    client = {
        image = 'cb_lettuce.png',
    },
},
['cb_tomato'] = {
    label = 'Tomato (Prepped)',
    weight = 30,
    stack = true,
    close = true,
    client = {
        image = 'cb_tomato.png',
    },
},
['cb_cheese'] = {
    label = 'Cheese (Prepped)',
    weight = 40,
    stack = true,
    close = true,
    client = {
        image = 'cb_cheese.png',
    },
},

['cb_chickenburger'] = {
    label = 'Chicken Burger',
    weight = 450,
    stack = true,
    close = true,
    client = {
        image = 'cb_chickenburger.png',
    },
},
['cb_spicychickenburger'] = {
    label = 'Spicy Chicken Burger',
    weight = 450,
    stack = true,
    close = true,
    client = {
        image = 'cb_spicychickenburger.png',
    },
},
['cb_doublechickenburger'] = {
    label = 'Double Chicken Burger',
    weight = 600,
    stack = true,
    close = true,
    client = {
        image = 'cb_doublechickenburger.png',
    },
},
['cb_chickenwrap'] = {
    label = 'Chicken Wrap',
    weight = 400,
    stack = true,
    close = true,
    client = {
        image = 'cb_chickenwrap.png',
    },
},
['cb_spicywrap'] = {
    label = 'Spicy Wrap',
    weight = 400,
    stack = true,
    close = true,
    client = {
        image = 'cb_spicywrap.png',
    },
},

['cb_nuggets'] = {
    label = 'Chicken Nuggets',
    weight = 200,
    stack = true,
    close = true,
    client = {
        image = 'cb_nuggets.png',
    },
},
['cb_strips'] = {
    label = 'Chicken Strips',
    weight = 250,
    stack = true,
    close = true,
    client = {
        image = 'cb_strips.png',
    },
},
['cb_hotwings'] = {
    label = 'Hot Wings',
    weight = 250,
    stack = true,
    close = true,
    client = {
        image = 'cb_hotwings.png',
    },
},
['cb_popcornchicken'] = {
    label = 'Popcorn Chicken',
    weight = 200,
    stack = true,
    close = true,
    client = {
        image = 'cb_popcornchicken.png',
    },
},
['cb_bucket'] = {
    label = 'Chicken Bucket',
    weight = 900,
    stack = true,
    close = true,
    client = {
        image = 'cb_bucket.png',
    },
},

['cb_fries'] = {
    label = 'Regular Fries',
    weight = 200,
    stack = true,
    close = true,
    client = {
        image = 'cb_fries.png',
    },
},
['cb_largefries'] = {
    label = 'Large Fries',
    weight = 300,
    stack = true,
    close = true,
    client = {
        image = 'cb_largefries.png',
    },
},
['cb_curlyfries'] = {
    label = 'Curly Fries',
    weight = 250,
    stack = true,
    close = true,
    client = {
        image = 'cb_curlyfries.png',
    },
},
['cb_loadedfries'] = {
    label = 'Loaded Fries',
    weight = 350,
    stack = true,
    close = true,
    client = {
        image = 'cb_loadedfries.png',
    },
},
['cb_onionrings'] = {
    label = 'Onion Rings',
    weight = 200,
    stack = true,
    close = true,
    client = {
        image = 'cb_onionrings.png',
    },
},
['cb_mozzsticks'] = {
    label = 'Mozzarella Sticks',
    weight = 200,
    stack = true,
    close = true,
    client = {
        image = 'cb_mozzsticks.png',
    },
},
['cb_coleslaw'] = {
    label = 'Coleslaw',
    weight = 150,
    stack = true,
    close = true,
    client = {
        image = 'cb_coleslaw.png',
    },
},
['cb_corn'] = {
    label = 'Corn on the Cob',
    weight = 200,
    stack = true,
    close = true,
    client = {
        image = 'cb_corn.png',
    },
},

['cb_chocsundae'] = {
    label = 'Chocolate Sundae',
    weight = 250,
    stack = true,
    close = true,
    client = {
        image = 'cb_chocsundae.png',
    },
},
['cb_vanillasundae'] = {
    label = 'Vanilla Sundae',
    weight = 250,
    stack = true,
    close = true,
    client = {
        image = 'cb_vanillasundae.png',
    },
},
['cb_strawsundae'] = {
    label = 'Strawberry Sundae',
    weight = 250,
    stack = true,
    close = true,
    client = {
        image = 'cb_strawsundae.png',
    },
},
['cb_brownie'] = {
    label = 'Chocolate Brownie',
    weight = 150,
    stack = true,
    close = true,
    client = {
        image = 'cb_brownie.png',
    },
},
['cb_applepie'] = {
    label = 'Apple Pie',
    weight = 200,
    stack = true,
    close = true,
    client = {
        image = 'cb_applepie.png',
    },
},
['cb_cookie'] = {
    label = 'Chocolate Cookie',
    weight = 80,
    stack = true,
    close = true,
    client = {
        image = 'cb_cookie.png',
    },
},
['cb_donut'] = {
    label = 'Donut',
    weight = 100,
    stack = true,
    close = true,
    client = {
        image = 'cb_donut.png',
    },
},

['cb_cola'] = {
    label = 'Cola',
    weight = 350,
    stack = true,
    close = true,
    client = {
        image = 'cb_cola.png',
    },
},
['cb_dietcola'] = {
    label = 'Diet Cola',
    weight = 350,
    stack = true,
    close = true,
    client = {
        image = 'cb_dietcola.png',
    },
},
['cb_orangepop'] = {
    label = 'Orange Pop',
    weight = 350,
    stack = true,
    close = true,
    client = {
        image = 'cb_orangepop.png',
    },
},
['cb_lemonlime'] = {
    label = 'Lemon Lime',
    weight = 350,
    stack = true,
    close = true,
    client = {
        image = 'cb_lemonlime.png',
    },
},
['cb_cherrysoda'] = {
    label = 'Cherry Soda',
    weight = 350,
    stack = true,
    close = true,
    client = {
        image = 'cb_cherrysoda.png',
    },
},
['cb_rootbeer'] = {
    label = 'Root Beer',
    weight = 350,
    stack = true,
    close = true,
    client = {
        image = 'cb_rootbeer.png',
    },
},
['cb_lemonade'] = {
    label = 'Lemonade',
    weight = 350,
    stack = true,
    close = true,
    client = {
        image = 'cb_lemonade.png',
    },
},
['cb_icedtea'] = {
    label = 'Iced Tea',
    weight = 350,
    stack = true,
    close = true,
    client = {
        image = 'cb_icedtea.png',
    },
},
['cb_orangejuice'] = {
    label = 'Orange Juice',
    weight = 350,
    stack = true,
    close = true,
    client = {
        image = 'cb_orangejuice.png',
    },
},
['cb_applejuice'] = {
    label = 'Apple Juice',
    weight = 350,
    stack = true,
    close = true,
    client = {
        image = 'cb_applejuice.png',
    },
},
['cb_water'] = {
    label = 'Bottled Water',
    weight = 500,
    stack = true,
    close = true,
    client = {
        image = 'cb_water.png',
    },
},

['cb_coffee'] = {
    label = 'Coffee',
    weight = 300,
    stack = true,
    close = true,
    client = {
        image = 'cb_coffee.png',
    },
},
['cb_tea'] = {
    label = 'Tea',
    weight = 300,
    stack = true,
    close = true,
    client = {
        image = 'cb_tea.png',
    },
},
['cb_hotchoc'] = {
    label = 'Hot Chocolate',
    weight = 300,
    stack = true,
    close = true,
    client = {
        image = 'cb_hotchoc.png',
    },
},

['cb_chocshake'] = {
    label = 'Chocolate Milkshake',
    weight = 400,
    stack = true,
    close = true,
    client = {
        image = 'cb_chocshake.png',
    },
},
['cb_vanillashake'] = {
    label = 'Vanilla Milkshake',
    weight = 400,
    stack = true,
    close = true,
    client = {
        image = 'cb_vanillashake.png',
    },
},
['cb_strawshake'] = {
    label = 'Strawberry Milkshake',
    weight = 400,
    stack = true,
    close = true,
    client = {
        image = 'cb_strawshake.png',
    },
},

['cb_chickenburgermeal'] = {
    label = 'Chicken Burger Meal',
    weight = 900,
    stack = true,
    close = true,
    client = {
        image = 'cb_chickenburgermeal.png',
    },
},
['cb_spicychickenburgermeal'] = {
    label = 'Spicy Chicken Burger Meal',
    weight = 900,
    stack = true,
    close = true,
    client = {
        image = 'cb_spicychickenburgermeal.png',
    },
},
['cb_doublechickenburgermeal'] = {
    label = 'Double Chicken Burger Meal',
    weight = 1050,
    stack = true,
    close = true,
    client = {
        image = 'cb_doublechickenburgermeal.png',
    },
},
['cb_chickenwrapmeal'] = {
    label = 'Chicken Wrap Meal',
    weight = 850,
    stack = true,
    close = true,
    client = {
        image = 'cb_chickenwrapmeal.png',
    },
},
['cb_spicywrapmeal'] = {
    label = 'Spicy Wrap Meal',
    weight = 850,
    stack = true,
    close = true,
    client = {
        image = 'cb_spicywrapmeal.png',
    },
},
['cb_bucketmeal'] = {
    label = 'Bucket Meal',
    weight = 1350,
    stack = true,
    close = true,
    client = {
        image = 'cb_bucketmeal.png',
    },
},
['cb_hotwingsmeal'] = {
    label = 'Hot Wings Meal',
    weight = 700,
    stack = true,
    close = true,
    client = {
        image = 'cb_hotwingsmeal.png',
    },
},
['cb_stripsmeal'] = {
    label = 'Chicken Strips Meal',
    weight = 700,
    stack = true,
    close = true,
    client = {
        image = 'cb_stripsmeal.png',
    },
},
['cb_nuggetsmeal'] = {
    label = 'Nuggets Meal',
    weight = 650,
    stack = true,
    close = true,
    client = {
        image = 'cb_nuggetsmeal.png',
    },
},


-- HOUSE ROBBERY

	['ring'] = {
		label = 'Ring',
		description = "A stunning diamond ring!",
		weight = 50,
		stack = true
	},

	['bracelet'] = {
		label = 'Bracelet',
		description = "A wonderful bracelet",
		weight = 100,
		stack = true
	},

	['watch'] = {
		label = 'Expensive watch',
		description = "A luxurious watch",
		weight = 200,
		stack = true
	},

	['house_hacking_device'] = {
		label = 'Hacking device',
		description = "Hacking device, this might be good for hacking alarms?",
		weight = 200,
		stack = false
	},

    ['house_lockpick'] = {
		label = 'Lockpick',
		description = "Lockpick, this might be good for lockpicking properties?",
		weight = 200,
		stack = false
	},

	['monitor'] = {
		label = 'Monitor',
		description = "An used monitor",
		weight = 750,
		stack = true
	},

	['keyboard'] = {
		label = 'Keyboard',
		description = "An used keyboard",
		weight = 300,
		stack = true
	},

	['stolencomputer'] = {
		label = 'Computer',
		description = "An used computer",
		weight = 1000,
		stack = false
	},

	['bong'] = {
		label = 'Bong',
		weight = 200,
		stack = true
	},

	['stolenmicrowave'] = {
		label = 'Microwave',
		weight = 1000,
		stack = false
	},

    ['stolentv'] = {
		label = 'Tv',
		weight = 1000,
		stack = false
	},

    ['rolex'] = {
		label = 'Rolex',
		weight = 100,
		stack = true
	},

    ['stolenmusic'] = {
		label = 'Sound system',
		weight = 1000,
		stack = false
	},

    ['necklace'] = {
		label = 'Necklace',
		weight = 100,
		stack = true
	},

    ['camera'] = {
		label = 'Camera',
		weight = 100,
		stack = true
	},

    ['trophy'] = {
		label = 'Trophy',
		weight = 300,
		stack = false
	},

    ['gold_chain'] = {
		label = 'Gold chain',
		weight = 300,
		stack = true
	},

    ['psp'] = {
		label = 'PSP',
		weight = 100,
		stack = true
	},

    ['stolencoffee'] = {
		label = 'Coffee machine',
		weight = 1000,
		stack = false
	},

    ['radio'] = {
		label = 'Radio',
		weight = 150,
		stack = true
	},

    ['matryoshka'] = {
		label = 'Matryoshka',
		weight = 100,
		stack = true
	},

    ['phone'] = {
		label = 'Mobile phone',
		weight = 100,
		stack = true
	},

    ['goldbar'] = {
		label = 'Goldbar',
		weight = 500,
		stack = true
	},
    
    ['ruby_necklace'] = {
		label = 'Ruby necklace',
		weight = 100,
		stack = true
	},

    ['pogo'] = {
		label = 'Pogo',
		weight = 500,
		stack = true
	},

    ['weed_seed'] = {
		label = 'Weed seed',
		weight = 100,
		stack = true
	},

    ['weed_joint'] = {
		label = 'Weed joint',
		weight = 100,
		stack = true
	},

    ['clothe'] = {
		label = 'Clothe',
		weight = 100,
		stack = true
	},

    ['coke_bag'] = {
		label = 'Coke bag',
		weight = 100,
		stack = true
	},

    ['meth'] = {
		label = 'Meth',
		weight = 100,
		stack = true
	},

    ['meth_brick'] = {
		label = 'Meth brick',
		weight = 500,
		stack = true
	},

    ['black_money'] = {
		label = 'Dirty money',
		weight = 0,
		stack = true
	},

    ['water'] = {
		label = 'Water bottle',
		weight = 100,
		stack = true
	},

    ['burger'] = {
		label = 'Burger',
		weight = 100,
		stack = true
	},

    ['painting'] = {
		label = 'Painting',
		weight = 300,
		stack = false
	},

    ['stolenlamp'] = {
		label = 'Lamp',
		weight = 300,
		stack = false
	},

-- BURGER SHOT

['bs_heartstopper'] = {
        label = 'Heartstopper Burger', weight = 400, stack = true, close = true,
        description = 'Double patty, double cheese, lettuce, tomato & pickles.',
    },
    ['bs_bleeder'] = {
        label = 'Bleeder Burger', weight = 350, stack = true, close = true,
        description = 'The classic. Single patty, cheese & sauce.',
    },
    ['bs_torpedo'] = {
        label = 'Torpedo Burger', weight = 500, stack = true, close = true,
        description = 'Triple cheese, double patty, sliced bacon.',
    },
    ['bs_fries'] = {
        label = 'Fries', weight = 200, stack = true, close = true,
        description = 'Crispy golden fries.',
    },
    ['bs_nuggets'] = {
        label = 'Nuggets (10pc)', weight = 300, stack = true, close = true,
        description = '10 crispy chicken nuggets.',
    },
    ['bs_onion_rings'] = {
        label = 'Onion Rings', weight = 200, stack = true, close = true,
        description = 'Beer-battered crispy onion rings.',
    },
    ['bs_chicken_wrap'] = {
        label = 'Chicken Wrap', weight = 300, stack = true, close = true,
        description = 'Grilled chicken, lettuce & sauce in a soft tortilla.',
    },
    ['bs_cola_small'] = {
        label = 'Cola (Small)', weight = 200, stack = true, close = true,
        description = 'BurgerShot Cola — small.',
    },
    ['bs_cola_medium'] = {
        label = 'Cola (Medium)', weight = 300, stack = true, close = true,
        description = 'BurgerShot Cola — medium.',
    },
    ['bs_cola_large'] = {
        label = 'Cola (Large)', weight = 400, stack = true, close = true,
        description = 'BurgerShot Cola — large.',
    },
    ['bs_heartstopper_meal'] = {
        label = 'Heartstopper Meal', weight = 900, stack = true, close = true,
        description = 'Heartstopper Burger + Fries + Cola (Large).',
    },
    ['bs_bleeder_meal'] = {
        label = 'Bleeder Meal', weight = 850, stack = true, close = true,
        description = 'Bleeder Burger + Fries + Cola (Large).',
    },
    ['bs_torpedo_meal'] = {
        label = 'Torpedo Meal', weight = 1000, stack = true, close = true,
        description = 'Torpedo Burger + Fries + Cola (Large).',
    },


    ['bs_burger_bun']      = { label='Burger Bun',         weight=100,  stack=true, close=false, description='Sesame seed burger bun — slice before use.' },
    ['bs_raw_patty']       = { label='Raw Beef Patty',     weight=200,  stack=true, close=false, description='Uncooked beef patty.' },
    ['bs_cheese']          = { label='Cheese Slice',       weight=30,   stack=true, close=false, description='American cheese slice.' },
    ['bs_lettuce']         = { label='Lettuce',            weight=40,   stack=true, close=false, description='Iceberg lettuce — chop before use.' },
    ['bs_tomato']          = { label='Tomato',             weight=60,   stack=true, close=false, description='Beef tomato — slice before use.' },
    ['bs_onion']           = { label='Onion',              weight=50,   stack=true, close=false, description='White onion — slice before use.' },
    ['bs_bacon']           = { label='Bacon Rashers',      weight=80,   stack=true, close=false, description='Smoked bacon — slice before use.' },
    ['bs_pickles']         = { label='Pickles',            weight=30,   stack=true, close=false, description='Dill pickles — slice before use.' },
    ['bs_sauce']           = { label='Burger Sauce',       weight=40,   stack=true, close=false, description='BurgerShot secret sauce.' },
    ['bs_tortilla']        = { label='Tortilla Wrap',      weight=60,   stack=true, close=false, description='Soft flour tortilla.' },
    ['bs_chicken_fillet']  = { label='Chicken Fillet',     weight=180,  stack=true, close=false, description='Raw chicken fillet.' },
    ['bs_potato']          = { label='Potato',             weight=150,  stack=true, close=false, description='Raw potato — slice into raw fries.' },
    ['bs_cooked_patty']    = { label='Cooked Beef Patty',  weight=180,  stack=true, close=false, description='Freshly grilled beef patty, ready for assembly.' },
    ['bs_nuggets_frozen']  = { label='Frozen Nuggets',     weight=250,  stack=true, close=false, description='Frozen nuggets — fry before serving.' },


    ['bs_sliced_bun']      = { label='Sliced Burger Bun',  weight=90,   stack=true, close=false, description='Sliced and ready.' },
    ['bs_sliced_tomato']   = { label='Sliced Tomatoes',    weight=50,   stack=true, close=false, description='Freshly sliced tomatoes.' },
    ['bs_lettuce_leaves']  = { label='Lettuce Leaves',     weight=30,   stack=true, close=false, description='Prepared lettuce leaves.' },
    ['bs_sliced_onion']    = { label='Sliced Onion',       weight=40,   stack=true, close=false, description='Freshly sliced onion.' },
    ['bs_sliced_pickles']  = { label='Sliced Pickles',     weight=25,   stack=true, close=false, description='Sliced dill pickles.' },
    ['bs_sliced_bacon']    = { label='Sliced Bacon',       weight=60,   stack=true, close=false, description='Sliced smoked bacon.' },
    ['bs_raw_fries']       = { label='Raw Fries',          weight=130,  stack=true, close=false, description='Sliced potato ready for frying.' },


    ['bs_latte'] = {
        label = 'Latte', weight = 250, stack = true, close = true,
        description = 'Smooth espresso with steamed milk.',
    },
    ['bs_cappuccino'] = {
        label = 'Cappuccino', weight = 250, stack = true, close = true,
        description = 'Rich espresso topped with frothy milk.',
    },
    ['bs_hot_chocolate'] = {
        label = 'Hot Chocolate', weight = 300, stack = true, close = true,
        description = 'Creamy hot chocolate — a BurgerShot favourite.',
    },
    ['bs_espresso'] = {
        label = 'Espresso', weight = 150, stack = true, close = true,
        description = 'Strong single shot of espresso.',
    },
    ['bs_tea'] = {
        label = 'Tea', weight = 250, stack = true, close = true,
        description = 'Classic builder\'s tea. Milk, two sugars.',
    },


    ['bs_slushie_blue']  = { label='Blue Raspberry Slushie', weight=300, stack=true, close=true, description='Ice cold blue raspberry slushie.' },
    ['bs_slushie_red']   = { label='Strawberry Slushie',     weight=300, stack=true, close=true, description='Ice cold strawberry slushie.' },
    ['bs_slushie_green'] = { label='Lime Slushie',           weight=300, stack=true, close=true, description='Ice cold lime slushie.' },


    ['bs_milkshake_choc']  = { label='Chocolate Milkshake',  weight=400, stack=true, close=true, description='Thick creamy chocolate milkshake.' },
    ['bs_milkshake_straw'] = { label='Strawberry Milkshake', weight=400, stack=true, close=true, description='Thick creamy strawberry milkshake.' },
    ['bs_milkshake_van']   = { label='Vanilla Milkshake',    weight=400, stack=true, close=true, description='Thick creamy vanilla milkshake.' },


    ['bs_orange_juice'] = { label='Orange Juice', weight=250, stack=true, close=true, description='Fresh squeezed orange juice.' },
    ['bs_apple_juice']  = { label='Apple Juice',  weight=250, stack=true, close=true, description='Fresh apple juice.' },
    ['bs_lemonade']     = { label='Lemonade',     weight=250, stack=true, close=true, description='Freshly squeezed lemonade.' },
    ['bs_water']        = { label='Water',        weight=200, stack=true, close=true, description='Ice cold water.' },


    ['bs_milk']              = { label='Milk',              weight=300,  stack=true, close=false, description='Fresh milk for milkshakes.' },
    ['bs_ice']               = { label='Ice',               weight=100,  stack=true, close=false, description='Crushed ice for drinks.' },
    ['bs_syrup_blue']        = { label='Blue Raspberry Syrup', weight=150, stack=true, close=false, description='Blue raspberry flavour syrup.' },
    ['bs_syrup_red']         = { label='Strawberry Syrup',  weight=150,  stack=true, close=false, description='Strawberry flavour syrup.' },
    ['bs_syrup_green']       = { label='Lime Syrup',        weight=150,  stack=true, close=false, description='Lime flavour syrup.' },
    ['bs_chocolate_mix']     = { label='Chocolate Mix',     weight=200,  stack=true, close=false, description='Chocolate milkshake powder mix.' },
    ['bs_strawberry_mix']    = { label='Strawberry Mix',    weight=200,  stack=true, close=false, description='Strawberry milkshake powder mix.' },
    ['bs_vanilla_mix']       = { label='Vanilla Mix',       weight=200,  stack=true, close=false, description='Vanilla milkshake powder mix.' },

-- CHIP SHOP

['fs_cod'] = {
        label = 'Cod', weight = 350, stack = true, close = true, consume = 1,
        description = 'Fresh cod in crispy golden batter',
        client = { image = 'fs_cod.png' },
    },
    ['fs_haddock'] = {
        label = 'Haddock', weight = 350, stack = true, close = true, consume = 1,
        description = 'Fresh haddock in crispy golden batter',
        client = { image = 'fs_haddock.png' },
    },
    ['fs_plaice'] = {
        label = 'Plaice', weight = 300, stack = true, close = true, consume = 1,
        description = 'Fresh plaice in crispy golden batter',
        client = { image = 'fs_plaice.png' },
    },
    ['fs_scampi'] = {
        label = 'Scampi', weight = 280, stack = true, close = true, consume = 1,
        description = 'Breaded wholetail scampi',
        client = { image = 'fs_scampi.png' },
    },
    ['fs_fishcake'] = {
        label = 'Fishcake', weight = 180, stack = true, close = true, consume = 1,
        description = 'Battered potato & fish cake',
        client = { image = 'fs_fishcake.png' },
    },


    ['fs_chips'] = {
        label = 'Chips', weight = 250, stack = true, close = true, consume = 1,
        description = 'Crispy golden chips',
        client = { image = 'fs_chips.png' },
    },
    ['fs_largechips'] = {
        label = 'Large Chips', weight = 400, stack = true, close = true, consume = 1,
        description = 'An extra big portion of crispy chips',
        client = { image = 'fs_largechips.png' },
    },
    ['fs_chipbutty'] = {
        label = 'Chip Butty', weight = 320, stack = true, close = true, consume = 1,
        description = 'Buttered bread roll stuffed with chips',
        client = { image = 'fs_chipbutty.png' },
    },
    ['fs_jumbosausage'] = {
        label = 'Jumbo Sausage', weight = 220, stack = true, close = true, consume = 1,
        description = 'A large grilled pork sausage',
        client = { image = 'fs_jumbosausage.png' },
    },
    ['fs_batteredsausage'] = {
        label = 'Battered Sausage', weight = 220, stack = true, close = true, consume = 1,
        description = 'Sausage fried in crispy golden batter',
        client = { image = 'fs_batteredsausage.png' },
    },
    ['fs_saveloy'] = {
        label = 'Saveloy', weight = 220, stack = true, close = true, consume = 1,
        description = 'A classic bright red chip shop sausage',
        client = { image = 'fs_saveloy.png' },
    },


    ['fs_steakpie'] = {
        label = 'Steak Pie', weight = 300, stack = true, close = true, consume = 1,
        description = 'Steak in rich gravy, wrapped in pastry',
        client = { image = 'fs_steakpie.png' },
    },
    ['fs_chickenmushroompie'] = {
        label = 'Chicken & Mushroom Pie', weight = 300, stack = true, close = true, consume = 1,
        description = 'Chicken & mushroom in a creamy pastry',
        client = { image = 'fs_chickenmushroompie.png' },
    },
    ['fs_cheeseonionpie'] = {
        label = 'Cheese & Onion Pie', weight = 280, stack = true, close = true, consume = 1,
        description = 'Cheese & onion baked in pastry',
        client = { image = 'fs_cheeseonionpie.png' },
    },


    ['fs_chickennuggets'] = {
        label = 'Chicken Nuggets', weight = 220, stack = true, close = true, consume = 1,
        description = 'Crispy fried chicken nuggets (6pc)',
        client = { image = 'fs_chickennuggets.png' },
    },
    ['fs_chickenstrips'] = {
        label = 'Chicken Strips', weight = 250, stack = true, close = true, consume = 1,
        description = 'Crispy fried chicken strips',
        client = { image = 'fs_chickenstrips.png' },
    },


    ['fs_cola'] = {
        label = 'Cola', weight = 350, stack = true, close = true, consume = 1,
        description = 'Ice cold cola',
        client = { image = 'fs_cola.png' },
    },
    ['fs_orangepop'] = {
        label = 'Orange Pop', weight = 350, stack = true, close = true, consume = 1,
        description = 'Fizzy orange soda',
        client = { image = 'fs_orangepop.png' },
    },
    ['fs_lemonade'] = {
        label = 'Lemonade', weight = 350, stack = true, close = true, consume = 1,
        description = 'Freshly poured lemonade',
        client = { image = 'fs_lemonade.png' },
    },
    ['fs_water'] = {
        label = 'Water', weight = 500, stack = true, close = true, consume = 1,
        description = 'Ice cold water',
        client = { image = 'fs_water.png' },
    },
    ['fs_orangejuice'] = {
        label = 'Orange Juice', weight = 350, stack = true, close = true, consume = 1,
        description = 'Fresh squeezed orange juice',
        client = { image = 'fs_orangejuice.png' },
    },
    ['fs_applejuice'] = {
        label = 'Apple Juice', weight = 350, stack = true, close = true, consume = 1,
        description = 'Fresh apple juice',
        client = { image = 'fs_applejuice.png' },
    },


    ['fs_tea'] = {
        label = 'Tea', weight = 300, stack = true, close = true, consume = 1,
        description = 'Classic tea with milk',
        client = { image = 'fs_tea.png' },
    },
    ['fs_coffee'] = {
        label = 'Coffee', weight = 300, stack = true, close = true, consume = 1,
        description = 'Black filter coffee',
        client = { image = 'fs_coffee.png' },
    },
    ['fs_whitecoffee'] = {
        label = 'White Coffee', weight = 300, stack = true, close = true, consume = 1,
        description = 'Filter coffee with milk',
        client = { image = 'fs_whitecoffee.png' },
    },
    ['fs_hotchocolate'] = {
        label = 'Hot Chocolate', weight = 320, stack = true, close = true, consume = 1,
        description = 'Creamy hot chocolate',
        client = { image = 'fs_hotchocolate.png' },
    },


    ['fs_codmeal'] = {
        label = 'Cod Meal', weight = 550, stack = true, close = true, consume = 1,
        description = 'Cod, chips & your choice of extra',
        client = { image = 'fs_codmeal.png' },
    },
    ['fs_haddockmeal'] = {
        label = 'Haddock Meal', weight = 550, stack = true, close = true, consume = 1,
        description = 'Haddock, chips & your choice of extra',
        client = { image = 'fs_haddockmeal.png' },
    },
    ['fs_plaicemeal'] = {
        label = 'Plaice Meal', weight = 500, stack = true, close = true, consume = 1,
        description = 'Plaice, chips & your choice of extra',
        client = { image = 'fs_plaicemeal.png' },
    },
    ['fs_scampimeal'] = {
        label = 'Scampi Meal', weight = 480, stack = true, close = true, consume = 1,
        description = 'Scampi, chips & your choice of extra',
        client = { image = 'fs_scampimeal.png' },
    },
    ['fs_steakpiemeal'] = {
        label = 'Steak Pie Meal', weight = 500, stack = true, close = true, consume = 1,
        description = 'Steak pie, chips & your choice of extra',
        client = { image = 'fs_steakpiemeal.png' },
    },
    ['fs_chickenmushroompiemeal'] = {
        label = 'Chicken & Mushroom Pie Meal', weight = 500, stack = true, close = true, consume = 1,
        description = 'Chicken & mushroom pie, chips & your choice of extra',
        client = { image = 'fs_chickenmushroompiemeal.png' },
    },
    ['fs_cheeseonionpiemeal'] = {
        label = 'Cheese & Onion Pie Meal', weight = 480, stack = true, close = true, consume = 1,
        description = 'Cheese & onion pie, chips & your choice of extra',
        client = { image = 'fs_cheeseonionpiemeal.png' },
    },
    ['fs_jumbosausagemeal'] = {
        label = 'Jumbo Sausage Meal', weight = 450, stack = true, close = true, consume = 1,
        description = 'Jumbo sausage, chips & your choice of extra',
        client = { image = 'fs_jumbosausagemeal.png' },
    },
    ['fs_batteredsausagemeal'] = {
        label = 'Battered Sausage Meal', weight = 450, stack = true, close = true, consume = 1,
        description = 'Battered sausage, chips & your choice of extra',
        client = { image = 'fs_batteredsausagemeal.png' },
    },

    ['fs_mushypeas'] = {
        label = 'Mushy Peas', weight = 150, stack = true, close = true, consume = 1,
        description = 'A tub of mushy peas',
        client = { image = 'fs_mushypeas.png' },
    },
    ['fs_currysauce'] = {
        label = 'Curry Sauce', weight = 150, stack = true, close = true, consume = 1,
        description = 'A tub of curry sauce',
        client = { image = 'fs_currysauce.png' },
    },
    ['fs_gravy'] = {
        label = 'Gravy', weight = 150, stack = true, close = true, consume = 1,
        description = 'A tub of gravy',
        client = { image = 'fs_gravy.png' },
    },
    ['fs_bakedbeans'] = {
        label = 'Baked Beans', weight = 150, stack = true, close = true, consume = 1,
        description = 'A tub of baked beans',
        client = { image = 'fs_bakedbeans.png' },
    },
    ['fs_pickledonion'] = {
        label = 'Pickled Onion', weight = 80, stack = true, close = true, consume = 1,
        description = 'A jar of pickled onions',
    },
    ['fs_pickledegg'] = {
        label = 'Pickled Egg', weight = 100, stack = true, close = true, consume = 1,
        description = 'A pickled egg',
        client = { image = 'fs_pickledegg.png' },
    },

    ['fs_raw_cod'] = {
        label = 'Raw Cod', weight = 300, stack = true, close = true,
        description = 'Fresh cod fillet, ready for the fryer',
    },
    ['fs_raw_haddock'] = {
        label = 'Raw Haddock', weight = 300, stack = true, close = true,
        description = 'Fresh haddock fillet, ready for the fryer',
    },
    ['fs_raw_plaice'] = {
        label = 'Raw Plaice', weight = 260, stack = true, close = true,
        description = 'Fresh plaice fillet, ready for the fryer',
    },
    ['fs_raw_scampi'] = {
        label = 'Raw Scampi', weight = 240, stack = true, close = true,
        description = 'Breaded wholetail scampi, ready for the fryer',
    },
    ['fs_raw_fishcake'] = {
        label = 'Raw Fishcake', weight = 150, stack = true, close = true,
        description = 'Uncooked fishcake, ready for the fryer',
    },
    ['fs_raw_chips'] = {
        label = 'Raw Chips', weight = 220, stack = true, close = true,
        description = 'Sliced raw potato, ready for the fryer',
    },
    ['fs_raw_jumbosausage'] = {
        label = 'Raw Jumbo Sausage', weight = 200, stack = true, close = true,
        description = 'Uncooked jumbo pork sausage',
    },
    ['fs_raw_sausage'] = {
        label = 'Raw Sausage', weight = 150, stack = true, close = true,
        description = 'Uncooked sausage, ready to batter & fry',
    },
    ['fs_raw_saveloy'] = {
        label = 'Raw Saveloy', weight = 200, stack = true, close = true,
        description = 'Uncooked saveloy, ready for the fryer',
    },
    ['fs_raw_nuggets'] = {
        label = 'Frozen Chicken Nuggets', weight = 180, stack = true, close = true,
        description = 'Frozen chicken nuggets, ready for the fryer',
    },
    ['fs_raw_strips'] = {
        label = 'Frozen Chicken Strips', weight = 200, stack = true, close = true,
        description = 'Frozen chicken strips, ready for the fryer',
    },
    ['fs_raw_steakpie'] = {
        label = 'Frozen Steak Pie', weight = 260, stack = true, close = true,
        description = 'Frozen steak pie, ready for the pie warmer',
    },
    ['fs_raw_chickenmushroompie'] = {
        label = 'Frozen Chicken & Mushroom Pie', weight = 260, stack = true, close = true,
        description = 'Frozen chicken & mushroom pie, ready for the pie warmer',
    },
    ['fs_raw_cheeseonionpie'] = {
        label = 'Frozen Cheese & Onion Pie', weight = 240, stack = true, close = true,
        description = 'Frozen cheese & onion pie, ready for the pie warmer',
    },
    ['fs_potato'] = {
        label = 'Potatoes', weight = 200, stack = true, close = true,
        description = 'Raw potatoes — slice at the prep station',
    },
    ['fs_bread_roll'] = {
        label = 'Bread Roll', weight = 100, stack = true, close = true,
        description = 'Soft bread roll for a chip butty',
    },
    ['fs_butter'] = {
        label = 'Butter', weight = 80, stack = true, close = true,
        description = 'A tub of butter',
    },
    ['fs_buttered_bread_roll'] = {
        label = 'Buttered Bread Roll', weight = 100, stack = true, close = true,
        description = 'Buttered at the prep station, ready for a chip butty',
        client = { image = 'fs_bread_roll.png' },
    },

    ['fs_gravygranules'] = {
        label = 'Gravy Granules', weight = 200, stack = true, close = true,
        description = 'Cook at the Hob to make gravy',
    },
    ['fs_currygranules'] = {
        label = 'Curry Granules', weight = 200, stack = true, close = true,
        description = 'Cook at the Hob to make curry sauce',
    },
    ['fs_mushypeastin'] = {
        label = 'Tin of Mushy Peas', weight = 300, stack = true, close = true,
        description = 'Cook at the Hob — makes 3 portions',
    },
    ['fs_bakedbeanstin'] = {
        label = 'Tin of Baked Beans', weight = 300, stack = true, close = true,
        description = 'Cook at the Hob — makes 3 portions',
    },

-- PUB JOB 
    
    ['rc_piemash'] = {
        label = 'Pie & Mash', weight = 450, stack = true, close = true,
        description = 'Steak & ale pie with creamy mash, garden peas & rich gravy',
        client = { image = 'rc_piemash.png' },
    },
    ['rc_fishchips'] = {
        label = 'Fish & Chips', weight = 480, stack = true, close = true,
        description = 'Beer-battered fish fillet with chunky chips & mushy peas',
        client = { image = 'rc_fishchips.png' },
    },
    ['rc_sundayroast'] = {
        label = 'Sunday Roast', weight = 600, stack = true, close = true,
        description = 'Roast beef, Yorkshire pudding, roast potatoes, veg & gravy',
        client = { image = 'rc_sundayroast.png' },
    },
    ['rc_ploughmans'] = {
        label = "Ploughman's Lunch", weight = 400, stack = true, close = true,
        description = 'Cheddar, ham, crusty bread, pickle & pickled onion',
        client = { image = 'rc_ploughmans.png' },
    },
    ['rc_bangersmash'] = {
        label = 'Bangers & Mash', weight = 420, stack = true, close = true,
        description = 'Pork sausages, creamy mash & onion gravy',
        client = { image = 'rc_bangersmash.png' },
    },

    ['rc_scampi'] = {
        label = 'Scampi (6pc)', weight = 220, stack = true, close = true,
        description = 'Breaded scampi tails, golden fried',
        client = { image = 'rc_scampi.png' },
    },
    ['rc_fishgoujons'] = {
        label = 'Fish Goujons', weight = 220, stack = true, close = true,
        description = 'Crispy breaded fish goujons',
        client = { image = 'rc_fishgoujons.png' },
    },
    ['rc_buffalowings'] = {
        label = 'Buffalo Wings', weight = 200, stack = true, close = true,
        description = 'Spicy fried chicken wings tossed in buffalo sauce',
        client = { image = 'rc_buffalowings.png' },
    },
    ['rc_cornishpasty'] = {
        label = 'Cornish Pasty', weight = 180, stack = true, close = true,
        description = 'Flaky pastry filled with seasoned steak & veg',
        client = { image = 'rc_cornishpasty.png' },
    },
    ['rc_sharingplatter'] = {
        label = "Fisherman's Sharing Platter", weight = 650, stack = true, close = true,
        description = 'Scampi, fish goujons, buffalo wings & a Cornish pasty',
        client = { image = 'rc_sharingplatter.png' },
    },

    ['rc_chips'] = {
        label = 'Chips', weight = 150, stack = true, close = true,
        description = 'Crispy golden chips',
        client = { image = 'rc_chips.png' },
    },
    ['rc_largechips'] = {
        label = 'Large Chips', weight = 220, stack = true, close = true,
        description = 'An extra big portion of crispy chips',
        client = { image = 'rc_largechips.png' },
    },
    ['rc_curlyfries'] = {
        label = 'Curly Fries', weight = 180, stack = true, close = true,
        description = 'Seasoned crispy curly fries',
        client = { image = 'rc_curlyfries.png' },
    },
    ['rc_cheesychips'] = {
        label = 'Cheesy Chips', weight = 200, stack = true, close = true,
        description = 'Chips topped with melted cheese',
        client = { image = 'rc_cheesychips.png' },
    },
    ['rc_onionrings'] = {
        label = 'Onion Rings', weight = 150, stack = true, close = true,
        description = 'Crispy battered onion rings',
        client = { image = 'rc_onionrings.png' },
    },
    ['rc_scotchegg'] = {
        label = 'Scotch Egg', weight = 120, stack = true, close = true,
        description = 'Boiled egg wrapped in sausage meat, breaded & fried',
        client = { image = 'rc_scotchegg.png' },
    },
    ['rc_mushypeas'] = {
        label = 'Mushy Peas', weight = 120, stack = true, close = true,
        description = 'Traditional mushy peas',
        client = { image = 'rc_mushypeas.png' },
    },
    ['rc_porkscratchings'] = {
        label = 'Pork Scratchings', weight = 60, stack = true, close = true,
        description = 'Crunchy salted pork scratchings',
        client = { image = 'rc_porkscratchings.png' },
    },

    ['rc_stickytoffeepudding'] = {
        label = 'Sticky Toffee Pudding', weight = 180, stack = true, close = true,
        description = 'Warm sponge pudding with toffee sauce',
        client = { image = 'rc_stickytoffeepudding.png' },
    },
    ['rc_spotteddick'] = {
        label = 'Spotted Dick', weight = 180, stack = true, close = true,
        description = 'Traditional suet pudding with custard',
        client = { image = 'rc_spotteddick.png' },
    },
    ['rc_jamrolypoly'] = {
        label = 'Jam Roly-Poly', weight = 180, stack = true, close = true,
        description = 'Steamed sponge pudding with jam, served with custard',
        client = { image = 'rc_jamrolypoly.png' },
    },
    ['rc_applecrumble'] = {
        label = 'Apple Crumble', weight = 180, stack = true, close = true,
        description = 'Warm apple crumble with custard',
        client = { image = 'rc_applecrumble.png' },
    },
    ['rc_applepie'] = {
        label = 'Apple Pie', weight = 180, stack = true, close = true,
        description = 'Warm apple pie in flaky pastry',
        client = { image = 'rc_applepie.png' },
    },
    ['rc_cheesecake'] = {
        label = 'Cheesecake', weight = 150, stack = true, close = true,
        description = 'Rich baked cheesecake slice',
        client = { image = 'rc_cheesecake.png' },
    },
    ['rc_jamdoughnut'] = {
        label = 'Jam Doughnut', weight = 100, stack = true, close = true,
        description = 'Sugared doughnut filled with jam',
        client = { image = 'rc_jamdoughnut.png' },
    },

    ['rc_cola'] = {
        label = 'Cola', weight = 350, stack = true, close = true,
        description = 'Ice cold cola',
        client = { image = 'rc_cola.png' },
    },
    ['rc_dietcola'] = {
        label = 'Diet Cola', weight = 350, stack = true, close = true,
        description = 'Ice cold diet cola',
        client = { image = 'rc_dietcola.png' },
    },
    ['rc_orangefizz'] = {
        label = 'Orange Fizz', weight = 350, stack = true, close = true,
        description = 'Fizzy orange soda',
        client = { image = 'rc_orangefizz.png' },
    },
    ['rc_bitterlemon'] = {
        label = 'Bitter Lemon', weight = 350, stack = true, close = true,
        description = 'Crisp fizzy bitter lemon',
        client = { image = 'rc_bitterlemon.png' },
    },
    ['rc_dandelionburdock'] = {
        label = 'Dandelion & Burdock', weight = 350, stack = true, close = true,
        description = 'Classic sweet fizzy dandelion & burdock',
        client = { image = 'rc_dandelionburdock.png' },
    },
    ['rc_gingerbeer'] = {
        label = 'Ginger Beer', weight = 350, stack = true, close = true,
        description = 'Classic fizzy ginger beer',
        client = { image = 'rc_gingerbeer.png' },
    },
    ['rc_lemonade'] = {
        label = 'Lemonade', weight = 350, stack = true, close = true,
        description = 'Freshly poured lemonade',
        client = { image = 'rc_lemonade.png' },
    },
    ['rc_icedtea'] = {
        label = 'Iced Tea', weight = 350, stack = true, close = true,
        description = 'Chilled sweet iced tea',
        client = { image = 'rc_icedtea.png' },
    },
    ['rc_orangejuice'] = {
        label = 'Orange Juice', weight = 350, stack = true, close = true,
        description = 'Fresh squeezed orange juice',
        client = { image = 'rc_orangejuice.png' },
    },
    ['rc_applejuice'] = {
        label = 'Apple Juice', weight = 350, stack = true, close = true,
        description = 'Fresh apple juice',
        client = { image = 'rc_applejuice.png' },
    },
    ['rc_water'] = {
        label = 'Bottled Water', weight = 350, stack = true, close = true,
        description = 'Ice cold bottled water',
        client = { image = 'rc_water.png' },
    },
    ['rc_coffee'] = {
        label = 'Coffee', weight = 250, stack = true, close = true,
        description = 'Freshly brewed coffee',
        client = { image = 'rc_coffee.png' },
    },
    ['rc_tea'] = {
        label = 'Tea', weight = 250, stack = true, close = true,
        description = 'Classic tea with milk',
        client = { image = 'rc_tea.png' },
    },
    ['rc_hotchoc'] = {
        label = 'Hot Chocolate', weight = 250, stack = true, close = true,
        description = 'Creamy hot chocolate',
        client = { image = 'rc_hotchoc.png' },
    },

    ['rc_houseale'] = {
        label = 'House Ale', weight = 550, stack = true, close = true,
        description = "A pint of the pub's own house ale",
        client = { image = 'rc_houseale.png' },
    },
    ['rc_lager'] = {
        label = 'Lager', weight = 550, stack = true, close = true,
        description = 'A pint of cold lager',
        client = { image = 'rc_lager.png' },
    },
    ['rc_cider'] = {
        label = 'Cider', weight = 550, stack = true, close = true,
        description = 'A pint of crisp cider',
        client = { image = 'rc_cider.png' },
    },
    ['rc_stout'] = {
        label = 'Stout', weight = 550, stack = true, close = true,
        description = 'A pint of rich, creamy stout',
        client = { image = 'rc_stout.png' },
    },
    ['rc_paleale'] = {
        label = 'Pale Ale', weight = 550, stack = true, close = true,
        description = 'A pint of hoppy pale ale',
        client = { image = 'rc_paleale.png' },
    },
    ['rc_ipa'] = {
        label = 'IPA', weight = 550, stack = true, close = true,
        description = 'A pint of citrusy India Pale Ale',
        client = { image = 'rc_ipa.png' },
    },
    ['rc_redwine'] = {
        label = 'Red Wine', weight = 175, stack = true, close = true,
        description = 'A glass of house red wine',
        client = { image = 'rc_redwine.png' },
    },
    ['rc_whitewine'] = {
        label = 'White Wine', weight = 175, stack = true, close = true,
        description = 'A glass of house white wine',
        client = { image = 'rc_whitewine.png' },
    },
    ['rc_prosecco'] = {
        label = 'Prosecco', weight = 175, stack = true, close = true,
        description = 'A glass of chilled prosecco',
        client = { image = 'rc_prosecco.png' },
    },
    ['rc_whisky'] = {
        label = 'Whisky', weight = 35, stack = true, close = true,
        description = 'A single measure of whisky',
        client = { image = 'rc_whisky.png' },
    },
    ['rc_vodka'] = {
        label = 'Vodka', weight = 35, stack = true, close = true,
        description = 'A single measure of vodka',
        client = { image = 'rc_vodka.png' },
    },
    ['rc_gintonic'] = {
        label = 'Gin & Tonic', weight = 250, stack = true, close = true,
        description = 'Gin with tonic water and a slice of lime',
        client = { image = 'rc_gintonic.png' },
    },
    ['rc_rumcola'] = {
        label = 'Rum & Cola', weight = 250, stack = true, close = true,
        description = 'Dark rum with cola',
        client = { image = 'rc_rumcola.png' },
    },

    ['rc_piemashmeal'] = {
        label = 'Pie & Mash Meal', weight = 900, stack = true, close = true,
        description = 'Pie & Mash, chips & your choice of drink',
        client = { image = 'rc_piemashmeal.png' },
    },
    ['rc_fishchipsmeal'] = {
        label = 'Fish & Chips Meal', weight = 950, stack = true, close = true,
        description = 'Fish & Chips, extra chips & your choice of drink',
        client = { image = 'rc_fishchipsmeal.png' },
    },
    ['rc_sundayroastmeal'] = {
        label = 'Sunday Roast Meal', weight = 1100, stack = true, close = true,
        description = 'Sunday Roast, chips & your choice of drink',
        client = { image = 'rc_sundayroastmeal.png' },
    },
    ['rc_ploughmansmeal'] = {
        label = "Ploughman's Meal", weight = 850, stack = true, close = true,
        description = "Ploughman's Lunch, chips & your choice of drink",
        client = { image = 'rc_ploughmansmeal.png' },
    },
    ['rc_bangersmashmeal'] = {
        label = 'Bangers & Mash Meal', weight = 870, stack = true, close = true,
        description = 'Bangers & Mash, chips & your choice of drink',
        client = { image = 'rc_bangersmashmeal.png' },
    },
    ['rc_sharingplattermeal'] = {
        label = 'Sharing Platter Meal', weight = 1150, stack = true, close = true,
        description = "Fisherman's Sharing Platter, chips & your choice of drink",
        client = { image = 'rc_sharingplattermeal.png' },
    },
    ['rc_buffalowingsmeal'] = {
        label = 'Buffalo Wings Meal', weight = 650, stack = true, close = true,
        description = 'Buffalo Wings, chips & your choice of drink',
        client = { image = 'rc_buffalowingsmeal.png' },
    },
    ['rc_fishgoujonsmeal'] = {
        label = 'Fish Goujons Meal', weight = 670, stack = true, close = true,
        description = 'Fish Goujons, chips & your choice of drink',
        client = { image = 'rc_fishgoujonsmeal.png' },
    },
    ['rc_scampimeal'] = {
        label = 'Scampi Meal', weight = 670, stack = true, close = true,
        description = 'Scampi, chips & your choice of drink',
        client = { image = 'rc_scampimeal.png' },
    },

    ['rc_raw_pastry'] = {
        label = 'Raw Pastry', weight = 500, stack = true, close = true,
        description = 'A block of pastry, ready to be worked at the prep station',
        client = { image = 'rc_raw_pastry.png' },
    },
    ['rc_raw_steak'] = {
        label = 'Raw Steak', weight = 400, stack = true, close = true,
        description = 'A raw cut of steak, needs seasoning before it hits the grill',
        client = { image = 'rc_raw_steak.png' },
    },
    ['rc_raw_onions'] = {
        label = 'Raw Onions', weight = 400, stack = true, close = true,
        description = 'A net of onions, ready for chopping (makes 3 portions)',
        client = { image = 'rc_raw_onions.png' },
    },
    ['rc_raw_mash'] = {
        label = 'Raw Potatoes', weight = 500, stack = true, close = true,
        description = 'A sack of potatoes, ready for peeling & mashing (makes 4 portions)',
        client = { image = 'rc_raw_mash.png' },
    },
    ['rc_raw_cheese'] = {
        label = 'Raw Cheese Block', weight = 500, stack = true, close = true,
        description = 'A block of cheese, ready for grating (makes 3 portions)',
        client = { image = 'rc_raw_cheese.png' },
    },

    ['rc_raw_gravy'] = {
        label = 'Gravy', weight = 400, stack = true, close = true,
        description = 'A jug of ready-made gravy',
        client = { image = 'rc_raw_gravy.png' },
    },
    ['rc_raw_crustyloaf'] = {
        label = 'Crusty Loaf', weight = 350, stack = true, close = true,
        description = 'A fresh crusty loaf',
        client = { image = 'rc_raw_crustyloaf.png' },
    },

    ['rc_raw_fish'] = {
        label = 'Raw Fish Fillets', weight = 400, stack = true, close = true,
        description = 'Raw fish fillets, ready for the batter and fryer',
        client = { image = 'rc_raw_fish.png' },
    },
    ['rc_raw_sausage'] = {
        label = 'Frozen Sausages', weight = 400, stack = true, close = true,
        description = 'A pack of frozen sausages',
        client = { image = 'rc_raw_sausage.png' },
    },

    ['rc_raw_chips'] = {
        label = 'Frozen Chips (sack)', weight = 1000, stack = true, close = true,
        description = 'A sack of frozen chipped potatoes',
        client = { image = 'rc_raw_chips.png' },
    },
    ['rc_raw_curlyfries'] = {
        label = 'Frozen Curly Fries (sack)', weight = 1000, stack = true, close = true,
        description = 'A sack of frozen curly fries',
        client = { image = 'rc_raw_curlyfries.png' },
    },
    ['rc_raw_scampi'] = {
        label = 'Frozen Scampi', weight = 500, stack = true, close = true,
        description = 'A pack of frozen breaded scampi',
        client = { image = 'rc_raw_scampi.png' },
    },
    ['rc_raw_fishgoujons'] = {
        label = 'Frozen Fish Goujons', weight = 500, stack = true, close = true,
        description = 'A pack of frozen breaded fish goujons',
        client = { image = 'rc_raw_fishgoujons.png' },
    },
    ['rc_raw_wings'] = {
        label = 'Frozen Chicken Wings', weight = 500, stack = true, close = true,
        description = 'A pack of frozen chicken wings',
        client = { image = 'rc_raw_wings.png' },
    },
    ['rc_raw_onionrings'] = {
        label = 'Frozen Onion Rings', weight = 400, stack = true, close = true,
        description = 'A pack of frozen battered onion rings',
        client = { image = 'rc_raw_onionrings.png' },
    },
    ['rc_raw_scotchegg'] = {
        label = 'Frozen Scotch Eggs', weight = 400, stack = true, close = true,
        description = 'A pack of frozen scotch eggs',
        client = { image = 'rc_raw_scotchegg.png' },
    },
    ['rc_raw_cornishpasty'] = {
        label = 'Frozen Cornish Pasties', weight = 400, stack = true, close = true,
        description = 'A pack of frozen Cornish pasties',
        client = { image = 'rc_raw_cornishpasty.png' },
    },

    ['rc_raw_mushypeasmix'] = {
        label = 'Mushy Pea Mix', weight = 400, stack = true, close = true,
        description = 'A tub of mushy pea mix (makes 2 portions)',
        client = { image = 'rc_raw_mushypeasmix.png' },
    },
    ['rc_raw_porkscratchings'] = {
        label = 'Pork Scratchings Mix', weight = 300, stack = true, close = true,
        description = 'A bag of pork scratchings mix, ready to pack',
        client = { image = 'rc_raw_porkscratchings.png' },
    },

    ['rc_raw_spongepudding'] = {
        label = 'Sponge Pudding Mix', weight = 400, stack = true, close = true,
        description = 'A tub of sponge pudding mix',
        client = { image = 'rc_raw_spongepudding.png' },
    },
    ['rc_raw_toffeesauce'] = {
        label = 'Toffee Sauce', weight = 250, stack = true, close = true,
        description = 'A bottle of toffee sauce',
        client = { image = 'rc_raw_toffeesauce.png' },
    },
    ['rc_raw_custard'] = {
        label = 'Custard', weight = 250, stack = true, close = true,
        description = 'A jug of custard',
        client = { image = 'rc_raw_custard.png' },
    },
    ['rc_raw_jam'] = {
        label = 'Jam', weight = 250, stack = true, close = true,
        description = 'A jar of jam',
        client = { image = 'rc_raw_jam.png' },
    },
    ['rc_raw_crumble'] = {
        label = 'Frozen Apple Crumble', weight = 400, stack = true, close = true,
        description = 'A frozen apple crumble, ready to bake',
        client = { image = 'rc_raw_crumble.png' },
    },
    ['rc_raw_applepie'] = {
        label = 'Frozen Apple Pies', weight = 400, stack = true, close = true,
        description = 'A pack of frozen apple pies, ready to bake',
        client = { image = 'rc_raw_applepie.png' },
    },
    ['rc_raw_cheesecake'] = {
        label = 'Frozen Cheesecake', weight = 400, stack = true, close = true,
        description = 'A frozen cheesecake, ready to set out',
        client = { image = 'rc_raw_cheesecake.png' },
    },
    ['rc_raw_doughnut'] = {
        label = 'Frozen Jam Doughnuts', weight = 400, stack = true, close = true,
        description = 'A pack of frozen jam doughnuts, ready to bake',
        client = { image = 'rc_raw_doughnut.png' },
    },


    ['rc_pastry'] = {
        label = 'Pastry', weight = 400, stack = true, close = true,
        description = 'Rolled pastry, ready for the pie',
        client = { image = 'rc_pastry.png' },
    },
    ['rc_seasonedsteak'] = {
        label = 'Seasoned Steak', weight = 380, stack = true, close = true,
        description = 'A trimmed, seasoned steak ready for the grill',
        client = { image = 'rc_seasonedsteak.png' },
    },
    ['rc_onions'] = {
        label = 'Chopped Onions', weight = 100, stack = true, close = true,
        description = 'A portion of freshly chopped onions',
        client = { image = 'rc_onions.png' },
    },
    ['rc_mash'] = {
        label = 'Mash Potato', weight = 120, stack = true, close = true,
        description = 'A portion of creamy mashed potato',
        client = { image = 'rc_mash.png' },
    },
    ['rc_cheese'] = {
        label = 'Grated Cheese', weight = 100, stack = true, close = true,
        description = 'A portion of grated cheese',
        client = { image = 'rc_cheese.png' },
    },

    ['rc_friedsteak'] = {
        label = 'Fried Steak', weight = 350, stack = true, close = true,
        description = 'A cooked, grilled portion of steak',
        client = { image = 'rc_friedsteak.png' },
    },
    ['rc_friedfish'] = {
        label = 'Fried Fish', weight = 350, stack = true, close = true,
        description = 'A cooked, beer-battered fish fillet',
        client = { image = 'rc_friedfish.png' },
    },
    ['rc_friedsausage'] = {
        label = 'Fried Sausage', weight = 200, stack = true, close = true,
        description = 'A cooked pork sausage',
        client = { image = 'rc_friedsausage.png' },
    },


-- BARS & CLUBS

	['kapper_bar_milk'] = {
		label = 'Kapper Bar Milk Chocolate',
		weight = 50,
		stack = true,
		close = true,
		description = 'Classic milk chocolate bar.',
		client = {
			image = 'kapper_bar_milk.png',
			status = { hunger = 150000 },
			anim = 'eating',
			prop = { model = `prop_choc_ego`, bone = 60309, pos = vec3(0.0, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0) },
			usetime = 2500,
			notification = 'You ate a Kapper Bar'
		}
	},

	['kapper_bar_dark'] = {
		label = 'Kapper Bar Dark Chocolate',
		weight = 50,
		stack = true,
		close = true,
		description = 'Rich dark chocolate bar.',
		client = {
			image = 'kapper_bar_dark.png',
			status = { hunger = 150000 },
			anim = 'eating',
			prop = { model = `prop_choc_ego`, bone = 60309, pos = vec3(0.0, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0) },
			usetime = 2500,
			notification = 'You ate a Kapper Bar'
		}
	},

	['kapper_bar_white'] = {
		label = 'Kapper Bar White Chocolate',
		weight = 50,
		stack = true,
		close = true,
		description = 'Creamy white chocolate bar.',
		client = {
			image = 'kapper_bar_white.png',
			status = { hunger = 150000 },
			anim = 'eating',
			prop = { model = `prop_choc_ego`, bone = 60309, pos = vec3(0.0, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0) },
			usetime = 2500,
			notification = 'You ate a Kapper Bar'
		}
	},

	['kapper_bar_caramel'] = {
		label = 'Kapper Bar Caramel',
		weight = 55,
		stack = true,
		close = true,
		description = 'Milk chocolate with a gooey caramel centre.',
		client = {
			image = 'kapper_bar_caramel.png',
			status = { hunger = 175000 },
			anim = 'eating',
			prop = { model = `prop_choc_ego`, bone = 60309, pos = vec3(0.0, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0) },
			usetime = 2500,
			notification = 'You ate a Kapper Bar'
		}
	},

	['kapper_bar_almond'] = {
		label = 'Kapper Bar Almond',
		weight = 55,
		stack = true,
		close = true,
		description = 'Milk chocolate packed with roasted almonds.',
		client = {
			image = 'kapper_bar_almond.png',
			status = { hunger = 175000 },
			anim = 'eating',
			prop = { model = `prop_choc_ego`, bone = 60309, pos = vec3(0.0, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0) },
			usetime = 2500,
			notification = 'You ate a Kapper Bar'
		}
	},

    
-- ---------- Raw ingredients (crafting only, not consumable) ----------
['whiskey'] = { label = 'Whiskey', weight = 500, stack = true, close = true },
['vodka'] = { label = 'Vodka', weight = 500, stack = true, close = true },
['rum'] = { label = 'Rum', weight = 500, stack = true, close = true },
['gin'] = { label = 'Gin', weight = 500, stack = true, close = true },
['tequila'] = { label = 'Tequila', weight = 500, stack = true, close = true },
['sambuca'] = { label = 'Sambuca', weight = 500, stack = true, close = true },
['cola'] = { label = 'Cola', weight = 300, stack = true, close = true },
['ice'] = { label = 'Ice', weight = 50, stack = true, close = true },
['lime'] = { label = 'Lime', weight = 50, stack = true, close = true },
['mint'] = { label = 'Mint', weight = 20, stack = true, close = true },
['sugar'] = { label = 'Sugar', weight = 50, stack = true, close = true },
['salt'] = { label = 'Salt', weight = 50, stack = true, close = true },
['pineapple'] = { label = 'Pineapple', weight = 400, stack = true, close = true },
['coconut'] = { label = 'Coconut Cream', weight = 200, stack = true, close = true },
['orange'] = { label = 'Orange', weight = 200, stack = true, close = true },
['lager_keg'] = { label = 'Lager Keg', weight = 1000, stack = true, close = true },
['ale_keg'] = { label = 'Ale Keg', weight = 1000, stack = true, close = true },
['cider_keg'] = { label = 'Cider Keg', weight = 1000, stack = true, close = true },
['stout_keg'] = { label = 'Stout Keg', weight = 1000, stack = true, close = true },
['red_wine_bottle'] = { label = 'Red Wine Bottle', weight = 800, stack = true, close = true },
['white_wine_bottle'] = { label = 'White Wine Bottle', weight = 800, stack = true, close = true },
['champagne_bottle'] = { label = 'Champagne Bottle', weight = 800, stack = true, close = true },

-- ---------- Finished drinks (crafted, consumable) ----------
-- Cocktails — served in a rocks/cocktail glass
['whiskey_coke'] = { label = 'Whiskey Cola', weight = 350, stack = true, close = true, consume = 1,
    client = { image = 'whiskey_coke.png', usetime = 2500, export = 'rpxmultibar.useConsumable', } },
['mojito'] = { label = 'Mojito', weight = 350, stack = true, close = true, consume = 1,
    client = { image = 'mojito.png', usetime = 2500, export = 'rpxmultibar.useConsumable', } },
['long_island'] = { label = 'Long Island Iced Tea', weight = 350, stack = true, close = true, consume = 1,
    client = { image = 'long_island.png', usetime = 2500, export = 'rpxmultibar.useConsumable', } },
['margarita'] = { label = 'Margarita', weight = 350, stack = true, close = true, consume = 1,
    client = { image = 'margarita.png', usetime = 2500, export = 'rpxmultibar.useConsumable', } },
['pina_colada'] = { label = 'Pina Colada', weight = 350, stack = true, close = true, consume = 1,
    client = { image = 'pina_colada.png', usetime = 2500, export = 'rpxmultibar.useConsumable', } },
['cosmopolitan'] = { label = 'Cosmopolitan', weight = 350, stack = true, close = true, consume = 1,
    client = { image = 'cosmopolitan.png', usetime = 2500, export = 'rpxmultibar.useConsumable', } },
['old_fashioned'] = { label = 'Old Fashioned', weight = 350, stack = true, close = true, consume = 1,
    client = { image = 'old_fashioned.png', usetime = 2500, export = 'rpxmultibar.useConsumable', } },
['daiquiri'] = { label = 'Daiquiri', weight = 350, stack = true, close = true, consume = 1,
    client = { image = 'daiquiri.png', usetime = 2500, export = 'rpxmultibar.useConsumable', } },

-- Beer — bottle prop
['lager'] = { label = 'Lager', weight = 400, stack = true, close = true, consume = 1,
    client = { image = 'lager.png', usetime = 2000, export = 'rpxmultibar.useConsumable', } },
['ale'] = { label = 'Ale', weight = 400, stack = true, close = true, consume = 1,
    client = { image = 'ale.png', usetime = 2000, export = 'rpxmultibar.useConsumable', } },
['cider'] = { label = 'Cider', weight = 400, stack = true, close = true, consume = 1,
    client = { image = 'cider.png', usetime = 2000, export = 'rpxmultibar.useConsumable', } },
['stout'] = { label = 'Stout', weight = 400, stack = true, close = true, consume = 1,
    client = { image = 'stout.png', usetime = 2000, export = 'rpxmultibar.useConsumable', } },

-- Spirits (neat) — small glass
['whiskey_neat'] = { label = 'Whiskey (Neat)', weight = 150, stack = true, close = true, consume = 1,
    client = { image = 'whiskey_neat.png', usetime = 1500, export = 'rpxmultibar.useConsumable', } },
['vodka_neat'] = { label = 'Vodka (Neat)', weight = 150, stack = true, close = true, consume = 1,
    client = { image = 'vodka_neat.png', usetime = 1500, export = 'rpxmultibar.useConsumable', } },
['rum_neat'] = { label = 'Rum (Neat)', weight = 150, stack = true, close = true, consume = 1,
    client = { image = 'rum_neat.png', usetime = 1500, export = 'rpxmultibar.useConsumable', } },
['gin_neat'] = { label = 'Gin (Neat)', weight = 150, stack = true, close = true, consume = 1,
    client = { image = 'gin_neat.png', usetime = 1500, export = 'rpxmultibar.useConsumable', } },

-- Shots — small glass
['tequila_shot'] = { label = 'Tequila Shot', weight = 100, stack = true, close = true, consume = 1,
    client = { image = 'tequila_shot.png', usetime = 1200, export = 'rpxmultibar.useConsumable', } },
['vodka_shot'] = { label = 'Vodka Shot', weight = 100, stack = true, close = true, consume = 1,
    client = { image = 'vodka_shot.png', usetime = 1000, export = 'rpxmultibar.useConsumable', } },
['sambuca_shot'] = { label = 'Sambuca Shot', weight = 100, stack = true, close = true, consume = 1,
    client = { image = 'sambuca_shot.png', usetime = 1000, export = 'rpxmultibar.useConsumable', } },

-- Wine — wine glass / champagne bottle
['red_wine'] = { label = 'Red Wine', weight = 300, stack = true, close = true, consume = 1,
    client = { image = 'red_wine.png', usetime = 2000, export = 'rpxmultibar.useConsumable', } },
['white_wine'] = { label = 'White Wine', weight = 300, stack = true, close = true, consume = 1,
    client = { image = 'white_wine.png', usetime = 2000, export = 'rpxmultibar.useConsumable', } },
['champagne'] = { label = 'Champagne', weight = 300, stack = true, close = true, consume = 1,
    client = { image = 'champagne.png', usetime = 2500, export = 'rpxmultibar.useConsumable', } },

-- Soft drinks — bottle / cup
['cola_glass'] = { label = 'Cola', weight = 300, stack = true, close = true, consume = 1,
    client = { image = 'cola_glass.png', usetime = 1000, export = 'rpxmultibar.useConsumable', } },
['orange_juice'] = { label = 'Orange Juice', weight = 300, stack = true, close = true, consume = 1,
    client = { image = 'orange_juice.png', usetime = 1000, export = 'rpxmultibar.useConsumable', } },
['lemonade'] = { label = 'Lemonade', weight = 300, stack = true, close = true, consume = 1,
    client = { image = 'lemonade.png', usetime = 1000, export = 'rpxmultibar.useConsumable', } },

-- ---------- Sobering items ----------
['water_bottle'] = { label = 'Water Bottle', weight = 500, stack = true, close = true, consume = 1,
    client = { image = 'water_bottle.png', usetime = 2500, export = 'rpxmultibar.useConsumable', } },
['coffee'] = { label = 'Coffee', weight = 200, stack = true, close = true, consume = 1,
    client = { image = 'coffee.png', usetime = 2500, export = 'rpxmultibar.useConsumable', } },
['energy_drink'] = { label = 'Energy Drink', weight = 300, stack = true, close = true, consume = 1,
    client = { image = 'energy_drink.png', usetime = 2500, export = 'rpxmultibar.useConsumable', } },
['milk'] = { label = 'Milk', weight = 400, stack = true, close = true, consume = 1,
    client = { image = 'milk.png', usetime = 2500, export = 'rpxmultibar.useConsumable', } },

-- PETTY CRIME JOBS 

['sealed_parcel'] = {
    label = 'Sealed Parcel',
    weight = 800,
    stack = true,
    close = true,
    description = 'A sealed package. Place it down somewhere safe to open it.',

    consume = 0, 

    client = {
        export = 'rpxrobberies.useSealedParcelClient'
    }
},

['shovel'] = {
    label = 'Shovel',
    weight = 1500,
    stack = false,
    close = true,
    description = 'Used for digging graves.',
},

-- SKY FIRE JOB 

['broom'] = {
        label = 'Broom',
        weight = 500,
        stack = false,
        close = true,
        description = 'Used to sweep debris from the road',
    },

    ['fire_air_bottle'] = {
        label = 'BA Air Cylinder',
        weight = 2500,
        stack = true,
        close = true,
        description = 'Compressed air cylinder for breathing apparatus',
    },

    ['fire_dividing_breeching'] = {
        label = 'Dividing Breeching',
        weight = 1500,
        stack = false,
        close = true,
        description = 'Splits one hose line into two',
    },

    ['fire_extinguisher_mount_kit'] = {
        label = 'Extinguisher Mount Kit',
        weight = 500,
        stack = true,
        close = true,
        description = 'Bracket kit for mounting a fire extinguisher',
    },

    ['fire_heli_bucket'] = {
        label = 'Helicopter Bucket',
        weight = 5000,
        stack = false,
        close = true,
        description = 'Underslung water bucket for aerial firefighting',
    },

    ['fire_protective_mask'] = {
        label = 'BA Face Mask',
        weight = 300,
        stack = false,
        close = true,
        description = 'Breathing apparatus face mask',
    },

    ['foam_canister'] = {
        label = 'Foam Canister',
        weight = 2000,
        stack = true,
        close = true,
        description = 'Firefighting foam concentrate',
    },

    ['glas_hammer'] = {
        label = 'Glass Hammer',
        weight = 100,
        stack = true,
        close = true,
        description = 'Breaks vehicle glass for rescues',
    },

    ['hydrualic_spreader'] = {
        label = 'Hydraulic Spreader',
        weight = 500,
        stack = false,
        close = true,
        description = 'Hydraulic rescue tool for forcing open vehicles',
    },

    ['lighter'] = {
        label = 'Lighter',
        weight = 20,
        stack = true,
        close = true,
        description = 'A pocket lighter',
    },

    ['oil_absorbent'] = {
        label = 'Oil Absorbent',
        weight = 1000,
        stack = true,
        close = true,
        description = 'Granules for soaking up fuel and oil spills',
    },

    ['rescue_cushion'] = {
        label = 'Lifting Cushion',
        weight = 2000,
        stack = false,
        close = true,
        description = 'Air cushion for lifting vehicles and heavy loads',
    },

    ['water_monitor'] = {
        label = 'Ground Monitor',
        weight = 4000,
        stack = false,
        close = true,
        description = 'Free-standing water monitor for high-volume jets',
    },

    -- Rhys Test

    ['ba_set'] = { label = 'BA Set', weight = 12000, stack = false, close = true, client = { export = 'rsvx_firerescue.useItem' } },
    ['thermal_camera'] = { label = 'Thermal Imaging Camera', weight = 1500, stack = false, close = true, client = { export = 'rsvx_firerescue.useItem' } },
    ['extinguisher_water'] = { label = 'Water Extinguisher', weight = 9000, stack = false, close = true, client = { export = 'rsvx_firerescue.useItem' } },
    ['extinguisher_foam'] = { label = 'Foam Extinguisher', weight = 9000, stack = false, close = true, client = { export = 'rsvx_firerescue.useItem' } },
    ['extinguisher_co2'] = { label = 'CO2 Extinguisher', weight = 6000, stack = false, close = true, client = { export = 'rsvx_firerescue.useItem' } },
    ['extinguisher_powder'] = { label = 'Dry Powder Extinguisher', weight = 7000, stack = false, close = true, client = { export = 'rsvx_firerescue.useItem' } },
    ['fire_evidence'] = { label = 'Fire Evidence', weight = 300, stack = false, close = true, client = { export = 'rsvx_firerescue.useItem' } },
    ['glass_punch'] = { label = 'Glass Punch', weight = 300, stack = false, close = true, client = { export = 'rsvx_firerescue.useItem' } },
    ['stabilisation_blocks'] = { label = 'Stabilisation Blocks', weight = 6000, stack = false, close = true, client = { export = 'rsvx_firerescue.useItem' } },
    ['hydraulic_cutter'] = { label = 'Hydraulic Cutter', weight = 14000, stack = false, close = true, client = { export = 'rsvx_firerescue.useItem' } },
    ['hydraulic_spreader'] = { label = 'Hydraulic Spreader', weight = 16000, stack = false, close = true, client = { export = 'rsvx_firerescue.useItem' } },
    ['hydraulic_ram'] = { label = 'Hydraulic Ram', weight = 12000, stack = false, close = true, client = { export = 'rsvx_firerescue.useItem' } },
    ['hv_gloves'] = { label = 'HV Insulated Gloves', weight = 800, stack = false },
    ['gas_monitor'] = { label = 'Gas Monitor', weight = 700, stack = false },
    ['rescue_rope'] = { label = 'Rescue Rope', weight = 5000, stack = false },
    ['harness'] = { label = 'Rescue Harness', weight = 2500, stack = false },
    ['water_rescue_kit'] = { label = 'Water Rescue Kit', weight = 4000, stack = false },
    ['spill_kit'] = { label = 'Spill Kit', weight = 5000, stack = false },
    ['decon_kit'] = { label = 'Decontamination Kit', weight = 6000, stack = false },
    ['machinery_kit'] = { label = 'Machinery Isolation Kit', weight = 3000, stack = false },
    ['animal_kit'] = { label = 'Animal Rescue Kit', weight = 3000, stack = false },
    ['evidence_bag'] = { label = 'Evidence Bag', weight = 50, stack = true },
    ['evidence_camera'] = { label = 'Evidence Camera', weight = 800, stack = false },

}