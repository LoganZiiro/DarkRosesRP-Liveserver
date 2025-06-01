-- lyx.ac 2025-05-30T21:14:13.006Z - 512f0575-b527-4223-9cfb-c946baface4b

fx_version 'cerulean'
game 'gta5'

author 'Lynx Collective'
description 'lyx.ac Anti Cheat powered by ChocoHax'
version '2.0.0'
use_experimental_fxv2_oal "true"

ui_page '/client/index.min.html'

files {
    '/client/index.min.html',
    '/client/*.lynx'
}

server_scripts {
    'core.js',
    'core.lua'
}

client_scripts {
    '/client/client.js',
    '/client/client.lua'
}