fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'RSVX_ShopRobbery'
author 'RSVX Developments'
description 'Shopkeeper-gated store robbery system for Qbox'
version '1.0.0'

ox_lib 'locale'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
    'shared/constants.lua',
    'shared/utils.lua',
}

client_scripts {
    'bridge/framework.lua',
    'client/main.lua',
    'client/shopkeeper.lua',
    'client/intimidation.lua',
    'client/registers.lua',
    'client/safes.lua',
    'client/placement.lua',
    'client/admin.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'bridge/framework.lua',
    'bridge/inventory.lua',
    'bridge/dispatch.lua',
    'server/database.lua',
    'server/security.lua',
    'server/states.lua',
    'server/cooldowns.lua',
    'server/rewards.lua',
    'server/robbery.lua',
    'server/admin.lua',
    'server/main.lua',
}

ui_page 'web/dist/index.html'

files {
    'locales/*.json',
    'web/dist/index.html',
    'web/dist/style.css',
    'web/dist/app.js',
    'web/dist/img/*.png',
    'web/dist/sounds/*.ogg',
}

dependencies {
    '/onesync',
    'ox_lib',
    'oxmysql',
    'ox_target',
    'ox_inventory',
    'qbx_core',
}
