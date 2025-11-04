fx_version 'cerulean'
game 'gta5'

author 'LoganZiro'
description 'Um Fahrzeuge zu mieten mit OX_Lib'
version '1.0.0'

shared_scripts {
    '@es_extended/locale.lua',
    '@ox_lib/init.lua',
    'config.lua'
}

server_scripts {
    '@mysql-async/lib/MySQL.lua',
    'server.lua'
}

client_scripts {
    'client.lua'
}

dependencies {
    'es_extended',
    'ox_lib',
    'ox_target',
    'mysql-async'
}