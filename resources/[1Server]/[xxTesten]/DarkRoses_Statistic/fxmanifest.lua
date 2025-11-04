fx_version 'cerulean'
game 'gta5'

author 'DarkRosesRP'
description 'Statistik System für Server-Übersichten'
version '1.0.0'

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/server.lua'
}

client_scripts {
    'client/client.lua'
}

shared_scripts {
    'config.lua'
}

