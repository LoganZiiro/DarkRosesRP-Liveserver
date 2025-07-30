Config = {}

-- Allgemeine Einstellungen
Config.Debug = true
Config.Currency = "$"
Config.BankName = "Los Santos Bank"

-- Bank-Standorte für ox_target
Config.BankLocations = {
    {
        name = "Fleeca Bank - Downtown",
        coords = vector3(150.02, -1040.54, 29.37),
        heading = 340.0,
        blip = {
            enabled = true,
            sprite = 108,
            color = 2,
            scale = 0.8,
            name = "Los Santos Bank"
        },
        target = {
            distance = 2.0,
            icon = "fas fa-university",
            label = "Bank öffnen"
        }
    },
    {
        name = "Fleeca Bank - West",
        coords = vector3(-1212.98, -330.84, 37.79),
        heading = 26.5,
        blip = {
            enabled = true,
            sprite = 108,
            color = 2,
            scale = 0.8,
            name = "Los Santos Bank"
        },
        target = {
            distance = 2.0,
            icon = "fas fa-university",
            label = "Bank öffnen"
        }
    },
    {
        name = "Fleeca Bank - Great Ocean",
        coords = vector3(-2962.71, 482.93, 15.7),
        heading = 357.5,
        blip = {
            enabled = true,
            sprite = 108,
            color = 2,
            scale = 0.8,
            name = "Los Santos Bank"
        },
        target = {
            distance = 2.0,
            icon = "fas fa-university",
            label = "Bank öffnen"
        }
    },
    {
        name = "Fleeca Bank - Highway",
        coords = vector3(1175.07, 2706.41, 38.09),
        heading = 180.0,
        blip = {
            enabled = true,
            sprite = 108,
            color = 2,
            scale = 0.8,
            name = "Los Santos Bank"
        },
        target = {
            distance = 2.0,
            icon = "fas fa-university",
            label = "Bank öffnen"
        }
    },
    {
        name = "Fleeca Bank - Route 68",
        coords = vector3(1653.51, 4850.42, 42.01),
        heading = 280.0,
        blip = {
            enabled = true,
            sprite = 108,
            color = 2,
            scale = 0.8,
            name = "Los Santos Bank"
        },
        target = {
            distance = 2.0,
            icon = "fas fa-university",
            label = "Bank öffnen"
        }
    },
    {
        name = "Pacific Standard Bank",
        coords = vector3(241.04, 227.19, 106.29),
        heading = 340.0,
        blip = {
            enabled = true,
            sprite = 108,
            color = 3,
            scale = 1.0,
            name = "Pacific Standard Bank"
        },
        target = {
            distance = 3.0,
            icon = "fas fa-university",
            label = "Hauptbank öffnen"
        }
    }
}

-- Konto-Einstellungen
Config.Accounts = {
    -- Erstes Konto (kostenlos)
    FirstAccount = {
        CreationFee = 0,
        WeeklyFee = 10,
        Name = "Standard Konto"
    },
    
    -- Zusätzliche Konten
    AdditionalAccount = {
        CreationFee = 500,
        WeeklyFee = 15,
        Name = "Premium Konto"
    }
}

-- IBAN Einstellungen
Config.IBAN = {
    Prefix = "LS",      -- Los Santos
    Length = 8,         -- LS + 6 Zahlen = 8 Zeichen total
    StartNumber = 100000 -- Startnummer für IBAN Generation
}

-- Gebühren-System
Config.Fees = {
    WeeklyCollection = true,    -- Wöchentliche Gebühren aktiviert
    CollectionDay = 1,          -- Montag (1=Montag, 7=Sonntag)
    CollectionHour = 5,         -- 05:00 Uhr
    GracePeriod = 144,          -- 6 Tage Kulanzzeit in Stunden (6 * 24 = 144)
    AutoCloseAccount = true     -- Konto automatisch schließen bei Zahlungsausfall
}

-- Limits
Config.Limits = {
    MaxAccountsPerPlayer = 5,   -- Maximum 5 Konten pro Spieler
    MinBalance = 0,             -- Minimum Kontostand
    MaxBalance = 999999999,     -- Maximum Kontostand
    MaxTransfer = 100000        -- Maximum Überweisung pro Transaktion
}

-- Zinsen (für später)
Config.Interest = {
    Enabled = false,
    Rate = 0.1,                 -- 0.1% pro Woche
    MinimumBalance = 1000       -- Mindestbetrag für Zinsen
}

-- Sparbuch-Einstellungen
Config.Savings = {
    Enabled = true,             -- Sparbuch-System aktiviert
    InterestRate = 0.01,      -- 0.12% Zinsen nach 30 Tagen
    LockPeriod = 30,            -- 30 Tage Sperrfrist
    MinAmount = 100,            -- Mindestbetrag für Sparbuch
    MaxAmount = 50000,          -- Maximalbetrag für Sparbuch
    MaxSavingsPerPlayer = 3,    -- Maximum 3 Sparbücher pro Spieler
    
    -- Automatische Verarbeitung
    AutoProcessing = true,      -- Automatische Zinsberechnung aktiviert
    ProcessingHour = 7,         -- Tägliche Verarbeitung um 7:00 Uhr
    
    -- Benachrichtigungen
    NotifyOnMaturity = true,    -- Spieler benachrichtigen wenn Sparbuch fällig
    NotifyDaysBefore = 3,       -- Benachrichtigung X Tage vor Fälligkeit
    
    -- Vorzeitige Auflösung
    EarlyWithdrawal = {
        Enabled = true,         -- Vorzeitige Auflösung erlaubt
        Penalty = 0.02,         -- 2% Strafgebühr bei vorzeitiger Auflösung
        MinDaysBeforePenalty = 2 -- Keine Strafe in den ersten 7 Tagen
    }
}

-- Erweiterte Zinssätze basierend auf Betrag (optional)
Config.SavingsInterestTiers = {
    {
        minAmount = 100,
        maxAmount = 999,
        interestRate = 0.0010    -- 0.10% für kleine Beträge
    },
    {
        minAmount = 1000,
        maxAmount = 9999,
        interestRate = 0.0012    -- 0.12% für mittlere Beträge
    },
    {
        minAmount = 10000,
        maxAmount = 50000,
        interestRate = 0.0015    -- 0.15% für große Beträge
    }
}

-- Sparbuch-Typen (für zukünftige Erweiterungen)
Config.SavingsTypes = {
    standard = {
        name = "Standard Sparbuch",
        minAmount = 100,
        maxAmount = 10000,
        interestRate = 0.0012,
        lockPeriod = 30,
        icon = "fas fa-piggy-bank"
    },
    premium = {
        name = "Premium Sparbuch", 
        minAmount = 5000,
        maxAmount = 50000,
        interestRate = 0.0020,    -- 0.20% für Premium
        lockPeriod = 60,          -- 60 Tage für Premium
        icon = "fas fa-gem",
        requiresAccountType = "premium"
    }
}

-- Benachrichtigungen
Config.Notifications = {
    AccountCreated = "Konto erfolgreich erstellt!",
    InsufficientFunds = "Nicht genügend Geld verfügbar!",
    WeeklyFeeCharged = "Wöchentliche Gebühr wurde abgebucht: %s",
    AccountClosed = "Konto wurde nach 6 Tagen Kulanzzeit geschlossen!",
    PaymentOverdue = "Gebühren überfällig! Konto wird in %d Tag(en) geschlossen."
}