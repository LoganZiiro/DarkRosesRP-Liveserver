-- Account Creation Module

AccountCreation = {}

-- Neues Konto erstellen
function AccountCreation.CreateAccount(source, accountName)
    if Config.Debug then
        print("[BANK CREATION] CreateAccount aufgerufen für Source: " .. source)
    end
    
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then 
        if Config.Debug then
            print("[BANK CREATION] ESX Player nicht gefunden für Source: " .. source)
        end
        return false, "Spieler nicht gefunden" 
    end
    
    local identifier = xPlayer.getIdentifier()
    local playerName = xPlayer.getName()
    
    if Config.Debug then
        print("[BANK CREATION] Spieler gefunden - Identifier: " .. identifier .. ", Name: " .. playerName)
    end
    
    -- Prüfen ob Maximum erreicht
    local currentCount = AccountSystem.GetAccountCount(identifier)
    if Config.Debug then
        print("[BANK CREATION] Aktuelle Kontoanzahl: " .. currentCount)
    end
    
    if currentCount >= Config.Limits.MaxAccountsPerPlayer then
        return false, "Maximum Anzahl Konten erreicht (" .. Config.Limits.MaxAccountsPerPlayer .. ")"
    end
    
    -- Kontoname validieren
    local valid, validatedName = AccountCreation.ValidateAccountName(accountName)
    if not valid then
        return false, validatedName -- Error message
    end
    
    -- Kosten berechnen
    local creationCost = AccountSystem.GetCreationCost(identifier)
    local accountType = AccountSystem.CanCreateFreeAccount(identifier) and "standard" or "premium"
    
    if Config.Debug then
        print("[BANK CREATION] Kontotyp: " .. accountType .. ", Kosten: " .. creationCost)
    end
    
    -- Geld prüfen
    if xPlayer.getMoney() < creationCost then
        if Config.Debug then
            print("[BANK CREATION] Nicht genügend Geld - Benötigt: " .. creationCost .. ", Vorhanden: " .. xPlayer.getMoney())
        end
        return false, "Nicht genügend Bargeld für Kontoeröffnung (" .. Config.Currency .. creationCost .. ")"
    end
    
    -- IBAN generieren
    local iban = AccountSystem.GenerateIBAN()
    if Config.Debug then
        print("[BANK CREATION] IBAN generiert: " .. iban)
    end
    
    -- Konto erstellen
    local accountData = {
        identifier = identifier,
        playerName = playerName,
        iban = iban,
        accountName = validatedName,
        balance = 0,
        accountType = accountType
    }
    
    if Config.Debug then
        print("[BANK CREATION] Erstelle Konto in Datenbank...")
    end
    
    local accountId = Database.CreateAccount(accountData)
    
    if Config.Debug then
        print("[BANK CREATION] Datenbank Ergebnis - Account ID: " .. tostring(accountId))
    end
    
    if accountId then
        -- Geld abziehen
        if creationCost > 0 then
            xPlayer.removeMoney(creationCost)
            if Config.Debug then
                print("[BANK CREATION] Geld abgezogen: " .. creationCost)
            end
        end
        
        -- Transaktion hinzufügen
        if creationCost > 0 then
            TransactionManager.AddTransaction({
                fromIban = nil,
                toIban = iban,
                amount = creationCost,
                transactionType = "fee",
                description = "Kontoeröffnungsgebühr"
            })
        end
        
        if Config.Debug then
            print("[BANK CREATION] Konto erfolgreich erstellt für " .. playerName .. " (IBAN: " .. iban .. ")")
        end
        
        return true, "Konto erfolgreich erstellt", {
            id = accountId,
            iban = iban,
            accountName = validatedName,
            accountType = accountType,
            balance = 0,
            creationCost = creationCost
        }
    else
        if Config.Debug then
            print("[BANK CREATION] Fehler beim Erstellen des Kontos in der Datenbank")
        end
        return false, "Fehler beim Erstellen des Kontos"
    end
end

-- Kontoname validieren
function AccountCreation.ValidateAccountName(accountName)
    if not accountName or type(accountName) ~= "string" then
        return false, "Kontoname muss angegeben werden"
    end
    
    -- Whitespace entfernen
    accountName = accountName:gsub("^%s*(.-)%s*$", "%1")
    
    if string.len(accountName) < 3 then
        return false, "Kontoname muss mindestens 3 Zeichen lang sein"
    end
    
    if string.len(accountName) > 50 then
        return false, "Kontoname darf maximal 50 Zeichen lang sein"
    end
    
    -- Unerlaubte Zeichen prüfen
    if not accountName:match("^[%w%s%-_%.]+$") then
        return false, "Kontoname enthält unerlaubte Zeichen"
    end
    
    return true, accountName
end

-- Event Handler für Konto-Erstellung
function AccountCreation.HandleCreateAccount(accountName)
    local source = source
    
    if Config.Debug then
        print("[BANK CREATION] Kontoeröffnung angefordert von Spieler " .. source .. " mit Name: " .. (accountName or "NULL"))
    end
    
    local success, message, accountData = AccountCreation.CreateAccount(source, accountName)
    
    if Config.Debug then
        print("[BANK CREATION] Kontoeröffnung Ergebnis - Success: " .. tostring(success) .. ", Message: " .. (message or "NULL"))
    end
    
    TriggerClientEvent('bank:accountCreated', source, success, message, accountData)
    
    -- Benachrichtigung senden
    if success then
        NotificationManager.Send(source, {
            title = "Bank",
            message = message,
            type = "success",
            duration = 5000,
            icon = "fas fa-university",
            sound = "chime.ogg"
        })
    else
        NotificationManager.Send(source, {
            title = "Bank",
            message = message,
            type = "error",
            duration = 5000,
            icon = "fas fa-exclamation-triangle",
            sound = "error.ogg"
        })
    end
end