--[[
    Apex Boss Menu: Shared Config
    ────────────────────────────────────────────────────────────
    All user-facing settings. Boss menu zones are usually
    framework-driven (each job has a boss-only marker), but
    extra physical boss-menu PEDS / BOSS POINTS can be added in
    Config.bossPoints below. Everything that needs to persist
    flows through the database. Edit this file + restart
    (or /apex_bossmenu_reload) to broadcast new locations to
    every client.
]]

Config = Config or {}

-- ─── General ──────────────────────────────────────────────
Config.debug         = false
Config.locale        = 'en'           -- 'en' | 'pt' | 'es' | 'fr' | 'de'
Config.resourceName  = GetCurrentResourceName()

-- ─── Framework override (auto-detected by default) ───────
-- Leave 'auto' to pick the running framework automatically.
-- Force a specific one only if you run multiple at once.
-- Supported: 'auto' | 'esx' | 'qb' | 'qbx'
Config.framework     = 'qbx'

-- ═══════════════════════════════════════════════════════════
-- PROVIDERS: plug into the resources you already run on
-- your server. Set each one to 'auto' to detect at runtime,
-- to a specific provider name to force it, or to 'none' to
-- disable the integration entirely.
-- ═══════════════════════════════════════════════════════════
Config.providers = {
    -- 'auto'   → detect a notify script automatically AND fall back
    --            to the built-in NUI toast so notifications NEVER
    --            silently disappear (recommended).
    -- 'custom' → use Config.notify.custom to point at ANY notify
    --            resource by name + export/event (see below).
    -- 'none'   → disable notifications entirely.
    notify    = 'ox_lib',  -- 'auto' | 'apex_notify' | 'ox_lib' | 'okok' | 'mythic' | 'esx' | 'qb' | 'custom' | 'none'
    target    = 'ox_target',  -- 'auto' | 'ox_target' | 'qb-target' | 'qtarget' | 'interact' | 'none'
    textui    = 'ox_lib',  -- 'auto' | 'ox_lib' | 'esx' | 'qb' | 'apex' (built-in NUI prompt) | 'none'
    -- Inventory provider used by the private boss stash:
    --   'auto'              -> first available, in the order below
    --   'ox_inventory'      -> exports.ox_inventory:RegisterStash + openInventory
    --   'qb-inventory'      -> server event inventory:server:OpenInventory
    --   'qs-inventory'      -> exports['qs-inventory']:RegisterStash
    --   'ps-inventory'      -> exports['ps-inventory']:RegisterStash
    --   'codem-inventory'   -> exports['codem-inventory']:OpenStash
    --   'origen_inventory'  -> exports.origen_inventory:openInventory
    --   'tgiann-inventory'  -> exports['tgiann-inventory']:OpenInventory
    --   'mf-inventory'      -> TriggerServerEvent 'mf-inventory:server:openStash'
    --   'chezza-inventory'  -> exports['inventory']:openStash
    --   'esx_property'      -> property stash via esx_property events
    --   'none'              -> Stash tab is hidden
    inventory = 'ox_inventory',
    logger    = 'webhook',  -- 'webhook' | 'fivem_logs' | 'custom'
}

-- ═══════════════════════════════════════════════════════════
-- FEATURE TOGGLES: enable / disable entire modules per server.
-- Disabled modules still keep their DB tables (so you can flip
-- them back on without losing data) but their tab and buttons
-- hide and the server refuses their actions with 'disabled'.
-- ═══════════════════════════════════════════════════════════
Config.features = {
    employees      = true,    -- hire / fire / promote / demote
    ranks          = true,    -- per-rank wages & schedules editor
    payroll        = true,    -- automatic salary payments loop
    bonuses        = true,    -- one-off bonus payments
    treasury       = true,    -- society money deposit / withdraw
    notes          = true,    -- shared boss notebook
    stash          = true,    -- society shared stash
    vehicles       = false,   -- society vehicles registry
    announcements  = true,    -- /jobannounce to all employees
    players        = true,    -- live PLAYERS tab + map
    map            = true,    -- live map blips on Players tab
    logs           = true,    -- audit log of every boss action
    blips          = true,    -- map blips for boss points
    worldMarkers   = true,    -- 3D markers on boss peds
    interactAnim   = true,    -- player animation when opening
    sounds         = true,    -- NUI click / cash / chime sounds
    settings       = true,    -- the Settings pane
    hours          = true,    -- weekly operating-hours tracker (Hours tab)
}

