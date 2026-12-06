Menu    = {}
Recipes = {}

Menu.Items = {
    -- Fish
    cod = {
        item  = 'fs_cod', name  = 'Cod',
        desc  = 'Fresh cod in crispy golden batter',
        price = 9, cat = 'fish',
    },
    haddock = {
        item  = 'fs_haddock', name  = 'Haddock',
        desc  = 'Fresh haddock in crispy golden batter',
        price = 9, cat = 'fish',
    },
    plaice = {
        item  = 'fs_plaice', name  = 'Plaice',
        desc  = 'Fresh plaice in crispy golden batter',
        price = 8, cat = 'fish',
    },
    scampi = {
        item  = 'fs_scampi', name  = 'Scampi',
        desc  = 'Breaded wholetail scampi',
        price = 8, cat = 'fish',
    },
    fishcake = {
        item  = 'fs_fishcake', name  = 'Fishcake',
        desc  = 'Battered potato & fish cake',
        price = 3, cat = 'fish',
    },
    -- Sides
    chips = {
        item  = 'fs_chips', name  = 'Chips',
        desc  = 'Crispy golden chips',
        price = 4, cat = 'sides',
    },
    largechips = {
        item  = 'fs_largechips', name  = 'Large Chips',
        desc  = 'An extra big portion of crispy chips',
        price = 5, cat = 'sides',
    },
    chipbutty = {
        item  = 'fs_chipbutty', name  = 'Chip Butty',
        desc  = 'Buttered bread roll stuffed with chips',
        price = 5, cat = 'sides',
    },
    jumbosausage = {
        item  = 'fs_jumbosausage', name  = 'Jumbo Sausage',
        desc  = 'A large grilled pork sausage',
        price = 4, cat = 'sides',
    },
    batteredsausage = {
        item  = 'fs_batteredsausage', name  = 'Battered Sausage',
        desc  = 'Sausage fried in crispy golden batter',
        price = 4, cat = 'sides',
    },
    saveloy = {
        item  = 'fs_saveloy', name  = 'Saveloy',
        desc  = 'A classic bright red chip shop sausage',
        price = 4, cat = 'sides',
    },
    -- Pies
    steakpie = {
        item  = 'fs_steakpie', name  = 'Steak Pie',
        desc  = 'Steak in rich gravy, wrapped in pastry',
        price = 6, cat = 'pies',
    },
    chickenmushroompie = {
        item  = 'fs_chickenmushroompie', name  = 'Chicken & Mushroom Pie',
        desc  = 'Chicken & mushroom in a creamy pastry',
        price = 6, cat = 'pies',
    },
    cheeseonionpie = {
        item  = 'fs_cheeseonionpie', name  = 'Cheese & Onion Pie',
        desc  = 'Cheese & onion baked in pastry',
        price = 6, cat = 'pies',
    },
    -- Chicken
    chickennuggets = {
        item  = 'fs_chickennuggets', name  = 'Chicken Nuggets',
        desc  = 'Crispy fried chicken nuggets (6pc)',
        price = 6, cat = 'chicken',
    },
    chickenstrips = {
        item  = 'fs_chickenstrips', name  = 'Chicken Strips',
        desc  = 'Crispy fried chicken strips',
        price = 7, cat = 'chicken',
    },
    -- Fizzy / cold drinks
    cola = {
        item  = 'fs_cola', name  = 'Cola',
        desc  = 'Ice cold cola',
        price = 3, cat = 'drinks',
    },
    orangepop = {
        item  = 'fs_orangepop', name  = 'Orange Pop',
        desc  = 'Fizzy orange soda',
        price = 3, cat = 'drinks',
    },
    lemonade = {
        item  = 'fs_lemonade', name  = 'Lemonade',
        desc  = 'Freshly poured lemonade',
        price = 3, cat = 'drinks',
    },
    water = {
        item  = 'fs_water', name  = 'Water',
        desc  = 'Ice cold water',
        price = 2, cat = 'drinks',
    },
    orangejuice = {
        item  = 'fs_orangejuice', name  = 'Orange Juice',
        desc  = 'Fresh squeezed orange juice',
        price = 3, cat = 'drinks',
    },
    applejuice = {
        item  = 'fs_applejuice', name  = 'Apple Juice',
        desc  = 'Fresh apple juice',
        price = 3, cat = 'drinks',
    },
    -- Hot drinks
    tea = {
        item  = 'fs_tea', name  = 'Tea',
        desc  = 'Classic tea with milk',
        price = 2, cat = 'drinks',
    },
    coffee = {
        item  = 'fs_coffee', name  = 'Coffee',
        desc  = 'Black filter coffee',
        price = 2, cat = 'drinks',
    },
    whitecoffee = {
        item  = 'fs_whitecoffee', name  = 'White Coffee',
        desc  = 'Filter coffee with milk',
        price = 2, cat = 'drinks',
    },
    hotchocolate = {
        item  = 'fs_hotchocolate', name  = 'Hot Chocolate',
        desc  = 'Creamy hot chocolate',
        price = 3, cat = 'drinks',
    },
    -- Meals - main + chips + your choice of extra, assembled at the Assembly Station
    codmeal = {
        item  = 'fs_codmeal', name  = 'Cod Meal',
        desc  = 'Cod, chips & your choice of extra',
        price = 14, cat = 'meals',
    },
    haddockmeal = {
        item  = 'fs_haddockmeal', name  = 'Haddock Meal',
        desc  = 'Haddock, chips & your choice of extra',
        price = 14, cat = 'meals',
    },
    plaicemeal = {
        item  = 'fs_plaicemeal', name  = 'Plaice Meal',
        desc  = 'Plaice, chips & your choice of extra',
        price = 13, cat = 'meals',
    },
    scampimeal = {
        item  = 'fs_scampimeal', name  = 'Scampi Meal',
        desc  = 'Scampi, chips & your choice of extra',
        price = 13, cat = 'meals',
    },
    steakpiemeal = {
        item  = 'fs_steakpiemeal', name  = 'Steak Pie Meal',
        desc  = 'Steak pie, chips & your choice of extra',
        price = 11, cat = 'meals',
    },
    chickenmushroompiemeal = {
        item  = 'fs_chickenmushroompiemeal', name  = 'Chicken & Mushroom Pie Meal',
        desc  = 'Chicken & mushroom pie, chips & your choice of extra',
        price = 11, cat = 'meals',
    },
    cheeseonionpiemeal = {
        item  = 'fs_cheeseonionpiemeal', name  = 'Cheese & Onion Pie Meal',
        desc  = 'Cheese & onion pie, chips & your choice of extra',
        price = 10, cat = 'meals',
    },
    jumbosausagemeal = {
        item  = 'fs_jumbosausagemeal', name  = 'Jumbo Sausage Meal',
        desc  = 'Jumbo sausage, chips & your choice of extra',
        price = 9, cat = 'meals',
    },
    batteredsausagemeal = {
        item  = 'fs_batteredsausagemeal', name  = 'Battered Sausage Meal',
        desc  = 'Battered sausage, chips & your choice of extra',
        price = 9, cat = 'meals',
    },
}

