fx_version 'cerulean'
game 'gta5'

author 'DarkRoses'
description 'Fahrzeug Crash System - Automatische Wiederherstellung nach Disconnect'
version '2.0.0'

server_scripts {
    '@mysql-async/lib/MySQL.lua',
    'server.lua'
}

client_scripts {
    'client.lua'
}

dependencies {
    'es_extended',
    'mysql-async'
}