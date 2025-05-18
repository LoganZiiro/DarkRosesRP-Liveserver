fx_version 'cerulean'
games { 'gta5' }
lua54 'yes'

this_is_a_map 'yes'

data_file 'DLC_ITYP_REQUEST' 'stream/kq_roofboxes.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/kq_roofbox_1.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/kq_roofbox_2.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/kq_roofbox_3.ytyp'

files {
    'stream/*.*'
}

shared_scripts {
    'link_check.lua',
    
    'config.lua',
    'locale.lua',
    'vehicles.lua',
    'shared/cache.lua',
    'shared/utils.lua',
}

client_scripts {
    'client/editable/debug.lua',
    'client/editable/editable.lua',
    
    'client/utils.lua',
    
    'client/client.lua',
    'client/interact.lua',
    'client/functions.lua',
    'client/placement.lua',
    'client/removal.lua',
    'client/anims.lua',
    'client/bikes/interact.lua',
    'client/bikes/attachment.lua',
    'client/color/palette.lua',
    'client/color/color.lua',
    'client/editable/handling.lua',
    
    'client/spawning.lua',
    
    'client/other.lua',
}

server_scripts {
    'server/editable/debug.lua',
    'server/editable/editable.lua',
    'server/server.lua',
    'server/editable/opening.lua',
    'server/editable/init.lua',
}

escrow_ignore {
    'config.lua',
    'locale.lua',
    'vehicles.lua',
    'link_check.lua',
    'client/editable/*.*',
    'server/editable/*.*',
}

dependency '/assetpacks'