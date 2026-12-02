fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'RSVX_Billboards'
author 'RSVX Developments'
description 'Replace billboards with live, editable designs from an in-game editor'
version '1.0.0'

ui_page 'html/index.html'

dependencies {
    'qbx_core',
    'ox_lib',
    'oxmysql',
}

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
    'shared/presets.lua',
    'shared/design.lua',
}

client_scripts {
    'client/geometry.lua',
    'client/slots.lua',
    'client/main.lua',
    'client/placer.lua',
    'client/editor.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/permissions.lua',
    'server/storage.lua',
    'server/main.lua',
}

files {
    'html/index.html',
    'html/board.html',
    'html/css/*.css',
    'html/js/*.js',
    'html/assets/*.png',
}
