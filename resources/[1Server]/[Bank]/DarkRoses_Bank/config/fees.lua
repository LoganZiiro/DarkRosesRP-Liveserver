-- Fees Configuration

-- Gebühren-System
Config.Fees = {
    WeeklyCollection = true,    -- Wöchentliche Gebühren aktiviert
    CollectionDay = 1,          -- Montag (1=Montag, 7=Sonntag)
    CollectionHour = 5,         -- 05:00 Uhr
    GracePeriod = 144,          -- 6 Tage Kulanzzeit in Stunden (6 * 24 = 144)
    AutoCloseAccount = true,    -- Konto automatisch schließen bei Zahlungsausfall
    
    -- Gebühren-Arten
    Types = {
        AccountMaintenance = {
            name = "Kontoführungsgebühr",
            frequency = "weekly", -- weekly, monthly
            standardAccount = 10,
            premiumAccount = 15,
            businessAccount = 25
        },
        
        TransactionFee = {
            name = "Transaktionsgebühr",
            enabled = false,
            threshold = 10000,  -- Ab 10.000$ Gebühr
            rate = 0.001,       -- 0.1%
            maxFee = 50         -- Maximum 50$
        },
        
        OverdraftFee = {
            name = "Überziehungsgebühr",
            enabled = false,
            fee = 25,           -- 25$ pro Überziehung
            dailyFee = 5        -- 5$ täglich bei Überziehung
        },
        
        InactivityFee = {
            name = "Inaktivitätsgebühr",
            enabled = false,
            daysInactive = 90,  -- Nach 90 Tagen Inaktivität
            fee = 50            -- 50$ Gebühr
        }
    },
    
    -- Gebühren-Befreiungen
    Exemptions = {
        FirstMonth = true,      -- Ersten Monat gebührenfrei
        StudentDiscount = 0.5,  -- 50% Rabatt für Studenten
        SeniorDiscount = 0.3,   -- 30% Rabatt für Senioren
        VIPExemption = true     -- VIP-Spieler gebührenfrei
    }
}

-- Zinsen (für später)
Config.Interest = {
    Enabled = false,
    Rate = 0.1,                 -- 0.1% pro Woche
    MinimumBalance = 1000,      -- Mindestbetrag für Zinsen
    CompoundFrequency = "weekly", -- weekly, monthly
    MaxInterestPerMonth = 1000  -- Maximum Zinsen pro Monat
}