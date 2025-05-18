fx_version 'cerulean'
games      { 'gta5' }
lua54 'yes'

--
-- Server
--

server_scripts {
    'config.lua',
    'server/server.lua',
}

--
-- Client
--

client_scripts {
    'config.lua',
    'client/client.lua',
    'client/editable.lua',
}

escrow_ignore {
    'config.lua',
    'client/editable.lua',
}

dependency '/assetpacks'