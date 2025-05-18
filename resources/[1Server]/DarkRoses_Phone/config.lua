Config = {}

-- Hintergrundbilder
Config.DefaultWallpaper = "img/wallpapers/default.png"
Config.AvailableWallpapers = {
    {id = "test1", name = "Test 1", url = "img/wallpapers/test1.png"},
    {id = "test2", name = "Test 2", url = "img/wallpapers/test2.png"}
}

-- App-Konfiguration
Config.Apps = {
    {
        id = 1,
        name = "Einstellungen",
        icon = "img/settings-app.png",
        screen = "settings",
        enabled = true
    },
    {
        id = 2, -- Eine verfügbare ID verwenden
        name = "Kontakte",
        icon = "img/contacts-app.png", -- Icon-Datei hinzufügen
        screen = "contacts",
        enabled = true
    },
    {
        id = 3, -- Wähle eine ID, die noch nicht verwendet wird
        name = "Telefon",
        icon = "img/phone-app.png", -- Stelle sicher, dass dieses Icon existiert
        screen = "phone",
        enabled = true
    },
    -- Weitere Apps können hier hinzugefügt werden
}

Config.PhoneApp = {
    -- Kostenpflichtige Anrufe aktivieren/deaktivieren
    EnableCallCost = true,
    
    -- Kosten pro Minute (in $)
    CallCostPerMinute = 0.25,
    
    -- Maximale Anrufzeit in Sekunden (0 = unbegrenzt)
    MaxCallDuration = 0, -- 5 Minuten
    
    -- Klingelton für eingehende Anrufe
    Ringtone = "default", -- Verwendeter Dateiname aus html/sounds/
    
    -- Animationen aktivieren/deaktivieren
    EnableAnimations = true,
    
    -- Anrufhistorie Einstellungen
    CallHistory = {
        -- Maximale Anzahl der angezeigten Anrufe
        MaxCalls = 30,
        
        -- Anrufe nach diesem Zeitraum automatisch löschen (in Tagen, 0 = nie)
        AutoDeleteAfterDays = 30
    }
}

-- Voice-Chat-Einstellungen
Config.EnableVoiceChat = true -- Voice-Chat für Telefonate aktivieren

-- Debug-Modus bitte im Livebetrieb rausnehmen
Config.Debug = true