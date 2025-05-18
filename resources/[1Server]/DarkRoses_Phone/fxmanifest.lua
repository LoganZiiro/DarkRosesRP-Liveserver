fx_version 'cerulean'
game 'gta5'

name 'DarkRoses_Phone'
description 'Endlich ist es soweit'
author 'Logan'
version '1.0.0'

client_scripts {
    '@es_extended/locale.lua',
    'config.lua',
    'client/client.lua',
    'apps/**/client.lua',
    'modules/**/client.lua'  -- Neue modulare Struktur
}

server_scripts {
    '@es_extended/locale.lua',
    '@mysql-async/lib/MySQL.lua',
    'config.lua',
    'server/server.lua',
    'apps/**/server.lua',
    'modules/**/server.lua'  -- Neue modulare Struktur
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js',
    'html/app-loader.js',
    'html/img/*.png',
    'html/img/wallpapers/*.png',
    'html/sounds/*.mp3',
    'html/apps/**/app.html',
    'html/apps/**/app.css',
    'html/apps/**/app.js',
    'html/modules/**/style.css',  -- CSS für Module
    'html/modules/**/script.js'   -- JavaScript für Module
}

dependencies {
    'es_extended',
    'mysql-async',
    'yaca-voice'
}

exports {
    'getPhoneStatus'
}

server_exports {
    'getPhoneBalance',
    'addPhoneBalance'
}