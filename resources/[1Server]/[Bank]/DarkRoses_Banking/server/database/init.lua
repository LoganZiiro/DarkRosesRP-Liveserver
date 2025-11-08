-- Datenbank Initialisierung und Cache System
Database = {}
Database.cache = {}

-- Cache Invalidierung
function Database.InvalidateCache(identifier)
    if Database.cache[identifier] then
        Database.cache[identifier] = nil
    end
end

-- Automatische Tabellenerstellung
function Database.Initialize()
    print('^3[DarkRoses Banking]^7 Initialisiere Datenbanktabellen...')
    
    -- Accounts Tabelle
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS `darkroses_bank_accounts` (
            `id` int(11) NOT NULL AUTO_INCREMENT,
            `owner` varchar(60) NOT NULL,
            `iban` varchar(20) NOT NULL UNIQUE,
            `balance` bigint(20) NOT NULL DEFAULT 0,
            `account_type` enum('primary','secondary') NOT NULL DEFAULT 'primary',
            `account_name` varchar(50) DEFAULT 'Hauptkonto',
            `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
            `last_fee_paid` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
            `is_frozen` tinyint(1) NOT NULL DEFAULT 0,
            PRIMARY KEY (`id`),
            KEY `idx_owner` (`owner`),
            KEY `idx_iban` (`iban`),
            KEY `idx_frozen` (`is_frozen`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]])
    
    -- Transactions Tabelle
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS `darkroses_bank_transactions` (
            `id` int(11) NOT NULL AUTO_INCREMENT,
            `from_iban` varchar(20) DEFAULT NULL,
            `to_iban` varchar(20) DEFAULT NULL,
            `amount` bigint(20) NOT NULL,
            `description` text DEFAULT NULL,
            `transaction_type` enum('deposit','withdraw','transfer','fee','interest','standing_order','standing_order_created','standing_order_cancelled') NOT NULL,
            `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (`id`),
            KEY `idx_from_iban` (`from_iban`),
            KEY `idx_to_iban` (`to_iban`),
            KEY `idx_created_at` (`created_at`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]])

    -- Aktualisiere ENUM-Liste für bestehende Installationen
    MySQL.query([[
        ALTER TABLE `darkroses_bank_transactions`
        MODIFY COLUMN `transaction_type`
        enum('deposit','withdraw','transfer','fee','interest','standing_order','standing_order_created','standing_order_cancelled') NOT NULL
    ]])
    
    -- Fees Tabelle
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS `darkroses_bank_fees` (
            `id` int(11) NOT NULL AUTO_INCREMENT,
            `iban` varchar(20) NOT NULL,
            `fee_amount` int(11) NOT NULL,
            `fee_type` varchar(50) NOT NULL,
            `processed_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (`id`),
            KEY `idx_iban` (`iban`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]])
    
    print('^2[DarkRoses Banking]^7 Datenbanktabellen erfolgreich initialisiert')
end

-- Account Funktionen
function Database.GetPlayerAccounts(identifier, useCache)
    if useCache and Database.cache[identifier] then
        return Database.cache[identifier]
    end
    
    local accounts = MySQL.query.await(
        'SELECT * FROM darkroses_bank_accounts WHERE owner = ? ORDER BY account_type ASC, created_at ASC',
        {identifier}
    ) or {}
    
    if useCache then
        Database.cache[identifier] = accounts
    end
    
    return accounts
end

function Database.GetAccountByIBAN(iban)
    return MySQL.single.await(
        'SELECT * FROM darkroses_bank_accounts WHERE iban = ?',
        {iban}
    )
end

function Database.CreateAccount(data)
    local accountId = MySQL.insert.await(
        'INSERT INTO darkroses_bank_accounts (owner, iban, balance, account_type, account_name) VALUES (?, ?, ?, ?, ?)',
        {data.owner, data.iban, data.balance or 0, data.account_type, data.account_name}
    )
    
    Database.InvalidateCache(data.owner)
    return accountId
end

function Database.UpdateBalance(iban, newBalance)
    MySQL.update.await(
        'UPDATE darkroses_bank_accounts SET balance = ? WHERE iban = ?',
        {newBalance, iban}
    )
end

-- Transaction Funktionen
function Database.AddTransaction(data)
    return MySQL.insert.await(
        'INSERT INTO darkroses_bank_transactions (from_iban, to_iban, amount, description, transaction_type) VALUES (?, ?, ?, ?, ?)',
        {data.from_iban, data.to_iban, data.amount, data.description, data.transaction_type}
    )
end

function Database.GetTransactions(iban, limit)
    limit = limit or 50
    return MySQL.query.await(
        'SELECT * FROM darkroses_bank_transactions WHERE from_iban = ? OR to_iban = ? ORDER BY created_at DESC LIMIT ?',
        {iban, iban, limit}
    ) or {}
end

-- Admin Funktionen
function Database.GetAllAccountsAdmin()
    return MySQL.query.await([[
        SELECT a.*, 
               (SELECT COUNT(*) FROM darkroses_bank_transactions 
                WHERE from_iban = a.iban OR to_iban = a.iban) as transaction_count
        FROM darkroses_bank_accounts a
        ORDER BY a.balance DESC
    ]]) or {}
end

-- Initialisierung beim Start
CreateThread(function()
    Wait(2000) -- Warte bis MySQL bereit ist
    Database.Initialize()
end)