Menu.MealExtras = {
    { item = 'fs_mushypeas',   name = 'Mushy Peas'    },
    { item = 'fs_currysauce',  name = 'Curry Sauce'   },
    { item = 'fs_gravy',       name = 'Gravy'         },
    { item = 'fs_bakedbeans',  name = 'Baked Beans'   },
    { item = 'fs_pickledonion',name = 'Pickled Onion' },
    { item = 'fs_pickledegg',  name = 'Pickled Egg'   },
}


Recipes.Fryer = {
    fs_cod = {
        station = 'fryer', cookTime = 6000, output = 'fs_cod',
        ingredients = { { item='fs_raw_cod', qty=1 } },
    },
    fs_haddock = {
        station = 'fryer', cookTime = 6000, output = 'fs_haddock',
        ingredients = { { item='fs_raw_haddock', qty=1 } },
    },
    fs_plaice = {
        station = 'fryer', cookTime = 6000, output = 'fs_plaice',
        ingredients = { { item='fs_raw_plaice', qty=1 } },
    },
    fs_scampi = {
        station = 'fryer', cookTime = 5000, output = 'fs_scampi',
        ingredients = { { item='fs_raw_scampi', qty=1 } },
    },
    fs_fishcake = {
        station = 'fryer', cookTime = 4000, output = 'fs_fishcake',
        ingredients = { { item='fs_raw_fishcake', qty=1 } },
    },
    fs_chips = {
        station = 'fryer', cookTime = 5000, output = 'fs_chips',
        ingredients = { { item='fs_raw_chips', qty=1 } },
    },
    fs_largechips = {
        station = 'fryer', cookTime = 5000, output = 'fs_largechips',
        ingredients = { { item='fs_raw_chips', qty=2 } },
    },
    fs_jumbosausage = {
        station = 'fryer', cookTime = 6000, output = 'fs_jumbosausage',
        ingredients = { { item='fs_raw_jumbosausage', qty=1 } },
    },
    fs_batteredsausage = {
        station = 'fryer', cookTime = 6000, output = 'fs_batteredsausage',
        ingredients = { { item='fs_raw_sausage', qty=1 } },
    },
    fs_saveloy = {
        station = 'fryer', cookTime = 5000, output = 'fs_saveloy',
        ingredients = { { item='fs_raw_saveloy', qty=1 } },
    },
    fs_chickennuggets = {
        station = 'fryer', cookTime = 5000, output = 'fs_chickennuggets',
        ingredients = { { item='fs_raw_nuggets', qty=1 } },
    },
    fs_chickenstrips = {
        station = 'fryer', cookTime = 5000, output = 'fs_chickenstrips',
        ingredients = { { item='fs_raw_strips', qty=1 } },
    },
}

