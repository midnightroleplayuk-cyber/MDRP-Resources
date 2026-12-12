fx_version 'bodacious'
game 'gta5'
lua54      'yes'

author 'FM'
description 'BARBER SHOP - Interior'
version '2.1'

this_is_a_map 'yes'


data_file 'TIMECYCLEMOD_FILE' 'fm_timecycle_list_barbershop.xml'

files {
    'fm_timecycle_list_barbershop.xml',
}

client_scripts {
       "script/client.lua",
    }

escrow_ignore {
    'script/client.lua'
  }
dependency '/assetpacks'