Config = {}

-- Rental Shops Konfiguration
Config.Shops = {
    {
        name = "Downtown Car Rental",
        coords = vector3(-1042.4, -2745.8, 21.4),
        heading = 240.0,
        blip = {
            sprite = 326, 
            color = 3, 
            scale = 0.8
        },
        requireLicense = true,  -- Führerschein erforderlich
        licenseType = "drive",  -- ESX License Type
        maxRentalDays = 7,      -- Maximale Mietdauer in Tagen
        vehicles = {
            {model = "sultan", name = "Sultan", price = 500, deposit = 1000, dailyPrice = 100},
            {model = "blista", name = "Blista", price = 300, deposit = 600, dailyPrice = 60},
            {model = "comet2", name = "Comet", price = 1200, deposit = 2500, dailyPrice = 250},
            {model = "kuruma", name = "Kuruma", price = 800, deposit = 1500, dailyPrice = 160},
        }
    },
    {
        name = "Airport Car Rental",
        coords = vector3(-1035.0, -2731.4, 20.2),
        heading = 60.0,
        blip = {
            sprite = 326, 
            color = 5, 
            scale = 0.8
        },
        requireLicense = false, -- Kein Führerschein erforderlich
        licenseType = nil,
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
        blip = {
            sprite = 326, 
            color = 1, 
            scale = 0.8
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

-- Interaktionsdistanz zu Shops
Config.InteractionDistance = 2.0
Config.DrawDistance = 5.0

-- Währungsformat
Config.CurrencySymbol = "$"

-- Kennzeichen Prefix für Mietfahrzeuge (OHNE Leerzeichen!)
Config.PlatePrefix = "MV"

-- Debug Modus (zeigt zusätzliche Informationen)
Config.Debug = true