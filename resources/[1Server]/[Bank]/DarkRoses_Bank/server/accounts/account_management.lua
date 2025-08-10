-- Account Management Module

AccountManagement = {}

-- Event Handler für Konten laden
function AccountManagement.HandleRequestAccounts()
    local source = source
    local accounts = AccountSystem.GetPlayerAccounts(source)
    
    if Config.Debug then
        print("[BANK MANAGEMENT] Sende Konten an Client:")
        for i, account in ipairs(accounts) do
            print(string.format("  Konto %d: IBAN=%s, Balance=%s (Type: %s)", 
                i, account.iban, tostring(account.balance), type(account.balance)))
        end
    end
    
    TriggerClientEvent('bank:receiveAccounts', source, accounts)
end

-- Event Handler für Account-Info abrufen
function AccountManagement.HandleGetAccountInfo(iban)
    local source = source
    local accountInfo = AccountSystem.GetAccountInfo(iban)
    
    TriggerClientEvent('bank:receiveAccountInfo', source, accountInfo)
end

-- Konto deaktivieren
function AccountManagement.DeactivateAccount(iban, reason)
    local success = MySQL.update.await([[
        UPDATE bank_accounts 
        SET is_active = FALSE 
        WHERE iban = ?
    ]], {iban})
    
    if success > 0 then
        -- Transaktion protokollieren
        TransactionManager.AddTransaction({
            fromIban = iban,
            toIban = nil,
            amount = 0,
            transactionType = "fee",
            description = reason or "Konto deaktiviert"
        })
        
        if Config.Debug then
            print(string.format("[BANK MANAGEMENT] Konto deaktiviert: %s (%s)", iban, reason or "Unbekannt"))
        end
        
        return true
    end
    
    return false
end

-- Konto reaktivieren
function AccountManagement.ReactivateAccount(iban)
    local success = MySQL.update.await([[
        UPDATE bank_accounts 
        SET is_active = TRUE 
        WHERE iban = ?
    ]], {iban})
    
    if success > 0 then
        -- Transaktion protokollieren
        TransactionManager.AddTransaction({
            fromIban = nil,
            toIban = iban,
            amount = 0,
            transactionType = "fee",
            description = "Konto reaktiviert"
        })
        
        if Config.Debug then
            print(string.format("[BANK MANAGEMENT] Konto reaktiviert: %s", iban))
        end
        
        return true
    end
    
    return false
end

-- Kontoname ändern
function AccountManagement.UpdateAccountName(source, iban, newName)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false, "Spieler nicht gefunden" end
    
    local identifier = xPlayer.getIdentifier()
    
    -- Konto laden und validieren
    local account = Database.GetAccountByIBAN(iban)
    local accountValid, accountError = AccountSystem.ValidateAccount(account, identifier)
    if not accountValid then
        return false, accountError
    end
    
    -- Neuen Namen validieren
    local valid, validatedName = AccountCreation.ValidateAccountName(newName)
    if not valid then
        return false, validatedName -- Error message
    end
    
    -- Namen aktualisieren
    local success = MySQL.update.await([[
        UPDATE bank_accounts 
        SET account_name = ? 
        WHERE iban = ? AND player_identifier = ?
    ]], {validatedName, iban, identifier})
    
    if success > 0 then
        if Config.Debug then
            print(string.format("[BANK MANAGEMENT] Kontoname geändert: %s -> %s", iban, validatedName))
        end
        
        return true, "Kontoname erfolgreich geändert"
    else
        return false, "Fehler beim Ändern des Kontonamens"
    end
end

-- Kontolimit prüfen
function AccountManagement.CheckAccountLimit(identifier)
    local currentCount = AccountSystem.GetAccountCount(identifier)
    local maxAccounts = Config.Limits.MaxAccountsPerPlayer
    
    return {
        current = currentCount,
        maximum = maxAccounts,
        canCreateMore = currentCount < maxAccounts,
        remaining = maxAccounts - currentCount
    }
end

-- Kontostatistiken abrufen
function AccountManagement.GetAccountStatistics(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return nil end
    
    local identifier = xPlayer.getIdentifier()
    local accounts = Database.GetPlayerAccounts(identifier)
    
    local totalBalance = 0
    local totalWeeklyFees = 0
    local accountTypes = {standard = 0, premium = 0}
    
    for _, account in ipairs(accounts) do
        totalBalance = totalBalance + Database.SafeGetBalance(account)
        totalWeeklyFees = totalWeeklyFees + AccountSystem.GetWeeklyFee(account.account_type)
        accountTypes[account.account_type] = accountTypes[account.account_type] + 1
    end
    
    return {
        accountCount = #accounts,
        totalBalance = totalBalance,
        weeklyFees = totalWeeklyFees,
        accountTypes = accountTypes,
        limit = AccountManagement.CheckAccountLimit(identifier)
    }
end