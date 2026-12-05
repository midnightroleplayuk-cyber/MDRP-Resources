Config = {}

Config.Debug = false

Config.Presentation = {
    distance = 5.0,
    duration = 12,
    cooldown = 4,
    rangeCheckInterval = 750,
    putAwayKey = 'X',
    uiScale = 0.62,
    requireOnDuty = false,
    blockExpired = false,
}

-- 'transparent' | 'hires' | 'standard'. A photo URL set with /setidinfo always wins.
Config.PhotoMode = 'transparent'

Config.Items = {
    transferable = false,
    bindUnissuedOnUse = true,
}

Config.AdminGroup = 'group.admin'

-- Photographer peds that take an ID photo and issue the card. Photos need screenshot-basic;
-- without it the card is still issued and falls back to the live headshot.
Config.IssueDesks = {
    { dept = 'mpd', coords = vec4(397.26, -311.02, 45.94, 164.77), model = 's_m_y_cop_01', label = 'Warrant card office' },
    { dept = 'mhs', coords = vec4(-333.59, -135.91, 37.74, 159.07), model = 's_m_m_paramedic_01', label = 'MHS staff ID office' },
    { dept = 'mfr', coords = vec4(-1188.17, -1323.42, 4.2, 132.03), model = 's_m_y_fireman_01', label = 'MFR service ID office' },
}

Config.IssuePhoto = {
    scenario = 'WORLD_HUMAN_PAPARAZZI',
    allowReissueRevoked = false,
    retakeCooldown = 300,
    width = 300,
    height = 380,
    quality = 0.82,
    maxBytes = 120000,
}

Config.ServiceName = 'MIDNIGHT RP'

Config.Departments = {
    mpd = {
        item = 'mpd_warrant_card',
        label = 'Midnight Police Department',
        short = 'MPD',
        style = 'booklet',
        logo = 'assets/mpd/crest.png',
        jobs = { 'police' },
        cardNumberFormat = 'MPD%06d',
        requireCollar = true,
        validityDays = 1825,
        badgeSource = 'callsign',
        cardTitle = 'Midnight Police',
        cardRole = 'Police Officer',
        statement = 'This is the warrant and authority for executing the duties of their office',
        colours = { primary = '#2c56a6', secondary = '#0b1222', accent = '#6f9ce8', text = '#111111' },
        ranks = {
            [0] = { label = 'Police Constable', short = 'PC' },
            [1] = { label = 'Sergeant', short = 'PS' },
            [2] = { label = 'Inspector', short = 'Insp' },
            [3] = { label = 'Chief Inspector', short = 'CI' },
            [4] = { label = 'Superintendent', short = 'Supt' },
            [5] = { label = 'Chief Superintendent', short = 'Ch Supt' },
            [6] = { label = 'Assistant Chief Constable', short = 'ACC' },
            [7] = { label = 'Deputy Chief Constable', short = 'DCC' },
            [8] = { label = 'Chief Constable', short = 'CC' },
        },
        stations = {},
        animation = {
            retrieve = { dict = 'reaction@intimidation@1h', clip = 'intro', duration = 900 },
            hold = { dict = 'paper_1_rcm_alt1-9', clip = 'player_one_dual-9', flag = 49 },
            putAway = { dict = 'reaction@intimidation@1h', clip = 'outro', duration = 800 },
            prop = {
                model = 'rsvx_warrant_wallet',
                bone = 28422,
                pos = vec3(0.166, 0.070, -0.032),
                rot = vec3(-14.0, -82.0, 97.0),
                fallback = { model = 'prop_fib_badge', pos = vec3(0.065, 0.029, -0.035), rot = vec3(80.0, -1.9, 75.0) },
            },
        },
    },

    mhs = {
        item = 'mhs_id_card',
        label = 'Midnight Health Service',
        short = 'MHS',
        style = 'medical',
        logo = 'assets/mhs/logo.png',
        jobs = { 'ambulance' },
        cardNumberFormat = 'MHS-%06d',
        validityDays = 1095,
        badgeSource = 'callsign',
        departmentName = 'Ambulance Service',
        colours = { primary = '#00703c', secondary = '#ffffff', accent = '#003d21', text = '#10241a' },
        ranks = {
            [0] = { label = 'Student Paramedic' },
            [1] = { label = 'Emergency Care Assistant' },
            [2] = { label = 'Paramedic' },
            [3] = { label = 'Specialist Paramedic' },
            [4] = { label = 'Advanced Paramedic' },
            [5] = { label = 'Clinical Team Leader' },
            [6] = { label = 'Duty Operations Manager' },
            [7] = { label = 'Consultant Paramedic' },
            [8] = { label = 'Medical Director' },
        },
        stations = {},
        animation = {
            retrieve = { dict = 'mp_common', clip = 'givetake1_a', duration = 700 },
            hold = { dict = 'paper_1_rcm_alt1-9', clip = 'player_one_dual-9', flag = 49 },
            putAway = { dict = 'mp_common', clip = 'givetake1_b', duration = 700 },
            prop = {
                model = 'rsvx_mhs_card',
                bone = 28422,
                pos = vec3(0.122, 0.076, -0.037),
                rot = vec3(-100.0, 0.0, 170.0),
                fallback = { model = 'p_ld_id_card_01', pos = vec3(0.07, 0.025, -0.02), rot = vec3(-90.0, 0.0, 90.0) },
            },
        },
    },

    mfr = {
        item = 'mfr_id_card',
        label = 'Midnight Fire & Rescue',
        short = 'MFR',
        style = 'fire',
        logo = 'assets/mfr/logo.png',
        jobs = { 'fire' },
        cardNumberFormat = 'MFR-%06d',
        validityDays = 1095,
        badgeSource = 'callsign',
        departmentName = 'Operational Response',
        colours = { primary = '#c8102e', secondary = '#111111', accent = '#ffffff', text = '#111111' },
        ranks = {
            [0] = { label = 'Trainee Firefighter' },
            [1] = { label = 'Firefighter' },
            [2] = { label = 'Crew Manager' },
            [3] = { label = 'Watch Manager' },
            [4] = { label = 'Station Manager' },
            [5] = { label = 'Group Manager' },
            [6] = { label = 'Area Manager' },
            [7] = { label = 'Assistant Chief Fire Officer' },
            [8] = { label = 'Chief Fire Officer' },
        },
        -- grade level -> default station; overridden per player with /setidinfo id mfr station <text>
        stations = {},
        animation = {
            retrieve = { dict = 'mp_common', clip = 'givetake1_a', duration = 700 },
            hold = { dict = 'paper_1_rcm_alt1-9', clip = 'player_one_dual-9', flag = 49 },
            putAway = { dict = 'mp_common', clip = 'givetake1_b', duration = 700 },
            prop = {
                model = 'rsvx_mfr_card',
                bone = 28422,
                pos = vec3(0.154, 0.034, -0.051),
                rot = vec3(-103.0, 17.0, 138.0),
                fallback = { model = 'p_ld_id_card_01', pos = vec3(0.07, 0.025, -0.02), rot = vec3(-90.0, 0.0, 90.0) },
            },
        },
    },
}
