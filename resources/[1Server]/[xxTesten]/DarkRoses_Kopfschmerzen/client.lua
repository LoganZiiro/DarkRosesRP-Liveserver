                if isInVehicle and DoesEntityExist(lastVehicle) then
                    SendVehicleLocation(lastVehicle, lastPlate)
                end
-- Vehicle Seat Manager - Client
-- Speichert Fahrzeug und Sitzplatz beim Ein- und Aussteigen
-- Stellt den Sitzplatz nach einem Crash wieder her

local ESX = nil
local isESXLoaded = false

local isPlayerInVehicle = false
local trackedVehicle = nil
local trackedSeat = -1
local trackedPlate = nil
local lastLocationSent = 0

local VEHICLE_SEARCH_RADIUS = 1000.0
local VEHICLE_LOAD_DELAY = 2000 -- in Millisekunden
local VEHICLE_WARP_RETRIES = 5
local VEHICLE_ACQUIRE_TIMEOUT = 8000
local LOCATION_UPDATE_INTERVAL = 10000

local pendingVehiclePresence = nil
local waitingVehiclePresence = false
local lastPresenceResponse = nil
local lastPresenceRequestTime = 0
local locationThreadActive = false

local function NormalizePlate(plate)
    if not plate then return nil end
    return string.gsub(string.lower(plate), "%s+", "")
end

-- nicht mehr genutzt, bleibt für rückwärtskompatibilität

local function SendVehicleLocation(vehicle, plate)
    if not vehicle or vehicle == 0 or not DoesEntityExist(vehicle) then
        if plate then
            pendingVehiclePresence = plate
            waitingVehiclePresence = true
            lastPresenceResponse = nil
            lastPresenceRequestTime = GetGameTimer()
            ESX.TriggerServerCallback('vehicle_seat_manager:checkVehiclePresence', function(found)
                lastPresenceResponse = found
                waitingVehiclePresence = false
            end, plate)
        end
        return
    end

    local coords = GetEntityCoords(vehicle)
    local heading = GetEntityHeading(vehicle)
    local netId = NetworkGetNetworkIdFromEntity(vehicle)
    local finalPlate = plate or GetVehicleNumberPlateText(vehicle) or 'UNKNOWN'

    TriggerServerEvent('vehicle_seat_manager:saveVehicleLocation', netId, finalPlate, coords.x, coords.y, coords.z, heading)
    lastLocationSent = GetGameTimer()

    if waitingVehiclePresence and finalPlate == pendingVehiclePresence then
        waitingVehiclePresence = false
        pendingVehiclePresence = nil
    end
end

local function tableContains(tbl, value)
    if not tbl then return false end
    for _, v in ipairs(tbl) do
        if v == value then
            return true
        end
    end
    return false
end

local function BeginVehicleTracking(vehicle, seat)
    if not vehicle or not DoesEntityExist(vehicle) then return end

    trackedVehicle = vehicle
    trackedSeat = seat or -1
    trackedPlate = GetVehicleNumberPlateText(vehicle) or 'UNKNOWN'
    isPlayerInVehicle = true
    lastLocationSent = 0
    TriggerServerEvent('vehicle_seat_manager:savePosition', NetworkGetNetworkIdFromEntity(trackedVehicle), trackedSeat, trackedPlate)
    SendVehicleLocation(trackedVehicle, trackedPlate)

    if pendingVehiclePresence == trackedPlate then
        pendingVehiclePresence = nil
        waitingVehiclePresence = false
    end

    if not locationThreadActive then
        locationThreadActive = true
        Citizen.CreateThread(function()
            while isPlayerInVehicle and DoesEntityExist(trackedVehicle) do
                local now = GetGameTimer()
                if now - lastLocationSent >= LOCATION_UPDATE_INTERVAL then
                    SendVehicleLocation(trackedVehicle, trackedPlate)
                end
                Citizen.Wait(1000)
            end
            locationThreadActive = false
        end)
    end
end

local function EndVehicleTracking()
    isPlayerInVehicle = false
    trackedVehicle = nil
    trackedSeat = -1
    trackedPlate = nil
    lastLocationSent = 0
end

-- ESX initialisieren
Citizen.CreateThread(function()
    while ESX == nil do
        TriggerEvent('esx:getSharedObject', function(obj)
            ESX = obj
            isESXLoaded = true
            print('[INFO] ESX erfolgreich initialisiert')
        end)
        Citizen.Wait(100)
    end
end)

