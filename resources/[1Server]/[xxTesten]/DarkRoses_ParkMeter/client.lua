ESX = nil
local ParkMeters = {}
local Showed = {}
local inVeh = {}
local identifier = nil
local spawned = false
local Stored = false

ESX = exports['es_extended']:getSharedObject()
 
AddEventHandler('playerSpawned', function()
    if not spawned then 
        Citizen.CreateThread(function()
            Citizen.Wait(1000)
    
            ESX.TriggerServerCallback('DarkRoses_ParkMeter:getParkmeters', function(parkmeters)
                ParkMeters = parkmeters
            end)
    
            ESX.TriggerServerCallback('DarkRoses_ParkMeter:GiveMyID', function(ID)
                identifier = ID
            end)

            -- Wir entfernen FreezeParkMeters, da das zu ressourcenintensiv ist
            -- Stattdessen setzen wir die Parkuhren einmalig beim ersten Laden fest
            Citizen.CreateThread(function()
                local handle, object = FindFirstObject()
                local success
                
                repeat
                    if Config.ParkMetersModels[GetEntityModel(object)] then
                        FreezeEntityPosition(object, true)
                    end
                    success, object = FindNextObject(handle, object)
                until not success
                
                EndFindObject(handle)
            end)

            SetupParkMeterTargets()
            BlipParked()
            
            spawned = true
            DecorRegister("_FUEL_LEVEL", 1)
        end)
    end
end) 

RegisterNetEvent('DarkRoses_ParkMeter:getNewParkmeter')
AddEventHandler('DarkRoses_ParkMeter:getNewParkmeter', function(NewParkMeter)
    if spawned then
        table.insert(ParkMeters, NewParkMeter)
    end
end)

RegisterNetEvent('DarkRoses_ParkMeter:DelVehicleClient')
AddEventHandler('DarkRoses_ParkMeter:DelVehicleClient', function(plate)
    if spawned then
        for i = 1, #ParkMeters, 1 do
            if ParkMeters[i] ~= nil and ParkMeters[i].vehicle ~= nil then
                if ParkMeters[i].vehicle.plate == plate then
                    if ParkMeters[i].blip then
                        RemoveBlip(ParkMeters[i].blip)
                    end
                    table.remove(ParkMeters, i)
                    Delveh(plate)
                    break
                end
            end
        end
    end
end)

