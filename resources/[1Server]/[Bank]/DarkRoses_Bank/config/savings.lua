-- Savings Configuration

-- Sparbuch-Einstellungen
Config.Savings = {
    Enabled = true,             -- Sparbuch-System aktiviert
    InterestRate = 0.01,        -- 1% Zinsen nach 30 Tagen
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
        MinDaysBeforePenalty = 7 -- Keine Strafe in den ersten 7 Tagen
    }
}

-- Erweiterte Zinssätze basierend auf Betrag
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

-- Sparbuch-Typen
Config.SavingsTypes = {
    standard = {
        name = "Standard Sparbuch",
        minAmount = 100,
        maxAmount = 10000,
        interestRate = 0.0012,
        lockPeriod = 30,
        icon = "fas fa-piggy-bank",
        description = "Klassisches Sparbuch mit 30 Tagen Laufzeit"
    },
    premium = {
        name = "Premium Sparbuch", 
        minAmount = 5000,
        maxAmount = 50000,
        interestRate = 0.0020,    -- 0.20% für Premium
        lockPeriod = 60,          -- 60 Tage für Premium
        icon = "fas fa-gem",
        description = "Premium Sparbuch mit höheren Zinsen aber längerer Laufzeit",
        requiresAccountType = "premium"
    },
    business = {
        name = "Geschäfts-Sparbuch",
        minAmount = 10000,
        maxAmount = 100000,
        interestRate = 0.0025,    -- 0.25% für Geschäftskunden
        lockPeriod = 90,          -- 90 Tage
        icon = "fas fa-building",
        description = "Sparbuch für Geschäftskunden mit besten Konditionen",
        requiresAccountType = "business"
    }
}