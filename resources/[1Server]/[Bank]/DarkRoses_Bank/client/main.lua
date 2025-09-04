ESX = exports['es_extended']:getSharedObject()

-- Warte bis Spieler geladen ist
CreateThread(function()
    while ESX.GetPlayerData().job == nil do
        Wait(100)
    end
    
    -- Initialisiere Target System
    TargetSystem.InitializeBankZones()
    TargetSystem.InitializeATMTargets()
    
    print('^2[DarkRoses Banking]^7 Client-System initialisiert')
end)

-- Resource Stop Handler
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    
    -- Cleanup
    TargetSystem.Cleanup()
    UIHandler.CloseUI()
end)

-- *** WICHTIG: KEINE NUI CALLBACKS HIER! ***
-- Alle NUI Callbacks sind in client/functions/ui_handler.lua registriert
-- Das verhindert doppelte Ausführung der Funktionen

-- Key Bindings (Optional - für schnellen Zugriff)
RegisterKeyMapping('banking', 'Öffne Banking Menü', 'keyboard', '')

-- Events für UI
RegisterNetEvent('DarkRoses_Banking:openUI')
AddEventHandler('DarkRoses_Banking:openUI', function()
    UIHandler.OpenBankUI()
end)

RegisterNetEvent('DarkRoses_Banking:updateUI')
AddEventHandler('DarkRoses_Banking:updateUI', function()
    UIHandler.UpdateUI()
end)

RegisterNetEvent('DarkRoses_Banking:openAdminPanel')
AddEventHandler('DarkRoses_Banking:openAdminPanel', function()
    UIHandler.OpenAdminPanel()
end)

RegisterNetEvent('DarkRoses_Banking:showAccounts')
AddEventHandler('DarkRoses_Banking:showAccounts', function(accounts)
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
    Notifications.Show('Kontoinformationen in der Konsole (F8)', 'primary')
end)

-- Debug Commands (nur wenn Debug aktiviert)
if Config.Debug then
    RegisterCommand('banking_debug', function()
        print('^3=== DarkRoses Banking Debug ===^7')
        
        ESX.TriggerServerCallback('DarkRoses_Banking:getAccounts', function(accounts)
            if accounts then
                print('Konten gefunden:', #accounts)
                for i = 1, #accounts do
                    local acc = accounts[i]
                    print(string.format('  [%d] %s - $%d (%s)', 
                        i, 
                        acc.iban, 
                        acc.balance, 
                        acc.account_type
                    ))
                end
            else
                print('Keine Konten gefunden')
            end
        end)
    end, false)
    
    RegisterCommand('banking_test_notify', function()
        Notifications.Show('Test Notification', 'success')
    end, false)
end