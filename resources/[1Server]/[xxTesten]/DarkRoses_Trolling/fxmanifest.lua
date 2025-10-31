fx_version 'cerulean'
game 'gta5'

author 'DarkRosesRP'
description 'Musik Player & Sound Player mit high_3dsounds Integration'
version '1.0.0'

-- Shared Configs
shared_scripts {
    'shared/musicplayer_config.lua',  -- Altes Musik-Player System
    'shared/soundplayer_config.lua',  -- Neues Sound-Player System (kurze Sounds ohne UI)
    'shared/videoplayer_config.lua'   -- Video-Player System (Videos und Sounds ohne UI)
}

-- Server Scripts
server_scripts {
    'server/musicplayer_server.lua',  -- Altes Musik-Player System
    'server/soundplayer_server.lua',  -- Neues Sound-Player System
    'server/videoplayer_server.lua'   -- Video-Player System
}

-- Client Scripts
client_scripts {
    'client/musicplayer_client.lua',  -- Altes Musik-Player System
    'client/soundplayer_client.lua',  -- Neues Sound-Player System
    'client/videoplayer_client.lua'   -- Video-Player System
}

-- UI für Musik-Player (nur für altes System)
ui_page 'html/musicplayer_index.html'

files {
    'html/musicplayer_index.html',
    'html/musicplayer_style.css',
    'html/musicplayer_script.js',
    'html/videoplayer_index.html',  -- Video-Player HTML (Vollbild-Video)
    -- Lokale Video-Dateien hier hinzufügen (z.B. für lokale MP4-Dateien):
    'videos/jumpscare1.mp4',
    -- 'videos/anderes_video.webm',
    -- usw...
}

dependencies {
    'es_extended',
    'high_3dsounds'
}

