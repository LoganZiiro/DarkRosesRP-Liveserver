--[[
    ╔═══════════════════════════════════════════════════════════════╗
    ║           DARKROSES SIRENEN SYSTEM - KONFIGURATION            ║
    ╠═══════════════════════════════════════════════════════════════╣
    ║  Hier kannst du Sirenen und Fahrzeug-Zuweisungen anpassen.    ║
    ╚═══════════════════════════════════════════════════════════════╝
]]

Config = {}

--[[
    ═══════════════════════════════════════════════════════════════
    ALLGEMEINE EINSTELLUNGEN
    ═══════════════════════════════════════════════════════════════
]]

Config.Settings = {
    -- Cooldown zwischen Tastendrücken (in ms)
    Cooldown = 250,
    
    -- Soll das UI automatisch erscheinen wenn man in ein Einsatzfahrzeug einsteigt?
    AutoShowUI = true,
    
    -- Sollen die Lichter beim Aussteigen anbleiben?
    KeepLightsOnExit = true,
    
    -- Kann der Beifahrer auch die Sirene steuern?
    AllowPassenger = true,
    
    -- Welche Sitze dürfen die Sirene steuern? (nur relevant wenn AllowPassenger = true)
    -- -1 = Fahrer, 0 = Beifahrer vorne, 1 = Hinten links, 2 = Hinten rechts
    AllowedSeats = { -1, 0 },  -- Standard: Fahrer und Beifahrer vorne
    
    -- Debug-Modus (zeigt Nachrichten in F8 Konsole)
    Debug = false,
}

--[[
    ═══════════════════════════════════════════════════════════════
    VERFÜGBARE SIRENEN-TÖNE
    ═══════════════════════════════════════════════════════════════
    
    Liste aller verfügbaren Sirenen-Sounds in GTA V.
    Du kannst diese in den SIREN_ASSIGNMENTS unten verwenden.
    
    ID  | Name          | Sound-String                              | Beschreibung
    ----+---------------+-------------------------------------------+------------------
    1   | Airhorn       | SIRENS_AIRHORN                           | Polizei Drucklufthorn
    2   | Wail          | VEHICLES_HORNS_SIREN_1                   | Standard Wail
    3   | Yelp          | VEHICLES_HORNS_SIREN_2                   | Standard Yelp
    4   | Priority      | VEHICLES_HORNS_POLICE_WARNING            | Priority/Phaser
    5   | Wail Alt 1    | RESIDENT_VEHICLES_SIREN_WAIL_01          | Alternative Wail 1
    6   | Wail Alt 2    | RESIDENT_VEHICLES_SIREN_WAIL_02          | Alternative Wail 2
    7   | Wail Alt 3    | RESIDENT_VEHICLES_SIREN_WAIL_03          | Alternative Wail 3
    8   | Quick 1       | RESIDENT_VEHICLES_SIREN_QUICK_01         | Schnelle Sirene 1
    9   | Quick 2       | RESIDENT_VEHICLES_SIREN_QUICK_02         | Schnelle Sirene 2
    10  | Quick 3       | RESIDENT_VEHICLES_SIREN_QUICK_03         | Schnelle Sirene 3
    11  | Powercall     | VEHICLES_HORNS_AMBULANCE_WARNING         | Krankenwagen Warning
    12  | Fire Horn     | VEHICLES_HORNS_FIRETRUCK_WARNING         | Feuerwehr Horn
    13  | Fire Wail     | RESIDENT_VEHICLES_SIREN_FIRETRUCK_WAIL_01| Feuerwehr Wail
    14  | Fire Quick    | RESIDENT_VEHICLES_SIREN_FIRETRUCK_QUICK_01| Feuerwehr Quick
]]

Config.Sirens = {
    --[[ ID ]]  --[[ Name (wird im UI angezeigt) ]]     --[[ GTA Sound-String ]]
    [1]  = { Name = "Airhorn",      String = "SIRENS_AIRHORN" },
    [2]  = { Name = "Wail",         String = "VEHICLES_HORNS_SIREN_1" },
    [3]  = { Name = "Yelp",         String = "VEHICLES_HORNS_SIREN_2" },
    [4]  = { Name = "Priority",     String = "VEHICLES_HORNS_POLICE_WARNING" },
    [5]  = { Name = "Wail Alt",     String = "RESIDENT_VEHICLES_SIREN_WAIL_01" },
    [6]  = { Name = "Wail Alt 2",   String = "RESIDENT_VEHICLES_SIREN_WAIL_02" },
    [7]  = { Name = "Wail Alt 3",   String = "RESIDENT_VEHICLES_SIREN_WAIL_03" },
    [8]  = { Name = "Quick 1",      String = "RESIDENT_VEHICLES_SIREN_QUICK_01" },
    [9]  = { Name = "Quick 2",      String = "RESIDENT_VEHICLES_SIREN_QUICK_02" },
    [10] = { Name = "Quick 3",      String = "RESIDENT_VEHICLES_SIREN_QUICK_03" },
    [11] = { Name = "Powercall",    String = "VEHICLES_HORNS_AMBULANCE_WARNING" },
    [12] = { Name = "Fire Horn",    String = "VEHICLES_HORNS_FIRETRUCK_WARNING" },
    [13] = { Name = "Fire Wail",    String = "RESIDENT_VEHICLES_SIREN_FIRETRUCK_WAIL_01" },
    [14] = { Name = "Fire Quick",   String = "RESIDENT_VEHICLES_SIREN_FIRETRUCK_QUICK_01" },
}

