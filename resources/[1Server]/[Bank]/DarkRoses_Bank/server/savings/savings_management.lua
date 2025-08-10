-- Savings Management Module

SavingsManagement = {}

-- Event Handler für Sparbücher laden
function SavingsManagement.HandleRequestSavings()
    local source = source
    local savings = SavingsManagement.GetPlayerSavings(source)
    
    if Config.Debug then
        print("[BANK SAVINGS] Sende Sparbücher an Client:")
        for i, saving in ipairs(savings) do
            print(string.format("  Sparbuch %d: Name=%s, Betrag=%s, Fällig=%s", 
                i, saving.savings_name, tostring(saving.current_amount), tostring(saving.is_ready_for_withdrawal)))
        end
    end
    
    TriggerClientEvent('bank:receiveSavings', source, savings)
end

-- Alle Sparbücher eines Spielers laden
function SavingsManagement.GetPlayerSavings(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return {} end
    
    local identifier = xPlayer.getIdentifier()
    local savings = SavingsSystem.GetPlayerSavings(identifier)
    
    return savings
end

-- Sparbuch auflösen/abheben
function SavingsManagement.WithdrawSavings(source, savingsId)
    if Config.Debug then
        print("[BANK SAVINGS] Sparbuch-Abhebung angefordert: ID=" .. tostring(savingsId))
    end
    
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false, "Spieler nicht gefunden" end
    
    local identifier = xPlayer.getIdentifier()
    
    -- Sparbuch laden
    local savings = SavingsSystem.GetSavingsById(savingsId)
    if not savings then
        return false, "Sparbuch nicht gefunden"
    end
    
    -- Berechtigung prüfen
    if savings.player_identifier ~= identifier then
        return false, "Nicht berechtigt, dieses Sparbuch aufzulösen"
    end
    
    -- WICHTIG: Prüfen ob das Sparbuch fällig ist
    local isMatured = savings.is_ready_for_withdrawal
    local finalAmount
    local interestEarned = 0
    
    if Config.Debug then
        print(string.format("[BANK SAVINGS] Sparbuch-Status: ID=%d, Fällig=%s, Ausgereift=%s, Tage_verbleibend=%s", 
            savingsId, tostring(isMatured), tostring(savings.is_matured), tostring(savings.days_remaining)))
    end
    
    if isMatured then
        -- FÄLLIGES SPARBUCH: Mit Zinsen
        if not savings.is_matured then
            -- Zinsen berechnen
            interestEarned = savings.initial_amount * savings.interest_rate
            finalAmount = savings.initial_amount + interestEarned
            
            -- Sparbuch als ausgereift markieren
            MySQL.update.await([[
                UPDATE bank_savings 
                SET current_amount = ?, is_matured = TRUE 
                WHERE id = ?
            ]], {finalAmount, savingsId})
        else
            -- Bereits ausgereift
            finalAmount = savings.current_amount
            interestEarned = finalAmount - savings.initial_amount
        end
        
        if Config.Debug then
            print(string.format("[BANK SAVINGS] Fälliges Sparbuch: Ursprung=%s, Zinsen=%s, Final=%s", 
                savings.initial_amount, interestEarned, finalAmount))
        end
    else
        -- VORZEITIGE AUFLÖSUNG: Nur ursprünglicher Betrag, KEINE ZINSEN
        finalAmount = savings.initial_amount
        interestEarned = 0
        
        if Config.Debug then
            print(string.format("[BANK SAVINGS] Vorzeitige Auflösung: Nur Ursprungsbetrag %s (keine Zinsen)", 
                finalAmount))
        end
    end
    
    -- Sparbuch als abgehoben markieren
    SavingsSystem.DeactivateSavings(savingsId)
    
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
                savingsName = savings.savings_name,
                accountIban = savings.account_iban
            }
        else
            return false, "Fehler beim Gutschreiben auf das Konto"
        end
    else
        return false, "Ursprüngliches Konto nicht mehr vorhanden"
    end
end

