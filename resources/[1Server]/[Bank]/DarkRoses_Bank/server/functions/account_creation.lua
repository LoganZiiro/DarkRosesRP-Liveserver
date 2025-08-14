AccountCreation = {}

-- Prüft ob Spieler ein Konto erstellen kann
function AccountCreation.CanCreateAccount(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false, 'Spieler nicht gefunden' end
    
    local identifier = xPlayer.identifier
    local accounts = Database.GetPlayerAccounts(identifier, false)
    
    -- Prüfe maximale Anzahl
    if #accounts >= Config.Banking.maxAccountsPerPlayer then
        return false, 'Maximale Anzahl an Konten erreicht'
    end
    
    -- Prüfe Kosten
    if #accounts > 0 then
        -- Weitere Konten kosten
        local cost = Config.Banking.additionalAccountCost
        if xPlayer.getMoney() < cost then
            return false, 'Nicht genug Bargeld ($' .. cost .. ' benötigt)'
        end
    end
    
    return true, nil
end

-- Erstellt ein neues Konto
function AccountCreation.CreateAccount(source, accountName)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false, 'Spieler nicht gefunden' end
    
    -- Validierung
    local canCreate, error = AccountCreation.CanCreateAccount(source)
    if not canCreate then
        return false, error
    end
    
    local identifier = xPlayer.identifier
    local accounts = Database.GetPlayerAccounts(identifier, false)
    
    -- Generiere IBAN
    local iban = IBANGenerator.Generate()
    if not iban then
        return false, 'IBAN-Generierung fehlgeschlagen'
    end
    
    -- Bestimme Kontotyp
    local accountType = #accounts == 0 and 'primary' or 'secondary'
    
    -- Kosten abziehen
    local cost = 0
    if #accounts > 0 then
        cost = Config.Banking.additionalAccountCost
        xPlayer.removeMoney(cost)
    end
    
    -- Account Name
    if not accountName or accountName == '' then
        accountName = accountType == 'primary' and 'Hauptkonto' or 'Zweitkonto ' .. #accounts
    end
    
    -- Erstelle Konto
    local accountId = Database.CreateAccount({
        owner = identifier,
        iban = iban,
        balance = 0,
        account_type = accountType,
        account_name = accountName
    })
    
    if accountId then
        -- Log Transaktion
        if cost > 0 then
            Database.AddTransaction({
                from_iban = nil,
                to_iban = iban,
                amount = -cost,
                description = 'Kontoeröffnungsgebühr',
                transaction_type = 'fee'
            })
        end
        
        -- Trigger Event
        TriggerClientEvent('DarkRoses_Banking:accountCreated', source, {
            iban = iban,
            accountName = accountName,
            accountType = accountType,
            cost = cost
        })
        
        return true, iban
    end
    
    return false, 'Datenbankfehler'
end

-- Löscht ein Konto (nur wenn Balance = 0)
function AccountCreation.DeleteAccount(source, iban)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false, 'Spieler nicht gefunden' end
    
    local account = Database.GetAccountByIBAN(iban)
    
    -- Validierung
    if not account then
        return false, 'Konto nicht gefunden'
    end
    
    if account.owner ~= xPlayer.identifier then
        return false, 'Nicht dein Konto'
    end
    
    if account.account_type == 'primary' then
        return false, 'Hauptkonto kann nicht gelöscht werden'
    end
    
    if account.balance > 0 then
        return false, 'Konto muss leer sein (Aktuell: $' .. account.balance .. ')'
    end
    
    -- Lösche Konto
    MySQL.update.await('DELETE FROM darkroses_bank_accounts WHERE iban = ?', {iban})
    
    -- Entferne aus Cache
    IBANGenerator.RemoveFromCache(iban)
    Database.InvalidateCache(xPlayer.identifier)
    
    return true, 'Konto gelöscht'
end

-- Export Funktionen
exports('CreateBankAccount', AccountCreation.CreateAccount)
exports('DeleteBankAccount', AccountCreation.DeleteAccount)