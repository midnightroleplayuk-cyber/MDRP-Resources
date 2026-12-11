Config = {}

Config.Debug = false

---------------------------------------------------------------------------
-- The app on the phone
---------------------------------------------------------------------------
Config.App = {
    Id = 'ndm_goodciv',                 -- app id inside Apex Phone (don't change once players have it)
    Name = 'GoodCiv',
    Icon = { label = 'GC', color = '#00A651' },   -- or 'nui://NDM_GoodCivApp/html/icon.png'
    Category = 'Utilitários',           -- Apex Phone's own category names (same as its example app)
    Description = 'Respond to nearby emergencies as a GoodCiv volunteer and see how many lives you have saved.',
    DefaultInstalled = true,            -- false = players install it from the AppShop
}

-- Resource names GoodCiv / PublicDefib may be running under (first one that's started is used).
Config.GoodCivResources = { 'NDM_GoodCiv', 'ndm_goodciv' }
Config.PublicDefibResource = 'NDM_PublicDefib'

---------------------------------------------------------------------------
-- Phone notifications (players can turn each one off in the app's Settings)
---------------------------------------------------------------------------
Config.Notify = {
    Alerts = true,       -- "GoodCiv emergency: Not breathing, 420 m away"
    Outcomes = true,     -- "You saved a life. That's 5 lives saved."
}

---------------------------------------------------------------------------
-- Stats
---------------------------------------------------------------------------
Config.Stats = {
    -- The same responder only gets a save / assist for the same patient once in this many seconds
    -- (stops two friends farming saves on each other). 0 = off.
    PairCooldown = 1800,
    -- A successful public defib shock counts as a life saved.
    AedCountsAsSave = true,
}

Config.Leaderboard = {
    Size = 10,
    -- 'short' = "Aiden T.", 'full' = "Aiden Smith", 'hidden' = "Volunteer #3"
    Names = 'short',
    CacheSeconds = 30,
}

-- Nearby public defibs tab (reads NDM_PublicDefib's cabinet list)
Config.Defibs = {
    Enabled = true,
    MaxListed = 15,
}
