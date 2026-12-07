fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'rpxmultibar'
author 'RPX'
version '1.1.3'

shared_scripts {
    '@ox_lib/init.lua',
    'config/config.lua',
    'config/bars.lua',
    'config/drinks.lua',
    'shared/utils.lua'
}

client_scripts {
    'bridge/framework/init.lua',
    'bridge/target/init.lua',
    'bridge/inventory/init.lua',
    'client/main.lua',
    'client/menu.lua',
    'client/cashier.lua',
    'client/drunk.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'bridge/framework/server_init.lua',
    'bridge/inventory/server_init.lua',
    'bridge/banking/init.lua',
    'server/main.lua',
    'server/prices.lua',
    'server/crafting.lua',
    'server/cashier.lua',
    'server/supplier.lua',
    'server/storage_guard.lua',
    'server/storage.lua',
    'server/qb_storage.lua',
    'server/qs_storage.lua',
    'server/tgg_accounts.lua',
    'server/qb_consumables.lua',
    'server/qs_consumables.lua'
}

dependencies {
    'ox_lib'
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/cashier.js',
    'html/images/*.png',
    'html/images/drinks/*.png'
}

escrow_ignore {
    'config/*.lua',
    'bridge/**/*.lua'
}

dependency '/assetpacks'