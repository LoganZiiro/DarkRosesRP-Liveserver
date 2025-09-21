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
                if not currentPlate then currentPlate = "UNKNOWN" end
                
                -- Daten an Server senden
                local vehicleNetId = NetworkGetNetworkIdFromEntity(vehicle)
                TriggerServerEvent('darkroses:saveVehicleData', vehicleNetId, currentSeat, currentPlate)
                
                print('[DarkRoses] In Fahrzeug eingestiegen: ' .. currentPlate .. ' Sitz: ' .. currentSeat)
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
        end
    end
end)

-- Spieler wiederherstellen nach Reconnect
local function RestorePlayerToVehicle(vehicleData)
    if not vehicleData then return end
    
    local vehicleNetId = vehicleData.vehicle_netid
    local seat = vehicleData.seat_index
    local plate = vehicleData.plate
    
    print('[DarkRoses] Versuche Wiederherstellung: ' .. plate .. ' Sitz: ' .. seat)
    
    -- Fahrzeug über NetID finden
    local vehicle = NetworkGetEntityFromNetworkId(vehicleNetId)
    
    if not DoesEntityExist(vehicle) then
        print('[DarkRoses] Fahrzeug nicht gefunden, versuche über Kennzeichen...')
        
        -- Fallback: Suche über Kennzeichen
        local handle, veh = FindFirstVehicle()
        local success
        
        repeat
            if DoesEntityExist(veh) then
                local vehPlate = GetVehicleNumberPlateText(veh)
                if vehPlate and vehPlate == plate then
                    vehicle = veh
                    break
                end
            end
            success, veh = FindNextVehicle(handle)
        until not success
        
        EndFindVehicle(handle)
    end
    
    if DoesEntityExist(vehicle) then
        local playerPed = PlayerPedId()
        local vehicleCoords = GetEntityCoords(vehicle)
        
        -- Spieler zum Fahrzeug teleportieren
        SetEntityCoords(playerPed, vehicleCoords.x, vehicleCoords.y, vehicleCoords.z)
        Citizen.Wait(1000) -- Kurz warten
        
        -- Prüfen ob Sitzplatz frei ist
        if IsVehicleSeatFree(vehicle, seat) then
            TaskWarpPedIntoVehicle(playerPed, vehicle, seat)
            print('[DarkRoses] Erfolgreich in Fahrzeug gesetzt: ' .. plate)
            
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