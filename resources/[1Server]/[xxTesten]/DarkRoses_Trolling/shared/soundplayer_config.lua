-- Sound-Player Config (erweitert die bestehende Config)
-- Sound Einstellungen für Sound-Player (können von Musik-Player unterschiedlich sein)

-- Stelle sicher, dass Config existiert (falls musicplayer_config.lua zuerst geladen wird)
if not Config then
    Config = {}
end

Config.SoundPlayerVolume = 1.0 -- Standard Lautstärke für Sound-Player (0.0 - 1.0)
Config.SoundPlayerRange = 50.0 -- Reichweite des Sounds in Metern (für 3D Sound)

-- Sound-Items (jedes Item spielt einen kurzen Sound ab)
-- WICHTIG: itemName muss als Item in der ESX Datenbank existieren!
Config.SoundItems = {
    {
        itemName = 'sound_item_1', -- Item Name (muss in ESX DB existieren)
        name = "Sound 1", -- Anzeigename (optional, für Logs)
        url = "https://files.darkroses-rp.de/raw/HqXmiO82f4rIfZkE.mp3", -- URL zum Sound-File
    },
    {
        itemName = 'sound_item_2',
        name = "Sound 2",
        url = "https://files.darkroses-rp.de/raw/ObVmVwVv4ERhvqex.mp3",
    }
    -- Weitere Sounds hier hinzufügen...
}

-- Erlaubte Formate
Config.AllowedFormats = {
    '.mp3',
    '.ogg',
    '.wav'
}

