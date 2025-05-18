-- server/commands.lua - Konsolenbefehle für DarkRoses_WeatherSync

-- Hilfsfunktion für Split
function Split(s, delimiter)
    local result = {}
    for match in (s..delimiter):gmatch("(.-)"..delimiter) do
        table.insert(result, match)
    end
    return result
end

-- Hilfsfunktion für Modi
function GetModeText(mode)
    if mode == Config.SyncModes.DISABLED then return "DEAKTIVIERT"
    elseif mode == Config.SyncModes.DYNAMIC then return "DYNAMISCH"
    elseif mode == Config.SyncModes.STATIC then return "STATISCH"
    elseif mode == Config.SyncModes.REAL then return "ECHTZEIT"
    elseif mode == Config.SyncModes.HYBRID then return "HYBRID" -- Add this line
    else return "UNBEKANNT"
    end
end

-- Wetter-Befehl
RegisterCommand("weather", function(source, args, rawCommand)
    -- Nur für Administratoren
    if source > 0 and not IsPlayerAceAllowed(source, Config.CommandPermissions.weather) then
        TriggerClientEvent('chat:addMessage', source, {
            args = {"^1DarkRoses_WeatherSync", "Du hast keine Berechtigung für diesen Befehl!"}
        })
        return
    end
    
    if #args == 0 then
        -- Aktuelles Wetter anzeigen
        local info = "Aktuelles Wetter:\n"
        for zone, data in pairs(Config.WeatherZones) do
            info = info .. zone .. ": " .. data.currentWeather .. "\n"
        end
        
        if source == 0 then
            print(info)
        else
            TriggerClientEvent('chat:addMessage', source, {
                args = {"^1DarkRoses_WeatherSync", info}
            })
        end
        return
    end
    
    local newWeather = string.upper(args[1])
    local targetZone = args[2] or "all"
    local force = args[3] == "force"
    
    if newWeather == "?" then
        -- Verfügbare Wetterarten anzeigen
        local weatherList = table.concat(Config.ValidWeather, ", ")
        
        if source == 0 then
            print("Gültige Wettertypen: " .. weatherList)
        else
            TriggerClientEvent('chat:addMessage', source, {
                args = {"^1DarkRoses_WeatherSync", "Gültige Wettertypen: " .. weatherList}
            })
        end
        return
    end
    
    -- Prüfen, ob das Wetter gültig ist
    local validWeather = false
    for _, w in ipairs(Config.ValidWeather) do
        if w == newWeather then
            validWeather = true
            break
        end
    end
    
    if not validWeather then
        if source == 0 then
            print("Ungültiger Wettertyp: " .. newWeather)
        else
            TriggerClientEvent('chat:addMessage', source, {
                args = {"^1DarkRoses_WeatherSync", "Ungültiger Wettertyp: " .. newWeather}
            })
        end
        return
    end
    
    if targetZone == "all" then
        -- Wetter in allen Zonen ändern
        for zone, _ in pairs(Config.WeatherZones) do
            SetZoneWeather(zone, newWeather, force)
        end
        
        if source == 0 then
            print("Wetter in allen Zonen auf " .. newWeather .. " gesetzt")
        else
            TriggerClientEvent('chat:addMessage', source, {
                args = {"^1DarkRoses_WeatherSync", "Wetter in allen Zonen auf " .. newWeather .. " gesetzt"}
            })
        end
    else
        -- Wetter in einer bestimmten Zone ändern
        if Config.WeatherZones[targetZone] then
            SetZoneWeather(targetZone, newWeather, force)
            
            if source == 0 then
                print("Wetter in " .. targetZone .. " auf " .. newWeather .. " gesetzt")
            else
                TriggerClientEvent('chat:addMessage', source, {
                    args = {"^1DarkRoses_WeatherSync", "Wetter in " .. targetZone .. " auf " .. newWeather .. " gesetzt"}
                })
            end
        else
            if source == 0 then
                print("Ungültige Zone: " .. targetZone)
            else
                TriggerClientEvent('chat:addMessage', source, {
                    args = {"^1DarkRoses_WeatherSync", "Ungültige Zone: " .. targetZone}
                })
            end
        end
    end
end, true)

