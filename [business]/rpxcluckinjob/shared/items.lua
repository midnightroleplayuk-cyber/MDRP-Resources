Menu    = {}
Recipes = {}

Menu.Items = {
    -- Burgers & wraps
    chickenburger = {
        item  = 'cb_chickenburger', name = 'Chicken Burger',
        desc  = 'Crispy fried chicken fillet, lettuce & tomato in a toasted bun',
        price = 9, cat = 'mains',
    },
    spicychickenburger = {
        item  = 'cb_spicychickenburger', name = 'Spicy Chicken Burger',
        desc  = 'Crispy fried chicken fillet with spicy sauce & lettuce',
        price = 9, cat = 'mains',
    },
    doublechickenburger = {
        item  = 'cb_doublechickenburger', name = 'Double Chicken Burger',
        desc  = 'Two crispy fried fillets, cheese, lettuce & tomato',
        price = 12, cat = 'mains',
    },
    chickenwrap = {
        item  = 'cb_chickenwrap', name = 'Chicken Wrap',
        desc  = 'Crispy chicken fillet & lettuce wrapped in a soft tortilla',
        price = 8, cat = 'mains',
    },
    spicywrap = {
        item  = 'cb_spicywrap', name = 'Spicy Wrap',
        desc  = 'Crispy chicken fillet with spicy sauce in a soft tortilla',
        price = 8, cat = 'mains',
    },
    -- Fried chicken
    nuggets = {
        item  = 'cb_nuggets', name = 'Chicken Nuggets',
        desc  = 'Bite-sized crispy fried chicken nuggets (6pc)',
        price = 6, cat = 'chicken',
    },
    strips = {
        item  = 'cb_strips', name = 'Chicken Strips',
        desc  = 'Crispy fried chicken strips',
        price = 7, cat = 'chicken',
    },
    hotwings = {
        item  = 'cb_hotwings', name = 'Hot Wings',
        desc  = 'Spicy fried chicken wings',
        price = 7, cat = 'chicken',
    },
    popcornchicken = {
        item  = 'cb_popcornchicken', name = 'Popcorn Chicken',
        desc  = 'Bite-sized crispy popcorn chicken',
        price = 6, cat = 'chicken',
    },
    bucket = {
        item  = 'cb_bucket', name = "Chicken Bucket",
        desc  = 'A bucket of nuggets, strips, wings & popcorn chicken',
        price = 18, cat = 'chicken',
    },
    -- Sides
    fries = {
        item  = 'cb_fries', name = 'Regular Fries',
        desc  = 'Crispy golden fries',
        price = 3, cat = 'sides',
    },
    largefries = {
        item  = 'cb_largefries', name = 'Large Fries',
        desc  = 'An extra big portion of crispy fries',
        price = 4, cat = 'sides',
    },
    curlyfries = {
        item  = 'cb_curlyfries', name = 'Curly Fries',
        desc  = 'Seasoned crispy curly fries',
        price = 4, cat = 'sides',
    },
    loadedfries = {
        item  = 'cb_loadedfries', name = 'Loaded Fries',
        desc  = 'Fries topped with melted cheese',
        price = 6, cat = 'sides',
    },
    onionrings = {
        item  = 'cb_onionrings', name = 'Onion Rings',
        desc  = 'Crispy battered onion rings',
        price = 4, cat = 'sides',
    },
    mozzsticks = {
        item  = 'cb_mozzsticks', name = 'Mozzarella Sticks',
        desc  = 'Golden fried mozzarella sticks',
        price = 5, cat = 'sides',
    },
    coleslaw = {
        item  = 'cb_coleslaw', name = 'Coleslaw',
        desc  = 'Fresh creamy coleslaw',
        price = 3, cat = 'sides',
    },
    corn = {
        item  = 'cb_corn', name = 'Corn on the Cob',
        desc  = 'Buttered corn on the cob',
        price = 3, cat = 'sides',
    },
    -- Desserts
    chocsundae = {
        item  = 'cb_chocsundae', name = 'Chocolate Sundae',
        desc  = 'Soft-serve ice cream with chocolate syrup',
        price = 4, cat = 'desserts',
    },
    vanillasundae = {
        item  = 'cb_vanillasundae', name = 'Vanilla Sundae',
        desc  = 'Soft-serve ice cream with vanilla syrup',
        price = 4, cat = 'desserts',
    },
    strawsundae = {
        item  = 'cb_strawsundae', name = 'Strawberry Sundae',
        desc  = 'Soft-serve ice cream with strawberry syrup',
        price = 4, cat = 'desserts',
    },
    brownie = {
        item  = 'cb_brownie', name = 'Chocolate Brownie',
        desc  = 'Warm rich chocolate brownie',
        price = 4, cat = 'desserts',
    },
    applepie = {
        item  = 'cb_applepie', name = 'Apple Pie',
        desc  = 'Warm apple pie in flaky pastry',
        price = 4, cat = 'desserts',
    },
    cookie = {
        item  = 'cb_cookie', name = 'Chocolate Cookie',
        desc  = 'Freshly baked chocolate chip cookie',
        price = 3, cat = 'desserts',
    },
    donut = {
        item  = 'cb_donut', name = 'Donut',
        desc  = 'Glazed ring donut',
        price = 3, cat = 'desserts',
    },
    -- Cold drinks
    cola = {
        item  = 'cb_cola', name = 'Cola',
        desc  = 'Ice cold cola',
        price = 3, cat = 'drinks',
    },
    dietcola = {
        item  = 'cb_dietcola', name = 'Diet Cola',
        desc  = 'Ice cold diet cola',
        price = 3, cat = 'drinks',
    },
    orangepop = {
        item  = 'cb_orangepop', name = 'Orange Pop',
        desc  = 'Fizzy orange soda',
        price = 3, cat = 'drinks',
    },
    lemonlime = {
        item  = 'cb_lemonlime', name = 'Lemon Lime',
        desc  = 'Crisp fizzy lemon-lime soda',
        price = 3, cat = 'drinks',
    },
    cherrysoda = {
        item  = 'cb_cherrysoda', name = 'Cherry Soda',
        desc  = 'Sweet fizzy cherry soda',
        price = 3, cat = 'drinks',
    },
    rootbeer = {
        item  = 'cb_rootbeer', name = 'Root Beer',
        desc  = 'Classic fizzy root beer',
        price = 3, cat = 'drinks',
    },
    lemonade = {
        item  = 'cb_lemonade', name = 'Lemonade',
        desc  = 'Freshly poured lemonade',
        price = 3, cat = 'drinks',
    },
    icedtea = {
        item  = 'cb_icedtea', name = 'Iced Tea',
        desc  = 'Chilled sweet iced tea',
        price = 3, cat = 'drinks',
    },
    orangejuice = {
        item  = 'cb_orangejuice', name = 'Orange Juice',
        desc  = 'Fresh squeezed orange juice',
        price = 3, cat = 'drinks',
    },
    applejuice = {
        item  = 'cb_applejuice', name = 'Apple Juice',
        desc  = 'Fresh apple juice',
        price = 3, cat = 'drinks',
    },
    water = {
        item  = 'cb_water', name = 'Bottled Water',
        desc  = 'Ice cold bottled water',
        price = 2, cat = 'drinks',
    },
    -- Milkshakes
    chocshake = {
        item  = 'cb_chocshake', name = 'Chocolate Milkshake',
        desc  = 'Thick creamy chocolate milkshake',
        price = 5, cat = 'shakes',
    },
    vanillashake = {
        item  = 'cb_vanillashake', name = 'Vanilla Milkshake',
        desc  = 'Thick creamy vanilla milkshake',
        price = 5, cat = 'shakes',
    },
    strawshake = {
        item  = 'cb_strawshake', name = 'Strawberry Milkshake',
        desc  = 'Thick creamy strawberry milkshake',
        price = 5, cat = 'shakes',
    },
    -- Hot drinks
    coffee = {
        item  = 'cb_coffee', name = 'Coffee',
        desc  = 'Freshly brewed coffee',
        price = 2, cat = 'drinks',
    },
    tea = {
        item  = 'cb_tea', name = 'Tea',
        desc  = 'Classic tea with milk',
        price = 2, cat = 'drinks',
    },
    hotchoc = {
        item  = 'cb_hotchoc', name = 'Hot Chocolate',
        desc  = 'Creamy hot chocolate',
        price = 3, cat = 'drinks',
    },
    -- Combo meals — main + fries + your choice of drink, assembled at the Assembly Station
    chickenburgermeal = {
        item  = 'cb_chickenburgermeal', name = 'Chicken Burger Meal',
        desc  = 'Chicken Burger, fries & your choice of drink',
        price = 13, cat = 'combos',
    },
    spicychickenburgermeal = {
        item  = 'cb_spicychickenburgermeal', name = 'Spicy Chicken Burger Meal',
        desc  = 'Spicy Chicken Burger, fries & your choice of drink',
        price = 13, cat = 'combos',
    },
    doublechickenburgermeal = {
        item  = 'cb_doublechickenburgermeal', name = 'Double Chicken Burger Meal',
        desc  = 'Double Chicken Burger, fries & your choice of drink',
        price = 16, cat = 'combos',
    },
    chickenwrapmeal = {
        item  = 'cb_chickenwrapmeal', name = 'Chicken Wrap Meal',
        desc  = 'Chicken Wrap, fries & your choice of drink',
        price = 12, cat = 'combos',
    },
    spicywrapmeal = {
        item  = 'cb_spicywrapmeal', name = 'Spicy Wrap Meal',
        desc  = 'Spicy Wrap, fries & your choice of drink',
        price = 12, cat = 'combos',
    },
    bucketmeal = {
        item  = 'cb_bucketmeal', name = 'Bucket Meal',
        desc  = 'Chicken Bucket, fries & your choice of drink',
        price = 21, cat = 'combos',
    },
    hotwingsmeal = {
        item  = 'cb_hotwingsmeal', name = 'Hot Wings Meal',
        desc  = 'Hot Wings, fries & your choice of drink',
        price = 11, cat = 'combos',
    },
    stripsmeal = {
        item  = 'cb_stripsmeal', name = 'Chicken Strips Meal',
        desc  = 'Chicken Strips, fries & your choice of drink',
        price = 11, cat = 'combos',
    },
    nuggetsmeal = {
        item  = 'cb_nuggetsmeal', name = 'Nuggets Meal',
        desc  = 'Chicken Nuggets, fries & your choice of drink',
        price = 10, cat = 'combos',
    },
}

