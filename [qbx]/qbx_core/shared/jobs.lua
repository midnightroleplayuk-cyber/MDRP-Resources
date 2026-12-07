---Job names must be lower case (top level table key)
---@type table<string, Job>
return {
    ['unemployed'] = {
        label = 'Civilian',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'Freelancer',
                payment = 10
            },
        },
    },
 ['dispatch'] = {
        label = 'Dispatch',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'Control Room Operator',
                payment = 500
            },
        },
    },
    ['police'] = {
        label = 'Midnight Police Constabulary',
        type = 'leo',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'Student Constable',
                payment = 370
            },
            [1] = {
                name = 'Police Constable',
                payment = 380
            },
            [2] = {
                name = 'Taser Officer',
                payment = 390
            },
            [3] = {
                name = 'Traffic',
                payment = 420
            },
            [4] = {
                name = 'CID',
                payment = 420
            },
            [5] = {
                name = 'Armed Response',
                payment = 420
            },
            [6] = {
                name = 'SGT',
                payment = 480
            },
            [7] = {
                name = 'Inspector',
                payment = 540
            },
            [8] = {
                name = 'Chief Inspector',
                payment = 600,
                isboss = true,
            },
            [9] = {
                name = 'Superintendent',
                payment = 690,
                isboss = true,
            },
            [10] = {
                name = 'Chief Superintendent',
                payment = 720,
                isboss = true,
            },
            [11] = {
                name = 'Assistant Chief Constable',
                payment = 780,
                isboss = true,
            },
            [12] = {
                name = 'Deputy Chief Constable',
                isboss = true,
                bankAuth = true,
                payment = 815
            },
            [13] = {
                name = 'Chief Constable',
                isboss = true,
                bankAuth = true,
                payment = 840
            },
        },
    },
    ['ambulance'] = {
        label = 'Midnight Health Service',
        type = 'ems',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            -- Amulance Team
            [0] = {
                name = 'Apprentice EMT',
                payment = 420
            },
            [1] = {
                name = 'Student Nurse',
                payment = 420
            },
            [2] = {
                name = 'EMT',
                payment = 450
            },
            [3] = {
                name = 'Nurse',
                payment = 450
            },
            [4] = {
                name = 'Paramedic',
                payment = 500
            },
            [5] = {
                name = 'Doctor',
                payment = 500
            },
            [6] = {
                name = 'Advanced Paramedic',
                payment = 510
            },
            [7] = {
                name = 'Surgeon',
                payment = 510
            },
            [8] = {
                name = 'Critical Care Paramedic',
                payment = 530
            },
            [9] = {
                name = 'Critical Care Doctor',
                payment = 540
            },
            [10] = {
                name = 'SORT Team Lead',
                payment = 560
            },
            [11] = {
                name = 'Ambulance Team Lead',
                payment = 560
            },
            [12] = {
                name = 'Clinical Team Lead',
                payment = 560
            },            
            [13] = {
                name = 'Hospital Operations Manager',
                isboss = false,
                bankAuth = false,
                payment = 570
            },
            [14] = {
                name = 'Ambulance Operations Manager',
                isboss = false,
                bankAuth = false,
                payment = 570
            },
            [15] = {
                name = 'Specialist Operations Manager',
                isboss = false,
                bankAuth = false,
                payment = 570
            },           
            [16] = {
                name = 'Director of Operations',
                isboss = true,
                bankAuth = false,
                payment = 700
            },
            [17] = {
                name = 'Deputy Chief Medicial Officer',
                isboss = true,
                bankAuth = true,
                payment = 710
            },
            [18] = {
                name = 'Chief Medical Officer',
                isboss = true,
                bankAuth = true,
                payment = 720
            },
        },
    },
    ['fire'] = {
        label = 'Midnight Fire & Rescue',
        type = 'fire',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            -- Firefighter Team
            [0] = {
                name = 'Firefighter',
                payment = 450
            },
            [1] = {
                name = 'Leading Firefighter',
                payment = 470
            },           
            -- Bronze Command
            [2] = {
                name = 'Sub Officer',
                payment = 600
            },
            [3] = {
                name = 'Station Officer',
                payment = 630
            },
            -- Silver Command
            [4] = {
                name = 'Group Manager',
                payment = 660
            },
            [5] = {
                name = 'Area Manager',
                payment = 690
            },
            -- Gold Command
            [6] = {
                name = 'Assistant Chief Fire Officer',
                isboss = true,
                bankAuth = true,
                payment = 700
            },
            [7] = {
                name = 'Deputy Chief Fire Officer',
                isboss = true,
                bankAuth = true,
                payment = 710
            },
            [8] = {
                name = 'Chief Fire Officer',
                isboss = true,
                bankAuth = true,
                payment = 720
            },
        },
    },
    ['gov'] = {
        label = 'Midnight Staff',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'Gov STAFF',
                payment = 0
            },
        },
    },
    ['realestate'] = {
        label = 'Real Estate',
        type = 'realestate',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'Recruit',
                payment = 50
            },
            [1] = {
                name = 'House Sales',
                payment = 75
            },
            [2] = {
                name = 'Business Sales',
                payment = 100
            },
            [3] = {
                name = 'Broker',
                payment = 125
            },
            [4] = {
                name = 'Manager',
                isboss = true,
                bankAuth = true,
                payment = 150
            },
        },
    },
    ['taxi'] = {
        label = 'Taxi',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'Recruit',
                payment = 50
            },
            [1] = {
                name = 'Driver',
                payment = 75
            },
            [2] = {
                name = 'Event Driver',
                payment = 100
            },
            [3] = {
                name = 'Sales',
                payment = 125
            },
            [4] = {
                name = 'Manager',
                isboss = true,
                bankAuth = true,
                payment = 150
            },
        },
    },
    ['bus'] = {
        label = 'Bus',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'Driver',
                payment = 50
            },
        },
    },
    ['cardealer'] = {
        label = 'Vehicle Dealer',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'Recruit',
                payment = 50
            },
            [1] = {
                name = 'Showroom Sales',
                payment = 75
            },
            [2] = {
                name = 'Business Sales',
                payment = 100
            },
            [3] = {
                name = 'Finance',
                payment = 125
            },
            [4] = {
                name = 'Manager',
                isboss = true,
                bankAuth = true,
                payment = 150
            },
        },
    },
    ['mannys'] = {
        label = 'Mannys',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'New Hire',
                payment = 50
            },
            [1] = {
                name = 'Staff Member',
                payment = 75
            },
            [2] = {
                name = 'Senior Staff',
                payment = 100
            },
            [3] = {
                name = 'Manager',
                payment = 125
            },
            [4] = {
                name = 'Mannys Owner',
                isboss = true,
                bankAuth = true,
                payment = 150
            },
        },
    },
    ['burgershot'] = {
        label = 'Burgershot',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'New Hire',
                payment = 50
            },
            [1] = {
                name = 'Staff Member',
                payment = 75
            },
            [2] = {
                name = 'Senior Staff',
                payment = 100
            },
            [3] = {
                name = 'Manager',
                payment = 125
            },
            [4] = {
                name = 'Burgershot Owner',
                isboss = true,
                bankAuth = true,
                payment = 150
            },
        },
    },
    ['fookyus'] = {
        label = 'FookYus Chippy',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'New Hire',
                payment = 50
            },
            [1] = {
                name = 'Staff Member',
                payment = 75
            },
            [2] = {
                name = 'Senior Staff',
                payment = 100
            },
            [3] = {
                name = 'Manager',
                payment = 125
            },
            [4] = {
                name = 'FookYus Owner',
                isboss = true,
                bankAuth = true,
                payment = 150
            },
        },
    },
    ['maggies'] = {
        label = 'Maggie\'s Pub',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'New Hire',
                payment = 50
            },
            [1] = {
                name = 'Staff Member',
                payment = 75
            },
            [2] = {
                name = 'Senior Staff',
                payment = 100
            },
            [3] = {
                name = 'Manager',
                payment = 125
            },
            [4] = {
                name = 'Maggie\'s Landlord',
                isboss = true,
                bankAuth = true,
                payment = 150
            },
        },
    },
    ['mechanic'] = {
        label = 'Mechanic',
        type = 'mechanic',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'Recruit',
                payment = 50
            },
            [1] = {
                name = 'Novice',
                payment = 75
            },
            [2] = {
                name = 'Experienced',
                payment = 100
            },
            [3] = {
                name = 'Advanced',
                payment = 125
            },
            [4] = {
                name = 'Manager',
                isboss = true,
                bankAuth = true,
                payment = 150
            },
        },
    },
    ['fastfix'] = {
        label = 'FastFix Mechanic',
        type = 'mechanic',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'Recruit',
                payment = 50
            },
            [1] = {
                name = 'Novice',
                payment = 75
            },
            [2] = {
                name = 'Experienced',
                payment = 100
            },
            [3] = {
                name = 'Advanced',
                payment = 125
            },
            [4] = {
                name = 'Manager',
                isboss = true,
                bankAuth = true,
                payment = 150
            },
        },
    },
    ['judge'] = {
        label = 'Honorary',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'Judge',
                payment = 100
            },
        },
    },
    ['cps'] = {
        label = 'Crown Prosecution Service',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'CPS Solicitor',
                payment = 100
            },
        },
    },
    ['lawyer'] = {
        label = 'Law Firm',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'Associate',
                payment = 50
            },
        },
    },
    ['reporter'] = {
        label = 'Reporter',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'Journalist',
                payment = 50
            },
        },
    },
    ['trucker'] = {
        label = 'Trucker',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'Driver',
                payment = 50
            },
        },
    },
    ['tow'] = {
        label = 'Towing',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'Driver',
                payment = 50
            },
        },
    },
    ['garbage'] = {
        label = 'Garbage',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'Collector',
                payment = 50
            },
        },
    },
    ['vineyard'] = {
        label = 'Vineyard',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'Picker',
                payment = 50
            },
        },
    },
    ['hotdog'] = {
        label = 'Hotdog',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'Sales',
                payment = 50
            },
        },
    },
    ['fishshop'] = {
    label = 'Tequi-La-LA',
    defaultDuty = true,
    offDutyPay = false,
    grades = {
        ['0'] = { name = 'Trainee', payment = 50 },
        ['1'] = { name = 'Bartender', payment = 75 },
        ['2'] = { name = 'Senior Bartender', payment = 100 },
        ['3'] = { name = 'Manager', payment = 125 },
        ['4'] = { name = 'Boss', isboss = true, payment = 150 
             },
         
        },
    },
    ['pub'] = {
    label = 'Maggies',
    defaultDuty = true,
    offDutyPay = false,
    grades = {
        ['0'] = { name = 'Trainee', payment = 50 },
        ['1'] = { name = 'Bartender', payment = 75 },
        ['2'] = { name = 'Senior Bartender', payment = 100 },
        ['3'] = { name = 'Manager', payment = 125 },
        ['4'] = { name = 'Boss', isboss = true, payment = 150 
            },
    
        },
    },
    ['crownpub'] = {
    label = 'Crowm & Anchor',
    defaultDuty = true,
    offDutyPay = false,
    grades = {
        ['0'] = { name = 'Trainee', payment = 50 },
        ['1'] = { name = 'Bartender', payment = 75 },
        ['2'] = { name = 'Senior Bartender', payment = 100 },
        ['3'] = { name = 'Manager', payment = 125 },
        ['4'] = { name = 'Boss', isboss = true, payment = 150 },
    },
},
}
