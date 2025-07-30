-- Gebühren-System für Bank

FeesSystem = {}

-- Wöchentliche Gebühren einziehen
function FeesSystem.ProcessWeeklyFees()
    if Config.Debug then
        print("[BANK] Starte wöchentliche Gebühreneinziehung...")
    end
    
    local accountsForFees = Database.GetAccountsForFeeCollection()
    local processedCount = 0
    local errorCount = 0
    
    if Config.Debug then
        print("[BANK] Gefundene Konten für Gebühreneinzug: " .. #accountsForFees)
    end
    
    for i, account in ipairs(accountsForFees) do
        if Config.Debug then
            print(string.format("[BANK] Verarbeite Konto %d/%d: %s", i, #accountsForFees, account.iban))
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
        print(string.format("[BANK] Gebühreneinziehung abgeschlossen. Erfolg: %d, Fehler: %d", 
            processedCount, errorCount))
    end
end

-- Gebühr für einzelnes Konto einziehen
function FeesSystem.ChargeAccountFee(account)
    local weeklyFee = AccountSystem.GetWeeklyFee(account.account_type)
    
    -- Balance sicher als Zahl konvertieren
    local accountBalance = tonumber(account.balance) or 0
    
    if Config.Debug then
        print(string.format("[BANK] Konto %s: Balance=%s (Type: %s), Gebühr=%s", 
            account.iban, tostring(accountBalance), type(accountBalance), weeklyFee))
    end
    
    if accountBalance >= weeklyFee then
        -- Genügend Geld vorhanden - Gebühr abziehen
        local newBalance = accountBalance - weeklyFee
        
        if Database.UpdateBalance(account.iban, newBalance) then
            -- Gebühren-Zahlung aktualisieren
            Database.UpdateFeePayment(account.iban)
            
            -- Transaktion protokollieren
            Database.AddTransaction({
                fromIban = account.iban,
                toIban = nil,
                amount = weeklyFee,
                transactionType = "fee",
                description = "Wöchentliche Kontoführungsgebühr"
            })
            
            -- Spieler benachrichtigen (falls online)
            local xPlayer = ESX.GetPlayerFromIdentifier(account.player_identifier)
            if xPlayer then
                TriggerClientEvent('DarkRoses_Notify:Notify', xPlayer.source, 
                    "Bank", 
                    string.format("Wöchentliche Gebühr abgebucht: %s%d (IBAN: %s)", 
                        Config.Currency, weeklyFee, account.iban), 
                    "warning", 
                    8000, 
                    "fas fa-university", 
                    "warning.ogg"
                )
            end
            
            if Config.Debug then
                print(string.format("[BANK] Gebühr abgebucht: %s - %s%d (Neuer Saldo: %s)", 
                    account.iban, Config.Currency, weeklyFee, newBalance))
            end
            
            return true
        end
    else
        -- Nicht genügend Geld - Kulanzzeit prüfen
        local hoursSinceLastPayment = FeesSystem.GetHoursSinceLastPayment(account.last_fee_payment)
        local totalGracePeriod = (7 * 24 + Config.Fees.GracePeriod) -- 7 Tage + 6 Tage Kulanz = 13 Tage total
        
        if Config.Debug then
            print(string.format("[BANK] Konto %s: %d Stunden seit letzter Zahlung, Kulanzzeit: %d Stunden", 
                account.iban, hoursSinceLastPayment, totalGracePeriod))
        end
        
        if hoursSinceLastPayment >= totalGracePeriod then
            -- Kulanzzeit von 6 Tagen abgelaufen - Konto schließen
            if Config.Fees.AutoCloseAccount then
                FeesSystem.CloseAccountForNonPayment(account)
                
                if Config.Debug then
                    print(string.format("[BANK] Konto %s nach %d Stunden geschlossen (Kulanzzeit überschritten)", 
                        account.iban, hoursSinceLastPayment))
                end
            end
        else
            -- Noch in Kulanzzeit - Warnung senden
            local xPlayer = ESX.GetPlayerFromIdentifier(account.player_identifier)
            if xPlayer then
                local remainingHours = totalGracePeriod - hoursSinceLastPayment
                local remainingDays = math.ceil(remainingHours / 24)
                
                TriggerClientEvent('DarkRoses_Notify:Notify', xPlayer.source, 
                    "Bank - Mahnung", 
                    string.format("Konto %s: Gebühren überfällig! Konto wird in %d Tag(en) geschlossen.", 
                        account.iban, remainingDays), 
                    "error", 
                    10000, 
                    "fas fa-exclamation-triangle", 
                    "error.ogg"
                )
                
                if Config.Debug then
                    print(string.format("[BANK] Mahnung gesendet für %s: %d Tage verbleibend", 
                        account.iban, remainingDays))
                end
            end
        end
        
        if Config.Debug then
            print(string.format("[BANK] Unzureichende Deckung für Gebühren: %s (Saldo: %s%s, Benötigt: %s%d)", 
                account.iban, Config.Currency, accountBalance, Config.Currency, weeklyFee))
        end
    end
    
    return false
end

-- Konto wegen Zahlungsausfall schließen
function FeesSystem.CloseAccountForNonPayment(account)
    MySQL.update.await([[
        UPDATE bank_accounts 
        SET is_active = FALSE 
        WHERE iban = ?
    ]], {account.iban})
    
    -- Transaktion protokollieren
    Database.AddTransaction({
        fromIban = account.iban,
        toIban = nil,
        amount = 0,
        transactionType = "fee",
        description = "Konto geschlossen wegen unbezahlter Gebühren"
    })
    
    -- Spieler benachrichtigen
    local xPlayer = ESX.GetPlayerFromIdentifier(account.player_identifier)
    if xPlayer then
        TriggerClientEvent('DarkRoses_Notify:Notify', xPlayer.source, 
            "Bank", 
            string.format("Konto %s wurde wegen unbezahlter Gebühren geschlossen!", account.iban), 
            "error", 
            10000, 
            "fas fa-ban", 
            "error.ogg"
        )
    end
    
    if Config.Debug then
        print(string.format("[BANK] Konto geschlossen: %s (Zahlungsausfall)", account.iban))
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

-- Timer für wöchentliche Gebühren
if Config.Fees.WeeklyCollection then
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
end

-- Manual Gebühreneinziehung (für Admins)
RegisterCommand('bank:collectfees', function(source, args, rawCommand)
    -- Nur für Admins (du kannst hier deine Admin-Prüfung einfügen)
    if source == 0 or IsPlayerAceAllowed(source, "bank.admin") then
        FeesSystem.ProcessWeeklyFees()
        
        if source ~= 0 then
            TriggerClientEvent('DarkRoses_Notify:Notify', source, 
                "Bank Admin", 
                "Gebühreneinziehung manuell gestartet", 
                "success", 
                5000, 
                "fas fa-user-shield", 
                "chime.ogg"
            )
        else
            print("[BANK] Manuelle Gebühreneinziehung gestartet")
        end
    end
end, false)

-- TEST: Gebühren-Datum zurücksetzen (nur für Debug)
RegisterCommand('bank:testfees', function(source, args, rawCommand)
    if source == 0 or IsPlayerAceAllowed(source, "bank.admin") then
        MySQL.update.await([[
            UPDATE bank_accounts 
            SET last_fee_payment = DATE_SUB(NOW(), INTERVAL 8 DAY) 
            WHERE is_active = TRUE
        ]])
        
        if source ~= 0 then
            TriggerClientEvent('DarkRoses_Notify:Notify', source, 
                "Bank Admin", 
                "Alle Konten auf 8 Tage alte Gebühren-Zahlung gesetzt", 
                "warning", 
                5000, 
                "fas fa-user-shield", 
                "warning.ogg"
            )
        else
            print("[BANK TEST] Alle Konten auf 8 Tage alte Gebühren-Zahlung gesetzt")
        end
    end
end, false)