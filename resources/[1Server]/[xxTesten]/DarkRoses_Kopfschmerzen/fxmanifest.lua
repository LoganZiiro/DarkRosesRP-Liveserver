fx_version 'cerulean'
game 'gta5'

author 'DarkRosesRP'
description 'Crash Recovery System - Teleportiert Spieler nach Crash zurück ins Fahrzeug'
version '1.1.0'

shared_scripts {
    '@es_extended/locale.lua',
    'config.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/server.lua'
}

client_scripts {
    'client/client.lua'
}

dependencies {
    'es_extended',
    'oxmysql'
}

