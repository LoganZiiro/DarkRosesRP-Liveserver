-- ATM Spezifische Konfiguration
Config.ATM = {}

-- ATM Limits
Config.ATM.minDeposit = 1              -- Minimale Einzahlung
Config.ATM.maxDeposit = 25000          -- Maximale Einzahlung pro Transaktion
Config.ATM.minWithdraw = 1             -- Minimale Auszahlung
Config.ATM.maxWithdraw = 5000          -- Maximale Auszahlung pro Transaktion
Config.ATM.maxTransfer = 10000         -- Maximale Überweisung per ATM

-- ATM Gebühren
Config.ATM.withdrawFee = 0             -- Gebühr für Auszahlungen ($)
Config.ATM.transferFee = 1             -- Gebühr für Überweisungen ($)
Config.ATM.balanceCheckFee = 0         -- Gebühr für Kontostandsabfrage ($)

-- ATM Betrieb
Config.ATM.maintenanceMode = false     -- Globaler Wartungsmodus
Config.ATM.operatingHours = {          -- Betriebszeiten (24/7 wenn nil)
    enabled = false,
    start = 6,    -- 06:00 Uhr
    end_ = 23     -- 23:00 Uhr
}

-- ATM Sicherheit
Config.ATM.maxTransactionsPerHour = 10 -- Max Transaktionen pro Stunde pro Spieler
Config.ATM.dailyWithdrawLimit = 20000  -- Tägliches Auszahlungslimit pro Spieler
Config.ATM.suspiciousAmountThreshold = 15000 -- Betrag ab dem Admin benachrichtigt wird

-- ATM Modelle und Positionen
Config.ATM.models = {
    'prop_atm_01',
    'prop_atm_02', 
    'prop_atm_03',
    'prop_fleeca_atm'
}

-- Zusätzliche ATM Standorte (werden automatisch registriert)
Config.ATM.additionalLocations = {
}

-- ATM UI Einstellungen
Config.ATM.UI = {
    showATMId = true,           -- Zeige ATM ID in der UI
    showLastTransaction = true,  -- Zeige letzte Transaktion
    quickAmounts = {50, 100, 200, 500, 1000}, -- Schnellbeträge
    defaultTab = 'balance'       -- Standard-Tab beim Öffnen
}

-- ATM Logging
Config.ATM.logging = {
    enabled = true,             -- ATM Logs aktiviert
    logBalanceChecks = true,    -- Kontostandsabfragen loggen
    logFailedAttempts = true,   -- Fehlgeschlagene Versuche loggen
    adminNotifications = true,  -- Admin-Benachrichtigungen
    discordWebhook = nil        -- Discord Webhook URL (optional)
}

-- ATM Wartung
Config.ATM.maintenance = {
    autoMaintenance = true,     -- Automatische Wartung
    maintenanceInterval = 7,    -- Wartungsintervall in Tagen
    maintenanceDuration = 30,   -- Wartungsdauer in Minuten
    maintenanceChance = 0.05    -- 5% Chance auf Wartung pro Tag
}

-- Performance Einstellungen
Config.ATM.performance = {
    updateInterval = 30000,     -- ATM Status Update Interval (MS)
    nearbyCheckDistance = 50.0, -- Entfernung für ATM-Checks
    maxCachedATMs = 100,        -- Maximale ATMs im Cache
    cacheTimeout = 300          -- Cache Timeout (Sekunden)
}