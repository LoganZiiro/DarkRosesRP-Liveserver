ESX = exports['es_extended']:getSharedObject()
local PlayerData = {}
local garages = {}
local isInGarage = false
local currentGarage = nil
local vehicleTargets = {} -- Track OX_Target IDs für Fahrzeuge
local spawnedNPCs = {} -- Track gespawnte NPCs: {garageName = npcEntity}
local garageBlips = {} -- { garageName = blipHandle }

-- Debug-Funktion
local function DebugPrint(...)
    if Config and Config.Debug then
        print(...)
    end
end

-- Initialisierung
CreateThread(function()
    while ESX.GetPlayerData().job == nil do
        Wait(100)
    end
    PlayerData = ESX.GetPlayerData()
    
    Wait(1000)
    LoadGarages()
end)

RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
    PlayerData = xPlayer
    LoadGarages()
end)

RegisterNetEvent('esx:setJob')
AddEventHandler('esx:setJob', function(job)
    PlayerData.job = job
    CreateGarageBlips()
end)

-- Event um Garagen neu zu laden
RegisterNetEvent('homelands_garage:client:refreshGarages')
AddEventHandler('homelands_garage:client:refreshGarages', function()
    LoadGarages()
end)

-- Lade alle Garagen
function LoadGarages()
    ESX.TriggerServerCallback('homelands_garage:getGarages', function(allGarages)
        garages = allGarages
        
        -- Entferne alte NPCs (inkl. OX_Target wird automatisch entfernt)
        RemoveAllNPCs()
        
        -- Entferne alle alten Fahrzeug-Targets
        for entityId, tracked in pairs(vehicleTargets) do
            if DoesEntityExist(entityId) then
                exports.ox_target:removeLocalEntity(entityId)
            end
        end
        vehicleTargets = {}
        
        -- Spawne NPCs für alle Garagen (OX_Target wird direkt am NPC gekoppelt)
        for name, data in pairs(garages) do
            -- Spawne NPC für diese Garage (wenn aktiviert)
            -- OX_Target wird direkt am NPC erstellt
            SpawnNPCForGarage(name, data)
        end
        
        DebugPrint('[Homelands Garage] ' .. GetTableLength(garages) .. ' Garagen geladen')
        
        CreateGarageBlips()
        
        -- Starte Fahrzeug-Tracking für OX_Target
        StartVehicleTracking()
    end)
end

-- Finde Garage im Radius eines Fahrzeugs
function GetGarageInRadius(vehicleCoords)
    for garageName, garageData in pairs(garages) do
        if HasAccessToGarage(garageData) then
            local distance = #(garageData.coords - vehicleCoords)
            if distance <= garageData.radius then
                return garageName, garageData
            end
        end
    end
    return nil, nil
end