-- Warten, bis ESX geladen ist
function WaitForESX(callback)
    if isESXLoaded and ESX ~= nil then
        callback()
    else
        print('[INFO] Warte auf ESX Initialisierung...')
        Citizen.CreateThread(function()
            while not isESXLoaded or ESX == nil do
                Citizen.Wait(100)
            end
            callback()
        end)
    end
end

-- Hilfsfunktion zum Finden von Fahrzeugen in einem bestimmten Bereich
function GetVehiclesInArea(coords, radius)
    local vehicles = {}
    
    -- Versuche GetGamePool (neuere FiveM-Versionen)
    if GetGamePool then
        local nearbyVehicles = GetGamePool('CVehicle')
        for i=1, #nearbyVehicles do
            local vehicleCoords = GetEntityCoords(nearbyVehicles[i])
            local distance = #(vehicleCoords - coords)
            
            if distance <= radius then
                table.insert(vehicles, nearbyVehicles[i])
            end
        end
    else
        -- Fallback für ältere FiveM-Versionen
        local handle, vehicle = FindFirstVehicle()
        local success
        
        repeat
            if DoesEntityExist(vehicle) then
                local vehicleCoords = GetEntityCoords(vehicle)
                local distance = #(vehicleCoords - coords)
                
                if distance <= radius then
                    table.insert(vehicles, vehicle)
                end
            end
            success, vehicle = FindNextVehicle(handle)
        until not success
        
        EndFindVehicle(handle)
    end
    
    return vehicles
end

-- Verbesserte Integration mit AdvancedParking
function FindParkedVehicleByPlate(plate)
    print('[DEBUG] Suche geparktes Fahrzeug mit Kennzeichen: ' .. plate)
    
    -- Verwende den GetVehiclePosition Export
    local position = nil
    local success = pcall(function()
        position = exports["AdvancedParking"]:GetVehiclePosition(plate)
    end)
    
    if success and position then
        print('[DEBUG] Position für Fahrzeug mit Kennzeichen ' .. plate .. ' gefunden')
        
        -- Prüfen was in position steht
        if type(position) == "table" and position.x and position.y and position.z then
            print('[DEBUG] Position ist ein Koordinatensatz: x=' .. position.x .. ', y=' .. position.y .. ', z=' .. position.z)
            return { type = "position", coords = vector3(position.x, position.y, position.z), plate = plate }
        elseif type(position) == "number" and DoesEntityExist(position) then
            -- position ist ein Fahrzeug-Handle
            print('[DEBUG] Position ist ein Fahrzeug-Handle')
            return position
        elseif type(position) == "table" and position.vehicle and DoesEntityExist(position.vehicle) then
            -- position enthält ein Fahrzeug-Handle
            print('[DEBUG] Position enthält ein Fahrzeug-Handle')
            return position.vehicle
        elseif type(position) == "table" then
            -- Versuche weitere bekannte Formate von Advanced Parking
            -- Einige Versionen könnten anders formatiert sein
            for key, value in pairs(position) do
                print('[DEBUG] Advanced Parking Objekt Schlüssel: ' .. key)
                if key == "coords" and type(value) == "table" and value.x and value.y and value.z then
                    print('[DEBUG] Position gefunden im coords-Feld: x=' .. value.x .. ', y=' .. value.y .. ', z=' .. value.z)
                    return { type = "position", coords = vector3(value.x, value.y, value.z), plate = plate }
                end
            end
        end
    end
    
    print('[DEBUG] Keine Position über GetVehiclePosition gefunden')
    return nil
end

-- Fahrzeugsuche mit nativen Methoden
function FindVehicleByPlateNative(plate)
    print('[DEBUG] Suche nach Fahrzeug mit Kennzeichen ' .. plate .. ' über native Methoden')
    
    -- Native Suche nach allen Fahrzeugen
    local handle, vehicle = FindFirstVehicle()
    local success
    
    if not handle or handle == -1 then
        print('[DEBUG] FindFirstVehicle fehlgeschlagen')
        return nil
    end
    
    repeat
        if DoesEntityExist(vehicle) then
            local vehiclePlate = GetVehicleNumberPlateText(vehicle)
            -- Normalisiere für den Vergleich
            local normalizedVehPlate = string.gsub(string.lower(vehiclePlate or ""), "%s+", "")
            local normalizedSearchPlate = string.gsub(string.lower(plate or ""), "%s+", "")
            
            if normalizedVehPlate == normalizedSearchPlate then
                print('[DEBUG] Fahrzeug mit Kennzeichen ' .. plate .. ' gefunden!')
                EndFindVehicle(handle)
                return vehicle
            end
        end
        success, vehicle = FindNextVehicle(handle)
    until not success
    
    EndFindVehicle(handle)
    print('[DEBUG] Kein Fahrzeug mit Kennzeichen ' .. plate .. ' über native Methoden gefunden')
    return nil
