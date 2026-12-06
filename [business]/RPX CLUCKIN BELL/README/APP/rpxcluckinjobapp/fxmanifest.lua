fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name        'rpxcluckinjobapp'
description "Cluckin' Bell Orders — one phone app for LB Phone / Quasar / YSeries / Sky Phone"
author      'RPX'
version     '1.1.0'

shared_scripts {
    'config.lua',
    'bridge/phone/00-normalize.lua',
}

server_scripts {
    'bridge/phone/server.lua',
    'server/main.lua',
}

client_scripts {
    'bridge/phone/client.lua',
    'client/main.lua',
}

files {
    'ui/build/index.html',
    'ui/build/icon.webp',
    'ui/build/icon.png',
}

dependencies {
    'rpxcluckinjob',
}

dependency '/assetpacks'