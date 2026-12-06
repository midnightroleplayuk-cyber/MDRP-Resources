Menu    = {}
Recipes = {}

Menu.Items = {
    heartstopper = {
        item  = 'bs_heartstopper', name  = 'Heartstopper',
        desc  = 'Double patty, double cheese, lettuce, tomato & pickles',
        price = 25, cat = 'burgers',
    },
    bleeder = {
        item  = 'bs_bleeder', name  = 'Bleeder',
        desc  = 'Classic single patty with cheese & sauce',
        price = 24, cat = 'burgers',
    },
    torpedo = {
        item  = 'bs_torpedo', name  = 'Torpedo',
        desc  = 'Triple cheese, double patty, sliced bacon',
        price = 27, cat = 'burgers',
    },
    fries = {
        item  = 'bs_fries', name  = 'Fries',
        desc  = 'Crispy golden fries',
        price = 6,  cat = 'sides',
    },
    nuggets = {
        item  = 'bs_nuggets', name  = 'Nuggets (10pc)',
        desc  = 'With BBQ sauce',
        price = 12, cat = 'sides',
    },
    onion_rings = {
        item  = 'bs_onion_rings', name  = 'Onion Rings',
        desc  = 'Beer-battered crispy rings',
        price = 7,  cat = 'sides',
    },
    chicken_wrap = {
        item  = 'bs_chicken_wrap', name  = 'Chicken Wrap',
        desc  = 'Grilled chicken, lettuce & sauce',
        price = 20, cat = 'wraps',
    },
    cola_small = {
        item  = 'bs_cola_small', name  = 'Cola Small',
        desc  = 'BurgerShot Cola',
        price = 3,  cat = 'drinks',
    },
    cola_medium = {
        item  = 'bs_cola_medium', name  = 'Cola Medium',
        desc  = 'BurgerShot Cola',
        price = 4,  cat = 'drinks',
    },
    cola_large = {
        item  = 'bs_cola_large', name  = 'Cola Large',
        desc  = 'BurgerShot Cola',
        price = 5,  cat = 'drinks',
    },
    latte = {
        item  = 'bs_latte', name  = 'Latte',
        desc  = 'Smooth espresso with steamed milk',
        price = 4,  cat = 'drinks',
    },
    cappuccino = {
        item  = 'bs_cappuccino', name  = 'Cappuccino',
        desc  = 'Rich espresso with frothy milk',
        price = 4,  cat = 'drinks',
    },
    hot_chocolate = {
        item  = 'bs_hot_chocolate', name  = 'Hot Chocolate',
        desc  = 'Creamy hot chocolate',
        price = 3,  cat = 'drinks',
    },
    espresso = {
        item  = 'bs_espresso', name  = 'Espresso',
        desc  = 'Strong single shot',
        price = 3,  cat = 'drinks',
    },
    tea = {
        item  = 'bs_tea', name  = 'Tea',
        desc  = 'Classic tea, milk & two sugars',
        price = 2,  cat = 'drinks',
    },
    -- Slushies
    slushie_blue = {
        item  = 'bs_slushie_blue', name  = 'Blue Raspberry Slushie',
        desc  = 'Ice cold blue raspberry',
        price = 5,  cat = 'drinks',
    },
    slushie_red = {
        item  = 'bs_slushie_red', name  = 'Strawberry Slushie',
        desc  = 'Ice cold strawberry',
        price = 5,  cat = 'drinks',
    },
    slushie_green = {
        item  = 'bs_slushie_green', name  = 'Lime Slushie',
        desc  = 'Ice cold lime',
        price = 5,  cat = 'drinks',
    },
    -- Milkshakes
    milkshake_choc = {
        item  = 'bs_milkshake_choc', name  = 'Chocolate Milkshake',
        desc  = 'Thick chocolate milkshake',
        price = 7,  cat = 'drinks',
    },
    milkshake_straw = {
        item  = 'bs_milkshake_straw', name  = 'Strawberry Milkshake',
        desc  = 'Thick strawberry milkshake',
        price = 7,  cat = 'drinks',
    },
    milkshake_van = {
        item  = 'bs_milkshake_van', name  = 'Vanilla Milkshake',
        desc  = 'Thick vanilla milkshake',
        price = 7,  cat = 'drinks',
    },
    -- Soft drinks
    orange_juice = {
        item  = 'bs_orange_juice', name  = 'Orange Juice',
        desc  = 'Fresh squeezed OJ',
        price = 4,  cat = 'drinks',
    },
    apple_juice = {
        item  = 'bs_apple_juice', name  = 'Apple Juice',
        desc  = 'Fresh apple juice',
        price = 4,  cat = 'drinks',
    },
    lemonade = {
        item  = 'bs_lemonade', name  = 'Lemonade',
        desc  = 'Freshly squeezed lemonade',
        price = 4,  cat = 'drinks',
    },
    water = {
        item  = 'bs_water', name  = 'Water',
        desc  = 'Ice cold water',
        price = 2,  cat = 'drinks',
    },
    heartstopper_meal = {
        item  = 'bs_heartstopper_meal', name  = 'Heartstopper Meal',
        desc  = 'Burger + Fries + Cola (L)',
        price = 45, cat = 'meals',
    },
    bleeder_meal = {
        item  = 'bs_bleeder_meal', name  = 'Bleeder Meal',
        desc  = 'Burger + Fries + Cola (L)',
        price = 44, cat = 'meals',
    },
    torpedo_meal = {
        item  = 'bs_torpedo_meal', name  = 'Torpedo Meal',
        desc  = 'Burger + Fries + Cola (L)',
        price = 44, cat = 'meals',
    },
}

