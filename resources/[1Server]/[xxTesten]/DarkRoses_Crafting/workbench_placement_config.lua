-- ====================================================
-- ===== Workbench-Platzierungssystem Konfiguration =====
-- ====================================================

-- WICHTIG: Falls Config noch nicht existiert, initialisieren
if not Config then
    Config = {}
end


-- Platzierbare Workbench-Typen
Config.PlaceableWorkbenches = {
    ["portable_weapon_bench"] = {
        label = "Tragbare Waffenwerkbank",
        itemName = "werkbank_waffen",           -- Item-Name im Inventar
        model = `prop_toolchest_03`,            -- 3D-Model Hash
        craftingStation = "waffentisch",        -- Verknüpfung zu Config.CraftingStations
        minDistance = 3.0,                      -- Mindestabstand zu anderen Objekten
        placementTime = 3000,                   -- Zeit zum Platzieren (ms)
        pickupTime = 5000,                      -- Zeit zum Einpacken (ms)
        requiresLevelGround = true,             -- Erfordert ebenen Boden
        maxSlopeAngle = 15.0,                   -- Maximale Neigung in Grad
        canPlaceIndoors = true,                 -- Kann drinnen platziert werden
        canPlaceOutdoors = true,                -- Kann draußen platziert werden
        restrictedZones = {                     -- Bereiche wo nicht platziert werden kann
            -- Beispiel: { coords = vector3(0, 0, 0), radius = 50.0, reason = "Sicherheitszone" }
        }
    },
    
    ["portable_chem_lab"] = {
        label = "Tragbares Chemielabor",
        itemName = "werkbank_chemie",
        model = `bkr_prop_meth_table01a`,
        craftingStation = "chemietisch",
        minDistance = 4.0,
        placementTime = 5000,                   -- Längere Aufbauzeit für komplexere Workbench
        pickupTime = 7000,
        requiresLevelGround = true,
        maxSlopeAngle = 10.0,                   -- Chemielabor braucht stabileren Untergrund
        canPlaceIndoors = true,
        canPlaceOutdoors = false,               -- Nur drinnen erlaubt
        restrictedZones = {
            -- Polizeistationen, Krankenhäuser etc.
            { coords = vector3(441.0, -982.0, 30.0), radius = 100.0, reason = "Polizeistation" },
            { coords = vector3(-449.0, -340.0, 34.0), radius = 100.0, reason = "Krankenhaus" }
        }
    },
    
    ["portable_electronics_bench"] = {
        label = "Tragbare Elektronik-Werkbank",
        itemName = "werkbank_elektronik",
        model = `prop_tool_bench02`,
        craftingStation = "elektroniktisch",
        minDistance = 2.5,
        placementTime = 4000,
        pickupTime = 4000,
        requiresLevelGround = false,            -- Flexibler bei der Platzierung
        maxSlopeAngle = 25.0,
        canPlaceIndoors = true,
        canPlaceOutdoors = true,
        restrictedZones = {}
    }
}

-- Erweiterte Haltbarkeits-Konfiguration für platzierbare Workbenches
Config.WorkbenchDurability.placeableWorkbenches = {
    enabled = true,                             -- Haltbarkeitssystem für platzierbare Workbenches aktivieren
    saveToItem = true,                          -- Haltbarkeitsdaten auf dem Item speichern
    showInItemDescription = true,               -- Haltbarkeit in Item-Beschreibung anzeigen
    visualWearIndicators = {                    -- Visuelle Verschleiß-Indikatoren
        enabled = true,
        stages = {
            [15] = { alpha = 200, particle = "core/exp_grd_flare" },    -- Leichte Abnutzung
            [18] = { alpha = 150, particle = "core/exp_grd_bzgas_smoke" }, -- Starke Abnutzung
            [20] = { alpha = 100, particle = "core/exp_grd_petrol_fire" }  -- Kurz vor Kaputtgehen
        }
    },
    differentDurabilityPerType = {              -- Unterschiedliche Haltbarkeit je Workbench-Typ
        ["portable_weapon_bench"] = {
            maxFreeCrafts = 20,
            breakChancePerUse = 1
        },
        ["portable_chem_lab"] = {
            maxFreeCrafts = 15,                 -- Chemielabor nutzt sich schneller ab
            breakChancePerUse = 2
        },
        ["portable_electronics_bench"] = {
            maxFreeCrafts = 25,                 -- Elektronik-Werkbank hält länger
            breakChancePerUse = 0.5
        }
    }
}

