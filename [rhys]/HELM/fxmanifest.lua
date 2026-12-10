fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'helm'
description 'Helm panel connector for QBox, QBCore, ESX and standalone servers'
version '1.0'

shared_script 'config.lua'

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server_config.lua',
    'bridge.lua',
    'server/util.lua',
    'server/main.lua',
    'server/queue.lua',
    'server/menu.lua',
    'server/logs.lua',
    'server/anticheat.lua',
    'server/ac_rules.lua',
    'server/ac_checks.lua',
    'server/ac_events.lua',
}

client_scripts {
    'client/main.lua',
    'client/tools.lua',
    'client/anticheat.lua',
}

ui_page 'html/index.html'

files {
    'hook.lua',
    'commands.lua',
    'html/index.html',
    'html/helm-wordmark.png',
    'html/helm-logo.png',
}

escrow_ignore {
    'config.lua',
    'server_config.lua',
    'bridge.lua',
    'hook.lua',
    'commands.lua',
    'html/index.html',
}

dependencies {
    'oxmysql',
}
