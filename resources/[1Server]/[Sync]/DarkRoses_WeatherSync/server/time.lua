-- server/time.lua - Zeit-Synchronisation für den Server

-- Aktuelle Zeit
local hours = Config.Time.DefaultHours
local minutes = Config.Time.DefaultMinutes

-- Nächstes Zeit-Update
local nextTimeFetch = 0

-- Zeit setzen
function SetTime(hour, minute)
    -- Zeit normalisieren
    local totalMinutes = (hour * 60) + minute
    hours = math.floor(totalMinutes / 60) % 24
    minutes = totalMinutes % 60
    
    -- Zeit an alle Clients senden
    TriggerClientEvent("darkroses_weathersync:setTime", -1, hours, minutes)
    
    if Config.Debug then
        print(string.format("Zeit gesetzt auf %02d:%02d", hours, minutes))
    end
    
    return true
end

-- Zeitzone setzen
function SetTimeZone(tz)
    -- Zeitzone in der Konfiguration aktualisieren
    Config.Time.TimeZone = tz
    
    if Config.Debug then
        print("Zeitzone gesetzt auf " .. tz)
    end
    
    return true
end

-- Zeitanforderung vom Client
RegisterServerEvent("darkroses_weathersync:requestTime")
AddEventHandler("darkroses_weathersync:requestTime", function()
    local playerId = source
    
    TriggerClientEvent("darkroses_weathersync:setTime", playerId, hours, minutes)
    
    if Config.Debug then
        print("Spieler " .. playerId .. " hat die Zeit angefordert")
    end
end)

-- Zeit aktualisieren
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(1000) -- Jede Sekunde prüfen
        
        local currentTime = GetGameTimer()
        
        -- Zeit basierend auf Modus aktualisieren
        if Config.TimeMode == Config.SyncModes.DYNAMIC then
            -- Dynamische Zeit
            if currentTime >= nextTimeFetch then
                -- Zeit erhöhen
                local totalMinutes = (hours * 60) + minutes + Config.Time.Increase
                hours = math.floor(totalMinutes / 60) % 24
                minutes = totalMinutes % 60
                
                -- Zeit an alle Clients senden
                TriggerClientEvent("darkroses_weathersync:setTime", -1, hours, minutes)
                
                -- Nächstes Update planen
                nextTimeFetch = currentTime + Config.Time.Scale
                
                if Config.Debug then
                    print(string.format("Zeit aktualisiert: %02d:%02d", hours, minutes))
                end
            end
        elseif Config.TimeMode == Config.SyncModes.REAL then
            -- Echtzeit
            if currentTime >= nextTimeFetch then
                -- Aktuelle Uhrzeit abrufen
                local now = os.date("*t")
                hours = now.hour
                minutes = now.min
                
                -- Zeit an alle Clients senden
                TriggerClientEvent("darkroses_weathersync:setTime", -1, hours, minutes)
                
                -- Nächstes Update in einer Minute
                nextTimeFetch = currentTime + 60000 -- 1 Minute
                
                if Config.Debug then
                    print(string.format("Echtzeit aktualisiert: %02d:%02d", hours, minutes))
                end
            end
        end
        
        -- Bei statischer Zeit nichts tun
        
        Citizen.Wait(1000) -- 1 Sekunde Pause
    end
end)

-- Exports
exports("setTime", SetTime)
exports("getHours", function() return hours end)
exports("getMinutes", function() return minutes end)
exports("setTimeZone", SetTimeZone)
exports("getTimeZone", function() return Config.Time.TimeZone end)
exports("getNextTimeFetch", function() return nextTimeFetch end)