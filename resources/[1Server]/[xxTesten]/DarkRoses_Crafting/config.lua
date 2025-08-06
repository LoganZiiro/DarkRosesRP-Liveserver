-- ====================================================
-- ============= Crafting-System Konfiguration ===========
-- ====================================================

Config = {}
Config.Debug = false -- Debug-Modus aktivieren/deaktivieren

-- Workbench-Haltbarkeitssystem
Config.WorkbenchDurability = {
    maxFreeCrafts = 20,        -- Anzahl der kostenlosen Crafting-Vorgänge bevor Verschleiß beginnt
    breakChancePerUse = 1,     -- Prozent-Wahrscheinlichkeit pro zusätzlicher Nutzung nach maxFreeCrafts
    enableVisualEffects = true, -- Aktiviert Partikel-Effekte und Sounds wenn Workbench kaputt geht
    enablePersistence = true   -- Speichert Workbench-Zustand in Datenbank (überlebt Server-Restarts)
}

-- Craftingstationen
Config.CraftingStations = {
    ["waffentisch"] = {
        label = "Waffenwerkbank",
        model = `prop_toolchest_03`, -- Prop Model Hash
        coords = {
            vector3(1224.4, -1434.6, 34.8), -- Standort 1
            vector3(1775.4, 3335.6, 41.1),  -- Standort 2
        },
        radius = 2.0, -- Interaktionsradius
        allowedRecipes = {"minderwertige_waffenteile", "billige_waffenteile", "billige_waffenteile2", "waffen_oel"}, -- Erlaubte Rezepte an dieser Station
        supportsDurability = true -- Ob diese Station Haltbarkeitssystem unterstützt
    },
    
    -- Beispiel für weitere Station
    ["chemietisch"] = {
        label = "Chemielabor",
        model = `bkr_prop_meth_table01a`, -- Beispiel Prop
        coords = {
            vector3(1500.0, -2100.0, 50.0), -- Beispiel Standort
        },
        radius = 2.5,
        allowedRecipes = {"chemische_verbindung", "medikament"}, -- Beispiel Rezepte
        supportsDurability = true
    },
}

-- Rezepte
Config.Recipes = {
    ["minderwertige_waffenteile"] = { -- Wichtig genau der gleiche Name wie das Item
        label = "Minderwertige Waffenteile",
        ingredients = {
            {item = "eisen", amount = 1},
            {item = "gummi", amount = 1}
        },
        time = 5, -- Sekunden für die Herstellung
        output = {item = "minderwertige_waffenteile", amount = 1},
        requiresRecipe = false, -- Spieler benötigt Rezept
        showAlways = false,
        durabilityImpact = 1, -- Wie viel Haltbarkeit diese Herstellung kostet (Standard: 1)
        animation = {
            dict = "mini@repair", -- Animations-Dictionary
            anim = "fixing_a_ped", -- Animations-Name
            flag = 1, -- Flag für die Animation (1 = normale Animation)
            scenario = "PROP_HUMAN_BUM_BIN" -- Alternativ zum Dict/Anim kann ein Szenario verwendet werden
        }
    },
    ["billige_waffenteile"] = { -- Wichtig genau der gleiche Name wie das Item
        label = "billige Waffenteile",
        ingredients = {
            {item = "eisen", amount = 1},
            {item = "gummi", amount = 1}
        },
        time = 5,
        output = {item = "billige_waffenteile", amount = 1},
        requiresRecipe = true,
        showAlways = false,
        durabilityImpact = 1,
        animation = {
            dict = "mini@repair", -- Animations-Dictionary
            anim = "fixing_a_ped", -- Animations-Name
            flag = 1, -- Flag für die Animation (1 = normale Animation)
            scenario = "PROP_HUMAN_BUM_BIN" -- Alternativ zum Dict/Anim kann ein Szenario verwendet werden
        }
    },
    ["waffen_oel"] = { -- Wichtig genau der gleiche Name wie das Item
        label = "Waffen Öl",
        ingredients = {
            {item = "eisen", amount = 1},
            {item = "phone", amount = 1}
        },
        time = 5,
        output = {item = "waffen_oel", amount = 1},
        requiresRecipe = true,
        showAlways = false,
        durabilityImpact = 1,
        animation = {
            dict = "mini@repair", -- Animations-Dictionary
            anim = "fixing_a_ped", -- Animations-Name
            flag = 1, -- Flag für die Animation (1 = normale Animation)
            scenario = "PROP_HUMAN_BUM_BIN" -- Alternativ zum Dict/Anim kann ein Szenario verwendet werden
        }
    },
    ["billige_waffenteile2"] = { -- Wichtig genau der gleiche Name wie das Item
        label = "billige Waffenteile 2",
        ingredients = {
            {item = "eisen", amount = 1},
            {item = "gummi", amount = 1},
            {item = "gummi2", amount = 1}
        },
        time = 5,
        output = {item = "billige_waffenteile2", amount = 1},
        requiresRecipe = false,
        showAlways = true,
        durabilityImpact = 2, -- Schwierigere Herstellung = mehr Verschleiß
        animation = {
            dict = "mini@repair", -- Animations-Dictionary
            anim = "fixing_a_ped", -- Animations-Name
            flag = 1, -- Flag für die Animation (1 = normale Animation)
            scenario = "PROP_HUMAN_BUM_BIN" -- Alternativ zum Dict/Anim kann ein Szenario verwendet werden
        }
    },
    
    -- Beispiele für Chemie-Rezepte
    ["chemische_verbindung"] = {
        label = "Chemische Verbindung",
        ingredients = {
            {item = "chemikalie_a", amount = 2},
            {item = "chemikalie_b", amount = 1}
        },
        time = 10,
        output = {item = "chemische_verbindung", amount = 1},
        requiresRecipe = true,
        showAlways = false,
        durabilityImpact = 3, -- Chemie ist anspruchsvoller für Equipment
        animation = {
            scenario = "PROP_HUMAN_PARKING_METER"
        }
    },
    ["medikament"] = {
        label = "Medikament",
        ingredients = {
            {item = "chemische_verbindung", amount = 1},
            {item = "wasser", amount = 2}
        },
        time = 15,
        output = {item = "medikament", amount = 3},
        requiresRecipe = true,
        showAlways = false,
        durabilityImpact = 2,
        animation = {
            scenario = "PROP_HUMAN_PARKING_METER"
        }
    }
}