Menu.MealDrinks = {
    { item = 'cb_cola',        name = 'Cola'        },
    { item = 'cb_dietcola',    name = 'Diet Cola'    },
    { item = 'cb_orangepop',   name = 'Orange Pop'   },
    { item = 'cb_lemonlime',   name = 'Lemon Lime'   },
    { item = 'cb_cherrysoda',  name = 'Cherry Soda'  },
    { item = 'cb_rootbeer',    name = 'Root Beer'    },
    { item = 'cb_lemonade',    name = 'Lemonade'     },
    { item = 'cb_icedtea',     name = 'Iced Tea'     },
    { item = 'cb_orangejuice', name = 'Orange Juice' },
    { item = 'cb_applejuice',  name = 'Apple Juice'  },
    { item = 'cb_water',       name = 'Bottled Water'},
}

-- ─── Prep Station — preps raw ingredients ready for the Fryer / Assembly ──────
Recipes.Prep = {
    cb_buns = {
        station = 'prep', cookTime = 3000, output = 'cb_buns',
        ingredients = { { item='cb_raw_buns', qty=1 } },
    },
    cb_breadedfillet = {
        station = 'prep', cookTime = 4000, output = 'cb_breadedfillet',
        ingredients = { { item='cb_raw_chicken', qty=1 } },
    },
    cb_lettuce = {
        station = 'prep', cookTime = 3000, output = 'cb_lettuce', yield = 3,
        ingredients = { { item='cb_raw_lettuce', qty=1 } },
    },
    cb_tomato = {
        station = 'prep', cookTime = 3000, output = 'cb_tomato', yield = 3,
        ingredients = { { item='cb_raw_tomato', qty=1 } },
    },
    cb_cheese = {
        station = 'prep', cookTime = 3000, output = 'cb_cheese', yield = 3,
        ingredients = { { item='cb_raw_cheese', qty=1 } },
    },
}