-- Zeit-Befehl
RegisterCommand("time", function(source, args, rawCommand)
    -- Nur für Administratoren
    if source > 0 and not IsPlayerAceAllowed(source, Config.CommandPermissions.time) then
        TriggerClientEvent('chat:addMessage', source, {
            args = {"^1DarkRoses_WeatherSync", "Du hast keine Berechtigung für diesen Befehl!"}
        })
        return
    end
    
    if #args == 0 then
        -- Aktuelle Zeit anzeigen
        local timeStr = string.format("%02d:%02d", exports.DarkRoses_WeatherSync:getHours(), exports.DarkRoses_WeatherSync:getMinutes())
        
        if source == 0 then
            print("Aktuelle Zeit: " .. timeStr)
        else
            TriggerClientEvent('chat:addMessage', source, {
                args = {"^1DarkRoses_WeatherSync", "Aktuelle Zeit: " .. timeStr}
            })
        end
        return
    end
    
    local newHours, newMinutes
    
    if #args == 1 and string.find(args[1], ":") then
        -- Format "HH:MM"
        local parts = Split(args[1], ":")
        newHours = tonumber(parts[1])
        newMinutes = tonumber(parts[2])
    else
        -- Format "HH MM"
        newHours = tonumber(args[1])
        newMinutes = tonumber(args[2] or "0")
    end
    
    if not newHours or not newMinutes then
        if source == 0 then
            print("Ungültiges Zeitformat. Verwende 'time HH MM' oder 'time HH:MM'")
        else
            TriggerClientEvent('chat:addMessage', source, {
                args = {"^1DarkRoses_WeatherSync", "Ungültiges Zeitformat. Verwende 'time HH MM' oder 'time HH:MM'"}
            })
        end
        return
    end
    
    -- Zeit-Werte normalisieren
    newHours = newHours % 24
    newMinutes = newMinutes % 60
    
    -- Zeit setzen
    exports.DarkRoses_WeatherSync:setTime(newHours, newMinutes)
    
    local timeStr = string.format("%02d:%02d", newHours, newMinutes)
    if source == 0 then
        print("Zeit gesetzt auf: " .. timeStr)
    else
        TriggerClientEvent('chat:addMessage', source, {
            args = {"^1DarkRoses_WeatherSync", "Zeit gesetzt auf: " .. timeStr}
        })
    end
end, true)

-- Wetter-Modus-Befehl
RegisterCommand("weathermode", function(source, args, rawCommand)
    -- Only for administrators
    if source > 0 and not IsPlayerAceAllowed(source, Config.CommandPermissions.weathermode) then
        TriggerClientEvent('chat:addMessage', source, {
            args = {"^1DarkRoses_WeatherSync", "Du hast keine Berechtigung für diesen Befehl!"}
        })
        return
    end
    
    if #args == 0 then
        -- Show current mode
        local currentMode = GetModeText(Config.WeatherMode)
        
        if source == 0 then
            print("Aktueller Wetter-Modus: " .. currentMode)
        else
            TriggerClientEvent('chat:addMessage', source, {
                args = {"^1DarkRoses_WeatherSync", "Aktueller Wetter-Modus: " .. currentMode}
            })
        end
        return
    end
    
    local newMode = tonumber(args[1])
    
    -- Update the condition to include HYBRID mode (3)
    if not newMode or newMode < -1 or newMode > 3 then
        if source == 0 then
            print("Ungültiger Modus. Verwende -1 (DEAKTIVIERT), 0 (DYNAMISCH), 1 (STATISCH), 2 (ECHTZEIT) oder 3 (HYBRID)")
        else
            TriggerClientEvent('chat:addMessage', source, {
                args = {"^1DarkRoses_WeatherSync", "Ungültiger Modus. Verwende -1 (DEAKTIVIERT), 0 (DYNAMISCH), 1 (STATISCH), 2 (ECHTZEIT) oder 3 (HYBRID)"}
            })
        end
        return
    end
    
    -- Set mode
    Config.WeatherMode = newMode
    
    -- Reset next fetch time
    nextWeatherFetch = 0
    if newMode == Config.SyncModes.HYBRID or newMode == Config.SyncModes.REAL then
        nextRealWeatherFetch = 0 -- Also reset real weather fetch time
    end
    
    local modeText = GetModeText(newMode)
    
    if source == 0 then
        print("Wetter-Modus gesetzt auf: " .. modeText)
    else
        TriggerClientEvent('chat:addMessage', source, {
            args = {"^1DarkRoses_WeatherSync", "Wetter-Modus gesetzt auf: " .. modeText}
        })
    end
    
    -- If switching to HYBRID mode, fetch real weather immediately
    if newMode == Config.SyncModes.HYBRID then
        for zone, _ in pairs(Config.WeatherZones) do
            FetchOpenWeatherData(zone)
        end
        
        if source == 0 then
            print("Echtzeit-Wetterdaten für alle Zonen abgerufen als Basis für den Hybrid-Modus")
        else
            TriggerClientEvent('chat:addMessage', source, {
                args = {"^1DarkRoses_WeatherSync", "Echtzeit-Wetterdaten für alle Zonen abgerufen als Basis für den Hybrid-Modus"}
            })
        end
    end
end, true)