-- Admin permission (ACE). Bosses are determined per-job by the
-- framework; ace perm is used only for /bossadmin which is a
-- god-mode menu to manage every job at once.
Config.adminAce        = 'apex_bossmenu.admin'
-- Admin-only commands (no per-player /boss command anymore):
--   /bossadmin            opens the menu in god-mode (ACE required)
--   /bossmenucreator      opens the in-world zone editor (ACE required)
Config.adminCommand    = 'bossadmin'
Config.creatorCommand  = 'bossmenucreator'

-- ─── Boss access by ACE group ────────────────────────────────
-- A player allowed ANY of these ACEs is treated as a BOSS of the job they
-- currently hold, whatever their grade is. Use it for people who must run a
-- business without being given the top in-game rank.
--
--   add_ace group.community_management apex_bossmenu.boss allow
--
-- Leave the table empty to rely purely on the framework's own boss grades.
Config.bossAces = {
    'apex_bossmenu.boss',
    -- 'group.community_management',
}

-- ═══════════════════════════════════════════════════════════
-- MULTI-JOB: quick-switch between recent jobs
-- Every time a player's job changes we keep a record. The
-- player can then re-equip a previous job from the picker UI
-- (subject to historyLimit). Jobs you NEVER worked never appear
-- here: only what the player has previously held.
-- ═══════════════════════════════════════════════════════════
Config.multiJob = {
    enabled        = false,
    historyLimit   = 3,          -- how many past jobs are kept per character
    command        = 'jobs',     -- /jobs opens the picker
    hotkey         = 'F7',       -- default keymapping (set to false to disable)
    allowedJobs    = nil,        -- nil = every job is rememberable
                                 -- otherwise: { 'police', 'ambulance', 'mechanic' }
    blockedJobs    = {           -- never remember / never offer these
        'unemployed',
    },
    keepCurrent    = true,       -- show the player's CURRENT job at the top of the list
    preserveGrade  = true,       -- when switching back, restore the grade we last saw
    -- When someone is fired, also erase that job from their history so they
    -- cannot re-equip it from the picker and walk straight back in.
    clearHistoryOnFire = true,
}
-- Default keymapping that opens the creator (admin still has to
-- pass Apex.isAdmin server-side). Set to false to disable the
-- hotkey; players can rebind it from Settings → Key Bindings →
-- FiveM. Examples: 'F6', 'F7', 'NUMPAD0'.
Config.creatorHotkey   = false

-- Extra ACE perms that also grant admin (besides Config.adminAce).
-- Most servers already give one of these to staff so by default
-- you don't need to add a dedicated ACE for apex_bossmenu.
--
-- NOTE: QBCore registers its admins through the `qbcore.*` ACE
-- principals (qb-core runs `add_principal ... qbcore.god/admin/mod`),
-- and QBox grants `group.admin` / `group.mod`. Both families are
-- listed here so a stock QBCore "god" or QBox admin is recognised
-- out-of-the-box: without this, /bossadmin and /bossmenucreator
-- returned "Not authorised", which meant nobody could place a boss
-- zone and the whole menu looked broken on QB/QBX.
Config.adminAceFallbacks = {
    'command',
    'command.kick',
    'command.ban',
    'group.admin',
    'group.superadmin',
    'group.god',
    'group.mod',
    'qbcore.god',        -- QBCore highest perm
    'qbcore.admin',      -- QBCore admin
    'qbcore.mod',        -- QBCore moderator
}

