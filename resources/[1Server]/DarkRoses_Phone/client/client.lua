-- client/client.lua - SYNTAX-KORRIGIERTE VERSION

local ESX = nil
local phoneOpen = false
local hasPhone = false
local currentTab = "home"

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
    Citizen.Wait(1000)
    registerPhoneApp()
end)

-- Stellt sicher, dass die Phone-App korrekt registriert ist
function registerPhoneApp()
    if Config.Apps then
        local phoneApp = nil
        local contactsApp = nil
        
        for _, app in ipairs(Config.Apps) do
            if app.screen == "phone" then
                phoneApp = app
            elseif app.screen == "contacts" then
                contactsApp = app
            end
        end
        
        if phoneApp and contactsApp and phoneApp.id == contactsApp.id then
            if Config.Debug then
                print("^1[ERROR] ^7Konflikt zwischen Phone und Contacts App IDs entdeckt!")
            end
            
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
        
        if not phoneApp then
            local maxId = 0
            for _, app in ipairs(Config.Apps) do
                if app.id > maxId then
                    maxId = app.id
                end
            end
            
            local newId = maxId + 1
            if contactsApp and contactsApp.id == newId then
                newId = newId + 1
            end
            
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
    hasPhone = true
    TogglePhone()
end)

-- Grundfunktion zum Öffnen des Telefons - MIT MODULARER ANIMATION
function TogglePhone()
    phoneOpen = not phoneOpen
    
    if phoneOpen then
        if Config.Debug then
            print("^2[DEBUG][Phone] ^7Telefon wird geöffnet...")
        end
        
        -- MODULAR: Event an Animation-Modul senden
        if Config.PhoneApp and Config.PhoneApp.EnableAnimations then
            if Config.Debug then
                print("^2[DEBUG][Phone] ^7Trigger Animation-Event: phone:startHoldingAnimation")
            end
            TriggerEvent('phone:startHoldingAnimation')
        end
        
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
                tab = currentTab,
                wallpaper = playerInfo.wallpaper
            })
            
            if playerInfo.positionX and playerInfo.positionY then
                phonePositionX = playerInfo.positionX
                phonePositionY = playerInfo.positionY
                SetPhonePosition()
            end
        end)
    else
        if Config.Debug then
            print("^3[DEBUG][Phone] ^7Telefon wird geschlossen...")
        end
        
        -- MODULAR: Event an Animation-Modul senden
        if Config.PhoneApp and Config.PhoneApp.EnableAnimations then
            if Config.Debug then
                print("^3[DEBUG][Phone] ^7Trigger Animation-Event: phone:stopHoldingAnimation")
            end
            TriggerEvent('phone:stopHoldingAnimation')
        end
        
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
    
    -- MODULAR: Animation stoppen beim Schließen
    if Config.PhoneApp and Config.PhoneApp.EnableAnimations then
        TriggerEvent('phone:stopHoldingAnimation')
    end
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
    registerPhoneApp()
    
    SendNUIMessage({
        action = "setAppConfigs",
        apps = Config.Apps
    })
    
    cb({apps = Config.Apps})
end)

-- Debug-Modus abfragen (für JavaScript)
RegisterNUICallback('checkDebugMode', function(data, cb)
    cb({debug = Config.Debug})
    
    SendNUIMessage({
        action = "setDebugMode",
        debug = Config.Debug
    })
end)

-- Automatisches Stoppen der Animation bei besonderen Ereignissen
AddEventHandler('playerDied', function()
    if phoneOpen and Config.PhoneApp and Config.PhoneApp.EnableAnimations then
        TriggerEvent('phone:stopHoldingAnimation')
        phoneOpen = false
        SetNuiFocus(false, false)
        SendNUIMessage({action = "hide"})
    end
end)

-- Aufräumen beim Ressource-Stopp
AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() then
        if phoneOpen and Config.PhoneApp and Config.PhoneApp.EnableAnimations then
            TriggerEvent('phone:stopHoldingAnimation')
        end
    end
end)

-- Export für den Telefonstatus
exports('getPhoneStatus', getPhoneStatus)

