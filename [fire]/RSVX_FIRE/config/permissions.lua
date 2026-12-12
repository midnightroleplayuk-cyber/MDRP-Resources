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
    ['investigate'] = 3,
    ['training.fire'] = 3,
    ['station.notice'] = 2,
    ['station.inspect'] = 1,
    ['station.maintain'] = 1,
    ['station.manage'] = 4,
}
