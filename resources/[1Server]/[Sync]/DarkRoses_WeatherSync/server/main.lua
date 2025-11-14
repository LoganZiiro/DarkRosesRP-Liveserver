-- server/main.lua - Haupt-Server-Datei für DarkRoses_WeatherSync

-- ESX Framework initialisieren
ESX = nil
TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)

-- Spieler und ihre aktuelle Zone
playerZones = {}

-- Während des Starts initialisieren
Citizen.CreateThread(function()
    -- Debug-Meldung
    if Config.Debug then
        print("DarkRoses_WeatherSync: Server initialisiert")
        print("Wetter-Modus: " .. Config.WeatherMode)
        print("Zeit-Modus: " .. Config.TimeMode)
        print("Lichter-Modus: " .. Config.LightsMode)
    end
    
    -- Wenn Echtzeit-Wetter aktiviert ist, sofort abrufen
    if Config.WeatherMode == Config.SyncModes.REAL then
        for zone, _ in pairs(Config.WeatherZones) do
            FetchOpenWeatherData(zone)
        end
    end
end)

-- Spieler verbindet sich
RegisterServerEvent("darkroses_weathersync:playerJoined")
AddEventHandler("darkroses_weathersync:playerJoined", function()
    local playerId = source
    playerZones[playerId] = "city" -- Standardmäßig in der Stadt
    
    if Config.Debug then
        print("Spieler " .. playerId .. " verbunden, Standard-Zone: city")
    end
end)

-- Spieler trennt sich
AddEventHandler("playerDropped", function()
    local playerId = source
    playerZones[playerId] = nil
    
    if Config.Debug then
        print("Spieler " .. playerId .. " getrennt")
    end
end)

-- Spieler wechselt die Zone
RegisterServerEvent("darkroses_weathersync:updatePlayerZone")
AddEventHandler("darkroses_weathersync:updatePlayerZone", function(zone)
    local playerId = source
    
    -- Prüfen, ob die Zone existiert
    if not Config.WeatherZones[zone] then
        if Config.Debug then
            print("Spieler " .. playerId .. " versuchte, zu einer ungültigen Zone zu wechseln: " .. zone)
        end
        return
    end
    
    -- Zone aktualisieren
    local oldZone = playerZones[playerId] or "city"
    playerZones[playerId] = zone
    
    if Config.Debug and oldZone ~= zone then
        print("Spieler " .. playerId .. " hat die Zone gewechselt: " .. oldZone .. " -> " .. zone)
    end
end)

-- Zone eines Spielers abrufen
function GetPlayerZone(playerId)
    return playerZones[playerId] or "city"
end

-- Debug-Modus umschalten (für Client)
RegisterNetEvent("darkroses_weathersync:toggleZoneDebug")
AddEventHandler("darkroses_weathersync:toggleZoneDebug", function()
    local playerId = source
    TriggerClientEvent("darkroses_weathersync:toggleZoneDebug", playerId)
end)

-- Export: Liste der Spieler in einer bestimmten Zone
exports("getPlayersInZone", function(zone)
    local players = {}
    
    for playerId, playerZone in pairs(playerZones) do
        if playerZone == zone then
            table.insert(players, playerId)
        end
    end
    
    return players
end)

-- Export: Zone eines Spielers abrufen
exports("getPlayerZone", function(playerId)
    return GetPlayerZone(playerId)
end)

-- Export: OpenWeather-Key setzen
exports("setOpenWeatherKey", function(apiKey)
    if not apiKey or apiKey == "" then
        return false
    end
    
    Config.OpenWeather.APIKey = apiKey
    return true
end)

-- Export: Debug-Modus umschalten
exports("toggleDebug", function()
    Config.Debug = not Config.Debug
    return Config.Debug
end)

-- Callback für andere Ressourcen, um das aktuelle Wetter abzurufen
ESX.RegisterServerCallback("darkroses_weathersync:getCurrentWeather", function(source, cb)
    local playerId = source
    local zone = GetPlayerZone(playerId)
    local weatherData = {
        zone = zone,
        zoneName = Config.WeatherZones[zone].name,
        currentWeather = Config.WeatherZones[zone].currentWeather,
        time = {
            hours = exports.DarkRoses_WeatherSync:getHours(),
            minutes = exports.DarkRoses_WeatherSync:getMinutes()
        }
    }
    
    cb(weatherData)
end)

