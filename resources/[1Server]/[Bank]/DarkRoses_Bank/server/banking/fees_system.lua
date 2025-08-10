-- Fees System Module

FeesSystem = {}

-- Wöchentliche Gebühren einziehen
function FeesSystem.ProcessWeeklyFees()
    if Config.Debug then
        print("[BANK FEES] Starte wöchentliche Gebühreneinziehung...")
    end
    
    local accountsForFees = FeesSystem.GetAccountsForFeeCollection()
    local processedCount = 0
    local errorCount = 0
    
    if Config.Debug then
        print("[BANK FEES] Gefundene Konten für Gebühreneinzug: " .. #accountsForFees)
    end
    
    for i, account in ipairs(accountsForFees) do
        if Config.Debug then
            print(string.format("[BANK FEES] Verarbeite Konto %d/%d: %s", i, #accountsForFees, account.iban))
        end
        
        local success = FeesSystem.ChargeAccountFee(account)
        if success then
            processedCount = processedCount + 1
        else
            errorCount = errorCount + 1
        end
        
        -- Kleine Pause zwischen Transaktionen
        Citizen.Wait(100)
    end
    
    if Config.Debug then
        print(string.format("[BANK FEES] Gebühreneinziehung abgeschlossen. Erfolg: %d, Fehler: %d", 
            processedCount, errorCount))
    end
    
    return processedCount, errorCount
end

-- Gebühr für einzelnes Konto einziehen
function FeesSystem.ChargeAccountFee(account)
    local weeklyFee = AccountSystem.GetWeeklyFee(account.account_type)
    
    -- Balance sicher als Zahl konvertieren
    local accountBalance = Database.SafeGetBalance(account)
    
    if Config.Debug then
        print(string.format("[BANK FEES] Konto %s: Balance=%s, Gebühr=%s", 
            account.iban, tostring(accountBalance), weeklyFee))
    end
    
    if accountBalance >= weeklyFee then
        -- Genügend Geld vorhanden - Gebühr abziehen
        local newBalance = accountBalance - weeklyFee
        
        if Database.UpdateBalance(account.iban, newBalance) then
            -- Gebühren-Zahlung aktualisieren
            FeesSystem.UpdateFeePayment(account.iban)
            
            -- Transaktion protokollieren
            TransactionManager.AddTransaction({
                fromIban = account.iban,
                toIban = nil,
                amount = weeklyFee,
                transactionType = "fee",
                description = "Wöchentliche Kontoführungsgebühr"
            })
            
            -- Spieler benachrichtigen (falls online)
            local xPlayer = ESX.GetPlayerFromIdentifier(account.player_identifier)
            if xPlayer then
                NotificationManager.Bank.FeeCharged(xPlayer.source, weeklyFee, account.account_name)
            end
            
            if Config.Debug then
                print(string.format("[BANK FEES] Gebühr abgebucht: %s - %s%d (Neuer Saldo: %s)", 
                    account.iban, Config.Currency, weeklyFee, newBalance))
            end
            
            return true
        end
    else
        -- Nicht genügend Geld - Kulanzzeit prüfen
        local hoursSinceLastPayment = FeesSystem.GetHoursSinceLastPayment(account.last_fee_payment)
        local totalGracePeriod = (7 * 24 + Config.Fees.GracePeriod) -- 7 Tage + Kulanzzeit
        
        if Config.Debug then
            print(string.format("[BANK FEES] Konto %s: %d Stunden seit letzter Zahlung, Kulanzzeit: %d Stunden", 
                account.iban, hoursSinceLastPayment, totalGracePeriod))
        end
        
        if hoursSinceLastPayment >= totalGracePeriod then
            -- Kulanzzeit abgelaufen - Konto schließen
            if Config.Fees.AutoCloseAccount then
                FeesSystem.CloseAccountForNonPayment(account)
                
                if Config.Debug then
                    print(string.format("[BANK FEES] Konto %s nach %d Stunden geschlossen (Kulanzzeit überschritten)", 
                        account.iban, hoursSinceLastPayment))
                end
            end
        else
            -- Noch in Kulanzzeit - Warnung senden
            local xPlayer = ESX.GetPlayerFromIdentifier(account.player_identifier)
            if xPlayer then
                local remainingHours = totalGracePeriod - hoursSinceLastPayment
                local remainingDays = math.ceil(remainingHours / 24)
                
                NotificationManager.Bank.AccountClosureWarning(xPlayer.source, remainingDays, account.account_name)
                
                if Config.Debug then
                    print(string.format("[BANK FEES] Mahnung gesendet für %s: %d Tage verbleibend", 
                        account.iban, remainingDays))
                end
            end
        end
        
        if Config.Debug then
            print(string.format("[BANK FEES] Unzureichende Deckung für Gebühren: %s (Saldo: %s%s, Benötigt: %s%d)", 
                account.iban, Config.Currency, accountBalance, Config.Currency, weeklyFee))
        end
    end
    
    return false
end

-- Konto wegen Zahlungsausfall schließen
function FeesSystem.CloseAccountForNonPayment(account)
    AccountManagement.DeactivateAccount(account.iban, "Konto geschlossen wegen unbezahlter Gebühren")
    
    -- Spieler benachrichtigen
    local xPlayer = ESX.GetPlayerFromIdentifier(account.player_identifier)
    if xPlayer then
        NotificationManager.Bank.AccountClosed(xPlayer.source, account.account_name)
    end
    
    if Config.Debug then
        print(string.format("[BANK FEES] Konto geschlossen: %s (Zahlungsausfall)", account.iban))
    end
end

-- Stunden seit letzter Zahlung berechnen
function FeesSystem.GetHoursSinceLastPayment(lastPaymentDate)
    local currentTime = os.time()
    local lastPaymentTime = FeesSystem.ParseMySQLDateTime(lastPaymentDate)
    local diffSeconds = currentTime - lastPaymentTime
    return math.floor(diffSeconds / 3600) -- Stunden
end

-- MySQL DateTime zu Timestamp konvertieren
function FeesSystem.ParseMySQLDateTime(mysqlDateTime)
    -- Format: YYYY-MM-DD HH:MM:SS
    local year, month, day, hour, min, sec = mysqlDateTime:match("(%d+)-(%d+)-(%d+) (%d+):(%d+):(%d+)")
    return os.time({
        year = tonumber(year),
        month = tonumber(month),
        day = tonumber(day),
        hour = tonumber(hour),
        min = tonumber(min),
        sec = tonumber(sec)
    })
end

-- Gebühren-Zahlung aktualisieren
function FeesSystem.UpdateFeePayment(iban)
    MySQL.update.await([[
        UPDATE bank_accounts 
        SET last_fee_payment = NOW() 
        WHERE iban = ?
    ]], {iban})
end

-- Konten für Gebühren-Einzug finden
function FeesSystem.GetAccountsForFeeCollection()
    local result = MySQL.query.await([[
        SELECT *, 
               balance + 0.0 as balance,
               DATEDIFF(NOW(), last_fee_payment) as days_since_payment,
               TIMESTAMPDIFF(HOUR, last_fee_payment, NOW()) as hours_since_payment
        FROM bank_accounts 
        WHERE is_active = TRUE 
        AND DATEDIFF(NOW(), last_fee_payment) >= 7
    ]])
    
    -- Balance zu Zahlen konvertieren
    if result then
        for i, account in ipairs(result) do
            account.balance = tonumber(account.balance) or 0
        end
    end
    
    if Config.Debug then
        print("[BANK FEES] Gebühren-Abfrage: " .. (result and #result or 0) .. " Konten gefunden")
    end
    
    return result or {}
end

-- Timer für wöchentliche Gebühren starten
function FeesSystem.StartFeesTimer()
    if not Config.Fees.WeeklyCollection then
        if Config.Debug then
            print("[BANK FEES] Wöchentliche Gebühreneinziehung deaktiviert")
        end
        return
    end
    
    Citizen.CreateThread(function()
        while true do
            local currentTime = os.date("*t")
            
            -- Prüfen ob es Zeit für Gebühreneinziehung ist
            if currentTime.wday == Config.Fees.CollectionDay and 
               currentTime.hour == Config.Fees.CollectionHour then
                
                FeesSystem.ProcessWeeklyFees()
                
                -- 1 Stunde warten, um doppelte Ausführung zu vermeiden
                Citizen.Wait(3600000) -- 1 Stunde in Millisekunden
            else
                -- Jede Minute prüfen
                Citizen.Wait(60000)
            end
        end
    end)
    
    if Config.Debug then
        print(string.format("[BANK FEES] Wöchentliche Gebühreneinziehung aktiviert (Tag %d, %d:00 Uhr)", 
            Config.Fees.CollectionDay, Config.Fees.CollectionHour))
    end
end

-- Gebühren-Statistiken abrufen
function FeesSystem.GetFeeStatistics()
    local stats = MySQL.query.await([[
        SELECT 
            account_type,
            COUNT(*) as account_count,
            SUM(CASE WHEN DATEDIFF(NOW(), last_fee_payment) >= 7 THEN 1 ELSE 0 END) as overdue_count,
            SUM(CASE WHEN DATEDIFF(NOW(), last_fee_payment) >= 14 THEN 1 ELSE 0 END) as critical_count
        FROM bank_accounts 
        WHERE is_active = TRUE
        GROUP BY account_type
    ]])
    
    local result = {
        total_accounts = 0,
        total_overdue = 0,
        total_critical = 0,
        by_type = {}
    }
    
    if stats then
        for _, stat in ipairs(stats) do
            result.total_accounts = result.total_accounts + stat.account_count
            result.total_overdue = result.total_overdue + stat.overdue_count
            result.total_critical = result.total_critical + stat.critical_count
            
            result.by_type[stat.account_type] = {
                account_count = stat.account_count,
                overdue_count = stat.overdue_count,
                critical_count = stat.critical_count,
                weekly_fee = AccountSystem.GetWeeklyFee(stat.account_type)
            }
        end
    end
    
    return result
end

-- Gebühren für ein Konto erlassen (Admin-Funktion)
function FeesSystem.WaiveFees(iban, reason)
    local success = MySQL.update.await([[
        UPDATE bank_accounts 
        SET last_fee_payment = NOW() 
        WHERE iban = ? AND is_active = TRUE
    ]], {iban})
    
    if success > 0 then
        -- Transaktion protokollieren
        TransactionManager.AddTransaction({
            fromIban = nil,
            toIban = iban,
            amount = 0,
            transactionType = "fee",
            description = string.format("Gebühren erlassen: %s", reason or "Admin-Aktion")
        })
        
        if Config.Debug then
            print(string.format("[BANK FEES] Gebühren erlassen für %s: %s", iban, reason or "Unbekannt"))
        end
        
        return true
    end
    
    return false
end

-- Gebühren-Erinnerungen senden
function FeesSystem.SendFeeReminders()
    local result = MySQL.query.await([[
        SELECT *, DATEDIFF(NOW(), last_fee_payment) as days_since_payment
        FROM bank_accounts 
        WHERE is_active = TRUE 
        AND DATEDIFF(NOW(), last_fee_payment) >= 5
        AND DATEDIFF(NOW(), last_fee_payment) < 7
    ]])
    
    local reminderCount = 0
    
    if result then
        for _, account in ipairs(result) do
            local xPlayer = ESX.GetPlayerFromIdentifier(account.player_identifier)
            if xPlayer then
                local daysLeft = 7 - account.days_since_payment
                
                NotificationManager.Send(xPlayer.source, {
                    title = "Gebühren-Erinnerung",
                    message = string.format("Kontogebühren werden in %d Tag(en) fällig (%s)", 
                        daysLeft, account.account_name),
                    type = "warning",
                    duration = 8000,
                    icon = "fas fa-exclamation-triangle",
                    sound = "warning.ogg"
                })
                
                reminderCount = reminderCount + 1
            end
        end
    end
    
    if Config.Debug and reminderCount > 0 then
        print(string.format("[BANK FEES] %d Gebühren-Erinnerungen gesendet", reminderCount))
    end
    
    return reminderCount
end