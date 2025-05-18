-- client/main.lua - Hauptclient-Datei für DarkRoses_WeatherSync

-- ESX Framework initialisieren
ESX = nil
Citizen.CreateThread(function()
    while ESX == nil do
        TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
        Citizen.Wait(0)
    end
    
    -- Spieler ist bereit, Server informieren
    TriggerServerEvent('darkroses_weathersync:playerJoined')
    
    if Config.Debug then
        print('DarkRoses_WeatherSync: Client initialisiert')
    end
end)

-- Aktuelle Zone des Spielers
local currentZone = 'city' -- Standard: Los Santos

-- Zone abrufen
function GetCurrentWeatherZone()
    return currentZone
end

-- Zonenwechsel-Event vom Zonen-System
RegisterNetEvent('darkroses_weathersync:zoneChanged')
AddEventHandler('darkroses_weathersync:zoneChanged', function(newZone)
    if newZone ~= currentZone then
        currentZone = newZone
        if Config.Debug then
            print('Zone gewechselt zu: ' .. currentZone)
        end
        
        -- Wetterinformationen für neue Zone abrufen
        TriggerServerEvent('darkroses_weathersync:requestZoneWeather', currentZone)
    end
end)

-- Beim Start erste Zone setzen
Citizen.CreateThread(function()
    Citizen.Wait(1000) -- Kurz warten, bis PolyZone initialisiert ist
    exports['DarkRoses_WeatherSync']:checkCurrentZone()
end)

-- Command-Handler für Client-Befehle
RegisterCommand('weatherinfo', function()
    ESX.TriggerServerCallback('darkroses_weathersync:getCurrentWeather', function(data)
        local message = string.format(
            "Zone: %s (%s)\nWetter: %s\nZeit: %02d:%02d",
            data.zone, data.zoneName, data.currentWeather, 
            data.time.hours, data.time.minutes
        )
        
        -- Nachricht im Chat anzeigen
        TriggerEvent('chat:addMessage', {
            args = {"^3DarkRoses_WeatherSync", message}
        })
    end)
end)

-- Debug-Info auf dem Bildschirm anzeigen (wenn aktiviert)
local showDebugInfo = false

RegisterNetEvent('darkroses_weathersync:toggleZoneDebug')
AddEventHandler('darkroses_weathersync:toggleZoneDebug', function()
    showDebugInfo = not showDebugInfo
    
    if showDebugInfo then
        TriggerEvent('chat:addMessage', {
            args = {"^2DarkRoses_WeatherSync", "Debug-Anzeige aktiviert"}
        })
    else
        TriggerEvent('chat:addMessage', {
            args = {"^1DarkRoses_WeatherSync", "Debug-Anzeige deaktiviert"}
        })
    end
end)

-- Debug-Info anzeigen wenn aktiviert
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        
        if showDebugInfo then
            -- Aktuelle Informationen sammeln
            local weather = exports.DarkRoses_WeatherSync:getCurrentWeather()
            local transWeather = exports.DarkRoses_WeatherSync:getTransitionWeather()
            local time = exports.DarkRoses_WeatherSync:getFormattedTime()
            local lightsOn = exports.DarkRoses_WeatherSync:areLightsEnabled()
            local zone = GetCurrentWeatherZone()
            
            -- Text erstellen
            local debugText = {
                "~b~DarkRoses_WeatherSync Debug",
                "~w~Zone: ~y~" .. zone,
                "~w~Wetter: ~y~" .. weather .. (weather ~= transWeather and " → " .. transWeather or ""),
                "~w~Zeit: ~y~" .. time,
                "~w~Lichter: ~" .. (lightsOn and "g~AN" or "r~AUS"),
                "~w~Position: ~y~" .. GetEntityCoords(PlayerPedId())
            }
            
            -- Text auf dem Bildschirm anzeigen
            for i, line in ipairs(debugText) do
                SetTextFont(4)
                SetTextScale(0.4, 0.4)
                SetTextColour(255, 255, 255, 255)
                SetTextDropshadow(0, 0, 0, 0, 255)
                SetTextEdge(2, 0, 0, 0, 150)
                SetTextDropShadow()
                SetTextOutline()
                SetTextEntry("STRING")
                AddTextComponentString(line)
                DrawText(0.01, 0.7 + (i * 0.03))
            end
        end
    end
end)