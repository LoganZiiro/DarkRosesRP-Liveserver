-- client.lua

local ESX = nil
local phoneOpen = false
local hasPhone = false
local currentTab = "home"  -- Wichtig: Die Standardeinstellung ist der Home-Screen

-- Laden von ESX
Citizen.CreateThread(function()
    while ESX == nil do
        TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
        Citizen.Wait(0)
    end

    while ESX.GetPlayerData().job == nil do
        Citizen.Wait(10)
    end
    
    -- Lade die Telefonposition gleich beim Start
    ESX.TriggerServerCallback('phone:getPhonePosition', function(position)
        if position then
            phonePositionX = position.positionX
            phonePositionY = position.positionY
        end
    end)
    
    -- Stelle sicher, dass die Phone-App in Config.Apps registriert ist
    Citizen.Wait(1000) -- Warte auf Config.Apps
    registerPhoneApp()
end)

-- Stellt sicher, dass die Phone-App korrekt registriert ist
function registerPhoneApp()
    if Config.Apps then
        -- WICHTIG: Zuerst prüfen, ob beide Apps existieren und bei Konflikten korrigieren
        local phoneApp = nil
        local contactsApp = nil
        
        -- Vorhandene Apps prüfen
        for _, app in ipairs(Config.Apps) do
            if app.screen == "phone" then
                phoneApp = app
            elseif app.screen == "contacts" then
                contactsApp = app
            end
        end
        
        -- Wenn beide Apps existieren, sicherstellen dass sie unterschiedliche IDs haben
        if phoneApp and contactsApp and phoneApp.id == contactsApp.id then
            if Config.Debug then
                print("^1[ERROR] ^7Konflikt zwischen Phone und Contacts App IDs entdeckt!")
            end
            
            -- Korrigiere die ID der Phone-App
            local maxId = 0
            for _, app in ipairs(Config.Apps) do
                if app.id > maxId then
                    maxId = app.id
                end
            end
            
            phoneApp.id = maxId + 1
            
            if Config.Debug then
                print("^2[FIXED] ^7Phone App ID auf " .. phoneApp.id .. " geändert")
            end
        end
        
        -- Phone-App hinzufügen, falls sie fehlt
        if not phoneApp then
            -- ID finden, die noch nicht verwendet wird
            local maxId = 0
            for _, app in ipairs(Config.Apps) do
                if app.id > maxId then
                    maxId = app.id
                end
            end
            
            -- Stelle sicher, dass wir nicht die gleiche ID wie Contacts verwenden
            local newId = maxId + 1
            if contactsApp and contactsApp.id == newId then
                newId = newId + 1
            end
            
            -- Phone-App zur Konfiguration hinzufügen
            table.insert(Config.Apps, {
                id = newId,
                name = "Telefon",
                icon = "img/phone-app.png",
                screen = "phone",
                enabled = true
            })
            
            if Config.Debug then
                print("^2[DarkRoses_Phone] ^7Telefon-App zur Konfiguration hinzugefügt mit ID " .. newId)
            end
        end
    end
end

-- Telefon über Item-Nutzung öffnen
RegisterNetEvent('phone:usePhone')
AddEventHandler('phone:usePhone', function()
    -- Setze hasPhone direkt auf true, da wir wissen, dass das Item verwendet wurde
    hasPhone = true
    TogglePhone()
end)

-- Grundfunktion zum Öffnen des Telefons
function TogglePhone()
    phoneOpen = not phoneOpen
    
    if phoneOpen then
        -- Telefon-UI anzeigen
        SetNuiFocus(true, true)
        
        -- Telefonposition sofort anwenden, falls verfügbar
        if phonePositionX and phonePositionY then
            SetPhonePosition()
        end
        
        -- Kombinierte Callback für Einstellungsinformationen
        ESX.TriggerServerCallback('phone:getPlayerInfo', function(playerInfo)
            SendNUIMessage({
                action = "show",
                tab = currentTab,  -- Wichtig: Verwende den gespeicherten Tab
                wallpaper = playerInfo.wallpaper
            })
            
            -- Wenn Positionsinformationen vom Server zurückkommen, erneut anwenden
            if playerInfo.positionX and playerInfo.positionY then
                phonePositionX = playerInfo.positionX
                phonePositionY = playerInfo.positionY
                SetPhonePosition()
            end
        end)
    else
        -- Telefon-UI schließen
        SetNuiFocus(false, false)
        SendNUIMessage({
            action = "hide"
        })
    end
end

-- NUI Callbacks
RegisterNUICallback('closePhone', function()
    phoneOpen = false
    SetNuiFocus(false, false)
end)

RegisterNUICallback('switchTab', function(data)
    if data.tab then
        currentTab = data.tab
        
        if Config.Debug then
            print("^3[DEBUG][Phone] ^7Tab changed to: " .. currentTab)
        end
    end
end)

-- Telefonstatus Export-Funktion
function getPhoneStatus()
    return {
        hasPhone = hasPhone,
        phoneOpen = phoneOpen
    }
end

-- App-Konfigurationen abrufen
RegisterNUICallback('getAppConfigs', function(data, cb)
    -- Stelle sicher, dass die Phone-App registriert ist
    registerPhoneApp()
    
    -- App-Konfigurationen aus Config senden
    SendNUIMessage({
        action = "setAppConfigs",
        apps = Config.Apps
    })
    
    -- Callback für die ursprüngliche Anfrage
    cb({apps = Config.Apps})
end)

-- Debug-Modus abfragen (für JavaScript)
RegisterNUICallback('checkDebugMode', function(data, cb)
    cb({debug = Config.Debug})
    
    -- Auch direkt an alle UI-Komponenten senden
    SendNUIMessage({
        action = "setDebugMode",
        debug = Config.Debug
    })
end)

-- Export für den Telefonstatus
exports('getPhoneStatus', getPhoneStatus)