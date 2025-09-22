Config = {}

-- Datenbank Einstellungen
Config.Database = {
    tablePrefix = 'darkroses_',
    autoCreateTables = true
}

-- Konto Einstellungen
Config.Banking = {
    -- IBAN Format
    ibanPrefix = 'LS',
    ibanLength = 6, -- Anzahl der Ziffern nach dem Prefix
    
    -- Kosten
    firstAccountFree = true,
    additionalAccountCost = 500, -- $ für jedes weitere Konto
    
    -- Wöchentliche Gebühren
    weeklyFeePrimary = 10, -- $ pro Woche für erstes Konto
    weeklyFeeSecondary = 15, -- $ pro Woche für weitere Konten
    
    -- Limits
    maxAccountsPerPlayer = 5,
    minDeposit = 1,
    maxDeposit = 1000000,
    minWithdraw = 1,
    maxWithdraw = 100000,
    
    -- Transaktionen
    enableTransactionHistory = true,
    maxTransactionHistory = 100, -- Maximale Anzahl gespeicherter Transaktionen
    
    -- Performance
    cacheTime = 300, -- Sekunden, wie lange Kontodaten gecached werden
    updateInterval = 5000 -- MS für UI Updates
}

-- ox_target Einstellungen
Config.Locations = {
    -- Bank Standorte
    banks = {
        {
            coords = vector3(149.9, -1040.46, 29.37),
            heading = 340.0,
            name = "Legion Square Bank",
            blip = {
                enabled = true,
                sprite = 108,
                color = 2,
                scale = 0.8
            }
        },
        {
            coords = vector3(314.23, -278.83, 54.17),
            heading = 340.0,
            name = "Burton Bank",
            blip = {
                enabled = true,
                sprite = 108,
                color = 2,
                scale = 0.8
            }
        },
        {
            coords = vector3(-350.8, -49.57, 49.04),
            heading = 340.0,
            name = "Hawick Bank",
            blip = {
                enabled = true,
                sprite = 108,
                color = 2,
                scale = 0.8
            }
        },
        {
            coords = vector3(-1213.0, -330.39, 37.79),
            heading = 340.0,
            name = "Rockford Hills Bank",
            blip = {
                enabled = true,
                sprite = 108,
                color = 2,
                scale = 0.8
            }
        },
        {
            coords = vector3(-2962.71, 483.0, 15.7),
            heading = 340.0,
            name = "Great Ocean Highway Bank",
            blip = {
                enabled = true,
                sprite = 108,
                color = 2,
                scale = 0.8
            }
        },
        {
            coords = vector3(1175.07, 2706.41, 38.09),
            heading = 340.0,
            name = "Sandy Shores Bank",
            blip = {
                enabled = true,
                sprite = 108,
                color = 2,
                scale = 0.8
            }
        }
    },
    
    -- ATM Standorte (nur die wichtigsten für Performance)
    atms = {
    }
}

-- Target Optionen
Config.TargetOptions = {
    bank = {
        distance = 2.5,
        icon = 'fas fa-university',
        debug = false
    },
    atm = {
        distance = 1.5,
        icon = 'fas fa-credit-card',
        debug = false
    }
}

-- Admin Einstellungen
Config.Admin = {
    enabled = true,
    groups = {'admin', 'superadmin'},
    commands = {
        adminPanel = 'banking_admin',
        forceFees = 'banking_fees',
        resetPlayer = 'banking_reset'
    }
}

-- UI Einstellungen
Config.UI = {
    primaryColor = '#2ecc71',
    secondaryColor = '#27ae60',
    errorColor = '#e74c3c',
    successColor = '#2ecc71',
    warningColor = '#f39c12',
    
    -- Animationen
    animations = {
        enabled = true,
        duration = 1500 -- MS für Geldtransfer Animation
    }
}

-- Notification System
Config.Notifications = {
    position = 'top-right',
    duration = 3000
}

-- Debug Modus
Config.Debug = true