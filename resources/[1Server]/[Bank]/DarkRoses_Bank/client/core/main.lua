-- Bank System - Client Core Main

-- ESX Framework laden
ESX = exports["es_extended"]:getSharedObject()

local PlayerData = {}

-- Initialisierung
Citizen.CreateThread(function()
    while ESX.GetPlayerData().job == nil do
        Citizen.Wait(10)
    end
    
    PlayerData = ESX.GetPlayerData()
    
    if Config.Debug then
        print("[BANK CLIENT] ESX geladen, PlayerData initialisiert")
    end
end)

-- Player Data Updates
RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
    PlayerData = xPlayer
    
    if Config.Debug then
        print("[BANK CLIENT] Spieler geladen: " .. (PlayerData.name or "Unbekannt"))
    end
end)

RegisterNetEvent('esx:setJob')
AddEventHandler('esx:setJob', function(job)
    PlayerData.job = job
    
    if Config.Debug then
        print("[BANK CLIENT] Job geändert: " .. (job.name or "Unbekannt"))
    end
end)

-- Globale Client-Variablen
local BankSystem = {
    isUIOpen = false,
    currentData = {
        accounts = {},
        savings = {},
        selectedAccount = nil
    }
}

-- Bank UI Event Handler (Fallback für ox_target)
RegisterNetEvent('bank:openUI')
AddEventHandler('bank:openUI', function()
    if Config.Debug then
        print("[BANK CLIENT] bank:openUI Event empfangen")
    end
    
    -- Versuche UIManager.OpenBank zu verwenden
    if UIManager and UIManager.OpenBank then
        UIManager.OpenBank()
    else
        -- Fallback: Direkte UI-Öffnung
        OpenBankUIFallback()
    end
end)

-- Fallback UI-Öffnung (falls UIManager nicht verfügbar)
function OpenBankUIFallback()
    if BankSystem.isUIOpen then return end
    
    if Config.Debug then
        print("[BANK CLIENT] Fallback UI wird geöffnet...")
    end
    
    BankSystem.isUIOpen = true
    SetNuiFocus(true, true)
    
    -- Konten UND Sparbücher laden
    TriggerServerEvent('bank:requestAccounts')
    TriggerServerEvent('bank:requestSavings')
    
    local playerName = "Test Spieler" -- Fallback
    if PlayerData and PlayerData.firstName and PlayerData.lastName then
        playerName = PlayerData.firstName .. " " .. PlayerData.lastName
    elseif PlayerData and PlayerData.name then
        playerName = PlayerData.name
    end
    
    SendNUIMessage({
        type = "openBank",
        playerName = playerName,
        bankName = Config.BankName or "Dark Roses Bank"
    })
    
    if Config.Debug then
        print("[BANK CLIENT] Fallback NUI Message gesendet")
    end
end

-- Bank UI schließen (Fallback)
function CloseBankUIFallback()
    if not BankSystem.isUIOpen then return end
    
    BankSystem.isUIOpen = false
    SetNuiFocus(false, false)
    
    SendNUIMessage({
        type = "closeBank"
    })
    
    if Config.Debug then
        print("[BANK CLIENT] Fallback UI geschlossen")
    end
end

-- ESC Key Handler
Citizen.CreateThread(function()
    while true do
        if BankSystem.isUIOpen then
            if IsControlJustReleased(0, 322) then -- ESC
                if UIManager and UIManager.CloseBank then
                    UIManager.CloseBank()
                else
                    CloseBankUIFallback()
                end
            end
        end
        Citizen.Wait(0)
    end
end)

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
        end
    end, false)
end

-- NUI Message Listener
RegisterNUICallback('closeBank', function(data, cb)
    if UIManager and UIManager.CloseBank then
        UIManager.CloseBank()
    else
        CloseBankUIFallback()
    end
    cb('ok')
end)

-- NUI Callbacks für Bank-Operationen
RegisterNUICallback('createAccount', function(data, cb)
    if Config.Debug then
        print("[BANK CLIENT] Konto erstellen: " .. (data.accountName or "Unbekannt"))
    end
    TriggerServerEvent('bank:createAccount', data.accountName)
    cb('ok')
end)

RegisterNUICallback('depositMoney', function(data, cb)
    if Config.Debug then
        print("[BANK CLIENT] Geld einzahlen: " .. data.amount .. " auf " .. data.iban)
    end
    TriggerServerEvent('bank:depositMoney', data.iban, data.amount)
    cb('ok')
end)

RegisterNUICallback('withdrawMoney', function(data, cb)
    if Config.Debug then
        print("[BANK CLIENT] Geld abheben: " .. data.amount .. " von " .. data.iban)
    end
    TriggerServerEvent('bank:withdrawMoney', data.iban, data.amount)
    cb('ok')
end)

RegisterNUICallback('getTransactionHistory', function(data, cb)
    if Config.Debug then
        print("[BANK CLIENT] Transaktionshistorie anfordern für: " .. data.iban)
    end
    TriggerServerEvent('bank:getTransactionHistory', data.iban)
    cb('ok')
end)

-- Globale Funktionen für andere Module
function GetPlayerData()
    return PlayerData
end

function GetBankSystemData()
    return BankSystem
end

function UpdateBankSystemData(key, value)
    if BankSystem.currentData[key] ~= nil then
        BankSystem.currentData[key] = value
        
        if Config.Debug then
            print("[BANK CLIENT] Daten aktualisiert: " .. key)
        end
    end
end

function SetUIStatus(status)
    BankSystem.isUIOpen = status
end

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