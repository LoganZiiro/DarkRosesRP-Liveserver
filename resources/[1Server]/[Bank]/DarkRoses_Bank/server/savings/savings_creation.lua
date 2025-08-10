-- Savings Creation Module

SavingsCreation = {}

-- Sparbuch erstellen
function SavingsCreation.CreateSavingsAccount(source, accountIban, savingsName, amount)
    if Config.Debug then
        print("[BANK SAVINGS] Sparbuch-Erstellung angefordert von Spieler " .. source)
    end
    
    -- Validierung
    local valid, validatedAmount, account, identifier, playerName = SavingsSystem.ValidateSavingsCreation(source, accountIban, savingsName, amount)
    if not valid then
        return false, validatedAmount -- Error message
    end
    
    -- Zinssatz basierend auf Betrag berechnen
    local interestRate = SavingsSystem.CalculateInterestRate(validatedAmount)
    
    -- Geld vom Konto abziehen
    local currentBalance = Database.SafeGetBalance(account)
    local newBalance = currentBalance - validatedAmount
    
    if not Database.UpdateBalance(accountIban, newBalance) then
        return false, "Fehler beim Abbuchen vom Konto"
    end
    
    -- Sparbuch erstellen
    local savingsData = {
        accountIban = accountIban,
        playerIdentifier = identifier,
        playerName = playerName,
        savingsName = savingsName,
        amount = validatedAmount,
        interestRate = interestRate
    }
    
    local savingsId = SavingsSystem.CreateSavingsAccount(savingsData)
    
    if savingsId then
        -- Transaktion protokollieren
        TransactionManager.AddTransaction({
            fromIban = accountIban,
            toIban = nil,
            amount = validatedAmount,
            transactionType = "withdraw",
            description = string.format("Sparbuch eröffnet: %s", savingsName)
        })
        
        if Config.Debug then
            print(string.format("[BANK SAVINGS] Sparbuch erstellt: ID=%d, Name=%s, Betrag=%s, Zinssatz=%s", 
                savingsId, savingsName, validatedAmount, interestRate))
        end
        
        return true, "Sparbuch erfolgreich erstellt", {
            id = savingsId,
            savingsName = savingsName,
            amount = validatedAmount,
            accountIban = accountIban,
            interestRate = interestRate,
            maturityDate = os.date("%d.%m.%Y", os.time() + (Config.Savings.LockPeriod * 24 * 60 * 60)),
            potentialInterest = math.floor((validatedAmount * interestRate) * 100) / 100
        }
    else
        -- Rollback: Geld zurück aufs Konto
        Database.UpdateBalance(accountIban, currentBalance)
        return false, "Fehler beim Erstellen des Sparbuchs"
    end
end

