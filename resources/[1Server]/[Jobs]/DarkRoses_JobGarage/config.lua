Config = {}

-- Allgemeine Einstellungen
Config.ParkingTimeout = 7200 -- 2 Stunden in Sekunden (7200)
Config.DefaultRadius = 50.0 -- Standard-Radius für Fahrzeug-Anzeige
Config.CheckInterval = 120000 -- Prüfung alle 60 Sekunden

-- Admin-Berechtigungen
Config.AdminGroups = {
    'admin',
    'superadmin'
}

-- Admin-Commands
Config.AdminCommand = 'garageadmin' -- Command zum Öffnen des Admin-Menüs

-- NPC-Einstellungen (Standardwerte für alle Garagen)
Config.DefaultNPC = {
    enabled = true, -- NPC standardmäßig deaktiviert
    model = 'mp_m_waremech_01', -- NPC-Modell (z.B. 's_m_y_cop_01', 's_m_m_doctor_01', 's_m_y_construct_01')
    coords = vector3(0.0, 0.0, 0.0), -- Relativ zu Garage-Position (Offset)
    extraCoords = nil, -- Zusätzliche Koordinate (absolute Position, optional) - Format: {coords = vector3(...), heading = ...}
    heading = 0.0, -- Blickrichtung des NPCs
    frozen = true, -- NPC einfrieren (kann sich nicht bewegen)
    invincible = true, -- NPC unverwundbar
    blockevents = true, -- NPC blockiert Events
    scenario = nil -- Optional: NPC-Szenario (z.B. 'WORLD_HUMAN_STAND_IMPATIENT', 'WORLD_HUMAN_CLIPBOARD')
}

-- Garagen-Konfigurationen (können über Admin-Menü erweitert werden)
Config.Garages = {
    --[[
    ['police'] = {
        label = 'Polizei Garage',
        coords = vector3(452.6, -1017.4, 28.4),
        heading = 90.0,
        radius = 50.0,
        parkingTimeout = 7200,
        allowedJobs = {'police'},
        allowedVehicles = {
            'police',
            'police2',
            'police3',
            'policeb'
        },
        spawnPoints = {
            {coords = vector3(454.6, -1017.4, 28.4), heading = 90.0},
            {coords = vector3(454.6, -1020.4, 28.4), heading = 90.0}
        },
        -- NPC-Konfiguration (optional, überschreibt DefaultNPC)
        npc = {
            enabled = true,
            model = 's_m_y_cop_01',
            coords = vector3(1.0, 0.0, 0.0), -- 1 Meter vor der Garage
            extraCoords = nil, -- Zusätzliche Koordinate (absolute Position, optional) - Format: {coords = vector3(...), heading = ...}
            heading = 90.0,
            frozen = true,
            invincible = true,
            blockevents = true,
            scenario = nil
        }
    },
    ['ambulance'] = {
        label = 'Krankenhaus Garage',
        coords = vector3(294.3, -574.3, 43.2),
        heading = 70.0,
        radius = 50.0,
        parkingTimeout = 7200,
        allowedJobs = {'ambulance'},
        allowedVehicles = {
            'ambulance',
            'firetruk'
        },
        spawnPoints = {
            {coords = vector3(297.0, -574.0, 43.2), heading = 70.0},
            {coords = vector3(297.0, -577.0, 43.2), heading = 70.0}
        },
        -- NPC-Konfiguration
        npc = {
            enabled = true,
            model = 's_m_m_doctor_01',
            coords = vector3(1.5, 0.5, 0.0),
            extraCoords = nil, -- Zusätzliche Koordinate (absolute Position, optional) - Format: {coords = vector3(...), heading = ...}
            heading = 70.0,
            frozen = true,
            invincible = true,
            blockevents = true,
            scenario = nil
        }
    },
    ['mechanic'] = {
        label = 'Mechaniker Garage',
        coords = vector3(-348.9, -133.7, 39.0),
        heading = 160.0,
        radius = 50.0,
        parkingTimeout = 7200,
        allowedJobs = {'mechanic'},
        allowedVehicles = {
            'flatbed',
            'towtruck',
            'towtruck2'
        },
        spawnPoints = {
            {coords = vector3(-346.0, -135.0, 39.0), heading = 160.0},
            {coords = vector3(-343.0, -136.5, 39.0), heading = 160.0}
        },
        -- NPC-Konfiguration
        npc = {
            enabled = true,
            model = 's_m_y_construct_01',
            coords = vector3(2.0, 0.0, 0.0),
            extraCoords = nil, -- Zusätzliche Koordinate (absolute Position, optional) - Format: {coords = vector3(...), heading = ...}
            heading = 160.0,
            frozen = true,
            invincible = true,
            blockevents = true,
            scenario = nil
        }
    }
    --]]
}

-- Spracheinstellung
-- Verfügbare Sprachen: 'de', 'en'
Config.Locale = 'de'

-- ============================================
-- PERSISTENZ-EINSTELLUNGEN
-- ============================================
-- Das System speichert automatisch:
-- ✅ Sprit-Stand (DarkRoses_Gasstation)
-- ✅ Fahrzeug-Schäden (VehicleDeformation)
-- ✅ Fahrzeug-Properties (ESX Standard)
-- 
-- SICHERHEIT:
-- ✅ Schlüssel-Prüfung (VehicleKeyChain)
--    Nur Spieler mit Fahrzeugschlüssel können
--    ein- und ausparken!
-- ============================================