-- Zeit-Modus-Befehl
RegisterCommand("timemode", function(source, args, rawCommand)
    -- Nur für Administratoren
    if source > 0 and not IsPlayerAceAllowed(source, Config.CommandPermissions.timemode) then
        TriggerClientEvent('chat:addMessage', source, {
            args = {"^1DarkRoses_WeatherSync", "Du hast keine Berechtigung für diesen Befehl!"}
        })
        return
    end
    
    if #args == 0 then
        -- Aktuellen Modus anzeigen
        local currentMode = GetModeText(Config.TimeMode)
        
        if source == 0 then
            print("Aktueller Zeit-Modus: " .. currentMode)
        else
            TriggerClientEvent('chat:addMessage', source, {
                args = {"^1DarkRoses_WeatherSync", "Aktueller Zeit-Modus: " .. currentMode}
            })
        end
        return
    end
    
    local newMode = tonumber(args[1])
    
    if not newMode or newMode < -1 or newMode > 2 then
        if source == 0 then
            print("Ungültiger Modus. Verwende -1 (DEAKTIVIERT), 0 (DYNAMISCH), 1 (STATISCH) oder 2 (ECHTZEIT)")
        else
            TriggerClientEvent('chat:addMessage', source, {
                args = {"^1DarkRoses_WeatherSync", "Ungültiger Modus. Verwende -1 (DEAKTIVIERT), 0 (DYNAMISCH), 1 (STATISCH) oder 2 (ECHTZEIT)"}
            })
        end
        return
    end
    
    -- Modus setzen
    Config.TimeMode = newMode
    
    local modeText = GetModeText(newMode)
    
    if source == 0 then
        print("Zeit-Modus gesetzt auf: " .. modeText)
    else
        TriggerClientEvent('chat:addMessage', source, {
            args = {"^1DarkRoses_WeatherSync", "Zeit-Modus gesetzt auf: " .. modeText}
        })
    end
end, true)

-- Lichter-Befehl
RegisterCommand("lights", function(source, args, rawCommand)
    -- Nur für Administratoren
    if source > 0 and not IsPlayerAceAllowed(source, Config.CommandPermissions.lights) then
        TriggerClientEvent('chat:addMessage', source, {
            args = {"^1DarkRoses_WeatherSync", "Du hast keine Berechtigung für diesen Befehl!"}
        })
        return
    end
    
    if #args == 0 then
        -- Aktuellen Status anzeigen
        local status = exports.DarkRoses_WeatherSync:areLightsEnabled() and "EINGESCHALTET" or "AUSGESCHALTET"
        
        if source == 0 then
            print("Künstliche Lichter sind: " .. status)
        else
            TriggerClientEvent('chat:addMessage', source, {
                args = {"^1DarkRoses_WeatherSync", "Künstliche Lichter sind: " .. status}
            })
        end
        return
    end
    
    local newStatus = args[1]:lower()
    local enabled = false
    
    if newStatus == "1" or newStatus == "on" or newStatus == "true" or newStatus == "ja" or newStatus == "an" then
        enabled = true
    elseif newStatus == "0" or newStatus == "off" or newStatus == "false" or newStatus == "nein" or newStatus == "aus" then
        enabled = false
    else
        if source == 0 then
            print("Ungültiger Wert. Verwende 1/on/true/ja/an oder 0/off/false/nein/aus")
        else
            TriggerClientEvent('chat:addMessage', source, {
                args = {"^1DarkRoses_WeatherSync", "Ungültiger Wert. Verwende 1/on/true/ja/an oder 0/off/false/nein/aus"}
            })
        end
        return
    end
    
    -- Status setzen
    exports.DarkRoses_WeatherSync:setLights(enabled)
    
    local status = enabled and "EINGESCHALTET" or "AUSGESCHALTET"
    
    if source == 0 then
        print("Künstliche Lichter wurden " .. status)
    else
        TriggerClientEvent('chat:addMessage', source, {
            args = {"^1DarkRoses_WeatherSync", "Künstliche Lichter wurden " .. status}
        })
    end
end, true)

