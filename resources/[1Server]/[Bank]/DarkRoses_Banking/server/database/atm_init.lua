-- ATM Datenbank Initialisierung
ATMDatabase = {}

-- Erstellt ATM-spezifische Tabellen
function ATMDatabase.Initialize()
    print('^3[DarkRoses Banking]^7 Initialisiere ATM-Datenbanktabellen...')
    
    -- ATM Registry Tabelle
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS `darkroses_bank_atms` (
            `id` int(11) NOT NULL AUTO_INCREMENT,
            `atm_id` varchar(50) NOT NULL UNIQUE,
            `coords_x` float NOT NULL,
            `coords_y` float NOT NULL,
            `coords_z` float NOT NULL,
            `model` varchar(50) NOT NULL,
            `status` enum('active','maintenance','disabled') NOT NULL DEFAULT 'active',
            `last_maintenance` timestamp NULL DEFAULT NULL,
            `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (`id`),
            UNIQUE KEY `idx_atm_id` (`atm_id`),
            KEY `idx_status` (`status`),
            KEY `idx_coords` (`coords_x`, `coords_y`, `coords_z`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]])
    
    -- ATM Transaction Logs Tabelle
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS `darkroses_bank_atm_logs` (
            `id` int(11) NOT NULL AUTO_INCREMENT,
            `atm_id` varchar(50) NOT NULL,
            `player_identifier` varchar(60) NOT NULL,
            `transaction_type` enum('deposit','withdraw','transfer','balance_check') NOT NULL,
            `iban` varchar(20) DEFAULT NULL,
            `amount` bigint(20) DEFAULT NULL,
            `description` text DEFAULT NULL,
            `transaction_id` int(11) DEFAULT NULL,
            `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (`id`),
            KEY `idx_atm_id` (`atm_id`),
            KEY `idx_player` (`player_identifier`),
            KEY `idx_created_at` (`created_at`),
            KEY `idx_transaction_type` (`transaction_type`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]])
    
    -- ATM Maintenance Logs Tabelle
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS `darkroses_bank_atm_maintenance` (
            `id` int(11) NOT NULL AUTO_INCREMENT,
            `atm_id` varchar(50) NOT NULL,
            `admin_identifier` varchar(60) NOT NULL,
            `action` enum('maintenance','repair','disable','enable') NOT NULL,
            `reason` text DEFAULT NULL,
            `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (`id`),
            KEY `idx_atm_id` (`atm_id`),
            KEY `idx_admin` (`admin_identifier`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]])
    
    -- Prüfe ob atm_id Spalte in transactions bereits existiert
    local columnExists = MySQL.single.await([[
        SELECT COUNT(*) as count 
        FROM INFORMATION_SCHEMA.COLUMNS 
        WHERE TABLE_SCHEMA = DATABASE() 
        AND TABLE_NAME = 'darkroses_bank_transactions' 
        AND COLUMN_NAME = 'atm_id'
    ]])
    
    -- Erweitere transactions Tabelle um ATM ID nur wenn nicht vorhanden
    if columnExists and columnExists.count == 0 then
        MySQL.query([[
            ALTER TABLE `darkroses_bank_transactions` 
            ADD COLUMN `atm_id` varchar(50) DEFAULT NULL,
            ADD KEY `idx_atm_id` (`atm_id`)
        ]])
        print('^2[DarkRoses Banking]^7 Transactions Tabelle um ATM ID erweitert')
    end
    
    print('^2[DarkRoses Banking]^7 ATM-Datenbanktabellen erfolgreich initialisiert')
end

-- Zusätzliche ATM Datenbankfunktionen
function ATMDatabase.SetATMStatus(atmId, status, reason)
    local adminId = 'system'
    
    -- Update ATM Status
    MySQL.update.await(
        'UPDATE darkroses_bank_atms SET status = ?, last_maintenance = NOW() WHERE atm_id = ?',
        {status, atmId}
    )
    
    -- Log Maintenance
    MySQL.insert.await(
        'INSERT INTO darkroses_bank_atm_maintenance (atm_id, admin_identifier, action, reason) VALUES (?, ?, ?, ?)',
        {atmId, adminId, status, reason or 'Status geändert'}
    )
    
    return true
end

function ATMDatabase.GetATMStats()
    local stats = MySQL.single.await([[
        SELECT 
            COUNT(*) as total_atms,
            COUNT(CASE WHEN status = 'active' THEN 1 END) as active_atms,
            COUNT(CASE WHEN status = 'maintenance' THEN 1 END) as maintenance_atms,
            COUNT(CASE WHEN status = 'disabled' THEN 1 END) as disabled_atms
        FROM darkroses_bank_atms
    ]])
    
    local transactionStats = MySQL.single.await([[
        SELECT 
            COUNT(*) as total_transactions,
            COUNT(CASE WHEN transaction_type = 'deposit' THEN 1 END) as deposits,
            COUNT(CASE WHEN transaction_type = 'withdraw' THEN 1 END) as withdrawals,
            COUNT(CASE WHEN transaction_type = 'transfer' THEN 1 END) as transfers,
            COALESCE(SUM(CASE WHEN transaction_type = 'deposit' THEN amount END), 0) as total_deposits,
            COALESCE(SUM(CASE WHEN transaction_type = 'withdraw' THEN amount END), 0) as total_withdrawals
        FROM darkroses_bank_atm_logs 
        WHERE created_at >= DATE_SUB(NOW(), INTERVAL 30 DAY)
    ]])
    
    return {
        atms = stats or {total_atms = 0, active_atms = 0, maintenance_atms = 0, disabled_atms = 0},
        transactions = transactionStats or {total_transactions = 0, deposits = 0, withdrawals = 0, transfers = 0, total_deposits = 0, total_withdrawals = 0}
    }
end

-- Initialisierung beim Server-Start
CreateThread(function()
    Wait(3000) -- Warte bis MySQL bereit ist
    ATMDatabase.Initialize()
end)