-- Account System Module

AccountSystem = {}

-- IBAN generieren
function AccountSystem.GenerateIBAN()
    local lastNumber = Database.GetLastIBANNumber()
    local newNumber = lastNumber + 1
    
    -- Update in Database
    Database.UpdateLastIBANNumber(newNumber)
    
    -- IBAN formatieren: LS + 6-stellige Nummer
    local iban = Config.IBAN.Prefix .. string.format("%06d", newNumber)
    
    if Config.Debug then
        print("[BANK] Neue IBAN generiert: " .. iban)
    end
    
    return iban
end

-- Anzahl Konten eines Spielers ermitteln
function AccountSystem.GetAccountCount(identifier)
    local accounts = Database.GetPlayerAccounts(identifier)
    return #accounts
end

-- Prüfen ob Spieler ein kostenloses Konto erstellen kann
function AccountSystem.CanCreateFreeAccount(identifier)
    local accountCount = AccountSystem.GetAccountCount(identifier)
    return accountCount == 0
end

-- Konto-Erstellungskosten berechnen
function AccountSystem.GetCreationCost(identifier)
    if AccountSystem.CanCreateFreeAccount(identifier) then
        return Config.Accounts.FirstAccount.CreationFee -- 0
    else
        return Config.Accounts.AdditionalAccount.CreationFee -- 500
    end
end

-- Wöchentliche Gebühren berechnen
function AccountSystem.GetWeeklyFee(accountType)
    if accountType == "standard" then
        return Config.Accounts.FirstAccount.WeeklyFee -- 10
    else
        return Config.Accounts.AdditionalAccount.WeeklyFee -- 15
    end
end

-- Neues Konto erstellen
function AccountSystem.CreateAccount(source, accountName)
    if Config.Debug then
        print("[BANK] CreateAccount aufgerufen für Source: " .. source)
    end
    
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then 
        if Config.Debug then
            print("[BANK] ESX Player nicht gefunden für Source: " .. source)
        end
        return false, "Spieler nicht gefunden" 
    end
    
    local identifier = xPlayer.getIdentifier()
    local playerName = xPlayer.getName()
    
    if Config.Debug then
        print("[BANK] Spieler gefunden - Identifier: " .. identifier .. ", Name: " .. playerName)
    end
    
    -- Prüfen ob Maximum erreicht
    local currentCount = AccountSystem.GetAccountCount(identifier)
    if Config.Debug then
        print("[BANK] Aktuelle Kontoanzahl: " .. currentCount)
    end
    
    if currentCount >= Config.Limits.MaxAccountsPerPlayer then
        return false, "Maximum Anzahl Konten erreicht (" .. Config.Limits.MaxAccountsPerPlayer .. ")"
    end
    
    -- Kosten berechnen
    local creationCost = AccountSystem.GetCreationCost(identifier)
    local accountType = AccountSystem.CanCreateFreeAccount(identifier) and "standard" or "premium"
    
    if Config.Debug then
        print("[BANK] Kontotyp: " .. accountType .. ", Kosten: " .. creationCost)
    end
    
    -- Geld prüfen
    if xPlayer.getMoney() < creationCost then
        if Config.Debug then
            print("[BANK] Nicht genügend Geld - Benötigt: " .. creationCost .. ", Vorhanden: " .. xPlayer.getMoney())
        end
        return false, "Nicht genügend Bargeld für Kontoeröffnung (" .. Config.Currency .. creationCost .. ")"
    end
    
    -- IBAN generieren
    local iban = AccountSystem.GenerateIBAN()
    if Config.Debug then
        print("[BANK] IBAN generiert: " .. iban)
    end
    
    -- Konto erstellen
    local accountData = {
        identifier = identifier,
        playerName = playerName,
        iban = iban,
        accountName = accountName or (accountType == "standard" and "Standard Konto" or "Premium Konto"),
        balance = 0,
        accountType = accountType
    }
    
    if Config.Debug then
        print("[BANK] Erstelle Konto in Datenbank...")
    end
    
    local accountId = Database.CreateAccount(accountData)
    
    if Config.Debug then
        print("[BANK] Datenbank Ergebnis - Account ID: " .. tostring(accountId))
    end
    
    if accountId then
        -- Geld abziehen
        if creationCost > 0 then
            xPlayer.removeMoney(creationCost)
            if Config.Debug then
                print("[BANK] Geld abgezogen: " .. creationCost)
            end
        end
        
        -- Transaktion hinzufügen
        if creationCost > 0 then
            Database.AddTransaction({
                fromIban = nil,
                toIban = iban,
                amount = creationCost,
                transactionType = "fee",
                description = "Kontoeröffnungsgebühr"
            })
        end
        
        if Config.Debug then
            print("[BANK] Konto erfolgreich erstellt für " .. playerName .. " (IBAN: " .. iban .. ")")
        end
        
        return true, "Konto erfolgreich erstellt", {
            id = accountId,
            iban = iban,
            accountName = accountData.accountName,
            accountType = accountType,
            balance = 0,
            creationCost = creationCost
        }
    else
        if Config.Debug then
            print("[BANK] Fehler beim Erstellen des Kontos in der Datenbank")
        end
        return false, "Fehler beim Erstellen des Kontos"
    end
