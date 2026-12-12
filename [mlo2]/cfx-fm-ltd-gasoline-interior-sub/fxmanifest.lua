fx_version 'bodacious'
game 'gta5'
lua54      'yes'

author 'FM'
description 'LTD Gasoline Stations - Interior'
version '2.1'

this_is_a_map 'yes'

data_file 'TIMECYCLEMOD_FILE' 'fm_timecycle_list_ltd.xml'

files {
    'fm_timecycle_list_ltd.xml',

}

client_scripts {
       "script/client.lua",
    }

escrow_ignore {
    'stream/[editable]/fm_ltd_atm_sign_01.ydr',
    'script/client.lua',
  }

dependency '/assetpacks'