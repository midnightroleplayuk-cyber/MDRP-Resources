fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'RSVX_EmergencyID'
author 'RSVX'
description 'Midnight RP emergency services identification (MPD / MHS / MFR) for Qbox'
version '1.0.0'

dependencies {
    'qbx_core',
    'ox_lib',
    'ox_inventory',
    'oxmysql',
    'ox_target',
}

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
    'shared/utils.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/db.lua',
    'server/identity.lua',
    'server/presentation.lua',
    'server/items.lua',
    'server/commands.lua',
    'server/desks.lua',
    'server/issue.lua',
}

client_scripts {
    'client/photo.lua',
    'client/animation.lua',
    'client/main.lua',
    'client/issue.lua',
    'client/desks.lua',
    'client/propedit.lua',
}

data_file 'DLC_ITYP_REQUEST' 'stream/rsvx_id_props.ytyp'

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js',
    'html/assets/**/*',
}