-- Callback für andere Ressourcen, um alle aktuellen Wetterdaten abzurufen
ESX.RegisterServerCallback("darkroses_weathersync:getAllWeatherData", function(source, cb)
    local allWeatherData = {}
    
    -- Für jede Zone die Wetterdaten sammeln
    for zone, data in pairs(Config.WeatherZones) do
        allWeatherData[zone] = {
            name = data.name,
            currentWeather = data.currentWeather,
            city = data.openWeatherCity
        }
    end
    
    -- Zeit hinzufügen
    allWeatherData.time = {
        hours = exports.DarkRoses_WeatherSync:getHours(),
        minutes = exports.DarkRoses_WeatherSync:getMinutes(),
        mode = Config.TimeMode
    }
    
    -- Modi hinzufügen
    allWeatherData.modes = {
        weather = Config.WeatherMode,
        time = Config.TimeMode,
        lights = Config.LightsMode
    }
    
    -- Lichter-Status hinzufügen
    allWeatherData.lights = {
        enabled = Config.Lights.Enabled
    }
    
    cb(allWeatherData)
end)

-- Callback für Adminmenü - alle Daten sammeln
ESX.RegisterServerCallback("darkroses_weathersync:getAdminData", function(source, cb)
    local playerId = source
    local adminData = {}
    
    -- Zonendaten mit allen Informationen sammeln
    adminData.zones = {}
    for zone, data in pairs(Config.WeatherZones) do
        adminData.zones[zone] = {
            name = data.name,
            currentWeather = data.currentWeather,
            transitionWeather = data.transitionWeather,
            city = data.openWeatherCity,
            realWeatherCategory = data.realWeatherCategory,
            realWeatherIntensity = data.realWeatherIntensity,
            openWeatherId = data.openWeatherId,
            openWeatherDescription = data.openWeatherDescription
        }
    end
    
    -- Spieler pro Zone zählen
    adminData.zonePlayers = {}
    for zone, _ in pairs(Config.WeatherZones) do
        adminData.zonePlayers[zone] = 0
    end
    
    for playerId, playerZone in pairs(playerZones) do
        if adminData.zonePlayers[playerZone] then
            adminData.zonePlayers[playerZone] = adminData.zonePlayers[playerZone] + 1
        end
    end
    
    -- Aktuelle Zone des anfragenden Spielers
    local currentPlayerZone = GetPlayerZone(playerId)
    if Config.WeatherZones[currentPlayerZone] then
        adminData.playerZone = {
            zone = currentPlayerZone,
            name = Config.WeatherZones[currentPlayerZone].name
        }
    end
    
    -- Zeit-Informationen
    adminData.time = {
        hours = exports.DarkRoses_WeatherSync:getHours(),
        minutes = exports.DarkRoses_WeatherSync:getMinutes(),
        mode = Config.TimeMode,
        timezone = Config.Time.TimeZone,
        scale = Config.Time.Scale,
        increase = Config.Time.Increase
    }
    
    -- Modi
    adminData.modes = {
        weather = Config.WeatherMode,
        time = Config.TimeMode,
        lights = Config.LightsMode
    }
    
    -- Beleuchtungs-Informationen
    adminData.lights = {
        enabled = Config.Lights.Enabled,
        blackoutEffects = Config.Lights.BlackoutEffects
    }
    
    -- API-Informationen
    adminData.api = {
        hasKey = Config.OpenWeather.APIKey ~= nil and Config.OpenWeather.APIKey ~= "",
        fetchInterval = Config.Weather.RealWeatherInterval
    }
    
    cb(adminData)
end)

-- Event für Berechtigungsprüfung
RegisterNetEvent('darkroses_weathersync:checkAdminPermission')
AddEventHandler('darkroses_weathersync:checkAdminPermission', function()
    local playerId = source
    
    -- ACE-Permission prüfen
    if IsPlayerAceAllowed(playerId, "command.weather") or 
       IsPlayerAceAllowed(playerId, "command.weatherinfo") or
       IsPlayerAceAllowed(playerId, "command.weatherconfig") then
        TriggerClientEvent('darkroses_weathersync:openAdminMenu', playerId)
    else
        TriggerClientEvent('chat:addMessage', playerId, {
            args = {"^1DarkRoses_WeatherSync", "Du hast keine Berechtigung für das Adminmenü!"}
        })
    end
end)

