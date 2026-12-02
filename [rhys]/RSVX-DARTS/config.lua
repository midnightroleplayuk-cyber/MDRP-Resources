Config = {}

Config.Debug = false
Config.Currency = '£'

Config.Brand = {
    name = 'MIDNIGHT',
    tagline = '',
    logo = 'logo.png',
    accent = '#c9c7d1',
    violet = '#9b63f2',
}

-- Admin placement: /dartsplace lets anyone with this group place boards in game (saved to SQL)
Config.AdminCommand = 'dartsplace'
Config.AdminGroup = 'group.admin'

Config.InteractDistance = 3.0
Config.JoinRadius = 6.0
Config.MaxPlayers = 4
Config.SoloStats = false

Config.OcheDistance = 2.37
Config.CameraFov = 26.0

-- Distance from the bull to the outside of the double ring on your board, in metres.
-- Turn on Config.Debug to draw the scoring rings over the board and line them up.
Config.BoardRadius = 0.17

Config.Aim = {
    speed = 0.5,
    wobble = 0.075,
    steady = 0.022,
    drain = 45,
    regen = 22,
    maxRadius = 1.25,
}

Config.Darts = {
    prop = 'prop_dart_1',
    depth = 0.02,
    rotation = vec3(0.0, 0.0, 0.0),
    flightMs = 180,
    syncRadius = 40.0,
}

Config.BoardProp = 'prop_dart_bd_cab_01'
Config.PropHeadingOffset = 0.0
Config.PropOffset = vec3(0.0, 0.0, 0.0)

Config.Modes = {
    { id = '501', label = '501', type = 'x01', start = 501 },
    { id = '301', label = '301', type = 'x01', start = 301 },
    { id = 'atc', label = 'Around the Clock', type = 'atc' },
}

Config.LegOptions = { 1, 2, 3, 5 }

Config.AroundTheClock = {
    multiplierSkips = false,
}

Config.Wager = {
    enabled = true,
    account = 'cash',
    min = 50,
    max = 5000,
    houseCut = 0.0,
}

Config.Throw = {
    scatter = 0.045,
    turnTime = 45,
    cooldownMs = 900,
    betweenTurnsMs = 2500,
}

Config.ThrowAnim = {
    dict = 'mini@darts',
    clip = 'throw_overlay',
    duration = 1200,
}

-- Fixed boards that always exist (in addition to ones placed in game)
Config.Boards = {
    -- { label = 'Yellow Jack', coords = vec3(0.0, 0.0, 0.0), heading = 0.0, prop = false },
}
