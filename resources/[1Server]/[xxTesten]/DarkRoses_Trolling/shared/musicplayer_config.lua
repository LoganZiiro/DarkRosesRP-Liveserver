-- Musik-Player Config
-- Stelle sicher, dass Config existiert (falls andere Configs zuerst geladen werden)
if not Config then
    Config = {}
end

-- Sound Einstellungen
Config.DefaultVolume = 0.5 -- Standard Lautstärke (0.0 - 1.0)
Config.SoundRange = 50.0 -- Reichweite des Sounds in Metern
Config.LoopSound = false -- Soll der Sound wiederholt werden?

-- Albumcover Einstellungen
Config.DefaultAlbumCover = 'https://via.placeholder.com/300x300/000000/FFFFFF?text=Album+Cover'
Config.ShowAlbumCover = true

-- Player UI Einstellungen
Config.PlayerPosition = 'bottom-right' -- 'top-left', 'top-right', 'bottom-left', 'bottom-right'
Config.PlayerSize = {
    width = 400,
    height = 150
}

-- Musik-Titel (jeder Track hat sein eigenes Item)
-- WICHTIG: itemName muss als Item in der ESX Datenbank existieren!
Config.MusicTracks = {
    {
        itemName = 'music_cd_1', -- Item Name (muss in ESX DB existieren)
        name = "Track 1",
        url = "https://files.darkroses-rp.de/raw/ObVmVwVv4ERhvqex.mp3", -- URL zum Sound-File
        albumCover = "https://files.darkroses-rp.de/raw/scg2XXc4Z3X9qAGx.png"
    }
}

-- Erlaubte Formate
Config.AllowedFormats = {
    '.mp3',
    '.ogg',
    '.wav'
}

