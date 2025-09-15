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

-- ATM Callbacks

-- Hole ATM Status und Daten
ESX.RegisterServerCallback('DarkRoses_Banking:getATMStatus', function(source, cb, atmId)
    if Config.Debug then
        print('^3[ATM Callback Debug]^7 getATMStatus aufgerufen für: ' .. tostring(atmId))
    end
    
    local atmData = ATMSystem.GetATMData(atmId)
    
    if Config.Debug then
        if atmData then
            print('^2[ATM Callback Debug]^7 ATM gefunden: ' .. atmId)
        else
            print('^1[ATM Callback Debug]^7 ATM nicht gefunden: ' .. tostring(atmId))
        end
    end
    
    cb(atmData)
end)

-- Erstelle ATM falls nicht existent
ESX.RegisterServerCallback('DarkRoses_Banking:createATMIfNotExists', function(source, cb, atmId, coords)
    if Config.Debug then
        print('^3[ATM Callback Debug]^7 createATMIfNotExists aufgerufen für: ' .. tostring(atmId))
        if coords then
            print('^3[ATM Callback Debug]^7 Mit Koordinaten: ' .. tostring(coords))
        end
    end
    
    -- Versuche ATM zu finden
    local atmData = ATMSystem.GetATMData(atmId)
    
    if not atmData and coords then
        -- Erstelle ATM dynamisch
        atmData = ATMSystem.CreateATMIfNotExists(atmId, coords)
    end
    
    if Config.Debug then
        if atmData then
            print('^2[ATM Callback Debug]^7 ATM gefunden/erstellt: ' .. atmId)
        else
            print('^1[ATM Callback Debug]^7 ATM konnte nicht gefunden/erstellt werden: ' .. tostring(atmId))
        end
    end
    
    cb(atmData)
end)