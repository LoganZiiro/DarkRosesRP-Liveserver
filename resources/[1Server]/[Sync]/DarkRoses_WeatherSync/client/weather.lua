-- client/weather.lua - Wetterlogik für den Client

-- Aktuelles Wetter
local currentWeather = 'CLEAR'
local transitionWeather = 'CLEAR'
local isSnowing = false

-- Wetter-Event vom Server
RegisterNetEvent('darkroses_weathersync:setWeather')
AddEventHandler('darkroses_weathersync:setWeather', function(from, to, duration)
    if Config.Debug then
        print(string.format('Wetterwechsel: %s -> %s (Dauer: %dms)', from, to, duration))
    end
    
    -- Aktuelle Wetter-Werte aktualisieren
    currentWeather = from
    transitionWeather = to
    
    -- Existierende Wetter-Überschreibungen löschen
    ClearOverrideWeather()
    ClearWeatherTypePersist()
    
    -- Das Ursprungswetter erzwingen
    SetWeatherTypeOvertimePersist(from, 0)
    
    -- Wenn sich das Wetter ändert und eine Übergangszeit angegeben ist
    if from ~= to and duration > 0 then
        -- Existierende Wetter-Überschreibungen löschen
        ClearOverrideWeather()
        ClearWeatherTypePersist()
        
        -- Übergangszeit von MS zu Sekunden konvertieren
        local seconds = duration / 1000
        
        -- Zielwetter setzen mit Übergang
        SetWeatherTypeOvertimePersist(to, seconds)
        
        -- Warten
        Citizen.Wait(duration)
    end
    
    -- Fußspuren im Schnee je nach Wetter aktivieren/deaktivieren
    SetForceVehicleTrails(to == 'XMAS' or to == 'SNOWLIGHT' or to == 'BLIZZARD')
    SetForcePedFootstepsTracks(to == 'XMAS' or to == 'SNOWLIGHT' or to == 'BLIZZARD')
    
    -- Wasserhöhe anpassen (für Eis)
    N_0xc54a08c85ae4d410(to == 'XMAS' or to == 'SNOWLIGHT' or to == 'BLIZZARD' and 3 or 0)
    
    -- Spezielle Einstellungen für Schnee
    if to == 'XMAS' or to == 'SNOWLIGHT' or to == 'BLIZZARD' then
        isSnowing = true
        
        -- Eis- und Schnee-Fußstapfen-Sounds laden
        RequestScriptAudioBank('ICE_FOOTSTEPS', false)
        RequestScriptAudioBank('SNOW_FOOTSTEPS', false)
        
        -- Schnee-Partikeleffekte laden
        RequestNamedPtfxAsset('core_snow')
        while not HasNamedPtfxAssetLoaded('core_snow') do
            Citizen.Wait(0)
        end
        UseParticleFxAssetNextCall('core_snow')
    else
        isSnowing = false
        
        -- Eis- und Schnee-Fußstapfen-Sounds freigeben
        ReleaseNamedScriptAudioBank('ICE_FOOTSTEPS')
        ReleaseNamedScriptAudioBank('SNOW_FOOTSTEPS')
        
        -- Schnee-Partikeleffekte freigeben
        if HasNamedPtfxAssetLoaded('core_snow') then
            RemoveNamedPtfxAsset('core_snow')
        end
    end
    
    -- Cloud settings und Regen-Intensität aktualisieren
    UpdateCloudSettings()
    UpdateRainFxIntensity()
end)

-- Wetter beim Server anfragen
function RequestWeather()
    TriggerServerEvent('darkroses_weathersync:requestZoneWeather', GetCurrentWeatherZone())
    
    if Config.Debug then
        print('Wetter für Zone angefordert: ' .. GetCurrentWeatherZone())
    end
end

-- Bei Spielstart Wetter anfordern
Citizen.CreateThread(function()
    Citizen.Wait(2000) -- Kurz warten, damit alles initialisiert ist
    RequestWeather()
    
    if Config.Debug then
        print('DarkRoses_WeatherSync: Weather-Client initialisiert')
    end
end)

-- Export: Aktuelles Wetter abrufen
exports('getCurrentWeather', function()
    return currentWeather
end)

