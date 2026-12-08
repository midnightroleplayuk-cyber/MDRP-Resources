fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'RPX.TEBEX.IO'
description 'Petty crimes pack'
version '1.1.0'

shared_scripts {
    '@ox_lib/init.lua',
    'shared/config.lua',
    'shared/bridge.lua',
    'shared/framework.lua'  
}

client_scripts {
    'client/main.lua',
    'client/npc.lua',
    'client/dispatch.lua',
    'client/targets.lua'
}

server_scripts {
    'server/main.lua',
    'client/dispatch.lua'
}

dependency 'ox_lib'

escrow_ignore {
    'shared/bridge.lua',
    'shared/framework.lua',
    'shared/config.lua',
    'client/dispatch.lua'
}
dependency '/assetpacks'