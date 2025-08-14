-- ESX Callbacks für Client-Server Kommunikation

-- Hole alle Konten
ESX.RegisterServerCallback('DarkRoses_Banking:getAccounts', function(source, cb)
    local success, accounts = AccountManagement.GetAllAccounts(source)
    if success then
        cb(accounts)
    else
        cb(nil)
    end
end)

-- Hole Kontostand
ESX.RegisterServerCallback('DarkRoses_Banking:getBalance', function(source, cb, iban)
    local success, balance = AccountManagement.GetBalance(source, iban)
    if success then
        cb(balance)
    else
        cb(nil)
    end
end)

-- Hole Transaktionshistorie
ESX.RegisterServerCallback('DarkRoses_Banking:getTransactions', function(source, cb, iban)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then 
        cb(nil)
        return
    end
    
    local account = Database.GetAccountByIBAN(iban)
    if not account or account.owner ~= xPlayer.identifier then
        cb(nil)
        return
    end
    
    local transactions = Database.GetTransactions(iban, 50)
    cb(transactions)
end)

-- Validiere IBAN
ESX.RegisterServerCallback('DarkRoses_Banking:validateIBAN', function(source, cb, iban)
    local valid = IBANGenerator.Validate(iban)
    if not valid then
        cb(false, 'Ungültiges IBAN Format')
        return
    end
    
    local account = Database.GetAccountByIBAN(iban)
    if not account then
        cb(false, 'Konto existiert nicht')
        return
    end
    
    cb(true, account.account_name or 'Unbekannt')
end)

-- Prüfe ob Spieler Admin ist
ESX.RegisterServerCallback('DarkRoses_Banking:isAdmin', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then 
        cb(false)
        return
    end
    
    local group = xPlayer.getGroup()
    for i = 1, #Config.Admin.groups do
        if group == Config.Admin.groups[i] then
            cb(true)
            return
        end
    end
    
    cb(false)
end)

-- Admin: Hole alle Konten
ESX.RegisterServerCallback('DarkRoses_Banking:getAllAccountsAdmin', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then 
        cb(nil)
        return
    end
    
    local group = xPlayer.getGroup()
    local isAdmin = false
    for i = 1, #Config.Admin.groups do
        if group == Config.Admin.groups[i] then
            isAdmin = true
            break
        end
    end
    
    if not isAdmin then
        cb(nil)
        return
    end
    
    local accounts = MySQL.query.await([[
        SELECT a.*, 
               (SELECT COUNT(*) FROM darkroses_bank_transactions 
                WHERE from_iban = a.iban OR to_iban = a.iban) as transaction_count
        FROM darkroses_bank_accounts a
        ORDER BY a.balance DESC
    ]])
    
    cb(accounts)
end)