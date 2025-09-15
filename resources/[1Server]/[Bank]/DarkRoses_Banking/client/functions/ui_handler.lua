UIHandler = {}

local isUIOpen = false
local currentUIType = nil

-- Öffne Bank UI
function UIHandler.OpenBankUI()
    if isUIOpen then return end
    
    ESX.TriggerServerCallback('DarkRoses_Banking:getAccounts', function(accounts)
        if not accounts then
            Notifications.Show('Fehler beim Laden der Konten', 'error')
            return
        end
        
        isUIOpen = true
        currentUIType = 'bank'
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
                maxATMWithdraw = Config.Banking.maxWithdraw or 100000
            }
        })
    end)
end

-- Öffne ATM UI
function UIHandler.OpenATMUI()
    if isUIOpen then return end
    
    ESX.TriggerServerCallback('DarkRoses_Banking:getAccounts', function(accounts)
        if not accounts then
            Notifications.Show('Fehler beim Laden der Konten', 'error')
            return
        end
        
        isUIOpen = true
        currentUIType = 'atm'
        SetNuiFocus(true, true)
        
        SendNUIMessage({
            action = 'openATM',
            accounts = accounts,
            config = {
                maxWithdraw = Config.Banking.maxWithdraw or 100000,
                minWithdraw = Config.Banking.minWithdraw
            }
        })
    end)
end

-- Schließe UI - HIER IST DIE DIREKTE LÖSUNG
function UIHandler.CloseUI()
    if not isUIOpen then return end
    
    -- SOFORT Animation stoppen - DIREKT hier
    local playerPed = PlayerPedId()
    if DoesEntityExist(playerPed) then
        ClearPedTasksImmediately(playerPed)
        print('^2[DarkRoses Banking]^7 Animation direkt gestoppt')
    end
    
    isUIOpen = false
    currentUIType = nil
    SetNuiFocus(false, false)
    
    SendNUIMessage({
        action = 'closeUI'
    })
end

-- Update UI
function UIHandler.UpdateUI()
    if not isUIOpen then return end
    
    ESX.TriggerServerCallback('DarkRoses_Banking:getAccounts', function(accounts)
        if accounts then
            SendNUIMessage({
                action = 'updateAccounts',
                accounts = accounts
            })
        end
    end)
end

-- Admin Panel
function UIHandler.OpenAdminPanel()
    if isUIOpen then return end
    
    ESX.TriggerServerCallback('DarkRoses_Banking:isAdmin', function(isAdmin)
        if not isAdmin then
            Notifications.Show('Keine Berechtigung', 'error')
            return
        end
        
        ESX.TriggerServerCallback('DarkRoses_Banking:getAllAccountsAdmin', function(accounts)
            if not accounts then
                Notifications.Show('Fehler beim Laden der Daten', 'error')
                return
            end
            
            isUIOpen = true
            currentUIType = 'admin'
            SetNuiFocus(true, true)
            
            SendNUIMessage({
                action = 'openAdmin',
                accounts = accounts
            })
        end)
    end)
end

-- NUI Callbacks

-- Konto erstellen
RegisterNUICallback('createAccount', function(data, cb)
    print('[DEBUG] NUI createAccount callback received:', json.encode(data))
    TriggerServerEvent('DarkRoses_Banking:createAccount', data.accountName or '')
    cb('ok')
end)

-- Einzahlung
RegisterNUICallback('deposit', function(data, cb)
    local amount = tonumber(data.amount)
    if not amount or amount <= 0 then
        Notifications.Show('Ungültiger Betrag', 'error')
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
        Notifications.Show('Ungültiger Betrag', 'error')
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
        Notifications.Show('Ungültiger Betrag', 'error')
        cb('error')
        return
    end
    
    -- Validiere Ziel-IBAN
    ESX.TriggerServerCallback('DarkRoses_Banking:validateIBAN', function(valid, accountName)
        if valid then
            TriggerServerEvent('DarkRoses_Banking:transfer', 
                data.fromIban, 
                data.toIban, 
                amount, 
                data.description
            )
            cb('ok')
        else
            Notifications.Show('Ungültige Ziel-IBAN: ' .. (accountName or 'Unbekannt'), 'error')
            cb('error')
        end
    end, data.toIban)
end)

-- Transaktionshistorie laden
RegisterNUICallback('getTransactions', function(data, cb)
    ESX.TriggerServerCallback('DarkRoses_Banking:getTransactions', function(transactions)
        if transactions then
            cb(transactions)
        else
            cb({})
        end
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

-- UI schließen - AUCH HIER Animation stoppen
RegisterNUICallback('close', function(data, cb)
    print('^3[DarkRoses Banking]^7 NUI Close Callback')
    
    -- Animation auch hier stoppen
    local playerPed = PlayerPedId()
    if DoesEntityExist(playerPed) then
        ClearPedTasksImmediately(playerPed)
        print('^2[DarkRoses Banking]^7 Animation via NUI Callback gestoppt')
    end
    
    UIHandler.CloseUI()
    cb('ok')
end)

-- ESC Handler - AUCH HIER Animation stoppen
RegisterNUICallback('escape', function(data, cb)
    print('^3[DarkRoses Banking]^7 NUI Escape Callback')
    
    -- Animation auch hier stoppen
    local playerPed = PlayerPedId()
    if DoesEntityExist(playerPed) then
        ClearPedTasksImmediately(playerPed)
        print('^2[DarkRoses Banking]^7 Animation via ESC gestoppt')
    end
    
    UIHandler.CloseUI()
    cb('ok')
end)

-- Events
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

-- Export Funktionen
exports('OpenBankUI', UIHandler.OpenBankUI)
exports('OpenATMUI', UIHandler.OpenATMUI)
exports('CloseUI', UIHandler.CloseUI)