-- Who counts as a garage administrator.
-- A player passes if they have the ACE permission OR are in one of the framework groups.
Config.Admin = {
    -- add_ace group.admin rsvx.garage.admin allow
    ace = 'rsvx.garage.admin',
    -- QBCore permissions / Qbox ACE groups / ESX groups
    groups = { 'god', 'admin', 'superadmin' },
}

-- Jobs allowed to impound vehicles and release them at the lot.
-- job name = minimum grade
Config.ImpoundStaff = {
    police = 0,
    -- bcso = 0,
    -- mechanic = 2,
}

-- If true the officer has to be on duty (QBCore and Qbox only).
Config.ImpoundRequiresDuty = false

-- ESX has no gangs. With this on, gang garages check the player's job instead,
-- so `gangs = { ballas = 0 }` matches an ESX job called "ballas".
Config.ESXGangsAsJobs = true

-- Command names. Set one to false to remove it.
Config.Commands = {
    admin = 'rsvxgarageadmin',      -- opens the management interface
    impound = 'impound',            -- staff: impound the vehicle you are in or looking at
    forceStore = 'forcestore',      -- admin: /forcestore [plate] [garage id]
    adminImpound = 'adminimpound',  -- admin: /adminimpound [plate] [fee] [reason...]
    release = 'releaseimpound',     -- admin: /releaseimpound [plate]
    setOwner = 'setvehicleowner',   -- admin: /setvehicleowner [plate] [server id or identifier]
    cleanup = 'garagecleanup',      -- admin: sweep abandoned vehicles now
}
