-- fxmanifest.lua

fx_version 'cerulean'
game 'gta5'
author 'LoganZiro'
description 'Eine Lua-Version von YACA für FiveM.'
version '1.0.0'

-- UI-Dateien
ui_page 'ui/index.html'

files {
    'ui/index.html',
    'ui/style.css',      -- Passe dies an die echten Dateinamen aus dem Original an
    'ui/script.js',      -- Passe dies an die echten Dateinamen aus dem Original an
    'ui/sounds/*.ogg'    -- Alle Sounds
}

-- Geteilte Skripte
shared_scripts {
    'shared/config.lua',
    'shared/utils.lua'
}

-- Client-Skripte
client_scripts {
    'client/main_client.lua',
    'client/core.lua',
    'client/radio.lua',
    'client/phone.lua',
    'client/megaphone.lua',
    'client/effects.lua',
    'client/keybinds.lua',
    'client/nui.lua'
}

-- Server-Skripte
server_scripts {
    'server/main_server.lua',
    'server/core.lua',
    'server/events.lua'
}