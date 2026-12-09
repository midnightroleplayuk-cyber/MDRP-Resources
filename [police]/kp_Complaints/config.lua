Config = {}

Config.Framework = 'auto' -- auto, qb, qbox, esx
Config.TabletStyle = 'rugged'
Config.AllowedTabletStyles = { 'rugged' }
Config.MaxVisibleComplaints = 50

Config.Target = {
    distance = 2.0,
    zones = {
        -- Add vector3 coordinates for each department's complaints desk.
        police = {vec3(413.49, -332.73, 47.04)},
        ambulance = {vec3(-307.56, -126.61, 40.28)},
        fire = {vec3(-1189.81, -1317.37, 5.31)},
    },
}

Config.Departments = {
    police = {
        label = 'Police Complaints',
        icon = 'shield-halved',
        tabletStyle = 'rugged',
        image = 'web/images/police.png',
        publicSubmissions = true,
        reviewGrades = { min = 3, max = 13 }, -- Inclusive; grades 4+ can review records.
        jobs = {
            police = 0,
            -- These jobs can review records for this department.
        },
        form = {
            title = 'Police complaint',
            description = 'Submit a complaint relating to the police service.',
            fields = {
                { name = 'incident_date', label = 'Date of incident', type = 'date', required = true, section = 'incident' },
                { name = 'location', label = 'Incident location', type = 'text', required = true, maxLength = 120, section = 'incident' },
                { name = 'officer_details', label = 'Officer or vehicle details', type = 'text', required = false, maxLength = 160, section = 'incident' },
                { name = 'complaint', label = 'What happened?', type = 'textarea', required = true, maxLength = 3000, section = 'details' },
                { name = 'outcome', label = 'What outcome are you seeking?', type = 'textarea', required = false, maxLength = 1500, section = 'outcome' },
            },
        },
    },
    ambulance = {
        label = 'Ambulance Complaints',
        icon = 'truck-medical',
        tabletStyle = 'rugged',
        image = 'web/images/ambulance.png',
        publicSubmissions = true,
        reviewGrades = { min = 3, max = 13 },
        jobs = {
            ambulance = 0,
            ems = 0,
        },
        form = {
            title = 'Ambulance complaint',
            description = 'Submit a complaint relating to the ambulance service.',
            fields = {
                { name = 'incident_date', label = 'Date of incident', type = 'date', required = true, section = 'incident' },
                { name = 'location', label = 'Incident location', type = 'text', required = true, maxLength = 120, section = 'incident' },
                { name = 'crew_details', label = 'Crew or vehicle details', type = 'text', required = false, maxLength = 160, section = 'incident' },
                { name = 'complaint', label = 'What happened?', type = 'textarea', required = true, maxLength = 3000, section = 'details' },
                { name = 'outcome', label = 'What outcome are you seeking?', type = 'textarea', required = false, maxLength = 1500, section = 'outcome' },
            },
        },
    },
    fire = {
        label = 'Fire Service Complaints',
        icon = 'fire-flame-curved',
        tabletStyle = 'rugged',
        image = 'web/images/fire.png',
        publicSubmissions = true,
        reviewGrades = { min = 3, max = 13 },
        jobs = {
            fire = 0,
            firefighter = 0,
        },
        form = {
            title = 'Fire service complaint',
            description = 'Submit a complaint relating to the fire and rescue service.',
            fields = {
                { name = 'incident_date', label = 'Date of incident', type = 'date', required = true, section = 'incident' },
                { name = 'location', label = 'Incident location', type = 'text', required = true, maxLength = 120, section = 'incident' },
                { name = 'crew_details', label = 'Crew or appliance details', type = 'text', required = false, maxLength = 160, section = 'incident' },
                { name = 'complaint', label = 'What happened?', type = 'textarea', required = true, maxLength = 3000, section = 'details' },
                { name = 'outcome', label = 'What outcome are you seeking?', type = 'textarea', required = false, maxLength = 1500, section = 'outcome' },
            },
        },
    },
}
