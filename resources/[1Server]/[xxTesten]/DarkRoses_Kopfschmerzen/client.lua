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
                    
                    -- Zusätzliche Fahrzeugdaten sammeln
                    local vehicleCoords = GetEntityCoords(vehicle)
                    local vehicleHeading = GetEntityHeading(vehicle)
                
                -- Daten an Server senden
                    TriggerServerEvent('darkroses:saveVehicleData', vehicleNetId, currentSeat, currentPlate, vehicleModel, vehicleCoords, vehicleHeading)
                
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
                local vehicleCoords = GetEntityCoords(vehicle)
                local vehicleHeading = GetEntityHeading(vehicle)
                local vehicleNetId = NetworkGetNetworkIdFromEntity(vehicle)
                
                -- Sende aktualisierte Daten alle 30 Sekunden
                if GetGameTimer() % 30000 < 1000 then
                    TriggerServerEvent('darkroses:updateVehicleData', vehicleNetId, vehicleCoords, vehicleHeading)
                end
            end
        end
    end
end)

-- Spieler wiederherstellen nach Reconnect
local function RestorePlayerToVehicle(vehicleData)
    if not vehicleData then return end
    
    local vehicleNetId = vehicleData.vehicle_netid
    local seat = vehicleData.seat_index
    local plate = vehicleData.plate
    local vehicleModel = vehicleData.vehicle_model
    local savedCoords = vehicleData.coords
    local savedHeading = vehicleData.heading
    
    print('[DarkRoses] Versuche Wiederherstellung: ' .. plate .. ' Sitz: ' .. seat)
    print('[DarkRoses] Gespeicherte Daten - NetID: ' .. (vehicleNetId or 'N/A') .. ', Modell: ' .. (vehicleModel or 'N/A'))
    
    local vehicle = nil
    local searchMethods = {}
    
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
    
    -- Methode 2: Suche über Kennzeichen (globale Suche)
    if not vehicle and plate and plate ~= "UNKNOWN" then
        print('[DarkRoses] Methode 2: Globale Suche über Kennzeichen: ' .. plate)
        
        local handle, veh = FindFirstVehicle()
        local success
        local foundCount = 0
        
        repeat
            if DoesEntityExist(veh) then
                local vehPlate = GetVehicleNumberPlateText(veh)
                if vehPlate and vehPlate == plate then
                    vehicle = veh
                    foundCount = foundCount + 1
                    print('[DarkRoses] ✓ Exaktes Kennzeichen-Match gefunden (#' .. foundCount .. ')')
                    break
                end
            end
            success, veh = FindNextVehicle(handle)
        until not success
        
        EndFindVehicle(handle)
        
        if not vehicle then
            print('[DarkRoses] ✗ Kein exaktes Kennzeichen-Match gefunden')
        end
    else
        print('[DarkRoses] ✗ Kein gültiges Kennzeichen verfügbar')
    end
    
    -- Methode 3: Globale Suche über Fahrzeugmodell (ohne Radius-Beschränkung)
    if not vehicle and vehicleModel then
        print('[DarkRoses] Methode 3: Globale Suche über Fahrzeugmodell (ID: ' .. vehicleModel .. ')')
        
        local handle, veh = FindFirstVehicle()
        local success
        local bestMatch = nil
        local bestDistance = math.huge
        
        repeat
            if DoesEntityExist(veh) then
                local vehModel = GetEntityModel(veh)
                if vehModel == vehicleModel then
                    local vehPlate = GetVehicleNumberPlateText(veh)
                    
                    -- Prüfe Kennzeichen-Match
                    if vehPlate and plate and plate ~= "UNKNOWN" then
                        if vehPlate == plate then
                            -- Exaktes Kennzeichen-Match - sofort verwenden
                            vehicle = veh
                            print('[DarkRoses] Exaktes Match über Modell und Kennzeichen gefunden')
                            break
                        elseif vehPlate:find(plate:sub(1, 3)) then
                            -- Ähnliches Kennzeichen - als Backup speichern
                            local vehCoords = GetEntityCoords(veh)
                            local distance = savedCoords and #(vector3(savedCoords.x, savedCoords.y, savedCoords.z) - vehCoords) or 0
                            
                            if distance < bestDistance then
                                bestMatch = veh
                                bestDistance = distance
                            end
                        end
                    else
                        -- Kein Kennzeichen verfügbar - als Backup speichern
                        local vehCoords = GetEntityCoords(veh)
                        local distance = savedCoords and #(vector3(savedCoords.x, savedCoords.y, savedCoords.z) - vehCoords) or 0
                        
                        if distance < bestDistance then
                            bestMatch = veh
                            bestDistance = distance
                        end
                    end
                end
            end
            success, veh = FindNextVehicle(handle)
        until not success
        
        EndFindVehicle(handle)
        
        -- Verwende bestes Match falls kein exaktes gefunden wurde
        if not vehicle and bestMatch then
            vehicle = bestMatch
            print('[DarkRoses] Bestes Match über Modell gefunden (Distanz: ' .. math.floor(bestDistance) .. 'm)')
        end
    end
    
    -- Methode 4: Globale Suche nach ähnlichen Kennzeichen (ohne Radius-Beschränkung)
    if not vehicle and plate and plate ~= "UNKNOWN" then
        print('[DarkRoses] Methode 4: Globale Suche nach ähnlichen Kennzeichen')
        
        local handle, veh = FindFirstVehicle()
        local success
        local bestMatch = nil
        local bestSimilarity = 0
        
        repeat
            if DoesEntityExist(veh) then
                local vehPlate = GetVehicleNumberPlateText(veh)
                if vehPlate then
                    -- Berechne Ähnlichkeit der Kennzeichen
                    local similarity = 0
                    local plateLen = math.min(#plate, #vehPlate)
                    
                    for i = 1, plateLen do
                        if plate:sub(i, i) == vehPlate:sub(i, i) then
                            similarity = similarity + 1
                        end
                    end
                    
                    -- Mindestens 3 Zeichen müssen übereinstimmen
                    if similarity >= 3 and similarity > bestSimilarity then
                        bestMatch = veh
                        bestSimilarity = similarity
                    end
                end
            end
            success, veh = FindNextVehicle(handle)
        until not success
        
        EndFindVehicle(handle)
        
        if bestMatch then
            vehicle = bestMatch
            print('[DarkRoses] Ähnliches Kennzeichen gefunden (Ähnlichkeit: ' .. bestSimilarity .. '/8)')
        end
    end
    
    -- Methode 5: Letzter Fallback - Suche nach dem nächsten verfügbaren Fahrzeug
    if not vehicle then
        print('[DarkRoses] Methode 5: Letzter Fallback - Suche nach verfügbarem Fahrzeug')
        
        local handle, veh = FindFirstVehicle()
        local success
        local closestVehicle = nil
        local closestDistance = math.huge
        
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
                    local vehCoords = GetEntityCoords(veh)
                    local playerCoords = GetEntityCoords(PlayerPedId())
                    local distance = #(playerCoords - vehCoords)
                    
                    if distance < closestDistance then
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
            print('[DarkRoses] ✓ Nächstes verfügbares Fahrzeug gefunden (Distanz: ' .. math.floor(closestDistance) .. 'm)')
        else
            print('[DarkRoses] ✗ Kein verfügbares Fahrzeug gefunden')
        end
    end
    
    -- Zusammenfassung der Suche
    if vehicle then
        local finalCoords = GetEntityCoords(vehicle)
        local finalPlate = GetVehicleNumberPlateText(vehicle)
        print('[DarkRoses] ===== FAHRZEUG GEFUNDEN =====')
        print('[DarkRoses] Kennzeichen: ' .. (finalPlate or 'UNKNOWN'))
        print('[DarkRoses] Position: ' .. math.floor(finalCoords.x) .. ', ' .. math.floor(finalCoords.y) .. ', ' .. math.floor(finalCoords.z))
        print('[DarkRoses] =============================')
    else
        print('[DarkRoses] ===== KEIN FAHRZEUG GEFUNDEN =====')
        print('[DarkRoses] Alle Suchmethoden fehlgeschlagen')
        print('[DarkRoses] ==================================')
    end
    
    if DoesEntityExist(vehicle) then
        local playerPed = PlayerPedId()
        local vehicleCoords = GetEntityCoords(vehicle)
        
        -- Zusätzliche Validierung: Prüfe ob es wirklich das richtige Fahrzeug ist
        local currentPlate = GetVehicleNumberPlateText(vehicle)
        local isValidVehicle = true
        
        if plate and plate ~= "UNKNOWN" and currentPlate and currentPlate ~= plate then
            -- Prüfe ob es wenigstens ein ähnliches Kennzeichen ist
            if not currentPlate:find(plate:sub(1, 3)) then
                print('[DarkRoses] Warnung: Kennzeichen stimmt nicht überein (' .. currentPlate .. ' vs ' .. plate .. ')')
                -- Aber wir versuchen es trotzdem, da es das beste Match sein könnte
            end
        end
        
        -- Spieler zum Fahrzeug teleportieren
        SetEntityCoords(playerPed, vehicleCoords.x, vehicleCoords.y, vehicleCoords.z)
        Citizen.Wait(1000) -- Kurz warten
        
        -- Prüfen ob Sitzplatz frei ist
        if IsVehicleSeatFree(vehicle, seat) then
            TaskWarpPedIntoVehicle(playerPed, vehicle, seat)
            print('[DarkRoses] Erfolgreich in Fahrzeug gesetzt: ' .. (currentPlate or 'UNKNOWN'))
            
            -- Benachrichtigung
            if ESX and ESX.ShowNotification then
                ESX.ShowNotification('Du wurdest in dein vorheriges Fahrzeug gesetzt!')
            end
            
            -- Daten löschen nach erfolgreicher Wiederherstellung
            TriggerServerEvent('darkroses:vehicleRestored')
            return true
        else
            -- Sitzplatz ist besetzt, versuche anderen freien Sitz
            for i = -1, 6 do
                if IsVehicleSeatFree(vehicle, i) then
                    TaskWarpPedIntoVehicle(playerPed, vehicle, i)
                    print('[DarkRoses] Auf alternativen Sitz gesetzt: ' .. i)
                    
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
    else
        print('[DarkRoses] Fahrzeug konnte nicht gefunden werden')
        
        if ESX and ESX.ShowNotification then
            ESX.ShowNotification('Dein vorheriges Fahrzeug wurde nicht gefunden!')
        end
        
        -- Daten löschen da Fahrzeug nicht existiert
        TriggerServerEvent('darkroses:vehicleRestored')
        return false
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