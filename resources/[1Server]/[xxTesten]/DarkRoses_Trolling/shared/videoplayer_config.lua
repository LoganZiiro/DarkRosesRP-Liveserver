-- Video-Player Config
-- System für Video- und Sound-Wiedergabe ohne UI (Vollbild-Video)

-- Video Einstellungen
Config.VideoPlayerVolume = 1.0 -- Standard Lautstärke für Videos (0.0 - 1.0)
Config.VideoPlayerRange = 50.0 -- Reichweite des Sounds in Metern (für 3D Sound)
Config.VideoFullscreen = true -- Video im Vollbildmodus abspielen
Config.VideoAutoplay = true -- Video automatisch starten
Config.VideoLoop = false -- Video wiederholen

-- Sound-Only Items (können auch ohne Video verwendet werden)
Config.VideoSoundItems = {
    {
        itemName = 'video_sound_1', -- Item Name (muss in ESX DB existieren)
        name = "Sound 1", -- Anzeigename (optional, für Logs)
        videoUrl = nil, -- Kein Video
        soundUrl = "https://files.darkroses-rp.de/raw/HqXmiO82f4rIfZkE.mp3", -- URL zum Sound-File
    },
    {
        itemName = 'video_sound_2',
        name = "Sound 2",
        videoUrl = nil,
        soundUrl = "https://files.darkroses-rp.de/raw/ObVmVwVv4ERhvqex.mp3",
    }
    -- Weitere Sounds hier hinzufügen...
}

-- Video-Items (mit Video und optionalem Sound)
-- WICHTIG für lokale Dateien:
-- 1. Lokale Video-Dateien müssen in der fxmanifest.lua unter "files" registriert sein
-- 2. Verwende relative Pfade (z.B. "videos/mein_video.mp4" oder "/videos/mein_video.mp4")
-- 3. HTTP/HTTPS URLs funktionieren auch direkt (z.B. "https://example.com/video.mp4")
-- 4. Beispiel für lokales Video: videoUrl = "videos/mein_video.mp4"
Config.VideoItems = {
    {
        itemName = 'video_item_1', -- Item Name (muss in ESX DB existieren)
        name = "Video 1", -- Anzeigename (optional, für Logs)
        videoUrl = "https://files.darkroses-rp.de/raw/U7ag1c00qD1Up3nF.mp4", -- URL zum Video-File (HTTP/HTTPS) oder lokaler Pfad (z.B. "videos/video1.mp4")
        soundUrl = "https://files.darkroses-rp.de/raw/rCSTgvyXzxy3WPzC.mp3", -- Optional: Separater Sound (wenn nil, wird Video-Sound verwendet)
        -- WICHTIG: Für lokale Sound-Dateien benötigt high_3dsounds HTTP/HTTPS URLs - lokale Sounds funktionieren NICHT!
    }
    -- Weitere Videos hier hinzufügen...
    -- Beispiel für lokales Video:
    -- {
    --     itemName = 'video_item_2',
    --     name = "Lokales Video",
    --     videoUrl = "videos/mein_video.mp4", -- Lokale Datei (muss in fxmanifest.lua unter "files" sein)
    --     soundUrl = nil, -- Kein separater Sound (Video-Sound wird verwendet)
    -- }
}

-- Erlaubte Video-Formate
Config.AllowedVideoFormats = {
    '.mp4',
    '.webm',
    '.ogg'
}

-- Erlaubte Sound-Formate
Config.AllowedSoundFormats = {
    '.mp3',
    '.ogg',
    '.wav'
}