Recipes.Burgers = {
    bs_bleeder = {
        station = 'grill', cookTime = 8000, output = 'bs_bleeder',
        ingredients = {
            { item='bs_sliced_bun', qty=1 }, { item='bs_cooked_patty', qty=1 },
            { item='bs_cheese', qty=1 },     { item='bs_sauce', qty=1 },
        },
    },
    bs_heartstopper = {
        station = 'grill', cookTime = 8000, output = 'bs_heartstopper',
        ingredients = {
            { item='bs_sliced_bun', qty=1 },      { item='bs_cooked_patty', qty=2 },
            { item='bs_cheese', qty=2 },           { item='bs_sliced_tomato', qty=1 },
            { item='bs_lettuce_leaves', qty=1 },   { item='bs_sliced_pickles', qty=1 },
            { item='bs_sauce', qty=1 },
        },
    },
    bs_torpedo = {
        station = 'grill', cookTime = 8000, output = 'bs_torpedo',
        ingredients = {
            { item='bs_sliced_bun', qty=1 },     { item='bs_cooked_patty', qty=2 },
            { item='bs_cheese', qty=3 },          { item='bs_sliced_tomato', qty=1 },
            { item='bs_lettuce_leaves', qty=1 },  { item='bs_sliced_bacon', qty=2 },
            { item='bs_sauce', qty=1 },
        },
    },
}

Recipes.Sides = {
    bs_fries = {
        station = 'fryer', cookTime = 6000, output = 'bs_fries',
        ingredients = { { item='bs_raw_fries', qty=1 } },
    },
    bs_nuggets = {
        station = 'fryer', cookTime = 6000, output = 'bs_nuggets',
        ingredients = { { item='bs_nuggets_frozen', qty=1 } },
    },
    bs_onion_rings = {
        station = 'fryer', cookTime = 6000, output = 'bs_onion_rings',
        ingredients = { { item='bs_sliced_onion', qty=1 } },
    },
}

Recipes.Wraps = {
    bs_chicken_wrap = {
        station = 'assemble', cookTime = 4000, output = 'bs_chicken_wrap',
        ingredients = {
            { item='bs_tortilla', qty=1 },       { item='bs_lettuce_leaves', qty=1 },
            { item='bs_chicken_fillet', qty=1 }, { item='bs_sliced_bacon', qty=1 },
            { item='bs_sliced_onion', qty=1 },   { item='bs_sauce', qty=1 },
        },
    },
}

Recipes.All = {}
for _, r in pairs(Recipes.Burgers) do Recipes.All[r.output] = r end
for _, r in pairs(Recipes.Sides)   do Recipes.All[r.output] = r end
for _, r in pairs(Recipes.Wraps)   do Recipes.All[r.output] = r end
