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

    -- SPARBUCH TABELLE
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
        print("[BANK] Alle Datenbank-Tabellen erstellt/überprüft (inkl. Sparbücher)")
    end
end

-- Spieler-Konten laden
function Database.GetPlayerAccounts(identifier)
    local result = MySQL.query.await([[
        SELECT id, player_identifier, player_name, iban, account_name, 
               balance + 0.0 as balance, account_type, 
               created_at, last_fee_payment, is_active 
        FROM bank_accounts 
        WHERE player_identifier = ? AND is_active = TRUE 
        ORDER BY created_at ASC
    ]], {identifier})
    
    -- Debug Output und Balance zu Zahl konvertieren
    if result then
        for i, account in ipairs(result) do
            account.balance = tonumber(account.balance) or 0
            if Config.Debug then
                print(string.format("[BANK DB] Account %d: Balance=%s (Type: %s)", 
                    i, tostring(account.balance), type(account.balance)))
            end
        end
    end
    
    return result or {}
end

-- Neues Konto erstellen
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

-- Konto-Balance aktualisieren
function Database.UpdateBalance(iban, newBalance)
    local affectedRows = MySQL.update.await([[
        UPDATE bank_accounts 
        SET balance = ? 
        WHERE iban = ? AND is_active = TRUE
    ]], {newBalance, iban})
    
    return affectedRows > 0
end

-- Konto via IBAN finden
function Database.GetAccountByIBAN(iban)
    local result = MySQL.query.await([[
        SELECT * FROM bank_accounts 
        WHERE iban = ? AND is_active = TRUE 
        LIMIT 1
    ]], {iban})
    
    return result[1] or nil
end

-- Transaktion hinzufügen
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

-- Transaktions-Historie für Konto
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

-- Letzte IBAN-Nummer abrufen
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

-- IBAN-Nummer aktualisieren
function Database.UpdateLastIBANNumber(number)
    MySQL.update.await([[
        UPDATE bank_settings 
        SET setting_value = ?, updated_at = NOW() 
        WHERE setting_key = 'last_iban_number'
    ]], {tostring(number)})
end

-- Gebühren-Zahlung aktualisieren
function Database.UpdateFeePayment(iban)
    MySQL.update.await([[
        UPDATE bank_accounts 
        SET last_fee_payment = NOW() 
        WHERE iban = ?
    ]], {iban})
end

