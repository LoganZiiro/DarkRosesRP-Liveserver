-- DarkRoses Kopfschmerzen - Fahrzeug Crash System
-- Client-seitige Logik für Fahrzeug-Überwachung und Wiederherstellung

local ESX = nil
local isInVehicle = false
local currentVehicle = nil
local currentSeat = -1
local currentPlate = nil

-- ESX laden
Citizen.CreateThread(function()
    while ESX == nil do
        TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
        Citizen.Wait(100)
    end
    print('[DarkRoses] Client geladen')
end)

-- Hauptüberwachungs-Thread
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(1000) -- Alle Sekunde prüfen
        
        if ESX then
            local playerPed = PlayerPedId()
            local vehicle = GetVehiclePedIsIn(playerPed, false)
            
            -- Spieler ist in einem Fahrzeug
            if vehicle ~= 0 and not isInVehicle then
                -- Warten bis Fahrzeug vollständig geladen ist
                local attempts = 0
                while not DoesEntityExist(vehicle) and attempts < 10 do
                    Citizen.Wait(100)
                    vehicle = GetVehiclePedIsIn(playerPed, false)
                    attempts = attempts + 1
                end
                
                if DoesEntityExist(vehicle) then
                isInVehicle = true
                currentVehicle = vehicle
                
                -- Sitzplatz ermitteln
                currentSeat = -1
                for i = -1, 6 do
                    if GetPedInVehicleSeat(vehicle, i) == playerPed then
                        currentSeat = i
                        break
                    end
                end
                
                -- Kennzeichen ermitteln
                currentPlate = GetVehicleNumberPlateText(vehicle)
                    if not currentPlate or currentPlate == "" then 
                        currentPlate = "UNKNOWN" 
                    end
                    
                    -- Fahrzeug-Modell als zusätzliche Identifikation
                    local vehicleModel = GetEntityModel(vehicle)
                    local vehicleHash = GetHashKey(vehicleModel)
                    
                    -- Warten auf Network-Synchronisation
                    local vehicleNetId = NetworkGetNetworkIdFromEntity(vehicle)
                    local netIdAttempts = 0
                    while vehicleNetId == 0 and netIdAttempts < 20 do
                        Citizen.Wait(100)
                        vehicleNetId = NetworkGetNetworkIdFromEntity(vehicle)
                        netIdAttempts = netIdAttempts + 1
                    end
                    
                    -- Daten an Server senden (ohne Koordinaten)
                    TriggerServerEvent('darkroses:saveVehicleData', vehicleNetId, currentSeat, currentPlate, vehicleModel)
                
                    print('[DarkRoses] In Fahrzeug eingestiegen: ' .. currentPlate .. ' Sitz: ' .. currentSeat .. ' NetID: ' .. vehicleNetId)
                end
            end
            
            -- Spieler ist aus dem Fahrzeug ausgestiegen
            if vehicle == 0 and isInVehicle then
                isInVehicle = false
                TriggerServerEvent('darkroses:clearVehicleData')
                print('[DarkRoses] Aus Fahrzeug ausgestiegen')
                
                currentVehicle = nil
                currentSeat = -1
                currentPlate = nil
            end
            
            -- Aktualisiere Fahrzeugdaten wenn Spieler noch im Fahrzeug ist
            if vehicle ~= 0 and isInVehicle and currentVehicle == vehicle then
                local vehicleNetId = NetworkGetNetworkIdFromEntity(vehicle)
                
                -- Sende aktualisierte Daten alle 30 Sekunden (nur NetID, keine Koordinaten)
                if GetGameTimer() % 30000 < 1000 then
                    TriggerServerEvent('darkroses:updateVehicleData', vehicleNetId)
                end
            end
        end
    end
end)

