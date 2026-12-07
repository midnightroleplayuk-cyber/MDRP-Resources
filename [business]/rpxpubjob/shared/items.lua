Menu    = {}
Recipes = {}

Menu.Items = {
    -- Pub Classics (mains)
    piemash = {
        item  = 'rc_piemash', name = 'Pie & Mash',
        desc  = 'Steak & ale pie with creamy mash, garden peas & rich gravy',
        price = 11, cat = 'mains',
    },
    fishchips = {
        item  = 'rc_fishchips', name = 'Fish & Chips',
        desc  = 'Beer-battered fish fillet with chunky chips & mushy peas',
        price = 12, cat = 'mains',
    },
    sundayroast = {
        item  = 'rc_sundayroast', name = 'Sunday Roast',
        desc  = 'Roast beef, Yorkshire pudding, roast potatoes, veg & gravy',
        price = 14, cat = 'mains',
    },
    ploughmans = {
        item  = 'rc_ploughmans', name = "Ploughman's Lunch",
        desc  = 'Cheddar, ham, crusty bread, pickle & pickled onion',
        price = 9, cat = 'mains',
    },
    bangersmash = {
        item  = 'rc_bangersmash', name = 'Bangers & Mash',
        desc  = 'Pork sausages, creamy mash & onion gravy',
        price = 10, cat = 'mains',
    },
    -- Bar Snacks
    scampi = {
        item  = 'rc_scampi', name = 'Scampi (6pc)',
        desc  = 'Breaded scampi tails, golden fried',
        price = 7, cat = 'snacks',
    },
    fishgoujons = {
        item  = 'rc_fishgoujons', name = 'Fish Goujons',
        desc  = 'Crispy breaded fish goujons',
        price = 7, cat = 'snacks',
    },
    buffalowings = {
        item  = 'rc_buffalowings', name = 'Buffalo Wings',
        desc  = 'Spicy fried chicken wings tossed in buffalo sauce',
        price = 7, cat = 'snacks',
    },
    cornishpasty = {
        item  = 'rc_cornishpasty', name = 'Cornish Pasty',
        desc  = 'Flaky pastry filled with seasoned steak & veg',
        price = 6, cat = 'snacks',
    },
    sharingplatter = {
        item  = 'rc_sharingplatter', name = "Fisherman's Sharing Platter",
        desc  = 'Scampi, fish goujons, buffalo wings & a Cornish pasty',
        price = 19, cat = 'snacks',
    },
    -- Sides
    chips = {
        item  = 'rc_chips', name = 'Chips',
        desc  = 'Crispy golden chips',
        price = 3, cat = 'sides',
    },
    largechips = {
        item  = 'rc_largechips', name = 'Large Chips',
        desc  = 'An extra big portion of crispy chips',
        price = 4, cat = 'sides',
    },
    curlyfries = {
        item  = 'rc_curlyfries', name = 'Curly Fries',
        desc  = 'Seasoned crispy curly fries',
        price = 4, cat = 'sides',
    },
    cheesychips = {
        item  = 'rc_cheesychips', name = 'Cheesy Chips',
        desc  = 'Chips topped with melted cheese',
        price = 6, cat = 'sides',
    },
    onionrings = {
        item  = 'rc_onionrings', name = 'Onion Rings',
        desc  = 'Crispy battered onion rings',
        price = 4, cat = 'sides',
    },
    scotchegg = {
        item  = 'rc_scotchegg', name = 'Scotch Egg',
        desc  = 'Boiled egg wrapped in sausage meat, breaded & fried',
        price = 5, cat = 'sides',
    },
    mushypeas = {
        item  = 'rc_mushypeas', name = 'Mushy Peas',
        desc  = 'Traditional mushy peas',
        price = 3, cat = 'sides',
    },
    porkscratchings = {
        item  = 'rc_porkscratchings', name = 'Pork Scratchings',
        desc  = 'Crunchy salted pork scratchings',
        price = 3, cat = 'sides',
    },
    -- Puddings (desserts)
    stickytoffeepudding = {
        item  = 'rc_stickytoffeepudding', name = 'Sticky Toffee Pudding',
        desc  = 'Warm sponge pudding with toffee sauce',
        price = 5, cat = 'desserts',
    },
    spotteddick = {
        item  = 'rc_spotteddick', name = 'Spotted Dick',
        desc  = 'Traditional suet pudding with custard',
        price = 4, cat = 'desserts',
    },
    jamrolypoly = {
        item  = 'rc_jamrolypoly', name = 'Jam Roly-Poly',
        desc  = 'Steamed sponge pudding with jam, served with custard',
        price = 4, cat = 'desserts',
    },
    applecrumble = {
        item  = 'rc_applecrumble', name = 'Apple Crumble',
        desc  = 'Warm apple crumble with custard',
        price = 4, cat = 'desserts',
    },
    applepie = {
        item  = 'rc_applepie', name = 'Apple Pie',
        desc  = 'Warm apple pie in flaky pastry',
        price = 4, cat = 'desserts',
    },
    cheesecake = {
        item  = 'rc_cheesecake', name = 'Cheesecake',
        desc  = 'Rich baked cheesecake slice',
        price = 4, cat = 'desserts',
    },
    jamdoughnut = {
        item  = 'rc_jamdoughnut', name = 'Jam Doughnut',
        desc  = 'Sugared doughnut filled with jam',
        price = 3, cat = 'desserts',
    },
    -- Drinks
    cola = {
        item  = 'rc_cola', name = 'Cola',
        desc  = 'Ice cold cola',
        price = 3, cat = 'drinks',
    },
    dietcola = {
        item  = 'rc_dietcola', name = 'Diet Cola',
        desc  = 'Ice cold diet cola',
        price = 3, cat = 'drinks',
    },
    orangefizz = {
        item  = 'rc_orangefizz', name = 'Orange Fizz',
        desc  = 'Fizzy orange soda',
        price = 3, cat = 'drinks',
    },
    bitterlemon = {
        item  = 'rc_bitterlemon', name = 'Bitter Lemon',
        desc  = 'Crisp fizzy bitter lemon',
        price = 3, cat = 'drinks',
    },
    dandelionburdock = {
        item  = 'rc_dandelionburdock', name = 'Dandelion & Burdock',
        desc  = 'Classic sweet fizzy dandelion & burdock',
        price = 3, cat = 'drinks',
    },
    gingerbeer = {
        item  = 'rc_gingerbeer', name = 'Ginger Beer',
        desc  = 'Classic fizzy ginger beer',
        price = 3, cat = 'drinks',
    },
    lemonade = {
        item  = 'rc_lemonade', name = 'Lemonade',
        desc  = 'Freshly poured lemonade',
        price = 3, cat = 'drinks',
    },
    icedtea = {
        item  = 'rc_icedtea', name = 'Iced Tea',
        desc  = 'Chilled sweet iced tea',
        price = 3, cat = 'drinks',
    },
    orangejuice = {
        item  = 'rc_orangejuice', name = 'Orange Juice',
        desc  = 'Fresh squeezed orange juice',
        price = 3, cat = 'drinks',
    },
    applejuice = {
        item  = 'rc_applejuice', name = 'Apple Juice',
        desc  = 'Fresh apple juice',
        price = 3, cat = 'drinks',
    },
    water = {
        item  = 'rc_water', name = 'Bottled Water',
        desc  = 'Ice cold bottled water',
        price = 2, cat = 'drinks',
    },
    coffee = {
        item  = 'rc_coffee', name = 'Coffee',
        desc  = 'Freshly brewed coffee',
        price = 2, cat = 'drinks',
    },
    tea = {
        item  = 'rc_tea', name = 'Tea',
        desc  = 'Classic tea with milk',
        price = 2, cat = 'drinks',
    },
    hotchoc = {
        item  = 'rc_hotchoc', name = 'Hot Chocolate',
        desc  = 'Creamy hot chocolate',
        price = 3, cat = 'drinks',
    },
    -- Ales & Ciders
    houseale = {
        item  = 'rc_houseale', name = 'House Ale',
        desc  = "A pint of the pub's own house ale",
        price = 5, cat = 'ales',
    },
    lager = {
        item  = 'rc_lager', name = 'Lager',
        desc  = 'A pint of cold lager',
        price = 5, cat = 'ales',
    },
    cider = {
        item  = 'rc_cider', name = 'Cider',
        desc  = 'A pint of crisp cider',
        price = 5, cat = 'ales',
    },
    stout = {
        item  = 'rc_stout', name = 'Stout',
        desc  = 'A pint of rich, creamy stout',
        price = 5, cat = 'ales',
    },
    paleale = {
        item  = 'rc_paleale', name = 'Pale Ale',
        desc  = 'A pint of hoppy pale ale',
        price = 5, cat = 'ales',
    },
    ipa = {
        item  = 'rc_ipa', name = 'IPA',
        desc  = 'A pint of citrusy India Pale Ale',
        price = 6, cat = 'ales',
    },
    redwine = {
        item  = 'rc_redwine', name = 'Red Wine',
        desc  = 'A glass of house red wine',
        price = 6, cat = 'ales',
    },
    whitewine = {
        item  = 'rc_whitewine', name = 'White Wine',
        desc  = 'A glass of house white wine',
        price = 6, cat = 'ales',
    },
    prosecco = {
        item  = 'rc_prosecco', name = 'Prosecco',
        desc  = 'A glass of chilled prosecco',
        price = 7, cat = 'ales',
    },
    whisky = {
        item  = 'rc_whisky', name = 'Whisky',
        desc  = 'A single measure of whisky',
        price = 6, cat = 'ales',
    },
    vodka = {
        item  = 'rc_vodka', name = 'Vodka',
        desc  = 'A single measure of vodka',
        price = 6, cat = 'ales',
    },
    gintonic = {
        item  = 'rc_gintonic', name = 'Gin & Tonic',
        desc  = 'Gin with tonic water and a slice of lime',
        price = 7, cat = 'ales',
    },
    rumcola = {
        item  = 'rc_rumcola', name = 'Rum & Cola',
        desc  = 'Dark rum with cola',
        price = 7, cat = 'ales',
    },
    -- Meal Deals (combos)
    piemashmeal = {
        item  = 'rc_piemashmeal', name = 'Pie & Mash Meal',
        desc  = 'Pie & Mash, Dessert & your choice of drink',
        price = 15, cat = 'combos',
    },
    fishchipsmeal = {
        item  = 'rc_fishchipsmeal', name = 'Fish & Chips Meal',
        desc  = 'Fish & Chips, Dessert & your choice of drink',
        price = 16, cat = 'combos',
    },
    sundayroastmeal = {
        item  = 'rc_sundayroastmeal', name = 'Sunday Roast Meal',
        desc  = 'Sunday Roast, Dessert & your choice of drink',
        price = 18, cat = 'combos',
    },
    ploughmansmeal = {
        item  = 'rc_ploughmansmeal', name = "Ploughman's Meal",
        desc  = "Ploughman's Lunch, chips & your choice of drink",
        price = 13, cat = 'combos',
    },
    bangersmashmeal = {
        item  = 'rc_bangersmashmeal', name = 'Bangers & Mash Meal',
        desc  = 'Bangers & Mash, Dessert & your choice of drink',
        price = 14, cat = 'combos',
    },
    sharingplattermeal = {
        item  = 'rc_sharingplattermeal', name = 'Sharing Platter Meal',
        desc  = "Fisherman's Sharing Platter, chips & your choice of drink",
        price = 23, cat = 'combos',
    },
    buffalowingsmeal = {
        item  = 'rc_buffalowingsmeal', name = 'Buffalo Wings Meal',
        desc  = 'Buffalo Wings, chips & your choice of drink',
        price = 11, cat = 'combos',
    },
    fishgoujonsmeal = {
        item  = 'rc_fishgoujonsmeal', name = 'Fish Goujons Meal',
        desc  = 'Fish Goujons, chips & your choice of drink',
        price = 11, cat = 'combos',
    },
    scampimeal = {
        item  = 'rc_scampimeal', name = 'Scampi Meal',
        desc  = 'Scampi, chips & your choice of drink',
        price = 11, cat = 'combos',
    },
}