-- Konten für Gebühren-Einzug finden
function Database.GetAccountsForFeeCollection()
    local result = MySQL.query.await([[
        SELECT *, 
               balance + 0.0 as balance,
               DATEDIFF(NOW(), last_fee_payment) as days_since_payment,
               TIMESTAMPDIFF(HOUR, last_fee_payment, NOW()) as hours_since_payment
        FROM bank_accounts 
        WHERE is_active = TRUE 
        AND DATEDIFF(NOW(), last_fee_payment) >= 7
    ]])
    
    -- Balance zu Zahlen konvertieren (sicher sein)
    if result then
        for i, account in ipairs(result) do
            account.balance = tonumber(account.balance) or 0
        end
    end
    
    if Config.Debug then
        print("[BANK DB] Gebühren-Abfrage: " .. (result and #result or 0) .. " Konten gefunden")
        if result and #result > 0 then
            for i, account in ipairs(result) do
                print(string.format("  Konto %s: %d Tage seit letzter Zahlung, Balance: %s (Type: %s)", 
                    account.iban, account.days_since_payment, tostring(account.balance), type(account.balance)))
            end
        else
            -- Alle Konten anzeigen für Debug
            local allAccounts = MySQL.query.await([[
                SELECT iban, last_fee_payment, balance + 0.0 as balance,
                       DATEDIFF(NOW(), last_fee_payment) as days_since_payment,
                       is_active
                FROM bank_accounts 
                ORDER BY created_at ASC
            ]])
            
            print("[BANK DB] Alle Konten (Debug):")
            if allAccounts then
                for i, account in ipairs(allAccounts) do
                    print(string.format("  %s: %s Tage seit Zahlung, Balance: %s, Aktiv: %s, Letzte Zahlung: %s", 
                        account.iban, account.days_since_payment, tostring(account.balance), 
                        tostring(account.is_active == 1), account.last_fee_payment))
                end
            end
        end
    end
    
    return result or {}
end

-- ===== SPARBUCH FUNKTIONEN =====

-- Sparbuch erstellen
function Database.CreateSavingsAccount(data)
    local insertId = MySQL.insert.await([[
        INSERT INTO bank_savings 
        (account_iban, player_identifier, player_name, savings_name, initial_amount, current_amount, interest_rate, created_at, maturity_date, is_active) 
        VALUES (?, ?, ?, ?, ?, ?, ?, NOW(), DATE_ADD(NOW(), INTERVAL 30 DAY), TRUE)
    ]], {
        data.accountIban,
        data.playerIdentifier,
        data.playerName,
        data.savingsName,
        data.amount,
        data.amount,
        data.interestRate or 0.0012
    })
    
    return insertId
end

-- Alle Sparbücher eines Spielers laden
function Database.GetPlayerSavings(identifier)
    local result = MySQL.query.await([[
        SELECT s.*, a.account_name,
               s.current_amount + 0.0 as current_amount,
               s.initial_amount + 0.0 as initial_amount,
               DATEDIFF(s.maturity_date, NOW()) as days_remaining,
               CASE 
                   WHEN NOW() >= s.maturity_date THEN 1
                   ELSE 0
               END as is_ready_for_withdrawal
        FROM bank_savings s
        LEFT JOIN bank_accounts a ON s.account_iban = a.iban
        WHERE s.player_identifier = ? AND s.is_active = TRUE
        ORDER BY s.created_at DESC
    ]], {identifier})
    
    -- Balance zu Zahlen konvertieren und Boolean-Konvertierung
    if result then
        for i, savings in ipairs(result) do
            savings.current_amount = tonumber(savings.current_amount) or 0
            savings.initial_amount = tonumber(savings.initial_amount) or 0
            savings.interest_rate = tonumber(savings.interest_rate) or 0
            
            -- WICHTIG: Boolean-Konvertierung für is_ready_for_withdrawal
            savings.is_ready_for_withdrawal = (savings.is_ready_for_withdrawal == 1)
            
            if Config.Debug then
                print(string.format("[BANK DB] PlayerSavings: ID=%d, Days_remaining=%s, Is_ready=%s", 
                    savings.id, tostring(savings.days_remaining), tostring(savings.is_ready_for_withdrawal)))
            end
        end
    end
    
    return result or {}
end

-- Sparbuch via ID finden
function Database.GetSavingsById(savingsId)
    local result = MySQL.query.await([[
        SELECT s.*, a.account_name,
               s.current_amount + 0.0 as current_amount,
               s.initial_amount + 0.0 as initial_amount,
               DATEDIFF(s.maturity_date, NOW()) as days_remaining,
               CASE 
                   WHEN NOW() >= s.maturity_date THEN 1
                   ELSE 0
               END as is_ready_for_withdrawal
        FROM bank_savings s
        LEFT JOIN bank_accounts a ON s.account_iban = a.iban
        WHERE s.id = ? AND s.is_active = TRUE
        LIMIT 1
    ]], {savingsId})
    
    if result[1] then
        result[1].current_amount = tonumber(result[1].current_amount) or 0
        result[1].initial_amount = tonumber(result[1].initial_amount) or 0
        result[1].interest_rate = tonumber(result[1].interest_rate) or 0
        
        -- WICHTIG: Boolean-Konvertierung für is_ready_for_withdrawal
        result[1].is_ready_for_withdrawal = (result[1].is_ready_for_withdrawal == 1)
        
        if Config.Debug then
            print(string.format("[BANK DB] GetSavingsById: ID=%d, Days_remaining=%s, Is_ready=%s", 
                result[1].id, tostring(result[1].days_remaining), tostring(result[1].is_ready_for_withdrawal)))
        end
    end
    
    return result[1] or nil
end

-- Fällige Sparbücher finden (für automatische Zinsberechnung)
function Database.GetMatureSavings()
    local result = MySQL.query.await([[
        SELECT s.*, 
               s.current_amount + 0.0 as current_amount,
               s.initial_amount + 0.0 as initial_amount
        FROM bank_savings s
        WHERE s.is_active = TRUE 
        AND s.is_matured = FALSE
        AND NOW() >= s.maturity_date
    ]])
    
    -- Balance zu Zahlen konvertieren
    if result then
        for i, savings in ipairs(result) do
            savings.current_amount = tonumber(savings.current_amount) or 0
            savings.initial_amount = tonumber(savings.initial_amount) or 0
            savings.interest_rate = tonumber(savings.interest_rate) or 0
        end
    end
    
    return result or {}
end

-- Zinsen für fällige Sparbücher berechnen
function Database.ProcessMatureSavings()
    local matureSavings = Database.GetMatureSavings()
    local processedCount = 0
    
    if Config.Debug then
        print("[BANK] Verarbeite " .. #matureSavings .. " fällige Sparbücher...")
    end
    
    for _, savings in ipairs(matureSavings) do
        local interestAmount = savings.initial_amount * savings.interest_rate
        local finalAmount = savings.current_amount + interestAmount
        
        -- Sparbuch aktualisieren
        MySQL.update.await([[
            UPDATE bank_savings 
            SET current_amount = ?, is_matured = TRUE 
            WHERE id = ?
        ]], {finalAmount, savings.id})
        
        -- Transaktion protokollieren
        Database.AddTransaction({
            fromIban = nil,
            toIban = savings.account_iban,
            amount = interestAmount,
            transactionType = "interest",
            description = string.format("Sparbuch-Zinsen (%s) - %s", savings.savings_name, os.date("%d.%m.%Y"))
        })
        
        -- Spieler benachrichtigen (falls online)
        local xPlayer = ESX.GetPlayerFromIdentifier(savings.player_identifier)
        if xPlayer then
            TriggerClientEvent('DarkRoses_Notify:Notify', xPlayer.source, 
                "Sparbuch fällig", 
                string.format("Ihr Sparbuch '%s' ist fällig! Zinsen: %s%s", 
                    savings.savings_name, Config.Currency, math.floor(interestAmount * 100) / 100), 
                "success", 
                8000, 
                "fas fa-piggy-bank", 
                "chime.ogg"
            )
        end
        
        processedCount = processedCount + 1
        
        if Config.Debug then
            print(string.format("[BANK] Sparbuch %d: %s Zinsen hinzugefügt (%s -> %s)", 
                savings.id, interestAmount, savings.current_amount, finalAmount))
        end
    end
    
    if Config.Debug then
        print(string.format("[BANK] %d Sparbücher verarbeitet", processedCount))
    end
    
    return processedCount
end