fx_version 'cerulean'
game 'gta5'

author 'LoganZiro'
description 'Fahrschule'
version '1.0.0'

-- Abhängigkeiten
dependencies {
    'es_extended',
    'oxmysql'
}

-- Server Scripts
server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'config.lua',
    'server.lua'
}

-- Client Scripts
client_scripts {
    'config.lua',
    'client.lua'
}

-- UI Files (falls vorhanden)
ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js'
}

-- Exports (falls andere Ressourcen darauf zugreifen sollen)
exports {
    'GetPlayerLicenses',
    'HasPlayerLicense'
}

server_exports {
    'GetPlayerLicenses',
    'HasPlayerLicense',
    'AddPlayerLicense',
    'RemovePlayerLicense'
}