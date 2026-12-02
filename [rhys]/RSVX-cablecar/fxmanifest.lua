fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'RSVX_CableCar'
author 'RSVX'
description 'Pala Springs Aerial Tramway'
version '1.1.0'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
}

client_script 'client.lua'
server_script 'server.lua'

dependency 'ox_lib'
