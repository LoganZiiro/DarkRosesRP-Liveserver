-- Automatische Tabellenerstellung beim Start
local function InitializeDatabase()
    -- Erstelle Konten-Tabelle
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
            KEY `owner` (`owner`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]])
    
    -- Erstelle Transaktions-Tabelle (MIT atm_id Spalte)
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS `darkroses_bank_transactions` (
            `id` int(11) NOT NULL AUTO_INCREMENT,
            `from_iban` varchar(20) DEFAULT NULL,
            `to_iban` varchar(20) DEFAULT NULL,
            `amount` bigint(20) NOT NULL,
            `description` text DEFAULT NULL,
            `transaction_type` enum('deposit','withdraw','transfer','fee','interest') NOT NULL,
            `atm_id` varchar(50) DEFAULT NULL,
            `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (`id`),
            KEY `from_iban` (`from_iban`),
            KEY `to_iban` (`to_iban`),
            KEY `created_at` (`created_at`),
            KEY `idx_atm_id` (`atm_id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]])
    
    -- Erstelle Gebühren-Log Tabelle
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS `darkroses_bank_fees` (
            `id` int(11) NOT NULL AUTO_INCREMENT,
            `iban` varchar(20) NOT NULL,
            `fee_amount` int(11) NOT NULL,
            `fee_type` varchar(50) NOT NULL,
            `processed_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (`id`),
            KEY `iban` (`iban`),
            KEY `processed_at` (`processed_at`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]])
    
    print('^2[DarkRoses Banking]^7 Datenbanktabellen wurden erfolgreich initialisiert')
end

-- Hilfsfunktionen für Datenbankabfragen
Database = {}

-- Optimierte Abfrage mit Cache
local accountCache = {}
local cacheTimeout = Config.Banking.cacheTime * 1000

function Database.GetPlayerAccounts(identifier, useCache)
    if useCache and accountCache[identifier] and accountCache[identifier].expires > GetGameTimer() then
        return accountCache[identifier].data
    end
    
    local accounts = MySQL.query.await(
        'SELECT * FROM darkroses_bank_accounts WHERE owner = ? ORDER BY account_type ASC, created_at ASC',
        {identifier}
    )
    
    -- Cache aktualisieren
    if accounts then
        accountCache[identifier] = {
            data = accounts,
            expires = GetGameTimer() + cacheTimeout
        }
        return accounts
    end
    
    return {}
end

function Database.InvalidateCache(identifier)
    if accountCache[identifier] then
        accountCache[identifier] = nil
    end
end

function Database.GetAccountByIBAN(iban)
    return MySQL.single.await(
        'SELECT * FROM darkroses_bank_accounts WHERE iban = ?',
        {iban}
    )
end

function Database.CreateAccount(data)
    local id = MySQL.insert.await(
        'INSERT INTO darkroses_bank_accounts (owner, iban, balance, account_type, account_name) VALUES (?, ?, ?, ?, ?)',
        {data.owner, data.iban, data.balance or 0, data.account_type, data.account_name}
    )
    
    Database.InvalidateCache(data.owner)
    return id
end

function Database.UpdateBalance(iban, newBalance)
    MySQL.update.await(
        'UPDATE darkroses_bank_accounts SET balance = ? WHERE iban = ?',
        {newBalance, iban}
    )
end

function Database.AddTransaction(data)
    return MySQL.insert.await(
        'INSERT INTO darkroses_bank_transactions (from_iban, to_iban, amount, description, transaction_type, atm_id) VALUES (?, ?, ?, ?, ?, ?)',
        {data.from_iban, data.to_iban, data.amount, data.description, data.transaction_type, data.atm_id}
    )
end

function Database.GetTransactions(iban, limit)
    limit = limit or Config.Banking.maxTransactionHistory
    return MySQL.query.await(
        'SELECT * FROM darkroses_bank_transactions WHERE from_iban = ? OR to_iban = ? ORDER BY created_at DESC LIMIT ?',
        {iban, iban, limit}
    ) or {}
end

-- Initialisiere Datenbank beim Start
CreateThread(function()
    Wait(1000) -- Warte bis MySQL bereit ist
    InitializeDatabase()
end)