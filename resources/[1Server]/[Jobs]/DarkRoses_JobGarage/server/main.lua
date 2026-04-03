ESX = exports['es_extended']:getSharedObject()

-- Debug-Funktion
local function DebugPrint(...)
    if Config and Config.Debug then
        print(...)
    end
end

-- Tracking für ausgeparkte Fahrzeuge
local spawnedVehicles = {}
garageCache = {} -- Global, damit admin.lua darauf zugreifen kann
blipOverrides = {} -- Blip-Daten für reine Config-Garagen (Tabelle homelands_garage_blip_overrides)

-- Lade Garagen beim Start
CreateThread(function()
    Wait(1000)
    LoadCustomGarages()
    StartVehicleTracking()
end)

-- Lade benutzerdefinierte Garagen aus der Datenbank
function LoadCustomGarages()
    MySQL.Async.fetchAll('SELECT * FROM homelands_garages', {}, function(results)
        if results then
            for _, garage in ipairs(results) do
                local coords = json.decode(garage.coords)
                local spawnPoints = json.decode(garage.spawn_points)
                local allowedJobs = garage.allowed_jobs and json.decode(garage.allowed_jobs) or {}
                local allowedVehicles = garage.allowed_vehicles and json.decode(garage.allowed_vehicles) or {}
                local npcConfig = nil
                
                -- Lade NPC-Konfiguration falls vorhanden
                if garage.npc_config and garage.npc_config ~= '' then
                    npcConfig = json.decode(garage.npc_config)
                    -- Konvertiere extraCoords zu vector3 falls vorhanden
                    if npcConfig.extraCoords and type(npcConfig.extraCoords) == 'table' then
                        if npcConfig.extraCoords.coords then
                            -- Neue Struktur: {coords = {...}, heading = ...}
                            npcConfig.extraCoords.coords = vector3(npcConfig.extraCoords.coords.x, npcConfig.extraCoords.coords.y, npcConfig.extraCoords.coords.z)
                            -- heading bleibt als Zahl
                        elseif npcConfig.extraCoords.x then
                            -- Alte Struktur: vector3 direkt
                            npcConfig.extraCoords = vector3(npcConfig.extraCoords.x, npcConfig.extraCoords.y, npcConfig.extraCoords.z)
                        end
                    end
                    -- Konvertiere coords zu vector3
                    if npcConfig.coords and type(npcConfig.coords) == 'table' then
                        npcConfig.coords = vector3(npcConfig.coords.x, npcConfig.coords.y, npcConfig.coords.z)
                    end
                end
                
                local blipRaw = nil
                if garage.blip_config and garage.blip_config ~= '' then
                    blipRaw = json.decode(garage.blip_config)
                end
                
                garageCache[garage.name] = {
                    label = garage.label,
                    coords = vector3(coords.x, coords.y, coords.z),
                    heading = garage.heading,
                    radius = garage.radius,
                    parkingTimeout = garage.parking_timeout,
                    allowedJobs = allowedJobs,
                    allowedVehicles = allowedVehicles,
                    spawnPoints = spawnPoints,
                    npc = npcConfig,
                    blip = MergeGarageBlipConfig(blipRaw)
                }
            end
            DebugPrint('[Homelands Garage] ' .. #results .. ' benutzerdefinierte Garagen geladen')
        end
        LoadBlipOverrides()
    end)
end

function LoadBlipOverrides()
    MySQL.Async.fetchAll('SELECT * FROM homelands_garage_blip_overrides', {}, function(rows)
        blipOverrides = {}
        if rows then
            for _, row in ipairs(rows) do
                blipOverrides[row.garage_name] = json.decode(row.blip_config)
            end
            DebugPrint('[Homelands Garage] ' .. #rows .. ' Blip-Overrides geladen')
        end
    end)
end

-- Starte Fahrzeug-Tracking-System
function StartVehicleTracking()
    CreateThread(function()
        while true do
            Wait(Config.CheckInterval)
            
            local currentTime = os.time()
            
            -- Prüfe alle getrackte Fahrzeuge
            MySQL.Async.fetchAll('SELECT *, UNIX_TIMESTAMP(spawn_time) as spawn_timestamp FROM homelands_garage_tracking', {}, function(vehicles)
                if vehicles then
                    for _, vehicle in ipairs(vehicles) do
                        -- Verwende UNIX_TIMESTAMP direkt von MySQL für bessere Kompatibilität
                        local spawnTime = tonumber(vehicle.spawn_timestamp)
                        
                        if not spawnTime then
                            DebugPrint('[Homelands Garage] Fehler: spawn_timestamp ist NULL für Plate: ' .. (vehicle.plate or 'unknown'))
                            DebugPrint('[Homelands Garage] Debug: spawn_time = ' .. tostring(vehicle.spawn_time))
                            goto continue
                        end
                        
                        local timeDiff = currentTime - spawnTime
                        
                        -- Debug: Zeige wie viel Zeit vergangen ist
                        local minutesElapsed = math.floor(timeDiff / 60)
                        local hoursElapsed = math.floor(timeDiff / 3600)
                        
                        -- Hole Garage-spezifischen Timeout
                        local garage = garageCache[vehicle.garage] or Config.Garages[vehicle.garage]
                        local parkingTimeout = (garage and garage.parkingTimeout) or Config.ParkingTimeout
                        
                        -- Wenn die konfigurierte Zeit seit dem Einparken vergangen ist
                        if timeDiff >= parkingTimeout then
                            DebugPrint('[Homelands Garage] Auto-Einparken: ' .. vehicle.plate .. ' (Zeit abgelaufen: ' .. hoursElapsed .. ' Stunden)')
                            AutoStoreVehicle(vehicle.plate, vehicle.owner, vehicle.garage, vehicle.vehicle_data)
                        end
                        
                        ::continue::
                    end
                end
            end)
        end
    end)
end

--- Entfernt ein Fahrzeug anhand des Kennzeichens: AdvancedParking (wenn gestartet), sonst Native DeleteEntity.
function DeleteVehicleFromAdvancedParking(plate)
    local cleanPlate = string.gsub(plate, '%s+', '')
    local allVehicles = GetAllVehicles()

    for _, vehicle in ipairs(allVehicles) do
        if DoesEntityExist(vehicle) then
            local vehiclePlate = GetVehicleNumberPlateText(vehicle)
            local cleanVehiclePlate = string.gsub(vehiclePlate, '%s+', '')

            if cleanVehiclePlate == cleanPlate then
                local removed = false
                if GetResourceState('AdvancedParking') == 'started' then
                    local ok, success = pcall(function()
                        return exports['AdvancedParking']:DeleteVehicle(vehicle, false)
                    end)
                    if ok and success then
                        DebugPrint('[Homelands Garage] Fahrzeug ' .. plate .. ' über AdvancedParking entfernt')
                        removed = true
                    elseif ok and not success then
                        DebugPrint('[Homelands Garage] AdvancedParking DeleteVehicle fehlgeschlagen, nutze Native-Fallback')
                    end
                end

                if not removed then
                    -- Kein SetEntityAsMissionEntity: auf dem FX-Server meist kein Native (nur Client).
                    if type(DeleteEntity) == 'function' then
                        local delOk, delErr = pcall(DeleteEntity, vehicle)
                        if delOk then
                            DebugPrint('[Homelands Garage] Fahrzeug ' .. plate .. ' per DeleteEntity entfernt')
                        else
                            DebugPrint('[Homelands Garage] DeleteEntity fehlgeschlagen: ' .. tostring(delErr))
                        end
                    else
                        DebugPrint('[Homelands Garage] DeleteEntity nicht verfügbar – Client-Event in AutoStoreVehicle übernimmt')
                    end
                end

                return true
            end
        end
    end

    DebugPrint('[Homelands Garage] Fahrzeug ' .. plate .. ' nicht in der Welt gefunden (möglicherweise bereits gelöscht)')
    return false
end

-- Automatisches Einparken nach Timeout
function AutoStoreVehicle(plate, owner, garage, vehicleData)
    -- Entferne Fahrzeug aus Tracking
    MySQL.Async.execute('DELETE FROM homelands_garage_tracking WHERE plate = @plate', {
        ['@plate'] = plate
    })
    
    -- Speichere Fahrzeug in Garage (state=0 = eingeparkt)
    -- Normalerweise sollte das Fahrzeug NICHT in der DB sein, da es beim Ausparken gelöscht wurde.
    -- Aber zur Sicherheit prüfen wir es trotzdem.
    MySQL.Async.fetchAll('SELECT * FROM homelands_garage_vehicles WHERE plate = @plate AND owner = @owner', {
        ['@plate'] = plate,
        ['@owner'] = owner
    }, function(results)
        if results and results[1] then
            -- Seltener Fall: Fahrzeug existiert bereits (sollte nicht passieren)
            -- Update auf state = 0 (eingeparkt)
            MySQL.Async.execute('UPDATE homelands_garage_vehicles SET state = 0, stored_time = NOW(), vehicle_data = @vehicleData, garage = @garage WHERE plate = @plate AND owner = @owner', {
                ['@plate'] = plate,
                ['@owner'] = owner,
                ['@vehicleData'] = vehicleData,
                ['@garage'] = garage
            })
            DebugPrint('[Homelands Garage] WARNUNG: Fahrzeug ' .. plate .. ' war bereits in DB (UPDATE)')
        else
            -- Normaler Fall: Erstelle neuen Eintrag
            MySQL.Async.execute('INSERT INTO homelands_garage_vehicles (owner, plate, vehicle, garage, state, stored_time, vehicle_data) VALUES (@owner, @plate, @vehicle, @garage, 0, NOW(), @vehicleData)', {
                ['@owner'] = owner,
                ['@plate'] = plate,
                ['@vehicle'] = json.decode(vehicleData).model,
                ['@garage'] = garage,
                ['@vehicleData'] = vehicleData
            })
        end
    end)
    
    -- Lösche Fahrzeug aus AdvancedParking (Server-seitig)
    DeleteVehicleFromAdvancedParking(plate)
    
    -- Lösche Fahrzeug im Spiel (Client-seitig als Fallback)
    TriggerClientEvent('homelands_garage:client:deleteVehicle', -1, plate)
    
    DebugPrint('[Homelands Garage] Fahrzeug ' .. plate .. ' automatisch eingeparkt (Timeout)')
end

-- Hole alle Garagen (Config + Custom)
ESX.RegisterServerCallback('homelands_garage:getGarages', function(source, cb)
    local allGarages = {}
    
    -- Config-Garagen (Kopie, damit Blip-Overrides die Tabelle nicht verändern)
    for name, data in pairs(Config.Garages) do
        local copy = {}
        for k, v in pairs(data) do
            copy[k] = v
        end
        copy.blip = MergeGarageBlipConfig(blipOverrides[name] or data.blip)
        allGarages[name] = copy
    end
    
    -- Custom-Garagen hinzufügen (überschreibt gleiche Namen aus Config)
    for name, data in pairs(garageCache) do
        allGarages[name] = data
    end
    
    cb(allGarages)
end)

-- Hole Fahrzeuge in einer Garage
ESX.RegisterServerCallback('homelands_garage:getVehicles', function(source, cb, garageName)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        cb({})
        return
    end

    if not PlayerHasGarageJobAccess(source, garageName) then
        cb({})
        return
    end
    
    -- Hole alle Fahrzeuge in der Garage
    MySQL.Async.fetchAll('SELECT * FROM homelands_garage_vehicles WHERE garage = @garage AND state = 0', {
        ['@garage'] = garageName
    }, function(allVehicles)
        if not allVehicles then
            cb({})
            return
        end
        
        local accessibleVehicles = {}
        
        for _, vehicle in ipairs(allVehicles) do
            local vData = vehicle.vehicle_data and json.decode(vehicle.vehicle_data) or nil
            local model = vData and vData.model
            local canUse = vehicle.owner == xPlayer.identifier or PlayerCanParkOrUnparkVehicle(source, vehicle.plate, model)
            if canUse then
                table.insert(accessibleVehicles, vehicle)
            end
        end
        
        cb(accessibleVehicles)
    end)
end)

-- Parke Fahrzeug aus
ESX.RegisterServerCallback('homelands_garage:spawnVehicle', function(source, cb, vehicleId, spawnPoint, garageName)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        cb(false)
        return
    end

    if not PlayerHasGarageJobAccess(source, garageName) then
        cb(false, nil, 'no_permission')
        return
    end
    
    -- Hole Fahrzeug aus Garage (ohne Owner-Prüfung)
    MySQL.Async.fetchAll('SELECT * FROM homelands_garage_vehicles WHERE id = @id', {
        ['@id'] = vehicleId
    }, function(results)
        if results and results[1] then
            local vehicle = results[1]

            if vehicle.garage ~= garageName then
                cb(false, nil, 'no_permission')
                return
            end

            local vData = vehicle.vehicle_data and json.decode(vehicle.vehicle_data) or nil
            local model = vData and vData.model
            if not PlayerCanParkOrUnparkVehicle(source, vehicle.plate, model) then
                cb(false, nil, 'no_key')
                return
            end
            
            -- Lösche Fahrzeug aus Garage
            MySQL.Async.execute('DELETE FROM homelands_garage_vehicles WHERE id = @id', {
                ['@id'] = vehicleId
            })
            
            -- ⚠️ WICHTIG: Kein Tracking beim Ausparken!
            -- Tracking wird erst gestartet, wenn Spieler aktiv auf "Einparken" drückt
            
            cb(true, vehicle)
        else
            cb(false)
        end
    end)
end)

-- Starte Tracking für Fahrzeug (Fahrzeug bleibt draußen)
RegisterNetEvent('homelands_garage:server:startTracking')
AddEventHandler('homelands_garage:server:startTracking', function(vehicleProps, garageName, plate)
    local _source = source  -- Speichere source für Callbacks
    local xPlayer = ESX.GetPlayerFromId(_source)
    
    if not xPlayer then
        return
    end

    local garageData = GetGarageDefinition(garageName)
    if not garageData then
        SendNotification(_source, _('no_permission'), 'error')
        return
    end

    if not PlayerHasGarageJobAccess(_source, garageName) then
        SendNotification(_source, _('no_permission'), 'error')
        return
    end
    
    local vehicleModel = vehicleProps.model
    if not vehicleModel then
        SendNotification(_source, _('invalid_vehicle_data'), 'error')
        return
    end

    if not VehicleModelAllowedInGarage(garageData, vehicleModel) then
        SendNotification(_source, _('vehicle_not_allowed'), 'error')
        return
    end

    local propsPlate = vehicleProps.plate
    if propsPlate and not PlatesMatch(propsPlate, plate) then
        SendNotification(_source, _('invalid_vehicle_data'), 'error')
        return
    end

    if not PlayerCanParkOrUnparkVehicle(_source, plate, vehicleModel) then
        SendNotification(_source, _('no_vehicle_key'), 'error')
        return
    end
    
    -- Spieler hat Zugriff → verwende ihn als Owner (er parkt das Fahrzeug ein)
    local vehicleOwner = xPlayer.identifier
    
    -- ⚠️ WICHTIG: Fahrzeug wird NICHT in homelands_garage_vehicles gespeichert!
    -- Es wird nur im Tracking gespeichert und erst nach Ablauf der Zeit
    -- automatisch in die Garage (homelands_garage_vehicles) verschoben.
    
    -- Füge zum Tracking hinzu (Fahrzeug bleibt draußen)
    MySQL.Async.execute('INSERT INTO homelands_garage_tracking (plate, owner, garage, spawn_time, last_interaction, vehicle_data) VALUES (@plate, @owner, @garage, NOW(), NOW(), @vehicleData) ON DUPLICATE KEY UPDATE last_interaction = NOW(), vehicle_data = @vehicleData', {
        ['@plate'] = plate,
        ['@owner'] = vehicleOwner,
        ['@garage'] = garageName,
        ['@vehicleData'] = json.encode(vehicleProps)
    })
    
    local parkingTimeout = (garageData and garageData.parkingTimeout) or Config.ParkingTimeout
    local hours = math.floor(parkingTimeout / 3600)
    SendNotification(_source, _('vehicle_tracking_started', hours), 'success')
end)

-- ⚠️ Update-Interaktion wurde entfernt
-- Tracking startet nur beim manuellen "Einparken"
-- Keine Aktualisierung der last_interaction mehr - Fahrzeug verschwindet nach fester Zeit

-- Stoppe Tracking wenn Spieler in Fahrzeug einsteigt
RegisterNetEvent('homelands_garage:server:playerEnteredVehicle')
AddEventHandler('homelands_garage:server:playerEnteredVehicle', function(plate)
    local _source = source
    
    -- Prüfe ob Fahrzeug im Tracking ist
    MySQL.Async.fetchAll('SELECT * FROM homelands_garage_tracking WHERE plate = @plate', {
        ['@plate'] = plate
    }, function(results)
        if results and results[1] then
            -- Fahrzeug war im Tracking - beende es
            MySQL.Async.execute('DELETE FROM homelands_garage_tracking WHERE plate = @plate', {
                ['@plate'] = plate
            })
            
            DebugPrint('[Homelands Garage] Tracking abgebrochen für ' .. plate .. ' (Spieler eingestiegen)')
            SendNotification(_source, _('tracking_cancelled'), 'info')
        end
    end)
end)

-- Prüfe Spawn-Punkt
ESX.RegisterServerCallback('homelands_garage:checkSpawnPoint', function(source, cb, coords, radius)
    local players = ESX.GetExtendedPlayers()
    local occupied = false
    
    for _, xPlayer in pairs(players) do
        local playerPed = GetPlayerPed(xPlayer.source)
        if playerPed then
            local playerCoords = GetEntityCoords(playerPed)
            local distance = #(vector3(coords.x, coords.y, coords.z) - playerCoords)
            
            if distance < radius then
                occupied = true
                break
            end
        end
    end
    
    cb(occupied)
end)

DebugPrint('[Homelands Garage] Server-Script erfolgreich geladen')

