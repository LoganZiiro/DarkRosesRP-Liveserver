fx_version 'cerulean'
game 'gta5'

author 'DarkRoses'
description 'DarkRoses Tankstellen System'
version '1.0.0'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
    'vehicle_config.lua',
    'charging_config.lua'
}

client_scripts {
    'client/client.lua',
    'client/charging_client.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/server.lua',
    'server/charging_server.lua',
    'server/sync_vehicle_shop.lua'
}

lua54 'yes'

