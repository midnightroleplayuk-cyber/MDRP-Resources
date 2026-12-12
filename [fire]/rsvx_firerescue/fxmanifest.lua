fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'rsvx_firerescue'
author 'RSVX Developments'
description 'Midnight Fire & Rescue - UK fire service for Qbox, Apex Banking and Vinewood Dispatch'
version '1.1.0'

shared_scripts {
    '@ox_lib/init.lua',
    'config/shared.lua',
    'config/permissions.lua',
    'config/stations.lua',
    'config/vehicles.lua',
    'config/equipment.lua',
    'config/incidents.lua',
    'locales/en.lua',
    'shared/constants.lua',
    'shared/utilities.lua',
    'shared/framework.lua',
    'shared/settings.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/database.lua',
    'server/security.lua',
    'server/permissions.lua',
    'server/personnel.lua',
    'server/main.lua',
    'server/settings.lua',
    'server/banking.lua',
    'server/vinewood.lua',
    'server/integrations.lua',
    'server/dispatch.lua',
    'server/incidents.lua',
    'server/appliances.lua',
    'server/suppression.lua',
    'server/ba.lua',
    'server/rescue.lua',
    'server/investigation.lua',
    'server/stations.lua',
    'server/mdt.lua',
    'server/admin.lua',
    'server/editor.lua',
    'server/alarms.lua',
    'server/explosions.lua',
    'server/assist.lua',
    'server/tools.lua',
}

client_scripts {
    'client/main.lua',
    'client/interactions.lua',
    'client/fires.lua',
    'client/hoses.lua',
    'client/breathing_apparatus.lua',
    'client/rescue.lua',
    'client/vehicles.lua',
    'client/stations.lua',
    'client/dispatch.lua',
    'client/investigation.lua',
    'client/command.lua',
    'client/editor.lua',
    'client/alarms.lua',
    'client/admin.lua',
    'client/assist.lua',
    'client/training.lua',
    'client/tools.lua',
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/app.js',
    'html/logo.png',
    'sql/install.sql',
}

data_file 'DLC_ITYP_REQUEST' 'stream/rsvx_fire_props.ytyp'

dependencies {
    'qbx_core',
    'ox_lib',
    'oxmysql',
    'ox_inventory',
    'ox_target',
}