-- Lichter-Modus-Befehl
RegisterCommand("lightsmode", function(source, args, rawCommand)
    -- Nur für Administratoren
    if source > 0 and not IsPlayerAceAllowed(source, Config.CommandPermissions.lightsmode) then
        TriggerClientEvent('chat:addMessage', source, {
            args = {"^1DarkRoses_WeatherSync", "Du hast keine Berechtigung für diesen Befehl!"}
        })
        return
    end
    
    if #args == 0 then
        -- Aktuellen Modus anzeigen
        local currentMode = GetModeText(exports.DarkRoses_WeatherSync:getLightsSyncMode())
        
        if source == 0 then
            print("Aktueller Lichter-Modus: " .. currentMode)
        else
            TriggerClientEvent('chat:addMessage', source, {
                args = {"^1DarkRoses_WeatherSync", "Aktueller Lichter-Modus: " .. currentMode}
            })
        end
        return
    end
    
    local newMode = tonumber(args[1])
    
    if not newMode or newMode < -1 or newMode > 1 then
        if source == 0 then
            print("Ungültiger Modus. Verwende -1 (DEAKTIVIERT), 0 (DYNAMISCH) oder 1 (STATISCH)")
        else
            TriggerClientEvent('chat:addMessage', source, {
                args = {"^1DarkRoses_WeatherSync", "Ungültiger Modus. Verwende -1 (DEAKTIVIERT), 0 (DYNAMISCH) oder 1 (STATISCH)"}
            })
        end
        return
    end
    
    -- Modus setzen
    exports.DarkRoses_WeatherSync:setLightsSyncMode(newMode)
    
    local modeText = GetModeText(newMode)
    
    if source == 0 then
        print("Lichter-Modus gesetzt auf: " .. modeText)
    else
        TriggerClientEvent('chat:addMessage', source, {
            args = {"^1DarkRoses_WeatherSync", "Lichter-Modus gesetzt auf: " .. modeText}
        })
    end
end, true)

-- OpenWeather-Fetch-Befehl
RegisterCommand("fetchweather", function(source, args, rawCommand)
    -- Nur für Administratoren
    if source > 0 and not IsPlayerAceAllowed(source, Config.CommandPermissions.fetchweather) then
        TriggerClientEvent('chat:addMessage', source, {
            args = {"^1DarkRoses_WeatherSync", "Du hast keine Berechtigung für diesen Befehl!"}
        })
        return
    end
    
    -- Prüfen, ob der Real-Modus aktiv ist
    if Config.WeatherMode ~= Config.SyncModes.REAL then
        if source == 0 then
            print("Der Befehl kann nur im ECHTZEIT-Wettermodus verwendet werden.")
        else
            TriggerClientEvent('chat:addMessage', source, {
                args = {"^1DarkRoses_WeatherSync", "Der Befehl kann nur im ECHTZEIT-Wettermodus verwendet werden."}
            })
        end
        return
    end
    
    local targetZone = args[1] or "all"
    
    if targetZone == "all" then
        -- Wetter für alle Zonen abrufen
        for zone, _ in pairs(Config.WeatherZones) do
            FetchOpenWeatherData(zone)
        end
        
        if source == 0 then
            print("Wetter für alle Zonen von OpenWeatherMap abgerufen")
        else
            TriggerClientEvent('chat:addMessage', source, {
                args = {"^1DarkRoses_WeatherSync", "Wetter für alle Zonen von OpenWeatherMap abgerufen"}
            })
        end
    else
        -- Wetter für eine bestimmte Zone abrufen
        if Config.WeatherZones[targetZone] then
            FetchOpenWeatherData(targetZone)
            
            if source == 0 then
                print("Wetter für Zone " .. targetZone .. " von OpenWeatherMap abgerufen")
            else
                TriggerClientEvent('chat:addMessage', source, {
                    args = {"^1DarkRoses_WeatherSync", "Wetter für Zone " .. targetZone .. " von OpenWeatherMap abgerufen"}
                })
            end
        else
            if source == 0 then
                print("Ungültige Zone: " .. targetZone)
            else
                TriggerClientEvent('chat:addMessage', source, {
                    args = {"^1DarkRoses_WeatherSync", "Ungültige Zone: " .. targetZone}
                })
            end
        end
    end
    
    -- Nächsten Fetch zurücksetzen
    nextWeatherFetch = 0
end, true)

