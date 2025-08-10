-- Savings System Core Module

SavingsSystem = {}

-- Database Operations für Sparbücher
function SavingsSystem.CreateSavingsAccount(data)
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
        data.interestRate or Config.Savings.InterestRate
    })
    
    return insertId
end

-- Alle Sparbücher eines Spielers laden
function SavingsSystem.GetPlayerSavings(identifier)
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
    
    -- Daten aufbereiten
    if result then
        for i, savings in ipairs(result) do
            savings.current_amount = tonumber(savings.current_amount) or 0
            savings.initial_amount = tonumber(savings.initial_amount) or 0
            savings.interest_rate = tonumber(savings.interest_rate) or 0
            
            -- Boolean-Konvertierung
            savings.is_ready_for_withdrawal = (savings.is_ready_for_withdrawal == 1)
            
            -- Zusätzliche Berechnungen
            savings = SavingsSystem.EnrichSavingsData(savings)
        end
    end
    
    return result or {}
end

-- Sparbuch via ID finden
function SavingsSystem.GetSavingsById(savingsId)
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
    ]], {savingsId})
    
    if result and result[1] then
        local savings = result[1]
        savings.current_amount = tonumber(savings.current_amount) or 0
        savings.initial_amount = tonumber(savings.initial_amount) or 0
        savings.interest_rate = tonumber(savings.interest_rate) or 0
        savings.is_ready_for_withdrawal = (savings.is_ready_for_withdrawal == 1)
        
        return SavingsSystem.EnrichSavingsData(savings)
    end
    
    return nil
end

-- Sparbuch-Daten anreichern
function SavingsSystem.EnrichSavingsData(savings)
    if not savings then return nil end
    
    -- Zusätzliche Berechnungen
    local currentDate = os.time()
    local maturityTimestamp = savings.maturity_date and os.time{
        year = tonumber(string.sub(savings.maturity_date, 1, 4)),
        month = tonumber(string.sub(savings.maturity_date, 6, 7)),
        day = tonumber(string.sub(savings.maturity_date, 9, 10))
    } or currentDate
    
    savings.days_remaining = math.max(0, math.ceil((maturityTimestamp - currentDate) / 86400))
    savings.expected_interest = savings.initial_amount * savings.interest_rate
    savings.expected_final_amount = savings.initial_amount + savings.expected_interest
    
    return savings
end

-- Sparbuch abheben/auflösen
function SavingsSystem.WithdrawSavings(source, savingsId)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false, "Spieler nicht gefunden" end
    
    local identifier = xPlayer.getIdentifier()
    local savings = SavingsSystem.GetSavingsById(savingsId)
    
    if not savings then
        return false, "Sparbuch nicht gefunden"
    end
    
    if savings.player_identifier ~= identifier then
        return false, "Kein Zugriff auf dieses Sparbuch"
    end
    
    -- Prüfen ob Sparbuch bereits aufgelöst
    if not savings.is_active then
        return false, "Sparbuch ist bereits aufgelöst"
    end
    
    -- Berechnung der Auszahlung
    local isMatured = savings.is_ready_for_withdrawal
    local interestEarned = 0
    local finalAmount = savings.current_amount
    
    if isMatured then
        interestEarned = savings.initial_amount * savings.interest_rate
        finalAmount = savings.current_amount + interestEarned
    end
    
    -- Sparbuch deaktivieren
    local deactivated = MySQL.update.await([[
        UPDATE bank_savings 
        SET is_active = FALSE, withdrawn_at = NOW(), current_amount = ?
        WHERE id = ? AND is_active = TRUE
    ]], {finalAmount, savingsId})
    
    if deactivated == 0 then
        return false, "Fehler beim Auflösen des Sparbuchs"
    end
    
    -- Geld aufs ursprüngliche Konto zurück
    local account = Database.GetAccountByIBAN(savings.account_iban)
    if account then
        local currentBalance = Database.SafeGetBalance(account)
        local newBalance = currentBalance + finalAmount
        
        if Database.UpdateBalance(savings.account_iban, newBalance) then
            -- Transaktion protokollieren
            local description
            if isMatured then
                description = string.format("Sparbuch aufgelöst mit Zinsen: %s (Zinsen: %s%s)", 
                    savings.savings_name, Config.Currency, math.floor(interestEarned * 100) / 100)
            else
                description = string.format("Sparbuch vorzeitig aufgelöst: %s (keine Zinsen)", 
                    savings.savings_name)
            end
            
            TransactionManager.AddTransaction({
                fromIban = nil,
                toIban = savings.account_iban,
                amount = finalAmount,
                transactionType = "deposit",
                description = description
            })
            
            if Config.Debug then
                print(string.format("[BANK SAVINGS] Sparbuch abgehoben: ID=%d, Betrag=%s, Zinsen=%s, Fällig=%s", 
                    savingsId, finalAmount, interestEarned, tostring(isMatured)))
            end
            
            return true, "Sparbuch erfolgreich aufgelöst", {
                finalAmount = finalAmount,
                initialAmount = savings.initial_amount,
                interestEarned = interestEarned,
                wasMatured = isMatured,
                accountIban = savings.account_iban
            }
        else
            -- Rollback: Sparbuch wieder aktivieren
            MySQL.update.await([[
                UPDATE bank_savings 
                SET is_active = TRUE, withdrawn_at = NULL 
                WHERE id = ?
            ]], {savingsId})
            return false, "Fehler beim Übertragen des Geldes"
        end
    else
        -- Rollback: Sparbuch wieder aktivieren
        MySQL.update.await([[
            UPDATE bank_savings 
            SET is_active = TRUE, withdrawn_at = NULL 
            WHERE id = ?
        ]], {savingsId})
        return false, "Ursprüngliches Konto nicht mehr vorhanden"
    end
end

-- Sparbuch-Info für Admin/Debug
function SavingsSystem.GetSavingsInfo(savingsId)
    return SavingsSystem.GetSavingsById(savingsId)
end

-- Fällige Sparbücher finden
function SavingsSystem.GetMatureSavings()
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
function SavingsSystem.ProcessMatureSavings()
    local matureSavings = SavingsSystem.GetMatureSavings()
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
        TransactionManager.AddTransaction({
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

-- Player Savings Statistiken
function SavingsSystem.GetPlayerSavingsStats(identifier)
    local result = MySQL.query.await([[
        SELECT 
            COUNT(*) as total_savings,
            COALESCE(SUM(initial_amount), 0) + 0.0 as total_invested,
            COALESCE(SUM(current_amount), 0) + 0.0 as total_current_value,
            COUNT(CASE WHEN is_matured = TRUE THEN 1 END) as matured_count,
            COUNT(CASE WHEN NOW() >= maturity_date AND is_active = TRUE THEN 1 END) as ready_count
        FROM bank_savings 
        WHERE player_identifier = ? 
        AND is_active = TRUE
    ]], {identifier})
    
    if result[1] then
        local stats = result[1]
        stats.total_interest_earned = (stats.total_current_value or 0) - (stats.total_invested or 0)
        stats.active_count = (stats.total_savings or 0) - (stats.matured_count or 0)
        
        return stats
    end
    
    return {
        total_savings = 0,
        total_invested = 0,
        total_current_value = 0,
        total_interest_earned = 0,
        matured_count = 0,
        ready_count = 0,
        active_count = 0
    }
end