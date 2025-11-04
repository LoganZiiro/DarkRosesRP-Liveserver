ESX = nil
local playerLoaded = false
local currentVehicle = nil
local currentSeat = nil
local isInVehicle = false
local updateThread = nil
local crashRecoveryChecked = false -- Flag um sicherzustellen dass Recovery nur 1x getriggert wird
local vehicleMonitorThread = nil -- Thread zur Fahrzeugüberwachung
local ownershipCallbacks = {} -- Callbacks für Fahrzeugbesitz-Überprüfungen

-- Funktion zum Debuggen
local function DebugPrint(message)
    if Config.Debug then
        print('[DarkRoses_Kopfschmerzen] ' .. message)
    end
end

-- Funktion zum Abrufen des Fahrzeugkennzeichens
local function GetVehiclePlate(vehicle)
    return GetVehicleNumberPlateText(vehicle):gsub("^%s*(.-)%s*$", "%1") -- Trim whitespace
end

-- Funktion zum Abrufen von Fahrzeugdaten
local function GetVehicleData(vehicle)
    local coords = GetEntityCoords(vehicle)
    local heading = GetEntityHeading(vehicle)
    local plate = GetVehiclePlate(vehicle)
    local model = GetDisplayNameFromVehicleModel(GetEntityModel(vehicle))
    
    return {
        plate = plate,
        model = model,
        coords = {x = coords.x, y = coords.y, z = coords.z},
        heading = heading
    }
end

-- Funktion zum Überprüfen ob Fahrzeug einem Spieler gehört
local function CheckVehicleOwnership(plate, callback)
    if not plate or plate == '' then
        DebugPrint('⚠ CheckVehicleOwnership: Ungültiges Kennzeichen')
        callback(false)
        return
    end
    
    -- Bereinige das Kennzeichen
    local cleanPlate = plate:gsub("^%s*(.-)%s*$", "%1")
    
    DebugPrint('→ Prüfe Fahrzeugbesitz für: [' .. cleanPlate .. ']')
    
    ownershipCallbacks[cleanPlate] = callback
    TriggerServerEvent('darkroses_kopfschmerzen:checkVehicleOwnership', cleanPlate)
end

-- Event: Ergebnis der Fahrzeugbesitz-Überprüfung
RegisterNetEvent('darkroses_kopfschmerzen:vehicleOwnershipResult', function(plate, isOwned)
    local cleanPlate = plate:gsub("^%s*(.-)%s*$", "%1")
    
    DebugPrint('← Fahrzeugbesitz-Ergebnis für [' .. cleanPlate .. ']: ' .. tostring(isOwned))
    
    if ownershipCallbacks[cleanPlate] then
        ownershipCallbacks[cleanPlate](isOwned)
        ownershipCallbacks[cleanPlate] = nil
    else
        DebugPrint('⚠ Kein Callback gefunden für Kennzeichen: [' .. cleanPlate .. ']')
    end
end)