-- Debug-Command zum Prüfen der Module (KORRIGIERT)
RegisterCommand('checkmodules', function()
    print("^3[DEBUG] ^7=== MODULE CHECK ===")
    
    -- Prüfen ob Animation-Module geladen sind (KORRIGIERTE SYNTAX)
    print("Animation Exports verfügbar:")
    
    -- Sichere Methode zum Prüfen der Exports
    local hasStartAnimation = false
    local hasStopAnimation = false
    local hasIsPhoneOpen = false
    
    pcall(function()
        if exports and exports.DarkRoses_Phone then
            hasStartAnimation = exports.DarkRoses_Phone.StartPhoneHoldingAnimation ~= nil
            hasStopAnimation = exports.DarkRoses_Phone.StopPhoneHoldingAnimation ~= nil
            hasIsPhoneOpen = exports.DarkRoses_Phone.IsPhoneOpen ~= nil
        end
    end)
    
    print("  StartPhoneHoldingAnimation: " .. tostring(hasStartAnimation))
    print("  StopPhoneHoldingAnimation: " .. tostring(hasStopAnimation))
    print("  IsPhoneOpen: " .. tostring(hasIsPhoneOpen))
    
    -- Prüfen ob Config richtig geladen ist
    print("Config Check:")
    print("  Config exists: " .. tostring(Config ~= nil))
    print("  Config.PhoneApp exists: " .. tostring(Config.PhoneApp ~= nil))
    if Config.PhoneApp then
        print("  EnableAnimations: " .. tostring(Config.PhoneApp.EnableAnimations))
    end
    
    -- Test Event senden
    print("^2[DEBUG] ^7Sende Test-Event...")
    TriggerEvent('phone:startHoldingAnimation')
    
    print("^3[DEBUG] ^7=== END MODULE CHECK ===")
end, false)

-- Event-Listener um zu prüfen ob Events ankommen
AddEventHandler('phone:startHoldingAnimation', function()
    print("^2[DEBUG][MainClient] ^7Event phone:startHoldingAnimation empfangen!")
end)

AddEventHandler('phone:stopHoldingAnimation', function()
    print("^3[DEBUG][MainClient] ^7Event phone:stopHoldingAnimation empfangen!")
end)

-- Vereinfachte Test-Version der TogglePhone Funktion
function TogglePhoneDebug()
    phoneOpen = not phoneOpen
    
    print("^2[DEBUG] ^7=== TOGGLE PHONE DEBUG ===")
    print("phoneOpen: " .. tostring(phoneOpen))
    print("Config.PhoneApp: " .. tostring(Config.PhoneApp ~= nil))
    if Config.PhoneApp then
        print("EnableAnimations: " .. tostring(Config.PhoneApp.EnableAnimations))
    end
    
    if phoneOpen then
        print("^2[DEBUG] ^7Telefon wird geöffnet...")
        
        if Config.PhoneApp and Config.PhoneApp.EnableAnimations then
            print("^2[DEBUG] ^7Sende Animation-Event...")
            TriggerEvent('phone:startHoldingAnimation')
            print("^2[DEBUG] ^7Event gesendet!")
        else
            print("^1[DEBUG] ^7Animationen NICHT aktiviert!")
        end
        
        -- UI trotzdem anzeigen
        SetNuiFocus(true, true)
        SendNUIMessage({
            action = "show",
            tab = currentTab
        })
    else
        print("^3[DEBUG] ^7Telefon wird geschlossen...")
        
        if Config.PhoneApp and Config.PhoneApp.EnableAnimations then
            print("^3[DEBUG] ^7Sende Stop-Animation-Event...")
            TriggerEvent('phone:stopHoldingAnimation')
            print("^3[DEBUG] ^7Stop-Event gesendet!")
        end
        
        SetNuiFocus(false, false)
        SendNUIMessage({action = "hide"})
    end
    
    print("^2[DEBUG] ^7=== END TOGGLE PHONE DEBUG ===")
end

-- Debug-Command für direktes Telefon-Toggle
RegisterCommand('debugphone', function()
    TogglePhoneDebug()
end, false)

-- Zusätzlicher Test-Command für modulare Kommunikation
RegisterCommand('testphonemodular', function(source, args, rawCommand)
    if args[1] == "start" then
        print("^2[DEBUG] ^7Trigger Event: phone:startHoldingAnimation")
        TriggerEvent('phone:startHoldingAnimation')
    elseif args[1] == "stop" then
        print("^3[DEBUG] ^7Trigger Event: phone:stopHoldingAnimation") 
        TriggerEvent('phone:stopHoldingAnimation')
    elseif args[1] == "call" then
        print("^2[DEBUG] ^7Trigger Event: phone:startCallAnimation")
        TriggerEvent('phone:startCallAnimation')
    elseif args[1] == "config" then
        print("^3[DEBUG] ^7Config-Check:")
        print("Config.PhoneApp exists: " .. tostring(Config.PhoneApp ~= nil))
        if Config.PhoneApp then
            print("EnableAnimations: " .. tostring(Config.PhoneApp.EnableAnimations))
        end
        print("Config.Debug: " .. tostring(Config.Debug))
    else
        print("^1[DEBUG] ^7Verwendung: /testphonemodular [start|stop|call|config]")
    end
end, false)