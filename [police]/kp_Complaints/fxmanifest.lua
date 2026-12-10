fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'kp_complaints'
author 'Keith P'
description 'Department-isolated emergency services complaints forms'
version '1.0.2'

ui_page 'web/index.html'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
}

client_scripts {
    'client/main.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua',
}

files {
    'web/index.html',
    'web/style.css',
    'web/app.js',
    'web/images/*',
    'web/images/**/*',
}

dependencies {
    'ox_lib',
    'ox_target',
    'oxmysql',
}
