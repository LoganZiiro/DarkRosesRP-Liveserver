-- server/weather.lua - Serverlogik für die Wettersynchronisation

-- Nächster Zeitpunkt für Wetterabruf
local nextWeatherFetch = 0
-- Nächster Zeitpunkt für Echtzeit-Wetterabruf (für Hybrid-Modus)
local nextRealWeatherFetch = 0

-- Zufälligen Übergang zum nächsten Wetter für eine Zone bestimmen
function GetNextWeather(zone)
    local currentWeather = Config.WeatherZones[zone].currentWeather
    
    if not Config.WeatherSwitches[currentWeather] then
        if Config.Debug then
            print("Warnung: Keine Wetterwechsel für " .. currentWeather .. " definiert, verwende CLEAR")
        end
        return "CLEAR"
    end
    
    local options = Config.WeatherSwitches[currentWeather]
    if #options == 0 then
        if Config.Debug then
            print("Warnung: " .. currentWeather .. " hat keine Wechseloptionen, verwende CLEAR")
        end
        return "CLEAR"
    end
    
    return options[math.random(1, #options)]
end

-- Wetter für eine bestimmte Zone setzen
function SetZoneWeather(zone, weather, force)
    force = force or false
    
    if not zone or not Config.WeatherZones[zone] then
        if Config.Debug then 
            print("Ungültige Zone: " .. tostring(zone))
        end
        return false
    end
    
    if not IsWeatherValid(weather) then
        if Config.Debug then
            print("Ungültiges Wetter: " .. tostring(weather))
        end
        return false
    end
    
    local zoneData = Config.WeatherZones[zone]
    
    -- Für Echtzeit-Wetter kann das Wetter nicht direkt geändert werden ohne force
    if Config.WeatherMode == Config.SyncModes.REAL and not force then
        if Config.Debug then
            print("Wetter kann im REAL-Modus nicht ohne force geändert werden")
        end
        return false
    end
    
    -- Wenn dynamisches Wetter und ein Übergang stattfindet
    if Config.WeatherMode == Config.SyncModes.DYNAMIC or Config.WeatherMode == Config.SyncModes.HYBRID then
        zoneData.transitionWeather = weather
        local now = GetGameTimer()
        zoneData.transitionFinish = now + Config.Weather.Transition
        
        -- Für jeden Spieler in dieser Zone
        for _, playerId in ipairs(GetPlayers()) do
            local playerZone = GetPlayerZone(playerId)
            if playerZone == zone then
                TriggerClientEvent("darkroses_weathersync:setWeather", playerId, 
                    zoneData.currentWeather, weather, Config.Weather.Transition)
            end
        end
        
        if Config.Debug then
            print("Wetterwechsel zu " .. weather .. " in " .. zone .. " gestartet")
        end
        return true
    -- Bei statischem Wetter sofort ändern
    elseif Config.WeatherMode == Config.SyncModes.STATIC then
        zoneData.currentWeather = weather
        zoneData.transitionWeather = weather
        
        -- Für jeden Spieler in dieser Zone
        for _, playerId in ipairs(GetPlayers()) do
            local playerZone = GetPlayerZone(playerId)
            if playerZone == zone then
                TriggerClientEvent("darkroses_weathersync:setWeather", playerId, weather, weather, 0)
            end
        end
        
        if Config.Debug then
            print("Wetter in " .. zone .. " auf " .. weather .. " gesetzt")
        end
        return true
    end
    
    return false
end

-- Prüfen, ob ein Wettertyp gültig ist
function IsWeatherValid(weather)
    for _, validType in ipairs(Config.ValidWeather) do
        if validType == weather then
            return true
        end
    end
    return false
end

-- Wettermodus setzen
function SetWeatherMode(mode)
    if mode < -1 or mode > 3 then return false end
    Config.WeatherMode = mode
    nextWeatherFetch = 0
    nextRealWeatherFetch = 0
    return true
end

-- Spieler-Zone abrufen
function GetPlayerZone(playerId)
    return playerZones[playerId] or "city"
end

-- Nächstes dynamisches Wetter innerhalb der gleichen Kategorie abrufen
function GetNextDynamicWeather(zone)
    local zoneData = Config.WeatherZones[zone]
    
    -- Wenn wir Echtzeit-Wetterkategorie-Daten haben
    if zoneData.realWeatherCategory and zoneData.weatherVariations then
        -- Zufällige Variation aus der gleichen Wetterkategorie abrufen
        local variations = zoneData.weatherVariations
        return variations[math.random(#variations)]
    else
        -- Fallback auf das ursprüngliche dynamische Wettersystem
        return GetNextWeather(zone)
    end
end

-- Wetter aktualisieren (wird regelmäßig aufgerufen)
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(1000) -- Check jede Sekunde
        local currentTime = GetGameTimer()
        
        -- Wetter-Update basierend auf Modus
        if Config.WeatherMode == Config.SyncModes.DISABLED then
            -- Nichts tun, wenn deaktiviert
        elseif Config.WeatherMode == Config.SyncModes.DYNAMIC then
            -- Dynamisches Wetter
            if currentTime >= nextWeatherFetch then
                -- Für jede Zone ein neues Wetter festlegen
                for zone, zoneData in pairs(Config.WeatherZones) do
                    local newWeather = GetNextWeather(zone)
                    
                    -- Nur ändern, wenn es sich unterscheidet
                    if newWeather ~= zoneData.currentWeather then
                        SetZoneWeather(zone, newWeather)
                    else
                        if Config.Debug then
                            print("Zone " .. zone .. " behält Wetter " .. newWeather)
                        end
                    end
                end
                
                -- Nächsten Wechsel planen
                nextWeatherFetch = currentTime + math.random(Config.Weather.MinSwitch, Config.Weather.MaxSwitch)
                
                if Config.Debug then
                    print("Nächstes Wetter-Update bei: " .. nextWeatherFetch)
                end
            end
            
            -- Überprüfen, ob Wetter-Übergänge abgeschlossen sind
            for zone, zoneData in pairs(Config.WeatherZones) do
                if zoneData.currentWeather ~= zoneData.transitionWeather and 
                   zoneData.transitionFinish > 0 and
                   currentTime >= zoneData.transitionFinish then
                    
                    zoneData.currentWeather = zoneData.transitionWeather
                    zoneData.transitionFinish = 0
                    
                    if Config.Debug then
                        print("Wetterwechsel in " .. zone .. " abgeschlossen")
                    end
                end
            end
            
        elseif Config.WeatherMode == Config.SyncModes.REAL then
            -- Echtzeit-Wetter
            if currentTime >= nextWeatherFetch then
                -- Wetter für jede Zone abrufen
                for zone, _ in pairs(Config.WeatherZones) do
                    FetchOpenWeatherData(zone)
                end
                
                -- In 5 Minuten erneut abrufen
                nextWeatherFetch = currentTime + 300000 -- 5 Minuten
                
                if Config.Debug then
                    print("Nächster OpenWeather-Abruf bei: " .. nextWeatherFetch)
                end
            end
        elseif Config.WeatherMode == Config.SyncModes.HYBRID then
            -- HYBRID-MODUS - Kombination aus Echtzeit- und dynamischem Wetter
            
            -- Prüfen, ob es Zeit ist, neue Echtzeit-Wetterdaten abzurufen
            if currentTime >= nextRealWeatherFetch then
                -- Echtzeit-Wetter für alle Zonen abrufen
                for zone, _ in pairs(Config.WeatherZones) do
                    FetchOpenWeatherData(zone)
                end
                
                -- Nächsten Echtzeit-Wetter-Abruf festlegen
                nextRealWeatherFetch = currentTime + Config.Weather.RealWeatherInterval
                
                if Config.Debug then
                    print("Echtzeit-Wetter für alle Zonen abgerufen")
                    print("Nächstes Echtzeit-Wetter-Update in " .. 
                          math.floor(Config.Weather.RealWeatherInterval / 60000) .. " Minuten")
                end
            end
            
            -- Prüfen, ob es Zeit für dynamische Variationen ist
            if currentTime >= nextWeatherFetch then
                -- Dynamische Variationen innerhalb der Echtzeit-Wetterkategorie aktualisieren
                for zone, zoneData in pairs(Config.WeatherZones) do
                    -- Nur wenn wir Echtzeit-Wetterkategorie-Daten haben
                    if zoneData.realWeatherCategory and zoneData.weatherVariations then
                        -- Nächstes dynamisches Wetter innerhalb der gleichen Kategorie abrufen
                        local newWeather = GetNextDynamicWeather(zone)
                        
                        -- Nur ändern, wenn es sich unterscheidet
                        if newWeather ~= zoneData.currentWeather then
                            -- Neues Wetter mit Übergang setzen
                            zoneData.transitionWeather = newWeather
                            local transitionTime = Config.Weather.Transition
                            zoneData.transitionFinish = currentTime + transitionTime
                            
                            -- Spieler in dieser Zone benachrichtigen
                            for _, playerId in ipairs(GetPlayers()) do
                                local playerZone = GetPlayerZone(playerId)
                                if playerZone == zone then
                                    TriggerClientEvent("darkroses_weathersync:setWeather", playerId, 
                                                      zoneData.currentWeather, newWeather, transitionTime)
                                end
                            end
                            
                            if Config.Debug then
                                print("Zone " .. zone .. " dynamische Variation wechselt zu " .. newWeather .. 
                                      " (innerhalb Kategorie " .. zoneData.realWeatherCategory .. ")")
                            end
                        end
                    end
                end
                
                -- Nächsten dynamischen Update-Zeitpunkt festlegen
                nextWeatherFetch = currentTime + math.random(Config.Weather.MinDynamicCycle, Config.Weather.MaxDynamicCycle)
                
                if Config.Debug then
                    print("Nächste dynamische Wetter-Variation in " .. 
                          math.floor((nextWeatherFetch - currentTime) / 60000) .. " Minuten")
                end
            end
            
            -- Prüfen, ob Wetter-Übergänge abgeschlossen sind
            for zone, zoneData in pairs(Config.WeatherZones) do
                if zoneData.currentWeather ~= zoneData.transitionWeather and 
                   zoneData.transitionFinish > 0 and
                   currentTime >= zoneData.transitionFinish then
                    
                    zoneData.currentWeather = zoneData.transitionWeather
                    zoneData.transitionFinish = 0
                    
                    if Config.Debug then
                        print("Wetterwechsel in Zone " .. zone .. " abgeschlossen: " .. zoneData.currentWeather)
                    end
                end
            end
        end
        
        Citizen.Wait(1000) -- Hauptintervall: 1 Sekunde
    end
end)

-- Spieler fordert Wetter für seine Zone an
RegisterServerEvent("darkroses_weathersync:requestZoneWeather")
AddEventHandler("darkroses_weathersync:requestZoneWeather", function(zone)
    local playerId = source
    local zoneData = Config.WeatherZones[zone] or Config.WeatherZones["city"]
    
    if Config.Debug then
        print("Spieler " .. playerId .. " fordert Wetter für Zone " .. zone .. " an")
    end
    
    if Config.WeatherMode == Config.SyncModes.DYNAMIC or Config.WeatherMode == Config.SyncModes.HYBRID then
        -- Bei dynamischem Wetterübergang die Übergangszeit berechnen
        local transitionTime = 0
        if zoneData.transitionFinish > 0 then
            transitionTime = zoneData.transitionFinish - GetGameTimer()
            if transitionTime < 0 then transitionTime = 0 end
        end
        
        TriggerClientEvent("darkroses_weathersync:setWeather", playerId, 
            zoneData.currentWeather, zoneData.transitionWeather, transitionTime)
    else
        -- Bei statischem oder Echtzeit-Wetter, sofortiger Wechsel
        TriggerClientEvent("darkroses_weathersync:setWeather", playerId, 
            zoneData.currentWeather, zoneData.currentWeather, 0)
    end
end)

-- Export-Funktionen
exports("getWeatherMode", function() return Config.WeatherMode end)
exports("setWeatherMode", SetWeatherMode)
exports("getZoneWeather", function(zone)
    if not Config.WeatherZones[zone] then
        return "CLEAR"
    end
    return Config.WeatherZones[zone].currentWeather
end)
exports("setZoneWeather", SetZoneWeather)
exports("isWeatherValid", IsWeatherValid)
exports("getNextWeatherFetch", function() return nextWeatherFetch end)
exports("getNextRealWeatherFetch", function() return nextRealWeatherFetch end)
exports("getNextDynamicWeather", GetNextDynamicWeather)