fx_version 'cerulean'
game 'gta5'

author 'DarkRoses'
description 'Sirenen System mit UI für Einsatzfahrzeuge - Horizontales & Vertikales Layout'
version '2.4.0'

shared_scripts {
    'config.lua'
}

client_scripts {
    'client/main.lua'
}

server_scripts {
    'server/main.lua'
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js',
    'data/player_layouts.json'
}
