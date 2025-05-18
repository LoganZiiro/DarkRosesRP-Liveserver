-- server/lights.lua - Beleuchtungs-/Blackout-Synchronisation für den Server

-- Zufallsgenerator
math.randomseed(os.time())

-- Nächstes Blackout-Event
local nextBlackoutTime = 0

-- Lichtstatus abrufen
function GetLightsEnabled()
    return Config.Lights.Enabled
end

-- Lichtstatus setzen
function SetLightsEnabled(enabled)
    Config.Lights.Enabled = enabled
    
    -- Status an alle Clients senden
    TriggerClientEvent("darkroses_weathersync:setLights", -1, enabled)
    
    if Config.Debug then
        print("Künstliche Lichter sind jetzt " .. (enabled and "EINGESCHALTET" or "AUSGESCHALTET"))
    end
    
    return true
end

-- Lichtmodus setzen
function SetLightsMode(mode)
    if mode < -1 or mode > 1 then return false end
    Config.LightsMode = mode
    nextBlackoutTime = 0
    return true
end

-- Lichtanforderung vom Client
RegisterServerEvent("darkroses_weathersync:requestLights")
AddEventHandler("darkroses_weathersync:requestLights", function()
    local playerId = source
    
    TriggerClientEvent("darkroses_weathersync:setLights", playerId, Config.Lights.Enabled)
    
    if Config.Debug then
        print("Spieler " .. playerId .. " hat den Lichtstatus angefordert")
    end
end)

-- Lichter aktualisieren
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(1000) -- Jede Sekunde prüfen
        
        local currentTime = GetGameTimer()
        
        if Config.LightsMode == Config.SyncModes.DYNAMIC then
            -- Dynamischer Modus für Lichter
            
            -- Wenn noch kein nächstes Blackout geplant ist, eines planen
            if nextBlackoutTime == 0 then
                nextBlackoutTime = currentTime + math.random(Config.Lights.BlackoutSwitchMin, Config.Lights.BlackoutSwitchMax)
                
                if Config.Debug then
                    print("Nächstes Blackout geplant für: " .. nextBlackoutTime)
                end
            
            -- Wenn die aktuelle Zeit größer oder gleich der nächsten Blackout-Zeit ist
            elseif currentTime >= nextBlackoutTime then
                
                -- Lichtstatus umschalten
                Config.Lights.Enabled = not Config.Lights.Enabled
                SetLightsEnabled(Config.Lights.Enabled)
                
                -- Nächstes Event planen
                if Config.Lights.Enabled then
                    -- Wenn Lichter jetzt an sind, nächstes Blackout planen
                    nextBlackoutTime = currentTime + math.random(Config.Lights.BlackoutSwitchMin, Config.Lights.BlackoutSwitchMax)
                    
                    if Config.Debug then
                        print("Nächstes Blackout in: " .. (nextBlackoutTime - currentTime) .. "ms")
                    end
                else
                    -- Wenn Blackout aktiv ist, Ende des Blackouts planen
                    nextBlackoutTime = currentTime + math.random(Config.Lights.BlackoutDurationMin, Config.Lights.BlackoutDurationMax)
                    
                    if Config.Debug then
                        print("Blackout endet in: " .. (nextBlackoutTime - currentTime) .. "ms")
                    end
                end
            end
        end
        
        -- Bei statischem oder ausgeschaltetem Modus nichts tun
        
        Citizen.Wait(1000) -- 1 Sekunde Pause
    end
end)

-- Exports
exports("getLightsSyncMode", function() return Config.LightsMode end)
exports("setLightsSyncMode", SetLightsMode)
exports("areLightsEnabled", GetLightsEnabled)
exports("setLights", SetLightsEnabled)