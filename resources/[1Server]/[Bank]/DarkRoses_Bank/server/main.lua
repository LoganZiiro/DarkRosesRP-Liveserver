-- Bank System - Server Main

ESX = nil

-- ESX Framework laden (Neue Methode)
ESX = exports["es_extended"]:getSharedObject()

-- Server Events

-- Konto erstellen
RegisterNetEvent('bank:createAccount')
AddEventHandler('bank:createAccount', function(accountName)
    local source = source
    
    if Config.Debug then
        print("[BANK] Kontoeröffnung angefordert von Spieler " .. source .. " mit Name: " .. (accountName or "NULL"))
    end
    
    local success, message, accountData = AccountSystem.CreateAccount(source, accountName)
    
    if Config.Debug then
        print("[BANK] Kontoeröffnung Ergebnis - Success: " .. tostring(success) .. ", Message: " .. (message or "NULL"))
    end
    
    TriggerClientEvent('bank:accountCreated', source, success, message, accountData)
    
    -- Benachrichtigung senden
    if success then
        TriggerClientEvent('DarkRoses_Notify:Notify', source, 
            "Bank", 
            message, 
            "success", 
            5000, 
            "fas fa-university", 
            "chime.ogg"
        )
    else
        TriggerClientEvent('DarkRoses_Notify:Notify', source, 
            "Bank", 
            message, 
            "error", 
            5000, 
            "fas fa-exclamation-triangle", 
            "error.ogg"
        )
    end
end)

-- Konten laden
RegisterNetEvent('bank:requestAccounts')
AddEventHandler('bank:requestAccounts', function()
    local source = source
    local accounts = AccountSystem.GetPlayerAccounts(source)
    
    if Config.Debug then
        print("[BANK] Sende Konten an Client:")
        for i, account in ipairs(accounts) do
            print(string.format("  Konto %d: IBAN=%s, Balance=%s (Type: %s)", 
                i, account.iban, tostring(account.balance), type(account.balance)))
        end
    end
    
    TriggerClientEvent('bank:receiveAccounts', source, accounts)
end)

-- Geld einzahlen
RegisterNetEvent('bank:depositMoney')
AddEventHandler('bank:depositMoney', function(iban, amount)
    local source = source
    local success, message, newBalance = AccountSystem.DepositMoney(source, iban, amount)
    
    TriggerClientEvent('bank:transactionResult', source, success, message, newBalance, 'deposit')
    
    -- Benachrichtigung
    if success then
        TriggerClientEvent('DarkRoses_Notify:Notify', source, 
            "Einzahlung", 
            Config.Currency .. amount .. " erfolgreich eingezahlt", 
            "success", 
            4000, 
            "fas fa-plus-circle", 
            "money.ogg"
        )
    else
        TriggerClientEvent('DarkRoses_Notify:Notify', source, 
            "Einzahlung", 
            message, 
            "error", 
            5000, 
            "fas fa-exclamation-triangle", 
            "error.ogg"
        )
    end
end)

-- Geld abheben
RegisterNetEvent('bank:withdrawMoney')
AddEventHandler('bank:withdrawMoney', function(iban, amount)
    local source = source
    local success, message, newBalance = AccountSystem.WithdrawMoney(source, iban, amount)
    
    TriggerClientEvent('bank:transactionResult', source, success, message, newBalance, 'withdraw')
    
    -- Benachrichtigung
    if success then
        TriggerClientEvent('DarkRoses_Notify:Notify', source, 
            "Abhebung", 
            Config.Currency .. amount .. " erfolgreich abgehoben", 
            "success", 
            4000, 
            "fas fa-minus-circle", 
            "money.ogg"
        )
    else
        TriggerClientEvent('DarkRoses_Notify:Notify', source, 
            "Abhebung", 
            message, 
            "error", 
            5000, 
            "fas fa-exclamation-triangle", 
            "error.ogg"
        )
    end
end)

-- Account-Info abrufen
RegisterNetEvent('bank:getAccountInfo')
AddEventHandler('bank:getAccountInfo', function(iban)
    local source = source
    local accountInfo = AccountSystem.GetAccountInfo(iban)
    
    TriggerClientEvent('bank:receiveAccountInfo', source, accountInfo)
end)

-- Transaktionshistorie abrufen
RegisterNetEvent('bank:getTransactionHistory')
AddEventHandler('bank:getTransactionHistory', function(iban, limit)
    local source = source
    local transactions = Database.GetTransactionHistory(iban, limit)
    
    TriggerClientEvent('bank:receiveTransactionHistory', source, transactions)
end)

-- ===== SPARBUCH EVENTS =====

-- Sparbuch erstellen
RegisterNetEvent('bank:createSavings')
AddEventHandler('bank:createSavings', function(accountIban, savingsName, amount)
    local source = source
    
    if Config.Debug then
        print(string.format("[BANK] Sparbuch-Erstellung angefordert: Konto=%s, Name=%s, Betrag=%s", 
            accountIban or "NULL", savingsName or "NULL", tostring(amount)))
    end
    
    local success, message, savingsData = SavingsSystem.CreateSavingsAccount(source, accountIban, savingsName, amount)
    
    if Config.Debug then
        print("[BANK] Sparbuch-Erstellung Ergebnis - Success: " .. tostring(success) .. ", Message: " .. (message or "NULL"))
    end
    
    TriggerClientEvent('bank:savingsCreated', source, success, message, savingsData)
    
    -- Benachrichtigung senden
    if success then
        TriggerClientEvent('DarkRoses_Notify:Notify', source, 
            "Sparbuch", 
            message, 
            "success", 
            5000, 
            "fas fa-piggy-bank", 
            "chime.ogg"
        )
    else
        TriggerClientEvent('DarkRoses_Notify:Notify', source, 
            "Sparbuch", 
            message, 
            "error", 
            5000, 
            "fas fa-exclamation-triangle", 
            "error.ogg"
        )
    end
end)

