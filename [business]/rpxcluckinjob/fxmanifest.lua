fx_version 'cerulean'
game 'gta5'

name        'rpxcluckinjob'
description "RPX Cluckin' Bell Job"
author      'RPX'
version     '1.1.1'

shared_scripts {
    '@ox_lib/init.lua',
    'shared/config.lua',
    'shared/items.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/framework.lua',
    'server/main.lua',
    'server/prices.lua',
    'server/orders.lua',
    'server/bank.lua',
    'server/stock.lua',
}

client_scripts {
    'client/utils.lua',
    'client/main.lua',
    'client/kiosk.lua',
    'client/kds.lua',
    'client/pos.lua',
    'client/hud.lua',
    'client/cooking.lua',
    'client/stock.lua',
    'client/npc.lua',
}

ui_page 'html/main/index.html'

files {
    'html/main/index.html',
    'html/nui.js',
    'html/kiosk/index.html',
    'html/kiosk/css/style.css',
    'html/kiosk/js/images.js',
    'html/kiosk/js/app.js',
    'html/kiosk/js/cart.js',
    'html/kiosk/js/payment.js',
    'html/kds/index.html',
    'html/kds/css/style.css',
    'html/kds/js/app.js',
    'html/pos/index.html',
    'html/pos/js/images.js',
    'html/pos/css/style.css',
    'html/pos/js/app.js',
    'html/hud/index.html',
    'html/hud/css/style.css',
    'html/hud/js/app.js',
    'html/notify/index.html',
    'html/stock/index.html',
    'html/stock/css/style.css',
    'html/stock/js/app.js',
    'stream/touchscreen.ydr',
    'stream/touchscreen.ytd',
    'stream/touchscreen.ytyp',
    'stream/touchscreen_col.ybn',
}

data_file 'DLC_ITYP_REQUEST' 'stream/touchscreen.ytyp'

dependencies {
    'oxmysql',
    'ox_lib',
}

escrow_ignore {
    'shared/config.lua',
    'shared/items.lua',
}

lua54 'yes'

dependency '/assetpacks'