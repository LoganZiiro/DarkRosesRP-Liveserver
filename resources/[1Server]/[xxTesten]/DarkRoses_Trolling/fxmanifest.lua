fx_version 'cerulean'
game 'gta5'

author 'DarkRosesRP'
description 'Musik Player & Sound Player mit high_3dsounds Integration'
version '1.0.0'

-- Shared Configs
shared_scripts {
    'shared/musicplayer_config.lua',  -- Musik-Player System
    'shared/soundplayer_config.lua'   -- Sound-Player System (kurze Sounds ohne UI)
}

-- Server Scripts
server_scripts {
    'server/musicplayer_server.lua',  -- Musik-Player System
    'server/soundplayer_server.lua'   -- Sound-Player System
}

-- Client Scripts
client_scripts {
    'client/musicplayer_client.lua',  -- Musik-Player System
    'client/soundplayer_client.lua'   -- Sound-Player System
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

