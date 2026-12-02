-- A compact test circuit in local metres that can be placed anywhere flat (about 64 m x 36 m)
-- with "Place track here" in the marshal and admin tools.
Layouts = Layouts or {}

Layouts.hall_a = {
    id = 'hall_a',
    label = 'Test circuit',
    width = 6.0,
    gates = 18,                  -- timing gates round the lap, gate 1 is the line
    streamDistance = 160.0,

    -- Optional fixed placement. Leave nil and place it in game instead.
    -- placement = { x = 0.0, y = 0.0, z = 0.0, h = 0.0 },
    placement = nil,

    desk = { x = 0.0, y = -20.5 }, -- where drivers sign on, outside the barriers

    gridOffset = 3.0,            -- pole sits this far behind the line
    gridSpacing = 2.4,           -- metres between grid slots along the track
    gridLateral = 1.3,           -- stagger either side of the centre line

    -- Anti-clockwise, first point is the start/finish line.
    controlPoints = {
        {   6.0, -15.0 }, {  18.0, -15.0 }, {  26.0, -14.0 }, {  30.0, -10.0 },
        {  26.0,  -6.0 }, {  17.0,  -5.0 }, {   9.0,  -5.0 }, {   3.5,  -2.0 },
        {   4.5,   3.0 }, {  10.0,   5.0 }, {  18.0,   5.0 }, {  26.0,   6.0 },
        {  30.0,  10.0 }, {  26.0,  14.0 }, {  17.0,  15.0 }, {   2.0,  15.0 },
        { -17.0,  15.0 }, { -26.0,  14.0 }, { -30.0,  10.0 }, { -26.0,   6.0 },
        { -18.0,   5.0 }, { -11.0,   4.5 }, {  -7.5,   0.0 }, { -11.0,  -4.5 },
        { -18.0,  -5.0 }, { -26.0,  -6.0 }, { -30.0, -10.0 }, { -26.0, -14.0 },
        { -18.0, -15.0 }, {  -6.0, -15.0 },
    },
}
