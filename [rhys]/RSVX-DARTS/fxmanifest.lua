fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'RSVX_Darts'
author 'RSVX Developments'
description 'Midnight RP pub darts: 501, 301 and Around the Clock with wagers, stats and leaderboards'
version '1.0.0'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
}

client_scripts {
    'client/main.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/qbox.lua',
    'server/db.lua',
    'server/scoring.lua',
    'server/main.lua',
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/app.js',
    'html/*.png',
}

dependencies {
    'qbx_core',
    'ox_lib',
    'ox_target',
    'oxmysql',
}