-- Starte Tracking für Fahrzeuge - OX_Target wird immer gesetzt wenn Motor aus ist
function StartVehicleTracking()
    CreateThread(function()
        while true do
            Wait(2000) -- Prüfe alle 2 Sekunden (reduziert Performance-Last)
            
            local allVehicles = ESX.Game.GetVehicles()
            
            for idx, vehicle in ipairs(allVehicles) do
                if DoesEntityExist(vehicle) then
                    -- Verwende Entity-ID statt Netzwerk-ID (funktioniert auch für lokale Fahrzeuge)
                    local vehicleId = vehicle
                    
                    -- Prüfe ob Fahrzeug netzwerkfähig ist
                    local isNetworked = NetworkGetEntityIsNetworked(vehicle)
                    
                    -- Prüfe ob Motor aus ist
                    local engineRunning = GetIsVehicleEngineRunning(vehicle)
                    
                    if not engineRunning then
                        -- Motor ist aus - OX_Target sollte gesetzt sein
                        if not vehicleTargets[vehicleId] then
                            -- Setze OX_Target auf Fahrzeug
                            exports.ox_target:addLocalEntity(vehicle, {
                                {
                                    name = 'store_vehicle_' .. vehicleId, -- Eindeutiger Name basierend auf Entity-ID
                                    icon = 'fas fa-parking',
                                    label = _('store_vehicle'),
                                    onSelect = function()
                                        -- Prüfe beim Klick ob im Radius einer Garage
                                        local vehicleCoords = GetEntityCoords(vehicle)
                                        local garageName, garageData = GetGarageInRadius(vehicleCoords)
                                        
                                        if garageName and garageData then
                                            StoreVehicle(garageName, garageData)
                                        else
                                            ShowNotification(_('not_near_garage'), 'error')
                                        end
                                    end,
                                    canInteract = function()
                                        -- Option ist immer sichtbar wenn Motor aus ist
                                        return DoesEntityExist(vehicle) and not GetIsVehicleEngineRunning(vehicle)
                                    end
                                }
                            })
                            
                            vehicleTargets[vehicleId] = true
                        end
                    else
                        -- Motor ist an - entferne OX_Target
                        if vehicleTargets[vehicleId] then
                            exports.ox_target:removeLocalEntity(vehicle)
                            vehicleTargets[vehicleId] = nil
                        end
                    end
                end
            end
            
            -- Cleanup: Entferne Targets von gelöschten Fahrzeugen
            for entityId, tracked in pairs(vehicleTargets) do
                if not DoesEntityExist(entityId) then
                    vehicleTargets[entityId] = nil
                end
            end
        end
    end)
end

-- HasAccessToGarage: modules/client/GarageAccess.lua (ESX.GetPlayerData, Escrow-frei)

function RemoveAllGarageBlips()
    for name, blip in pairs(garageBlips) do
        if blip and DoesBlipExist(blip) then
            RemoveBlip(blip)
        end
    end
    garageBlips = {}
end

function CreateGarageBlips()
    RemoveAllGarageBlips()
    for name, data in pairs(garages) do
        local cfg = MergeGarageBlipConfig(data.blip)
        if cfg.enabled and HasAccessToGarage(data) then
            local c = data.coords
            local b = AddBlipForCoord(c.x, c.y, c.z)
            SetBlipSprite(b, cfg.sprite)
            SetBlipColour(b, cfg.color)
            SetBlipScale(b, cfg.scale)
            SetBlipAsShortRange(b, cfg.shortRange)
            SetBlipDisplay(b, cfg.display or 4)
            BeginTextCommandSetBlipName('STRING')
            AddTextComponentSubstringPlayerName(cfg.name or data.label)
            EndTextCommandSetBlipName(b)
            garageBlips[name] = b
        end
    end
end

-- Öffne Garagen-Menü
function OpenGarageMenu(garageName, garageData)
    ESX.TriggerServerCallback('homelands_garage:getVehicles', function(vehicles)
        -- Wenn keine Fahrzeuge eingeparkt sind, öffne kein Menü
        if not vehicles or #vehicles == 0 then
            ShowNotification(_('no_vehicles_stored') or 'Keine Fahrzeuge in der Garage', 'info')
            return
        end
        
        local elements = {}
        
        -- Liste alle eingeparkten Fahrzeuge
        for idx, vehicle in ipairs(vehicles) do
            local vehicleData = json.decode(vehicle.vehicle_data)
            local label = GetDisplayNameFromVehicleModel(vehicleData.model) .. ' [' .. vehicle.plate .. ']'
            
            table.insert(elements, {
                title = label,
                description = _('vehicle_plate_label') .. ': ' .. vehicle.plate,
                icon = 'car',
                onSelect = function()
                    SpawnVehicle(vehicle.id, garageName, garageData)
                end
            })
        end
        
        lib.registerContext({
            id = 'garage_menu',
            title = garageData.label,
            options = elements
        })
        
        lib.showContext('garage_menu')
    end, garageName)
end