-- Funktion zum Starten der Fahrzeugüberwachung
local function StartVehicleMonitoring()
    if vehicleMonitorThread then
        DebugPrint('⚠ Fahrzeugüberwachung läuft bereits')
        return
    end
    
    DebugPrint('✓ Starte Fahrzeugüberwachung')
    
    vehicleMonitorThread = CreateThread(function()
        while playerLoaded do
            Wait(1000)
            
            local ped = PlayerPedId()
            local vehicle = GetVehiclePedIsIn(ped, false)
            
            if vehicle ~= 0 then
                local seat = -1
                
                -- Finde den Sitz des Spielers
                for i = -1, GetVehicleMaxNumberOfPassengers(vehicle) - 1 do
                    if GetPedInVehicleSeat(vehicle, i) == ped then
                        seat = i
                        break
                    end
                end
                
                if not isInVehicle then
                    -- Spieler ist gerade eingestiegen
                    isInVehicle = true
                    currentVehicle = vehicle
                    currentSeat = seat
                    
                    local vehicleData = GetVehicleData(vehicle)
                    vehicleData.seatIndex = seat
                    
                    DebugPrint('Eingestiegen in Fahrzeug: ' .. vehicleData.plate .. ' auf Sitz: ' .. seat)
                    TriggerServerEvent('darkroses_kopfschmerzen:playerEnteredVehicle', vehicleData)
                    
                    -- Starte Update-Thread
                    if updateThread then
                        updateThread = nil
                    end
                    
                    updateThread = CreateThread(function()
                        while isInVehicle and currentVehicle and DoesEntityExist(currentVehicle) do
                            Wait(Config.SaveInterval)
                            
                            if isInVehicle and currentVehicle and DoesEntityExist(currentVehicle) then
                                local vehData = GetVehicleData(currentVehicle)
                                local vehicleToUpdate = currentVehicle -- Speichere Referenz für Callback
                                
                                TriggerServerEvent('darkroses_kopfschmerzen:updateVehiclePosition', vehData)
                                DebugPrint('>>> NEUE VERSION <<< Position aktualisiert für: ' .. vehData.plate)
                                
                                -- AdvancedParking Integration: Prüfe erst ob Fahrzeug einem Spieler gehört
                                if Config.UseAdvancedParking and GetResourceState('AdvancedParking') == 'started' then
                                    CheckVehicleOwnership(vehData.plate, function(isOwned)
                                        -- Prüfe ob das Fahrzeug noch existiert und wir noch darin sitzen
                                        if not DoesEntityExist(vehicleToUpdate) then
                                            DebugPrint('⚠ AdvancedParking Update übersprungen: Fahrzeug existiert nicht mehr')
                                            return
                                        end
                                        
                                        if isOwned then
                                            local success, errorMsg = pcall(function()
                                                exports["AdvancedParking"]:UpdateVehicle(vehicleToUpdate)
                                            end)
                                            
                                            if success then
                                                DebugPrint('✓ AdvancedParking Update durchgeführt für: ' .. vehData.plate)
                                            else
                                                DebugPrint('⚠ AdvancedParking Update fehlgeschlagen: ' .. tostring(errorMsg))
                                            end
                                        else
                                            DebugPrint('⚠ AdvancedParking Update übersprungen: Fahrzeug ' .. vehData.plate .. ' gehört keinem Spieler')
                                        end
                                    end)
                                end
                            end
                        end
                    end)
                end
            else
                if isInVehicle then
                    -- Spieler ist ausgestiegen
                    local lastVehicle = currentVehicle
                    local lastPlate = nil
                    
                    if lastVehicle and DoesEntityExist(lastVehicle) then
                        lastPlate = GetVehiclePlate(lastVehicle)
                    end
                    
                    isInVehicle = false
                    currentVehicle = nil
                    currentSeat = nil
                    
                    DebugPrint('Fahrzeug verlassen: ' .. (lastPlate or 'Unbekannt'))
                    TriggerServerEvent('darkroses_kopfschmerzen:playerLeftVehicle', lastPlate)
                    
                    if updateThread then
                        updateThread = nil
                    end
                end
            end
        end
        
        DebugPrint('✓ Fahrzeugüberwachung beendet')
        vehicleMonitorThread = nil
    end)
end

-- Funktion zum Aktivieren des Recovery-Schutzes
local function EnableRecoveryProtection(ped)
    if not Config.RecoveryProtection then
        DebugPrint('⚠ Recovery Schutz ist deaktiviert (Config.RecoveryProtection = false)')
        return
    end
    
    DebugPrint('→ Aktiviere Crash Recovery Schutz')
    
    -- Mache Spieler unsichtbar
    SetEntityVisible(ped, false, false)
    
    -- Aktiviere Godmode (kein Schaden)
    SetEntityInvincible(ped, true)
    
    -- Deaktiviere Kollisionen
    SetEntityCollision(ped, false, false)
    
    -- Verhindere dass Spieler aus Fahrzeugen geworfen wird
    SetPedCanBeKnockedOffVehicle(ped, 1)
    
    DebugPrint('✓ Schutz aktiviert: Unsichtbar + Godmode + Keine Kollision')
end

-- Funktion zum Deaktivieren des Recovery-Schutzes
local function DisableRecoveryProtection(ped)
    if not Config.RecoveryProtection then
        return
    end
    
    DebugPrint('→ Deaktiviere Crash Recovery Schutz')
    
    -- Mache Spieler wieder sichtbar
    SetEntityVisible(ped, true, false)
    
    -- Deaktiviere Godmode
    SetEntityInvincible(ped, false)
    
    -- Aktiviere Kollisionen wieder
    SetEntityCollision(ped, true, true)
    
    -- Normale Einstellungen wiederherstellen
    SetPedCanBeKnockedOffVehicle(ped, 0)
    
    DebugPrint('✓ Schutz deaktiviert: Spieler wieder normal')
end

