-- Database Module für Bank System

Database = {}

-- Tabellen erstellen beim Server-Start
function Database.CreateTables()
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS bank_accounts (
            id INT AUTO_INCREMENT PRIMARY KEY,
            player_identifier VARCHAR(100) NOT NULL,
            player_name VARCHAR(100) NOT NULL,
            iban VARCHAR(20) UNIQUE NOT NULL,
            account_name VARCHAR(100) NOT NULL,
            balance DECIMAL(15,2) DEFAULT 0.00,
            account_type ENUM('standard', 'premium') DEFAULT 'standard',
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            last_fee_payment TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            is_active BOOLEAN DEFAULT TRUE,
            INDEX idx_player (player_identifier),
            INDEX idx_iban (iban)
        )
    ]])

    MySQL.query([[
        CREATE TABLE IF NOT EXISTS bank_transactions (
            id INT AUTO_INCREMENT PRIMARY KEY,
            from_iban VARCHAR(20),
            to_iban VARCHAR(20),
            amount DECIMAL(15,2) NOT NULL,
            transaction_type ENUM('deposit', 'withdraw', 'transfer', 'fee', 'interest') NOT NULL,
            description TEXT,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            INDEX idx_from_iban (from_iban),
            INDEX idx_to_iban (to_iban),
            INDEX idx_date (created_at)
        )
    ]])

    MySQL.query([[
        CREATE TABLE IF NOT EXISTS bank_settings (
            id INT AUTO_INCREMENT PRIMARY KEY,
            setting_key VARCHAR(100) UNIQUE NOT NULL,
            setting_value TEXT NOT NULL,
            updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
        )
    ]])

    MySQL.query([[
        CREATE TABLE IF NOT EXISTS bank_savings (
            id INT AUTO_INCREMENT PRIMARY KEY,
            account_iban VARCHAR(20) NOT NULL,
            player_identifier VARCHAR(100) NOT NULL,
            player_name VARCHAR(100) NOT NULL,
            savings_name VARCHAR(100) NOT NULL,
            initial_amount DECIMAL(15,2) NOT NULL,
            current_amount DECIMAL(15,2) NOT NULL,
            interest_rate DECIMAL(5,4) DEFAULT 0.0012,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            maturity_date TIMESTAMP NOT NULL,
            is_active BOOLEAN DEFAULT TRUE,
            is_matured BOOLEAN DEFAULT FALSE,
            withdrawn_at TIMESTAMP NULL,
            INDEX idx_account_iban (account_iban),
            INDEX idx_player (player_identifier),
            INDEX idx_maturity (maturity_date),
            INDEX idx_active (is_active)
        )
    ]])

    if Config.Debug then
        print("[BANK DATABASE] Alle Datenbank-Tabellen erstellt/überprüft")
    end
end

-- IBAN System
function Database.GetLastIBANNumber()
    local result = MySQL.query.await([[
        SELECT setting_value FROM bank_settings 
        WHERE setting_key = 'last_iban_number' 
        LIMIT 1
    ]])
    
    if result[1] then
        return tonumber(result[1].setting_value)
    else
        -- Ersten Wert setzen
        MySQL.insert.await([[
            INSERT INTO bank_settings (setting_key, setting_value) 
            VALUES ('last_iban_number', ?)
        ]], {Config.IBAN.StartNumber})
        return Config.IBAN.StartNumber
    end
end

function Database.UpdateLastIBANNumber(number)
    MySQL.update.await([[
        UPDATE bank_settings 
        SET setting_value = ?, updated_at = NOW() 
        WHERE setting_key = 'last_iban_number'
    ]], {tostring(number)})
end

-- Basis-Datenbankoperationen
function Database.GetAccountByIBAN(iban)
    local result = MySQL.query.await([[
        SELECT * FROM bank_accounts 
        WHERE iban = ? AND is_active = TRUE 
        LIMIT 1
    ]], {iban})
    
    return result[1] or nil
end

function Database.GetPlayerAccounts(identifier)
    local result = MySQL.query.await([[
        SELECT id, player_identifier, player_name, iban, account_name, 
               balance + 0.0 as balance, account_type, 
               created_at, last_fee_payment, is_active 
        FROM bank_accounts 
        WHERE player_identifier = ? AND is_active = TRUE 
        ORDER BY created_at ASC
    ]], {identifier})
    
    if result then
        for i, account in ipairs(result) do
            account.balance = tonumber(account.balance) or 0
        end
    end
    
    return result or {}
end

function Database.CreateAccount(data)
    local insertId = MySQL.insert.await([[
        INSERT INTO bank_accounts 
        (player_identifier, player_name, iban, account_name, balance, account_type, created_at, last_fee_payment) 
        VALUES (?, ?, ?, ?, ?, ?, NOW(), NOW())
    ]], {
        data.identifier,
        data.playerName,
        data.iban,
        data.accountName,
        data.balance or 0,
        data.accountType
    })
    
    return insertId
end

function Database.UpdateBalance(iban, newBalance)
    local affectedRows = MySQL.update.await([[
        UPDATE bank_accounts 
        SET balance = ? 
        WHERE iban = ? AND is_active = TRUE
    ]], {newBalance, iban})
    
    return affectedRows > 0
end

-- Utility Functions
function Database.SafeGetBalance(account)
    if not account then return 0 end
    return tonumber(account.balance) or 0
end

function Database.LogError(operation, error)
    if Config.Debug then
        print(string.format("[BANK DATABASE ERROR] %s: %s", operation, tostring(error)))
    end
end