-- Spawne Fahrzeug
function SpawnVehicle(vehicleId, garageName, garageData)
    local spawnPoint = GetFreeSpawnPoint(garageData.spawnPoints)
    
    if not spawnPoint then
        ShowNotification(_('no_spawn_available'), 'error')
        return
    end
    
    ESX.TriggerServerCallback('homelands_garage:spawnVehicle', function(success, vehicleData, reason)
        if success then
            local vehicleProps = json.decode(vehicleData.vehicle_data)
            
            ESX.Game.SpawnVehicle(vehicleProps.model, spawnPoint.coords, spawnPoint.heading, function(vehicle)
                if DoesEntityExist(vehicle) then
                    ESX.Game.SetVehicleProperties(vehicle, vehicleProps)
                    SetVehicleNumberPlateText(vehicle, vehicleData.plate)
                    
                    -- Setze gespeicherten Sprit-Stand (über Module)
                    if vehicleProps.fuelLevel then
                        SetVehicleFuel(vehicle, vehicleProps.fuelLevel)
                    end
                    
                    -- Setze gespeicherte Fahrzeug-Deformation (Schäden/Beulen) (über Module)
                    if vehicleProps.deformation then
                        SetVehicleDeformation(vehicle, vehicleProps.deformation)
                    end
                    
                    -- ⚠️ WICHTIG: Kein Tracking beim Ausparken!
                    -- Tracking wird erst beim manuellen "Einparken" gestartet
                    
                    ShowNotification(_('vehicle_spawned'), 'success')
                end
            end)
        else
            -- Zeige entsprechende Fehlermeldung
            if reason == 'no_key' then
                ShowNotification(_('no_vehicle_key'), 'error')
            else
                ShowNotification(_('no_permission'), 'error')
            end
        end
    end, vehicleId, spawnPoint, garageName)
end

-- Finde freien Spawn-Punkt
function GetFreeSpawnPoint(spawnPoints)
    for idx, point in ipairs(spawnPoints) do
        if not IsSpawnPointOccupied(point.coords, 3.0) then
            return point
        end
    end
    return nil
end

-- Prüfe ob Spawn-Punkt besetzt ist
function IsSpawnPointOccupied(coords, radius)
    local vehicles = ESX.Game.GetVehiclesInArea(coords, radius)
    return #vehicles > 0
end

-- Parke Fahrzeug ein
function StoreVehicle(garageName, garageData)
    local playerPed = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(playerPed, false)
    
    -- Wenn nicht im Fahrzeug, versuche das nächstgelegene zu finden
    if not vehicle or vehicle == 0 then
        local playerCoords = GetEntityCoords(playerPed)
        local nearbyVehicles = ESX.Game.GetVehiclesInArea(playerCoords, 5.0)
        
        if #nearbyVehicles > 0 then
            vehicle = nearbyVehicles[1] -- Nächstes Fahrzeug
        else
            ShowNotification(_('not_in_vehicle'), 'error')
            return
        end
    end
    
    -- Wenn keine Garage übergeben wurde, finde sie automatisch
    if not garageName or not garageData then
        local vehicleCoords = GetEntityCoords(vehicle)
        garageName, garageData = GetGarageInRadius(vehicleCoords)
        
        if not garageName then
            ShowNotification(_('vehicle_too_far'), 'error')
            return
        end
    end
    
    local vehicleCoords = GetEntityCoords(vehicle)
    local distance = #(garageData.coords - vehicleCoords)
    
    if distance > garageData.radius then
        ShowNotification(_('vehicle_too_far'), 'error')
        return
    end
    
    local plate = GetVehicleNumberPlateText(vehicle)
    local vehicleProps = ESX.Game.GetVehicleProperties(vehicle)
    
    -- Speichere aktuellen Sprit-Stand (über Module)
    local fuelLevel = GetVehicleFuel(vehicle)
    vehicleProps.fuelLevel = fuelLevel
    
    -- Speichere Fahrzeug-Deformation (Schäden/Beulen) (über Module)
    local deformation = GetVehicleDeformation(vehicle)
    vehicleProps.deformation = deformation
    
    -- Prüfe ob Fahrzeug erlaubt ist
    if garageData.allowedVehicles and #garageData.allowedVehicles > 0 then
        local vehicleModel = GetDisplayNameFromVehicleModel(GetEntityModel(vehicle)):lower()
        local isAllowed = false
        
        for idx, allowedVehicle in ipairs(garageData.allowedVehicles) do
            if vehicleModel == allowedVehicle:lower() then
                isAllowed = true
                break
            end
        end
        
        if not isAllowed then
            ShowNotification(_('vehicle_not_allowed'), 'error')
            return
        end
    end
    
    -- Starte Tracking (Fahrzeug bleibt stehen und wird nach Config-Zeit automatisch eingeparkt)
    TriggerServerEvent('homelands_garage:server:startTracking', vehicleProps, garageName, plate)
