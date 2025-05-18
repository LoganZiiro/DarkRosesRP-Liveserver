-- Vehicle Seat Manager - Client
-- Speichert Fahrzeug und Sitzplatz beim Ein- und Aussteigen
-- Stellt den Sitzplatz nach einem Crash wieder her

local ESX = nil
local isESXLoaded = false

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
            -- Normalisiere Kennzeichen für Vergleich (entferne Leerzeichen, Groß-/Kleinschreibung ignorieren)
            local normalizedVehPlate = string.gsub(string.lower(vehPlate or ""), "%s+", "")
            local normalizedSearchPlate = string.gsub(string.lower(plate or ""), "%s+", "")
            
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

-- Verbesserte PlacePlayerInVehicle-Funktion mit zuverlässigem Teleport zur Fahrzeugposition
local function PlacePlayerInVehicle(vehicleData)
    if vehicleData then
        local vehicleNetId = vehicleData.vehicle_id
        local seat = vehicleData.seat_index
        local plate = vehicleData.plate
        
        print('[DEBUG] Versuche Spieler in Fahrzeug zu setzen: Kennzeichen=' .. plate .. ', NetID=' .. vehicleNetId .. ', Sitz=' .. seat)
        
        local playerPed = PlayerPedId()
        local foundVehicle = nil
        local vehicleCoords = nil
        
        -- Versuche direkt die Position von AdvancedParking zu bekommen
        local position = nil
        local success = pcall(function()
            position = exports["AdvancedParking"]:GetVehiclePosition(plate)
        end)
        
        if success and position then
            print('[DEBUG] Position für Fahrzeug mit Kennzeichen ' .. plate .. ' gefunden via AdvancedParking')
            
            -- Prüfen was in position steht und entsprechend verarbeiten
            if type(position) == "table" and position.x and position.y and position.z then
                -- Position ist ein Koordinatensatz
                vehicleCoords = vector3(position.x, position.y, position.z)
                print('[DEBUG] Position: x=' .. position.x .. ', y=' .. position.y .. ', z=' .. position.z)
                
                -- Teleportiere Spieler zur Fahrzeugposition
                print('[DEBUG] Teleportiere Spieler zu Fahrzeugkoordinaten')
                SetEntityCoords(playerPed, vehicleCoords.x, vehicleCoords.y, vehicleCoords.z)
                
                -- Warten und dann nach dem Fahrzeug suchen
                Citizen.Wait(1000)
                
                -- Suche nach Fahrzeugen in der Nähe
                local nearbyVehicles = GetVehiclesInArea(vehicleCoords, 5.0)
                for _, veh in ipairs(nearbyVehicles) do
                    local vehPlate = GetVehicleNumberPlateText(veh)
                    local normalizedVehPlate = string.gsub(string.lower(vehPlate or ""), "%s+", "")
                    local normalizedSearchPlate = string.gsub(string.lower(plate or ""), "%s+", "")
                    
                    if normalizedVehPlate == normalizedSearchPlate then
                        foundVehicle = veh
                        print('[DEBUG] Fahrzeug nach Teleport gefunden!')
                        break
                    end
                end
                
                -- Wenn Fahrzeug auch nach erstem Versuch nicht gefunden, größeren Radius probieren
                if not foundVehicle then
                    print('[DEBUG] Fahrzeug nicht im kleinen Radius gefunden, versuche größeren Radius')
                    nearbyVehicles = GetVehiclesInArea(vehicleCoords, 15.0)
                    for _, veh in ipairs(nearbyVehicles) do
                        local vehPlate = GetVehicleNumberPlateText(veh)
                        local normalizedVehPlate = string.gsub(string.lower(vehPlate or ""), "%s+", "")
                        local normalizedSearchPlate = string.gsub(string.lower(plate or ""), "%s+", "")
                        
                        if normalizedVehPlate == normalizedSearchPlate then
                            foundVehicle = veh
                            print('[DEBUG] Fahrzeug in größerem Radius gefunden!')
                            break
                        end
                    end
                end
                
            elseif type(position) == "number" and DoesEntityExist(position) then
                -- position ist ein Fahrzeug-Handle
                print('[DEBUG] Position von AdvancedParking ist ein Fahrzeug-Handle')
                foundVehicle = position
                vehicleCoords = GetEntityCoords(foundVehicle)
            elseif type(position) == "table" and position.vehicle and DoesEntityExist(position.vehicle) then
                -- position enthält ein Fahrzeug-Handle
                print('[DEBUG] Position von AdvancedParking enthält ein Fahrzeug-Handle')
                foundVehicle = position.vehicle
                vehicleCoords = GetEntityCoords(foundVehicle)
            elseif type(position) == "table" then
                -- Versuche weitere bekannte Formate von Advanced Parking
                for key, value in pairs(position) do
                    if key == "coords" and type(value) == "table" and value.x and value.y and value.z then
                        vehicleCoords = vector3(value.x, value.y, value.z)
                        print('[DEBUG] Position im coords-Feld gefunden: x=' .. value.x .. ', y=' .. value.y .. ', z=' .. value.z)
                        
                        -- Teleportiere Spieler zur Fahrzeugposition
                        SetEntityCoords(playerPed, vehicleCoords.x, vehicleCoords.y, vehicleCoords.z)
                        
                        -- Warten und dann nach dem Fahrzeug suchen
                        Citizen.Wait(1000)
                        
                        -- Suche nach Fahrzeugen in der Nähe
                        local nearbyVehicles = GetVehiclesInArea(vehicleCoords, 15.0)
                        for _, veh in ipairs(nearbyVehicles) do
                            local vehPlate = GetVehicleNumberPlateText(veh)
                            local normalizedVehPlate = string.gsub(string.lower(vehPlate or ""), "%s+", "")
                            local normalizedSearchPlate = string.gsub(string.lower(plate or ""), "%s+", "")
                            
                            if normalizedVehPlate == normalizedSearchPlate then
                                foundVehicle = veh
                                print('[DEBUG] Fahrzeug nach Teleport gefunden!')
                                break
                            end
                        end
                        
                        break
                    end
                end
            end
        else
            print('[DEBUG] Keine Position über AdvancedParking gefunden, verwende Fallback-Methoden')
            
            -- Fallback 1: Versuche es über native Suche
            foundVehicle = FindVehicleByPlateNative(plate)
            if foundVehicle then
                vehicleCoords = GetEntityCoords(foundVehicle)
                print('[DEBUG] Fahrzeug mit nativer Suche gefunden')
            end
            
            -- Fallback 2: Versuche es über die NetID, wenn vorhanden
            if not foundVehicle and vehicleNetId > 0 then
                local vehicle = NetworkGetEntityFromNetworkId(vehicleNetId)
                if DoesEntityExist(vehicle) then
                    print('[DEBUG] Fahrzeug gefunden über NetID: ' .. vehicleNetId)
                    foundVehicle = vehicle
                    vehicleCoords = GetEntityCoords(foundVehicle)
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
                Citizen.Wait(500) -- Kurz warten
            end
            
            -- Sicherstellen, dass der Sitzplatz verfügbar ist
            if IsVehicleSeatFree(foundVehicle, seat) then
                TaskWarpPedIntoVehicle(playerPed, foundVehicle, seat)
                print('[ERFOLG] Spieler wurde in Fahrzeug gesetzt: ' .. plate .. ' Sitz: ' .. seat)
                
                -- Benachrichtige den Spieler
                if ESX and ESX.ShowNotification then
                    ESX.ShowNotification('Du wurdest in dein vorheriges Fahrzeug gesetzt.')
                end
                
                return true
            else
                print('[DEBUG] Sitzplatz ' .. seat .. ' ist nicht frei in Fahrzeug ' .. plate)
                -- Versuchen, einen anderen freien Sitzplatz zu finden
                for i=-1, 6 do
                    if IsVehicleSeatFree(foundVehicle, i) then
                        TaskWarpPedIntoVehicle(playerPed, foundVehicle, i)
                        print('[ERFOLG] Spieler wurde auf alternativen Sitz ' .. i .. ' gesetzt')
                        
                        -- Benachrichtige den Spieler
                        if ESX and ESX.ShowNotification then
                            ESX.ShowNotification('Du wurdest auf einen anderen Sitz in deinem vorherigen Fahrzeug gesetzt.')
                        end
                        
                        return true
                    end
                end
                
                -- Wenn alle Sitze besetzt sind
                print('[DEBUG] Alle Sitze im Fahrzeug sind besetzt')
                SetEntityCoords(playerPed, vehicleCoords.x, vehicleCoords.y, vehicleCoords.z + 1.0) -- Etwas über dem Fahrzeug platzieren
                
                -- Benachrichtige den Spieler
                if ESX and ESX.ShowNotification then
                    ESX.ShowNotification('Alle Sitze in deinem vorherigen Fahrzeug sind besetzt. Du wurdest daneben platziert.')
                end
                
                return true
            end
        elseif vehicleCoords then
            -- Wir haben nur Koordinaten, aber kein Fahrzeug gefunden
            print('[DEBUG] Nur Koordinaten gefunden, kein Fahrzeug. Teleportiere Spieler dorthin.')
            SetEntityCoords(playerPed, vehicleCoords.x, vehicleCoords.y, vehicleCoords.z)
            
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
                
                -- In Datenbank speichern
                TriggerServerEvent('vehicle_seat_manager:savePosition', NetworkGetNetworkIdFromEntity(vehicle), seat, lastPlate)
                
                -- Debug-Ausgabe
                print('[DEBUG] Fahrzeug betreten: ' .. lastPlate .. ' (NetID: ' .. NetworkGetNetworkIdFromEntity(vehicle) .. ') Sitz: ' .. lastSeat)
            end
            
            -- Spieler hat das Fahrzeug verlassen
            if vehicle == 0 and isInVehicle then
                isInVehicle = false
                
                -- Debug-Ausgabe
                print('[DEBUG] Fahrzeug verlassen')
                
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
        TriggerServerEvent('vehicle_seat_manager:savePosition', vehicleNetId, seat, plate)
    end)
end)

AddEventHandler('playerLeftVehicle', function(vehicle)
    WaitForESX(function()
        print('[BACKUP] Aus Fahrzeug ausgestiegen')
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
        ESX.TriggerServerCallback('vehicle_seat_manager:getLastVehicleData', function(vehicleData)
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
        ESX.TriggerServerCallback('vehicle_seat_manager:getLastVehicleData', function(vehicleData)
            PlacePlayerInVehicle(vehicleData)
        end)
    end)
end)