-- ===========================
-- BANK SYSTEM - CLIENT MAIN (MODULAR) - KORRIGIERT
-- ===========================

-- ESX Framework
ESX = exports["es_extended"]:getSharedObject()

-- Globale Variablen
PlayerData = {}
BankSystem = {
    isUIOpen = false,
    currentData = {
        accounts = {},
        savings = {},
        transactions = {}
    }
}

-- Debug-Ausgaben
if Config.Debug then
    print("[BANK CLIENT] Client wird initialisiert...")
end

-- ===========================
-- ESX PLAYER EVENTS
-- ===========================

-- ESX Ready Event
RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
    PlayerData = xPlayer
    
    if Config.Debug then
        print("[BANK CLIENT] ESX geladen, PlayerData initialisiert")
        print("[BANK CLIENT] Spieler: " .. (PlayerData.name or "Unbekannt"))
        print("[BANK CLIENT] Identifier: " .. (PlayerData.identifier or "Unbekannt"))
    end
    
    -- Kurz warten bis alle Systeme geladen sind
    Citizen.SetTimeout(2000, function()
        if UIManager and UIManager.Initialize then
            if Config.Debug then
                print("[BANK CLIENT] Initialisiere UI Manager...")
            end
            UIManager.Initialize()
        end
    end)
end)

-- ESX Player Update Event
RegisterNetEvent('esx:setJob')
AddEventHandler('esx:setJob', function(job)
    if PlayerData then
        PlayerData.job = job
    end
end)

-- ===========================
-- BANK SYSTEM EVENTS
-- ===========================

-- Bank UI öffnen Event
RegisterNetEvent('bank:openUI')
AddEventHandler('bank:openUI', function()
    if Config.Debug then
        print("[BANK CLIENT] Bank UI öffnen angefordert")
    end
    
    if UIManager and UIManager.OpenBank then
        UIManager.OpenBank()
    else
        if Config.Debug then
            print("[BANK CLIENT] UIManager nicht verfügbar, verwende Fallback")
        end
        OpenBankUIFallback()
    end
end)

-- Bank UI schließen Event
RegisterNetEvent('bank:closeUI')
AddEventHandler('bank:closeUI', function()
    if UIManager and UIManager.CloseBank then
        UIManager.CloseBank()
    else
        CloseBankUIFallback()
    end
end)

-- ===========================
-- FALLBACK FUNKTIONEN
-- ===========================

-- Fallback UI öffnen
function OpenBankUIFallback()
    if BankSystem.isUIOpen then return end
    
    if Config.Debug then
        print("[BANK CLIENT] Fallback: Öffne Bank UI...")
    end
    
    BankSystem.isUIOpen = true
    SetNuiFocus(true, true)
    
    local playerName = "Spieler"
    if PlayerData and PlayerData.firstName and PlayerData.lastName then
        playerName = PlayerData.firstName .. " " .. PlayerData.lastName
    elseif PlayerData and PlayerData.name then
        playerName = PlayerData.name
    end
    
    SendNUIMessage({
        type = "openBank",
        playerName = playerName,
        bankName = Config.BankName or "DarkRoses Bank"
    })
    
    -- Daten anfordern
    Citizen.SetTimeout(500, function()
        TriggerServerEvent('bank:requestAccounts')
        Citizen.SetTimeout(200, function()
            TriggerServerEvent('bank:requestSavings')
        end)
    end)
end

-- Fallback UI schließen
function CloseBankUIFallback()
    if not BankSystem.isUIOpen then return end
    
    if Config.Debug then
        print("[BANK CLIENT] Fallback: Schließe Bank UI...")
    end
    
    BankSystem.isUIOpen = false
    SetNuiFocus(false, false)
    
    SendNUIMessage({
        type = "closeBank"
    })
end

-- ===========================
-- THREAD FÜR ESX INITIALISIERUNG
-- ===========================

-- Warten bis ESX Ready ist
Citizen.CreateThread(function()
    while ESX.GetPlayerData().identifier == nil do
        if Config.Debug then
            print("[BANK CLIENT] Warte auf ESX PlayerData...")
        end
        Citizen.Wait(1000)
    end
    
    PlayerData = ESX.GetPlayerData()
    
    if Config.Debug then
        print("[BANK CLIENT] ESX PlayerData erhalten:")
        print("[BANK CLIENT] Name: " .. (PlayerData.name or "Unbekannt"))
        print("[BANK CLIENT] Identifier: " .. (PlayerData.identifier or "Unbekannt"))
    end
    
    -- UI Manager initialisieren
    Citizen.SetTimeout(1000, function()
        if UIManager and UIManager.Initialize then
            UIManager.Initialize()
        end
    end)
end)