Recipes.Fryer = {
    cb_friedfillet = {
        station = 'fryer', cookTime = 6000, output = 'cb_friedfillet',
        ingredients = { { item='cb_breadedfillet', qty=1 } },
    },
    cb_fries = {
        station = 'fryer', cookTime = 5000, output = 'cb_fries',
        ingredients = { { item='cb_raw_fries', qty=1 } },
    },
    cb_largefries = {
        station = 'fryer', cookTime = 5000, output = 'cb_largefries',
        ingredients = { { item='cb_raw_fries', qty=2 } },
    },
    cb_curlyfries = {
        station = 'fryer', cookTime = 5000, output = 'cb_curlyfries',
        ingredients = { { item='cb_raw_curlyfries', qty=1 } },
    },
    cb_nuggets = {
        station = 'fryer', cookTime = 5000, output = 'cb_nuggets',
        ingredients = { { item='cb_raw_nuggets', qty=1 } },
    },
    cb_strips = {
        station = 'fryer', cookTime = 5000, output = 'cb_strips',
        ingredients = { { item='cb_raw_strips', qty=1 } },
    },
    cb_hotwings = {
        station = 'fryer', cookTime = 5000, output = 'cb_hotwings',
        ingredients = { { item='cb_raw_wings', qty=1 } },
    },
    cb_popcornchicken = {
        station = 'fryer', cookTime = 5000, output = 'cb_popcornchicken',
        ingredients = { { item='cb_raw_popcorn', qty=1 } },
    },
    cb_onionrings = {
        station = 'fryer', cookTime = 4000, output = 'cb_onionrings',
        ingredients = { { item='cb_raw_onionrings', qty=1 } },
    },
    cb_mozzsticks = {
        station = 'fryer', cookTime = 4000, output = 'cb_mozzsticks',
        ingredients = { { item='cb_raw_mozzsticks', qty=1 } },
    },
}

