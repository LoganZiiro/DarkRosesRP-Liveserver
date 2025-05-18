fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'DarkRoses_Gewichtsverhalten'
author 'DarkRoses'
description 'Gewichtsverhalten'
version '1.0.0'

shared_script 'config.lua'

client_scripts {
    'client/player.lua',
    'client/vehicle.lua',
    'client/main.lua'
}

server_scripts {
    'server/main.lua'
}

dependencies {
    'es_extended',
    'tgiann-inventory'
}