-- Lokale Fahrzeug-Suche nach Teleportation
local function FindVehicleNearPlayer(coords, vehicleNetId, plate, vehicleModel)
    local vehicle = nil
    local searchRadius = 3000.0 -- 3000 Meter Radius um den Spieler
    
    print('[DarkRoses] Lokale Suche in ' .. searchRadius .. 'm Radius...')
    
    -- Methode 1: Suche über NetID (falls verfügbar)
    if vehicleNetId and vehicleNetId ~= 0 then
        vehicle = NetworkGetEntityFromNetworkId(vehicleNetId)
        if DoesEntityExist(vehicle) then
            local vehCoords = GetEntityCoords(vehicle)
            local distance = #(coords - vehCoords)
            
            if distance <= searchRadius then
                print('[DarkRoses] ✓ Fahrzeug über NetID in lokaler Suche gefunden (Distanz: ' .. math.floor(distance) .. 'm)')
                return vehicle
            else
                print('[DarkRoses] ✗ Fahrzeug zu weit entfernt (Distanz: ' .. math.floor(distance) .. 'm)')
                vehicle = nil
            end
        end
    else
        print('[DarkRoses] Keine NetID verfügbar, überspringe NetID-Suche')
    end
    
    -- Methode 2: Suche über Kennzeichen im Radius
    if not vehicle and plate and plate ~= "UNKNOWN" then
        print('[DarkRoses] Lokale Suche über Kennzeichen: ' .. plate)
        
        local handle, veh = FindFirstVehicle()
        local success
        
        repeat
            if DoesEntityExist(veh) then
                local vehCoords = GetEntityCoords(veh)
                local distance = #(coords - vehCoords)
                
                if distance <= searchRadius then
                    local vehPlate = GetVehicleNumberPlateText(veh)
                    if vehPlate and vehPlate == plate then
                        vehicle = veh
                        print('[DarkRoses] ✓ Exaktes Kennzeichen-Match in lokaler Suche gefunden (Distanz: ' .. math.floor(distance) .. 'm)')
                        break
                    end
                end
            end
            success, veh = FindNextVehicle(handle)
        until not success
        
        EndFindVehicle(handle)
    end
    
    -- Methode 3: Suche über Fahrzeugmodell im Radius
    if not vehicle and vehicleModel then
        print('[DarkRoses] Lokale Suche über Fahrzeugmodell: ' .. vehicleModel)
        
        local handle, veh = FindFirstVehicle()
        local success
        local candidates = {}
        
        repeat
            if DoesEntityExist(veh) then
                local vehCoords = GetEntityCoords(veh)
                local distance = #(coords - vehCoords)
                
                if distance <= searchRadius then
                    local vehModel = GetEntityModel(veh)
                    if vehModel == vehicleModel then
                        table.insert(candidates, {vehicle = veh, distance = distance})
                    end
                end
            end
            success, veh = FindNextVehicle(handle)
        until not success
        
        EndFindVehicle(handle)
        
        if #candidates > 0 then
            -- Sortiere nach Distanz (nächste zuerst)
            table.sort(candidates, function(a, b) return a.distance < b.distance end)
            vehicle = candidates[1].vehicle
            print('[DarkRoses] ✓ Fahrzeugmodell in lokaler Suche gefunden (Distanz: ' .. math.floor(candidates[1].distance) .. 'm)')
        end
    end
    
    -- Methode 4: Nächstes verfügbares Fahrzeug im Radius
    if not vehicle then
        print('[DarkRoses] Lokale Suche nach verfügbarem Fahrzeug...')
        
        local handle, veh = FindFirstVehicle()
        local success
        local closestVehicle = nil
        local closestDistance = math.huge
        
        repeat
            if DoesEntityExist(veh) then
                local vehCoords = GetEntityCoords(veh)
                local distance = #(coords - vehCoords)
                
                if distance <= searchRadius then
                    -- Prüfe ob Fahrzeug mindestens einen freien Sitz hat
                    local hasFreeSeat = false
                    for i = -1, 6 do
                        if IsVehicleSeatFree(veh, i) then
                            hasFreeSeat = true
                            break
                        end
                    end
                    
                    if hasFreeSeat and distance < closestDistance then
                        closestVehicle = veh
                        closestDistance = distance
                    end
                end
            end
            success, veh = FindNextVehicle(handle)
        until not success
        
        EndFindVehicle(handle)
        
        if closestVehicle then
            vehicle = closestVehicle
            print('[DarkRoses] ✓ Nächstes verfügbares Fahrzeug in lokaler Suche gefunden (Distanz: ' .. math.floor(closestDistance) .. 'm)')
        end
    end
    
    return vehicle
end