end

-- Alle Konten eines Spielers laden
function AccountSystem.GetPlayerAccounts(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return {} end
    
    local identifier = xPlayer.getIdentifier()
    local accounts = Database.GetPlayerAccounts(identifier)
    
    return accounts
end

-- Geld einzahlen
function AccountSystem.DepositMoney(source, iban, amount)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false, "Spieler nicht gefunden" end
    
    -- Validierung und Typ-Konvertierung
    amount = tonumber(amount)
    if not amount or amount <= 0 then
        return false, "Ungültiger Betrag"
    end
    
    if xPlayer.getMoney() < amount then
        return false, "Nicht genügend Bargeld"
    end
    
    -- Konto laden
    local account = Database.GetAccountByIBAN(iban)
    if not account then
        return false, "Konto nicht gefunden"
    end
    
    -- Balance als Zahl konvertieren
    local currentBalance = tonumber(account.balance) or 0
    
    -- Neuen Kontostand berechnen
    local newBalance = currentBalance + amount
    local maxBalance = tonumber(Config.Limits.MaxBalance) or 999999999
    
    if newBalance > maxBalance then
        return false, "Maximaler Kontostand überschritten"
    end
    
    -- Transaktion durchführen
    if Database.UpdateBalance(iban, newBalance) then
        xPlayer.removeMoney(amount)
        
        -- Transaktion protokollieren
        Database.AddTransaction({
            fromIban = nil,
            toIban = iban,
            amount = amount,
            transactionType = "deposit",
            description = "Bargeld-Einzahlung"
        })
        
        return true, "Geld erfolgreich eingezahlt", newBalance
    else
        return false, "Fehler bei der Einzahlung"
    end
end

-- Geld abheben
function AccountSystem.WithdrawMoney(source, iban, amount)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false, "Spieler nicht gefunden" end
    
    -- Validierung und Typ-Konvertierung
    amount = tonumber(amount)
    if not amount or amount <= 0 then
        return false, "Ungültiger Betrag"
    end
    
    -- Konto laden
    local account = Database.GetAccountByIBAN(iban)
    if not account then
        return false, "Konto nicht gefunden"
    end
    
    -- Balance als Zahl konvertieren (falls als String aus DB kommt)
    local currentBalance = tonumber(account.balance)
    if not currentBalance then
        return false, "Fehler beim Lesen des Kontostands"
    end
    
    -- Kontostand prüfen
    if currentBalance < amount then
        return false, "Nicht genügend Geld auf dem Konto"
    end
    
    -- Neuen Kontostand berechnen
    local newBalance = currentBalance - amount
    local minBalance = tonumber(Config.Limits.MinBalance) or 0
    
    if newBalance < minBalance then
        return false, "Minimaler Kontostand unterschritten"
    end
    
    -- Transaktion durchführen
    if Database.UpdateBalance(iban, newBalance) then
        xPlayer.addMoney(amount)
        
        -- Transaktion protokollieren
        Database.AddTransaction({
            fromIban = iban,
            toIban = nil,
            amount = amount,
            transactionType = "withdraw",
            description = "Bargeld-Abhebung"
        })
        
        return true, "Geld erfolgreich abgehoben", newBalance
    else
        return false, "Fehler bei der Abhebung"
    end
end

-- Account-Informationen für Client
function AccountSystem.GetAccountInfo(iban)
    local account = Database.GetAccountByIBAN(iban)
    if not account then return nil end
    
    return {
        iban = account.iban,
        accountName = account.account_name,
        balance = account.balance,
        accountType = account.account_type,
        weeklyFee = AccountSystem.GetWeeklyFee(account.account_type),
        created = account.created_at,
        lastFeePayment = account.last_fee_payment
    }
end