end

-- Hauptfunktion zur Fahrzeugsuche
function FindVehicleByPlate(plate)
    -- Mehr Debug-Informationen
    print('[DEBUG] Suche nach Fahrzeug mit Kennzeichen: ' .. plate)
    
    -- 1. Versuche es zuerst über native Methoden
    local vehicle = FindVehicleByPlateNative(plate)
    if vehicle then 
        print('[DEBUG] Fahrzeug mit nativen Methoden gefunden!')
        return vehicle 
    end
    
    -- 2. Versuche es über AdvancedParking, wenn verfügbar
    print('[DEBUG] Versuche es mit AdvancedParking...')
    local parkedVehicle = FindParkedVehicleByPlate(plate)
    if parkedVehicle then 
        print('[DEBUG] Fahrzeug mit AdvancedParking gefunden!')
        return parkedVehicle 
    end
    
    -- Zusätzlicher Versuch: Alle Fahrzeuge in der Nähe durchsuchen
    print('[DEBUG] Versuche alle Fahrzeuge in der Nähe zu durchsuchen...')
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    
    -- Verwende die GetVehiclesInArea Funktion
    local nearbyVehicles = GetVehiclesInArea(playerCoords, 100.0) -- Großer Radius für umfassende Suche
    
    for _, veh in ipairs(nearbyVehicles) do
        if DoesEntityExist(veh) then
            local vehPlate = GetVehicleNumberPlateText(veh)
            local normalizedVehPlate = NormalizePlate(vehPlate)
            local normalizedSearchPlate = NormalizePlate(plate)
            
            if normalizedVehPlate == normalizedSearchPlate then
                print('[DEBUG] Fahrzeug mit Kennzeichen ' .. plate .. ' in der Nähe gefunden!')
                return veh
            end
        end
    end
    
    -- Fahrzeug mit keiner Methode gefunden
    print('[DEBUG] Kein Fahrzeug mit Kennzeichen ' .. plate .. ' gefunden.')
    return nil
end

local function FindVehicleNearCoords(coords, plate, radius)
    if not coords then return nil end

    radius = radius or 10.0
    local normalizedSearchPlate = NormalizePlate(plate)
    local vehicles = GetVehiclesInArea(coords, radius)

    for _, veh in ipairs(vehicles) do
        if DoesEntityExist(veh) then
            if not normalizedSearchPlate then
                return veh
            end

            local vehPlate = GetVehicleNumberPlateText(veh)
            local normalizedVehPlate = NormalizePlate(vehPlate)

            if normalizedVehPlate == normalizedSearchPlate then
                return veh
            end
        end
    end

    return nil
end

local function RequestControlOfEntity(entity, timeoutMs)
    if not DoesEntityExist(entity) then return false end

    if NetworkHasControlOfEntity(entity) then
        return true
    end

    timeoutMs = timeoutMs or 2000
    local startTime = GetGameTimer()

    NetworkRequestControlOfEntity(entity)

    while not NetworkHasControlOfEntity(entity) and (GetGameTimer() - startTime) < timeoutMs do
        Citizen.Wait(50)
        NetworkRequestControlOfEntity(entity)
    end

    return NetworkHasControlOfEntity(entity)
end