-- Export: Übergangs-Wetter abrufen
exports('getTransitionWeather', function()
    return transitionWeather
end)

-- Export: Prüfen, ob es schneit
exports('isSnowing', function()
    return isSnowing
end)

-- Verbesserte Funktion für Regen-Intensität
function UpdateRainFxIntensity()
    -- Grundlegende Regen-Intensität
    if currentWeather == 'RAIN' then
        SetRainFxIntensity(0.5) -- Normaler Regen
    elseif currentWeather == 'THUNDER' then
        SetRainFxIntensity(0.75) -- Starker Regen bei Gewitter
    elseif currentWeather == 'CLEARING' then
        SetRainFxIntensity(0.25) -- Leichter Regen beim Aufklaren
    elseif currentWeather == 'SNOWLIGHT' then
        -- Leichter Schnee erfordert sehr leichten Regen-Effekt für Schneepartikel
        SetRainFxIntensity(0.2)
    elseif currentWeather == 'BLIZZARD' then
        -- Schneesturm nutzt Regen-Effekt für Schneedichte
        SetRainFxIntensity(0.8)
    elseif currentWeather == 'XMAS' then
        -- Normaler Schnee
        SetRainFxIntensity(0.4)
    else
        SetRainFxIntensity(0.0) -- Kein Regen
    end
end

-- Neue Funktion für Cloud Settings
function UpdateCloudSettings()
    local cloudHatOpacity = 0.01
    local cloudHatType = "None"
    
    if currentWeather == 'CLEAR' then
        cloudHatType = "Clear 01"
        cloudHatOpacity = 0.01
    elseif currentWeather == 'EXTRASUNNY' then
        cloudHatType = "Clear 01"
        cloudHatOpacity = 0.0
    elseif currentWeather == 'CLOUDS' then
        cloudHatType = "Cloudy 01"
        cloudHatOpacity = 0.3
    elseif currentWeather == 'OVERCAST' then
        cloudHatType = "Cloudy 01"
        cloudHatOpacity = 0.6
    elseif currentWeather == 'RAIN' then
        cloudHatType = "Rainy 01"
        cloudHatOpacity = 0.7
    elseif currentWeather == 'CLEARING' then
        cloudHatType = "Clearing 01"
        cloudHatOpacity = 0.4
    elseif currentWeather == 'THUNDER' then
        cloudHatType = "Stormy 01"
        cloudHatOpacity = 0.8
    elseif currentWeather == 'SMOG' then
        cloudHatType = "Smoggy 01"
        cloudHatOpacity = 0.5
    elseif currentWeather == 'FOGGY' then
        cloudHatType = "Foggy 01"
        cloudHatOpacity = 0.5
    elseif currentWeather == 'XMAS' then
        cloudHatType = "Snowy 01"
        cloudHatOpacity = 0.5
    elseif currentWeather == 'SNOWLIGHT' then
        cloudHatType = "Snowy 01"
        cloudHatOpacity = 0.3
    elseif currentWeather == 'BLIZZARD' then
        cloudHatType = "Snowy 01"
        cloudHatOpacity = 0.8
    end
    
    -- Cloud settings anwenden
    if cloudHatType ~= "None" then
        LoadCloudHat(cloudHatType, 4)
        SetCloudHatOpacity(cloudHatOpacity)
    end
end

