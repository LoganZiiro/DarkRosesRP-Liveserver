fx_version 'cerulean'
game 'gta5'

author 'DarkRoses'
description 'DarkRoses Tankstellen System'
version '1.0.0'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
    'vehicle_config.lua'
}

client_scripts {
    'client/client.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/server.lua'
}

lua54 'yes'

