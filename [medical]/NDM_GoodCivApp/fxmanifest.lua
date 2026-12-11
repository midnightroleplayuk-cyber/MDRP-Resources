fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'NDM_GoodCivApp'
author 'NDM Development'
description 'GoodCiv phone app for Apex Phone: emergency alerts, accept from the phone, lives-saved stats, leaderboard and nearby public defibs'
version '1.0.0'

client_script 'client/main.lua'

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'config.lua',
    'server/main.lua',
}

-- An empty, invisible page. FiveM only routes NUI callbacks (https://<resource>/call, used by the phone
-- page through client/main.lua) to resources that have a ui_page.
ui_page 'html/blank.html'

-- everything the phone loads into its iframe must be listed here
files {
    'html/blank.html',
    'html/index.html',
    'html/app.css',
    'html/app.js',
    'html/apexphone-sdk.js',
    'html/apexphone-ui.css',
    'html/fonts/*.woff2',
}

dependencies {
    'oxmysql',
    'apex_phone',
}
