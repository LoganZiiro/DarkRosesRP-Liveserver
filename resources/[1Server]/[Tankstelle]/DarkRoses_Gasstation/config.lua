Config = {}

-- Debug-Modus (zeigt Fahrzeug-Erkennungen in der F8 Konsole)
-- Setze auf true wenn du Fahrzeug-Namen herausfinden oder Probleme debuggen willst
Config.DebugMode = false

-- Fuel System aktivieren/deaktivieren
-- Setze auf false wenn du ein anderes Fuel-System verwendest
Config.EnableFuelSystem = true

-- Preise pro Liter
Config.PricePerLiter = 1.5 -- Basis Preis pro Liter Benzin

-- Karten-Aufschlag (10% mehr)
Config.CardSurcharge = 1.10 -- 10% Aufschlag bei Kartenzahlung

-- Standard Tankfüllung (wenn kein fahrzeugspezifischer Wert definiert ist)
Config.MaxFuel = 100

-- Standard Verbrauchs-Multiplier (wenn kein fahrzeugspezifischer Wert definiert ist)
Config.DefaultConsumptionMultiplier = 1.0

-- Tankgeschwindigkeit (wie schnell das Fahrzeug tankt)
Config.RefuelSpeed = 1.0 -- Pro Sekunde

-- Kraftstoff-Arten System
Config.EnableFuelTypes = true -- Aktiviert verschiedene Kraftstoffarten

Config.FuelTypes = {
    ['petrol'] = {
        name = 'Benzin',
        icon = 'gas-pump',
        color = '#00ff00' -- Grün
    },
    ['diesel'] = {
        name = 'Diesel',
        icon = 'oil-can',
        color = '#ffaa00' -- Orange
    },
    ['electric'] = {
        name = 'Strom',
        icon = 'bolt',
        color = '#00ccff' -- Hellblau
    },
    ['kerosene'] = {
        name = 'Kerosin',
        icon = 'plane',
        color = '#0088ff' -- Blau
    }
}

-- Falschbetankung Einstellungen
Config.WrongFuel = {
    MinDriveTime = 5,      -- Minimum Sekunden bis Fahrzeug kaputt geht
    MaxDriveTime = 20,     -- Maximum Sekunden bis Fahrzeug kaputt geht
    ShowWarnings = false,   -- Warnungen anzeigen
    WarningInterval = 3,   -- Alle X Sekunden Warnung
    DamageEngine = true    -- Motor beschädigen bei Falschbetankung
}

Config.FuelConsumption = {
    FuelPer100Km = 50.0,          -- Standardverbrauch in Litern pro 100 km
    IdleLitersPerHour = 1.0,     -- Verbrauch in Litern pro Stunde im Stand bei laufendem Motor
    MinSpeedForMileage = 5.0,    -- Mindestgeschwindigkeit in km/h, ab der Strecke zum Verbrauch gezählt wird
    MileageSyncDistance = 0.5    -- Strecke in km, nach der der Kilometerstand an den Server gemeldet wird
}

-- Kilometerstand-Einstellungen (analog zum alten Kilometerscript)
Config.Mileage = {
    SaveInterval = 10000, -- Mindestabstand zwischen Speichervorgängen in Millisekunden
    ExcludedClasses = {
        [13] = true, -- Bicycles
        [14] = true, -- Boats
        [15] = true, -- Helicopters
        [16] = true, -- Planes
        [17] = true, -- Service
        [21] = true  -- Trains
    }
}

-- Tankstellen Props (welche Props erkannt werden sollen)
Config.GasStationProps = {
    `prop_gas_pump_1a`,
    `prop_gas_pump_1b`,
    `prop_gas_pump_1c`,
    `prop_gas_pump_1d`,
    `prop_vintage_pump`,
    `prop_gas_pump_old2`,
    `prop_gas_pump_old3`
}

-- Radius in dem nach Tankstellen-Props gesucht wird
Config.PropCheckRadius = 35.0

-- ========================================
-- FAHRZEUG-SPEZIFISCHE EINSTELLUNGEN
-- ========================================
-- Die fahrzeugspezifischen Einstellungen (Tank-Kapazität, Verbrauch)
-- befinden sich jetzt in der separaten Datei: vehicle_config.lua
-- 
-- Dort kannst du für jedes Fahrzeug individuelle Werte eintragen!
-- ========================================

-- Tankstellen Standorte (für Blips auf der Map)
Config.GasStations = {
    {coords = vector3(49.4187, 2778.793, 58.043), blip = true},
    {coords = vector3(263.894, 2606.463, 44.983), blip = true},
    {coords = vector3(1039.958, 2671.134, 39.550), blip = true},
    {coords = vector3(1207.260, 2660.175, 37.899), blip = true},
    {coords = vector3(2539.685, 2594.192, 37.944), blip = true},
    {coords = vector3(2679.858, 3263.946, 55.240), blip = true},
    {coords = vector3(2005.055, 3773.887, 32.403), blip = true},
    {coords = vector3(1687.156, 4929.392, 42.078), blip = true},
    {coords = vector3(1701.314, 6416.028, 32.763), blip = true},
    {coords = vector3(179.857, 6602.839, 31.868), blip = true},
    {coords = vector3(-94.4619, 6419.594, 31.489), blip = true},
    {coords = vector3(-2554.996, 2334.40, 33.078), blip = true},
    {coords = vector3(-1800.375, 803.661, 138.651), blip = true},
    {coords = vector3(-1437.622, -276.747, 46.207), blip = true},
    {coords = vector3(-2096.243, -320.286, 13.168), blip = true},
    {coords = vector3(-724.619, -935.1631, 19.213), blip = true},
    {coords = vector3(-526.019, -1211.003, 18.184), blip = true},
    {coords = vector3(-70.2148, -1761.792, 29.534), blip = true},
    {coords = vector3(265.648, -1261.309, 29.292), blip = true},
    {coords = vector3(819.653, -1028.846, 26.403), blip = true},
    {coords = vector3(1208.951, -1402.567, 35.224), blip = true},
    {coords = vector3(1181.381, -330.847, 69.316), blip = true},
    {coords = vector3(620.843, 269.100, 103.089), blip = true},
    {coords = vector3(2581.321, 362.039, 108.468), blip = true},
    {coords = vector3(176.631, -1562.025, 29.263), blip = true},
    {coords = vector3(176.631, -1562.025, 29.263), blip = true},
    {coords = vector3(-319.292, -1471.715, 30.549), blip = true},
    {coords = vector3(1782.330, 3328.293, 41.253), blip = true}
}