-- Platzierungs-Beschränkungen
Config.PlacementRestrictions = {
    enabled = true,
    maxWorkbenchesPerPlayer = 5,                -- Maximale Anzahl pro Spieler gleichzeitig
    maxWorkbenchesPerArea = {                   -- Maximale Anzahl in bestimmten Bereichen
        radius = 100.0,                         -- Radius in dem gezählt wird
        maxCount = 5                            -- Maximale Anzahl in diesem Radius
    },
    restrictedInteriors = {                     -- Interiors wo nicht platziert werden kann
        -- "v_int_2",  -- Beispiel Interior
    },
    jobRestrictions = {                         -- Job-spezifische Beschränkungen
        ["portable_chem_lab"] = {
            allowedJobs = {"gang", "mafia"},    -- Nur bestimmte Jobs können platzieren
            requireJobGrade = 2                 -- Mindest-Job-Rang
        }
    },
    timeRestrictions = {                        -- Zeitbasierte Beschränkungen
        enabled = false,                        -- Zeitbeschränkungen aktivieren
        allowedHours = {                        -- Erlaubte Stunden (0-23)
            start = 20,                         -- 20:00
            ende = 6                            -- 06:00
        }
    }
}

-- Reparatur-Konfiguration erweitert
Config.RepairSystem.placeableWorkbenches = {
    allowPlayerRepair = true,                   -- Spieler können selbst reparieren
    repairSkillCheck = {
        enabled = true,
        difficulty = "medium",                  -- easy, medium, hard
        maxAttempts = 3
    },
    mobileRepairService = {                     -- Mobiler Reparaturservice
        enabled = false,
        jobName = "mechanic",                   -- Job der reparieren kann
        callCost = 500,                         -- Kosten für den Ruf
        responseTime = 300,                     -- Antwortzeit in Sekunden
        repairCost = 1000                       -- Reparaturkosten
    },
    autoRepairItems = {                         -- Items die automatische Reparatur ermöglichen
        ["reparatur_kit_basic"] = {
            repairAmount = 5,                   -- Reduziert Verschleiß um 5 Nutzungen
            usageTime = 30,                     -- 30 Sekunden Reparaturzeit
            successRate = 80                    -- 80% Erfolgsrate
        },
        ["reparatur_kit_advanced"] = {
            repairAmount = 15,
            usageTime = 60,
            successRate = 95
        },
        ["reparatur_kit_professional"] = {
            repairAmount = -1,                  -- Vollständige Reparatur
            usageTime = 120,
            successRate = 100
        }
    }
}

-- Upgrade-System für Workbenches
Config.WorkbenchUpgrades = {
    enabled = true,
    upgrades = {
        ["efficiency_mod"] = {
            name = "Effizienz-Modifikation",
            description = "Reduziert Crafting-Zeit um 25%",
            item = "effizienz_upgrade",
            effect = { craftingTimeMultiplier = 0.75 },
            durabilityImpact = 1.5,             -- Erhöht Verschleiß
            compatible = {"portable_weapon_bench", "portable_electronics_bench"}
        },
        ["durability_mod"] = {
            name = "Haltbarkeits-Modifikation", 
            description = "Erhöht Haltbarkeit um 50%",
            item = "haltbarkeit_upgrade",
            effect = { durabilityMultiplier = 1.5 },
            durabilityImpact = 0.5,             -- Reduziert Verschleiß
            compatible = {"portable_weapon_bench", "portable_chem_lab", "portable_electronics_bench"}
        },
        ["precision_mod"] = {
            name = "Präzisions-Modifikation",
            description = "Erhöht Erfolgsrate um 10%",
            item = "praezision_upgrade", 
            effect = { successRateBonus = 0.1 },
            durabilityImpact = 1.0,
            compatible = {"portable_chem_lab", "portable_electronics_bench"}
        }
    },
    maxUpgradesPerWorkbench = 2,                -- Maximale Anzahl Upgrades pro Workbench
    upgradeTime = 45,                           -- Zeit zum Installieren eines Upgrades (Sekunden)
    requiresSpecialTool = true,                 -- Benötigt spezielles Werkzeug
    specialToolItem = "upgrade_werkzeug"        -- Item-Name des speziellen Werkzeugs
}

