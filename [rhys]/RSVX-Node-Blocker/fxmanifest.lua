fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'RSVX_NPCBlocker'
author 'RSVX Developments'
description 'Block NPC peds/vehicles from areas (e.g. MLO interiors) with an in-game zone editor. Distance-gated and capped so it cannot fill GTA world-state pools.'
version '2.0.0'

ui_page 'index.html'

files {
    'index.html',
    'style.css',
    'script.js',
}

shared_script 'config.lua'
client_script 'client.lua'
server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server.lua',
}

dependency 'oxmysql'
