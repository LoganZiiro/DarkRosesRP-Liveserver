-- ATM Server Callbacks

-- Hole ATM Status und Daten
ESX.RegisterServerCallback('DarkRoses_Banking:getATMStatus', function(source, cb, atmId)
    local atmData = ATMSystem.GetATMData(atmId)
    cb(atmData)
end)

-- Erstelle ATM falls nicht existent (NEUER CALLBACK)
ESX.RegisterServerCallback('DarkRoses_Banking:createATMIfNotExists', function(source, cb, atmId, coords)
    if Config.Debug then
        print('^3[ATM Server Debug]^7 CreateATMIfNotExists aufgerufen für: ' .. tostring(atmId))
        if coords then
            print('^3[ATM Server Debug]^7 Mit Koordinaten: ' .. tostring(coords))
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
            print('^2[ATM Server Debug]^7 ATM gefunden/erstellt: ' .. atmId)
        else
            print('^1[ATM Server Debug]^7 ATM konnte nicht gefunden/erstellt werden: ' .. tostring(atmId))
        end
    end
    
    cb(atmData)
end)

-- Hole ATM Transaktionshistorie
ESX.RegisterServerCallback('DarkRoses_Banking:getATMTransactions', function(source, cb, atmId, limit)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then 
        cb(nil)
        return
    end
    
    -- Prüfe Admin-Berechtigung für ATM Logs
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
    
    local transactions = ATMSystem.GetATMTransactions(atmId, limit)
    cb(transactions)
end)

-- Validiere ATM für Transaktion
ESX.RegisterServerCallback('DarkRoses_Banking:validateATM', function(source, cb, atmId)
    local atmData = ATMSystem.GetATMData(atmId)
    
    if not atmData then
        cb(false, 'ATM nicht gefunden')
        return
    end
    
    if atmData.status ~= 'active' then
        local statusText = {
            maintenance = 'in Wartung',
            disabled = 'außer Betrieb'
        }
        cb(false, 'ATM ist ' .. (statusText[atmData.status] or 'nicht verfügbar'))
        return
    end
    
    cb(true, atmData)
end)

-- Admin: Hole alle ATMs
ESX.RegisterServerCallback('DarkRoses_Banking:getAllATMs', function(source, cb)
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
    
    local atms = ATMSystem.GetAllATMs()
    cb(atms)
end)

-- Hole ATM Statistiken
ESX.RegisterServerCallback('DarkRoses_Banking:getATMStats', function(source, cb)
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
    
    local stats = ATMDatabase.GetATMStats()
    cb(stats)
end)

-- Hole Spieler ATM Historie
ESX.RegisterServerCallback('DarkRoses_Banking:getPlayerATMHistory', function(source, cb, limit)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then 
        cb(nil)
        return
    end
    
    limit = limit or 20
    local history = MySQL.query.await(
        'SELECT * FROM darkroses_bank_atm_logs WHERE player_identifier = ? ORDER BY created_at DESC LIMIT ?',
        {xPlayer.identifier, limit}
    )
    
    cb(history or {})
end)

-- NUI ATM Transaktionen
-- ATM Einzahlung (NUI)
ESX.RegisterServerCallback('DarkRoses_Banking:atmDeposit', function(source, cb, data)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then 
        cb({success = false, message = 'Spieler nicht gefunden'})
        return
    end
    
    local iban = data.iban
    local amount = tonumber(data.amount)
    local atmId = data.atmId
    
    if not iban or not amount or not atmId then
        cb({success = false, message = 'Ungültige Daten'})
        return
    end
    
    local success, result = ATMSystem.Deposit(source, iban, amount, atmId)
    
    if success then
        cb({success = true, newBalance = result})
    else
        cb({success = false, message = result})
    end
end)

-- ATM Auszahlung (NUI)
ESX.RegisterServerCallback('DarkRoses_Banking:atmWithdraw', function(source, cb, data)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then 
        cb({success = false, message = 'Spieler nicht gefunden'})
        return
    end
    
    local iban = data.iban
    local amount = tonumber(data.amount)
    local atmId = data.atmId
    
    if not iban or not amount or not atmId then
        cb({success = false, message = 'Ungültige Daten'})
        return
    end
    
    local success, result = ATMSystem.Withdraw(source, iban, amount, atmId)
    
    if success then
        cb({success = true, newBalance = result})
    else
        cb({success = false, message = result})
    end
end)

-- ATM Überweisung (NUI)
ESX.RegisterServerCallback('DarkRoses_Banking:atmTransfer', function(source, cb, data)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then 
        cb({success = false, message = 'Spieler nicht gefunden'})
        return
    end
    
    local fromIban = data.fromIban
    local toIban = data.toIban
    local amount = tonumber(data.amount)
    local description = data.description or 'ATM Überweisung'
    local atmId = data.atmId
    
    if not fromIban or not toIban or not amount or not atmId then
        cb({success = false, message = 'Ungültige Daten'})
        return
    end
    
    local success, result = ATMSystem.Transfer(source, fromIban, toIban, amount, description, atmId)
    
    if success then
        -- Hole neue Balance für das Quellkonto
        local account = Database.GetAccountByIBAN(fromIban)
        local newBalance = account and account.balance or 0
        cb({success = true, newBalance = newBalance})
    else
        cb({success = false, message = result})
    end
end)