-- Zonen-Befehl
RegisterCommand("zones", function(source, args, rawCommand)
    -- Nur für Administratoren
    if source > 0 and not IsPlayerAceAllowed(source, Config.CommandPermissions.zones) then
        TriggerClientEvent('chat:addMessage', source, {
            args = {"^1DarkRoses_WeatherSync", "Du hast keine Berechtigung für diesen Befehl!"}
        })
        return
    end
    
    -- Verfügbare Zonen anzeigen
    local info = "Verfügbare Wetterzonen:\n"
    for zone, data in pairs(Config.WeatherZones) do
        info = info .. zone .. " (" .. data.name .. "): Stadt = " .. data.openWeatherCity .. "\n"
    end
    
    if source == 0 then
        print(info)
    else
        TriggerClientEvent('chat:addMessage', source, {
            args = {"^1DarkRoses_WeatherSync", info}
        })
    end
end, true)

-- Stadt-Befehl (für Zonen)
RegisterCommand("setcity", function(source, args, rawCommand)
    -- Nur für Administratoren
    if source > 0 and not IsPlayerAceAllowed(source, Config.CommandPermissions.setcity) then
        TriggerClientEvent('chat:addMessage', source, {
            args = {"^1DarkRoses_WeatherSync", "Du hast keine Berechtigung für diesen Befehl!"}
        })
        return
    end
    
    if #args < 2 then
        if source == 0 then
            print("Verwendung: /setcity [zone] [stadtname]")
        else
            TriggerClientEvent('chat:addMessage', source, {
                args = {"^1DarkRoses_WeatherSync", "Verwendung: /setcity [zone] [stadtname]"}
            })
        end
        return
    end
    
    local targetZone = args[1]:lower()
    table.remove(args, 1)
    local cityName = table.concat(args, " ")
    
    if not Config.WeatherZones[targetZone] then
        if source == 0 then
            print("Ungültige Zone: " .. targetZone)
        else
            TriggerClientEvent('chat:addMessage', source, {
                args = {"^1DarkRoses_WeatherSync", "Ungültige Zone: " .. targetZone}
            })
        end
        return
    end
    
    -- Stadt für die Zone setzen
    Config.WeatherZones[targetZone].openWeatherCity = cityName
    
    if source == 0 then
        print("Stadt für Zone " .. targetZone .. " wurde auf '" .. cityName .. "' gesetzt")
    else
        TriggerClientEvent('chat:addMessage', source, {
            args = {"^1DarkRoses_WeatherSync", "Stadt für Zone " .. targetZone .. " wurde auf '" .. cityName .. "' gesetzt"}
        })
    end
    
    -- Bei aktivem Echtzeit-Modus sofort aktualisieren
    if Config.WeatherMode == Config.SyncModes.REAL then
        FetchOpenWeatherData(targetZone)
    end
end, true)