-- Item keys staff can pick from when a meal recipe calls for an "any of"
-- drink or dessert ingredient (see the meal recipes in Recipes.Assemble
-- below). Kept as plain lists here so both the recipes and the Assembly
-- Station UI (client/cooking.lua) can share the exact same options.
Menu.MealDrinkChoices = {
    'rc_cola', 'rc_dietcola', 'rc_orangefizz', 'rc_bitterlemon', 'rc_dandelionburdock',
    'rc_gingerbeer', 'rc_lemonade', 'rc_icedtea', 'rc_orangejuice', 'rc_applejuice', 'rc_water',
}

Menu.MealDessertChoices = {
    'rc_stickytoffeepudding', 'rc_spotteddick', 'rc_jamrolypoly',
    'rc_applecrumble', 'rc_applepie', 'rc_cheesecake', 'rc_jamdoughnut',
}


Menu.MealDrinks = {
    { item = 'rc_cola',             name = 'Cola'               },
    { item = 'rc_dietcola',         name = 'Diet Cola'          },
    { item = 'rc_orangefizz',      name = 'Orange Fizz'       },
    { item = 'rc_bitterlemon',      name = 'Bitter Lemon'       },
    { item = 'rc_dandelionburdock', name = 'Dandelion & Burdock'},
    { item = 'rc_gingerbeer',       name = 'Ginger Beer'        },
    { item = 'rc_lemonade',         name = 'Lemonade'           },
    { item = 'rc_icedtea',          name = 'Iced Tea'           },
    { item = 'rc_orangejuice',      name = 'Orange Juice'       },
    { item = 'rc_applejuice',       name = 'Apple Juice'        },
    { item = 'rc_water',            name = 'Bottled Water'      },
}

