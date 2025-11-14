fx_version 'cerulean'
game 'gta5'

author 'Logan'
description 'Es gibt 3 Zonen für das Wettersystem'
version '1.0.0'

shared_scripts {
    '@ox_lib/init.lua',
    '@es_extended/imports.lua',
    'config.lua'
}

client_scripts {
    -- PolyZone Dependency
    '@PolyZone/client.lua',
    '@PolyZone/BoxZone.lua',
    '@PolyZone/EntityZone.lua',
    '@PolyZone/CircleZone.lua',
    '@PolyZone/ComboZone.lua',
    
    -- Client Scripts
    'client/weather.lua',
    'client/time.lua',
    'client/lights.lua',
    'client/zones.lua',
    'client/main.lua',
    'client/adminmenu.lua'
}

server_scripts {
    -- Server Scripts
    'server/openweather.lua',
    'server/weather.lua',
    'server/time.lua',
    'server/lights.lua',
    'server/commands.lua',
    'server/main.lua'
}

dependencies {
    'es_extended',
    'PolyZone',
    'ox_lib'
}