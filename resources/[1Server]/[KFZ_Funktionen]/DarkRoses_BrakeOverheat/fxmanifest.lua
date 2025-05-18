fx_version 'cerulean'
games { 'gta5' }
lua54 'yes'

client_scripts {
    'constants.lua',
    'config.lua',
    'client/editable/editable.lua',
    'client/cache.lua',
    'client/functions.lua',
    'client/client.lua',
    'client/visual.lua',
}

server_scripts {
    'constants.lua',
    'config.lua',
    'server/server.lua',
}

escrow_ignore {
    'config.lua',
    'constants.lua',
    'client/editable/*.lua',
}

dependency '/assetpacks'