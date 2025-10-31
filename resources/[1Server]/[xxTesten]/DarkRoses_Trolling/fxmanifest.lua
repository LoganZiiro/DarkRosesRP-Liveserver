fx_version 'cerulean'
game 'gta5'

author 'DarkRosesRP'
description 'Musik Player & Sound Player mit high_3dsounds Integration'
version '1.0.0'

-- Shared Configs
shared_scripts {
    'shared/musicplayer_config.lua',  -- Altes Musik-Player System
    'shared/soundplayer_config.lua'   -- Neues Sound-Player System (kurze Sounds ohne UI)
}

-- Server Scripts
server_scripts {
    'server/musicplayer_server.lua',  -- Altes Musik-Player System
    'server/soundplayer_server.lua'   -- Neues Sound-Player System
}

-- Client Scripts
client_scripts {
    'client/musicplayer_client.lua',  -- Altes Musik-Player System
    'client/soundplayer_client.lua'   -- Neues Sound-Player System
}

-- UI für Musik-Player (nur für altes System)
ui_page 'html/musicplayer_index.html'

files {
    'html/musicplayer_index.html',
    'html/musicplayer_style.css',
    'html/musicplayer_script.js'
}

dependencies {
    'es_extended',
    'high_3dsounds'
}

