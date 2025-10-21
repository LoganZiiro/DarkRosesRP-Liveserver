fx_version "cerulean"
games {"gta5"}

author 'DarkRoses RP'
description 'Gang Aim Animation System mit Datenbank-Speicherung, Waffenschein-Prüfung und Dual-Wield System'
version '2.1.0'

server_scripts {
    '@mysql-async/lib/MySQL.lua',
    'config.lua',
    'server.lua',
    'test_dualwield.lua'
}

client_scripts {
    "NativeUI.lua",
    "config.lua",
    "functions.lua",
    "menu.lua",
    "dualwield.lua",
    "test_dualwield.lua"
}