-- Wiederherstellung mit gefundenem Fahrzeug
local function RestorePlayerToVehicleWithFoundVehicle(vehicle, seat, plate)
    if not DoesEntityExist(vehicle) then return false end
    
    local playerPed = PlayerPedId()
    local vehicleCoords = GetEntityCoords(vehicle)
    
    print('[DarkRoses] ===== FAHRZEUG WIEDERHERSTELLUNG =====')
    print('[DarkRoses] Kennzeichen: ' .. (GetVehicleNumberPlateText(vehicle) or 'UNKNOWN'))
    print('[DarkRoses] Position: ' .. math.floor(vehicleCoords.x) .. ', ' .. math.floor(vehicleCoords.y) .. ', ' .. math.floor(vehicleCoords.z))
    
    -- Spieler zum Fahrzeug teleportieren
    SetEntityCoords(playerPed, vehicleCoords.x, vehicleCoords.y, vehicleCoords.z)
    Citizen.Wait(1000)
    
    -- Prüfen ob Sitzplatz frei ist
    if IsVehicleSeatFree(vehicle, seat) then
        TaskWarpPedIntoVehicle(playerPed, vehicle, seat)
        print('[DarkRoses] ✓ Erfolgreich in Fahrzeug gesetzt: ' .. (GetVehicleNumberPlateText(vehicle) or 'UNKNOWN'))
        
        if ESX and ESX.ShowNotification then
            ESX.ShowNotification('Du wurdest in dein vorheriges Fahrzeug gesetzt!')
        end
        
        TriggerServerEvent('darkroses:vehicleRestored')
        return true
    else
        -- Sitzplatz ist besetzt, versuche anderen freien Sitz
        for i = -1, 6 do
            if IsVehicleSeatFree(vehicle, i) then
                TaskWarpPedIntoVehicle(playerPed, vehicle, i)
                print('[DarkRoses] ✓ Auf alternativen Sitz gesetzt: ' .. i)
                
                if ESX and ESX.ShowNotification then
                    ESX.ShowNotification('Du wurdest auf einen anderen Sitz in deinem Fahrzeug gesetzt!')
                end
                
                TriggerServerEvent('darkroses:vehicleRestored')
                return true
            end
        end
        
        -- Alle Sitze besetzt, Spieler neben das Fahrzeug setzen
        SetEntityCoords(playerPed, vehicleCoords.x + 2.0, vehicleCoords.y, vehicleCoords.z)
        print('[DarkRoses] Alle Sitze besetzt, Spieler neben Fahrzeug gesetzt')
        
        if ESX and ESX.ShowNotification then
            ESX.ShowNotification('Alle Sitze in deinem Fahrzeug sind besetzt!')
        end
        
        TriggerServerEvent('darkroses:vehicleRestored')
        return true
    end
end

