-- ====================================================
-- ============= Crafting-System Konfiguration ===========
-- ====================================================

Config = {}
Config.Debug = true -- Debug-Modus aktivieren/deaktivieren (Optimiert für tgiann-inventory)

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
        model = `gr_prop_gr_bench_01a`, -- Prop Model Hash
        coords = {
            vector3(1224.4, -1434.6, 34.8), -- Standort 1
            vector3(1775.4, 3335.6, 41.1),  -- Standort 2
        },
        radius = 2.0, -- Interaktionsradius
        allowedRecipes = {"test_3", "test_6", "test_9"}, -- Erlaubte Rezepte an dieser Station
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
    ["test_3"] = { -- Wichtig genau der gleiche Name wie das Item
        label = "Test 3 - Show Always ohne Rezept",
        ingredients = {
            {item = "test_1", amount = 1},
            {item = "test_2", amount = 1}
        },
        time = 5, -- Sekunden für die Herstellung
        output = {item = "test_3", amount = 1},
        requiresRecipe = false, -- Spieler benötigt Rezept
        showAlways = true,
        durabilityImpact = 1, -- Wie viel Haltbarkeit diese Herstellung kostet (Standard: 1)
        animation = {
            dict = "mini@repair", -- Animations-Dictionary
            anim = "fixing_a_ped", -- Animations-Name
            flag = 1, -- Flag für die Animation (1 = normale Animation)
            scenario = "PROP_HUMAN_BUM_BIN" -- Alternativ zum Dict/Anim kann ein Szenario verwendet werden
        }
    },
    ["test_6"] = { -- Wichtig genau der gleiche Name wie das Item
        label = "Test 6 - Rezept erforderlich",
        ingredients = {
            {item = "test_4", amount = 1},
            {item = "test_5", amount = 1}
        },
        time = 5,
        output = {item = "test_6", amount = 1},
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
    ["test_9"] = { -- Wichtig genau der gleiche Name wie das Item
        label = "Test 9 - WEnn man richtige Items hat, wird es angezeigt",
        ingredients = {
            {item = "test_7", amount = 1},
            {item = "test_8", amount = 1}
        },
        time = 5,
        output = {item = "test_9", amount = 1},
        requiresRecipe = false,
        showAlways = false,
        durabilityImpact = 1,
        animation = {
            dict = "mini@repair", -- Animations-Dictionary
            anim = "fixing_a_ped", -- Animations-Name
            flag = 1, -- Flag für die Animation (1 = normale Animation)
            scenario = "PROP_HUMAN_BUM_BIN" -- Alternativ zum Dict/Anim kann ein Szenario verwendet werden
        }
    }
    
    -- Beispiele für Chemie-Rezepte
    --[[["medikament"] = {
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
    }]]--
}

-- Interaktions-Einstellungen
Config.Interaction = {
    useOxTarget = true,                -- ox_target verwenden (false = 3D Text)
    interactionDistance = 2.5,         -- Interaktionsdistanz für ox_target
    targetIcon = "fas fa-hammer",      -- Icon für ox_target
    targetLabel = "Werkbank öffnen",   -- Label für ox_target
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

-- Upgrade-System für Werkbänke
Config.UpgradeSystem = {
    enabled = true,                 -- Upgrade-System aktivieren
    maxLevel = 3,                   -- Maximales Werkbank-Level
    
    -- Level-spezifische Vorteile
    levelBenefits = {
        [1] = {  -- Level 1 (Standard)
            label = "Basis-Werkbank",
            maxFreeCrafts = 20,         -- Kostenlose Crafts vor Verschleiß
            breakChanceModifier = 1.0,  -- Multiplier für Bruchwahrscheinlichkeit
            craftingSpeedModifier = 1.0 -- Multiplier für Crafting-Geschwindigkeit
        },
        [2] = {  -- Level 2
            label = "Verbesserte Werkbank",
            maxFreeCrafts = 40,         -- Mehr kostenlose Crafts
            breakChanceModifier = 0.7,  -- 30% weniger Bruchwahrscheinlichkeit
            craftingSpeedModifier = 0.85 -- 15% schneller
        },
        [3] = {  -- Level 3
            label = "Meister-Werkbank",
            maxFreeCrafts = 80,         -- Noch mehr kostenlose Crafts
            breakChanceModifier = 0.4,  -- 60% weniger Bruchwahrscheinlichkeit
            craftingSpeedModifier = 0.70 -- 30% schneller
        }
    },
    
    -- Upgrade-Anforderungen pro Level
    upgradeRequirements = {
        [2] = {  -- Upgrade auf Level 2
            items = {
                {item = "stahl", amount = 50},
                {item = "schrauben", amount = 30},
                {item = "werkzeugkasten", amount = 2}
            },
            time = 60,      -- Sekunden für Upgrade
            cost = 5000     -- Geldkosten (optional, 0 = keine Kosten)
        },
        [3] = {  -- Upgrade auf Level 3
            items = {
                {item = "stahl", amount = 100},
                {item = "schrauben", amount = 60},
                {item = "profi_werkzeugkasten", amount = 3},
                {item = "elektronik", amount = 20}
            },
            time = 120,     -- Sekunden für Upgrade
            cost = 15000    -- Geldkosten
        }
    },
    
    -- Upgrade-Animation
    upgradeAnimation = {
        dict = "mini@repair",
        anim = "fixing_a_ped",
        flag = 1
    },
    
    -- Reparatur-Animation
    repairAnimation = {
        dict = "mini@repair",
        anim = "fixing_a_ped",
        flag = 1
    }
}

-- Werkbank-Management
Config.WorkbenchManagement = {
    useOxTarget = true,                     -- ox_target für Werkbank-Interaktion verwenden
    interactionDistance = 2.0,              -- Interaktionsdistanz
    targetIcon = "fas fa-tools",            -- Icon für ox_target
    targetLabel = "Werkbank verwalten",     -- Label für ox_target
    
    showStatusInMenu = true,                -- Status im Menü anzeigen
    showUpgradeOption = true,               -- Upgrade-Option im Menü anzeigen
    showRepairOption = true                 -- Reparatur-Option im Menü anzeigen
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

-- Platzierbare Props mit MapBuilder (Item-basiert)
Config.PlaceableProps = {
    -- Werkbänke (WICHTIG: stationType muss mit Config.CraftingStations übereinstimmen)
    ["werkbank_waffen"] = {
        label = "Tragbare Waffenwerkbank",
        model = "gr_prop_gr_bench_01a",           -- Das Prop-Model das platziert werden soll
        description = "Eine mobile Werkbank für Waffenherstellung",
        stationType = "waffentisch"               -- Verknüpft mit CraftingStations["waffentisch"]
    },
    
    ["werkbank_chemie"] = {
        label = "Tragbares Chemielabor",
        model = "bkr_prop_meth_table01a",
        description = "Ein mobiles Labor für chemische Arbeiten",
        stationType = "chemietisch"               -- Verknüpft mit CraftingStations["chemietisch"]
    }
}