fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'RSVX_Garage_Civ'
author 'RSVX Developments'
description 'Civilian garage system for QBCore, Qbox and ESX'
version '1.0.0'

shared_scripts {
    'config/config.lua',
    'config/locale.lua',
    'config/garages.lua',
    'config/vehicles.lua',
    'config/permissions.lua',
    'shared/utils.lua',
    'shared/framework.lua',
}

client_scripts {
    'client/vehicle.lua',
    'client/spawning.lua',
    'client/garage.lua',
    'client/interaction.lua',
    'client/main.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/security.lua',
    'server/database.lua',
    'server/garage.lua',
    'server/vehicle.lua',
    'server/main.lua',
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/app.js',
    'html/logo.png',
}

dependencies {
    '/onesync',
    'oxmysql',
}

-- Asset Escrow: these stay readable and editable for buyers. Everything else is encrypted.
-- See ESCROW.md before uploading a release.
escrow_ignore {
    'config/*.lua',
}