-- Hard-coded admin identifiers (FALLBACK). Useful while you sort
-- out ACE perms or for testing. Accepts any identifier prefix:
--   'license:abc123...', 'steam:110000...', 'discord:...'
-- An empty list means this fallback is disabled.
Config.adminIdentifiers = {
    -- 'license:abcdef0123456789abcdef0123456789abcdef01',
}

-- ═══════════════════════════════════════════════════════════
-- ACCESS CONTROL: who can open the god-mode menu (/bossadmin)
-- and the in-world zone editor (/bossmenucreator).
--
-- Each command has TWO independent gates you can mix & match:
--   • ace : grant by ACE permission / group principal. List as
--            many as you like (owner, developer, admin, …). A
--            player passes if they are allowed ANY one of them.
--   • job : grant by job. Either a simple list (any grade) or a
--            table of  job → minimum grade.  You can mix both
--            styles in the same table.
--
-- Turn a whole gate OFF with  enabled = false.
-- Set  includeAdmins = false  to ALSO ignore the deep admin
-- detection (ESX group / QBCore permission / Config.adminIdentifiers)
-- for that command, locking it to exactly the ace + job rules below.
--
-- Examples:
--   • Only specific ACE groups can open the creator:
--       creator.ace.perms = { 'group.owner', 'group.developer' }
--   • Let the realtor boss (grade ≥ 3) open the creator, no ACE:
--       creator.ace.enabled = false
--       creator.includeAdmins = false
--       creator.job = { enabled = true, jobs = { realtor = 3 } }
-- ═══════════════════════════════════════════════════════════
Config.access = {
    -- /bossmenucreator: in-world zone editor
    creator = {
        ace = {
            enabled = true,
            perms   = {
                'apex_bossmenu.creator',   -- dedicated perm (add to server.cfg)
                'apex_bossmenu.admin',     -- your boss-menu admins
                'group.owner',
                'group.developer',
                'group.admin',
                'group.superadmin',
            },
        },
        job = {
            enabled = false,
            -- list form  → any grade of these jobs:  { 'police', 'mechanic' }
            -- table form → minimum grade per job:    { police = 4, mechanic = 0 }
            jobs = {
                -- 'realtor',
                -- police = 4,
            },
        },
        -- Also allow anyone the boss menu already treats as a full admin
        -- (ESX group / QBCore permission / Config.adminIdentifiers).
        includeAdmins = true,
    },

    -- /bossadmin: god-mode boss menu (manage every job at once)
    admin = {
        ace = {
            enabled = true,
            perms   = {
                'apex_bossmenu.admin',
                'group.owner',
                'group.developer',
                'group.admin',
                'group.superadmin',
                'group.god',
                'group.mod',
                'qbcore.god',
                'qbcore.admin',
                'qbcore.mod',
            },
        },
        job = {
            enabled = false,
            jobs    = {},
        },
        includeAdmins = true,
    },
}

-- ─── Interaction ──────────────────────────────────────────
-- '3dmarker' = floating in-world icon + [E] (default; same look as apex_restaurant)
-- 'target'   = look-at + on-screen interaction (ox_target / qb-target / qtarget)
-- 'textui'   = proximity + key press (ox_lib / esx / qb text UI)
Config.interaction       = 'target'
Config.textUIKey         = 38      -- E
Config.textUIDistance    = 2.0     -- radius for the 3d marker / textui prompt
Config.targetMaxDistance = 3.0
Config.markerLift        = 1.0     -- world Z offset of the floating icon

-- ─── UI Theme (matches apex_banking palette) ─────────────
-- Brand is Apex blue #1F5EFF. The neutral surface stack is
-- intentionally hue-free so the brand colour reads cleanly.
-- `bg` is the BASE tone (sidebar level): the page background and every other
-- surface are derived from it, so it must match the first background swatch.
Config.theme = {
    brand        = '#ad1fff',
    brandDark    = '#7a01c0',
    bg           = '#131314',
    bgCard       = '#1A1A1B',
    bgRaised     = '#232325',
    bgSidebar    = '#131314',
    border       = '#1F1F21',
    borderHi     = '#2A2A2D',
    text         = '#F4F4F5',
    textSub      = 'rgba(244,244,245,.55)',
    info         = '#4E9CE5',
    success      = '#34C77B',
    warning      = '#E5A93C',
    error        = '#E5564B',
}