-- ─── Prep Station — preps raw ingredients ready for the Fryer / Assembly ──────
Recipes.Prep = {
    rc_pastry = {
        station = 'prep', cookTime = 3000, output = 'rc_pastry',
        ingredients = { { item='rc_raw_pastry', qty=1 } },
    },
    rc_seasonedsteak = {
        station = 'prep', cookTime = 4000, output = 'rc_seasonedsteak',
        ingredients = { { item='rc_raw_steak', qty=1 } },
    },
    rc_onions = {
        station = 'prep', cookTime = 3000, output = 'rc_onions', yield = 3,
        ingredients = { { item='rc_raw_onions', qty=1 } },
    },
    rc_mash = {
        station = 'prep', cookTime = 3000, output = 'rc_mash', yield = 4,
        ingredients = { { item='rc_raw_mash', qty=1 } },
    },
    rc_cheese = {
        station = 'prep', cookTime = 3000, output = 'rc_cheese', yield = 3,
        ingredients = { { item='rc_raw_cheese', qty=1 } },
    },
}

Recipes.Fryer = {
    rc_friedsteak = {
        station = 'fryer', cookTime = 6000, output = 'rc_friedsteak',
        ingredients = { { item='rc_seasonedsteak', qty=1 } },
    },
    rc_friedfish = {
        station = 'fryer', cookTime = 6000, output = 'rc_friedfish',
        ingredients = { { item='rc_raw_fish', qty=1 } },
    },
    rc_friedsausage = {
        station = 'fryer', cookTime = 5000, output = 'rc_friedsausage',
        ingredients = { { item='rc_raw_sausage', qty=1 } },
    },
    rc_chips = {
        station = 'fryer', cookTime = 5000, output = 'rc_chips', yield = 4,
        ingredients = { { item='rc_raw_chips', qty=1 } },
    },
    rc_largechips = {
        station = 'fryer', cookTime = 5000, output = 'rc_largechips', yield = 2,
        ingredients = { { item='rc_raw_chips', qty=1 } },
    },
    rc_curlyfries = {
        station = 'fryer', cookTime = 5000, output = 'rc_curlyfries', yield = 4,
        ingredients = { { item='rc_raw_curlyfries', qty=1 } },
    },
    rc_scampi = {
        station = 'fryer', cookTime = 5000, output = 'rc_scampi', yield = 3,
        ingredients = { { item='rc_raw_scampi', qty=1 } },
    },
    rc_fishgoujons = {
        station = 'fryer', cookTime = 5000, output = 'rc_fishgoujons', yield = 3,
        ingredients = { { item='rc_raw_fishgoujons', qty=1 } },
    },
    rc_buffalowings = {
        station = 'fryer', cookTime = 5000, output = 'rc_buffalowings', yield = 4,
        ingredients = { { item='rc_raw_wings', qty=1 } },
    },
    rc_onionrings = {
        station = 'fryer', cookTime = 4000, output = 'rc_onionrings', yield = 5,
        ingredients = { { item='rc_raw_onionrings', qty=1 } },
    },
    rc_scotchegg = {
        station = 'fryer', cookTime = 4000, output = 'rc_scotchegg', yield = 4,
        ingredients = { { item='rc_raw_scotchegg', qty=1 } },
    },
    rc_cornishpasty = {
        station = 'fryer', cookTime = 4000, output = 'rc_cornishpasty',
        ingredients = { { item='rc_raw_cornishpasty', qty=1 } },
    },
}