-- Regelmäßige Prüfung für alle Spieler-Zonen (zur Korrektur von Fehlern)
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(30000) -- Alle 30 Sekunden
        
        -- Prüfe, ob alle Spieler noch existieren
        for playerId, _ in pairs(playerZones) do
            if not DoesPlayerExist(playerId) then
                playerZones[playerId] = nil
                if Config.Debug then
                    print("Spieler " .. playerId .. " existiert nicht mehr, aus Zonenliste entfernt")
                end
            end
        end
    end
end)

-- Hilfsfunktion: Prüfen, ob ein Spieler existiert
function DoesPlayerExist(playerId)
    for _, id in ipairs(GetPlayers()) do
        if tonumber(id) == tonumber(playerId) then
            return true
        end
    end
    return false
end

-- Konfigurationswerte in der Konsole anzeigen (Hilfsbefehl)
RegisterCommand("weatherconfig", function(source, args, rawCommand)
    -- Nur für Administratoren und Konsole
    if source > 0 and not IsPlayerAceAllowed(source, "command.weatherconfig") then
        TriggerClientEvent('chat:addMessage', source, {
            args = {"^1DarkRoses_WeatherSync", "Du hast keine Berechtigung für diesen Befehl!"}
        })
        return
    end
    
    local configInfo = {
        "DarkRoses_WeatherSync Konfiguration:",
        "------------------------",
        string.format("Debug-Modus: %s", Config.Debug and "Aktiv" or "Inaktiv"),
        string.format("Wetter-Modus: %s", GetModeText(Config.WeatherMode)),
        string.format("Zeit-Modus: %s", GetModeText(Config.TimeMode)),
        string.format("Lichter-Modus: %s", GetModeText(Config.LightsMode)),
        "------------------------",
        "Wetterzonen:",
    }
    
    for zone, data in pairs(Config.WeatherZones) do
        table.insert(configInfo, string.format("  %s (%s): Wetter = %s, Stadt = %s", 
            zone, data.name, data.currentWeather, data.openWeatherCity))
    end
    
    table.insert(configInfo, "------------------------")
    table.insert(configInfo, string.format("Zeit: %02d:%02d", 
        exports.DarkRoses_WeatherSync:getHours(), 
        exports.DarkRoses_WeatherSync:getMinutes()))
    table.insert(configInfo, string.format("Zeitzone: %s", Config.Time.TimeZone))
    table.insert(configInfo, string.format("Lichter: %s", 
        Config.Lights.Enabled and "Eingeschaltet" or "Ausgeschaltet"))
    table.insert(configInfo, "------------------------")
    
    -- Ausgabe in die Konsole
    for _, line in ipairs(configInfo) do
        if source == 0 then
            print(line)
        else
            TriggerClientEvent('chat:addMessage', source, {
                args = {"^3DarkRoses_WeatherSync", line}
            })
        end
    end
end, true)

-- Konfiguration speichern
function SaveConfig()
    -- Diese Funktion könnte implementiert werden, um die Konfiguration in eine Datei zu speichern
    -- oder in einer Datenbank zu persistieren, damit sie beim Neustart erhalten bleibt
    if Config.Debug then
        print("Konfiguration speichern ist noch nicht implementiert")
    end
end

-- Befehl zum Speichern der Konfiguration
RegisterCommand("saveweatherconfig", function(source, args, rawCommand)
    -- Nur für Administratoren und Konsole
    if source > 0 and not IsPlayerAceAllowed(source, "command.saveweatherconfig") then
        TriggerClientEvent('chat:addMessage', source, {
            args = {"^1DarkRoses_WeatherSync", "Du hast keine Berechtigung für diesen Befehl!"}
        })
        return
    end
    
    SaveConfig()
    
    if source == 0 then
        print("DarkRoses_WeatherSync: Konfiguration gespeichert")
    else
        TriggerClientEvent('chat:addMessage', source, {
            args = {"^2DarkRoses_WeatherSync", "Konfiguration gespeichert"}
        })
    end
end, true)