-- Pie Warmer: frozen pie -> warmed pie ready to serve
Recipes.Pies = {
    fs_steakpie = {
        station = 'warmer', cookTime = 6000, output = 'fs_steakpie',
        ingredients = { { item='fs_raw_steakpie', qty=1 } },
    },
    fs_chickenmushroompie = {
        station = 'warmer', cookTime = 6000, output = 'fs_chickenmushroompie',
        ingredients = { { item='fs_raw_chickenmushroompie', qty=1 } },
    },
    fs_cheeseonionpie = {
        station = 'warmer', cookTime = 6000, output = 'fs_cheeseonionpie',
        ingredients = { { item='fs_raw_cheeseonionpie', qty=1 } },
    },
}

local MEAL_EXTRAS_LIST = {
    'fs_mushypeas', 'fs_currysauce', 'fs_gravy', 'fs_bakedbeans', 'fs_pickledonion', 'fs_pickledegg',
}

Recipes.Assemble = {
    fs_chipbutty = {
        station = 'assemble', cookTime = 4000, output = 'fs_chipbutty', yield = 2,
        ingredients = {
            { item='fs_buttered_bread_roll', qty=2 }, { item='fs_chips', qty=1 },
        },
    },
    fs_codmeal = {
        station = 'assemble', cookTime = 4000, output = 'fs_codmeal',
        ingredients = {
            { item='fs_cod', qty=1 }, { item='fs_chips', qty=1 }, { anyOf=MEAL_EXTRAS_LIST, qty=1 },
        },
    },
    fs_haddockmeal = {
        station = 'assemble', cookTime = 4000, output = 'fs_haddockmeal',
        ingredients = {
            { item='fs_haddock', qty=1 }, { item='fs_chips', qty=1 }, { anyOf=MEAL_EXTRAS_LIST, qty=1 },
        },
    },
    fs_plaicemeal = {
        station = 'assemble', cookTime = 4000, output = 'fs_plaicemeal',
        ingredients = {
            { item='fs_plaice', qty=1 }, { item='fs_chips', qty=1 }, { anyOf=MEAL_EXTRAS_LIST, qty=1 },
        },
    },
    fs_scampimeal = {
        station = 'assemble', cookTime = 4000, output = 'fs_scampimeal',
        ingredients = {
            { item='fs_scampi', qty=1 }, { item='fs_chips', qty=1 }, { anyOf=MEAL_EXTRAS_LIST, qty=1 },
        },
    },
    fs_steakpiemeal = {
        station = 'assemble', cookTime = 4000, output = 'fs_steakpiemeal',
        ingredients = {
            { item='fs_steakpie', qty=1 }, { item='fs_chips', qty=1 }, { anyOf=MEAL_EXTRAS_LIST, qty=1 },
        },
    },
    fs_chickenmushroompiemeal = {
        station = 'assemble', cookTime = 4000, output = 'fs_chickenmushroompiemeal',
        ingredients = {
            { item='fs_chickenmushroompie', qty=1 }, { item='fs_chips', qty=1 }, { anyOf=MEAL_EXTRAS_LIST, qty=1 },
        },
    },
    fs_cheeseonionpiemeal = {
        station = 'assemble', cookTime = 4000, output = 'fs_cheeseonionpiemeal',
        ingredients = {
            { item='fs_cheeseonionpie', qty=1 }, { item='fs_chips', qty=1 }, { anyOf=MEAL_EXTRAS_LIST, qty=1 },
        },
    },
    fs_jumbosausagemeal = {
        station = 'assemble', cookTime = 4000, output = 'fs_jumbosausagemeal',
        ingredients = {
            { item='fs_jumbosausage', qty=1 }, { item='fs_chips', qty=1 }, { anyOf=MEAL_EXTRAS_LIST, qty=1 },
        },
    },
    fs_batteredsausagemeal = {
        station = 'assemble', cookTime = 4000, output = 'fs_batteredsausagemeal',
        ingredients = {
            { item='fs_batteredsausage', qty=1 }, { item='fs_chips', qty=1 }, { anyOf=MEAL_EXTRAS_LIST, qty=1 },
        },
    },
}

Recipes.Hob = {
    fs_gravy = {
        station = 'hob', cookTime = 4000, output = 'fs_gravy', yield = 1,
        ingredients = { { item='fs_gravygranules', qty=1 } },
    },
    fs_currysauce = {
        station = 'hob', cookTime = 4000, output = 'fs_currysauce', yield = 1,
        ingredients = { { item='fs_currygranules', qty=1 } },
    },
    fs_mushypeas = {
        station = 'hob', cookTime = 5000, output = 'fs_mushypeas', yield = 3,
        ingredients = { { item='fs_mushypeastin', qty=1 } },
    },
    fs_bakedbeans = {
        station = 'hob', cookTime = 5000, output = 'fs_bakedbeans', yield = 3,
        ingredients = { { item='fs_bakedbeanstin', qty=1 } },
    },
}

Recipes.All = {}
for _, r in pairs(Recipes.Fryer)    do Recipes.All[r.output] = r end
for _, r in pairs(Recipes.Pies)     do Recipes.All[r.output] = r end
for _, r in pairs(Recipes.Assemble) do Recipes.All[r.output] = r end
for _, r in pairs(Recipes.Hob)      do Recipes.All[r.output] = r end
