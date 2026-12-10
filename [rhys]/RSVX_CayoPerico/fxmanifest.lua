fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'RSVX_CayoPerico'
author 'RSVX'
description 'Loads Cayo Perico with teleport peds and a map blip'
version '1.0.0'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua'
}

client_script 'client.lua'

dependency 'ox_lib'