end

-- ⚠️ Interaktions-Tracking wurde entfernt
-- Fahrzeuge werden nur noch getrackt, wenn der Spieler aktiv auf "Einparken" drückt
-- Das Tracking läuft dann automatisch server-seitig über homelands_garage_tracking

-- Überwache ob Spieler in ein Fahrzeug einsteigt (bricht Tracking ab)
CreateThread(function()
    local wasInVehicle = false
    
    while true do
        Wait(500) -- Prüfe alle 0.5 Sekunden
        
        local playerPed = PlayerPedId()
        local isInVehicle = IsPedInAnyVehicle(playerPed, false)
        
        -- Wenn Spieler gerade eingestiegen ist (nicht war schon drin)
        if isInVehicle and not wasInVehicle then
            local vehicle = GetVehiclePedIsIn(playerPed, false)
            
            if DoesEntityExist(vehicle) then
                local plate = GetVehicleNumberPlateText(vehicle)
                
                -- Benachrichtige Server, dass Spieler eingestiegen ist
                -- Server prüft ob Fahrzeug im Tracking ist und stoppt es
                TriggerServerEvent('homelands_garage:server:playerEnteredVehicle', plate)
            end
        end
        
        wasInVehicle = isInVehicle
    end
end)

-- Event zum Löschen von Fahrzeugen (nach Timeout)
RegisterNetEvent('homelands_garage:client:deleteVehicle')
AddEventHandler('homelands_garage:client:deleteVehicle', function(plate)
    local vehicles = ESX.Game.GetVehicles()
    
    for idx, vehicle in ipairs(vehicles) do
        if GetVehicleNumberPlateText(vehicle) == plate then
            ESX.Game.DeleteVehicle(vehicle)
            ShowNotification(_('vehicle_despawned'), 'info')
            break
        end
    end
end)

-- ShowNotification wird aus modules/client/ShowNotification.lua geladen

-- Hilfsfunktion für Tabellenlänge
function GetTableLength(t)
    local count = 0
    for _ in pairs(t) do
        count = count + 1
    end
    return count
end

-- ===================================
-- NPC-VERWALTUNG
-- ===================================

