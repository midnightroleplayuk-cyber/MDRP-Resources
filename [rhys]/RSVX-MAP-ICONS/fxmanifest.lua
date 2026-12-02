fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'RSVX_MapIcons'
author 'RSVX Developments'
version '1.2.0'

ui_page 'html/index.html'
files { 'html/*' }

shared_script 'config.lua'
client_script 'client/main.lua'
server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua',
}

dependency 'oxmysql'

-- Everything in stream/ is streamed automatically. minimap.ytd there carries the icon art.
