-- Bank System - Client Main mit ox_target

-- ESX Framework laden (Neue Methode)
ESX = exports["es_extended"]:getSharedObject()

local PlayerData = {}

Citizen.CreateThread(function()
    while ESX.GetPlayerData().job == nil do
        Citizen.Wait(10)
    end
    
    PlayerData = ESX.GetPlayerData()
end)

-- Player Data Update
RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
    PlayerData = xPlayer
end)

RegisterNetEvent('esx:setJob')
AddEventHandler('esx:setJob', function(job)
    PlayerData.job = job
end)

-- Bank UI Status
local bankUIOpen = false
local currentAccounts = {}

-- Bank-Standorte mit ox_target initialisieren
Citizen.CreateThread(function()
    -- Warten bis ox_target geladen ist
    while not exports.ox_target do
        Citizen.Wait(100)
    end
    
    if Config.Debug then
        print("[BANK] Initialisiere Bank-Standorte mit ox_target...")
    end
    
    for i, location in ipairs(Config.BankLocations) do
        -- Blip erstellen (falls aktiviert)
        if location.blip.enabled then
            local blip = AddBlipForCoord(location.coords.x, location.coords.y, location.coords.z)
            SetBlipSprite(blip, location.blip.sprite)
            SetBlipDisplay(blip, 4)
            SetBlipScale(blip, location.blip.scale)
            SetBlipColour(blip, location.blip.color)
            SetBlipAsShortRange(blip, true)
            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString(location.blip.name)
            EndTextCommandSetBlipName(blip)
            
            if Config.Debug then
                print(string.format("[BANK] Blip erstellt für %s", location.name))
            end
        end
        
        -- ox_target Zone erstellen
        exports.ox_target:addSphereZone({
            coords = location.coords,
            radius = location.target.distance,
            debug = Config.Debug,
            options = {
                {
                    name = 'bank_access_' .. i,
                    icon = location.target.icon,
                    label = location.target.label,
                    onSelect = function()
                        OpenBankUI()
                    end,
                    distance = location.target.distance
                }
            }
        })
        
        if Config.Debug then
            print(string.format("[BANK] ox_target Zone erstellt für %s bei %s", 
                location.name, tostring(location.coords)))
        end
    end
    
    if Config.Debug then
        print(string.format("[BANK] %d Bank-Standorte erfolgreich initialisiert", #Config.BankLocations))
    end
end)

-- Bank UI öffnen
function OpenBankUI()
    if bankUIOpen then return end
    
    if Config.Debug then
        print("[BANK CLIENT] UI wird geöffnet...") -- Debug
    end
    
    bankUIOpen = true
    SetNuiFocus(true, true)
    
    -- Konten UND Sparbücher laden
    TriggerServerEvent('bank:requestAccounts')
    TriggerServerEvent('bank:requestSavings')
    
    local playerName = "Test Spieler" -- Fallback
    if PlayerData and PlayerData.firstName and PlayerData.lastName then
        playerName = PlayerData.firstName .. " " .. PlayerData.lastName
    end
    
    SendNUIMessage({
        type = "openBank",
        playerName = playerName,
        bankName = Config.BankName
    })
    
    if Config.Debug then
        print("[BANK CLIENT] NUI Message gesendet") -- Debug
    end
end

-- Bank UI schließen
function CloseBankUI()
    if not bankUIOpen then return end
    
    bankUIOpen = false
    SetNuiFocus(false, false)
    
    SendNUIMessage({
        type = "closeBank"
    })
end

-- NUI Callbacks
RegisterNUICallback('closeBank', function(data, cb)
    CloseBankUI()
    cb('ok')
end)

RegisterNUICallback('createAccount', function(data, cb)
    TriggerServerEvent('bank:createAccount', data.accountName)
    cb('ok')
end)

RegisterNUICallback('depositMoney', function(data, cb)
    TriggerServerEvent('bank:depositMoney', data.iban, data.amount)
    cb('ok')
end)

RegisterNUICallback('withdrawMoney', function(data, cb)
    TriggerServerEvent('bank:withdrawMoney', data.iban, data.amount)
    cb('ok')
end)

RegisterNUICallback('getAccountInfo', function(data, cb)
    TriggerServerEvent('bank:getAccountInfo', data.iban)
    cb('ok')
end)

RegisterNUICallback('getTransactionHistory', function(data, cb)
    TriggerServerEvent('bank:getTransactionHistory', data.iban, data.limit or 50)
    cb('ok')
end)

-- SPARBUCH NUI CALLBACKS
RegisterNUICallback('createSavings', function(data, cb)
    TriggerServerEvent('bank:createSavings', data.accountIban, data.savingsName, data.amount)
    cb('ok')
end)

RegisterNUICallback('requestSavings', function(data, cb)
    TriggerServerEvent('bank:requestSavings')
    cb('ok')
end)

RegisterNUICallback('withdrawSavings', function(data, cb)
    TriggerServerEvent('bank:withdrawSavings', data.savingsId)
    cb('ok')
end)

RegisterNUICallback('getSavingsInfo', function(data, cb)
    TriggerServerEvent('bank:getSavingsInfo', data.savingsId)
    cb('ok')
end)

-- Server Events empfangen

-- Konten empfangen
RegisterNetEvent('bank:receiveAccounts')
AddEventHandler('bank:receiveAccounts', function(accounts)
    currentAccounts = accounts
    
    SendNUIMessage({
        type = "updateAccounts",
        accounts = accounts
    })
end)

-- Konto erstellt
RegisterNetEvent('bank:accountCreated')
AddEventHandler('bank:accountCreated', function(success, message, accountData)
    if success then
        -- Konten neu laden
        TriggerServerEvent('bank:requestAccounts')
    end
    
    SendNUIMessage({
        type = "accountCreated",
        success = success,
        message = message,
        accountData = accountData
    })
end)

-- Transaktionsergebnis
RegisterNetEvent('bank:transactionResult')
AddEventHandler('bank:transactionResult', function(success, message, newBalance, transactionType)
    if success then
        -- Konten neu laden
        TriggerServerEvent('bank:requestAccounts')
    end
    
    SendNUIMessage({
        type = "transactionResult",
        success = success,
        message = message,
        newBalance = newBalance,
        transactionType = transactionType
    })
end)

-- Account-Info empfangen
RegisterNetEvent('bank:receiveAccountInfo')
AddEventHandler('bank:receiveAccountInfo', function(accountInfo)
    SendNUIMessage({
        type = "accountInfo",
        accountInfo = accountInfo
    })
end)

-- Transaktionshistorie empfangen
RegisterNetEvent('bank:receiveTransactionHistory')
AddEventHandler('bank:receiveTransactionHistory', function(transactions)
    SendNUIMessage({
        type = "transactionHistory",
        transactions = transactions
    })
end)

-- ===== SPARBUCH EVENTS =====

-- Sparbücher empfangen
RegisterNetEvent('bank:receiveSavings')
AddEventHandler('bank:receiveSavings', function(savings)
    if Config.Debug then
        print("[BANK CLIENT] Sparbücher empfangen: " .. #savings)
        for i, saving in ipairs(savings) do
            print(string.format("  Sparbuch %d: %s - %s%s (Fällig: %s)", 
                i, saving.savings_name, Config.Currency, saving.current_amount, 
                tostring(saving.is_ready_for_withdrawal)))
        end
    end
    
    SendNUIMessage({
        type = "updateSavings",
        savings = savings
    })
end)

-- Sparbuch erstellt
RegisterNetEvent('bank:savingsCreated')
AddEventHandler('bank:savingsCreated', function(success, message, savingsData)
    if Config.Debug then
        print("[BANK CLIENT] Sparbuch erstellt - Success: " .. tostring(success) .. ", Message: " .. (message or "NULL"))
    end
    
    SendNUIMessage({
        type = "savingsCreated",
        success = success,
        message = message,
        savingsData = savingsData
    })
end)

-- Sparbuch aufgelöst
RegisterNetEvent('bank:savingsWithdrawn')
AddEventHandler('bank:savingsWithdrawn', function(success, message, savingsData)
    if Config.Debug then
        print("[BANK CLIENT] Sparbuch aufgelöst - Success: " .. tostring(success))
        if savingsData then
            print(string.format("  Ausgezahlt: %s%s (Zinsen: %s%s)", 
                Config.Currency, savingsData.finalAmount,
                Config.Currency, savingsData.interestEarned))
        end
    end
    
    SendNUIMessage({
        type = "savingsWithdrawn",
        success = success,
        message = message,
        savingsData = savingsData
    })
end)

-- Sparbuch-Info empfangen
RegisterNetEvent('bank:receiveSavingsInfo')
AddEventHandler('bank:receiveSavingsInfo', function(savingsInfo)
    if Config.Debug then
        print("[BANK CLIENT] Sparbuch-Info empfangen für: " .. (savingsInfo and savingsInfo.savings_name or "NULL"))
    end
    
    SendNUIMessage({
        type = "savingsInfo",
        savingsInfo = savingsInfo
    })
end)

-- ESC Key zum Schließen
Citizen.CreateThread(function()
    while true do
        if bankUIOpen then
            if IsControlJustReleased(0, 322) then -- ESC
                CloseBankUI()
            end
        end
        Citizen.Wait(0)
    end
end)

-- Chat Command für Tests (nur im Debug-Modus)
if Config.Debug then
    RegisterCommand('bank', function()
        OpenBankUI()
    end, false)
end

-- Resource Stop Handler - ox_target Zonen entfernen
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        if Config.Debug then
            print("[BANK] Resource wird gestoppt, entferne ox_target Zonen...")
        end
        
        -- Alle Bank-Zonen entfernen
        for i, location in ipairs(Config.BankLocations) do
            exports.ox_target:removeZone('bank_access_' .. i)
        end
    end
end)