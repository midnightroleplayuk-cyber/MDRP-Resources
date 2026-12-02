fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'LGMods'
description 'LGMods_RiversidePrison - HMP Riverside'
version '2.0.0'

this_is_a_map 'yes'

files {
    'rvp_interiorproxies.meta'
}

data_file 'INTERIOR_PROXY_ORDER_FILE' 'rvp_interiorproxies.meta'
data_file 'DLC_ITYP_REQUEST' 'stream/lgmods_riversideprison.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/lgmods_rvp_int2.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/lgmods_rvp_int3.ytyp'

shared_scripts {
    'config.lua',
    'shared/compound.lua'
}

client_scripts {
    'client/hides.lua',
    'client/noai.lua',
    'client/props_data.lua',
    'client/props.lua',
    'intercom/client.lua'
}

server_scripts {
    'intercom/server.lua',
    'server/compound.lua'
}

escrow_ignore {
    'config.lua'
}

dependency '/assetpacks'