-- Interaktions-Einstellungen (ESX-System)
Config.Interaction = {
    useKeyPrompts = true,              -- Zeigt Tastenprompts an (E für Craften, G für Einpacken)
    interactionDistance = 2.5,         -- Standardinteraktionsdistanz
    showDistanceInPrompt = true,       -- Zeigt Entfernung im Prompt an
    enableMarkers = true,              -- Marker an Workbenches anzeigen
    markerType = 1,                    -- Marker-Typ
    markerSize = vector3(2.0, 2.0, 0.5), -- Marker-Größe
    markerColor = {r = 0, g = 255, b = 0, a = 150}, -- Marker-Farbe (Grün)
    showWorkbenchStatus = true,        -- Zeigt Workbench-Status im Prompt
}

-- Benachrichtigungen
Config.Notifications = {
    cooldown = 5000, -- Anzeigedauer in Millisekunden
    types = {
        success = "success",
        error = "error",
        info = "info",
        warning = "warning"
    },
    workbenchWarnings = {
        enabled = true,              -- Warnungen bei Workbench-Verschleiß aktivieren
        warningAt = 15,             -- Warnung bei X Nutzungen
        criticalAt = 18             -- Kritische Warnung bei X Nutzungen
    }
}

-- UI-Einstellungen
Config.UI = {
    menu = "esx_menu_default", -- ESX Menüsystem
    progressbar = "DarkRoses_Progressbar", -- Welche Progressbar-Ressource soll verwendet werden?
    showWorkbenchStatus = true, -- Zeigt Workbench-Status im Crafting-Menü
    durabilityDisplay = {
        showInMenu = true,          -- Zeigt Haltbarkeit im Crafting-Menü
        showPercentage = true,      -- Zeigt Haltbarkeit als Prozent
        colorCodeStatus = true      -- Färbt Status je nach Haltbarkeit
    },
    textScale = 0.4,               -- Textgröße für Prompts
    textFont = 4                   -- Schriftart für Prompts
}

-- Reparatur-System
Config.RepairSystem = {
    enabled = true,                 -- Reparatur-System aktivieren
    repairItems = {                 -- Items, die zur Reparatur verwendet werden können
        ["werkzeugkasten"] = {
            repairAmount = 10,      -- Wie viele Nutzungen zurückgesetzt werden
            consumeItem = true,     -- Item wird verbraucht
            repairTime = 30,        -- Sekunden für Reparatur
            requiresSkill = false   -- Ob ein Skill-Check erforderlich ist
        },
        ["profi_werkzeugkasten"] = {
            repairAmount = 20,      -- Vollständige Reparatur
            consumeItem = true,
            repairTime = 45,
            requiresSkill = true,
            skillCheck = {
                difficulty = "medium", -- easy, medium, hard
                attempts = 3
            }
        }
    },
    adminRepairCommand = "repairworkbench", -- Admin-Befehl für Reparatur
    playerCanRepair = true,                 -- Spieler können selbst reparieren
    mechanicJobOnly = false                 -- Nur Mechaniker können reparieren
}

-- Partikel- und Sound-Effekte
Config.Effects = {
    workbenchBreak = {
        particles = {
            enabled = true,
            asset = "core",
            effect = "exp_grd_bzgas_smoke",
            duration = 10000,   -- 10 Sekunden
            scale = 1.0
        },
        sounds = {
            enabled = true,
            sound = "CHECKPOINT_MISSED",
            soundset = "HUD_MINI_GAME_SOUNDSET",
            volume = 0.5
        }
    },
    workbenchRepair = {
        particles = {
            enabled = true,
            asset = "core",
            effect = "exp_grd_flare",
            duration = 3000,
            scale = 0.5
        },
        sounds = {
            enabled = true,
            sound = "CHECKPOINT_PERFECT",
            soundset = "HUD_MINI_GAME_SOUNDSET",
            volume = 0.3
        }
    }
}

-- Statistiken und Logs
Config.Statistics = {
    enabled = true,                 -- Statistik-System aktivieren
    logWorkbenchUsage = true,      -- Workbench-Nutzung loggen
    logCraftingActivity = true,    -- Crafting-Aktivität loggen
    logBreakEvents = true,         -- Workbench-Kaputtgehen loggen
    logRepairEvents = true,        -- Reparatur-Events loggen
    webhookUrl = "",               -- Discord Webhook für Logs (optional)
    detailedLogs = false           -- Detaillierte Logs (Performance-Impact)
}

-- Key Bindings (Tastenbelegung)
Config.Keys = {
    craft = 38,        -- E-Taste zum Craften
    pickup = 47,       -- G-Taste zum Einpacken von Workbenches
    confirm = 18,      -- Enter-Taste für Bestätigungen (beim Platzieren)
    cancel = 73,       -- X-Taste zum Abbrechen
    -- Platzierungs-Steuerung
    moveUp = 172,      -- Pfeil nach oben
    moveDown = 173,    -- Pfeil nach unten
    rotateLeft = 174,  -- Pfeil nach links
    rotateRight = 175, -- Pfeil nach rechts
    spaceSelect = 22   -- Leertaste als alternative Auswahltaste
}