-- Robuste globale Fahrzeug-Suche
local function RestorePlayerToVehicleGlobal(vehicleData)
    local vehicleNetId = vehicleData.vehicle_netid
    local seat = vehicleData.seat_index
    local plate = vehicleData.plate
    local vehicleModel = vehicleData.vehicle_model
    
    print('[DarkRoses] ===== ROBUSTE GLOBALE FAHRZEUG-SUCHE =====')
    print('[DarkRoses] Gesuchte Daten - Plate: ' .. (plate or 'N/A') .. ', Modell: ' .. (vehicleModel or 'N/A'))
    
    local vehicle = nil
    local searchMethods = {}
    
    -- Methode 1: Suche über NetID (falls verfügbar)
    if vehicleNetId and vehicleNetId ~= 0 then
        print('[DarkRoses] Methode 1: Suche über NetID...')
        vehicle = NetworkGetEntityFromNetworkId(vehicleNetId)
        if DoesEntityExist(vehicle) then
            print('[DarkRoses] ✓ Fahrzeug über NetID gefunden')
        else
            print('[DarkRoses] ✗ NetID nicht mehr gültig')
            vehicle = nil
        end
    end
    
    -- Methode 2: Exakte Kennzeichen-Suche
    if not vehicle and plate and plate ~= "UNKNOWN" then
        print('[DarkRoses] Methode 2: Exakte Kennzeichen-Suche: ' .. plate)
        
        local handle, veh = FindFirstVehicle()
        local success
        local candidates = {}
        local exactMatches = 0
        
        repeat
            if DoesEntityExist(veh) then
                local vehPlate = GetVehicleNumberPlateText(veh)
                if vehPlate and vehPlate == plate then
                    exactMatches = exactMatches + 1
                    table.insert(candidates, {
                        vehicle = veh,
                        netId = NetworkGetNetworkIdFromEntity(veh),
                        coords = GetEntityCoords(veh)
                    })
                end
            end
            success, veh = FindNextVehicle(handle)
        until not success
        
        EndFindVehicle(handle)
        
        if #candidates > 0 then
            -- Sortiere nach Network ID (höchste zuerst)
            table.sort(candidates, function(a, b) return a.netId > b.netId end)
            vehicle = candidates[1].vehicle
            print('[DarkRoses] ✓ Exakte Kennzeichen-Matches gefunden: ' .. exactMatches .. ', bestes ausgewählt')
        else
            print('[DarkRoses] ✗ Keine exakten Kennzeichen-Matches gefunden')
        end
    end
    
    -- Methode 3: Ähnliche Kennzeichen-Suche
    if not vehicle and plate and plate ~= "UNKNOWN" then
        print('[DarkRoses] Methode 3: Ähnliche Kennzeichen-Suche...')
        
        local handle, veh = FindFirstVehicle()
        local success
        local candidates = {}
        
        repeat
            if DoesEntityExist(veh) then
                local vehPlate = GetVehicleNumberPlateText(veh)
                if vehPlate then
                    -- Berechne Ähnlichkeit
                    local similarity = 0
                    local plateLen = math.min(#plate, #vehPlate)
                    
                    for i = 1, plateLen do
                        if plate:sub(i, i) == vehPlate:sub(i, i) then
                            similarity = similarity + 1
                        end
                    end
                    
                    -- Mindestens 4 Zeichen müssen übereinstimmen
                    if similarity >= 4 then
                        table.insert(candidates, {
                            vehicle = veh,
                            similarity = similarity,
                            netId = NetworkGetNetworkIdFromEntity(veh),
                            plate = vehPlate
                        })
                    end
                end
            end
            success, veh = FindNextVehicle(handle)
        until not success
        
        EndFindVehicle(handle)
        
        if #candidates > 0 then
            -- Sortiere nach Ähnlichkeit (höchste zuerst)
            table.sort(candidates, function(a, b) return a.similarity > b.similarity end)
            vehicle = candidates[1].vehicle
            print('[DarkRoses] ✓ Ähnliche Kennzeichen gefunden: ' .. #candidates .. ', bestes ausgewählt (Ähnlichkeit: ' .. candidates[1].similarity .. ')')
        else
            print('[DarkRoses] ✗ Keine ähnlichen Kennzeichen gefunden')
        end
    end
    
    -- Methode 4: Fahrzeugmodell-Suche
    if not vehicle and vehicleModel then
        print('[DarkRoses] Methode 4: Fahrzeugmodell-Suche...')
        
        local handle, veh = FindFirstVehicle()
        local success
        local candidates = {}
        
        repeat
            if DoesEntityExist(veh) then
                local vehModel = GetEntityModel(veh)
                if vehModel == vehicleModel then
                    table.insert(candidates, {
                        vehicle = veh,
                        netId = NetworkGetNetworkIdFromEntity(veh),
                        plate = GetVehicleNumberPlateText(veh)
                    })
                end
            end
            success, veh = FindNextVehicle(handle)
        until not success
        
        EndFindVehicle(handle)
        
        if #candidates > 0 then
            -- Sortiere nach Network ID (höchste zuerst)
            table.sort(candidates, function(a, b) return a.netId > b.netId end)
            vehicle = candidates[1].vehicle
            print('[DarkRoses] ✓ Fahrzeugmodell-Matches gefunden: ' .. #candidates .. ', bestes ausgewählt')
        else
            print('[DarkRoses] ✗ Keine Fahrzeugmodell-Matches gefunden')
        end
    end
    
    -- Methode 5: Letzter Fallback - Beliebiges verfügbares Fahrzeug
    if not vehicle then
        print('[DarkRoses] Methode 5: Letzter Fallback - Beliebiges verfügbares Fahrzeug...')
        
        local handle, veh = FindFirstVehicle()
        local success
        local candidates = {}
        
        repeat
            if DoesEntityExist(veh) then
                -- Prüfe ob Fahrzeug mindestens einen freien Sitz hat
                local hasFreeSeat = false
                for i = -1, 6 do
                    if IsVehicleSeatFree(veh, i) then
                        hasFreeSeat = true
                        break
                    end
                end
                
                if hasFreeSeat then
                    table.insert(candidates, {
                        vehicle = veh,
                        netId = NetworkGetNetworkIdFromEntity(veh),
                        plate = GetVehicleNumberPlateText(veh)
                    })
                end
            end
            success, veh = FindNextVehicle(handle)
        until not success
        
        EndFindVehicle(handle)
        
        if #candidates > 0 then
            -- Sortiere nach Network ID (höchste zuerst)
            table.sort(candidates, function(a, b) return a.netId > b.netId end)
            vehicle = candidates[1].vehicle
            print('[DarkRoses] ✓ Verfügbare Fahrzeuge gefunden: ' .. #candidates .. ', bestes ausgewählt')
        else
            print('[DarkRoses] ✗ Keine verfügbaren Fahrzeuge gefunden')
        end
    end
    
    -- Führe Wiederherstellung durch
    if vehicle then
        print('[DarkRoses] ===== FAHRZEUG GEFUNDEN - WIEDERHERSTELLUNG =====')
        RestorePlayerToVehicleWithFoundVehicle(vehicle, seat, plate)
    else
        print('[DarkRoses] ===== KEIN FAHRZEUG GEFUNDEN =====')
        
        if ESX and ESX.ShowNotification then
            ESX.ShowNotification('Dein vorheriges Fahrzeug wurde nicht gefunden!')
        end
        
        TriggerServerEvent('darkroses:vehicleRestored')
    end
end

-- Spieler wiederherstellen nach Reconnect
local function RestorePlayerToVehicle(vehicleData)
    if not vehicleData then return end
    
    local vehicleNetId = vehicleData.vehicle_netid
    local seat = vehicleData.seat_index
    local plate = vehicleData.plate
    local vehicleModel = vehicleData.vehicle_model
    
    print('[DarkRoses] Versuche Wiederherstellung: ' .. plate .. ' Sitz: ' .. seat)
    print('[DarkRoses] Gespeicherte Daten - NetID: ' .. (vehicleNetId or 'N/A') .. ', Modell: ' .. (vehicleModel or 'N/A'))
    
    local vehicle = nil
    
    -- Methode 1: Fahrzeug über NetID finden (höchste Priorität)
    if vehicleNetId and vehicleNetId ~= 0 then
        print('[DarkRoses] Methode 1: Suche über Network ID...')
        vehicle = NetworkGetEntityFromNetworkId(vehicleNetId)
        if DoesEntityExist(vehicle) then
            print('[DarkRoses] ✓ Fahrzeug über NetID gefunden')
        else
            print('[DarkRoses] ✗ NetID nicht mehr gültig')
            vehicle = nil
        end
    else
        print('[DarkRoses] ✗ Keine gültige NetID verfügbar')
    end
    
    -- Methode 2: Robuste globale Fahrzeug-Suche (ohne Teleportation)
    if not vehicle then
        print('[DarkRoses] Methode 2: Robuste globale Fahrzeug-Suche...')
        RestorePlayerToVehicleGlobal(vehicleData)
        return
    end
    
    -- Führe Wiederherstellung durch wenn Fahrzeug gefunden wurde
    if vehicle then
        RestorePlayerToVehicleWithFoundVehicle(vehicle, seat, plate)
    else
        print('[DarkRoses] Kein Fahrzeug in direkter Suche gefunden, führe globale Suche durch...')
        RestorePlayerToVehicleGlobal(vehicleData)
    end
end

-- Events für Spieler-Reconnect
RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
    Citizen.Wait(5000) -- 5 Sekunden warten
    
    if ESX then
        ESX.TriggerServerCallback('darkroses:getVehicleData', function(vehicleData)
            if vehicleData then
                RestorePlayerToVehicle(vehicleData)
            end
        end)
    end
end)

-- Backup Event
RegisterNetEvent('playerSpawned')
AddEventHandler('playerSpawned', function()
    Citizen.Wait(5000)
    
    if ESX then
        ESX.TriggerServerCallback('darkroses:getVehicleData', function(vehicleData)
            if vehicleData then
                RestorePlayerToVehicle(vehicleData)
            end
        end)
    end
end)

-- Debug Command (nur für Admins)
RegisterCommand('restorevehicle', function()
    if ESX then
        ESX.TriggerServerCallback('darkroses:getVehicleData', function(vehicleData)
            if vehicleData then
                RestorePlayerToVehicle(vehicleData)
            else
                print('[DarkRoses] Keine Fahrzeugdaten gefunden')
            end
        end)
    end
end, false)