-- Event: Suche und betrete Fahrzeug nach Crash
-- Ablauf:
-- 1. Warte bis Spieler geladen ist (Config.RejoinDelay)
-- 2. Aktiviere Schutz (Unsichtbar + Godmode)
-- 3. Speichere Spawn-Position
-- 4. Versuche aktuelle Position über AdvancedParking zu holen (falls verfügbar)
-- 5. Teleportiere zur Fahrzeugposition (AdvancedParking oder DB)
-- 6. Warte bis Entities geladen sind (Config.LoadWaitTime)
-- 7. Suche Fahrzeug im Radius (Config.SearchRadius)
-- 8. Falls nicht gefunden: Zurück zum Spawn + Schutz deaktivieren
-- 9. Falls gefunden: Sitzplatz prüfen und einsteigen + Schutz deaktivieren
RegisterNetEvent('darkroses_kopfschmerzen:searchAndEnterVehicle', function(data)
    DebugPrint('========================================')
    DebugPrint('CRASH RECOVERY EVENT EMPFANGEN')
    DebugPrint('Fahrzeug: ' .. data.plate .. ' (' .. data.model .. ')')
    DebugPrint('DB-Position: X=' .. data.coords.x .. ' Y=' .. data.coords.y .. ' Z=' .. data.coords.z)
    DebugPrint('Zielsitz: ' .. data.seatIndex)
    DebugPrint('========================================')
    
    ESX.ShowNotification('~y~Crash Recovery wird gestartet...')
    
    -- Warte kurz, damit der Spieler vollständig geladen ist
    DebugPrint('Warte ' .. (Config.RejoinDelay / 1000) .. ' Sekunden...')
    Wait(Config.RejoinDelay)
    
    local ped = PlayerPedId()
    
    -- Aktiviere Schutz während Crash Recovery
    EnableRecoveryProtection(ped)
    
    local searchCoords = vector3(data.coords.x, data.coords.y, data.coords.z)
    
    -- Versuche aktuelle Position über AdvancedParking zu holen (falls verfügbar und aktiviert)
    if Config.UseAdvancedParking and GetResourceState('AdvancedParking') == 'started' then
        DebugPrint('→ Versuche Fahrzeugposition über AdvancedParking zu holen...')
        
        local success, advancedParkingPos = pcall(function()
            return exports["AdvancedParking"]:GetVehiclePosition(data.plate)
        end)
        
        if success and advancedParkingPos then
            searchCoords = advancedParkingPos
            DebugPrint('✓ AdvancedParking Position gefunden: X=' .. searchCoords.x .. ' Y=' .. searchCoords.y .. ' Z=' .. searchCoords.z)
            ESX.ShowNotification('~g~Fahrzeug über AdvancedParking gefunden!')
        else
            DebugPrint('⚠ AdvancedParking Position nicht verfügbar, nutze DB-Position')
        end
    end
    
    -- Speichere ursprüngliche Spawn-Position (falls wir zurück müssen)
    local originalCoords = GetEntityCoords(ped)
    local originalHeading = GetEntityHeading(ped)
    
    DebugPrint('Spawn-Position gespeichert: X=' .. originalCoords.x .. ' Y=' .. originalCoords.y .. ' Z=' .. originalCoords.z)
    DebugPrint('→ Teleportiere zur Fahrzeugposition...')
    
    ESX.ShowNotification('~b~Teleportiere zur Fahrzeugposition...')
    
    -- Teleportiere Spieler zur letzten Fahrzeugposition
    SetEntityCoords(ped, searchCoords.x, searchCoords.y, searchCoords.z, false, false, false, false)
    DebugPrint('✓ Teleport durchgeführt')
    
    -- Warte damit die Entities in der Umgebung laden
    DebugPrint('Warte ' .. (Config.LoadWaitTime / 1000) .. ' Sekunden auf Entity-Loading...')
    Wait(Config.LoadWaitTime)
    
    DebugPrint('→ Suche nach Fahrzeug im Radius von ' .. Config.SearchRadius .. 'm')
    local foundVehicle = nil
    
    -- Suche nach allen Fahrzeugen im Radius
    local vehicles = GetGamePool('CVehicle')
    DebugPrint('Gefundene Fahrzeuge im Pool: ' .. #vehicles)
    
    for _, vehicle in ipairs(vehicles) do
        local vehCoords = GetEntityCoords(vehicle)
        local distance = #(searchCoords - vehCoords)
        
        if distance < Config.SearchRadius then
            local plate = GetVehiclePlate(vehicle)
            
            if plate == data.plate then
                foundVehicle = vehicle
                DebugPrint('Fahrzeug gefunden! Entfernung: ' .. distance .. 'm')
                break
            end
        end
    end
    
    if not foundVehicle then
        DebugPrint('✗ Fahrzeug ' .. data.plate .. ' nicht gefunden im Radius von ' .. Config.SearchRadius .. 'm')
        DebugPrint('→ Teleportiere Spieler zurück zum Spawn...')
        
        -- Teleportiere Spieler zurück zum ursprünglichen Spawn
        SetEntityCoords(ped, originalCoords.x, originalCoords.y, originalCoords.z, false, false, false, false)
        SetEntityHeading(ped, originalHeading)
        
        -- Deaktiviere Schutz
        Wait(500) -- Kurz warten damit Teleport abgeschlossen ist
        DisableRecoveryProtection(ped)
        
        DebugPrint('✓ Rückteleport abgeschlossen')
        DebugPrint('========================================')
        
        ESX.ShowNotification('~r~Crash Recovery: Fahrzeug konnte nicht gefunden werden!')
        TriggerServerEvent('darkroses_kopfschmerzen:recoveryFailed', 'Fahrzeug nicht gefunden')
        return
    end
    
    -- Prüfe, ob der ursprüngliche Sitz frei ist
    local targetSeat = data.seatIndex
    local seatTaken = GetPedInVehicleSeat(foundVehicle, targetSeat) ~= 0
    
    if seatTaken then
        DebugPrint('Ursprünglicher Sitz ' .. targetSeat .. ' ist besetzt, suche freien Platz...')
        
        -- Suche freien Sitz
        local maxSeats = GetVehicleMaxNumberOfPassengers(foundVehicle)
        local foundFreeSeat = false
        
        -- Prüfe Fahrersitz (-1)
        if GetPedInVehicleSeat(foundVehicle, -1) == 0 then
            targetSeat = -1
            foundFreeSeat = true
        else
            -- Prüfe andere Sitze
            for i = 0, maxSeats - 1 do
                if GetPedInVehicleSeat(foundVehicle, i) == 0 then
                    targetSeat = i
                    foundFreeSeat = true
                    break
                end
            end
        end
        
        if not foundFreeSeat then
            DebugPrint('Kein freier Platz im Fahrzeug verfügbar')
            
            -- Teleportiere Spieler zurück zum ursprünglichen Spawn
            DebugPrint('Teleportiere Spieler zurück zum Spawn...')
            SetEntityCoords(ped, originalCoords.x, originalCoords.y, originalCoords.z, false, false, false, false)
            SetEntityHeading(ped, originalHeading)
            
            -- Deaktiviere Schutz
            Wait(500) -- Kurz warten damit Teleport abgeschlossen ist
            DisableRecoveryProtection(ped)
            
            ESX.ShowNotification('~r~Crash Recovery: Kein freier Platz im Fahrzeug verfügbar!')
            TriggerServerEvent('darkroses_kopfschmerzen:recoveryFailed', 'Kein freier Platz')
            return
        end
        
        DebugPrint('Freier Sitz gefunden: ' .. targetSeat)
    end
    
    -- Teleportiere Spieler ins Fahrzeug
    SetPedIntoVehicle(ped, foundVehicle, targetSeat)
    
    -- Warte kurz bis Spieler im Fahrzeug sitzt
    Wait(500)
    
    -- Deaktiviere Schutz nachdem Spieler im Fahrzeug ist
    DisableRecoveryProtection(ped)
    
    DebugPrint('✓ Spieler wurde ins Fahrzeug teleportiert (Sitz: ' .. targetSeat .. ')')
    DebugPrint('========================================')
    
    ESX.ShowNotification('~g~Du wurdest nach dem Crash zurück ins Fahrzeug teleportiert!')
    
    TriggerServerEvent('darkroses_kopfschmerzen:recoverySuccess')
    
    -- Aktualisiere lokale Variablen
    isInVehicle = true
    currentVehicle = foundVehicle
    currentSeat = targetSeat
    
    -- Starte Update-Thread
    if updateThread then
        updateThread = nil
    end
    
    updateThread = CreateThread(function()
        while isInVehicle and currentVehicle and DoesEntityExist(currentVehicle) do
            Wait(Config.SaveInterval)
            
            if isInVehicle and currentVehicle and DoesEntityExist(currentVehicle) then
                local vehData = GetVehicleData(currentVehicle)
                local vehicleToUpdate = currentVehicle -- Speichere Referenz für Callback
                
                TriggerServerEvent('darkroses_kopfschmerzen:updateVehiclePosition', vehData)
                
                -- AdvancedParking Integration: Prüfe erst ob Fahrzeug einem Spieler gehört
                if Config.UseAdvancedParking and GetResourceState('AdvancedParking') == 'started' then
                    CheckVehicleOwnership(vehData.plate, function(isOwned)
                        -- Prüfe ob das Fahrzeug noch existiert und wir noch darin sitzen
                        if not DoesEntityExist(vehicleToUpdate) then
                            DebugPrint('⚠ AdvancedParking Update übersprungen: Fahrzeug existiert nicht mehr')
                            return
                        end
                        
                        if isOwned then
                            local success, errorMsg = pcall(function()
                                exports["AdvancedParking"]:UpdateVehicle(vehicleToUpdate)
                            end)
                            
                            if success then
                                DebugPrint('✓ AdvancedParking Update durchgeführt für: ' .. vehData.plate)
                            else
                                DebugPrint('⚠ AdvancedParking Update fehlgeschlagen: ' .. tostring(errorMsg))
                            end
                        else
                            DebugPrint('⚠ AdvancedParking Update übersprungen: Fahrzeug ' .. vehData.plate .. ' gehört keinem Spieler')
                        end
                    end)
                end
            end
        end
    end)
end)

-- Funktion zum Triggern der Crash Recovery Prüfung
local function TriggerCrashRecoveryCheck()
    if not crashRecoveryChecked then
        crashRecoveryChecked = true
        DebugPrint('Triggere Crash Recovery Prüfung...')
        TriggerServerEvent('darkroses_kopfschmerzen:playerReady')
    else
        DebugPrint('Crash Recovery wurde bereits geprüft, überspringe...')
    end
end

-- Event: Spieler ist bereit (nach Spawn) - ESX Legacy
RegisterNetEvent('esx:playerLoaded', function(xPlayer)
    DebugPrint('========================================')
    DebugPrint('ESX EVENT: esx:playerLoaded empfangen')
    DebugPrint('========================================')
    
    -- Initialisiere ESX
    ESX = exports['es_extended']:getSharedObject()
    playerLoaded = true
    
    -- Starte Fahrzeugüberwachung
    StartVehicleMonitoring()
    
    -- Warte etwas, damit ESX vollständig geladen ist, dann Crash Recovery prüfen
    CreateThread(function()
        Wait(3000)
        TriggerCrashRecoveryCheck()
    end)
end)

-- Event: Spieler logout
RegisterNetEvent('esx:onPlayerLogout', function()
    DebugPrint('========================================')
    DebugPrint('ESX EVENT: esx:onPlayerLogout empfangen')
    DebugPrint('========================================')
    
    playerLoaded = false
    isInVehicle = false
    currentVehicle = nil
    currentSeat = nil
    crashRecoveryChecked = false
    
    if updateThread then
        updateThread = nil
    end
    
    if vehicleMonitorThread then
        vehicleMonitorThread = nil
    end
    
    DebugPrint('✓ Alle Threads gestoppt')
end)

-- Zusätzlicher Check: Prüfe regelmäßig ob ESX geladen ist (Fallback falls Event nicht kommt)
CreateThread(function()
    local attempts = 0
    local maxAttempts = 20 -- 20 Versuche = 10 Sekunden
    
    DebugPrint('Warte auf ESX PlayerData...')
    
    while not playerLoaded and attempts < maxAttempts do
        Wait(500)
        attempts = attempts + 1
        
        -- Versuche ESX zu holen
        if not ESX then
            ESX = exports['es_extended']:getSharedObject()
        end
        
        -- Prüfe ob ESX PlayerData verfügbar ist
        if ESX and ESX.PlayerData and ESX.PlayerData.identifier then
            playerLoaded = true
            DebugPrint('========================================')
            DebugPrint('FALLBACK: ESX PlayerData erkannt')
            DebugPrint('Versuch ' .. attempts .. '/' .. maxAttempts)
            DebugPrint('========================================')
            
            -- Starte Fahrzeugüberwachung
            StartVehicleMonitoring()
            
            Wait(2000) -- Warte noch etwas
            TriggerCrashRecoveryCheck()
            break
        end
    end
    
    -- Warnung falls ESX nicht geladen wurde
    if not playerLoaded then
        DebugPrint('========================================')
        DebugPrint('⚠ WARNUNG: ESX konnte nicht geladen werden!')
        DebugPrint('Script wird nicht funktionieren!')
        DebugPrint('========================================')
    end
end)

DebugPrint('========================================')
DebugPrint('DarkRoses_Kopfschmerzen Client geladen')
DebugPrint('Warte auf ESX esx:playerLoaded Event...')
DebugPrint('========================================')