-- Event Handler für Sparbuch-Erstellung
function SavingsCreation.HandleCreateSavings(accountIban, savingsName, amount)
    local source = source
    
    if Config.Debug then
        print(string.format("[BANK SAVINGS] Sparbuch-Erstellung angefordert: Konto=%s, Name=%s, Betrag=%s", 
            accountIban or "NULL", savingsName or "NULL", tostring(amount)))
    end
    
    local success, message, savingsData = SavingsCreation.CreateSavingsAccount(source, accountIban, savingsName, amount)
    
    if Config.Debug then
        print("[BANK SAVINGS] Sparbuch-Erstellung Ergebnis - Success: " .. tostring(success) .. ", Message: " .. (message or "NULL"))
    end
    
    TriggerClientEvent('bank:savingsCreated', source, success, message, savingsData)
    
    -- Benachrichtigung senden
    if success then
        NotificationManager.Send(source, {
            title = "Sparbuch",
            message = message,
            type = "success",
            duration = 5000,
            icon = "fas fa-piggy-bank",
            sound = "chime.ogg"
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

-- Sparbuch-Vorschau berechnen
function SavingsCreation.CalculateSavingsPreview(amount, savingsType)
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
        interestAmount = interestAmount,
        totalAmount = totalAmount,
        lockPeriod = lockPeriod,
        maturityDate = os.date("%d.%m.%Y", maturityDate),
        maturityTimestamp = maturityDate
    }
end

-- Verfügbare Sparbuch-Typen für Spieler abrufen
function SavingsCreation.GetAvailableSavingsTypes(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return {} end
    
    local identifier = xPlayer.getIdentifier()
    local playerAccounts = Database.GetPlayerAccounts(identifier)
    
    local availableTypes = {}
    
    if Config.SavingsTypes then
        for typeKey, typeData in pairs(Config.SavingsTypes) do
            local canAccess = true
            
            -- Prüfe ob Premium-Konto erforderlich
            if typeData.requiresAccountType then
                local hasRequiredAccount = false
                for _, account in ipairs(playerAccounts) do
                    if account.account_type == typeData.requiresAccountType then
                        hasRequiredAccount = true
                        break
                    end
                end
                canAccess = hasRequiredAccount
            end
            
            if canAccess then
                table.insert(availableTypes, {
                    key = typeKey,
                    name = typeData.name,
                    minAmount = typeData.minAmount,
                    maxAmount = typeData.maxAmount,
                    interestRate = typeData.interestRate,
                    lockPeriod = typeData.lockPeriod,
                    icon = typeData.icon or "fas fa-piggy-bank",
                    description = typeData.description
                })
            end
        end
    else
        -- Standard-Typ wenn keine konfigurierten Typen vorhanden
        table.insert(availableTypes, {
            key = "standard",
            name = "Standard Sparbuch",
            minAmount = Config.Savings.MinAmount,
            maxAmount = Config.Savings.MaxAmount,
            interestRate = Config.Savings.InterestRate,
            lockPeriod = Config.Savings.LockPeriod,
            icon = "fas fa-piggy-bank"
        })
    end
    
    return availableTypes
end

-- Sparbuch-Name automatisch generieren
function SavingsCreation.GenerateDefaultSavingsName(identifier)
    local currentSavings = SavingsSystem.GetPlayerSavings(identifier)
    local count = #currentSavings + 1
    
    local nameTemplates = {
        "Sparbuch #%d",
        "Mein Sparschwein #%d",
        "Notgroschen #%d",
        "Rücklage #%d",
        "Zukunftsplan #%d"
    }
    
    local template = nameTemplates[math.random(#nameTemplates)]
    return string.format(template, count)
end

-- Bulk-Sparbuch-Erstellung (für Events/Promotions)
function SavingsCreation.CreateBulkSavings(playerIdentifiers, amount, savingsName, bonusInterest)
    local results = {
        success = 0,
        failed = 0,
        details = {}
    }
    
    for _, identifier in ipairs(playerIdentifiers) do
        local xPlayer = ESX.GetPlayerFromIdentifier(identifier)
        if xPlayer then
            -- Erstes aktives Konto des Spielers finden
            local accounts = Database.GetPlayerAccounts(identifier)
            if #accounts > 0 then
                local firstAccount = accounts[1]
                
                -- Bonus-Zinssatz anwenden
                local interestRate = Config.Savings.InterestRate
                if bonusInterest then
                    interestRate = interestRate + bonusInterest
                end
                
                local savingsData = {
                    accountIban = firstAccount.iban,
                    playerIdentifier = identifier,
                    playerName = xPlayer.getName(),
                    savingsName = savingsName or SavingsCreation.GenerateDefaultSavingsName(identifier),
                    amount = amount,
                    interestRate = interestRate
                }
                
                local savingsId = SavingsSystem.CreateSavingsAccount(savingsData)
                
                if savingsId then
                    results.success = results.success + 1
                    table.insert(results.details, {
                        identifier = identifier,
                        status = "success",
                        savingsId = savingsId
                    })
                    
                    -- Spieler benachrichtigen
                    if xPlayer.source then
                        NotificationManager.Send(xPlayer.source, {
                            title = "Überraschung!",
                            message = string.format("Sie haben ein Sparbuch mit %s%d erhalten!", Config.Currency, amount),
                            type = "success",
                            duration = 8000,
                            icon = "fas fa-gift",
                            sound = "chime.ogg"
                        })
                    end
                else
                    results.failed = results.failed + 1
                    table.insert(results.details, {
                        identifier = identifier,
                        status = "failed",
                        reason = "Database error"
                    })
                end
            else
                results.failed = results.failed + 1
                table.insert(results.details, {
                    identifier = identifier,
                    status = "failed",
                    reason = "No bank account"
                })
            end
        else
            results.failed = results.failed + 1
            table.insert(results.details, {
                identifier = identifier,
                status = "failed",
                reason = "Player not found"
            })
        end
    end
    
    return results
end