-- ─── Currency ─────────────────────────────────────────────
Config.currency = {
    symbol   = '£',
    position = 'before',
}

-- ═══════════════════════════════════════════════════════════
-- NOTIFICATIONS
-- ───────────────────────────────────────────────────────────
-- Two layers:
--   1) Config.providers.notify  (top of this file) decides WHICH
--      notification resource is used:
--         'auto'   → try every known provider in order, then the
--                    built-in NUI toast. NEVER fails silently.
--         'apex_notify' | 'ox_lib' | 'okok' | 'mythic' | 'esx'
--                  | 'qb' → force that specific provider.
--         'custom' → use Config.notify.custom below (point it at
--                    ANY notify resource by name + export).
--         'none'   → disable notifications entirely.
--   2) Config.notify (this block) tunes look & wording and lets a
--      client wire up their OWN notify script without editing any
--      protected file.
-- ═══════════════════════════════════════════════════════════
Config.notify = {
    position = 'top-right',
    duration = 5000,
    title    = 'Midnight Boss Menu',

    -- When the chosen provider is unavailable (e.g. the client
    -- doesn't run apex_notify), fall back to the built-in NUI
    -- toast so a notification is ALWAYS shown. Set to false only
    -- if you truly want notifications suppressed when missing.
    fallbackToBuiltin = true,

    -- ── CUSTOM PROVIDER ──────────────────────────────────────
    -- Set Config.providers.notify = 'custom' to use this. Lets a
    -- client point the boss menu at ANY notify resource they run,
    -- by name, without touching the protected build files.
    --
    -- Two ways to wire it, in priority order:
    --   A) export  → calls exports[resource][export](args...)
    --   B) event   → TriggerEvent(eventName, args...)
    --
    -- The `args` list describes the ORDER your notify expects its
    -- arguments. Use these placeholder tokens; anything else is
    -- passed through literally:
    --   '@message'  → the message text
    --   '@type'     → kind: 'info' | 'success' | 'warning' | 'error'
    --   '@title'    → the title string
    --   '@duration' → duration in ms
    custom = {
        -- A) EXPORT-BASED (most modern notify scripts)
        --    Example for a script `my_notify` with
        --    exports['my_notify']:Notify(message, type, duration):
        resource = '',                 -- e.g. 'my_notify'  (resource/script name)
        export   = '',                 -- e.g. 'Notify'     (exported fn name)
        args     = { '@message', '@type', '@duration' },

        -- B) EVENT-BASED (fallback if no export is set)
        --    Example: TriggerEvent('my_notify:show', message, type)
        event    = '',                 -- e.g. 'my_notify:show'  (leave '' to skip)
        -- eventArgs reuses the same token list as `args` above; if
        -- left nil it reuses `args`.
        eventArgs = nil,
    },
}

