--? For support, join our Discord server: https://discord.gg/jAnEnyGBef

return {
	Framework = "qbox", -- Options: "esx", "qbox", "qbcore", "custom", or "auto" (auto-detects avaible options)
	Locale = "en", -- Options: "en", "de"
	DebugMode = "dev", -- Options: "prod" (minimal logs), "dev" (detailed logs), false (disable logs)

	EnableSounds = true, -- Plays sounds when interacting with the shop interface
	ImagePath = "nui://ox_inventory/web/images/", -- Path to the item images --? Local folder: "item_images/"
	WeaponAsItem = true, -- Treat weapons as items

	Shops = {
		["shop"] = {
			PointRadius = 25.0, -- The radius within which markers, peds, and other game elements related to the shop are displayed

			Locations = {
				vector4(372.8008, 328.1116, 103.5665, 262.1354), -- Clinton Ave
				vector4(2555.5110, 380.7313, 108.6229, 0.9597), -- Palomino Ave
				vector4(-3040.5376, 583.9359, 7.9089, 17.7445), -- Inseno Road
				vector4(-3243.9229, 1000.0519, 12.8307, 0.7583), -- Barbareno Rd
				--vector4(-2193.4412, 4290.1064, 49.1743, 63.6331), -- Great Ocean Hwy
				vector4(1959.1536, 3741.4165, 32.3437, 298.7749), -- Niland Ave
				vector4(2676.5083, 3280.1863, 55.2411, 335.5104), -- Senora Fwy
				vector4(1728.5699, 6416.7671, 35.0372, 243.3380), -- Senora Fwy 2
				vector4(1134.2589, -983.0569, 46.4158, 278.9547), -- El Rancho Blvd
				vector4(-1221.4543, -908.0496, 12.3263, 36.5340), -- San Andreas Ave
				vector4(-1486.7350, -377.5593, 40.1634, 132.9464), -- Prosperity St
				vector4(-2966.3162, 391.5883, 15.0433, 86.4455), -- Great Ocean Hwy
				vector4(24.5062, -1345.5989, 29.4970, 263.3659), -- Inoccence Blvd
				--vector4(-561.7218, 286.8480, 82.1765, 266.4413), -- Milton Rd
				vector4(-47.2886, -1758.5280, 29.4210, 45.3676), -- Davis Ave
				vector4(1165.0068, -323.6485, 69.2051, 101.2836), -- West Mirrow Drive
				vector4(-706.0665, -914.6005, 19.2156, 82.3892), -- Palomino Ave
				vector4(-1819.4907, 793.5951, 138.0846, 132.5959), -- Banham Canyon Dr
				vector4(549.2471, 2669.6699, 42.1565, 96.9846), -- Route 68
				vector4(1392.0671, 3606.1155, 34.9809, 203.5101), -- Algonquin Blvd
				--vector4(1984.2482, 3054.3589, 47.2151, 240.0611), -- Panorama Dr
				vector4(209.35, -867.63, 31.30, 74.26), --New Legion Square
				vector4(1481.7, 3572.17, 36.77, 287.85), -- Sandy Shores Estate
				vector4(311.2435, -2041.4139, 20.2700, 241.0878), -- Jamestown street
				vector4(22.51, -1104.95, 29.8, 170.13), --Bossman Legion
				vector4(-662.49, -933.46, 21.82, 172.83), -- Bossman Little Seoul
				vector4(810.66, -2159.17, 29.62, 356.03), --Cypress Flats
				vector4(-331.85, 6084.85, 31.44, 224.5), -- Paleto Bay
				vector4(-1119.24, 2699.78, 18.54, 217.72), -- Grand Chaparral
				vector4(1692.14, 3760.94, 34.7, 222.61), -- Sandy Shores Boss
				vector4(253.96, -50.43, 69.93, 70.61), -- Spanish Avenue
				vector4(-1303.99, -394.57, 36.69, 72.05), -- Boulevard Del Perro
				vector4(842.51, -1035.39, 28.18, 354.92), -- La Mesa
				vector4(-3173.64, 1088.4, 20.83, 239.28) -- Great Ocean Highway
			},

			--? For icons, use Iconify: https://icon-sets.iconify.design
			Categories = { --! Required for all shops
				{ name = "Food", type = "food", icon = "mdi:food-drumstick" },
				{ name = "Drinks", type = "drinks", icon = "ion:water-sharp" },
				{ name = "Other", type = "other", icon = "ion:hammer" },
				{ name = "All Products", type = "all", icon = "ic:round-clear-all" }, --! Required for all shops
				--{ name = "Healing", type = "healing", icon = "material-symbols:healing" },
			},

			Items = {
				-- Food
				--{ name = "fries", label = "Fries", category = "food", price = 30 },
				{ name = "sausage_roll", label = "Sausage Roll", category = "food", price = 25 },
				{ name = "cornish_pasty", label = "Cornish Pasty", category = "food", price = 25 },
				{ name = "pork_pie", label = "Pork Pie", category = "food", price = 25 },
				{ name = "scotch_egg", label = "scotch Egg", category = "food", price = 25 },
				{ name = "cheese_onion_crisps", label = "Cheese Onion Crisps", category = "food", price = 25 },
				{ name = "flapjack", label = "Flapjack", category = "food", price = 25 },
				{ name = "jam_doughnut", label = "Jam Doughnut", category = "food", price = 25 },
				{ name = "choc_bar", label = "Chocolate Bar", category = "food", price = 25 },
				--{ name = "burger_chicken", label = "Chicken Burger", category = "food", price = 50 },

				-- Drinks
				{ name = "water", label = "Water Bottle", category = "drinks", price = 25 },
				{ name = "sprunk", label = "Sprunk Can", category = "drinks", price = 35 },
				--{ name = "WEAPON_PETROLCAN", label = "Petrol Can", category = "drinks", price = 35 },

				-- Electronics
				--{ name = "radio", label = "Radio", category = "electronics", price = 300 },
				--{ name = "phone", label = "Phone", category = "electronics", price = 800 },
				--{ name = "usb_black", label = "USB", category = "electronics", price = 10000 },

				-- Tools
				{ name = "kq_weed_bag_empty", label = "Empty Baggie", category = "other", price = 2 },
				{ name = "lighter", label = "Lighter", category = "other", price = 1 },
				--{ name = "paperbag", label = "Paper bag", category = "tools", price = 200 },

				-- Healing
				--{ name = "weed", label = "Weed", category = "healing", price = 15 },
				--{ name = "bandage", label = "Bandage", category = "healing", price = 50 },
				--{ name = "medikit", label = "Medikit", category = "healing", price = 200 },
				
			},

			Requirement = {
				Job = {
					required = false, -- Whether a job is required to access the shop
					jobs = {
						{
							label = "Police", -- The display name of the required job
							name = "police", -- The name of the required job
							grade = 0, -- Minimum job grade required to access the shop
						},
					},
				},
				License = {
					required = false, -- Whether a license is required to access the shop
					buyDialog = true, -- Displays a dialog prompting the player to purchase the required license
					label = "Weapon License", -- The display name of the required license
					type = "weapon", -- The type of the required license (e.g., "weapon")
					price = 1000, -- The cost of the license
				},
			},

			Locales = { --? More locales including the currency symbol, button text and more can be found in "locales/"
				MainHeader = {
					title = "Shop",
					tag = "24/7",
					description = "Welcome to your local market, where we're always here for you, day or night!\nExplore a curated selection of premium goods, tailored to meet your every need.",
				},
				CartHeader = {
					title = "Shopping",
					tag = "Cart",
					description = "Review your chosen items and proceed to secure, easy\ncheckout with multiple payment options.",
				},
			},

			Blip = {
				enabled = true, -- If true, displays a map blip for the shop locations
				name = "Shop [24/7]", -- Name displayed on the map
				sprite = 59, -- Blip icon type --? Reference: https://docs.fivem.net/docs/game-references/blips
				color = 2, -- Blip color --? Reference: https://docs.fivem.net/docs/game-references/blips/#blip-colors
				scale = 0.8, -- Size of the blip
			},

			Indicator = {
				Ped = {
					enabled = true, -- If true, spawns a ped (NPC) at the locations
					model = `mp_m_shopkeep_01`, -- Ped model type --? Reference: https://docs.fivem.net/docs/game-references/ped-models
					scenario = "WORLD_HUMAN_AA_SMOKE", -- Animation scenario for the ped --? Reference: https://github.com/DioneB/gtav-scenarios
				},
				Marker = {
					enabled = false, -- If true, displays a marker at the shop locations
					type = 20, -- Marker type --? Reference: https://docs.fivem.net/docs/game-references/markers
					size = vec3(0.7, 0.7, 0.7), -- Size of the marker
					color = { 65, 133, 235, 120 }, -- RGBA color of the marker
					bobUpAndDown = false, -- If true, marker moves up and down
					faceCamera = false, -- If true, marker faces the player's camera
					rotate = true, -- If true, marker rotates
				},
			},

			Interaction = {
				OpenKey = 3, -- Default: 38 (E key) --? Reference: https://docs.fivem.net/docs/game-references/controls

				HelpText = {
					enabled = false, -- If true, displays floating help text near the interaction point
					distance = 2.5, -- Distance within which help text appears and is interactable
				},
				FloatingText = {
					enabled = false, -- If true, displays floating text above the shop NPC
					distance = 2.5, -- Distance within which floating text is visible and interactable
				},
				Target = { -- Uses ox_target by default --? (modifiable in config/functions.lua)
					enabled = true, -- If true, enables targeting system
					boxZoneSize = vec3(4, 4, 4), -- Size of the target zone
					drawSprite = false, -- If true, displays a sprite for the target zone
					distance = 2.5, -- Interaction distance
				},
			},
		},
			
	    
		["Hardware_Store"] = {
			PointRadius = 25.0,

			Locations = {
				vector4(49.843, -813.385, 31.592, 337.401),
			},

			Categories = {
				{ name = "All Products", type = "all", icon = "ic:round-clear-all" },
			},

			Items = {
				{ name = "lockpick", label = "Lockpick", category = "all", price = 100 },
				{ name = "cutter", label = "Cutter", category = "all", price = 500 },
				{ name = "kq_outfitbag", label = "Outfit Bag", category = "all", price = 100 },
				{ name = "weapon_crowbar", label = "Crowbar", category = "all", price = 100 },
			    { name = "cleaning_kit", label = "Cleaning Kit", category = "all", price = 100 },
				{ name = "Drill", label = "Drill", category = "all", price = 500 },
			},

			Requirement = {
				Job = {
					required = false,
					jobs = {
						{
							label = "Police",
							name = "police",
							grade = 0,
						},
						{
							label = "Sheriff",
							name = "sheriff",
							grade = 0,
						},
					},
				},
				License = {
					required = false,
					buyDialog = false,
					label = "Weapon License",
					type = "weapon",
					price = 1000,
				},
			},

			Locales = {
				MainHeader = {
					title = "Hardware Store",
					tag = "MN Hardware",
					description = "Welcome to your local electronics shop, where we're always here for you, day or night!\nExplore a curated selection of premium goods, tailored to meet your every need.",
				},
				CartHeader = {
					title = "Shopping",
					tag = "Cart",
					description = "Review your chosen items and proceed to secure, easy\ncheckout with multiple payment options.",
				},
			},

			Blip = {
				enabled = true,
				name = "MN Hardware",
				sprite = 628,
				color = 28,
				scale = 0.7,
			},

			Indicator = {
				Ped = {
					enabled = true,
					model = `csb_chef`,
					scenario = "WORLD_HUMAN_WINDOW_SHOP_BROWSE",
				},
				Marker = {
					enabled = false,
					type = 20,
					size = vec3(0.7, 0.7, 0.7),
					color = { 65, 133, 235, 120 },
					bobUpAndDown = false,
					faceCamera = false,
					rotate = true,
				},
			},

			Interaction = {
				OpenKey = 3,

				HelpText = {
					enabled = false,
					distance = 2.5,
				},
				FloatingText = {
					enabled = false,
					distance = 2.5,
				},
				Target = {
					enabled = true,
					boxZoneSize = vec3(4, 4, 4),
					drawSprite = false,
					distance = 2.5,
				},

			},
			
		},

		["asco"] = {
			PointRadius = 25.0, -- The radius within which markers, peds, and other game elements related to the shop are displayed

			Locations = {
				vec4(444.31, -990.74, 30.75, 355.89), -- Sinner Street
				
			},

			--? For icons, use Iconify: https://icon-sets.iconify.design
			Categories = { --! Required for all shops
				{ name = "Burgershot", type = "bs", icon = "iconito:lamb" },
				{ name = "Chippy", type = "fish", icon = "iconito:fish" },
				{ name = "Fruit & Veg", type = "veg", icon = "iconito:apple" },
				{ name = "Bars", type = "bars", icon = "iconito:cocktail" }, --! Required for all shops
				{ name = "Soft Drinks", type = "soft", icon = "iconito:soda" },
				{ name = "Other", type = "other", icon = "iconito:flour" },
			},

			Items = {
				-- BURGERSHOT
				{ name = "bs_raw_patty", label = "Raw Beef Patty", category = "bs", price = 5 },
				{ name = "bs_bacon", label = "Bacon Rashers", category = "bs", price = 5 },
				{ name = "bs_chicken_fillet", label = "Chicken Fillet", category = "bs", price = 5 },
				{ name = "bs_nuggets_frozen", label = "Frozen Nuggets", category = "bs", price = 5 },
				{ name = "bs_lettuce", label = "Lettuce", category = "bs", price = 3 },
				{ name = "bs_tomato", label = "Tomato", category = "bs", price = 3 },
				{ name = "bs_onion", label = "Onion", category = "bs", price = 3 },
				{ name = "bs_pickles", label = "Pickles", category = "bs", price = 3 },
				{ name = "bs_potato", label = "Potato", category = "bs", price = 5 },
				{ name = "bs_burger_bun", label = "Burger Bun", category = "bs", price = 2 },
				{ name = "bs_cheese", label = "Cheese Slice", category = "bs", price = 3 },
				{ name = "bs_sauce", label = "Burger Sauce", category = "bs", price = 5 },
				{ name = "bs_tortilla", label = "Tortilla Wrap", category = "bs", price = 3 },
				{ name = "bs_milk", label = "Milk", category = "bs", price = 3 },
				{ name = "bs_ice", label = "Ice", category = "bs", price = 3 },
				{ name = "bs_syrup_blue", label = "Blue Syrup", category = "bs", price = 3 },
				{ name = "bs_syrup_red", label = "Red Syrup", category = "bs", price = 3 },
				{ name = "bs_syrup_green", label = "Green Syrup", category = "bs", price = 3 },
				{ name = "bs_chocolate_mix", label = "Chocolate Mix", category = "bs", price = 3 },
				{ name = "bs_strawberry_mix", label = "Strawberry Mix", category = "bs", price = 3 },
				{ name = "bs_vanilla_mix", label = "Vanilla Mix", category = "bs", price = 3 },

				-- CHIPPY
				{ name = "fs_raw_cod", label = "Raw Cod", category = "fish", price = 5 },
				{ name = "fs_raw_haddock", label = "Raw Haddock", category = "fish", price = 5 },
				{ name = "fs_raw_plaice", label = "Raw Plaice", category = "fish", price = 5 },
				{ name = "fs_raw_scampi", label = "Raw Scampi", category = "fish", price = 5 },
				{ name = "fs_raw_fishcake", label = "Fishcake", category = "fish", price = 4 },
				{ name = "fs_raw_chips", label = "Raw Cod", category = "fish", price = 3 },
				{ name = "fs_raw_jumbosausage", label = "Jumbo Sausage", category = "fish", price = 4 },
				{ name = "fs_raw_sausage", label = "Raw Sausage", category = "fish", price = 4 },
				{ name = "fs_raw_saveloy", label = "Raw Saveloy", category = "fish", price = 5 },
				{ name = "fs_raw_nuggets", label = "Raw Nuggets", category = "fish", price = 5 },
				{ name = "fs_raw_strips", label = "Raw Strips", category = "fish", price = 5 },
				{ name = "fs_raw_steakpie", label = "Steak Pie", category = "fish", price = 5 },
				{ name = "fs_raw_chickenmushroompie", label = "Chicken Pie", category = "fish", price = 5 },
				{ name = "fs_raw_cheeseonionpie", label = "Cheese Pie", category = "fish", price = 5 },
				{ name = "fs_potato", label = "Potato", category = "fish", price = 2 },
				{ name = "fs_bread_roll", label = "Bread Roll", category = "fish", price = 3 },
				{ name = "fs_butter", label = "Butter", category = "fish", price = 2 },
				{ name = "fs_gravygranules", label = "Gravy Granules", category = "fish", price = 2 },
				{ name = "fs_currygranules", label = "Curry Granules", category = "fish", price = 2 },
				{ name = "fs_mushypeastin", label = "Mushy Peas Tin", category = "fish", price = 2 },
				{ name = "fs_bakedbeanstin", label = "Baked Beans Tin", category = "fish", price = 2 },
				{ name = "fs_cola", label = "Cola", category = "fish", price = 2 },
				{ name = "fs_orangepop", label = "Orange Pop", category = "fish", price = 2 },
				{ name = "fs_lemonade", label = "Lemonade", category = "fish", price = 2 },
				{ name = "fs_water", label = "Water", category = "fish", price = 2 },
				{ name = "fs_orangejuice", label = "Orange Juice", category = "fish", price = 2 },
				{ name = "fs_applejuice", label = "Apple Juice", category = "fish", price = 2 },
				{ name = "fs_tea", label = "Tea", category = "fish", price = 2 },
				{ name = "fs_coffee", label = "Coffee", category = "fish", price = 2 },
				{ name = "fs_whitecoffee", label = "White Coffee", category = "fish", price = 2 },
				{ name = "fs_hotchocolate", label = "Hot Chocolate", category = "fish", price = 2 },




				-- Fruit & Veg
				-- { name = "lime", label = "Lime", category = "veg", price = 2 },
			
				

				-- Misc Bars
				{ name = "whiskey", label = "Whiskey", category = "bars", price = 20 },
				{ name = "vodka", label = "Vodka", category = "bars", price = 18 },
				{ name = "rum", label = "Rum", category = "bars", price = 25 },
				{ name = "gin", label = "Gin", category = "bars", price = 22 },
				{ name = "tequila", label = "Tequila", category = "bars", price = 25 },
				{ name = "sambuca", label = "Sambuca", category = "bars", price = 25 },
				{ name = "tequila", label = "Tequila", category = "bars", price = 25 },
				{ name = "lager_keg", label = "Lager Keg", category = "bars", price = 50 },
				{ name = "ale_keg", label = "Ale Keg", category = "bars", price = 50 },
				{ name = "cider_keg", label = "Cider Keg", category = "bars", price = 50 },
				{ name = "stout_keg", label = "Stout Keg", category = "bars", price = 50 },
				{ name = "red_wine_bottle", label = "Red Wine Bottle", category = "bars", price = 20 },
				{ name = "white_wine_bottle", label = "White Wine Bottle", category = "bars", price = 20 },
				{ name = "champagne_bottle", label = "Champagne Bottle", category = "bars", price = 20 },
				{ name = "ice", label = "Ice", category = "bars", price = 2 },
				{ name = "sugar", label = "Sugar", category = "bars", price = 5 },
				{ name = "salt", label = "Salt", category = "bars", price = 5 },
				{ name = "cola", label = "cola", category = "bars", price = 10 },
				{ name = "lime", label = "Lime", category = "bars", price = 2 },
				{ name = "mint", label = "Mint", category = "bars", price = 2 },
				{ name = "orange", label = "Orange", category = "bars", price = 2 },
				{ name = "pineapple", label = "Pineapple", category = "bars", price = 5 },
				{ name = "coconut", label = "Coconut", category = "bars", price = 4 },
			
				



				-- Soft Drinks
				--{ name = "cola", label = "cola", category = "soft", price = 10 },
				--{ name = "ice", label = "Ice", category = "soft", price = 2 },
				--{ name = "medikit", label = "Medikit", category = "healing", price = 200 },

				-- Other
				
				
				
			},

			Requirement = {
				Job = {
					required = false, -- Whether a job is required to access the shop
					jobs = {
						{
							label = "Police", -- The display name of the required job
							name = "police", -- The name of the required job
							grade = 0, -- Minimum job grade required to access the shop
						},
					},
				},
				License = {
					required = false, -- Whether a license is required to access the shop
					buyDialog = true, -- Displays a dialog prompting the player to purchase the required license
					label = "Weapon License", -- The display name of the required license
					type = "weapon", -- The type of the required license (e.g., "weapon")
					price = 1000, -- The cost of the license
				},
			},

			Locales = { --? More locales including the currency symbol, button text and more can be found in "locales/"
				MainHeader = {
					title = "Asco",
					tag = "24/7",
					description = "Welcome to your local market, where we're always here for you, day or night!\nExplore a curated selection of premium goods, tailored to meet your every need.",
				},
				CartHeader = {
					title = "Shopping",
					tag = "Cart",
					description = "Review your chosen items and proceed to secure, easy\ncheckout with multiple payment options.",
				},
			},

			Blip = {
				enabled = true, -- If true, displays a map blip for the shop locations
				name = "Shop [24/7]", -- Name displayed on the map
				sprite = 59, -- Blip icon type --? Reference: https://docs.fivem.net/docs/game-references/blips
				color = 2, -- Blip color --? Reference: https://docs.fivem.net/docs/game-references/blips/#blip-colors
				scale = 0.8, -- Size of the blip
			},

			Indicator = {
				Ped = {
					enabled = true, -- If true, spawns a ped (NPC) at the locations
					model = `mp_m_shopkeep_01`, -- Ped model type --? Reference: https://docs.fivem.net/docs/game-references/ped-models
					scenario = "WORLD_HUMAN_AA_SMOKE", -- Animation scenario for the ped --? Reference: https://github.com/DioneB/gtav-scenarios
				},
				Marker = {
					enabled = false, -- If true, displays a marker at the shop locations
					type = 20, -- Marker type --? Reference: https://docs.fivem.net/docs/game-references/markers
					size = vec3(0.7, 0.7, 0.7), -- Size of the marker
					color = { 65, 133, 235, 120 }, -- RGBA color of the marker
					bobUpAndDown = false, -- If true, marker moves up and down
					faceCamera = false, -- If true, marker faces the player's camera
					rotate = true, -- If true, marker rotates
				},
			},

			Interaction = {
				OpenKey = 3, -- Default: 38 (E key) --? Reference: https://docs.fivem.net/docs/game-references/controls

				HelpText = {
					enabled = false, -- If true, displays floating help text near the interaction point
					distance = 2.5, -- Distance within which help text appears and is interactable
				},
				FloatingText = {
					enabled = false, -- If true, displays floating text above the shop NPC
					distance = 2.5, -- Distance within which floating text is visible and interactable
				},
				Target = { -- Uses ox_target by default --? (modifiable in config/functions.lua)
					enabled = true, -- If true, enables targeting system
					boxZoneSize = vec3(4, 4, 4), -- Size of the target zone
					drawSprite = false, -- If true, displays a sprite for the target zone
					distance = 2.5, -- Interaction distance
				},
			},
		},
		
		
	},

	
}
