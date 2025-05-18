fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'Logan'
description 'AI Transport System Bus, Bahn und Flugzeug'
version '1.0.0'

shared_scripts {
    '@es_extended/imports.lua',
    'config.lua'
}

-- Main scripts
client_scripts {
    'client.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server.lua'
}

-- Bus System
client_scripts {
    'modules/bus/client.lua'
}

server_scripts {
    'modules/bus/server.lua'
}

-- Add Train System in the future
-- client_scripts {
--     'modules/train/client.lua'
-- }
-- 
-- server_scripts {
--     'modules/train/server.lua'
-- }

dependencies {
    'es_extended',
    'oxmysql',
    'DarkRoses_Notify'
}