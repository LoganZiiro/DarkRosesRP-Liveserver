-- Savings Interest Module

SavingsInterest = {}

-- Zinsen für fällige Sparbücher berechnen und gutschreiben
function SavingsInterest.ProcessMatureSavings()
    local matureSavings = SavingsSystem.GetMatureSavings()
    local processedCount = 0
    
    if Config.Debug then
        print("[BANK INTEREST] Verarbeite " .. #matureSavings .. " fällige Sparbücher...")
    end
    
    for _, savings in ipairs(matureSavings) do
        local success = SavingsInterest.ProcessSingleSavings(savings)
        if success then
            processedCount = processedCount + 1
        end
        
        -- Kleine Pause zwischen Verarbeitungen
        Citizen.Wait(100)
    end
    
    if Config.Debug then
        print(string.format("[BANK INTEREST] %d Sparbücher verarbeitet", processedCount))
    end
    
    return processedCount
end

-- Einzelnes Sparbuch verarbeiten
function SavingsInterest.ProcessSingleSavings(savings)
    local interestAmount = savings.initial_amount * savings.interest_rate
    local finalAmount = savings.current_amount + interestAmount
    
    -- Sparbuch aktualisieren
    local updateSuccess = MySQL.update.await([[
        UPDATE bank_savings 
        SET current_amount = ?, is_matured = TRUE 
        WHERE id = ?
    ]], {finalAmount, savings.id})
    
    if updateSuccess > 0 then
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
            NotificationManager.Bank.SavingsMatured(xPlayer.source, savings.savings_name, interestAmount)
        end
        
        if Config.Debug then
            print(string.format("[BANK INTEREST] Sparbuch %d: %s Zinsen hinzugefügt (%s -> %s)", 
                savings.id, interestAmount, savings.current_amount, finalAmount))
        end
        
        return true
    end
    
    return false
end

-- Timer für automatische Zinsberechnung starten
function SavingsInterest.StartInterestTimer()
    if not Config.Savings.AutoProcessing then
        if Config.Debug then
            print("[BANK INTEREST] Automatische Zinsverarbeitung deaktiviert")
        end
        return
    end
    
    Citizen.CreateThread(function()
        while true do
            local currentTime = os.date("*t")
            
            -- Täglich zur konfigurierten Stunde prüfen
            if currentTime.hour == Config.Savings.ProcessingHour and currentTime.min == 0 then
                if Config.Debug then
                    print("[BANK INTEREST] Starte automatische Sparbuch-Verarbeitung...")
                end
                
                SavingsInterest.ProcessMatureSavings()
                
                -- 1 Stunde warten, um doppelte Ausführung zu vermeiden
                Citizen.Wait(3600000)
            else
                -- Jede Minute prüfen
                Citizen.Wait(60000)
            end
        end
    end)
    
    if Config.Debug then
        print(string.format("[BANK INTEREST] Automatische Zinsverarbeitung aktiviert (täglich %d:00 Uhr)", 
            Config.Savings.ProcessingHour))
    end
end

-- Zinsen für ein spezifisches Sparbuch berechnen
function SavingsInterest.CalculateInterest(savingsId)
    local savings = SavingsSystem.GetSavingsById(savingsId)
    if not savings then
        return nil, "Sparbuch nicht gefunden"
    end
    
    local interestAmount = savings.initial_amount * savings.interest_rate
    local finalAmount = savings.current_amount + interestAmount
    
    return {
        savingsId = savingsId,
        currentAmount = savings.current_amount,
        interestAmount = interestAmount,
        finalAmount = finalAmount,
        interestRate = savings.interest_rate,
        isMatured = savings.is_ready_for_withdrawal
    }
end

-- Zinsen für alle Sparbücher eines Spielers berechnen
function SavingsInterest.CalculatePlayerInterest(identifier)
    local savings = SavingsSystem.GetPlayerSavings(identifier)
    local results = {}
    
    for _, saving in ipairs(savings) do
        local calculation = SavingsInterest.CalculateInterest(saving.id)
        if calculation then
            table.insert(results, calculation)
        end
    end
    
    return results
end

-- Zinssatz-Änderungen verwalten
function SavingsInterest.UpdateInterestRate(savingsId, newRate)
    -- Nur für noch nicht fällige Sparbücher
    local savings = SavingsSystem.GetSavingsById(savingsId)
    if not savings then
        return false, "Sparbuch nicht gefunden"
    end
    
    if savings.is_matured then
        return false, "Zinssatz kann für ausgereifte Sparbücher nicht geändert werden"
    end
    
    -- Neuer Zinssatz validieren
    if newRate < 0 or newRate > 0.1 then -- Max 10%
        return false, "Ungültiger Zinssatz (0-10%)"
    end
    
    local success = MySQL.update.await([[
        UPDATE bank_savings 
        SET interest_rate = ? 
        WHERE id = ? AND is_matured = FALSE
    ]], {newRate, savingsId})
    
    if success > 0 then
        if Config.Debug then
            print(string.format("[BANK INTEREST] Zinssatz geändert für Sparbuch %d: %s -> %s", 
                savingsId, savings.interest_rate, newRate))
        end
        
        return true, "Zinssatz erfolgreich geändert"
    else
        return false, "Fehler beim Ändern des Zinssatzes"
    end
end

-- Globale Zinssatz-Anpassung (für Events/Promotions)
function SavingsInterest.AdjustGlobalInterestRates(multiplier, reason)
    local affectedRows = MySQL.update.await([[
        UPDATE bank_savings 
        SET interest_rate = interest_rate * ? 
        WHERE is_active = TRUE AND is_matured = FALSE
    ]], {multiplier})
    
    if affectedRows > 0 then
        if Config.Debug then
            print(string.format("[BANK INTEREST] Globale Zinssatz-Anpassung: %d Sparbücher betroffen (Faktor: %s, Grund: %s)", 
                affectedRows, multiplier, reason or "Unbekannt"))
        end
        
        -- Alle Online-Spieler benachrichtigen
        NotificationManager.Broadcast({
            title = "Zinssatz-Änderung",
            message = string.format("Die Zinssätze wurden angepasst. Grund: %s", reason or "Wirtschaftliche Entwicklung"),
            type = "primary",
            duration = 8000,
            icon = "fas fa-percent",
            sound = "chime.ogg"
        })
        
        return true, affectedRows
    end
    
    return false, 0
end

-- Zins-Vorschau für UI berechnen
function SavingsInterest.GetInterestPreview(amount, savingsType)
    savingsType = savingsType or "standard"
    
    local interestRate = SavingsSystem.CalculateInterestRate(amount)
    local lockPeriod = Config.Savings.LockPeriod
    
    -- Verschiedene Sparbuch-Typen unterstützen
    if Config.SavingsTypes and Config.SavingsTypes[savingsType] then
        interestRate = Config.SavingsTypes[savingsType].interestRate
        lockPeriod = Config.SavingsTypes[savingsType].lockPeriod
    end
    
    local interestAmount = amount * interestRate
    local totalAmount = amount + interestAmount
    local maturityDate = os.time() + (lockPeriod * 24 * 60 * 60)
    
    return {
        initialAmount = amount,
        interestRate = interestRate,
        interestRatePercent = interestRate * 100,
        interestAmount = interestAmount,
        totalAmount = totalAmount,
        lockPeriod = lockPeriod,
        maturityDate = os.date("%d.%m.%Y", maturityDate),
        maturityTimestamp = maturityDate,
        dailyInterest = interestAmount / lockPeriod
    }
end

-- Historische Zinssätze verfolgen (für Statistiken)
function SavingsInterest.LogInterestRateChange(oldRate, newRate, reason, affectedSavings)
    -- Für zukünftige Erweiterungen: Log-Tabelle für Zinssatz-Änderungen
    if Config.Debug then
        print(string.format("[BANK INTEREST] Zinssatz-Änderung protokolliert: %s -> %s (%s Sparbücher betroffen)", 
            oldRate, newRate, affectedSavings))
    end
end