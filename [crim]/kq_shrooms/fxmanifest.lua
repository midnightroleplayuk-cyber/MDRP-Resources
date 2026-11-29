fx_version 'cerulean'
games { 'gta5' }
lua54 'yes'

author 'KuzQuality | Kuzkay'
description 'Shrooms Cultivation by KuzQuality'
version '1.0.0'

data_file 'DLC_ITYP_REQUEST' 'stream/kq_shroom_cellar.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/kq_shroom_stations.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/kq_shroom_props.ytyp'

shared_scripts {
    'config.lua',
    'config.cellars.lua',
    'config.strains.lua',

    'shared/settings.lua',
    'shared/cache.lua',
    'shared/locale.lua',
    'shared/utils.lua',
    'shared/shrooms.lua',
    'syncObject/shared.lua',
    'syncObject/utils/helpers.lua',
    'syncObject/utils/hasher.lua',
}

client_scripts {
    'client/utils.lua',
    'client/editable/debug.lua',
    'client/editable/editable.lua',

    'client/functions.lua',
    'client/active.lua',
    'client/pedAnim.lua',
    'client/activities/injecting.lua',
    'client/activities/inspecting.lua',
    'client/activities/spraying.lua',
    'client/activities/dryingInspect.lua',
    'client/effects/tripping.lua',

    'syncObject/cache.lua',
    'syncObject/client.lua',
    'client/classes/cellar.lua',
    'client/classes/shelf.lua',
    'client/classes/table.lua',
    'client/classes/planter.lua',
    'client/classes/dryingRack.lua',
    'client/classes/wildShroom.lua',
    'client/placement/placement.lua',
    'client/vendor.lua',
}

server_scripts {
    'server/editable/init.lua',
    'server/editable/debug.lua',
    'server/editable/sql.lua',
    'server/editable/editable.lua',
    'server/editable/placement.lua',
    'server/server.lua',
    'server/placement.lua',
    'server/callbacks.lua',

    'syncObject/server.lua',
    'server/classes/cellar.lua',
    'server/classes/shelf.lua',
    'server/classes/table.lua',
    'server/classes/planter.lua',
    'server/classes/dryingRack.lua',
    'server/classes/wildShroom.lua',
    'server/vendor.lua',
}

files {
    'locales/*.json'
}

escrow_ignore {
    'config.lua',
    'config.cellars.lua',
    'config.strains.lua',

    'client/editable/**.*',
    'server/editable/**.*',
    'locales/*.json',
}

dependency '/assetpacks'