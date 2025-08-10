-- ===========================
-- BANK SYSTEM - UI MANAGER (MODULAR)
-- ===========================

UIManager = {}
UIManager.__index = UIManager

-- Lokale Variablen
local isUIOpen = false
local currentPlayerName = ""
local currentBankName = ""

-- ===========================
-- INITIALISIERUNG
-- ===========================
function UIManager.Initialize()
    if Config.Debug then
        print("[BANK UI] UI Manager initialisiert")
    end
    
    -- NUI Callbacks registrieren
    UIManager.RegisterCallbacks()
    
    if Config.Debug then
        print("[BANK UI] UI Manager vollständig initialisiert")
    end
    
    return true
end

-- ===========================
-- BANK UI FUNKTIONEN
-- ===========================
function UIManager.OpenBank()
    if isUIOpen then 
        if Config.Debug then
            print("[BANK UI] UI bereits geöffnet, überspringe...")
        end
        return 
    end
    
    if Config.Debug then
        print("[BANK UI] UI wird geöffnet...")
    end
    
    isUIOpen = true
    SetNuiFocus(true, true)
    
    -- Spieler-Informationen abrufen
    local playerName = "Spieler" -- Fallback
    if PlayerData and PlayerData.firstName and PlayerData.lastName then
        playerName = PlayerData.firstName .. " " .. PlayerData.lastName
    elseif PlayerData and PlayerData.name then
        playerName = PlayerData.name
    end
    
    currentPlayerName = playerName
    currentBankName = Config.BankName or "DarkRoses Bank"
    
    -- UI öffnen
    SendNUIMessage({
        type = "openBank",
        playerName = currentPlayerName,
        bankName = currentBankName
    })
    
    -- Daten von Server anfordern
    UIManager.RequestAccountData()
    UIManager.RequestSavingsData()
    
    if Config.Debug then
        print("[BANK UI] NUI Message gesendet")
    end
end

function UIManager.CloseBank()
    if not isUIOpen then return end
    
    if Config.Debug then
        print("[BANK UI] UI wird geschlossen...")
    end
    
    isUIOpen = false
    SetNuiFocus(false, false)
    
    SendNUIMessage({
        type = "closeBank"
    })
end

function UIManager.IsOpen()
    return isUIOpen
end

-- ===========================
-- DATEN ANFRAGEN
-- ===========================
function UIManager.RequestAccountData()
    if Config.Debug then
        print("[BANK UI] Fordere Kontodaten an...")
    end
    TriggerServerEvent('bank:requestAccounts')
end

function UIManager.RequestSavingsData()
    if Config.Debug then
        print("[BANK UI] Fordere Sparbuch-Daten an...")
    end
    TriggerServerEvent('bank:requestSavings')
end

function UIManager.RefreshAllData()
    if isUIOpen then
        UIManager.RequestAccountData()
        UIManager.RequestSavingsData()
    end
end

-- ===========================
-- UI DATEN UPDATES
-- ===========================
function UIManager.UpdateAccounts(accounts)
    if not isUIOpen then return end
    
    if Config.Debug then
        print("[BANK UI] Sende Konto-Update an UI...")
    end
    
    SendNUIMessage({
        type = "updateAccounts",
        accounts = accounts
    })
end

function UIManager.UpdateSavings(savings)
    if not isUIOpen then return end
    
    if Config.Debug then
        print("[BANK UI] Sende Sparbuch-Update an UI...")
    end
    
    SendNUIMessage({
        type = "updateSavings",
        savings = savings
    })
end

function UIManager.ShowNotification(message, notificationType)
    notificationType = notificationType or 'info'
    
    if Config.Debug then
        print(string.format("[BANK UI] Notification: %s (%s)", message, notificationType))
    end
    
    if isUIOpen then
        SendNUIMessage({
            type = "showNotification",
            message = message,
            notificationType = notificationType
        })
    else
        -- Fallback auf ESX Notification
        if ESX then
            ESX.ShowNotification(message)
        end
    end
end

