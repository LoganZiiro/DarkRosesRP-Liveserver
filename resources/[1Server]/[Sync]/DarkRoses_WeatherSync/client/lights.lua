-- client/lights.lua - Beleuchtungs-/Blackout-Synchronisation für den Client

-- Aktueller Status der Lichter
local lightsEnabled = true

-- Lichter-Event vom Server
RegisterNetEvent('darkroses_weathersync:setLights')
AddEventHandler('darkroses_weathersync:setLights', function(enabled)
    -- Lokalen Status speichern
    lightsEnabled = enabled
    
    -- Künstliche Lichter umschalten
    -- Bei GTA V ist die Logik umgekehrt: True = Licht aus, False = Licht an
    SetArtificialLightsState(not enabled)
    
    if Config.Debug then
        print('Künstliche Lichter: ' .. (enabled and 'EINGESCHALTET' or 'AUSGESCHALTET'))
    end
end)

-- Lichter vom Server anfordern
function RequestLights()
    TriggerServerEvent('darkroses_weathersync:requestLights')
    
    if Config.Debug then
        print('Lichtstatus vom Server angefordert')
    end
end

-- Bei Spielstart Lichtstatus anfordern
Citizen.CreateThread(function()
    Citizen.Wait(2000) -- Kurz warten, damit alles initialisiert ist
    RequestLights()
    
    if Config.Debug then
        print('DarkRoses_WeatherSync: Lights-Client initialisiert')
    end
end)

-- Export: Aktuellen Lichtstatus abrufen
exports('areLightsEnabled', function()
    return lightsEnabled
end)

-- Export: Lichtstatus umschalten (nur lokal)
exports('toggleLights', function()
    lightsEnabled = not lightsEnabled
    SetArtificialLightsState(not lightsEnabled)
    return lightsEnabled
end)

-- Blackout-Effekte anzeigen (falls aktiviert)
Citizen.CreateThread(function()
    while true do
        -- Wenn Blackout aktiv ist (Lichter deaktiviert), zusätzliche Effekte anwenden
        if not lightsEnabled and Config.Lights.BlackoutEffects then
            -- Beispiel für zusätzliche Blackout-Effekte:
            -- 1. Blaulicht und Sirenen von Notfallfahrzeugen bleiben sichtbar
            -- 2. Straßenverkehr wird verlangsamt
            -- 3. Fahrzeugscheinwerfer werden heller
            
            -- Sirenen sichtbar halten
            SetArtificialLightsTypeWithNoSpectators(4)
            
            -- Fahrzeugscheinwerfer verstärken
            local vehicles = GetGamePool('CVehicle')
            for _, vehicle in ipairs(vehicles) do
                if DoesEntityExist(vehicle) then
                    SetVehicleLightMultiplier(vehicle, 1.5)
                end
            end
        end
        
        Citizen.Wait(1000) -- Alle 1 Sekunde prüfen
    end
end)