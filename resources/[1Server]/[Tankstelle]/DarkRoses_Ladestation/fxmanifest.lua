fx_version 'cerulean'
game 'gta5'
shared_script 'config.lua'

client_script 'client/main.lua'
server_script {
    '@mysql-async/lib/MySQL.lua', -- für Datenbank-Integration
    'server/main.lua'
}
