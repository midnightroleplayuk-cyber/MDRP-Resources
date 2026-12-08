fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'RPX.TEBEX.IO'
description 'RPX DJ SYSTEM'
version '3.0.0'

shared_scripts {
  '@ox_lib/init.lua',
  'config.lua',
  'shared/framework.lua'   
}

client_scripts {
  'client/client.lua'
}

server_scripts {
  'server/server.lua'
}

escrow_ignore {
  'config.lua'
}

ui_page 'html/index.html'

files {
  'html/index.html',
  'html/css/style.css',
  'html/js/app.js'
}

dependency '/assetpacks'