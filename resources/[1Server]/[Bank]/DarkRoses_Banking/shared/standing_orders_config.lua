-- shared/standing_orders_config.lua
Config.StandingOrders = {
    -- Maximale Anzahl Daueraufträge pro Konto
    maxOrdersPerAccount = 10,
    
    -- Minimaler und maximaler Betrag
    minAmount = 1,
    maxAmount = 50000,
    
    -- Verfügbare Intervalle
    intervals = {
        daily = {
            name = 'Täglich',
            description = 'Jeden Tag um 7:00 Uhr',
            icon = 'fas fa-calendar-day'
        },
        weekly = {
            name = 'Wöchentlich', 
            description = 'Jede Woche um 7:00 Uhr',
            icon = 'fas fa-calendar-week'
        },
        biweekly = {
            name = 'Alle 2 Wochen',
            description = 'Alle 14 Tage um 7:00 Uhr', 
            icon = 'fas fa-calendar-alt'
        },
        monthly = {
            name = 'Monatlich',
            description = 'Jeden Monat um 7:00 Uhr',
            icon = 'fas fa-calendar'
        }
    },
    
    -- Ausführungszeit
    executionTime = {
        hour = 10,
        minute = 0
    },
    
    -- Admin Einstellungen
    admin = {
        viewAllOrders = true,
        canPauseAnyOrder = true,
        canDeleteAnyOrder = true
    },
    
    -- Benachrichtigungen
    notifications = {
        onExecution = true,
        onFailure = true,
        onPause = true
    }
}