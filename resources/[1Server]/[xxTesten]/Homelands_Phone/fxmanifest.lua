fx_version 'cerulean'
game 'gta5'

name 'Homelands_Phone'
description 'Homelands Handy System mit YaCA-Voice Integration'
version '1.0.0'
author 'LoganZiiro'

ui_page 'html/index.html'

files {
    -- UI Kern
    'html/index.html',
    'html/style.css',
    'html/script.js',

    -- Apps (Design + Logik je eigener Ordner)
    'apps/phone/phone.css',
    'apps/phone/phone.js',
    'apps/contacts/contacts.css',
    'apps/contacts/contacts.js',
    'apps/messages/messages.css',
    'apps/messages/messages.js',
    'apps/settings/settings.css',
    'apps/settings/settings.js',

    -- Module-System
    'modules/**',
}

client_scripts {
    'shared/utils.lua',

    -- Kern (Öffnen/Schließen/Keybind)
    'client/main.lua',

    -- App-spezifische Client-Skripte
    'apps/phone/client.lua',
    'apps/contacts/client.lua',
    'apps/messages/client.lua',
    'apps/settings/client.lua',    -- inkl. YaCA-Voice
}

server_scripts {
    'shared/utils.lua',

    -- Migrations-Runner (MUSS zuerst laufen — legt alle Tabellen an)
    'server/migrations.lua',

    -- Kern (Player Lifecycle)
    'server/main.lua',

    -- App-spezifische Server-Skripte
    'apps/phone/server.lua',
    'apps/contacts/server.lua',
    'apps/messages/server.lua',
    'apps/settings/server.lua',
}

shared_scripts {
    'config.lua',
}

lua54 'yes'
