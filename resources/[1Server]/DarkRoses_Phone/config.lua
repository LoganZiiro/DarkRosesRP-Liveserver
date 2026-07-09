Config = {}

-- Hintergrundbilder
Config.DefaultWallpaper = "img/wallpapers/default.png"
Config.AvailableWallpapers = {
    {id = "test1", name = "Test 1", url = "img/wallpapers/test1.png"},
    {id = "test2", name = "Test 2", url = "img/wallpapers/test2.png"}
}

-- App-Konfiguration - KORRIGIERT: Verschiedene IDs für jede App
Config.Apps = {
    {
        id = 1,
        name = "Einstellungen",
        icon = "img/settings-app.png",
        screen = "settings",
        enabled = true
    },
    {
        id = 2,
        name = "Kontakte",
        icon = "img/contacts-app.png",
        screen = "contacts",
        enabled = true
    },
    {
        id = 3, -- Phone-App bekommt ID 3
        name = "Telefon",
        icon = "img/phone-app.png",
        screen = "phone",
        enabled = true
    },
    {
        id = 4,
        name = "Nachrichten",
        icon = "img/nessenger-app.png",
        screen = "messenger",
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

    -- Gruppenanrufe aktivieren/deaktivieren
    EnableGroupCalls = true,

    -- Maximale Teilnehmerzahl bei einem Gruppenanruf (inkl. Ersteller)
    MaxGroupCallParticipants = 5,

    -- Anrufhistorie Einstellungen
    CallHistory = {
        -- Maximale Anzahl der angezeigten Anrufe
        MaxCalls = 30,
        
        -- Anrufe nach diesem Zeitraum automatisch löschen (in Tagen, 0 = nie)
        AutoDeleteAfterDays = 30
    }
}

-- NEU: Animation-Konfiguration
Config.Animations = {
    -- Telefon-Halte-Animation (beim Öffnen des Telefons)
    PhoneHolding = {
        enabled = true,
        dict = "cellphone@",
        anim = "cellphone_text_read_base",
        flag = 49, -- ANIM_FLAG_ENABLE_PLAYER_CONTROL
        blendIn = 2.0,
        blendOut = 2.0,
        duration = -1, -- Unendlich
        playbackRate = 0,
        lockX = false,
        lockY = false,
        lockZ = false
    },
    
    -- Telefonat-Animation (am Ohr)
    PhoneCalling = {
        enabled = true,
        dict = "cellphone@",
        anim = "cellphone_call_listen_base",
        flag = 49, -- ANIM_FLAG_ENABLE_PLAYER_CONTROL
        blendIn = 2.0,
        blendOut = 2.0,
        duration = -1, -- Unendlich
        playbackRate = 0,
        lockX = false,
        lockY = false,
        lockZ = false
    },
    
    -- Prop-Konfiguration
    Props = {
        -- Telefon-Prop beim Halten
        holding = {
            model = "prop_phone_ing",
            bone = 28422, -- Rechte Hand (SKEL_R_Hand)
            offset = {x = 0.0, y = 0.0, z = 0.0},
            rotation = {x = 0.0, y = 0.0, z = 0.0}
        },
        
        -- Telefon-Prop beim Telefonieren
        calling = {
            model = "prop_phone_ing",
            bone = 28422, -- Rechte Hand (SKEL_R_Hand)
            offset = {x = 0.0, y = 0.0, z = 0.0},
            rotation = {x = 0.0, y = 0.0, z = 0.0}
        }
    },
    
    -- Situationen, in denen Animationen automatisch gestoppt werden
    AutoStop = {
        onDeath = true,        -- Animation stoppen wenn Spieler stirbt
        onSwimming = true,     -- Animation stoppen beim Schwimmen
        onVehicleEnter = false, -- Animation beim Einsteigen ins Fahrzeug stoppen (optional)
        onCombat = true        -- Animation im Kampf stoppen
    }
}

-- Voice-Chat-Einstellungen (YACA)
Config.EnableVoiceChat = true -- Voice-Chat für Telefonate aktivieren

-- YACA Voice System Settings - ERWEITERT MIT LAUTSPRECHER (KORRIGIERT)
Config.YacaVoice = {
    -- Welcher Filter soll für Telefonate verwendet werden?
    -- "PHONE" = Moderner Telefonfilter
    -- "PHONE_HISTORICAL" = Älterer Telefonfilter (mehr Rauschen)
    phoneFilter = "PHONE",
    
    -- NEUE LAUTSPRECHER-FUNKTIONEN
    speaker = {
        -- Soll der Telefon-Lautsprecher automatisch unterstützt werden?
        autoSpeaker = true,
        
        -- Automatisch Lautsprecher aktivieren wenn Handy weggesteckt wird?
        autoOnPhonePutAway = true,
        
        -- Automatisch Lautsprecher deaktivieren wenn Handy wieder rausgeholt wird?
        autoOffPhoneTakeOut = true,
        
        -- Sollen andere Spieler den Lautsprecher hören können?
        enableAmbientSound = true,
        
        -- Distanz in der andere Spieler den Lautsprecher hören können
        ambientDistance = 10.0,
        
        -- Sound-Benachrichtigungen für Lautsprecher?
        enableSoundNotifications = true,
        
        -- Visual UI-Indikator für Lautsprecher anzeigen?
        showSpeakerIndicator = true
    },
    
    -- Debug-Logs für YACA-Voice-Calls anzeigen?
    debugCalls = true,
    
    -- Erweiterte Animation-Integration - KORRIGIERT FÜR FREIE BEWEGUNG
    animation = {
        -- Soll sich die Animation ändern wenn Lautsprecher an ist?
        differentAnimationOnSpeaker = false, -- DEAKTIVIERT für freie Bewegung
        
        -- Animation für Lautsprecher-Modus (wird nicht verwendet wenn differentAnimationOnSpeaker = false)
        speakerAnimation = {
            type = "none", -- Keine Animation für freie Bewegung
            scenario = nil,
            dict = nil,
            anim = nil,
            flag = nil,
            blendIn = nil,
            blendOut = nil,
            duration = -1,
            playbackRate = nil,
            lockX = false,
            lockY = false,
            lockZ = false
        }
    }
}

Config.MessengerApp = {
    EnableSmsCost = true,
    SmsCost = 0.05,
    MaxMessageLength = 1024,
    HistoryLimit = 120,
    AutoMarkRead = true
}

-- Debug-Modus bitte im Livebetrieb rausnehmen
Config.Debug = true