-- ===========================
-- NUI CALLBACKS REGISTRIERUNG
-- ===========================
function UIManager.RegisterCallbacks()
    if Config.Debug then
        print("[BANK UI] Registriere Event Handler...")
    end
    
    -- UI schließen
    RegisterNUICallback('closeBank', function(data, cb)
        UIManager.CloseBank()
        cb('ok')
    end)
    
    -- Konto erstellen
    RegisterNUICallback('createAccount', function(data, cb)
        if Config.Debug then
            print("[BANK UI] Konto-Erstellung angefordert: " .. (data.accountName or "Unbekannt"))
        end
        TriggerServerEvent('bank:createAccount', data.accountName)
        cb('ok')
    end)
    
    -- Geld einzahlen
    RegisterNUICallback('depositMoney', function(data, cb)
        if Config.Debug then
            print(string.format("[BANK UI] Einzahlung: $%.2f auf Konto %d", 
                data.amount or 0, data.accountId or 0))
        end
        TriggerServerEvent('bank:depositMoney', data.accountId, data.amount)
        cb('ok')
    end)
    
    -- Geld abheben
    RegisterNUICallback('withdrawMoney', function(data, cb)
        if Config.Debug then
            print(string.format("[BANK UI] Abhebung: $%.2f von Konto %d", 
                data.amount or 0, data.accountId or 0))
        end
        TriggerServerEvent('bank:withdrawMoney', data.accountId, data.amount)
        cb('ok')
    end)
    
    -- Geld überweisen
    RegisterNUICallback('transferMoney', function(data, cb)
        if Config.Debug then
            print(string.format("[BANK UI] Überweisung: $%.2f von Konto %d zu %s", 
                data.amount or 0, data.fromAccountId or 0, data.toAccountNumber or "Unbekannt"))
        end
        TriggerServerEvent('bank:transferMoney', data.fromAccountId, data.toAccountNumber, data.amount)
        cb('ok')
    end)
    
    -- Konto löschen
    RegisterNUICallback('deleteAccount', function(data, cb)
        if Config.Debug then
            print("[BANK UI] Konto-Löschung angefordert: " .. (data.accountId or 0))
        end
        TriggerServerEvent('bank:deleteAccount', data.accountId)
        cb('ok')
    end)
    
    -- Sparbuch erstellen
    RegisterNUICallback('createSavings', function(data, cb)
        if Config.Debug then
            print("[BANK UI] Sparbuch-Erstellung angefordert: " .. (data.savingsName or "Unbekannt"))
        end
        TriggerServerEvent('bank:createSavings', data.savingsName)
        cb('ok')
    end)
    
    -- Sparbuch Einzahlung
    RegisterNUICallback('depositSavings', function(data, cb)
        if Config.Debug then
            print(string.format("[BANK UI] Sparbuch-Einzahlung: $%.2f auf Sparbuch %d", 
                data.amount or 0, data.savingsId or 0))
        end
        TriggerServerEvent('bank:depositSavings', data.savingsId, data.amount)
        cb('ok')
    end)
    
    -- Sparbuch Abhebung
    RegisterNUICallback('withdrawSavings', function(data, cb)
        if Config.Debug then
            print(string.format("[BANK UI] Sparbuch-Abhebung: $%.2f von Sparbuch %d", 
                data.amount or 0, data.savingsId or 0))
        end
        TriggerServerEvent('bank:withdrawSavings', data.savingsId, data.amount)
        cb('ok')
    end)
    
    -- Sparbuch löschen
    RegisterNUICallback('deleteSavings', function(data, cb)
        if Config.Debug then
            print("[BANK UI] Sparbuch-Löschung angefordert: " .. (data.savingsId or 0))
        end
        TriggerServerEvent('bank:deleteSavings', data.savingsId)
        cb('ok')
    end)
    
    -- Daten anfordern
    RegisterNUICallback('requestAccountsData', function(data, cb)
        UIManager.RequestAccountData()
        cb('ok')
    end)
    
    RegisterNUICallback('requestSavingsData', function(data, cb)
        UIManager.RequestSavingsData()
        cb('ok')
    end)
    
    -- Transaction History anfordern
    RegisterNUICallback('requestTransactionHistory', function(data, cb)
        if Config.Debug then
            print("[BANK UI] Transaction History angefordert für Konto: " .. (data.accountId or "alle"))
        end
        TriggerServerEvent('bank:requestTransactionHistory', data.accountId)
        cb('ok')
    end)
end

-- ===========================
-- CLIENT EVENTS
-- ===========================

-- Konto-Daten Update
RegisterNetEvent('bank:accountsData')
AddEventHandler('bank:accountsData', function(accounts)
    UIManager.UpdateAccounts(accounts)
end)

-- Sparbuch-Daten Update
RegisterNetEvent('bank:savingsData')
AddEventHandler('bank:savingsData', function(savings)
    UIManager.UpdateSavings(savings)
end)

-- Benachrichtigungen
RegisterNetEvent('bank:notification')
AddEventHandler('bank:notification', function(message, type)
    UIManager.ShowNotification(message, type)
end)

-- Transaction History Update
RegisterNetEvent('bank:transactionHistory')
AddEventHandler('bank:transactionHistory', function(transactions)
    if not isUIOpen then return end
    
    if Config.Debug then
        print("[BANK UI] Sende Transaction History an UI...")
    end
    
    SendNUIMessage({
        type = "updateTransactionHistory",
        transactions = transactions
    })
end)

-- Erfolgreiche Aktionen
RegisterNetEvent('bank:actionSuccess')
AddEventHandler('bank:actionSuccess', function(action, message)
    UIManager.ShowNotification(message or "Aktion erfolgreich", 'success')
    
    -- Daten nach erfolgreicher Aktion aktualisieren
    Citizen.SetTimeout(500, function()
        UIManager.RefreshAllData()
    end)
end)

-- Fehler-Events
RegisterNetEvent('bank:actionError')
AddEventHandler('bank:actionError', function(action, message)
    UIManager.ShowNotification(message or "Fehler bei der Aktion", 'error')
end)

-- ===========================
-- UTILITY FUNCTIONS
-- ===========================
function UIManager.ForceClose()
    if isUIOpen then
        UIManager.CloseBank()
        if Config.Debug then
            print("[BANK UI] UI wurde erzwungen geschlossen")
        end
    end
end

function UIManager.GetCurrentPlayerName()
    return currentPlayerName
end

function UIManager.GetCurrentBankName()
    return currentBankName
end

-- ===========================
-- EXPORT FUNCTIONS
-- ===========================
exports('openBankUI', function()
    UIManager.OpenBank()
end)

exports('closeBankUI', function()
    UIManager.CloseBank()
end)

exports('isUIOpen', function()
    return UIManager.IsOpen()
end)

exports('showNotification', function(message, type)
    UIManager.ShowNotification(message, type)
end)

-- ===========================
-- GLOBALE FUNKTIONEN (FALLBACK)
-- ===========================
_G.OpenBankUI = UIManager.OpenBank
_G.CloseBankUI = UIManager.CloseBank

-- ===========================
-- ESC-KEY HANDLER
-- ===========================
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        
        if isUIOpen then
            -- ESC-Taste abfangen
            if IsControlJustPressed(0, 322) then -- ESC key
                UIManager.CloseBank()
            end
        else
            Citizen.Wait(500) -- Weniger CPU-Last wenn UI geschlossen
        end
    end
end)