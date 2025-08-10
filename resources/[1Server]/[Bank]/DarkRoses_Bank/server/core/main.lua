-- Bank System - Server Core Main

ESX = nil

-- ESX Framework laden
ESX = exports["es_extended"]:getSharedObject()

-- Server Event Registrierung
local function RegisterBankEvents()
    -- Account Events
    RegisterNetEvent('bank:createAccount', AccountCreation.HandleCreateAccount)
    RegisterNetEvent('bank:requestAccounts', AccountManagement.HandleRequestAccounts)
    RegisterNetEvent('bank:getAccountInfo', AccountManagement.HandleGetAccountInfo)
    
    -- Balance Operations
    RegisterNetEvent('bank:depositMoney', BalanceOperations.HandleDepositMoney)
    RegisterNetEvent('bank:withdrawMoney', BalanceOperations.HandleWithdrawMoney)
    
    -- Transaction Events
    RegisterNetEvent('bank:getTransactionHistory', TransactionHistory.HandleGetTransactionHistory)
    
    -- Savings Events
    RegisterNetEvent('bank:createSavings', SavingsCreation.HandleCreateSavings)
    RegisterNetEvent('bank:requestSavings', SavingsManagement.HandleRequestSavings)
    RegisterNetEvent('bank:withdrawSavings', SavingsManagement.HandleWithdrawSavings)
    RegisterNetEvent('bank:getSavingsInfo', SavingsManagement.HandleGetSavingsInfo)
end

-- Export Funktionen für andere Ressourcen
local function RegisterExports()
    -- Account Exports
    exports('GetPlayerAccounts', function(source)
        return AccountSystem.GetPlayerAccounts(source)
    end)
    
    exports('GetAccountByIBAN', function(iban)
        return Database.GetAccountByIBAN(iban)
    end)
    
    exports('DepositMoney', function(source, iban, amount)
        return BalanceOperations.DepositMoney(source, iban, amount)
    end)
    
    exports('WithdrawMoney', function(source, iban, amount)
        return BalanceOperations.WithdrawMoney(source, iban, amount)
    end)
    
    -- Savings Exports
    exports('GetPlayerSavings', function(source)
        return SavingsSystem.GetPlayerSavings(source)
    end)
    
    exports('CreateSavingsAccount', function(source, accountIban, savingsName, amount)
        return SavingsCreation.CreateSavingsAccount(source, accountIban, savingsName, amount)
    end)
    
    exports('WithdrawSavings', function(source, savingsId)
        return SavingsManagement.WithdrawSavings(source, savingsId)
    end)
    
    exports('GetSavingsInfo', function(savingsId)
        return SavingsManagement.GetSavingsInfo(savingsId)
    end)
end

-- Server starten
AddEventHandler('onResourceStart', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        -- Warte kurz bis ESX geladen ist
        Citizen.Wait(2000)
        
        if Config.Debug then
            print("^2[BANK CORE] Bank System wird gestartet...^0")
        end
        
        -- Datenbank initialisieren
        Database.CreateTables()
        
        -- Events registrieren
        RegisterBankEvents()
        
        -- Exports registrieren
        RegisterExports()
        
        -- Sparbuch-System starten
        if Config.Savings and Config.Savings.Enabled then
            SavingsInterest.StartInterestTimer()
            if Config.Debug then
                print("^2[BANK CORE] Sparbuch-System aktiviert^0")
            end
        end
        
        -- Gebühren-System starten
        if Config.Fees and Config.Fees.WeeklyCollection then
            FeesSystem.StartFeesTimer()
            if Config.Debug then
                print("^2[BANK CORE] Gebühren-System aktiviert^0")
            end
        end
        
        if Config.Debug then
            print("^2[BANK CORE] Bank System erfolgreich gestartet!^0")
        end
    end
end)

-- Spieler verbunden
RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(playerId, xPlayer)
    if Config.Debug then
        print("[BANK CORE] Spieler " .. xPlayer.getName() .. " verbunden")
    end
end)

-- Resource Stop Handler
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        if Config.Debug then
            print("^1[BANK CORE] Bank System wird gestoppt...^0")
        end
    end
end)