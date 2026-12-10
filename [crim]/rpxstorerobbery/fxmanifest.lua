fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'RPX.TEBEX.IO'
description 'RPX store robbery'
version '2.1.1'


ui_page 'html/index.html'
files { 'html/index.html' }

shared_script '@ox_lib/init.lua'
shared_script 'config.lua'
shared_script 'framework.lua'

client_scripts {
  'dispatch.lua',
  'client.lua'
}

server_scripts {
  'webhook/config.lua',
  'server.lua'
}

escrow_ignore {
    'config.lua',
    'webhook/config.lua',
    'framework.lua',
    'dispatch.lua',
}

dependencies {
  'ox_lib',
  'ox_target',
}

dependency '/assetpacks'