Config = {}

-- Rental Shops Konfiguration
Config.Shops = {
    {
        name = "Fahrradvermietung",
        coords = vector3(-1034.8732, -2732.7148, 20.1693),
        heading = 164.1454,
        npc = {
            model = "s_m_y_cop_01",  -- NPC Modell
            coords = vector4(-1034.8732, -2732.7148, 20.1693, 162.1516), -- NPC Position (x, y, z, heading)
        },
        spawnPoint = {
            coords = vector4(-1033.6326, -2730.1741, 19.4642, 238.0104),  -- Fahrzeug-Spawnpunkt (x, y, z, heading)
        },
        blip = {
            sprite = 326, 
            color = 3, 
            scale = 0.7
        },
        requireLicense = false,  -- Führerschein erforderlich
        licenseType = nil,  -- ESX License Type
        maxRentalDays = 7,      -- Maximale Mietdauer in Tagen
        vehicles = {
            {model = "scorcher", name = "Scorcher", price = 18, deposit = 100, dailyPrice = 5},
            {model = "bmx", name = "BMX", price = 20, deposit = 125, dailyPrice = 6},
        }
    },
    {
        name = "Airport Car Rental",
        coords = vector3(-1035.0, -2731.4, 20.2),
        heading = 60.0,
        npc = {
            model = "s_m_y_cop_01",
            coords = vector4(-1035.0, -2731.4, 20.2, 60.0),
        },
        spawnPoint = {
            coords = vector4(-1040.0, -2735.0, 20.2, 60.0),
        },
        blip = {
            sprite = 326, 
            color = 5, 
            scale = 0.7
        },
        requireLicense = true, -- Kein Führerschein erforderlich
        licenseType = "drive",
        maxRentalDays = 3,      -- Nur bis zu 3 Tage
        vehicles = {
            {model = "asea", name = "Asea", price = 250, deposit = 500, dailyPrice = 50},
            {model = "oracle", name = "Oracle", price = 600, deposit = 1200, dailyPrice = 120},
            {model = "felon", name = "Felon", price = 900, deposit = 1800, dailyPrice = 180},
            {model = "exemplar", name = "Exemplar", price = 1000, deposit = 2000, dailyPrice = 200},
        }
    },
    {
        name = "Beach Car Rental",
        coords = vector3(-1266.6, -3014.1, -48.5),
        heading = 90.0,
        npc = {
            model = "s_m_y_cop_01",
            coords = vector4(-1266.6, -3014.1, -48.5, 90.0),
        },
        spawnPoint = {
            coords = vector4(-1270.0, -3010.0, -48.5, 90.0),
        },
        blip = {
            sprite = 326, 
            color = 1, 
            scale = 0.7
        },
        requireLicense = true,  -- Führerschein erforderlich
        licenseType = "drive",
        maxRentalDays = 1,      -- Nur Tagesmiete
        vehicles = {
            {model = "faggio2", name = "Faggio", price = 100, deposit = 200, dailyPrice = 20},
            {model = "bfinjection", name = "BF Injection", price = 400, deposit = 800, dailyPrice = 80},
            {model = "sandking", name = "Sandking", price = 700, deposit = 1400, dailyPrice = 140},
            {model = "blazer", name = "Blazer", price = 350, deposit = 700, dailyPrice = 70},
        }
    }
}

-- Standard Mietzeit in Millisekunden (1 Stunde) - wird überschrieben durch Tage-Auswahl
Config.RentalTime = 3600000

-- Maximaler Schaden in Prozent
Config.MaxDamagePercent = 90

-- Warnung vor Ablauf der Mietzeit (in Millisekunden)
Config.WarningTime = 3600000 -- 1 Stunde Warnung

-- Suchradius für Fahrzeug-Rückgabe (in Metern)
Config.ReturnRadius = 50.0

-- Währungsformat
Config.CurrencySymbol = "$"

-- Kennzeichen Prefix für Mietfahrzeuge (OHNE Leerzeichen!)
Config.PlatePrefix = "MV"

-- Debug Modus (zeigt zusätzliche Informationen)
Config.Debug = true