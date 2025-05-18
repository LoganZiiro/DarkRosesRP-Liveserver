fx_version 'cerulean'
games { 'gta5' }
lua54 'yes'

client_scripts {
    'locale.lua',
    'config.lua',
    'client/editable/editable.lua',
    'client/cache.lua',
    'client/functions.lua',
    'client/client.lua',
    'client/jump.lua',
    'client/roof.lua',
}

server_scripts {
    'config.lua',
    'locale.lua',
    'server/server.lua',
}

escrow_ignore {
    'config.lua',
    'locale.lua',
    'client/editable/*.lua',
}

dependency '/assetpacks'