local function TryWarpPlayerIntoVehicle(vehicle, seats)
    if not vehicle or not DoesEntityExist(vehicle) then return nil end

    local playerPed = PlayerPedId()

    RequestControlOfEntity(vehicle, 2500)
    SetEntityAsMissionEntity(vehicle, true, true)

    -- Stelle sicher, dass der Spieler kollidierbar ist
    SetEntityCollision(playerPed, true, true)
    SetEntityInvincible(playerPed, false)
    ClearPedTasksImmediately(playerPed)

    local vehicleCoords = GetEntityCoords(vehicle)
    SetEntityCoords(playerPed, vehicleCoords.x, vehicleCoords.y, vehicleCoords.z + 0.5)

    local function attemptsForSeat(targetSeat)
        if targetSeat == nil then return false end

        for attempt=1, VEHICLE_WARP_RETRIES do
            if IsVehicleSeatFree(vehicle, targetSeat) or GetPedInVehicleSeat(vehicle, targetSeat) == playerPed then
                TaskWarpPedIntoVehicle(playerPed, vehicle, targetSeat)
                Citizen.Wait(200)

                if GetVehiclePedIsIn(playerPed, false) == vehicle then
                    return true
                end

                ClearPedTasksImmediately(playerPed)
                SetPedIntoVehicle(playerPed, vehicle, targetSeat)
                Citizen.Wait(200)

                if GetVehiclePedIsIn(playerPed, false) == vehicle then
                    return true
                end
            end

            Citizen.Wait(200)
        end

        return false
    end

    for _, seat in ipairs(seats) do
            if seat ~= nil then
                if not IsVehicleSeatFree(vehicle, seat) then
                    local occupant = GetPedInVehicleSeat(vehicle, seat)
                    if occupant ~= 0 and occupant ~= playerPed then
                        if not IsPedAPlayer(occupant) or IsEntityDead(occupant) then
                            TaskLeaveVehicle(occupant, vehicle, 256)
                            Citizen.Wait(500)
                            ClearPedTasksImmediately(occupant)
                        elseif NetworkHasControlOfEntity(occupant) then
                            TaskLeaveVehicle(occupant, vehicle, 256)
                            Citizen.Wait(500)
                        end
                    end
                end

            if attemptsForSeat(seat) then
                return seat
            end
        end
    end

    -- Letzter Versuch über TaskEnterVehicle
    local fallbackSeat = seats[1] or -1
    TaskEnterVehicle(playerPed, vehicle, 2000, fallbackSeat, 2.0, 1, 0)

    local startTime = GetGameTimer()
    while GetVehiclePedIsIn(playerPed, false) ~= vehicle and (GetGameTimer() - startTime) < 3000 do
        Citizen.Wait(100)
    end

    if GetVehiclePedIsIn(playerPed, false) == vehicle then
        return fallbackSeat
    end

    return nil
end

