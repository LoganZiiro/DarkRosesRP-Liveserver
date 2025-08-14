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

-- Key Bindings (Optional - für schnellen Zugriff)
RegisterKeyMapping('banking', 'Öffne Banking Menü', 'keyboard', '')

-- Debug Commands (nur wenn Debug aktiviert)
if Config.Debug then
    RegisterCommand('banking_debug', function()
        print('^3=== DarkRoses Banking Debug ===^7')
        print('UI Open:', isUIOpen)
        print('UI Type:', currentUIType)
        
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
end