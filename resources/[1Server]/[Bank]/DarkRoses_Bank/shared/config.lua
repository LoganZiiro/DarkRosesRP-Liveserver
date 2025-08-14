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
        vector3(89.75, 2.35, 68.31),
        vector3(-1827.04, 785.5, 138.2),
        vector3(285.2, 143.85, 104.18),
        vector3(1153.6, -326.76, 69.2),
        vector3(-256.831, -719.646, 33.444),
        vector3(-259.276, -723.725, 33.485),
        vector3(-254.112, -692.483, 33.616),
        vector3(-1570.197, -546.651, 34.955),
        vector3(-1415.909, -211.825, 46.5),
        vector3(-1430.112, -211.014, 46.5),
        vector3(33.232, -1347.849, 29.497),
        vector3(129.216, -1292.347, 29.269),
        vector3(287.645, -1282.646, 29.659),
        vector3(289.012, -1256.545, 29.440),
        vector3(295.839, -895.640, 29.217),
        vector3(1686.753, 4815.809, 42.008),
        vector3(-302.408, -829.945, 32.417),
        vector3(5.134, -919.949, 29.557)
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