-- Spawne NPC für eine Garage
function SpawnNPCForGarage(garageName, garageData)
    -- Hole NPC-Konfiguration (Garage-spezifisch oder Standard)
    local npcConfig = garageData.npc or Config.DefaultNPC
    
    -- Prüfe ob NPC aktiviert ist
    if not npcConfig or not npcConfig.enabled then
        return
    end
    
    -- Berechne NPC-Position und Heading
    local npcCoords
    local npcHeading
    if npcConfig.extraCoords then
        -- Verwende Extra-Koordinate (absolute Position) falls vorhanden
        -- Reduziere Z-Koordinate um 1, damit NPC auf dem Boden steht
        if type(npcConfig.extraCoords) == 'table' and npcConfig.extraCoords.coords then
            -- Neue Struktur: extraCoords = {coords = vector3(...), heading = ...}
            npcCoords = vector3(
                npcConfig.extraCoords.coords.x,
                npcConfig.extraCoords.coords.y,
                npcConfig.extraCoords.coords.z - 1.0
            )
            npcHeading = npcConfig.extraCoords.heading or npcConfig.heading or 0.0
        else
            -- Alte Struktur: extraCoords = vector3(...) (für Kompatibilität)
            npcCoords = vector3(
                npcConfig.extraCoords.x,
                npcConfig.extraCoords.y,
                npcConfig.extraCoords.z - 1.0
            )
            npcHeading = npcConfig.heading or 0.0
        end
    else
        -- Verwende normale Koordinate (Garage-Position + Offset)
        -- Reduziere Z-Koordinate um 1, damit NPC auf dem Boden steht
        npcCoords = vector3(
            garageData.coords.x + (npcConfig.coords and npcConfig.coords.x or 0.0),
            garageData.coords.y + (npcConfig.coords and npcConfig.coords.y or 0.0),
            garageData.coords.z + (npcConfig.coords and npcConfig.coords.z or 0.0) - 1.0
        )
        npcHeading = npcConfig.heading or 0.0
    end
    
    -- Lade NPC-Modell
    local modelHash = GetHashKey(npcConfig.model)
    
    RequestModel(modelHash)
    while not HasModelLoaded(modelHash) do
        Wait(100)
    end
    
    -- Spawne NPC
    local npc = CreatePed(4, modelHash, npcCoords.x, npcCoords.y, npcCoords.z, npcHeading, false, true)
    
    if DoesEntityExist(npc) then
        -- Setze NPC-Eigenschaften
        SetEntityAsMissionEntity(npc, true, true)
        SetPedFleeAttributes(npc, 0, false)
        SetPedCombatAttributes(npc, 17, true)
        
        if npcConfig.frozen then
            FreezeEntityPosition(npc, true)
        end
        
        if npcConfig.invincible then
            SetEntityInvincible(npc, true)
        end
        
        if npcConfig.blockevents then
            SetBlockingOfNonTemporaryEvents(npc, true)
        end
        
        -- Setze optionales Szenario
        if npcConfig.scenario then
            TaskStartScenarioInPlace(npc, npcConfig.scenario, 0, true)
        end
        
        -- Prüfe ob Spieler Zugriff auf Garage hat
        if HasAccessToGarage(garageData) then
            -- Kopple OX_Target direkt an den NPC
            exports.ox_target:addLocalEntity(npc, {
                {
                    name = 'garage_' .. garageName,
                    icon = 'fas fa-warehouse',
                    label = _('open_garage'),
                    onSelect = function()
                        OpenGarageMenu(garageName, garageData)
                    end,
                    canInteract = function()
                        return HasAccessToGarage(garageData)
                    end
                }
            })
        end
        
        -- Speichere NPC
        spawnedNPCs[garageName] = npc
        
        SetModelAsNoLongerNeeded(modelHash)
    end
end

-- Entferne NPC für eine Garage
function RemoveNPCForGarage(garageName)
    if spawnedNPCs[garageName] and DoesEntityExist(spawnedNPCs[garageName]) then
        local npc = spawnedNPCs[garageName]
        -- Entferne OX_Target vom NPC
        exports.ox_target:removeLocalEntity(npc)
        -- Lösche NPC
        DeleteEntity(npc)
        spawnedNPCs[garageName] = nil
    end
end

-- Entferne alle NPCs
function RemoveAllNPCs()
    for garageName, npc in pairs(spawnedNPCs) do
        if DoesEntityExist(npc) then
            -- Entferne OX_Target vom NPC
            exports.ox_target:removeLocalEntity(npc)
            -- Lösche NPC
            DeleteEntity(npc)
        end
    end
    spawnedNPCs = {}
end

-- Debug-Command für aktuelle Position
RegisterCommand('getcoords', function()
    local playerPed = PlayerPedId()
    local coords = GetEntityCoords(playerPed)
    local heading = GetEntityHeading(playerPed)
    
    DebugPrint('Coords: vector3(' .. coords.x .. ', ' .. coords.y .. ', ' .. coords.z .. ')')
    DebugPrint('Heading: ' .. heading)
    
    ShowNotification(_('coords_printed'), 'info')
end)

DebugPrint('[Homelands Garage] Client-Script erfolgreich geladen')