Recipes.Assemble = {
    cb_chickenburger = {
        station = 'assemble', cookTime = 4000, output = 'cb_chickenburger',
        ingredients = {
            { item='cb_friedfillet', qty=1 }, { item='cb_buns', qty=1 },
            { item='cb_lettuce', qty=1 }, { item='cb_tomato', qty=1 },
        },
    },
    cb_spicychickenburger = {
        station = 'assemble', cookTime = 4000, output = 'cb_spicychickenburger',
        ingredients = {
            { item='cb_friedfillet', qty=1 }, { item='cb_buns', qty=1 },
            { item='cb_lettuce', qty=1 }, { item='cb_raw_spicysauce', qty=1 },
        },
    },
    cb_doublechickenburger = {
        station = 'assemble', cookTime = 5000, output = 'cb_doublechickenburger',
        ingredients = {
            { item='cb_friedfillet', qty=2 }, { item='cb_buns', qty=1 },
            { item='cb_cheese', qty=1 }, { item='cb_lettuce', qty=1 },
        },
    },
    cb_chickenwrap = {
        station = 'assemble', cookTime = 4000, output = 'cb_chickenwrap',
        ingredients = {
            { item='cb_friedfillet', qty=1 }, { item='cb_raw_tortilla', qty=1 },
            { item='cb_lettuce', qty=1 },
        },
    },
    cb_spicywrap = {
        station = 'assemble', cookTime = 4000, output = 'cb_spicywrap',
        ingredients = {
            { item='cb_friedfillet', qty=1 }, { item='cb_raw_tortilla', qty=1 },
            { item='cb_raw_spicysauce', qty=1 },
        },
    },
    cb_bucket = {
        station = 'assemble', cookTime = 4000, output = 'cb_bucket',
        ingredients = {
            { item='cb_nuggets', qty=1 }, { item='cb_strips', qty=1 },
            { item='cb_hotwings', qty=1 }, { item='cb_popcornchicken', qty=1 },
        },
    },
    cb_loadedfries = {
        station = 'assemble', cookTime = 3000, output = 'cb_loadedfries',
        ingredients = { { item='cb_fries', qty=1 }, { item='cb_cheese', qty=1 } },
    },
    cb_coleslaw = {
        station = 'assemble', cookTime = 3000, output = 'cb_coleslaw', yield = 2,
        ingredients = { { item='cb_raw_coleslawmix', qty=1 } },
    },
    cb_corn = {
        station = 'assemble', cookTime = 4000, output = 'cb_corn',
        ingredients = { { item='cb_raw_corn', qty=1 } },
    },
    cb_chocsundae = {
        station = 'assemble', cookTime = 3000, output = 'cb_chocsundae',
        ingredients = { { item='cb_raw_icecream', qty=1 }, { item='cb_raw_chocsyrup', qty=1 } },
    },
    cb_vanillasundae = {
        station = 'assemble', cookTime = 3000, output = 'cb_vanillasundae',
        ingredients = { { item='cb_raw_icecream', qty=1 }, { item='cb_raw_vanillasyrup', qty=1 } },
    },
    cb_strawsundae = {
        station = 'assemble', cookTime = 3000, output = 'cb_strawsundae',
        ingredients = { { item='cb_raw_icecream', qty=1 }, { item='cb_raw_strawsyrup', qty=1 } },
    },
    -- Combo meals — main + fries, choice of drink poured separately at the till
    cb_chickenburgermeal = {
        station = 'assemble', cookTime = 3000, output = 'cb_chickenburgermeal',
        ingredients = { { item='cb_chickenburger', qty=1 }, { item='cb_fries', qty=1 } },
    },
    cb_spicychickenburgermeal = {
        station = 'assemble', cookTime = 3000, output = 'cb_spicychickenburgermeal',
        ingredients = { { item='cb_spicychickenburger', qty=1 }, { item='cb_fries', qty=1 } },
    },
    cb_doublechickenburgermeal = {
        station = 'assemble', cookTime = 3000, output = 'cb_doublechickenburgermeal',
        ingredients = { { item='cb_doublechickenburger', qty=1 }, { item='cb_fries', qty=1 } },
    },
    cb_chickenwrapmeal = {
        station = 'assemble', cookTime = 3000, output = 'cb_chickenwrapmeal',
        ingredients = { { item='cb_chickenwrap', qty=1 }, { item='cb_fries', qty=1 } },
    },
    cb_spicywrapmeal = {
        station = 'assemble', cookTime = 3000, output = 'cb_spicywrapmeal',
        ingredients = { { item='cb_spicywrap', qty=1 }, { item='cb_fries', qty=1 } },
    },
    cb_bucketmeal = {
        station = 'assemble', cookTime = 3000, output = 'cb_bucketmeal',
        ingredients = { { item='cb_bucket', qty=1 }, { item='cb_fries', qty=1 } },
    },
    cb_hotwingsmeal = {
        station = 'assemble', cookTime = 3000, output = 'cb_hotwingsmeal',
        ingredients = { { item='cb_hotwings', qty=1 }, { item='cb_fries', qty=1 } },
    },
    cb_stripsmeal = {
        station = 'assemble', cookTime = 3000, output = 'cb_stripsmeal',
        ingredients = { { item='cb_strips', qty=1 }, { item='cb_fries', qty=1 } },
    },
    cb_nuggetsmeal = {
        station = 'assemble', cookTime = 3000, output = 'cb_nuggetsmeal',
        ingredients = { { item='cb_nuggets', qty=1 }, { item='cb_fries', qty=1 } },
    },
}

Recipes.Dessert = {
    cb_brownie = {
        station = 'dessert', cookTime = 5000, output = 'cb_brownie',
        ingredients = { { item='cb_raw_brownie', qty=1 } },
    },
    cb_applepie = {
        station = 'dessert', cookTime = 5000, output = 'cb_applepie',
        ingredients = { { item='cb_raw_applepie', qty=1 } },
    },
    cb_cookie = {
        station = 'dessert', cookTime = 4000, output = 'cb_cookie',
        ingredients = { { item='cb_raw_cookie', qty=1 } },
    },
    cb_donut = {
        station = 'dessert', cookTime = 4000, output = 'cb_donut',
        ingredients = { { item='cb_raw_donut', qty=1 } },
    },
}

Recipes.All = {}
for _, r in pairs(Recipes.Prep)     do Recipes.All[r.output] = r end
for _, r in pairs(Recipes.Fryer)    do Recipes.All[r.output] = r end
for _, r in pairs(Recipes.Assemble) do Recipes.All[r.output] = r end
for _, r in pairs(Recipes.Dessert)  do Recipes.All[r.output] = r end
