-- client/time.lua - Zeit-Synchronisation für den Client

-- Aktuelle Zeit
local hours = 0
local minutes = 0

-- Zeit vom Server empfangen
RegisterNetEvent('darkroses_weathersync:setTime')
AddEventHandler('darkroses_weathersync:setTime', function(hour, minute)
    -- Werte speichern
    hours = hour
    minutes = minute
    
    if Config.Debug then
        print(string.format('Zeit aktualisiert: %02d:%02d', hours, minutes))
    end
end)

-- Zeit bei jedem Frame anwenden
Citizen.CreateThread(function()
    while true do
        -- Zeit auf dem Client überschreiben
        NetworkOverrideClockTime(hours, minutes, 0)
        Citizen.Wait(0) -- Bei jedem Frame ausführen
    end
end)

-- Zeit vom Server anfordern
function RequestTime()
    TriggerServerEvent('darkroses_weathersync:requestTime')
    
    if Config.Debug then
        print('Zeit vom Server angefordert')
    end
end

-- Bei Spielstart Zeit anfordern
Citizen.CreateThread(function()
    Citizen.Wait(2000) -- Kurz warten, damit alles initialisiert ist
    RequestTime()
    
    if Config.Debug then
        print('DarkRoses_WeatherSync: Time-Client initialisiert')
    end
end)

-- Export: Aktuelle Stunden abrufen
exports('getHours', function()
    return hours
end)

-- Export: Aktuelle Minuten abrufen
exports('getMinutes', function()
    return minutes
end)

-- Export: Formatierte Zeitanzeige
exports('getFormattedTime', function()
    return string.format('%02d:%02d', hours, minutes)
end)