-- Add a new command to explain the current weather in detail
RegisterCommand("weatherinfo", function(source, args, rawCommand)
    -- Only for administrators
    if source > 0 and not IsPlayerAceAllowed(source, "command.weatherinfo") then
        TriggerClientEvent('chat:addMessage', source, {
            args = {"^1DarkRoses_WeatherSync", "Du hast keine Berechtigung für diesen Befehl!"}
        })
        return
    end
    
    local targetZone = args[1] or "all"
    
    if targetZone == "all" then
        -- Show info for all zones
        for zone, zoneData in pairs(Config.WeatherZones) do
            local info = "Zone: " .. zone .. " (" .. zoneData.name .. ")\n"
            info = info .. "Aktuelles Wetter: " .. zoneData.currentWeather .. "\n"
            
            if zoneData.currentWeather ~= zoneData.transitionWeather then
                info = info .. "Übergang zu: " .. zoneData.transitionWeather .. "\n"
            end
            
            if zoneData.realWeatherCategory then
                info = info .. "Wetterkategorie: " .. zoneData.realWeatherCategory .. "\n"
                info = info .. "Intensität: " .. zoneData.realWeatherIntensity .. "\n"
                
                if zoneData.openWeatherId then
                    info = info .. "OpenWeather ID: " .. zoneData.openWeatherId .. "\n"
                    info = info .. "Beschreibung: " .. zoneData.openWeatherDescription .. "\n"
                end
            end
            
            if source == 0 then
                print(info)
            else
                TriggerClientEvent('chat:addMessage', source, {
                    args = {"^3DarkRoses_WeatherSync", info}
                })
            end
        end
    else
        -- Show info for a specific zone
        if Config.WeatherZones[targetZone] then
            local zoneData = Config.WeatherZones[targetZone]
            
            local info = "Zone: " .. targetZone .. " (" .. zoneData.name .. ")\n"
            info = info .. "Aktuelles Wetter: " .. zoneData.currentWeather .. "\n"
            
            if zoneData.currentWeather ~= zoneData.transitionWeather then
                info = info .. "Übergang zu: " .. zoneData.transitionWeather .. "\n"
            end
            
            if zoneData.realWeatherCategory then
                info = info .. "Wetterkategorie: " .. zoneData.realWeatherCategory .. "\n"
                info = info .. "Intensität: " .. zoneData.realWeatherIntensity .. "\n"
                
                if zoneData.openWeatherId then
                    info = info .. "OpenWeather ID: " .. zoneData.openWeatherId .. "\n"
                    info = info .. "Beschreibung: " .. zoneData.openWeatherDescription .. "\n"
                end
            end
            
            if source == 0 then
                print(info)
            else
                TriggerClientEvent('chat:addMessage', source, {
                    args = {"^3DarkRoses_WeatherSync", info}
                })
            end
        else
            if source == 0 then
                print("Ungültige Zone: " .. targetZone)
            else
                TriggerClientEvent('chat:addMessage', source, {
                    args = {"^1DarkRoses_WeatherSync", "Ungültige Zone: " .. targetZone}
                })
            end
        end
    end
end, true)

-- Befehl zum Anzeigen der aktuellen PolyZone
RegisterCommand("showzone", function(source, args, rawCommand)
    -- Nur für Spieler
    if source == 0 then
        print("Dieser Befehl kann nur im Spiel verwendet werden!")
        return
    end
    
    if not IsPlayerAceAllowed(source, Config.CommandPermissions.showzone) then
        TriggerClientEvent('chat:addMessage', source, {
            args = {"^1DarkRoses_WeatherSync", "Du hast keine Berechtigung für diesen Befehl!"}
        })
        return
    end
    
    -- Debug-Modus temporär ein-/ausschalten
    TriggerClientEvent('darkroses_weathersync:toggleZoneDebug', source)
end, true)

-- Debug-Befehl
RegisterCommand("weatherdebug", function(source, args, rawCommand)
    -- Nur für Administratoren
    if source > 0 and not IsPlayerAceAllowed(source, "command.weatherdebug") then
        TriggerClientEvent('chat:addMessage', source, {
            args = {"^1DarkRoses_WeatherSync", "Du hast keine Berechtigung für diesen Befehl!"}
        })
        return
    end
    
    -- Debug-Modus umschalten
    Config.Debug = not Config.Debug
    
    if source == 0 then
        print("Debug-Modus: " .. (Config.Debug and "AKTIVIERT" or "DEAKTIVIERT"))
    else
        TriggerClientEvent('chat:addMessage', source, {
            args = {"^1DarkRoses_WeatherSync", "Debug-Modus: " .. (Config.Debug and "AKTIVIERT" or "DEAKTIVIERT")}
        })
    end
end, true)

-- API-Key-Befehl
RegisterCommand("setweatherkey", function(source, args, rawCommand)
    -- Nur für Administratoren und nur über Konsole (Sicherheit)
    if source ~= 0 then
        TriggerClientEvent('chat:addMessage', source, {
            args = {"^1DarkRoses_WeatherSync", "Dieser Befehl kann nur über die Server-Konsole verwendet werden!"}
        })
        return
    end
    
    if #args == 0 then
        print("Verwendung: setweatherkey [apikey]")
        return
    end
    
    -- API-Key setzen
    Config.OpenWeather.APIKey = args[1]
    print("OpenWeather API-Key gesetzt")
    
    -- Bei aktivem Echtzeit-Modus sofort aktualisieren
    if Config.WeatherMode == Config.SyncModes.REAL then
        for zone, _ in pairs(Config.WeatherZones) do
            FetchOpenWeatherData(zone)
        end
    end
end, true)