-- Workbench-Sicherheit
Config.WorkbenchSecurity = {
    enabled = true,
    lockingSystem = {
        enabled = true,
        lockItem = "werkbank_schloss",          -- Item zum Abschließen
        unlockMethods = {
            key = true,                         -- Mit Schlüssel öffnen
            lockpick = true,                    -- Aufbrechen möglich
            hack = false                        -- Hacken nicht möglich
        },
        lockpickDifficulty = "hard",
        lockpickTime = 60,                      -- Sekunden
        alarmChance = 25                        -- % Chance auf Alarm beim Aufbrechen
    },
    ownershipSystem = {
        enabled = true,
        allowSharing = true,                    -- Besitzer kann Zugriff teilen
        maxSharedUsers = 3,                     -- Maximale Anzahl geteilter Nutzer
        sharedUserPermissions = {
            canUse = true,                      -- Können Workbench verwenden
            canPickup = false,                  -- Können nicht einpacken
            canUpgrade = false,                 -- Können nicht upgraden
            canRepair = true                    -- Können reparieren
        }
    }
}

-- Statistiken und Logging
Config.WorkbenchStatistics = {
    enabled = true,
    trackUsage = true,                          -- Nutzungsstatistiken verfolgen
    trackCrafting = true,                       -- Crafting-Aktivitäten protokollieren  
    trackMovement = true,                       -- Platzierung/Einpackung protokollieren
    trackRepairs = true,                        -- Reparaturen protokollieren
    saveInterval = 300,                         -- Speicher-Intervall in Sekunden
    maxHistoryDays = 30,                        -- Wie lange Historie gespeichert wird
    generateReports = {
        enabled = true,
        adminCommand = "workbenchreport",       -- Admin-Befehl für Berichte
        includeCrafted = true,                  -- Gecraftete Items in Bericht
        includeLocations = true,                -- Standorte in Bericht
        includeUsers = true                     -- Nutzer in Bericht
    }
}

-- Sounds und Effekte für platzierbare Workbenches
Config.WorkbenchEffects = {
    placement = {
        sound = {
            enabled = true,
            name = "PICK_UP",
            set = "HUD_FRONTEND_DEFAULT_SOUNDSET"
        },
        particle = {
            enabled = true,
            asset = "core",
            effect = "exp_grd_flare",
            duration = 2000
        }
    },
    pickup = {
        sound = {
            enabled = true,
            name = "PICK_UP_WEAPON",
            set = "HUD_FRONTEND_DEFAULT_SOUNDSET"
        }
    },
    crafting = {
        ambientSound = {
            enabled = true,
            name = "DRILL",
            set = "DLC_HEIST_FLEECA_SOUNDSET",
            volume = 0.3
        }
    },
    upgrade = {
        sound = {
            enabled = true,
            name = "CHECKPOINT_PERFECT", 
            set = "HUD_MINI_GAME_SOUNDSET"
        },
        particle = {
            enabled = true,
            asset = "core",
            effect = "exp_grd_bzgas_smoke",
            duration = 3000
        }
    }
}

-- Integration mit anderen Systemen
Config.SystemIntegration = {
    -- QS-Housing Integration
    qsHousing = {
        enabled = true,                        -- QS-Housing Integration aktivieren
        allowInHouses = false,                   -- In Häusern erlaubt
        requireHouseOwnership = true,           -- Muss Hausbesitzer sein
        maxPerHouse = 2                         -- Maximum pro Haus
    },
    
    -- Gangs/Mafia Integration  
    gangs = {
        enabled = false,                        -- Gang-Integration aktivieren
        gangWorkbenches = {                     -- Gang-spezifische Workbenches
            ["ballas"] = {"portable_weapon_bench"},
            ["vagos"] = {"portable_chem_lab"}
        },
        sharedWithGang = true,                  -- Mit Gang-Mitgliedern teilen
        gangTerritory = {                       -- Nur im Gang-Territorium
            enforceTerritory = false,
            territoryRadius = 500.0
        }
    },
    
    -- Police Integration
    police = {
        enabled = true,                         -- Polizei-Integration aktivieren
        detectableWorkbenches = {               -- Workbenches die erkannt werden können
            "portable_chem_lab"
        },
        detectionRadius = 50.0,                 -- Erkennungsradius für Polizei
        alertOnDetection = true,                -- Alarm bei Erkennung
        seizePossible = true,                   -- Beschlagnahme möglich
        evidenceItem = "beweis_workbench"       -- Beweisstück-Item
    }
}