-- Verbesserte PlacePlayerInVehicle-Funktion mit zuverlässigem Teleport zur Fahrzeugposition
local function PlacePlayerInVehicle(vehicleData)
    if vehicleData then
        local recoveryVehicle = vehicleData.vehicle
        local vehicleNetId = recoveryVehicle and recoveryVehicle.vehicle_id or 0
        local seat = recoveryVehicle and recoveryVehicle.seat_index or -1
        local plate = recoveryVehicle and recoveryVehicle.plate or 'UNKNOWN'
        local lastPosition = vehicleData.last_position
        
        print('[DEBUG] Versuche Spieler in Fahrzeug zu setzen: Kennzeichen=' .. plate .. ', NetID=' .. vehicleNetId .. ', Sitz=' .. seat)
        
        local playerPed = PlayerPedId()
        local foundVehicle = nil
        local vehicleCoords = nil
        -- Versuche direkt die Position von AdvancedParking zu bekommen
        local advancedPosition = nil
        local success = pcall(function()
            advancedPosition = exports["AdvancedParking"]:GetVehiclePosition(plate)
        end)
        
        if success and advancedPosition then
            print('[DEBUG] Position für Fahrzeug mit Kennzeichen ' .. plate .. ' gefunden via AdvancedParking')
            
            if type(advancedPosition) == "table" and advancedPosition.x and advancedPosition.y and advancedPosition.z then
                vehicleCoords = vector3(advancedPosition.x, advancedPosition.y, advancedPosition.z)
            elseif type(advancedPosition) == "table" and advancedPosition.coords and advancedPosition.coords.x then
                vehicleCoords = vector3(advancedPosition.coords.x, advancedPosition.coords.y, advancedPosition.coords.z)
            elseif type(advancedPosition) == "number" and DoesEntityExist(advancedPosition) then
                foundVehicle = advancedPosition
                vehicleCoords = GetEntityCoords(foundVehicle)
            elseif type(advancedPosition) == "table" and advancedPosition.vehicle and DoesEntityExist(advancedPosition.vehicle) then
                foundVehicle = advancedPosition.vehicle
                vehicleCoords = GetEntityCoords(foundVehicle)
                            end
                        end
                        
        if not foundVehicle and not vehicleCoords and lastPosition then
            vehicleCoords = vector3(lastPosition.x, lastPosition.y, lastPosition.z)
            print('[DEBUG] Verwende letzte gespeicherte Position aus Datenbank')
        end

        if not foundVehicle and not vehicleCoords then
            print('[DEBUG] Keine spezifische Position vorhanden, verwende Fallback-Methoden')

            foundVehicle = FindVehicleByPlateNative(plate)
            if foundVehicle then
                vehicleCoords = GetEntityCoords(foundVehicle)
                print('[DEBUG] Fahrzeug mit nativer Suche gefunden')
            end
            
            if not foundVehicle and vehicleNetId > 0 then
                local vehicle = NetworkGetEntityFromNetworkId(vehicleNetId)
                if DoesEntityExist(vehicle) then
                    print('[DEBUG] Fahrzeug gefunden über NetID: ' .. vehicleNetId)
                    foundVehicle = vehicle
                    vehicleCoords = GetEntityCoords(foundVehicle)
                end
            end
        end

        if not foundVehicle and vehicleCoords then
            print('[DEBUG] Suche nach Fahrzeug in gespeicherten Koordinaten')
            local searchStart = GetGameTimer()

            while not foundVehicle and (GetGameTimer() - searchStart) < VEHICLE_ACQUIRE_TIMEOUT do
                foundVehicle = FindVehicleNearCoords(vehicleCoords, plate, VEHICLE_SEARCH_RADIUS)

                if not foundVehicle then
                    Citizen.Wait(500)
                end
            end
        end
        
        -- Jetzt mit dem gefundenen Fahrzeug arbeiten
        if foundVehicle and DoesEntityExist(foundVehicle) then
            if not vehicleCoords then
                vehicleCoords = GetEntityCoords(foundVehicle)
            end
            
            print('[DEBUG] Teleportiere zu Fahrzeug bei X: ' .. vehicleCoords.x .. ', Y: ' .. vehicleCoords.y .. ', Z: ' .. vehicleCoords.z)
            
            -- Teleportiere Spieler in die Nähe des Fahrzeugs, falls noch nicht geschehen
            if #(GetEntityCoords(playerPed) - vehicleCoords) > 5.0 then
                SetEntityCoords(playerPed, vehicleCoords.x, vehicleCoords.y, vehicleCoords.z)
                Citizen.Wait(VEHICLE_LOAD_DELAY)
            else
                Citizen.Wait(500)
            end
            
            local targetSeats = {}
            if seat and seat ~= -2 then
                table.insert(targetSeats, seat)
            end
            if not tableContains(targetSeats, -1) then table.insert(targetSeats, -1) end
            if not tableContains(targetSeats, 0) then table.insert(targetSeats, 0) end
            for i=-1, 6 do
                if not tableContains(targetSeats, i) then
                    table.insert(targetSeats, i)
                end
            end

            local occupiedSeat = TryWarpPlayerIntoVehicle(foundVehicle, targetSeats)

            if occupiedSeat then
                print('[ERFOLG] Spieler wurde in Fahrzeug gesetzt: ' .. plate .. ' Sitz: ' .. occupiedSeat)
                if ESX and ESX.ShowNotification then
                    if occupiedSeat == seat then
                        ESX.ShowNotification('Du wurdest in dein vorheriges Fahrzeug gesetzt.')
                    else
                        ESX.ShowNotification('Du wurdest auf einen freien Sitz in deinem Fahrzeug gesetzt.')
                    end
                end
                
                return true
            end

            -- Wenn alle Versuche scheitern, Spieler in unmittelbarer Nähe platzieren
            print('[DEBUG] Konnte Spieler nicht in Fahrzeug setzen, platziere daneben')
            SetEntityCoords(playerPed, vehicleCoords.x, vehicleCoords.y, vehicleCoords.z + 1.0)
            if ESX and ESX.ShowNotification then
                ESX.ShowNotification('Kein Sitz verfügbar, du wurdest neben deinem Fahrzeug platziert.')
            end
            return true
        elseif vehicleCoords then
            -- Wir haben nur Koordinaten, aber kein Fahrzeug gefunden
            print('[DEBUG] Nur Koordinaten gefunden, kein Fahrzeug. Teleportiere Spieler dorthin.')
            SetEntityCoords(playerPed, vehicleCoords.x, vehicleCoords.y, vehicleCoords.z)
            Citizen.Wait(VEHICLE_LOAD_DELAY)
            
            -- Benachrichtige den Spieler
            if ESX and ESX.ShowNotification then
                ESX.ShowNotification('Du wurdest zur letzten bekannten Position deines Fahrzeugs teleportiert.')
            end
            return true
        else
            print('[FEHLER] Weder Fahrzeug noch Koordinaten konnten gefunden werden')
            -- Eintrag aus DB löschen, da Fahrzeug nicht gefunden werden kann
            TriggerServerEvent('vehicle_seat_manager:removePosition')
            
            return false
        end
    else
        print('[DEBUG] Keine gespeicherte Fahrzeugposition gefunden')
        return false
    end
