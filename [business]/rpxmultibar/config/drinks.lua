Config.Drinks = {}

-- ---------- Cocktails ----------
Config.Drinks['whiskey_coke'] = { label = 'Whiskey Cola', category = 'Cocktails', ingredients = { whiskey = 1, cola = 1, ice = 1 }, alcohol = 20, price = 12, craftTime = 5000 }
Config.Drinks['mojito'] = { label = 'Mojito', category = 'Cocktails', ingredients = { rum = 1, lime = 1, mint = 1, sugar = 1, ice = 1 }, alcohol = 15, price = 14, craftTime = 6000 }
Config.Drinks['long_island'] = { label = 'Long Island Iced Tea', category = 'Cocktails', ingredients = { vodka = 1, gin = 1, rum = 1, tequila = 1, cola = 1 }, alcohol = 35, price = 16, craftTime = 7000 }
Config.Drinks['margarita'] = { label = 'Margarita', category = 'Cocktails', ingredients = { tequila = 1, lime = 1, salt = 1 }, alcohol = 18, price = 13, craftTime = 6000 }
Config.Drinks['pina_colada'] = { label = 'Pina Colada', category = 'Cocktails', ingredients = { rum = 1, pineapple = 1, coconut = 1 }, alcohol = 16, price = 15, craftTime = 6000 }
Config.Drinks['cosmopolitan'] = { label = 'Cosmopolitan', category = 'Cocktails', ingredients = { vodka = 1, lime = 1, sugar = 1 }, alcohol = 22, price = 14, craftTime = 6000 }
Config.Drinks['old_fashioned'] = { label = 'Old Fashioned', category = 'Cocktails', ingredients = { whiskey = 2, sugar = 1, ice = 1 }, alcohol = 30, price = 15, craftTime = 6500 }
Config.Drinks['daiquiri'] = { label = 'Daiquiri', category = 'Cocktails', ingredients = { rum = 1, lime = 1, sugar = 1, ice = 1 }, alcohol = 18, price = 13, craftTime = 5500 }

-- ---------- Beer ----------
Config.Drinks['lager'] = { label = 'Lager', category = 'Beer', ingredients = { lager_keg = 1 }, alcohol = 5, price = 6, craftTime = 2000 }
Config.Drinks['ale'] = { label = 'Ale', category = 'Beer', ingredients = { ale_keg = 1 }, alcohol = 6, price = 7, craftTime = 2000 }
Config.Drinks['cider'] = { label = 'Cider', category = 'Beer', ingredients = { cider_keg = 1 }, alcohol = 5, price = 6, craftTime = 2000 }
Config.Drinks['stout'] = { label = 'Stout', category = 'Beer', ingredients = { stout_keg = 1 }, alcohol = 7, price = 8, craftTime = 2000 }

-- ---------- Spirits ----------
Config.Drinks['whiskey_neat'] = { label = 'Whiskey (Neat)', category = 'Spirits', ingredients = { whiskey = 1 }, alcohol = 30, price = 10, craftTime = 1500 }
Config.Drinks['vodka_neat'] = { label = 'Vodka (Neat)', category = 'Spirits', ingredients = { vodka = 1 }, alcohol = 32, price = 10, craftTime = 1500 }
Config.Drinks['rum_neat'] = { label = 'Rum (Neat)', category = 'Spirits', ingredients = { rum = 1 }, alcohol = 28, price = 10, craftTime = 1500 }
Config.Drinks['gin_neat'] = { label = 'Gin (Neat)', category = 'Spirits', ingredients = { gin = 1 }, alcohol = 30, price = 10, craftTime = 1500 }

-- ---------- Shots ----------
Config.Drinks['tequila_shot'] = { label = 'Tequila Shot', category = 'Shots', ingredients = { tequila = 1, lime = 1 }, alcohol = 25, price = 8, craftTime = 1200 }
Config.Drinks['vodka_shot'] = { label = 'Vodka Shot', category = 'Shots', ingredients = { vodka = 1 }, alcohol = 25, price = 7, craftTime = 1000 }
Config.Drinks['sambuca_shot'] = { label = 'Sambuca Shot', category = 'Shots', ingredients = { sambuca = 1 }, alcohol = 27, price = 8, craftTime = 1000 }

-- ---------- Wine ----------
Config.Drinks['red_wine'] = { label = 'Red Wine', category = 'Wine', ingredients = { red_wine_bottle = 1 }, alcohol = 12, price = 9, craftTime = 2000 }
Config.Drinks['white_wine'] = { label = 'White Wine', category = 'Wine', ingredients = { white_wine_bottle = 1 }, alcohol = 11, price = 9, craftTime = 2000 }
Config.Drinks['champagne'] = { label = 'Champagne', category = 'Wine', ingredients = { champagne_bottle = 1 }, alcohol = 12, price = 18, craftTime = 2500 }

-- ---------- Soft drinks ----------
Config.Drinks['cola_glass'] = { label = 'Cola', category = 'Soft Drinks', ingredients = { cola = 1, ice = 1 }, alcohol = 0, price = 3, craftTime = 1000 }
Config.Drinks['orange_juice'] = { label = 'Orange Juice', category = 'Soft Drinks', ingredients = { orange = 1 }, alcohol = 0, price = 4, craftTime = 1000 }
Config.Drinks['lemonade'] = { label = 'Lemonade', category = 'Soft Drinks', ingredients = { lime = 1, sugar = 1, ice = 1 }, alcohol = 0, price = 4, craftTime = 1500 }

-- Add a drink by adding another entry here — no other code changes.
-- Add a new category by adding it to a bar's `categories` table in bars.lua.
