fx_version 'cerulean'
games { 'gta5' }

author 'Logan'
description 'Craftingsystem'
version '1.0.0'

shared_scripts {
    '@mysql-async/lib/MySQL.lua',
    'config.lua'
}

client_scripts {
    '@NativeUILua_Reloaded/src/NativeUIReloaded.lua',
    'client.lua'
}

server_scripts {
    'server.lua'
}

dependencies {
    'oxmysql',
    'NativeUILua_Reloaded'
}

-- Client Exports
exports {
    'LearnRecipeWithAnimation',  -- Lernt ein bestimmtes Rezept mit Animation
    'LearnRandomRecipe'          -- Lernt ein zufälliges unbekanntes Rezept mit Animation
}

lua54 'yes'