end

-- Spieler steigt in ein Fahrzeug ein - über Thread überwachen
Citizen.CreateThread(function()
    local isInVehicle = false
    local lastVehicle = nil
    local lastSeat = -1
    local lastPlate = nil
    
    while true do
        Citizen.Wait(500) -- Alle 500ms prüfen
        
        if isESXLoaded then
            local playerPed = PlayerPedId()
            local vehicle = GetVehiclePedIsIn(playerPed, false)
            
            -- Spieler ist in einem Fahrzeug
            if vehicle ~= 0 and not isInVehicle then
                isInVehicle = true
                lastVehicle = vehicle
                -- Alternative Methode zum Ermitteln des Sitzplatzes (kompatibel mit allen FiveM-Versionen)
                local seat = -2
                for i=-1, 6 do
                    if GetPedInVehicleSeat(vehicle, i) == playerPed then
                        seat = i
                        break
                    end
                end
                lastSeat = seat
                
                -- Kennzeichen ermitteln und normalisieren
                lastPlate = GetVehicleNumberPlateText(vehicle)
                if lastPlate == nil then lastPlate = "UNKNOWN" end
                
                BeginVehicleTracking(vehicle, seat)
        SendVehicleLocation(vehicle, lastPlate)

                -- Debug-Ausgabe
                print('[DEBUG] Fahrzeug betreten: ' .. lastPlate .. ' (NetID: ' .. NetworkGetNetworkIdFromEntity(vehicle) .. ') Sitz: ' .. lastSeat)
            end
            
            -- Spieler hat das Fahrzeug verlassen
            if vehicle == 0 and isInVehicle then
                isInVehicle = false
                
                -- Debug-Ausgabe
                print('[DEBUG] Fahrzeug verlassen')

                if lastVehicle and DoesEntityExist(lastVehicle) then
                    SendVehicleLocation(lastVehicle, lastPlate)
                end

                EndVehicleTracking()
                
                -- Aus Datenbank löschen
                TriggerServerEvent('vehicle_seat_manager:removePosition')
            end
        end
    end
end)

-- Originale Events als Backup behalten
AddEventHandler('playerEnteredVehicle', function(vehicle, seat)
    WaitForESX(function()
        local vehicleNetId = NetworkGetNetworkIdFromEntity(vehicle)
        local plate = GetVehicleNumberPlateText(vehicle)
        if not plate then plate = "UNKNOWN" end
        
        print('[BACKUP] In Fahrzeug eingestiegen: ' .. plate .. ' (NetID: ' .. vehicleNetId .. ') Sitz: ' .. seat)
        BeginVehicleTracking(vehicle, seat)
        SendVehicleLocation(vehicle, plate)
        TriggerServerEvent('vehicle_seat_manager:savePosition', vehicleNetId, seat, plate)
    end)
end)

AddEventHandler('playerLeftVehicle', function(vehicle)
    WaitForESX(function()
        print('[BACKUP] Aus Fahrzeug ausgestiegen')
        EndVehicleTracking()
        TriggerServerEvent('vehicle_seat_manager:removePosition')
    end)
end)

-- Spieler verbindet sich wieder
RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
    -- 10 Sekunden warten, damit alles vollständig geladen ist
    Citizen.Wait(10000)
    
    WaitForESX(function()
        -- Prüfe, ob der Spieler einen gespeicherten Sitzplatz hat
        ESX.TriggerServerCallback('vehicle_seat_manager:getRecoveryData', function(vehicleData)
            PlacePlayerInVehicle(vehicleData)
        end)
    end)
end)

-- Alternative zum esx:playerLoaded Event
RegisterNetEvent('playerSpawned')
AddEventHandler('playerSpawned', function()
    -- Warten, um sicherzustellen, dass ESX vollständig geladen ist
    Citizen.Wait(10000)
    
    WaitForESX(function()
        -- Prüfe, ob der Spieler einen gespeicherten Sitzplatz hat
        ESX.TriggerServerCallback('vehicle_seat_manager:getRecoveryData', function(vehicleData)
            PlacePlayerInVehicle(vehicleData)
        end)
    end)
end)