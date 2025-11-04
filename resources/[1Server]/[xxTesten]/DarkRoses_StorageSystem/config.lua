Config = {}

-- Sprache (de = Deutsch, en = English)
Config.Locale = 'de'

-- Lager Standorte
Config.StorageLocations = {
    {
        name = "Sandy Shores Lager",
        blip = {
            enabled = true,
            sprite = 473,
            color = 5,
            scale = 0.8
        },
        coords = vector3(1733.93, 3710.09, 34.14),
        heading = 0.0,
        -- ox_target Optionen
        target = {
            size = vec3(3.0, 3.0, 3.0),  -- Nicht mehr benötigt (nur für BoxZones)
            rotation = 0.0,
            debugPoly = false,  -- Nicht mehr benötigt mit NPCs
            icon = "fas fa-box",
            label = "Lager verwalten"
        }
    },
    {
        name = "Paleto Bay Lager",
        blip = {
            enabled = true,
            sprite = 473,
            color = 5,
            scale = 0.8
        },
        coords = vector3(-137.82, 6356.09, 31.49),
        heading = 0.0,
        target = {
            size = vec3(3.0, 3.0, 3.0),  -- Nicht mehr benötigt (nur für BoxZones)
            rotation = 0.0,
            debugPoly = false,  -- Nicht mehr benötigt mit NPCs
            icon = "fas fa-box",
            label = "Lager verwalten"
        }
    },
    {
        name = "La Mesa Lager",
        blip = {
            enabled = true,
            sprite = 473,
            color = 5,
            scale = 0.8
        },
        coords = vector3(815.09, -2145.32, 29.62),
        heading = 0.0,
        target = {
            size = vec3(3.0, 3.0, 3.0),  -- Nicht mehr benötigt (nur für BoxZones)
            rotation = 0.0,
            debugPoly = false,  -- Nicht mehr benötigt mit NPCs
            icon = "fas fa-box",
            label = "Lager verwalten"
        }
    },
    {
        name = "Vespucci Beach Lager",
        blip = {
            enabled = true,
            sprite = 473,
            color = 5,
            scale = 0.8
        },
        coords = vector3(-1091.45, -1637.56, 4.64),
        heading = 0.0,
        target = {
            size = vec3(3.0, 3.0, 3.0),  -- Nicht mehr benötigt (nur für BoxZones)
            rotation = 0.0,
            debugPoly = false,  -- Nicht mehr benötigt mit NPCs
            icon = "fas fa-box",
            label = "Lager verwalten"
        }
    }
}

-- Lager Größen (Slots und Gewicht basierend auf TGIANN Inventory)
Config.StorageSizes = {
    {
        name = "Klein",
        slots = 25,
        weight = 50000, -- 50kg in Gramm
        pricePerWeek = 5000,
        label = "Kleines Lager (25 Slots, 50kg)"
    },
    {
        name = "Mittel",
        slots = 50,
        weight = 100000, -- 100kg in Gramm
        pricePerWeek = 8500,
        label = "Mittleres Lager (50 Slots, 100kg)"
    },
    {
        name = "Groß",
        slots = 100,
        weight = 200000, -- 200kg in Gramm
        pricePerWeek = 15000,
        label = "Großes Lager (100 Slots, 200kg)"
    },
    {
        name = "Extra Groß",
        slots = 150,
        weight = 350000, -- 350kg in Gramm
        pricePerWeek = 25000,
        label = "Extra Großes Lager (150 Slots, 350kg)"
    }
}

-- Maximale Anzahl an Wochen, die im Voraus bezahlt werden können
Config.MaxWeeksAdvance = 4

-- Kosten für die Anonymisierung
Config.AnonymizeCost = 10000

-- Cooldown für Anonymisierung in Stunden (2 Tage = 48 Stunden)
Config.AnonymizeCooldown = 48

-- Warnung bei ablaufender Miete (in Tagen)
Config.RentWarningDays = 2

-- Nach wie vielen Tagen nach Ablauf wird das Lager gelöscht
Config.DeleteAfterExpiredDays = 7

-- Jobs mit Zugriff auf alle Lager (ohne Passwort)
-- Diese Jobs können in alle nicht-anonymen Lager einsehen
Config.AuthorizedJobs = {
    'test',    -- Developer
    -- Weitere Jobs können hier hinzugefügt werden
}

-- Benachrichtigungen
Config.Notifications = {
    success = function(message)
        lib.notify({
            title = _U('system_title'),
            description = message,
            type = 'success',
            position = 'top'
        })
    end,
    error = function(message)
        lib.notify({
            title = _U('system_title'),
            description = message,
            type = 'error',
            position = 'top'
        })
    end,
    info = function(message)
        lib.notify({
            title = _U('system_title'),
            description = message,
            type = 'inform',
            position = 'top'
        })
    end
}

