-- Account Configuration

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

-- Limits
Config.Limits = {
    MaxAccountsPerPlayer = 5,   -- Maximum 5 Konten pro Spieler
    MinBalance = 0,             -- Minimum Kontostand
    MaxBalance = 999999999,     -- Maximum Kontostand
    MaxTransfer = 100000,       -- Maximum Überweisung pro Transaktion
    DailyTransactionLimit = 500000, -- Tägliches Transaktionslimit
    MinTransactionAmount = 1,   -- Minimum Transaktionsbetrag
    MaxTransactionAmount = 100000 -- Maximum Transaktionsbetrag
}

-- Konto-Typen
Config.AccountTypes = {
    standard = {
        name = "Standard Konto",
        weeklyFee = 10,
        maxBalance = 500000,
        features = {
            transfers = true,
            savings = true,
            loans = false,
            businessAccount = false
        },
        icon = "fas fa-credit-card",
        color = "#0096ff"
    },
    premium = {
        name = "Premium Konto",
        weeklyFee = 15,
        maxBalance = 999999999,
        features = {
            transfers = true,
            savings = true,
            loans = true,
            businessAccount = false
        },
        icon = "fas fa-gem",
        color = "#ffd700"
    },
    business = {
        name = "Geschäftskonto",
        weeklyFee = 25,
        maxBalance = 999999999,
        features = {
            transfers = true,
            savings = true,
            loans = true,
            businessAccount = true,
            multiUser = true
        },
        icon = "fas fa-building",
        color = "#ff6b47"
    }
}