-- Setup ox_target für alle Parkuhren
function SetupParkMeterTargets()
    -- Optionen für ox_target erstellen
    local parkMeterOptions = {
        {
            name = 'park_vehicle',
            icon = 'fas fa-parking',
            label = 'Fahrzeug parken',
            canInteract = function(entity, distance, coords, name)
                if not IsPedInAnyVehicle(PlayerPedId(), false) and IsEmpty(entity) then
                    -- Prüfe auf alle Fahrzeuge in der Nähe, nicht nur das letzte Fahrzeug
                    -- Flag 70 = Skip dead, on fire, not on all wheels, not on screen (aber erlaube Fahrzeuge mit/ohne Fahrer)
                    local playerCoords = GetEntityCoords(PlayerPedId())
                    local vehicle = GetClosestVehicle(playerCoords.x, playerCoords.y, playerCoords.z, 3.5, 0, 70)
                    
                    if DoesEntityExist(vehicle) and vehicle ~= 0 then
                        return true
                    end
                end
                return false
            end,
            onSelect = function(data)
                -- Finde das nächste Fahrzeug in der Nähe
                local playerCoords = GetEntityCoords(PlayerPedId())
                local vehicle = GetClosestVehicle(playerCoords.x, playerCoords.y, playerCoords.z, 3.5, 0, 70)
                
                if DoesEntityExist(vehicle) and vehicle ~= 0 then
                    ESX.TriggerServerCallback('DarkRoses_Parkmeter:getMoney', function(money)
                        if money >= Config.Price then
                            TaskTurnPedToFaceEntity(PlayerPedId(), data.entity, 1000)
                            LoadAnimDict("timetable@gardener@filling_can")
                            TaskPlayAnim(PlayerPedId(), "timetable@gardener@filling_can", "gar_ig_5_filling_can", 2.0, 8.0, 1500, 2, 0, 0, 0, 0)
                            StockVehicle(vehicle, data.entity)
                        else
                            exports['DarkRoses_Notify']:Notify('Parksystem', Config.Strings.NotEnoughCash, 'error', 5000, 'fa-solid fa-car')
                        end
                    end)
                else
                    exports['DarkRoses_Notify']:Notify('Parksystem', 'Kein Fahrzeug in der Nähe', 'error', 5000, 'fa-solid fa-car')
                end
            end
        },
        {
            name = 'retrieve_vehicle',
            icon = 'fas fa-car',
            label = 'Fahrzeug ausparken',
            canInteract = function(entity, distance, coords, name)
                -- Zeige Option immer an, wenn ein Fahrzeug geparkt ist
                -- Die tatsächliche Berechtigungsprüfung erfolgt serverseitig in onSelect
                if not IsPedInAnyVehicle(PlayerPedId(), false) and not IsEmpty(entity) then
                    return true
                end
                return false
            end,
            onSelect = function(data)
                TaskTurnPedToFaceEntity(PlayerPedId(), data.entity, 1000)
                LoadAnimDict("timetable@gardener@filling_can")
                TaskPlayAnim(PlayerPedId(), "timetable@gardener@filling_can", "gar_ig_5_filling_can", 2.0, 8.0, 1500, 2, 0, 0, 0, 0)
                -- Serverseitige Berechtigungsprüfung vor dem Ausparken
                if inVeh.vehicle and inVeh.vehicle.plate then
                    ESX.TriggerServerCallback('DarkRoses_ParkMeter:CanRetrieveVehicle', function(canRetrieve)
                        if canRetrieve then
                            SpawnVeh()
                        else
                            exports['DarkRoses_Notify']:Notify('Parksystem', 'Du hast keinen Schlüssel für dieses Fahrzeug', 'error', 8000, 'fa-solid fa-car')
                        end
                    end, inVeh.vehicle.plate, inVeh.identifier)
                else
                    SpawnVeh()
                end
            end
        },
        {
            name = 'parking_info',
            icon = 'fas fa-info-circle',
            label = 'Parkplatz prüfen',
            canInteract = function(entity, distance, coords, name)
                if not IsPedInAnyVehicle(PlayerPedId(), false) then
                    return true
                end
                return false
            end,
            onSelect = function(data)
                local entity = data.entity
                if IsEmpty(entity) then
                    exports['DarkRoses_Notify']:Notify('Parksystem', Config.Strings.ParkEmpty, 'info', 5000, 'fa-solid fa-car')
                else
                    if not playerVeh(entity) then
                        exports['DarkRoses_Notify']:Notify('Parksystem', Config.Strings.ParkFull, 'info', 5000, 'fa-solid fa-car')
                    else
                        local vehicleInfo = inVeh.vehicle
                        local modelName = GetLabelText(GetDisplayNameFromVehicleModel(vehicleInfo.model))
                        exports['DarkRoses_Notify']:Notify('Parksystem', 'Dein ' .. modelName .. ' (' .. vehicleInfo.plate .. ') ist hier geparkt', 'info', 5000, 'fa-solid fa-car')
                    end
                end
            end
        }
    }

    -- Füge Optionen zu Parkuhren via ox_target models hinzu
    local parkMeterModels = {}
    for model, _ in pairs(Config.ParkMetersModels) do
        table.insert(parkMeterModels, model)
    end
    
    exports.ox_target:addModel(parkMeterModels, parkMeterOptions)
end

function IsEmpty(CurrentParkMeter)
    local Coords = GetEntityCoords(CurrentParkMeter)
    local coords = {}
    coords.x, coords.y, coords.z = table.unpack(Coords)
    local empty = true
    inVeh = {}
    
    if ParkMeters ~= nil and identifier ~= nil then
        for k, v in pairs(ParkMeters) do
            -- Optimierte Distanzberechnung mit frühzeitigem Abbruch
            local dx = v.coords.x - coords.x
            local dy = v.coords.y - coords.y
            
            -- Nur wenn x und y nahe genug sind, berechne die vollständige Distanz
            if math.abs(dx) < 0.1 and math.abs(dy) < 0.1 then
                local dz = v.coords.z - coords.z
                local dist = math.sqrt(dx*dx + dy*dy + dz*dz)
                
                if dist < 0.1 then
                    empty = false
                    inVeh = {
                        identifier = v.identifier,
                        vehcoords  = v.vehcoords,
                        vehicle    = v.vehicle,
                        heading    = v.heading
                    }
                    break
                end
            end
        end
    end
    return empty