-- Sparbücher laden
RegisterNetEvent('bank:requestSavings')
AddEventHandler('bank:requestSavings', function()
    local source = source
    local savings = SavingsSystem.GetPlayerSavings(source)
    
    if Config.Debug then
        print("[BANK] Sende Sparbücher an Client:")
        for i, saving in ipairs(savings) do
            print(string.format("  Sparbuch %d: Name=%s, Betrag=%s, Fällig=%s", 
                i, saving.savings_name, tostring(saving.current_amount), tostring(saving.is_ready_for_withdrawal)))
        end
    end
    
    TriggerClientEvent('bank:receiveSavings', source, savings)
end)

-- Sparbuch auflösen
RegisterNetEvent('bank:withdrawSavings')
AddEventHandler('bank:withdrawSavings', function(savingsId)
    local source = source
    local success, message, savingsData = SavingsSystem.WithdrawSavings(source, savingsId)
    
    TriggerClientEvent('bank:savingsWithdrawn', source, success, message, savingsData)
    
    -- Benachrichtigung
    if success then
        local interestMessage = ""
        if savingsData.wasMatured and savingsData.interestEarned > 0 then
            interestMessage = string.format(" (inkl. %s%s Zinsen)", Config.Currency, 
                math.floor(savingsData.interestEarned * 100) / 100)
        end
        
        TriggerClientEvent('DarkRoses_Notify:Notify', source, 
            "Sparbuch aufgelöst", 
            string.format("%s%s erfolgreich ausgezahlt%s", Config.Currency, 
                math.floor(savingsData.finalAmount * 100) / 100, interestMessage), 
            "success", 
            6000, 
            "fas fa-piggy-bank", 
            "money.ogg"
        )
    else
        TriggerClientEvent('DarkRoses_Notify:Notify', source, 
            "Sparbuch", 
            message, 
            "error", 
            5000, 
            "fas fa-exclamation-triangle", 
            "error.ogg"
        )
    end
end)

-- Sparbuch-Info abrufen
RegisterNetEvent('bank:getSavingsInfo')
AddEventHandler('bank:getSavingsInfo', function(savingsId)
    local source = source
    local savingsInfo = SavingsSystem.GetSavingsInfo(savingsId)
    
    TriggerClientEvent('bank:receiveSavingsInfo', source, savingsInfo)
end)

-- Server starten
AddEventHandler('onResourceStart', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        -- Warte kurz bis ESX geladen ist
        Citizen.Wait(2000)
        
        if Config.Debug then
            print("^2[BANK] Bank System wird gestartet...^0")
        end
        
        -- Datenbank initialisieren
        Database.CreateTables()
        
        -- Sparbuch-System starten
        if Config.Savings and Config.Savings.Enabled then
            if Config.Debug then
                print("^2[BANK] Sparbuch-System aktiviert^0")
            end
        end
        
        if Config.Debug then
            print("^2[BANK] Bank System erfolgreich gestartet!^0")
        end
    end
end)

-- Spieler verbunden
RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(playerId, xPlayer)
    if Config.Debug then
        print("[BANK] Spieler " .. xPlayer.getName() .. " verbunden")
    end
end)

-- Export Funktionen für andere Ressourcen
exports('GetPlayerAccounts', function(source)
    return AccountSystem.GetPlayerAccounts(source)
end)

exports('GetAccountByIBAN', function(iban)
    return Database.GetAccountByIBAN(iban)
end)

exports('DepositMoney', function(source, iban, amount)
    return AccountSystem.DepositMoney(source, iban, amount)
end)

exports('WithdrawMoney', function(source, iban, amount)
    return AccountSystem.WithdrawMoney(source, iban, amount)
end)

-- SPARBUCH EXPORTS
exports('GetPlayerSavings', function(source)
    return SavingsSystem.GetPlayerSavings(source)
end)

exports('CreateSavingsAccount', function(source, accountIban, savingsName, amount)
    return SavingsSystem.CreateSavingsAccount(source, accountIban, savingsName, amount)
end)

exports('WithdrawSavings', function(source, savingsId)
    return SavingsSystem.WithdrawSavings(source, savingsId)
end)

exports('GetSavingsInfo', function(savingsId)
    return SavingsSystem.GetSavingsInfo(savingsId)
end)

-- Admin Commands erweitern
RegisterCommand('bank:info', function(source, args, rawCommand)
    if source == 0 or IsPlayerAceAllowed(source, "bank.admin") then
        -- Statistiken ausgeben
        local accountCount = MySQL.scalar.await("SELECT COUNT(*) FROM bank_accounts WHERE is_active = TRUE")
        local savingsCount = MySQL.scalar.await("SELECT COUNT(*) FROM bank_savings WHERE is_active = TRUE")
        local totalBalance = MySQL.scalar.await("SELECT SUM(balance) FROM bank_accounts WHERE is_active = TRUE") or 0
        local totalSavings = MySQL.scalar.await("SELECT SUM(current_amount) FROM bank_savings WHERE is_active = TRUE") or 0
        
        local stats = string.format([[
^2[BANK STATISTIKEN]^0
Aktive Konten: %d
Aktive Sparbücher: %d
Gesamtes Kontoguthaben: %s%s
Gesamtes Sparguthaben: %s%s
        ]], accountCount or 0, savingsCount or 0, 
            Config.Currency, totalBalance, 
            Config.Currency, totalSavings)
        
        if source ~= 0 then
            TriggerClientEvent('chat:addMessage', source, {
                color = {0, 255, 0},
                multiline = true,
                args = {"Bank System", stats}
            })
        else
            print(stats)
        end
    end
end, false)