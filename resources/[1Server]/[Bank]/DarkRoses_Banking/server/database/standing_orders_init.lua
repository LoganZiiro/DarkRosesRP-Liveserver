-- server/database/standing_orders_init.lua
-- Separate Datenbank-Initialisierung für Daueraufträge

StandingOrdersDatabase = {}

-- Initialisiert alle Dauerauftrag-spezifischen Datenbanktabellen
function StandingOrdersDatabase.Initialize()
    print('^3[DarkRoses Banking]^7 Initialisiere Dauerauftrag-Datenbanktabellen...')
    
    -- Haupttabelle für Daueraufträge
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS `darkroses_standing_orders` (
            `id` int(11) NOT NULL AUTO_INCREMENT,
            `from_iban` varchar(20) NOT NULL,
            `to_iban` varchar(20) NOT NULL,
            `amount` bigint(20) NOT NULL,
            `description` text DEFAULT NULL,
            `interval_type` enum('daily','weekly','biweekly','monthly') NOT NULL,
            `status` enum('active','paused','cancelled','completed') NOT NULL DEFAULT 'active',
            `created_by` varchar(60) NOT NULL,
            `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
            `next_execution` datetime NOT NULL,
            `last_execution` datetime DEFAULT NULL,
            `execution_count` int(11) NOT NULL DEFAULT 0,
            `pause_reason` varchar(255) DEFAULT NULL,
            `end_date` date DEFAULT NULL,
            `total_amount_transferred` bigint(20) NOT NULL DEFAULT 0,
            PRIMARY KEY (`id`),
            KEY `idx_from_iban` (`from_iban`),
            KEY `idx_to_iban` (`to_iban`),
            KEY `idx_created_by` (`created_by`),
            KEY `idx_status` (`status`),
            KEY `idx_next_execution` (`next_execution`),
            KEY `idx_interval_type` (`interval_type`),
            KEY `idx_status_next_execution` (`status`, `next_execution`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]])
    
    -- Detailliertes Ausführungsprotokoll
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS `darkroses_standing_order_logs` (
            `id` int(11) NOT NULL AUTO_INCREMENT,
            `standing_order_id` int(11) NOT NULL,
            `execution_date` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
            `status` enum('success','failed','skipped') NOT NULL,
            `amount_transferred` bigint(20) DEFAULT NULL,
            `failure_reason` varchar(255) DEFAULT NULL,
            `transaction_id` int(11) DEFAULT NULL,
            `from_balance_before` bigint(20) DEFAULT NULL,
            `from_balance_after` bigint(20) DEFAULT NULL,
            `execution_time_ms` int(11) DEFAULT NULL,
            PRIMARY KEY (`id`),
            KEY `idx_standing_order_id` (`standing_order_id`),
            KEY `idx_execution_date` (`execution_date`),
            KEY `idx_status` (`status`),
            KEY `idx_transaction_id` (`transaction_id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]])
    
    -- Prüfe ob standing_order_id Spalte in transactions bereits existiert
    local standingOrderColumnExists = MySQL.single.await([[
        SELECT COUNT(*) as count 
        FROM INFORMATION_SCHEMA.COLUMNS 
        WHERE TABLE_SCHEMA = DATABASE() 
        AND TABLE_NAME = 'darkroses_bank_transactions' 
        AND COLUMN_NAME = 'standing_order_id'
    ]])
    
    -- Erweitere transactions Tabelle um standing_order_id falls nicht vorhanden
    if standingOrderColumnExists and standingOrderColumnExists.count == 0 then
        MySQL.query([[
            ALTER TABLE `darkroses_bank_transactions` 
            ADD COLUMN `standing_order_id` int(11) DEFAULT NULL AFTER `atm_id`,
            ADD KEY `idx_standing_order_id` (`standing_order_id`)
        ]])
        print('^2[DarkRoses Banking]^7 Transactions Tabelle um Standing Order ID erweitert')
    end
    
    -- Erstelle Views für Admin-Übersicht (KORRIGIERT)
    MySQL.query([[
        CREATE OR REPLACE VIEW `darkroses_standing_orders_overview` AS
        SELECT 
            so.id,
            so.from_iban,
            so.to_iban,
            so.amount,
            so.description,
            so.interval_type,
            so.status,
            so.created_by,
            so.created_at,
            so.next_execution,
            so.last_execution,
            so.execution_count,
            so.total_amount_transferred,
            acc_from.account_name as from_account_name,
            acc_to.account_name as to_account_name,
            CASE 
                WHEN so.next_execution <= NOW() AND so.status = 'active' THEN 'due'
                WHEN so.status = 'active' THEN 'scheduled'
                ELSE so.status
            END as execution_status
        FROM darkroses_standing_orders so
        LEFT JOIN darkroses_bank_accounts acc_from ON so.from_iban = acc_from.iban
        LEFT JOIN darkroses_bank_accounts acc_to ON so.to_iban = acc_to.iban
        WHERE so.status != 'cancelled'
    ]])
    
    print('^2[DarkRoses Banking]^7 Dauerauftrag-Datenbanktabellen erfolgreich initialisiert')
end

