-- Grade levels must match the job grades in your framework's jobs config.
Config.Grades = {
    [0] = 'Firefighter',
    [1] = 'Competent Firefighter',
    [2] = 'Crew Manager',
    [3] = 'Watch Manager',
    [4] = 'Station Manager',
    [5] = 'Group Manager',
    [6] = 'Area Manager',
    [7] = 'Chief Fire Officer',
}

-- Minimum grade for each permission.
Config.Permissions = {
    ['duty'] = 0,
    ['mdt'] = 0,
    ['equipment.issue'] = 0,
    ['vehicle.spawn'] = 0,
    ['incident.attach'] = 0,
    ['incident.create'] = 2,
    ['incident.command'] = 2,
    ['incident.close'] = 3,
    ['incident.cancel'] = 3,
    ['dispatch.manage'] = 2,
    ['reports.edit'] = 2,
    ['reports.review'] = 3,
    ['personnel.view'] = 0,
    ['personnel.callsign'] = 3,
    ['personnel.manage'] = 4,
    ['qualification.assess'] = 3,
    ['qualification.award'] = 5,
    ['investigate'] = 3,
    ['station.notice'] = 2,
    ['station.inspect'] = 1,
    ['station.maintain'] = 1,
    ['station.manage'] = 4,
}

Config.Qualifications = {
    enforce = true,
    list = {
        ba = { label = 'Breathing Apparatus' },
        ba_eco = { label = 'BA Entry Control' },
        incident_command = { label = 'Incident Command' },
        rtc = { label = 'RTC Rescue' },
        aerial = { label = 'Aerial Appliance Operator' },
        water_rescue = { label = 'Water Rescue' },
        hazmat = { label = 'Hazmat' },
        height = { label = 'Working at Height' },
        first_aid = { label = 'First Aid' },
        pump_operator = { label = 'Pump Operator' },
        fire_investigation = { label = 'Fire Investigation' },
        instructor = { label = 'Instructor' },
    },
    -- Granted automatically to new starters.
    starter = { 'first_aid' },
}

Config.Training = {
    passMark = 70,
    cooldownMinutes = 30,
    assessments = {
        ba = {
            { q = 'At what pressure does the low-air whistle sound on a standard set?', a = { '55 bar', '100 bar', '150 bar', '20 bar' }, correct = 1 },
            { q = 'Who must you hand your tally to before going under air?', a = { 'Incident Commander', 'Entry Control Operative', 'Pump Operator', 'Nobody' }, correct = 2 },
            { q = 'When your distress signal unit activates you should:', a = { 'Ignore it', 'Leave the set behind', 'Stay put and make yourself known', 'Remove your facemask' }, correct = 3 },
        },
        ba_eco = {
            { q = 'What does the ECO calculate from entry pressure?', a = { 'Time of whistle', 'Water used', 'Fire size', 'Crew rank' }, correct = 1 },
            { q = 'If a wearer is overdue, the ECO should:', a = { 'Wait', 'Initiate emergency procedures', 'Close the board', 'Go in alone' }, correct = 2 },
        },
        rtc = {
            { q = 'What comes first at an RTC?', a = { 'Roof removal', 'Scene safety and stabilisation', 'Glass management', 'Extrication' }, correct = 2 },
            { q = 'Before cutting an electric vehicle you must:', a = { 'Isolate the high-voltage system', 'Remove the tyres', 'Spray foam', 'Nothing' }, correct = 1 },
            { q = 'Which tool is used for a dash roll?', a = { 'Glass punch', 'Hydraulic ram', 'Hose reel', 'Thermal camera' }, correct = 2 },
        },
        pump_operator = {
            { q = 'Pressure falls over a long hose run because of:', a = { 'Friction loss', 'Wind', 'Foam', 'Weather' }, correct = 1 },
            { q = 'To keep a pump supplied for a long incident you should:', a = { 'Rely on the tank', 'Set up a hydrant feed', 'Use extinguishers', 'Move the appliance' }, correct = 2 },
        },
        hazmat = {
            { q = 'Your first priority at a chemical incident is to:', a = { 'Approach upwind and identify the substance', 'Spray water immediately', 'Enter without PPE', 'Ventilate with fans' }, correct = 1 },
            { q = 'After leaving the hot zone, crews must pass through:', a = { 'Decontamination', 'The canteen', 'The cordon gate only', 'Nothing' }, correct = 1 },
        },
        water_rescue = {
            { q = 'The preferred order of water rescue is:', a = { 'Go, row, throw, talk', 'Talk, reach, throw, row, go', 'Swim first', 'Wait for the boat' }, correct = 2 },
        },
        height = {
            { q = 'Before lowering a casualty you must establish:', a = { 'A secure anchor', 'A hose line', 'Radio silence', 'A cordon only' }, correct = 1 },
        },
        aerial = {
            { q = 'Before elevating the platform, you must:', a = { 'Deploy and level the stabilisers', 'Fill the tank', 'Engage foam', 'Open all lockers' }, correct = 1 },
        },
        incident_command = {
            { q = 'Who is responsible for the safety of everyone on the incident ground?', a = { 'The Incident Commander', 'The driver', 'Control', 'The casualty' }, correct = 1 },
            { q = 'Declaring an incident "under control" means:', a = { 'No further resources are needed and it is being dealt with', 'It is closed', 'Crews can leave', 'Fire is out completely' }, correct = 1 },
        },
        fire_investigation = {
            { q = 'Heavier burn damage usually indicates:', a = { 'Proximity to the point of origin', 'Where water was sprayed', 'Nothing', 'The exit route' }, correct = 1 },
        },
        first_aid = {
            { q = 'The primary survey starts with:', a = { 'Danger', 'Breathing', 'Circulation', 'Bleeding' }, correct = 1 },
        },
    },
}
