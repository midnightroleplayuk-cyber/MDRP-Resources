fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'vinewood_mdt_mobile'
author 'Vinewood Studios'
description 'Runs the full Vinewood MDT in any web browser: PC, tablet or phone'
version '2.1.1'

shared_script 'config.lua'

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/util.lua',
    'server/framework.lua',
    'server/auth.lua',
    'server/api.lua',
    'server/main.lua',
}

dependencies { 'oxmysql', 'vinewood-mdt' }

escrow_ignore {
    'config.lua',
}
