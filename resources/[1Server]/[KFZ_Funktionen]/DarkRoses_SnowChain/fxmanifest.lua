fx_version 'cerulean'
games { 'gta5' }
lua54 'yes'

author 'KuzQuality | Kuzkay'
description 'Snow Chains System by KuzQuality'
version '1.3.0'

data_file 'DLC_ITYP_REQUEST' 'stream/kq_snowchains.ytyp'

shared_scripts {
    'config.lua',

    'shared/cache.lua',
    'shared/locale.lua',
    'shared/utils.lua',
    'shared/shared.lua',
    'shared/hasher.lua',

    'shared/classes/playerVehicle.lua',
}

client_scripts {
    'client/utils.lua',
    'client/editable/debug.lua',
    'client/editable/editable.lua',

    'client/functions.lua',

    'client/classes/playerVehicle.lua',

    'client/client.lua',
    'client/handling.lua',
    'client/effects.lua',
    'client/editable/application.lua',
}

server_scripts {
    'server/editable/debug.lua',
    'server/editable/init.lua',
    'server/editable/editable.lua',
    'server/editable/sql.lua',
    'server/server.lua',

    'server/classes/playerVehicle.lua',
}

files {
    'locales/*.json',
}

escrow_ignore {
    'config.lua',
    'client/editable/**.*',

    'server/editable/**.*',
    'locales/*.json',
}

dependency '/assetpacks'