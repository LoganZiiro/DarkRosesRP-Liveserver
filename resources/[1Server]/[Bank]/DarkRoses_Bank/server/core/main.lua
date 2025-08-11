-- ===========================
-- BANK SYSTEM - SERVER MAIN (KORRIGIERT)
-- ===========================

-- ESX Framework
ESX = exports["es_extended"]:getSharedObject()

-- Debug-Ausgaben
if Config.Debug then
    print("^2[BANK SERVER] Server wird initialisiert...^7")
end

-- ===========================
-- BANK DATA REQUEST EVENTS (KORRIGIERT)
-- ===========================

-- Konten-Daten anfordern
RegisterNetEvent('bank:requestAccounts')
AddEventHandler('bank:requestAccounts', function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    
    if not xPlayer then 
        if Config.Debug then
            print("^1[BANK SERVER] Kein xPlayer gefunden für ID: " .. src .. "^7")
        end
        return 
    end
    
    if Config.Debug then
        print("^3[BANK SERVER] Kontodaten angefordert von: " .. xPlayer.getName() .. "^7")
    end
    
    -- Accounts von Database laden
    if Database and Database.GetPlayerAccounts then
        Database.GetPlayerAccounts(xPlayer.identifier, function(accounts)
            if Config.Debug then
                print("^3[BANK SERVER] Gefunden: " .. #accounts .. " Konten für " .. xPlayer.getName() .. "^7")
                for i, account in ipairs(accounts) do
                    print(string.format("^3  - Konto %d: %s (%s) - Balance: $%.2f^7", 
                        i, account.account_name, account.iban, account.balance))
                end
            end
            
            -- DataBridge verwenden für Formatierung
            if DataBridge then
                accounts = DataBridge.FormatAccountsForFrontend(accounts)
                if Config.Debug then
                    print("^3[BANK SERVER] Accounts durch DataBridge formatiert^7")
                end
            end
            
            -- KORRIGIERTER EVENT-NAME
            TriggerClientEvent('bank:accountsData', src, accounts)
        end)
    else
        if Config.Debug then
            print("^1[BANK SERVER] Database.GetPlayerAccounts nicht gefunden!^7")
        end
        -- Fallback: Leere Liste senden
        TriggerClientEvent('bank:accountsData', src, {})
    end
end)

-- Sparbuch-Daten anfordern
RegisterNetEvent('bank:requestSavings')
AddEventHandler('bank:requestSavings', function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    
    if not xPlayer then 
        if Config.Debug then
            print("^1[BANK SERVER] Kein xPlayer gefunden für ID: " .. src .. "^7")
        end
        return 
    end
    
    if Config.Debug then
        print("^3[BANK SERVER] Sparbuch-Daten angefordert von: " .. xPlayer.getName() .. "^7")
    end
    
    -- Savings von Database laden
    if Database and Database.GetPlayerSavings then
        Database.GetPlayerSavings(xPlayer.identifier, function(savings)
            if Config.Debug then
                print("^3[BANK SERVER] Gefunden: " .. #savings .. " Sparbücher für " .. xPlayer.getName() .. "^7")
                for i, saving in ipairs(savings) do
                    print(string.format("^3  - Sparbuch %d: %s - Balance: $%.2f^7", 
                        i, saving.savings_name, saving.balance))
                end
            end
            
            -- DataBridge verwenden für Formatierung
            if DataBridge then
                savings = DataBridge.FormatSavingsForFrontend(savings)
                if Config.Debug then
                    print("^3[BANK SERVER] Savings durch DataBridge formatiert^7")
                end
            end
            
            -- KORRIGIERTER EVENT-NAME
            TriggerClientEvent('bank:savingsData', src, savings)
        end)
    else
        if Config.Debug then
            print("^1[BANK SERVER] Database.GetPlayerSavings nicht gefunden!^7")
        end
        -- Fallback: Leere Liste senden
        TriggerClientEvent('bank:savingsData', src, {})
    end
end)

-- Transaction History anfordern
RegisterNetEvent('bank:requestTransactionHistory')
AddEventHandler('bank:requestTransactionHistory', function(accountId)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    
    if not xPlayer then return end
    
    if Config.Debug then
        print("^3[BANK SERVER] Transaction History angefordert für Konto: " .. (accountId or "alle") .. "^7")
    end
    
    -- TODO: Transaction History Database-Funktion implementieren
    -- Vorerst als leeres Array
    TriggerClientEvent('bank:transactionHistory', src, {})
end)

-- ===========================
-- ACCOUNT OPERATIONS (KORRIGIERT)
-- ===========================

-- Konto erstellen
RegisterNetEvent('bank:createAccount')
AddEventHandler('bank:createAccount', function(accountName)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    
    if not xPlayer then return end
    
    if Config.Debug then
        print("^3[BANK SERVER] Konto-Erstellung: " .. accountName .. " für " .. xPlayer.getName() .. "^7")
    end
    
    if AccountSystem and AccountSystem.CreateAccount then
        AccountSystem.CreateAccount(xPlayer.identifier, accountName, function(success, message, newAccount)
            if success then
                TriggerClientEvent('bank:notification', src, message, 'success')
                
                -- Aktualisierte Kontoliste senden
                Citizen.SetTimeout(500, function()
                    Database.GetPlayerAccounts(xPlayer.identifier, function(accounts)
                        if DataBridge then
                            accounts = DataBridge.FormatAccountsForFrontend(accounts)
                        end
                        TriggerClientEvent('bank:accountsData', src, accounts)
                    end)
                end)
            else
                TriggerClientEvent('bank:notification', src, message, 'error')
            end
        end)
    else
        if Config.Debug then
            print("^1[BANK SERVER] AccountSystem.CreateAccount nicht gefunden!^7")
        end
        TriggerClientEvent('bank:notification', src, 'Kontoerstellung nicht verfügbar', 'error')
    end
end)

-- Geld einzahlen
RegisterNetEvent('bank:depositMoney')
AddEventHandler('bank:depositMoney', function(accountId, amount)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    
    if not xPlayer then return end
    
    amount = tonumber(amount)
    accountId = tonumber(accountId)
    
    if not amount or amount <= 0 or not accountId then
        TriggerClientEvent('bank:notification', src, 'Ungültige Eingabe', 'error')
        return
    end
    
    if Config.Debug then
        print(string.format("^3[BANK SERVER] Einzahlung: $%.2f auf Konto %d^7", amount, accountId))
    end
    
    if BalanceOperations and BalanceOperations.DepositMoney then
        BalanceOperations.DepositMoney(xPlayer.identifier, accountId, amount, function(success, message)
            TriggerClientEvent('bank:notification', src, message, success and 'success' or 'error')
            
            if success then
                -- Aktualisierte Kontodaten senden
                Citizen.SetTimeout(200, function()
                    Database.GetPlayerAccounts(xPlayer.identifier, function(accounts)
                        if DataBridge then
                            accounts = DataBridge.FormatAccountsForFrontend(accounts)
                        end
                        TriggerClientEvent('bank:accountsData', src, accounts)
                    end)
                end)
            end
        end)
    else
        if Config.Debug then
            print("^1[BANK SERVER] BalanceOperations.DepositMoney nicht gefunden!^7")
        end
        TriggerClientEvent('bank:notification', src, 'Einzahlung nicht verfügbar', 'error')
    end
end)

-- Geld abheben
RegisterNetEvent('bank:withdrawMoney')
AddEventHandler('bank:withdrawMoney', function(accountId, amount)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    
    if not xPlayer then return end
    
    amount = tonumber(amount)
    accountId = tonumber(accountId)
    
    if not amount or amount <= 0 or not accountId then
        TriggerClientEvent('bank:notification', src, 'Ungültige Eingabe', 'error')
        return
    end
    
    if Config.Debug then
        print(string.format("^3[BANK SERVER] Abhebung: $%.2f von Konto %d^7", amount, accountId))
    end
    
    if BalanceOperations and BalanceOperations.WithdrawMoney then
        BalanceOperations.WithdrawMoney(xPlayer.identifier, accountId, amount, function(success, message)
            TriggerClientEvent('bank:notification', src, message, success and 'success' or 'error')
            
            if success then
                -- Aktualisierte Kontodaten senden
                Citizen.SetTimeout(200, function()
                    Database.GetPlayerAccounts(xPlayer.identifier, function(accounts)
                        if DataBridge then
                            accounts = DataBridge.FormatAccountsForFrontend(accounts)
                        end
                        TriggerClientEvent('bank:accountsData', src, accounts)
                    end)
                end)
            end
        end)
    else
        if Config.Debug then
            print("^1[BANK SERVER] BalanceOperations.WithdrawMoney nicht gefunden!^7")
        end
        TriggerClientEvent('bank:notification', src, 'Abhebung nicht verfügbar', 'error')
    end
end)

-- Geld überweisen
RegisterNetEvent('bank:transferMoney')
AddEventHandler('bank:transferMoney', function(fromAccountId, toAccountNumber, amount)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    
    if not xPlayer then return end
    
    amount = tonumber(amount)
    fromAccountId = tonumber(fromAccountId)
    
    if not amount or amount <= 0 or not fromAccountId or not toAccountNumber then
        TriggerClientEvent('bank:notification', src, 'Ungültige Eingabe', 'error')
        return
    end
    
    if Config.Debug then
        print(string.format("^3[BANK SERVER] Überweisung: $%.2f von Konto %d an %s^7", 
            amount, fromAccountId, toAccountNumber))
    end
    
    if TransferSystem and TransferSystem.TransferMoney then
        TransferSystem.TransferMoney(xPlayer.identifier, fromAccountId, toAccountNumber, amount, function(success, message)
            TriggerClientEvent('bank:notification', src, message, success and 'success' or 'error')
            
            if success then
                -- Aktualisierte Kontodaten senden
                Citizen.SetTimeout(200, function()
                    Database.GetPlayerAccounts(xPlayer.identifier, function(accounts)
                        if DataBridge then
                            accounts = DataBridge.FormatAccountsForFrontend(accounts)
                        end
                        TriggerClientEvent('bank:accountsData', src, accounts)
                    end)
                end)
            end
        end)
    else
        if Config.Debug then
            print("^1[BANK SERVER] TransferSystem.TransferMoney nicht gefunden!^7")
        end
        TriggerClientEvent('bank:notification', src, 'Überweisung nicht verfügbar', 'error')
    end
end)

-- ===========================
-- SAVINGS OPERATIONS (KORRIGIERT)
-- ===========================

-- Sparbuch erstellen
RegisterNetEvent('bank:createSavings')
AddEventHandler('bank:createSavings', function(accountIban, savingsName, amount)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    
    if not xPlayer then return end
    
    if Config.Debug then
        print("^3[BANK SERVER] Sparbuch-Erstellung: " .. savingsName .. " für " .. xPlayer.getName() .. "^7")
    end
    
    if SavingsSystem and SavingsSystem.CreateSavings then
        SavingsSystem.CreateSavings(xPlayer.identifier, accountIban, savingsName, amount, function(success, message, newSavings)
            TriggerClientEvent('bank:notification', src, message, success and 'success' or 'error')
            
            if success then
                -- Aktualisierte Listen senden
                Citizen.SetTimeout(500, function()
                    -- Konten und Sparbücher neu laden
                    Database.GetPlayerAccounts(xPlayer.identifier, function(accounts)
                        if DataBridge then
                            accounts = DataBridge.FormatAccountsForFrontend(accounts)
                        end
                        TriggerClientEvent('bank:accountsData', src, accounts)
                    end)
                    
                    Database.GetPlayerSavings(xPlayer.identifier, function(savings)
                        if DataBridge then
                            savings = DataBridge.FormatSavingsForFrontend(savings)
                        end
                        TriggerClientEvent('bank:savingsData', src, savings)
                    end)
                end)
            end
        end)
    else
        if Config.Debug then
            print("^1[BANK SERVER] SavingsSystem.CreateSavings nicht gefunden!^7")
        end
        TriggerClientEvent('bank:notification', src, 'Sparbuch-Erstellung nicht verfügbar', 'error')
    end
end)

-- ===========================
-- PLAYER EVENT HANDLER
-- ===========================

-- Player Loaded Event
RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(playerId, xPlayer)
    if Config.Debug then
        print(string.format("^2[BANK SERVER] Spieler geladen: %s^7", xPlayer.getName()))
    end
end)

-- ===========================
-- TESTING & DEBUG COMMANDS
-- ===========================

if Config.Debug then
    RegisterCommand('banktest', function(source, args, rawCommand)
        local xPlayer = ESX.GetPlayerFromId(source)
        if not xPlayer then return end
        
        print("^3[BANK DEBUG] Test-Accounts für " .. xPlayer.getName() .. "^7")
        
        -- Test Account-Daten
        if Database and Database.GetPlayerAccounts then
            Database.GetPlayerAccounts(xPlayer.identifier, function(accounts)
                print("^3[BANK DEBUG] Raw Database Accounts:^7")
                for i, account in ipairs(accounts) do
                    print(string.format("^3  Account %d: ID=%s, Name=%s, Balance=%.2f^7", 
                        i, account.id, account.account_name, account.balance))
                end
                
                if DataBridge then
                    local formatted = DataBridge.FormatAccountsForFrontend(accounts)
                    print("^3[BANK DEBUG] Formatted Accounts:^7")
                    for i, account in ipairs(formatted) do
                        print(string.format("^3  Formatted %d: ID=%s, Name=%s, IBAN=%s, Balance=%.2f^7", 
                            i, account.id, account.account_name, account.iban, account.balance))
                    end
                end
            end)
        end
    end, false)
end

print("^2[BANK SERVER] Server Main vollständig geladen^7")