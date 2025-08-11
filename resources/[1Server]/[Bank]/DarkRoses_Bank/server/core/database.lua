-- ===========================
-- BANK SYSTEM - DATABASE CORE (ORIGINAL MySQL Interface)
-- Zurück zum funktionierenden MySQL Interface
-- ===========================

Database = {}
Database.__index = Database

-- ===========================
-- TABELLEN INITIALISIERUNG (ORIGINALE Version)
-- ===========================
function Database.Initialize()
    if Config.Debug then
        print("^2[BANK DATABASE] Initialisiere Datenbank (Original Interface)...^7")
    end
    
    -- Bank Accounts Tabelle (Original Schema)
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
    
    -- Bank Savings Tabelle (Original Schema)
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
    
    -- Bank Transactions Tabelle (Original)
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
    
    if Config.Debug then
        print("^2[BANK DATABASE] Datenbank vollständig initialisiert (Original)^7")
    end
    
    return true
end

-- ===========================
-- ACCOUNT FUNKTIONEN (ORIGINAL)
-- ===========================

-- Alle Konten eines Spielers laden (ORIGINAL funktionierendes Interface)
function Database.GetPlayerAccounts(identifier, callback)
    if Config.Debug then
        print("^3[BANK DATABASE] Lade Konten für: " .. identifier .. " (Original)^7")
    end
    
    -- ORIGINAL synchrone MySQL Query
    local result = MySQL.query.await([[
        SELECT id, player_identifier, player_name, iban, account_name, 
               balance + 0.0 as balance, account_type, 
               created_at, last_fee_payment, is_active 
        FROM bank_accounts 
        WHERE player_identifier = ? AND is_active = TRUE 
        ORDER BY created_at ASC
    ]], {identifier})
    
    if Config.Debug then
        print("^3[BANK DATABASE] " .. (result and #result or 0) .. " Konten gefunden für " .. identifier .. "^7")
    end
    
    -- Daten formatieren für Frontend (KOMPATIBEL mit beiden Schemas)
    local formattedAccounts = {}
    if result then
        for i, account in ipairs(result) do
            -- Balance sicher zu Zahl konvertieren
            local balance = tonumber(account.balance) or 0
            
            table.insert(formattedAccounts, {
                id = account.id,
                account_name = account.account_name,    -- Frontend erwartet: account_name
                iban = account.iban,                    -- Original verwendet 'iban' 
                balance = balance,
                accountType = account.account_type,
                createdAt = account.created_at,
                
                -- Zusätzliche Felder für Kompatibilität
                accountName = account.account_name,     -- Fallback
                accountNumber = account.iban,           -- Frontend compatibility
                account_id = account.id                 -- Für Transaktionen
            })
            
            if Config.Debug then
                print(string.format("^3  - Konto %d: %s (%s) - Balance: $%.2f^7", 
                    i, account.account_name, account.iban, balance))
            end
        end
    end
    
    -- Callback sofort ausführen (synchron)
    if callback then
        callback(formattedAccounts)
    end
    
    return formattedAccounts
end

-- Alle Sparbücher eines Spielers laden (ORIGINAL)
function Database.GetPlayerSavings(identifier, callback)
    if Config.Debug then
        print("^3[BANK DATABASE] Lade Sparbücher für: " .. identifier .. " (Original)^7")
    end
    
    -- ORIGINAL synchrone MySQL Query
    local result = MySQL.query.await([[
        SELECT s.*, a.account_name, a.iban as account_iban,
               s.current_amount + 0.0 as balance,
               CASE 
                   WHEN s.maturity_date <= NOW() THEN TRUE 
                   ELSE FALSE 
               END as is_ready_for_withdrawal
        FROM bank_savings s
        LEFT JOIN bank_accounts a ON s.account_iban = a.iban
        WHERE s.player_identifier = ? AND s.is_active = TRUE
        ORDER BY s.created_at ASC
    ]], {identifier})
    
    if Config.Debug then
        print("^3[BANK DATABASE] " .. (result and #result or 0) .. " Sparbücher gefunden für " .. identifier .. "^7")
    end
    
    -- Daten formatieren für Frontend
    local formattedSavings = {}
    if result then
        for i, savings in ipairs(result) do
            local balance = tonumber(savings.balance) or tonumber(savings.current_amount) or 0
            local interestRate = tonumber(savings.interest_rate) or 0.0012
            
            table.insert(formattedSavings, {
                id = savings.id,
                savings_name = savings.savings_name,
                savings_number = savings.account_iban, -- Als Nummer verwenden
                balance = balance,
                interest_rate = interestRate,
                last_interest_update = savings.created_at,
                createdAt = savings.created_at,
                
                -- Zusätzliche Felder für Kompatibilität
                savingsName = savings.savings_name,
                savingsNumber = savings.account_iban,
                interestRate = interestRate,
                savings_id = savings.id,
                is_ready_for_withdrawal = savings.is_ready_for_withdrawal
            })
            
            if Config.Debug then
                print(string.format("^3  - Sparbuch %d: %s - Balance: $%.2f (%.2f%%)^7", 
                    i, savings.savings_name, balance, interestRate * 100))
            end
        end
    end
    
    -- Callback sofort ausführen (synchron)
    if callback then
        callback(formattedSavings)
    end
    
    return formattedSavings
end

-- Neues Konto erstellen (ORIGINAL Interface)
function Database.CreateAccount(data)
    if Config.Debug then
        print("^3[BANK DATABASE] Erstelle Konto: " .. (data.accountName or "Unbekannt") .. "^7")
    end
    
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
        data.accountType or 'standard'
    })
    
    if Config.Debug then
        if insertId then
            print("^2[BANK DATABASE] Konto erfolgreich erstellt: ID " .. insertId .. "^7")
        else
            print("^1[BANK DATABASE] Fehler beim Erstellen des Kontos^7")
        end
    end
    
    return insertId
end

-- Kontostand aktualisieren (ORIGINAL)
function Database.UpdateBalance(iban, newBalance)
    if Config.Debug then
        print(string.format("^3[BANK DATABASE] Aktualisiere Kontostand: %s = $%.2f^7", iban, newBalance))
    end
    
    local affectedRows = MySQL.update.await([[
        UPDATE bank_accounts 
        SET balance = ? 
        WHERE iban = ? AND is_active = TRUE
    ]], {newBalance, iban})
    
    return affectedRows > 0
end

-- Konto via IBAN finden (ORIGINAL)
function Database.GetAccountByIBAN(iban)
    local result = MySQL.query.await([[
        SELECT * FROM bank_accounts 
        WHERE iban = ? AND is_active = TRUE 
        LIMIT 1
    ]], {iban})
    
    return result and result[1] or nil
end

-- Transaktion hinzufügen (ORIGINAL)
function Database.AddTransaction(data)
    local insertId = MySQL.insert.await([[
        INSERT INTO bank_transactions 
        (from_iban, to_iban, amount, transaction_type, description, created_at) 
        VALUES (?, ?, ?, ?, ?, NOW())
    ]], {
        data.fromIban,
        data.toIban,
        data.amount,
        data.transactionType,
        data.description
    })
    
    return insertId
end

-- Transaktions-Historie für Konto (ORIGINAL)
function Database.GetTransactionHistory(iban, limit)
    limit = limit or 50
    
    local result = MySQL.query.await([[
        SELECT * FROM bank_transactions 
        WHERE from_iban = ? OR to_iban = ? 
        ORDER BY created_at DESC 
        LIMIT ?
    ]], {iban, iban, limit})
    
    return result or {}
end

-- ===========================
-- UTILITY FUNKTIONEN
-- ===========================

-- Prüfen ob IBAN existiert
function Database.IBANExists(iban)
    local result = MySQL.query.await([[
        SELECT COUNT(*) as count FROM bank_accounts WHERE iban = ?
    ]], {iban})
    
    return result and result[1] and result[1].count > 0
end

-- Resource Start Handler
AddEventHandler('onResourceStart', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        Citizen.SetTimeout(1000, function()
            Database.Initialize()
        end)
    end
end)

-- Test Commands
RegisterCommand('db_test_original', function(source, args, rawCommand)
    if source == 0 then
        print("^1[DB TEST] Command muss von einem Spieler ausgeführt werden^7")
        return
    end
    
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then
        print("^1[DB TEST] Kein xPlayer gefunden^7")
        return
    end
    
    print("^3[DB TEST] Teste Original Database für: " .. xPlayer.identifier .. "^7")
    
    local accounts = Database.GetPlayerAccounts(xPlayer.identifier)
    print("^2[DB TEST] Original Interface: " .. #accounts .. " Konten gefunden^7")
    
    local savings = Database.GetPlayerSavings(xPlayer.identifier)
    print("^2[DB TEST] Original Interface: " .. #savings .. " Sparbücher gefunden^7")
end, false)

print("^2[BANK DATABASE] Original MySQL Interface geladen^7")