-- Prüfe Datenbank-Integrität
function StandingOrdersDatabase.CheckIntegrity()
    -- Entferne verwaiste Daueraufträge (IBAN existiert nicht mehr)
    local orphanedOrders = MySQL.query.await([[
        SELECT so.id 
        FROM darkroses_standing_orders so
        LEFT JOIN darkroses_bank_accounts acc_from ON so.from_iban = acc_from.iban
        LEFT JOIN darkroses_bank_accounts acc_to ON so.to_iban = acc_to.iban
        WHERE acc_from.iban IS NULL OR acc_to.iban IS NULL
    ]])
    
    if orphanedOrders and #orphanedOrders > 0 then
        for _, order in pairs(orphanedOrders) do
            MySQL.update.await('UPDATE darkroses_standing_orders SET status = "cancelled", pause_reason = "Account not found" WHERE id = ?', {order.id})
        end
        print('^3[DarkRoses Banking]^7 ' .. #orphanedOrders .. ' verwaiste Daueraufträge bereinigt')
    end
end

-- Hole Statistiken für Admin-Panel
function StandingOrdersDatabase.GetStatistics()
    local stats = MySQL.single.await([[
        SELECT 
            COUNT(*) as total_orders,
            SUM(CASE WHEN status = 'active' THEN 1 ELSE 0 END) as active_orders,
            SUM(CASE WHEN status = 'paused' THEN 1 ELSE 0 END) as paused_orders,
            SUM(CASE WHEN status = 'cancelled' THEN 1 ELSE 0 END) as cancelled_orders,
            SUM(CASE WHEN status = 'active' AND next_execution <= NOW() THEN 1 ELSE 0 END) as due_orders,
            SUM(CASE WHEN status = 'active' THEN amount ELSE 0 END) as total_active_amount,
            SUM(total_amount_transferred) as total_transferred_all_time
        FROM darkroses_standing_orders
    ]])
    
    local executionStats = MySQL.single.await([[
        SELECT 
            COUNT(*) as total_executions,
            SUM(CASE WHEN status = 'success' THEN 1 ELSE 0 END) as successful_executions,
            SUM(CASE WHEN status = 'failed' THEN 1 ELSE 0 END) as failed_executions,
            SUM(CASE WHEN status = 'success' THEN amount_transferred ELSE 0 END) as total_amount_transferred,
            COALESCE(AVG(execution_time_ms), 0) as avg_execution_time_ms
        FROM darkroses_standing_order_logs
        WHERE execution_date >= DATE_SUB(NOW(), INTERVAL 30 DAY)
    ]])
    
    return {
        orders = stats or {
            total_orders = 0, active_orders = 0, paused_orders = 0, 
            cancelled_orders = 0, due_orders = 0, total_active_amount = 0,
            total_transferred_all_time = 0
        },
        executions = executionStats or {
            total_executions = 0, successful_executions = 0, failed_executions = 0,
            total_amount_transferred = 0, avg_execution_time_ms = 0
        }
    }
end

-- Cleanup alte Logs (bewahre nur die letzten 6 Monate auf)
function StandingOrdersDatabase.CleanupOldLogs()
    local deletedCount = MySQL.update.await(
        'DELETE FROM darkroses_standing_order_logs WHERE execution_date < DATE_SUB(NOW(), INTERVAL 6 MONTH)'
    )
    
    if deletedCount and deletedCount > 0 then
        print('^2[DarkRoses Banking]^7 ' .. deletedCount .. ' alte Dauerauftrag-Logs bereinigt')
    end
    
    return deletedCount or 0
end

-- Optimiere Datenbank-Performance
function StandingOrdersDatabase.OptimizePerformance()
    -- Analysiere und optimiere Tabellen
    MySQL.query('ANALYZE TABLE darkroses_standing_orders, darkroses_standing_order_logs')
    MySQL.query('OPTIMIZE TABLE darkroses_standing_orders, darkroses_standing_order_logs')
    
    print('^2[DarkRoses Banking]^7 Dauerauftrag-Tabellen optimiert')
end

-- Backup wichtiger Dauerauftrag-Daten
function StandingOrdersDatabase.CreateBackup()
    local timestamp = os.date('%Y%m%d_%H%M%S')
    local backupData = {
        timestamp = timestamp,
        orders = MySQL.query.await('SELECT * FROM darkroses_standing_orders WHERE status != "cancelled"'),
        recent_logs = MySQL.query.await('SELECT * FROM darkroses_standing_order_logs WHERE execution_date >= DATE_SUB(NOW(), INTERVAL 7 DAY)')
    }
    
    print('^2[DarkRoses Banking]^7 Dauerauftrag-Backup erstellt für ' .. timestamp)
    return backupData
end

-- Monatliche Wartungsaufgaben
function StandingOrdersDatabase.PerformMaintenance()
    print('^3[DarkRoses Banking]^7 Führe monatliche Dauerauftrag-Wartung durch...')
    
    -- Bereinige alte Logs
    local cleanedLogs = StandingOrdersDatabase.CleanupOldLogs()
    
    -- Optimiere Performance
    StandingOrdersDatabase.OptimizePerformance()
    
    -- Prüfe Integrität
    StandingOrdersDatabase.CheckIntegrity()
    
    print('^2[DarkRoses Banking]^7 Monatliche Wartung abgeschlossen - ' .. cleanedLogs .. ' Logs bereinigt')
end

-- Automatische Initialisierung beim Server-Start
CreateThread(function()
    Wait(5000) -- Warte bis MySQL vollständig geladen ist
    
    local success, error = pcall(function()
        StandingOrdersDatabase.Initialize()
        StandingOrdersDatabase.CheckIntegrity()
    end)
    
    if not success then
        print('^1[DarkRoses Banking]^7 FEHLER bei Dauerauftrag-DB Initialisierung: ' .. tostring(error))
    end
end)

-- Monatliche Wartung (am 1. jeden Monats um 3:00 Uhr)
CreateThread(function()
    while true do
        local currentTime = os.date('*t')
        if currentTime.day == 1 and currentTime.hour == 3 and currentTime.min == 0 then
            StandingOrdersDatabase.PerformMaintenance()
            Wait(120000) -- 2 Minuten warten um doppelte Ausführung zu vermeiden
        end
        Wait(60000) -- Prüfe jede Minute
    end
end)