-- Spezielle Wettereffekte anwenden
Citizen.CreateThread(function()
    while true do
        -- Spezielle Effekte für bestimmte Wetterarten
        if currentWeather == 'THUNDER' then
            -- Blitze bei Gewitter häufiger machen
            if math.random(0, 100) < 10 then
                ForceLightningFlash()
            end
        elseif currentWeather == 'XMAS' or currentWeather == 'SNOWLIGHT' or currentWeather == 'BLIZZARD' then
            -- Schnee-Effekte
            
            -- Schnee-Overlays für Kamera (Schneeflockentextur)
            SetWeatherTypeOverTime('SNOWLIGHT', 0.0)
            
            -- Schneesturm-Effekte
            if currentWeather == 'BLIZZARD' then
                -- Stärkere Wind-Effekte
                SetWindSpeed(7.0) -- Höhere Windgeschwindigkeit für Schneesturm
                SetWindDirection(math.random() * 360.0) -- Zufällige Windrichtung
            elseif currentWeather == 'XMAS' then
                -- Normaler Schnee-Wind
                SetWindSpeed(2.0)
                SetWindDirection(math.random() * 360.0)
            elseif currentWeather == 'SNOWLIGHT' then
                -- Leichter Schnee hat sanften Wind
                SetWindSpeed(0.5)
                SetWindDirection(math.random() * 360.0)
            end
        elseif currentWeather == 'RAIN' then
            -- Normale Regen-Effekte
            SetWindSpeed(1.0)
            SetWindDirection(math.random() * 360.0)
        elseif currentWeather == 'CLEARING' then
            -- Leichter Wind bei aufklarendem Wetter
            SetWindSpeed(0.5)
            SetWindDirection(math.random() * 360.0)
        else
            -- Wind für andere Wettertypen zurücksetzen
            SetWindSpeed(0.0)
        end
        
        Citizen.Wait(1000) -- Jede Sekunde prüfen
    end
end)

-- Regelmäßige Aktualisierung der Wettereffekte
Citizen.CreateThread(function()
    while true do
        UpdateRainFxIntensity()
        UpdateCloudSettings()
        Citizen.Wait(5000) -- Alle 5 Sekunden aktualisieren
    end
end)

-- Zusätzliche Wettereffekte für dynamischere Übergänge
Citizen.CreateThread(function()
    while true do
        -- Wolkendichte anpassen basierend auf Wettertyp und Zeit
        local gameHour = GetClockHours()
        local modifier = 0.0
        
        -- Tagsüber hellere Wolken, nachts dunklere
        if gameHour >= 6 and gameHour <= 18 then
            modifier = 0.2 -- Heller tagsüber
        else
            modifier = -0.2 -- Dunkler nachts
        end
        
        -- Aktuelle Cloud-Einstellungen abrufen
        local cloudHat = GetCloudHatOpacity()
        
        -- Zeit des Tages in die Wolkendichte einbeziehen
        if cloudHat > 0.1 then -- Nur wenn Wolken vorhanden sind
            -- Opacity zwischen 0.1 und 1.0 halten
            local newOpacity = math.max(0.1, math.min(1.0, cloudHat + modifier))
            SetCloudHatOpacity(newOpacity)
        end
        
        Citizen.Wait(30000) -- Alle 30 Sekunden aktualisieren
    end
end)

-- Zufällige Wettergeräusche für mehr Immersion
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(10000) -- Alle 10 Sekunden prüfen
        
        -- Besondere Wettereffekt-Sounds basierend auf dem aktuellen Wetter
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)
        local isPlayerOutside = GetInteriorFromEntity(playerPed) == 0
        
        -- Nur für Spieler im Freien
        if isPlayerOutside then
            if currentWeather == 'THUNDER' then
                -- Zufällige Donnergeräusche
                if math.random() < 0.2 then -- 20% Chance alle 10 Sekunden
                    PlaySoundFrontend(-1, "Thunder_Clap", "RAIN_THUNDERSTORM_SOUNDSET", true)
                end
            elseif currentWeather == 'BLIZZARD' then
                -- Mögliche Blizzard-Geräusche, falls verfügbar
                -- Hinweis: GTA hat möglicherweise keine speziellen Blizzard-Sounds
                if math.random() < 0.3 then
                    SetWindSpeed(math.random(5.0, 10.0)) -- Zufällige stärkere Windböen
                end
            end
        end
    end
end)

-- Wettereffekte anpassen wenn in Gebäuden
Citizen.CreateThread(function()
    while true do
        local playerPed = PlayerPedId()
        
        -- Die korrekte Methode zur Überprüfung, ob der Spieler drinnen ist
        local isPlayerOutside = GetInteriorFromEntity(playerPed) == 0
        
        -- Wettereffekte in Innenräumen reduzieren
        if not isPlayerOutside then
            -- Regen/Schnee-Intensität in Innenräumen auf 0 setzen
            SetRainFxIntensity(0.0)
            
            -- Wind in Innenräumen ausschalten
            SetWindSpeed(0.0)
        end
        
        Citizen.Wait(1000) -- Jede Sekunde prüfen
    end
end)