-- ═══════════════════════════════════════════════════════════
-- PAYROLL: automatic salary payments
-- ───────────────────────────────────────────────────────────
-- Account names used below and in BONUSES / TREASURY:
--   'cash'  money in the player's pocket   (ESX 'money', QB 'cash')
--   'bank'  the player's bank account      (ESX 'bank',  QB 'bank')
--   any other name is passed to your framework as written, so custom
--   accounts work too ('black_money', 'crypto', ...).
--
-- ⚠ ESX, QBCore and QBox ALSO pay salaries on their own (ESX:
-- Config.EnablePaycheck in es_extended, QB/QBox: the paycheck loop in
-- the core), from the same grade salary this menu uses. If both run,
-- employees are paid twice. Keep ONE of them on. The console reminds you
-- at boot unless warnFrameworkPaycheck is false.
-- ═══════════════════════════════════════════════════════════
Config.payroll = {
    -- Automatic paydays. false stops them, but bosses can still press
    -- "Run payroll now" (manual payroll). To remove payroll completely,
    -- use Config.features.payroll = false.
    enabled        = true,

    -- Master scheduler tick: every payroll job checks if its
    -- next payday is due. Default 60s is fine; lower it only
    -- if you want very short payIntervals (< 5 min).
    tickMs         = 60 * 1000,

    -- Which account the wage is paid INTO.
    account        = 'cash',          -- 'cash' | 'bank' | custom account name

    -- Different account for specific jobs (wins over `account`).
    accountByJob   = {
        -- police    = 'bank',
        -- ambulance = 'bank',
        -- cartel    = 'cash',
    },

    -- Show the "Salary paid: $500 (Bank)" notification to the employee.
    notify         = true,

    -- Who pays the wage:
    --   true  = the company treasury. It must hold the money; when it does
    --           not, onInsufficient decides and online bosses are warned.
    --   false = the state. Wages are created by the server and the treasury
    --           is never touched (the "Run payroll now" button is then off,
    --           since every click would create money).
    payFromTreasury = true,

    -- When the treasury falls short: 'queue' retries every tick until a
    -- boss funds it, 'skip' skips this payday entirely.
    onInsufficient  = 'queue',     -- 'queue' | 'skip'

    -- Only pay employees who are ON DUTY at payday:
    --   QBCore / QBox: the job's onduty flag.
    --   ESX Legacy 1.10+: the job's onDuty flag.
    --   Config.hours.mode = 'duty': clocked in through the ClockIn
    --   export / event (this wins over the framework flag).
    -- A framework with no duty flag at all counts everyone as on duty.
    requireOnDuty   = false,

    -- An employee must have been online in this job for at least this many
    -- minutes before a payday pays them (stops "log in one minute before
    -- payday"). 0 = off. A promotion does not reset it, a job change does.
    minMinutesOnJob = 0,

    -- Income tax withheld from every wage. The company still pays the full
    -- wage; the employee receives it minus the tax, and the tax is paid into
    -- the treasury of `toJob` (e.g. 'government'). Leave toJob = '' to let
    -- the tax simply leave the economy.
    tax = {
        enabled = false,
        percent = 10,                  -- 0 to 100
        toJob   = '',
    },

    -- "Run payroll now" button in the Payroll tab.
    allowManualRun    = true,
    manualRunCooldown = 15,            -- minutes between two manual runs of
                                       -- the same company (0 = no limit;
                                       -- admins in /bossadmin skip it)

    -- Console reminder at boot about the framework's own paycheck (above).
    warnFrameworkPaycheck = true,

    -- Per-grade pay interval bounds (minutes)
    minPayInterval     = 5,
    maxPayInterval     = 1440,        -- 24 h
    defaultPayInterval = 60,          -- minutes

    -- Wage caps (safety nets so a misclick doesn't bankrupt the company)
    minWage = 0,
    maxWage = 50000,
}

-- ═══════════════════════════════════════════════════════════
-- BONUSES: one-off boss → employee payouts
-- ═══════════════════════════════════════════════════════════
Config.bonuses = {
    enabled       = true,
    account       = 'cash',            -- 'cash' | 'bank' | custom account name
    minAmount     = 1,
    maxAmount     = 100000,            -- per single bonus, anti-fat-finger
    requireOnline = false,             -- false = bonus reaches offline employees
                                       -- (paid into `account` on next login)
    requireReason = false,             -- true = a bonus needs a written reason
    -- Can a boss send a bonus to HIMSELF? When allowed, it counts against
    -- Config.treasury.maxWithdrawPerDay like any other withdrawal.
    allowSelf     = true,
    cooldownSecs  = 30,                -- per boss → employee cooldown
}

-- ═══════════════════════════════════════════════════════════
-- TREASURY: society money management
-- ═══════════════════════════════════════════════════════════
Config.treasury = {
    enabled = true,

    -- Which of the BOSS'S OWN accounts a deposit comes out of and a
    -- withdrawal goes into. One entry = fixed. Two or more = the boss picks
    -- with a Cash / Bank switch in the Treasury tab.
    --   depositAccounts  = { 'cash', 'bank' },
    depositAccounts  = { 'cash' },
    withdrawAccounts = { 'cash' },

    -- Most a single boss may withdraw from one company in 24 hours
    -- (rolling, survives restarts). 0 = no limit.
    maxWithdrawPerDay = 0,
    -- Admins (ACE / framework admins) are not held to the daily limit.
    adminBypassLimits = true,

    -- WHERE THE COMPANY MONEY LIVES
    --   'auto'         Apex Banking when apex_banking is running, otherwise
    --                  the society settings below. (recommended)
    --   'apex_banking' always the Apex Banking company account. If the bank
    --                  is stopped, treasury moves pause until it is back.
    --   'society'      the framework society account, as set below.
    --   'local'        this menu's own ledger only.
    --
    -- APEX BANKING: with the link on, the boss menu treasury and the bank's
    -- company account are ONE account: same balance, same IBAN, same
    -- history. Deposits at the bank show up here, paydays and bonuses paid
    -- here show up in the bank, and wages / bonuses paid to 'bank' appear in
    -- each employee's bank history. With apex_banking 2.3.2 or newer the
    -- bank also hands payroll to this menu (no double salaries) and applies
    -- maxWithdrawPerDay to withdrawals made at the bank.
    provider = 'auto',

    -- (society settings: used when the provider is not Apex Banking)
    -- When true the treasury is tied to the framework's society
    -- account. Recommended so multiple resources share the same
    -- money.
    syncSocietyMoney = true,

    -- Only read when syncSocietyMoney is on. Decides WHICH store is real:
    --
    --   true  → the framework's society account IS the treasury, read live
    --           on every open. Money other scripts pay the company (a
    --           mechanic invoice, a shop till, a drug sale, a manual
    --           qb-banking deposit) shows up here immediately, and payroll
    --           and withdrawals come out of that same account.
    --           apex_bossmenu_treasury.balance becomes a read-only shadow.
    --
    --   false → legacy. The local table is the treasury and the society
    --           account only receives a mirror of moves made through this
    --           menu; anything paid in elsewhere stays invisible.
    --
    -- Auto-detected, in this order:
    --   QBCore/QBox → qb-management (1.x only), else qb-banking's
    --                 `bank_accounts` (account_name = the job name,
    --                 account_type = 'job'), else Renewed-Banking
    --   ESX         → esx_society, else esx_addonaccount (`society_<job>`)
    -- With none of them installed the setting has no effect.
    societyIsSourceOfTruth = true,

    -- Limits per single transaction (anti-cheese)
    minDeposit  = 1,
    maxDeposit  = 9999999,
    minWithdraw = 1,
    maxWithdraw = 1000000,
}

-- ═══════════════════════════════════════════════════════════
-- OPERATING HOURS: weekly activity per business
-- Measures how long each business had at least one employee at
-- work (the weekly quota is checked against that) and each
-- employee's own hours. Owners see it in the Hours tab, admins
-- in /bossadmin and with /bosshours.
-- ═══════════════════════════════════════════════════════════
Config.hours = {
    enabled          = true,

    -- 'presence' = automatic: online and holding the job counts.
    -- 'duty'     = only the ClockIn / ClockOut export or event of your duty
    --              script counts (also used by Config.payroll.requireOnDuty).
    mode             = 'presence',

    weeklyQuotaHours = 17,            -- hours a business must be active per week
    weekStartDay     = 2,             -- 1 = Sunday, 2 = Monday, ... 7 = Saturday
    historyWeeks     = 8,             -- weeks offered in the week picker

    trackedJobs      = {},            -- empty = every job; or { 'mechanic', 'burgershot' }
    blockedJobs      = { 'unemployed' },

    flushSeconds     = 60,            -- how often running sessions are saved
}
Config.hoursCommand = 'bosshours'

-- ═══════════════════════════════════════════════════════════
-- STASH: PRIVATE per-boss stash
-- Each boss gets their OWN private stash (one per character +
-- job pair). It's automatically registered with whichever
-- inventory you run; see Config.providers.inventory above for
-- the full provider list.
-- ═══════════════════════════════════════════════════════════
Config.stash = {
    enabled = true,
    slots   = 80,
    weight  = 150000,                  -- 150 kg per boss

    -- Stash id template: `%s` placeholders are replaced with
    -- the boss's identifier and the job name.
    idTemplate = 'apex_boss_%s_%s',
}

-- ═══════════════════════════════════════════════════════════
-- VEHICLES: society garage
-- ═══════════════════════════════════════════════════════════
Config.vehicles = {
    enabled = true,

    -- Per-job garage points. Each boss menu's "Garage" tab lets
    -- bosses spawn / store the company vehicles at the configured
    -- spawn coords. Leave empty to auto-detect from your framework
    -- garage script.
    garagePoints = {
        -- police = {
        --     spawn   = vec4(425.1, -979.5, 30.7, 90.0),
        --     return  = vec3(425.1, -979.5, 30.7),
        --     models  = { 'police', 'police2', 'police3' },
        -- },
    },
}

-- ═══════════════════════════════════════════════════════════
-- PLAYERS tab + MAP: staff visibility
-- ═══════════════════════════════════════════════════════════
-- The Players tab lets bosses see who's online. Plain bosses
-- only see their own employees on the map. Admins (ACE perm)
-- see EVERY player on the server.
Config.players = {
    enabled            = true,

    -- Refresh interval (ms) for the live coords broadcast.
    -- Lower is smoother, higher is cheaper. 2000ms is a good
    -- balance for 64-slot servers.
    refreshMs          = 2000,

    -- When false, bosses can only see ONLINE employees of their
    -- own job. When true (and the boss has the admin ACE perm),
    -- they see every player on the server.
    bossSeesOwnJobOnly = true,

    -- Show players inside their vehicles as a separate car icon
    -- on the map.
    showVehicles       = true,
}

-- ═══════════════════════════════════════════════════════════
-- PERFORMANCE: high-population tuning
-- ═══════════════════════════════════════════════════════════
-- You should not have to touch anything here. The defaults are
-- sized for a full server (150-250 slots) and the resource is
-- flat at that size; the knobs exist so a server that is bigger
-- or busier still has somewhere to go.
--
-- Background: every list this menu shows reads an in-memory
-- roster of who is online and what they do, kept current by the
-- framework's own job events PLUS a continuous sweep that
-- re-checks a slice of the player table at a time. That sweep is
-- what makes the roster correct regardless of which events a
-- given framework fork actually fires, and slicing it is what
-- keeps the cost flat instead of one big pass that grows with
-- your player count.
Config.performance = {
    -- How many players are re-checked per sweep tick, and how
    -- long between ticks. 20 every 2s reconciles a 200-slot
    -- server every ~20 seconds at a cost that does not move when
    -- the server fills up.
    --
    -- Raise rosterSliceSize (or lower rosterSliceMs) if you want
    -- job changes made by scripts that fire no event at all to be
    -- picked up faster. Do NOT set the slice to your whole player
    -- count: that is the shape this replaced.
    rosterSliceSize = 20,
    rosterSliceMs   = 2000,
}

-- How long an admin/boss ACE verdict is trusted before it is
-- re-evaluated (seconds). These checks are expensive: up to ten
-- ACE lookups plus framework permission calls, and a player's
-- staff level does not change while they are standing there.
-- Lower it if you grant permissions live and want them to take
-- effect sooner; /apex_bossmenu_reload applies them immediately
-- either way.
Config.permCacheSeconds = 60

-- ═══════════════════════════════════════════════════════════
-- MAP: Leaflet GTA V map (uses tile servers from gtamap.xyz)
-- ═══════════════════════════════════════════════════════════
Config.map = {
    enabled = true,

    -- Tile source. The default "atlas" style is the most
    -- reliable (matches the in-game pause map). Other styles
    -- fall back to atlas on tile errors.
    style = 'satellite',
}

-- ─── Boss points (optional physical interactions) ─────────
-- Most servers already have a boss-menu marker baked into their
-- framework's job. You can ADD extra ones here for satellite
-- offices or boss-only doors. Each point can be tied to a job,
-- to a grade range, or be open to every boss on the server.
Config.bossPoints = {
    --  {
    --      id    = 'mrpd-chief',
    --      job   = 'police',
    --      grade = { min = 4 },                                  -- optional
    --      ped   = { model = 'cs_lestercrest', coords = vec4(0,0,0,0) },
    --      marker = vec3(0,0,0),
    --      blip  = true,
    --  },
}

-- ─── Boss point blip defaults ─────────────────────────────
Config.blips = {
    boss = { sprite = 521, color = 5, scale = 0.85, label = 'Boss Menu' },
}

-- ─── Discord webhooks (optional, leave empty to disable) ──
Config.logs = {
    employees   = '',
    payroll     = '',
    bonus       = '',
    treasury    = '',
    notes       = '',
    stash       = '',
    vehicles    = '',
    announce    = '',
    admin       = '',
}

-- ─── Per-job overrides ────────────────────────────────────
-- Jobs are AUTO-DISCOVERED from your framework's database at
-- boot. Defaults can be overridden per job below.
-- Anything missing here falls back to the framework values.
Config.jobs = {
    enabled = true,

    -- The job a fired employee is moved to. Every stock ESX / QBCore / QBox
    -- ships 'unemployed', but forks rename it, and a job name your framework
    -- does not know makes the fire silently fail.
    fireJob      = 'unemployed',
    fireJobGrade = 0,

    -- Per-job overrides. Examples:
    -- overrides = {
    --     police = {
    --         bossGrades  = { 4, 5, 6 },
    --         label       = 'LSPD',
    --         grades = {
    --             [6] = { wage = 5000, payInterval = 30, label = 'Chief' },
    --         },
    --     },
    -- },
    overrides = {
        -- apex_dealerships staff job: Manager starts at grade 2
        -- (Config.jobGradeRoles on the dealership side), so grades 2+
        -- count as boss here: menu + 3D marker.
        cardealer = { bossGrades = { 2, 3, 4, 5 } },
    },

    -- ─── Who is a boss ────────────────────────────────────
    -- QBCore and QBox flag it per grade (`isboss`). ESX does NOT: there
    -- the boss is simply the grade NAMED 'boss' in job_grades, and the
    -- number it sits on means nothing. The jobs ESX ships all put it on
    -- grade 4, which is why `defaultBossGradeMin` alone looked correct:
    -- until you make your own job with four grades and its boss lands on
    -- grade 3, at which point that job has no boss at all: no marker, no
    -- menu, no error anywhere.
    --
    -- The three settings below are checked in this order, and
    -- Config.jobs.overrides[<job>].bossGrades above overrules all of them.

    -- Grade NAMES that mean "boss", case-insensitive. 'boss', 'owner',
    -- 'ceo', 'chief', 'manager', 'patrao', 'patrão', 'dono', 'chefe',
    -- 'jefe', 'patron' and 'capo' are always accepted: list any extra
    -- ones your jobs use here.
    bossGradeNames = {},

    -- The HIGHEST grade a job actually has is its boss, whatever number
    -- that turns out to be. This is what makes a brand-new custom job
    -- work with no configuration at all. Jobs with a single grade (ESX's
    -- own 'unemployed') are never affected. Set to false to go back to
    -- the grade-number rule only.
    topGradeIsBoss = true,

    -- Last resort, when nothing above identified a boss: any grade ≥
    -- this value is one.
    defaultBossGradeMin = 4,
}

-- ─── Hot reload pulse ─────────────────────────────────────
-- After editing Config above, run the console command
--     apex_bossmenu_reload
-- to push the new settings to every connected client. No
-- resource restart required.
Config.hotReload = true