end

-- Überprüft, ob der Spieler einen Schlüssel für ein bestimmtes Fahrzeug hat
-- Diese Funktion ist jetzt asynchron und verwendet einen Server-Callback
function HasKeyForVehicle(plate, callback)
    ESX.TriggerServerCallback('DarkRoses_ParkMeter:HasKeyForVehicle', function(hasKey)
        callback(hasKey)
    end, plate)
end

function playerVeh(CurrentParkMeter) -- return stocked vehicle if is one of player's vehicle or if player has key
    -- Erste schnelle Prüfung: Ist es das eigene Fahrzeug?
    if identifier ~= nil and inVeh.identifier == identifier then
        return true
    end
    -- Für canInteract können wir nur auf identifier prüfen
    -- Die tatsächliche Schlüsselprüfung erfolgt serverseitig beim Ausparken
    return false
end

function StockVehicle(vehicle, parkmeter)
    local vehicleProps = ESX.Game.GetVehicleProperties(vehicle)
    local plate = vehicleProps.plate
    local fuelLevel = nil
    if vehicle and vehicle ~= 0 then
        fuelLevel = exports['DarkRoses_Gasstation']:GetFuel(vehicle)
        if fuelLevel == nil then
            fuelLevel = GetVehicleFuelLevel(vehicle)
        end
    end
    vehicleProps.fuelLevel = fuelLevel
    local deformation = nil
    if vehicle ~= 0 and vehicle ~= nil then
        deformation = exports["VehicleDeformation"]:GetVehicleDeformation(vehicle)
    end
    vehicleProps.deformation = deformation
    
    -- Zuerst prüfen, ob der Spieler Owner ist (serverseitig)
    ESX.TriggerServerCallback('DarkRoses_ParkMeter:IsKeyOwner', function(isKeyOwner)
        -- Wenn er nicht Owner ist, prüfen ob er einen Schlüssel hat
        if not isKeyOwner then
            ESX.TriggerServerCallback('DarkRoses_ParkMeter:HasKeyForVehicle', function(hasKey)
                -- Wenn der Spieler Owner ist oder einen Schlüssel hat, darf er einparken
                if hasKey then
                    ESX.TriggerServerCallback('DarkRoses_ParkMeter:StockVehicle', function(valid)
                        if (valid) then
                            if not isInTable(ParkMeters, plate) then --Anti doublons
                                TriggerServerEvent('DarkRoses_ParkMeter:pay', Config.Price)
                                ranger(vehicle, vehicleProps, parkmeter)
                            else
                                exports['DarkRoses_Notify']:Notify('Parksystem', 'Hier steht bereits ein Fahrzeug', 'warning', 8000, 'fa-solid fa-car')
                            end
                        else
                            exports['DarkRoses_Notify']:Notify('Parksystem', 'Dieses Fahrzeug gehört nicht dir', 'error', 8000, 'fa-solid fa-car')
                        end
                        Stored = true
                    end, vehicleProps)
                else
                    exports['DarkRoses_Notify']:Notify('Parksystem', 'Du hast keinen Schlüssel für dieses Fahrzeug', 'error', 8000, 'fa-solid fa-car')
                    Stored = true
                end
            end, plate)
        else
            -- Spieler ist Owner, direkt einparken
            ESX.TriggerServerCallback('DarkRoses_ParkMeter:StockVehicle', function(valid)
                if (valid) then
                    if not isInTable(ParkMeters, plate) then --Anti doublons
                        TriggerServerEvent('DarkRoses_ParkMeter:pay', Config.Price)
                        ranger(vehicle, vehicleProps, parkmeter)
                    else
                        exports['DarkRoses_Notify']:Notify('Parksystem', 'Hier steht bereits ein Fahrzeug', 'warning', 8000, 'fa-solid fa-car')
                    end
                else
                    exports['DarkRoses_Notify']:Notify('Parksystem', 'Dieses Fahrzeug gehört nicht dir', 'error', 8000, 'fa-solid fa-car')
                end
                Stored = true
            end, vehicleProps)
        end
    end, vehicleProps)
