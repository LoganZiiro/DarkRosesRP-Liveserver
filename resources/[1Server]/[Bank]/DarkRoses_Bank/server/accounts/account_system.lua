-- Account System Core Module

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
        print("[BANK ACCOUNT] Neue IBAN generiert: " .. iban)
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

-- Alle Konten eines Spielers laden
function AccountSystem.GetPlayerAccounts(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return {} end
    
    local identifier = xPlayer.getIdentifier()
    local accounts = Database.GetPlayerAccounts(identifier)
    
    return accounts
end

-- Konto validieren
function AccountSystem.ValidateAccount(account, playerIdentifier)
    if not account then
        return false, "Konto nicht gefunden"
    end
    
    if not account.is_active then
        return false, "Konto ist nicht aktiv"
    end
    
    if account.player_identifier ~= playerIdentifier then
        return false, "Nicht berechtigt für dieses Konto"
    end
    
    return true, "OK"
end

-- Kontostand validieren
function AccountSystem.ValidateBalance(account, amount, operation)
    local currentBalance = Database.SafeGetBalance(account)
    
    if operation == "withdraw" then
        if currentBalance < amount then
            return false, "Nicht genügend Geld auf dem Konto"
        end
        
        local newBalance = currentBalance - amount
        if newBalance < Config.Limits.MinBalance then
            return false, "Minimaler Kontostand unterschritten"
        end
    elseif operation == "deposit" then
        local newBalance = currentBalance + amount
        if newBalance > Config.Limits.MaxBalance then
            return false, "Maximaler Kontostand überschritten"
        end
    end
    
    return true, "OK"
end

-- Betrag validieren
function AccountSystem.ValidateAmount(amount, minAmount, maxAmount)
    amount = tonumber(amount)
    if not amount or amount <= 0 then
        return false, "Ungültiger Betrag"
    end
    
    if minAmount and amount < minAmount then
        return false, string.format("Mindestbetrag: %s%d", Config.Currency, minAmount)
    end
    
    if maxAmount and amount > maxAmount then
        return false, string.format("Maximalbetrag: %s%d", Config.Currency, maxAmount)
    end
    
    return true, amount
end