-- shared/config.lua

Config = {}

-- Allgemeine Einstellungen
Config.Debug = true -- Wenn true, werden viele nützliche Infos in der Konsole ausgegeben

-- Sprach-Einstellungen
Config.VoiceRanges = {
    { name = 'Flüstern', range = 3.0 },
    { name = 'Normal', range = 8.0 },
    { name = 'Schreien', range = 20.0 }
}
Config.DefaultVoiceRange = 2 -- Index aus der Tabelle oben (Normal)

-- Tastenbelegungen (Key Mappings)
-- Eine Liste findest du hier: https://docs.fivem.net/docs/game-references/controls/
Config.Keybinds = {
    PushToTalk = 344, -- Taste: LCTRL (Beispiel)
    ChangeVoiceRange = 21 -- Taste: Y (Beispiel)
}

-- Funk-Einstellungen
Config.EnableRadio = true
Config.RadioFrequencies = {
    { name = "Polizei", id = "police", allowedJobs = {"police"} },
    { name = "Medics", id = "ems", allowedJobs = {"ambulance"} }
    -- etc.
}

-- Telefon-Einstellungen
Config.EnablePhone = true

-- Hier können später Dutzende weitere Einstellungen hinzugefügt werden.