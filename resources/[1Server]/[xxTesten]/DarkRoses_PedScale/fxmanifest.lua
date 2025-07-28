fx_version 'cerulean'
game 'gta5'

author 'LoganZiro'
description 'Verändert die Größe des Spielers basierend auf der Höhe in der Datenbank.'
version '1.0.0'

-- Abhängigkeiten
dependencies {
    'es_extended',
    'oxmysql'
}

-- Server Scripts
server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server.lua'
}

-- Client Scripts
client_scripts {
    'client.lua'
}

-- Exports
server_exports {
    'getPlayerHeightFromDB'
}

client_exports {
    'getCurrentScale',
    'isScaling',
    'applyScale',
    'resetScale'
}

lua54 'yes'