fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'RSVX_GoKarting'
author 'RSVX Developments'
description 'Go-kart circuit with marshalled sessions, live timing and lap records'
version '1.0.0'

shared_scripts {
    '@ox_lib/init.lua',
    'layouts/*.lua',
    'config.lua',
    'shared/geometry.lua',
}

client_scripts {
    'client/track.lua',
    'client/main.lua',
    'client/menu.lua',
    'client/creator.lua',
    'client/editor.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/store.lua',
    'server/records.lua',
    'server/tracks.lua',
    'server/main.lua',
    'server/export.lua',
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/app.js',
    'html/assets/logo.png',
    'data/karts/vehicles.meta',
    'data/karts/handling.meta',
    'data/karts/carvariations.meta',
}

-- Bundled karts (models in stream/): kart, shifter_kart, kart3, kart20
data_file 'HANDLING_FILE' 'data/karts/handling.meta'
data_file 'VEHICLE_METADATA_FILE' 'data/karts/vehicles.meta'
data_file 'VEHICLE_VARIATION_FILE' 'data/karts/carvariations.meta'

dependencies {
    'ox_lib',
    'oxmysql',
    'qbx_core',
}