end

function isInTable(table, value)
    for i = 1, #table, 1 do
        if table[i].vehicle.plate == value then
            return true
        end
    end
    return false
end
    
function ranger(vehicle, vehicleProps, parkmeter)
    local VehCoords = GetEntityCoords(vehicle)
    local Coords = GetEntityCoords(parkmeter)
    local heading = GetEntityHeading(vehicle)

    local x, y, z = table.unpack(Coords)
    
    if x == 0.0 and y == 0.0 then
        exports['DarkRoses_Notify']:Notify('Parksystem', Config.Strings.NotAvailable, 'error', 8000, 'fa-solid fa-car')
    else
        TriggerServerEvent('DarkRoses_ParkMeter:deleteVehForAll', VehToNet(vehicle))
        TriggerServerEvent('DarkRoses_ParkMeter:modifystate', vehicleProps.plate, 2) -- false to remain compatible with parlings
        TriggerServerEvent('DarkRoses_ParkMeter:SaveVehicle', Coords, VehCoords, vehicleProps, heading)
        exports['DarkRoses_Gasstation']:GetFuel(vehicle)
    end
end

RegisterNetEvent('DarkRoses_ParkMeter:deleteVehForAll')
AddEventHandler('DarkRoses_ParkMeter:deleteVehForAll', function(netID)
    local id = NetToVeh(netID)
    if id ~= -1 then
        ESX.Game.DeleteVehicle(id)
    end
end)

function SpawnVeh()
    Delveh(inVeh.vehicle.plate)

    local vehicle = CreateVeh(inVeh.vehicle, inVeh.vehcoords, inVeh.heading, true)
    VehicleBlinkLights(vehicle, 2, 350)

    exports['DarkRoses_Notify']:Notify('Parksystem', 'Dein Fahrzeug wurde ausgeparkt', 'success', 8000, 'fa-solid fa-car')    
    TriggerServerEvent('DarkRoses_ParkMeter:modifystate', inVeh.vehicle.plate, 0)
    TriggerServerEvent('DarkRoses_ParkMeter:DelVehicle', inVeh.vehicle.plate)
    
    local fuelLevel = nil
    if inVeh and inVeh.vehicle then
        fuelLevel = inVeh.vehicle.fuelLevel or inVeh.vehicle.fuel or nil
    end
    if fuelLevel ~= nil then
        exports['DarkRoses_Gasstation']:SetFuel(vehicle, fuelLevel)
    end
end

function LoadAnimDict(dict)
    if not HasAnimDictLoaded(dict) then
        RequestAnimDict(dict)

        while not HasAnimDictLoaded(dict) do
            Citizen.Wait(1)
        end
    end
end

-- Optimierte Fahrzeugverwaltung: Adaptives Rendering basierend auf Entfernung
Citizen.CreateThread(function()
    while true do
        local playerCoords = GetEntityCoords(PlayerPedId())
        local showDistSq = Config.Show * Config.Show
        local sleep = 1000
        local anyVehicleNearby = false
        
        if ParkMeters ~= nil then
            for k, v in pairs(ParkMeters) do
                local dx = v.vehcoords.x - playerCoords.x
                local dy = v.vehcoords.y - playerCoords.y
                local distSq = dx*dx + dy*dy
                
                -- Schneller Check ohne z-Koordinate für die anfängliche Filterung
                if distSq <= showDistSq then
                    -- Nur wenn wir nach x und y nahe genug sind, berechnen wir die vollständige Distanz
                    local dz = v.vehcoords.z - playerCoords.z
                    distSq = distSq + dz*dz
                    
                    if distSq <= showDistSq then
                        anyVehicleNearby = true
                        if not v.printed then
                            ShowVeh(v.vehicle, v.vehcoords, v.heading)
                            v.printed = true
                            Citizen.Wait(50) -- Kleine Pause zwischen dem Spawnen von Fahrzeugen
                        end
                    elseif v.printed then
                        Delveh(v.vehicle.plate)
                        v.printed = false
                    end
                elseif v.printed then
                    Delveh(v.vehicle.plate)
                    v.printed = false
                end
            end
        end
        
        -- Adaptives Warten basierend auf Fahrzeugnähe
        if anyVehicleNearby then
            sleep = 500 -- Häufigere Checks, wenn Fahrzeuge in der Nähe sind
        else
            sleep = 2000 -- Längere Pausen, wenn keine Fahrzeuge in der Nähe sind
        end
        
        Citizen.Wait(sleep)
    end
end)

