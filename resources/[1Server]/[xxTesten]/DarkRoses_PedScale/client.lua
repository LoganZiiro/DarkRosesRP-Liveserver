-- client.lua - DEBUG VERSION mit ausführlichen Logs

ESX = exports["es_extended"]:getSharedObject()
local currentScale = 1.0
local isScaling = false

-- Konfiguration
local Config = {
    updateInterval = 2000,   -- Update alle 2 Sekunden für Debug
    debug = true,
    enableInVehicle = false
}

local function debugPrint(message)
    if Config.debug then
        print("^3[HEIGHT-SCALE CLIENT DEBUG]^7 " .. message)
    end
end

-- ALTERNATIVE Skalierungsmethode - Nur Z-Achse
local function applyHeightScaleZOnly(scale)
    local playerPed = PlayerPedId()
    if not DoesEntityExist(playerPed) then
        debugPrint("^1ERROR: Spieler Ped existiert nicht")
        return false
    end
    
    debugPrint("^2SCALE ANWENDEN: " .. scale .. " (Z-Axis Only Method)")
    
    -- Prüfen ob Spieler in Fahrzeug ist
    if IsPedInAnyVehicle(playerPed, false) and not Config.enableInVehicle then
        debugPrint("^1SKIP: Skalierung in Fahrzeug übersprungen")
        return false
    end
    
    -- Skalierung validieren
    if not scale or scale <= 0 then
        scale = 1.0
        debugPrint("^1WARNING: Ungültige Skalierung, verwende Standard: " .. scale)
    end
    
    -- Debug Info
    debugPrint("Input Scale: " .. scale)
    debugPrint("Expected Result: " .. (scale > 1.0 and "GRÖSSER" or (scale < 1.0 and "KLEINER" or "GLEICH")))
    
    -- Aktuelle Position speichern
    local coords = GetEntityCoords(playerPed)
    local heading = GetEntityHeading(playerPed)
    
    debugPrint("Position: " .. coords.x .. ", " .. coords.y .. ", " .. coords.z)
    debugPrint("Heading: " .. heading)
    
    -- METHODE 1: Nur Z-Achsen Skalierung (Height only)
    local success, matrix = pcall(function()
        return {GetEntityMatrix(playerPed)}
    end)
    
    if success and matrix and #matrix >= 12 then
        debugPrint("^2Matrix erfolgreich erhalten, Anzahl Werte: " .. #matrix)
        
        -- Originale Matrix-Werte loggen
        debugPrint("Original Matrix[9] (Z-Scale): " .. tostring(matrix[9]))
        
        -- Nur die Z-Achse (Höhe) skalieren
        local newMatrix = {}
        for i = 1, 12 do
            if i == 9 then -- Z-component der Up-Vector (Höhe)
                newMatrix[i] = matrix[i] * scale
                debugPrint("Matrix[9] geändert von " .. matrix[i] .. " zu " .. newMatrix[i])
            else
                newMatrix[i] = matrix[i]
            end
        end
        
        -- Matrix anwenden
        SetEntityMatrix(playerPed, table.unpack(newMatrix))
        debugPrint("^2Matrix mit Z-Only Skalierung angewendet")
        
        -- Verify - neue Matrix prüfen
        Wait(100)
        local verifyMatrix = {GetEntityMatrix(playerPed)}
        if verifyMatrix[9] then
            debugPrint("^2VERIFY: Neue Matrix[9]: " .. verifyMatrix[9])
            debugPrint("^2VERIFY: Erwarteter Wert: " .. (matrix[9] * scale))
            debugPrint("^2VERIFY: Unterschied: " .. math.abs(verifyMatrix[9] - (matrix[9] * scale)))
        end
        
    else
        debugPrint("^1ERROR: Matrix-Abruf fehlgeschlagen")
        return false
    end
    
    currentScale = scale
    isScaling = true
    
    debugPrint("^2SUCCESS: Größe angewendet: " .. scale)
    return true
end

-- ALTERNATIVE Methode 2: Vollständige Matrix-Skalierung
local function applyHeightScaleFull(scale)
    local playerPed = PlayerPedId()
    if not DoesEntityExist(playerPed) then
        return false
    end
    
    debugPrint("^5FULL SCALE ANWENDEN: " .. scale .. " (Full Matrix Method)")
    
    local success, matrix = pcall(function()
        return {GetEntityMatrix(playerPed)}
    end)
    
    if success and matrix and #matrix >= 12 then
        -- Vollständige Skalierung aller Achsen
        local newMatrix = {
            matrix[1] * scale,    -- Right vector X
            matrix[2] * scale,    -- Right vector Y
            matrix[3] * scale,    -- Right vector Z
            matrix[4],            -- Forward vector X (unverändert)
            matrix[5],            -- Forward vector Y (unverändert)
            matrix[6],            -- Forward vector Z (unverändert)
            matrix[7],            -- Up vector X (unverändert)
            matrix[8],            -- Up vector Y (unverändert)
            matrix[9] * scale,    -- Up vector Z (Höhe)
            matrix[10],           -- Position X (unverändert)
            matrix[11],           -- Position Y (unverändert)
            matrix[12]            -- Position Z (unverändert)
        }
        
        SetEntityMatrix(playerPed, table.unpack(newMatrix))
        debugPrint("^5Full Matrix Skalierung angewendet")
        return true
    end
    
    return false
end

-- Hauptfunktion mit verschiedenen Methoden
local function applyHeightScale(scale)
    debugPrint("^6=== SKALIERUNG GESTARTET ===")
    debugPrint("Angeforderte Scale: " .. scale)
    
    -- METHODE 1: Z-Only versuchen
    local success1 = applyHeightScaleZOnly(scale)
    
    if not success1 then
        debugPrint("^1Z-Only Methode fehlgeschlagen, versuche Full-Matrix")
        -- METHODE 2: Full-Matrix als Fallback
        local success2 = applyHeightScaleFull(scale)
        
        if not success2 then
            debugPrint("^1Alle Skalierungsmethoden fehlgeschlagen!")
            return false
        end
    end
    
    debugPrint("^6=== SKALIERUNG ABGESCHLOSSEN ===")
    return true
end

-- Skalierung zurücksetzen
local function resetHeightScale()
    debugPrint("^4RESET: Skalierung wird zurückgesetzt")
    applyHeightScale(1.0)
    currentScale = 1.0
    isScaling = false
end

-- Events vom Server
RegisterNetEvent('height-scale:applyScale', function(scale)
    debugPrint("^2=== SERVER EVENT ERHALTEN ===")
    debugPrint("Empfangene Scale: " .. tostring(scale))
    
    if not scale or scale <= 0 then
        scale = 1.0
        debugPrint("^1Invalid scale, using default: " .. scale)
    end
    
    -- Debug: Was erwarten wir?
    if scale > 1.0 then
        debugPrint("^2ERWARTUNG: Charakter wird GRÖSSER (Scale " .. scale .. ")")
    elseif scale < 1.0 then
        debugPrint("^3ERWARTUNG: Charakter wird KLEINER (Scale " .. scale .. ")")
    else
        debugPrint("^4ERWARTUNG: Charakter bleibt GLEICH (Scale " .. scale .. ")")
    end
    
    Wait(500) -- Etwas länger warten
    local success = applyHeightScale(scale)
    
    if not success then
        debugPrint("^1RETRY: Erster Versuch fehlgeschlagen, erneuter Versuch in 2 Sekunden")
        Wait(2000)
        applyHeightScale(scale)
    end
end)

RegisterNetEvent('height-scale:resetScale', function()
    debugPrint("^4RESET EVENT erhalten")
    resetHeightScale()
end)

-- Vereinfachter Monitoring Thread
CreateThread(function()
    while true do
        Wait(Config.updateInterval)
        
        if isScaling and currentScale ~= 1.0 then
            local playerPed = PlayerPedId()
            
            if DoesEntityExist(playerPed) and NetworkIsPlayerActive(PlayerId()) then
                -- Debug: Matrix prüfen
                local matrix = {GetEntityMatrix(playerPed)}
                if matrix[9] then
                    local actualScale = math.abs(matrix[9])
                    debugPrint("^6MONITOR: Current Matrix[9]: " .. actualScale .. ", Expected: ~" .. currentScale)
                    
                    -- Wenn zu große Abweichung, erneut anwenden
                    local difference = math.abs(actualScale - currentScale)
                    if difference > 0.1 then
                        debugPrint("^1MONITOR: Große Abweichung erkannt (" .. difference .. "), erneut anwenden")
                        applyHeightScale(currentScale)
                    end
                end
            end
        end
    end
end)

-- Standard Events
RegisterNetEvent('esx:playerLoaded', function(xPlayer, isNew)
    debugPrint("^2ESX Player geladen, fordere Height-Update an")
    Wait(5000)
    TriggerServerEvent('height-scale:requestUpdate')
end)

AddEventHandler('esx:onPlayerSpawn', function()
    debugPrint("^2Player Spawn Event")
    Wait(3000)
    TriggerServerEvent('height-scale:requestUpdate')
end)

AddEventHandler('playerSpawned', function()
    debugPrint("^2Player Spawned Event (Backup)")
    Wait(3000)
    TriggerServerEvent('height-scale:requestUpdate')
end)

-- Resource Start
AddEventHandler('onResourceStart', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        debugPrint("^2Resource gestartet")
        Wait(10000) -- Länger warten
        if ESX and ESX.IsPlayerLoaded() then
            TriggerServerEvent('height-scale:requestUpdate')
        end
    end
end)

-- Debug Commands
RegisterCommand('testscale', function(source, args)
    local testScale = tonumber(args[1]) or 1.0
    debugPrint("^6MANUAL TEST: Teste Scale " .. testScale)
    applyHeightScale(testScale)
end)

RegisterCommand('checkmatrix', function()
    local playerPed = PlayerPedId()
    local matrix = {GetEntityMatrix(playerPed)}
    debugPrint("^6=== MATRIX DEBUG ===")
    for i = 1, 12 do
        debugPrint("Matrix[" .. i .. "] = " .. tostring(matrix[i]))
    end
    debugPrint("Current Scale: " .. currentScale)
    debugPrint("Is Scaling: " .. tostring(isScaling))
    debugPrint("^6==================")
end)

-- Exports
exports('getCurrentScale', function() return currentScale end)
exports('isScaling', function() return isScaling end)
exports('applyScale', function(scale) return applyHeightScale(scale) end)
exports('resetScale', function() resetHeightScale() end)

print("^2[HEIGHT-SCALE CLIENT]^7 DEBUG Version geladen mit ausführlichen Logs")