ChargingConfig = {}

-- ========================================
-- LADESYSTEM EINSTELLUNGEN
-- ========================================

-- Debug-Modus für Ladesystem (nur bei Problemen aktivieren)
ChargingConfig.DebugMode = false

-- Ladesystem aktivieren/deaktivieren
ChargingConfig.EnableChargingSystem = true

-- ========================================
-- LADESÄULEN PROPS
-- ========================================
-- Hier kannst du alle Props hinzufügen, die als Ladesäulen erkannt werden sollen
ChargingConfig.ChargingStationProps = {
    -- Standard GTA V Props
    {
        prop = `ex_prop_adv_case_sm_03`,
        label = "Standard Ladesäule",
        chargeRate = 5.0,  -- Prozent pro Minute (wie schnell wird geladen)
        icon = "fa-solid fa-charging-station"
    },
    {
        prop = `rogal_pcharger_prop`,
        label = "Schnellladesäule",
        chargeRate = 10.0,  -- Prozent pro Minute
        icon = "fa-solid fa-bolt"
    },
    {
        prop = `prop_elecbox_01a`,
        label = "Öffentliche Ladesäule",
        chargeRate = 3.0,  -- Prozent pro Minute
        icon = "fa-solid fa-charging-station"
    },
    {
        prop = `prop_elecbox_02a`,
        label = "Schnell-Ladestation",
        chargeRate = 8.0,  -- Prozent pro Minute
        icon = "fa-solid fa-charging-station"
    },
    
    -- Füge hier weitere Props hinzu!
    -- Beispiel:
    -- {
    --     prop = `dein_prop_name`,
    --     label = "Name der Ladesäule",
    --     chargeRate = 7.5,  -- Prozent pro Minute
    --     icon = "fa-solid fa-charging-station"
    -- },
}

-- ========================================
-- LADESYSTEM EINSTELLUNGEN
-- ========================================

-- Maximale Distanz zwischen Fahrzeug und Ladesäule während des Ladens
ChargingConfig.MaxChargingDistance = 7.0

-- Preis pro Prozent Ladung (z.B. 0.50 = 50 Cent pro Prozent)
ChargingConfig.PricePerPercent = 0.50

-- Karten-Aufschlag für Kartenzahlung
ChargingConfig.CardSurcharge = 1.10 -- 10% Aufschlag

-- Ladegeschwindigkeit (wie schnell das Fahrzeug lädt, ähnlich wie beim Tanken)
ChargingConfig.ChargeSpeed = 1.0 -- Pro Sekunde Multiplier

-- Warnung bei niedrigem Batteriestand (Prozent)
ChargingConfig.LowBatteryWarning = 15

-- Minimaler Batteriestand bevor Fahrzeug ausgeht
ChargingConfig.MinBatteryLevel = 0

-- ========================================
-- ELEKTROFAHRZEUG EINSTELLUNGEN
-- ========================================
-- Hier kannst du definieren welche Fahrzeuge elektrisch sind
-- WICHTIG: Diese Fahrzeuge müssen auch in vehicle_config.lua eingetragen sein!
-- Die Batterie wird über das normale Fuel-System (VehicleFuel) gespeichert

ChargingConfig.ElectricVehicles = {
    'neon',
    'teslamodel3',
    'teslamodelx',
}

-- ========================================
-- BATTERIEVERBRAUCH EINSTELLUNGEN
-- ========================================
-- Hinweis: Wenn das Fuel-System aktiv ist (Config.EnableFuelSystem = true),
-- übernimmt das Hauptscript automatisch auch den Verbrauch für Elektrofahrzeuge.
-- Dieser Block dient als Fallback, falls das Fuel-System deaktiviert ist.
ChargingConfig.BatteryConsumption = {
    UseVehicleSettings = true,       -- Verwende die Werte aus vehicle_config.lua (empfohlen)
    DefaultPercentPer100Km = 6.0,    -- Fallback-Verbrauch in % pro 100 km, falls kein Fahrzeugwert vorhanden ist
    IdlePercentPerHour = 1.0,        -- Verbrauch in % pro Stunde im Stand bei laufendem Motor
    MinSpeedForMileage = 5.0,        -- Mindestgeschwindigkeit in km/h, ab der Strecke zählt
    MileageSyncDistance = 0.5        -- Distanz in km, nach der der Kilometerstand an den Server gemeldet wird
}

-- ========================================
-- UI EINSTELLUNGEN
-- ========================================
ChargingConfig.UI = {
    -- Benachrichtigungen
    Notifications = {
        ChargingStarted = "Ladevorgang gestartet",
        ChargingCompleted = "Fahrzeug vollständig geladen!",
        ChargingStopped = "Ladevorgang abgebrochen",
        VehicleTooFar = "Fahrzeug zu weit von Ladesäule entfernt!",
        NotElectricVehicle = "Dies ist kein Elektrofahrzeug!",
        AlreadyCharging = "Fahrzeug wird bereits geladen!",
        LowBattery = "Niedriger Batteriestand! Bitte aufladen.",
        InVehicle = "Du kannst nicht laden während du im Fahrzeug sitzt!",
        NoElectricVehicleNearby = "Kein Elektrofahrzeug in der Nähe!",
        PaymentSuccess = "Bezahlung erfolgreich",
        NotEnoughMoney = "Nicht genug Geld!"
    },
    
    -- Fortschrittsbalken Einstellungen
    ProgressBar = {
        duration = 3000,  -- Millisekunden für Start-Animation
        label = "Verbinde mit Ladesäule...",
        useWhileDead = false,
        canCancel = true,
        disable = {
            car = true,
            move = true,
            combat = true
        }
    }
}