function Delveh(plate)
    for i = 1, #Showed, 1 do
        if Showed[i] and Showed[i].veh and DoesEntityExist(Showed[i].veh) then
            local vehPlate = GetVehicleNumberPlateText(Showed[i].veh)
            if vehPlate and string.upper(string.gsub(vehPlate, " ", "")) == string.upper(string.gsub(plate, " ", "")) then
                ESX.Game.DeleteVehicle(Showed[i].veh)
                table.remove(Showed, i)
                break
            end
        end
    end
end

function ShowVeh(vehicleprops, vehcoords, heading)
    Citizen.CreateThread(function()
        RequestModelAdv(vehicleprops.model)
        local vehicle = CreateVeh(vehicleprops, vehcoords, heading, false)
        table.insert(Showed, { veh = vehicle, freezed = false })        
        SetVehicleDoorsLocked(vehicle, 2)
        
        -- Direkt einfrieren, ohne auf Distanzcheck zu warten
        FreezeEntityPosition(vehicle, true)
    end)
end

function BlipParked()
    Citizen.CreateThread(function()
        Citizen.Wait(5000) -- Warten bis ParkMeters geladen sind
        
        while true do
            Citizen.Wait(2000) -- Reduziert von 1000ms auf 2000ms
            
            if ParkMeters ~= nil and identifier ~= nil then
                for i = 1, #ParkMeters, 1 do
                    if ParkMeters[i].identifier == identifier and ParkMeters[i].blip == nil then
                        ParkMeters[i].blip = BlipPlate(ParkMeters[i].coords, ParkMeters[i].vehicle)
                    end
                end
            end
        end
    end)
end

function BlipPlate(coords, props)
    local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
    
    SetBlipSprite(blip, 225)
    SetBlipColour(blip, 2)
    SetBlipDisplay(blip, 4)
    SetBlipScale(blip, 1.0)
    SetBlipAsShortRange(blip, true)
    
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentSubstringPlayerName("Fahrzeug geparkt: " .. GetLabelText(GetDisplayNameFromVehicleModel(props.model)) .. " (" .. props.plate .. ")" )
    EndTextCommandSetBlipName(blip)

    return blip
end

function CreateVeh(vehicleprops, vehcoords, heading, isNetwork)
    RequestModelAdv(vehicleprops.model)
    local vehicle = CreateVehicle(vehicleprops.model, vehcoords.x, vehcoords.y, vehcoords.z, heading + 0.0, isNetwork, false)
    ESX.Game.SetVehicleProperties(vehicle, vehicleprops)
    if vehicleprops.deformation then
        exports["VehicleDeformation"]:SetVehicleDeformation(vehicle, vehicleprops.deformation)
    end
    SetVehRadioStation(vehicle, "OFF")
    SetEntityAsMissionEntity(vehicle, true, true)
    SetModelAsNoLongerNeeded(vehicleprops.model)

    return vehicle
end

function VehicleBlinkLights(vehicle, number, duration)
    Citizen.CreateThread(function()
        for i = 1, number do
            SetVehicleLights(vehicle, 2)
            Wait(duration)
            SetVehicleLights(vehicle, 0)
            Wait(duration)
        end
    end)
end

function RequestModelAdv(model)
    RequestModel(model)
    local timeout = 0
    while not HasModelLoaded(model) and timeout < 100 do
        Wait(10)
        timeout = timeout + 1
    end
end