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

-- NUI Callbacks - HIER IST DAS PROBLEM - Diese müssen registriert werden!

-- Konto erstellen
RegisterNUICallback('createAccount', function(data, cb)
    print('[DEBUG] createAccount callback called with data:', json.encode(data))
    TriggerServerEvent('DarkRoses_Banking:createAccount', data.accountName or '')
    cb('ok')
end)

-- Einzahlung
RegisterNUICallback('deposit', function(data, cb)
    local amount = tonumber(data.amount)
    if not amount or amount <= 0 then
        cb('error')
        return
    end
    
    TriggerServerEvent('DarkRoses_Banking:deposit', data.iban, amount)
    cb('ok')
end)

-- Auszahlung
RegisterNUICallback('withdraw', function(data, cb)
    local amount = tonumber(data.amount)
    if not amount or amount <= 0 then
        cb('error')
        return
    end
    
    TriggerServerEvent('DarkRoses_Banking:withdraw', data.iban, amount)
    cb('ok')
end)

-- Überweisung
RegisterNUICallback('transfer', function(data, cb)
    local amount = tonumber(data.amount)
    if not amount or amount <= 0 then
        cb('error')
        return
    end
    
    TriggerServerEvent('DarkRoses_Banking:transfer', 
        data.fromIban, 
        data.toIban, 
        amount, 
        data.description
    )
    cb('ok')
end)

-- Transaktionshistorie laden
RegisterNUICallback('getTransactions', function(data, cb)
    ESX.TriggerServerCallback('DarkRoses_Banking:getTransactions', function(transactions)
        cb(transactions or {})
    end, data.iban)
end)

-- Konto löschen
RegisterNUICallback('deleteAccount', function(data, cb)
    TriggerServerEvent('DarkRoses_Banking:deleteAccount', data.iban)
    cb('ok')
end)

-- Konto entsperren
RegisterNUICallback('unfreezeAccount', function(data, cb)
    TriggerServerEvent('DarkRoses_Banking:unfreezeAccount', data.iban)
    cb('ok')
end)

-- UI schließen
RegisterNUICallback('close', function(data, cb)
    SetNuiFocus(false, false)
    SendNUIMessage({action = 'closeUI'})
    cb('ok')
end)

-- Key Bindings (Optional - für schnellen Zugriff)
RegisterKeyMapping('banking', 'Öffne Banking Menü', 'keyboard', '')

-- Events für UI
RegisterNetEvent('DarkRoses_Banking:openUI')
AddEventHandler('DarkRoses_Banking:openUI', function()
    ESX.TriggerServerCallback('DarkRoses_Banking:getAccounts', function(accounts)
        if accounts then
            SetNuiFocus(true, true)
            SendNUIMessage({
                action = 'openBank',
                accounts = accounts,
                config = {
                    maxAccounts = Config.Banking.maxAccountsPerPlayer,
                    firstAccountFree = Config.Banking.firstAccountFree,
                    additionalAccountCost = Config.Banking.additionalAccountCost,
                    weeklyFeePrimary = Config.Banking.weeklyFeePrimary,
                    weeklyFeeSecondary = Config.Banking.weeklyFeeSecondary,
                    maxATMWithdraw = Config.Banking.maxATMWithdraw or 5000
                }
            })
        end
    end)
end)

RegisterNetEvent('DarkRoses_Banking:updateUI')
AddEventHandler('DarkRoses_Banking:updateUI', function()
    ESX.TriggerServerCallback('DarkRoses_Banking:getAccounts', function(accounts)
        if accounts then
            SendNUIMessage({
                action = 'updateAccounts',
                accounts = accounts
            })
        end
    end)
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
end