fx_version 'cerulean'
game 'gta5'

author 'LoganZiro'
description 'Um Fahrzeuge zu mieten mit NativeUI'
version '1.0.0'

shared_scripts {
    '@es_extended/locale.lua',
    'config.lua'
}

server_scripts {
    '@mysql-async/lib/MySQL.lua',
    'server.lua'
}

client_scripts {
    '@NativeUILua_Reloaded/src/NativeUIReloaded.lua',
    'client.lua'
}

dependencies {
    'es_extended',
    'NativeUILua_Reloaded',
    'mysql-async'
}