--[[
    ═══════════════════════════════════════════════════════════════
    SIRENEN-ZUWEISUNGEN PRO FAHRZEUG
    ═══════════════════════════════════════════════════════════════
    
    Hier legst du fest, welche Sirenen-Töne für welches Fahrzeug 
    verfügbar sein sollen.
    
    Format:
        ['FAHRZEUG_NAME'] = { 
            horn = SIRENEN_ID,           -- Welche Sirene als Horn (R-Taste)
            tones = { ID1, ID2, ID3 }    -- Welche Sirenen zum Durchschalten (Q-Taste)
        },
    
    Der Fahrzeug-Name ist der GTA Model-Name (z.B. 'police', 'police2', 'ambulance')
    
    'DEFAULT' wird verwendet wenn das Fahrzeug nicht in der Liste ist.
]]

Config.SirenAssignments = {
    -- Standard für alle Fahrzeuge die nicht explizit definiert sind
    ['DEFAULT'] = { 
        horn = 1,               -- Airhorn
        tones = { 2, 3, 4 }     -- Wail, Yelp, Priority
    },
    -- Ab hier die richtigen Fahrzeuge
    ['firetruk'] = { 
        horn = 12,              -- Fire Horn
        tones = { 13, 14, 11 }  -- Fire Wail, Fire Quick, Powercall
    },
    ['ambulance'] = { 
        horn = 11,              -- Fire Horn
        tones = { 13, 14, 11 }  -- Fire Wail, Fire Quick, Powercall
    },
}

--[[
    ═══════════════════════════════════════════════════════════════
    TASTEN-BELEGUNG
    ═══════════════════════════════════════════════════════════════
    
    Standard-Tasten (können von Spielern in FiveM Einstellungen geändert werden)
]]

Config.Keys = {
    ToggleLights = "E",      -- Blaulicht an/aus
    ToggleSiren = "LMENU",   -- Sirenen-Ton an/aus (LMENU = Linke ALT Taste)
    ChangeMode = "Q",        -- Sirenen-Modus wechseln
    Horn = "R",              -- Horn
}

--[[
    ═══════════════════════════════════════════════════════════════
    STANDARD-POSITIONEN FÜR DAS MENÜ
    ═══════════════════════════════════════════════════════════════
    
    Hier kannst du die Standard-Positionen für das Sirenen-Menü festlegen.
    Spieler können ihre eigene Position mit /sirenmove speichern.
    
    Position-Werte:
        x = Horizontale Position (0 = links, 50 = mitte, 100 = rechts)
        y = Vertikale Position (0 = oben, 50 = mitte, 100 = unten)
]]

Config.DefaultPositions = {
    -- Position für das HORIZONTALE Layout (Standard: unten-mitte)
    horizontal = {
        x = 10.72916726271311,     -- 50 = horizontal zentriert
        y = 73.61111111111112,     -- 80 = 80% von oben (also unten)
    },
    
    -- Position für das VERTIKALE Layout (Standard: rechts-mitte)
    vertical = {
        x = 95,     -- 95 = rechts (nahe am rechten Rand)
        y = 50,     -- 50 = vertikal zentriert
    },
}

--[[
    ═══════════════════════════════════════════════════════════════
    STANDARD-SKALIERUNG FÜR DAS MENÜ
    ═══════════════════════════════════════════════════════════════
    
    Hier kannst du die Standard-Größe für das Sirenen-Menü festlegen.
    Spieler können ihre eigene Größe mit /sirenmove anpassen.
    
    Skalierungs-Werte:
        0.5 = 50% (sehr klein)
        0.75 = 75% (klein)
        1.0 = 100% (normal)
        1.25 = 125% (groß)
        1.5 = 150% (sehr groß)
        
    Minimum: 0.5 | Maximum: 2.0
]]

Config.DefaultScale = {
    horizontal = 0.7,   -- Standard-Skalierung für horizontales Layout
    vertical = 1.0,     -- Standard-Skalierung für vertikales Layout
}

--[[
    TASTEN-REFERENZ:
    ═══════════════════════════════════════════════════════════════
    LMENU = Linke ALT Taste
    RMENU = Rechte ALT Taste
    LCONTROL = Linke STRG Taste
    LSHIFT = Linke Shift Taste
    TAB = Tab Taste
    
    Alle Tasten: https://docs.fivem.net/docs/game-references/input-mapper-parameter-ids/keyboard/
]]