-- ===========================
-- NUI CALLBACKS (FALLBACK)
-- ===========================

-- UI schließen
RegisterNUICallback('closeBank', function(data, cb)
    if UIManager and UIManager.CloseBank then
        UIManager.CloseBank()
    else
        CloseBankUIFallback()
    end
    cb('ok')
end)

-- Fallback für direkte NUI Callbacks (falls UIManager nicht verfügbar)
RegisterNUICallback('createAccount', function(data, cb)
    if Config.Debug then
        print("[BANK CLIENT] Konto erstellen: " .. (data.accountName or "Unbekannt"))
    end
    TriggerServerEvent('bank:createAccount', data.accountName)
    cb('ok')
end)

RegisterNUICallback('depositMoney', function(data, cb)
    if Config.Debug then
        print("[BANK CLIENT] Geld einzahlen: " .. (data.amount or 0) .. " auf Konto " .. (data.accountId or 0))
    end
    TriggerServerEvent('bank:depositMoney', data.accountId, data.amount)
    cb('ok')
end)

RegisterNUICallback('withdrawMoney', function(data, cb)
    if Config.Debug then
        print("[BANK CLIENT] Geld abheben: " .. (data.amount or 0) .. " von Konto " .. (data.accountId or 0))
    end
    TriggerServerEvent('bank:withdrawMoney', data.accountId, data.amount)
    cb('ok')
end)

RegisterNUICallback('requestAccountsData', function(data, cb)
    TriggerServerEvent('bank:requestAccounts')
    cb('ok')
end)

RegisterNUICallback('requestSavingsData', function(data, cb)
    TriggerServerEvent('bank:requestSavings')
    cb('ok')
end)

-- ===========================
-- GLOBALE HILFSFUNKTIONEN
-- ===========================

-- PlayerData abrufen
function GetPlayerData()
    return PlayerData
end

-- Bank System Data abrufen
function GetBankSystemData()
    return BankSystem
end

-- Bank System Data aktualisieren
function UpdateBankSystemData(key, value)
    if BankSystem.currentData[key] ~= nil then
        BankSystem.currentData[key] = value
        
        if Config.Debug then
            print("[BANK CLIENT] Daten aktualisiert: " .. key)
        end
    end
end

-- UI Status setzen
function SetUIStatus(status)
    BankSystem.isUIOpen = status
end

-- ===========================
-- CHAT COMMANDS (DEBUG)
-- ===========================

-- Chat Command für Tests (nur im Debug-Modus)
if Config.Debug then
    RegisterCommand('bank', function()
        TriggerEvent('bank:openUI')
    end, false)
    
    RegisterCommand('bankinfo', function()
        if PlayerData and PlayerData.identifier then
            print("=== BANK CLIENT INFO ===")
            print("Spieler: " .. (PlayerData.name or "Unbekannt"))
            print("Identifier: " .. PlayerData.identifier)
            print("UI Status: " .. (BankSystem.isUIOpen and "Offen" or "Geschlossen"))
            print("Konten: " .. #BankSystem.currentData.accounts)
            print("Sparbücher: " .. #BankSystem.currentData.savings)
            print("UIManager verfügbar: " .. (UIManager and "Ja" or "Nein"))
            print("===========================")
        else
            print("PlayerData nicht verfügbar")
        end
    end, false)
    
    RegisterCommand('banktest', function()
        if Config.Debug then
            print("[BANK CLIENT] Test-Modus: Fordere Daten an...")
            TriggerServerEvent('bank:requestAccounts')
            Citizen.SetTimeout(1000, function()
                TriggerServerEvent('bank:requestSavings')
            end)
        end
    end, false)
end

-- ===========================
-- RESOURCE CLEANUP
-- ===========================

-- Resource Stop Handler
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        if Config.Debug then
            print("[BANK CLIENT] Resource wird gestoppt...")
        end
        
        -- UI schließen falls offen
        if BankSystem.isUIOpen then
            if UIManager and UIManager.CloseBank then
                UIManager.CloseBank()
            else
                CloseBankUIFallback()
            end
        end
    end
end)

-- ===========================
-- EXPORT FUNKTIONEN
-- ===========================

-- Funktionen für andere Resources exportieren
exports('openBankUI', function()
    TriggerEvent('bank:openUI')
end)

exports('closeBankUI', function()
    TriggerEvent('bank:closeUI')
end)

exports('isUIOpen', function()
    return BankSystem.isUIOpen
end)

exports('getPlayerBankData', function()
    return BankSystem.currentData
end)