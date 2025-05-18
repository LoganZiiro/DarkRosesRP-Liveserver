fx_version 'cerulean'
game 'gta5'
shared_script '@es_extended/imports.lua'

client_scripts {
    '@es_extended/locale.lua',
    'config.lua',
    'client/main.lua'
}

server_scripts {
    '@es_extended/locale.lua',
    '@mysql-async/lib/MySQL.lua',
    'config.lua',
    'server/main.lua'
}