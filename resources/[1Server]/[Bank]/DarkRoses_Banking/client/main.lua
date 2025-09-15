ESX = nil
local isInitialized = false

-- Warte bis ESX geladen ist
CreateThread(function()
    while ESX == nil do
        ESX = exports['es_extended']:getSharedObject()
        Wait(100)
    end
    
    -- Warte bis Spieler geladen ist
    while ESX.GetPlayerData().job == nil do
        Wait(500)
    end
    
    -- Zusätzliche Sicherheit - warte bis Spieler gespawnt ist
    while not ESX.IsPlayerLoaded() do
        Wait(1000)
    end
    
    -- Verhindere doppelte Initialisierung
    if isInitialized then
        return
    end
    
    print('^2[DarkRoses Banking]^7 Client wird initialisiert...')
    
    -- Sichere Initialisierung mit Error Handling
    CreateThread(function()
        Wait(3000) -- Extra Wartezeit für Stabilität
        
        if isInitialized then
            return
        end
        
        -- Initialisiere Bank Target System
        local success1, error1 = pcall(function()
            if TargetSystem and TargetSystem.InitializeBankZones then
                TargetSystem.InitializeBankZones()
            else
                print('^1[DarkRoses Banking]^7 TargetSystem nicht verfügbar')
            end
        end)
        
        if not success1 then
            print('^1[DarkRoses Banking]^7 Fehler beim Initialisieren der Bank Targets: ' .. tostring(error1))
        end
        
        Wait(1000) -- Pause zwischen Initialisierungen
        
        -- Initialisiere ATM Target System
        local success2, error2 = pcall(function()
            if ATMHandler and ATMHandler.InitializeATMTargets then
                ATMHandler.InitializeATMTargets()
            else
                print('^1[DarkRoses Banking]^7 ATMHandler nicht verfügbar')
            end
        end)
        
        if success1 and success2 then
            isInitialized = true
            print('^2[DarkRoses Banking]^7 Client-System erfolgreich initialisiert')
        else
            if not success2 then
                print('^1[DarkRoses Banking]^7 Fehler beim Initialisieren der ATM Targets: ' .. tostring(error2))
            end
        end
    end)
end)

-- Resource Stop Handler
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    
    -- Sichere Cleanup
    pcall(function()
        if TargetSystem and TargetSystem.Cleanup then
            TargetSystem.Cleanup()
        end
    end)
    
    pcall(function()
        if UIHandler and UIHandler.CloseUI then
            UIHandler.CloseUI()
        end
    end)
    
    pcall(function()
        if ATMHandler and ATMHandler.CloseATMUI then
            ATMHandler.CloseATMUI()
        end
    end)
    
    isInitialized = false
    print('^2[DarkRoses Banking]^7 Client-System heruntergefahren')
end)

-- Sichere Event Handler
RegisterNetEvent('DarkRoses_Banking:openUI', function()
    if UIHandler and UIHandler.OpenBankUI then
        UIHandler.OpenBankUI()
    end
end)

RegisterNetEvent('DarkRoses_Banking:updateUI', function()
    if UIHandler and UIHandler.UpdateUI then
        UIHandler.UpdateUI()
    end
end)

RegisterNetEvent('DarkRoses_Banking:updateATMUI', function()
    SendNUIMessage({
        action = 'updateATMUI'
    })
end)

RegisterNetEvent('DarkRoses_Banking:openAdminPanel', function()
    if UIHandler and UIHandler.OpenAdminPanel then
        UIHandler.OpenAdminPanel()
    end
end)

RegisterNetEvent('DarkRoses_Banking:showAccounts', function(accounts)
    if not accounts then return end
    
    local text = '^2=== Deine Bankkonten ===^7\n'
    for i = 1, #accounts do
        local acc = accounts[i]
        local status = acc.is_frozen == 1 and '^1[EINGEFROREN]^7' or '^2[AKTIV]^7'
        text = text .. string.format('\n%s - %s %s\n  Balance: $%d\n  Typ: %s\n', 
            acc.iban, 
            acc.account_name, 
            status,
            acc.balance,
            acc.account_type
        )
    end
    print(text)
    
    if Notifications and Notifications.Show then
        Notifications.Show('Kontoinformationen in der Konsole (F8)', 'primary')
    end
end)

-- ATM spezifische Events
RegisterNetEvent('DarkRoses_Banking:openATMMenu', function(atmId)
    if ATMHandler and ATMHandler.OpenATMMenu then
        ATMHandler.OpenATMMenu(atmId)
    end
end)

RegisterNetEvent('DarkRoses_Banking:showATMInfo', function(atmId)
    if ATMHandler and ATMHandler.ShowATMInfo then
        ATMHandler.ShowATMInfo(atmId)
    end
end)

-- Debug Commands (nur wenn Debug aktiviert)
if Config and Config.Debug then
    RegisterCommand('resource_debug', function()
        print('^3=== Resource Debug ===^7')
        print('Resource Name:', GetCurrentResourceName())
        print('ESX Status:', ESX and 'Geladen' or 'Nicht geladen')
        print('Initialized:', isInitialized and 'Ja' or 'Nein')
        print('Player Loaded:', ESX and ESX.IsPlayerLoaded() or 'Unbekannt')
        
        if ESX then
            local playerData = ESX.GetPlayerData()
            print('Job:', playerData.job and playerData.job.name or 'Unbekannt')
        end
    end, false)
    
    RegisterCommand('banking_reinit', function()
        if isInitialized then
            print('^3[Debug]^7 Banking bereits initialisiert')
            return
        end
        
        print('^3[Debug]^7 Versuche Banking neu zu initialisieren...')
        
        CreateThread(function()
            Wait(1000)
            
            pcall(function()
                if TargetSystem and TargetSystem.InitializeBankZones then
                    TargetSystem.InitializeBankZones()
                end
            end)
            
            Wait(1000)
            
            pcall(function()
                if ATMHandler and ATMHandler.InitializeATMTargets then
                    ATMHandler.InitializeATMTargets()
                end
            end)
            
            isInitialized = true
            print('^2[Debug]^7 Banking neu initialisiert')
        end)
    end, false)
end