Recipes.Assemble = {
    rc_piemash = {
        station = 'assemble', cookTime = 4000, output = 'rc_piemash',
        ingredients = {
            { item='rc_friedsteak', qty=1 }, { item='rc_pastry', qty=1 },
            { item='rc_mash', qty=1 }, { item='rc_raw_gravy', qty=1 },
        },
    },
    rc_fishchips = {
        station = 'assemble', cookTime = 4000, output = 'rc_fishchips',
        ingredients = {
            { item='rc_friedfish', qty=1 }, { item='rc_chips', qty=1 },
            { item='rc_onions', qty=1 },
        },
    },
    rc_sundayroast = {
        station = 'assemble', cookTime = 5000, output = 'rc_sundayroast',
        ingredients = {
            { item='rc_friedsteak', qty=2 },
            { item='rc_mash', qty=1 }, { item='rc_raw_gravy', qty=1 },
        },
    },
    rc_ploughmans = {
        station = 'assemble', cookTime = 3000, output = 'rc_ploughmans',
        ingredients = {
            { item='rc_cheese', qty=1 }, { item='rc_raw_crustyloaf', qty=1 },
            { item='rc_onions', qty=1 },
        },
    },
    rc_bangersmash = {
        station = 'assemble', cookTime = 4000, output = 'rc_bangersmash',
        ingredients = {
            { item='rc_friedsausage', qty=2 }, { item='rc_mash', qty=1 },
            { item='rc_raw_gravy', qty=1 },
        },
    },
    rc_sharingplatter = {
        station = 'assemble', cookTime = 4000, output = 'rc_sharingplatter',
        ingredients = {
            { item='rc_scampi', qty=1 }, { item='rc_fishgoujons', qty=1 },
            { item='rc_buffalowings', qty=1 }, { item='rc_cornishpasty', qty=1 },
        },
    },
    rc_cheesychips = {
        station = 'assemble', cookTime = 3000, output = 'rc_cheesychips',
        ingredients = { { item='rc_chips', qty=1 }, { item='rc_cheese', qty=1 } },
    },
    rc_mushypeas = {
        station = 'assemble', cookTime = 3000, output = 'rc_mushypeas', yield = 2,
        ingredients = { { item='rc_raw_mushypeasmix', qty=1 } },
    },
    rc_porkscratchings = {
        station = 'assemble', cookTime = 2000, output = 'rc_porkscratchings',
        ingredients = { { item='rc_raw_porkscratchings', qty=1 } },
    },
    rc_stickytoffeepudding = {
        station = 'assemble', cookTime = 3000, output = 'rc_stickytoffeepudding',
        ingredients = { { item='rc_raw_spongepudding', qty=1 }, { item='rc_raw_toffeesauce', qty=1 } },
    },
    rc_spotteddick = {
        station = 'assemble', cookTime = 3000, output = 'rc_spotteddick',
        ingredients = { { item='rc_raw_spongepudding', qty=1 }, { item='rc_raw_custard', qty=1 } },
    },
    rc_jamrolypoly = {
        station = 'assemble', cookTime = 3000, output = 'rc_jamrolypoly',
        ingredients = { { item='rc_raw_spongepudding', qty=1 }, { item='rc_raw_jam', qty=1 } },
    },
    -- Meal Deals — the customer's choice of drink (all 9) and, for the four
    -- big sit-down mains, a dessert too, are picked by staff at the Assembly
    -- Station when they craft the meal (see the "anyOf" ingredients below and
    -- the picker menus in client/cooking.lua). "Ploughman's", "Sharing
    -- Platter" and the bar-snack meals keep a fixed side of chips instead of
    -- a dessert.
    rc_piemashmeal = {
        station = 'assemble', cookTime = 3000, output = 'rc_piemashmeal',
        ingredients = {
            { item='rc_piemash', qty=1 },
            { anyOf = Menu.MealDrinkChoices,   qty=1 },
            { anyOf = Menu.MealDessertChoices, qty=1 },
        },
    },
    rc_fishchipsmeal = {
        station = 'assemble', cookTime = 3000, output = 'rc_fishchipsmeal',
        ingredients = {
            { item='rc_fishchips', qty=1 },
            { anyOf = Menu.MealDrinkChoices,   qty=1 },
            { anyOf = Menu.MealDessertChoices, qty=1 },
        },
    },
    rc_sundayroastmeal = {
        station = 'assemble', cookTime = 3000, output = 'rc_sundayroastmeal',
        ingredients = {
            { item='rc_sundayroast', qty=1 },
            { anyOf = Menu.MealDrinkChoices,   qty=1 },
            { anyOf = Menu.MealDessertChoices, qty=1 },
        },
    },
    rc_ploughmansmeal = {
        station = 'assemble', cookTime = 3000, output = 'rc_ploughmansmeal',
        ingredients = {
            { item='rc_ploughmans', qty=1 },
            { item='rc_chips', qty=1 },
            { anyOf = Menu.MealDrinkChoices, qty=1 },
        },
    },
    rc_bangersmashmeal = {
        station = 'assemble', cookTime = 3000, output = 'rc_bangersmashmeal',
        ingredients = {
            { item='rc_bangersmash', qty=1 },
            { anyOf = Menu.MealDrinkChoices,   qty=1 },
            { anyOf = Menu.MealDessertChoices, qty=1 },
        },
    },
    rc_sharingplattermeal = {
        station = 'assemble', cookTime = 3000, output = 'rc_sharingplattermeal',
        ingredients = {
            { item='rc_sharingplatter', qty=1 },
            { item='rc_chips', qty=1 },
            { anyOf = Menu.MealDrinkChoices, qty=1 },
        },
    },
    rc_buffalowingsmeal = {
        station = 'assemble', cookTime = 3000, output = 'rc_buffalowingsmeal',
        ingredients = {
            { item='rc_buffalowings', qty=1 },
            { item='rc_chips', qty=1 },
            { anyOf = Menu.MealDrinkChoices, qty=1 },
        },
    },
    rc_fishgoujonsmeal = {
        station = 'assemble', cookTime = 3000, output = 'rc_fishgoujonsmeal',
        ingredients = {
            { item='rc_fishgoujons', qty=1 },
            { item='rc_chips', qty=1 },
            { anyOf = Menu.MealDrinkChoices, qty=1 },
        },
    },
    rc_scampimeal = {
        station = 'assemble', cookTime = 3000, output = 'rc_scampimeal',
        ingredients = {
            { item='rc_scampi', qty=1 },
            { item='rc_chips', qty=1 },
            { anyOf = Menu.MealDrinkChoices, qty=1 },
        },
    },
}

Recipes.Dessert = {
    rc_applecrumble = {
        station = 'dessert', cookTime = 5000, output = 'rc_applecrumble', yield = 4,
        ingredients = { { item='rc_raw_crumble', qty=1 } },
    },
    rc_applepie = {
        station = 'dessert', cookTime = 5000, output = 'rc_applepie', yield = 4,
        ingredients = { { item='rc_raw_applepie', qty=1 } },
    },
    rc_cheesecake = {
        station = 'dessert', cookTime = 4000, output = 'rc_cheesecake', yield = 8,
        ingredients = { { item='rc_raw_cheesecake', qty=1 } },
    },
    rc_jamdoughnut = {
        station = 'dessert', cookTime = 4000, output = 'rc_jamdoughnut', yield = 6,
        ingredients = { { item='rc_raw_doughnut', qty=1 } },
    },
}

Recipes.All = {}
for _, r in pairs(Recipes.Prep)     do Recipes.All[r.output] = r end
for _, r in pairs(Recipes.Fryer)    do Recipes.All[r.output] = r end
for _, r in pairs(Recipes.Assemble) do Recipes.All[r.output] = r end
for _, r in pairs(Recipes.Dessert)  do Recipes.All[r.output] = r end