-- Event Handler für Sparbuch auflösen
function SavingsManagement.HandleWithdrawSavings(savingsId)
    local source = source
    local success, message, savingsData = SavingsManagement.WithdrawSavings(source, savingsId)
    
    TriggerClientEvent('bank:savingsWithdrawn', source, success, message, savingsData)
    
    -- Benachrichtigung
    if success then
        local interestMessage = ""
        if savingsData.wasMatured and savingsData.interestEarned > 0 then
            interestMessage = string.format(" (inkl. %s%s Zinsen)", Config.Currency, 
                math.floor(savingsData.interestEarned * 100) / 100)
        end
        
        NotificationManager.Send(source, {
            title = "Sparbuch aufgelöst",
            message = string.format("%s%s erfolgreich ausgezahlt%s", Config.Currency, 
                math.floor(savingsData.finalAmount * 100) / 100, interestMessage),
            type = "success",
            duration = 6000,
            icon = "fas fa-piggy-bank",
            sound = "money.ogg"
        })
    else
        NotificationManager.Send(source, {
            title = "Sparbuch",
            message = message,
            type = "error",
            duration = 5000,
            icon = "fas fa-exclamation-triangle",
            sound = "error.ogg"
        })
    end
end

-- Sparbuch-Informationen abrufen
function SavingsManagement.GetSavingsInfo(savingsId)
    local savings = SavingsSystem.GetSavingsById(savingsId)
    return savings
end

-- Event Handler für Sparbuch-Info
function SavingsManagement.HandleGetSavingsInfo(savingsId)
    local source = source
    local savingsInfo = SavingsManagement.GetSavingsInfo(savingsId)
    
    TriggerClientEvent('bank:receiveSavingsInfo', source, savingsInfo)
end

-- Sparbuch-Name ändern
function SavingsManagement.UpdateSavingsName(source, savingsId, newName)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false, "Spieler nicht gefunden" end
    
    local identifier = xPlayer.getIdentifier()
    
    -- Sparbuch laden und validieren
    local savings = SavingsSystem.GetSavingsById(savingsId)
    if not savings or savings.player_identifier ~= identifier then
        return false, "Sparbuch nicht gefunden oder nicht berechtigt"
    end
    
    -- Namen validieren
    if not newName or string.len(newName) < 3 then
        return false, "Sparbuch-Name muss mindestens 3 Zeichen lang sein"
    end
    
    if string.len(newName) > 50 then
        return false, "Sparbuch-Name darf maximal 50 Zeichen lang sein"
    end
    
    -- Namen aktualisieren
    local success = MySQL.update.await([[
        UPDATE bank_savings 
        SET savings_name = ? 
        WHERE id = ? AND player_identifier = ?
    ]], {newName, savingsId, identifier})
    
    if success > 0 then
        if Config.Debug then
            print(string.format("[BANK SAVINGS] Sparbuch-Name geändert: ID=%d -> %s", savingsId, newName))
        end
        
        return true, "Sparbuch-Name erfolgreich geändert"
    else
        return false, "Fehler beim Ändern des Sparbuch-Namens"
    end
end

-- Alle Sparbücher eines Spielers deaktivieren (für Admin/Strafen)
function SavingsManagement.DeactivateAllPlayerSavings(identifier, reason)
    local affectedRows = MySQL.update.await([[
        UPDATE bank_savings 
        SET is_active = FALSE, withdrawn_at = NOW() 
        WHERE player_identifier = ? AND is_active = TRUE
    ]], {identifier})
    
    if affectedRows > 0 then
        if Config.Debug then
            print(string.format("[BANK SAVINGS] %d Sparbücher deaktiviert für %s: %s", 
                affectedRows, identifier, reason or "Unbekannt"))
        end
        
        return true, affectedRows
    end
    
    return false, 0
end

-- Sparbuch-Übersicht für einen Spieler
function SavingsManagement.GetPlayerSavingsOverview(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return nil end
    
    local identifier = xPlayer.getIdentifier()
    local savings = SavingsSystem.GetPlayerSavings(identifier)
    local stats = SavingsSystem.GetPlayerSavingsStatistics(identifier)
    
    return {
        savings = savings,
        statistics = stats,
        playerName = xPlayer.getName(),
        playerIdentifier = identifier
    }
end