ESX = exports['es_extended']:getSharedObject()

-- Tracking für ausgeparkte Fahrzeuge
local spawnedVehicles = {}
garageCache = {} -- Global, damit admin.lua darauf zugreifen kann

-- Lade Garagen beim Start
CreateThread(function()
    Wait(1000)
    LoadCustomGarages()
    StartVehicleTracking()
end)

-- Lade benutzerdefinierte Garagen aus der Datenbank
function LoadCustomGarages()
    MySQL.Async.fetchAll('SELECT * FROM darkroses_garages', {}, function(results)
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
                
                garageCache[garage.name] = {
                    label = garage.label,
                    coords = vector3(coords.x, coords.y, coords.z),
                    heading = garage.heading,
                    radius = garage.radius,
                    parkingTimeout = garage.parking_timeout,
                    allowedJobs = allowedJobs,
                    allowedVehicles = allowedVehicles,
                    spawnPoints = spawnPoints,
                    npc = npcConfig
                }
            end
            print('[DarkRoses Garage] ' .. #results .. ' benutzerdefinierte Garagen geladen')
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
            MySQL.Async.fetchAll('SELECT *, UNIX_TIMESTAMP(spawn_time) as spawn_timestamp FROM darkroses_garage_tracking', {}, function(vehicles)
                if vehicles then
                    for _, vehicle in ipairs(vehicles) do
                        -- Verwende UNIX_TIMESTAMP direkt von MySQL für bessere Kompatibilität
                        local spawnTime = tonumber(vehicle.spawn_timestamp)
                        
                        if not spawnTime then
                            print('[DarkRoses Garage] Fehler: spawn_timestamp ist NULL für Plate: ' .. (vehicle.plate or 'unknown'))
                            print('[DarkRoses Garage] Debug: spawn_time = ' .. tostring(vehicle.spawn_time))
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
                            print('[DarkRoses Garage] Auto-Einparken: ' .. vehicle.plate .. ' (Zeit abgelaufen: ' .. hoursElapsed .. ' Stunden)')
                            AutoStoreVehicle(vehicle.plate, vehicle.owner, vehicle.garage, vehicle.vehicle_data)
                        end
                        
                        ::continue::
                    end
                end
            end)
        end
    end)
end

-- Lösche Fahrzeug aus AdvancedParking anhand des Kennzeichens
function DeleteVehicleFromAdvancedParking(plate)
    -- Entferne Leerzeichen vom Kennzeichen für den Vergleich
    local cleanPlate = string.gsub(plate, "%s+", "")
    
    -- Durchsuche alle Fahrzeuge auf dem Server
    local allVehicles = GetAllVehicles()
    
    for _, vehicle in ipairs(allVehicles) do
        if DoesEntityExist(vehicle) then
            local vehiclePlate = GetVehicleNumberPlateText(vehicle)
            local cleanVehiclePlate = string.gsub(vehiclePlate, "%s+", "")
            
            -- Vergleiche Kennzeichen (ohne Leerzeichen)
            if cleanVehiclePlate == cleanPlate then
                -- Rufe AdvancedParking Export auf um Fahrzeug zu löschen
                local success = exports["AdvancedParking"]:DeleteVehicle(vehicle, false)
                
                if success then
                    print('[DarkRoses Garage] Fahrzeug ' .. plate .. ' erfolgreich aus AdvancedParking gelöscht')
                else
                    print('[DarkRoses Garage] Warnung: Fahrzeug ' .. plate .. ' konnte nicht aus AdvancedParking gelöscht werden')
                end
                
                return true
            end
        end
    end
    
    print('[DarkRoses Garage] Fahrzeug ' .. plate .. ' nicht in der Welt gefunden (möglicherweise bereits gelöscht)')
    return false
end

-- Automatisches Einparken nach Timeout
function AutoStoreVehicle(plate, owner, garage, vehicleData)
    -- Entferne Fahrzeug aus Tracking
    MySQL.Async.execute('DELETE FROM darkroses_garage_tracking WHERE plate = @plate', {
        ['@plate'] = plate
    })
    
    -- Speichere Fahrzeug in Garage (state=0 = eingeparkt)
    -- Normalerweise sollte das Fahrzeug NICHT in der DB sein, da es beim Ausparken gelöscht wurde.
    -- Aber zur Sicherheit prüfen wir es trotzdem.
    MySQL.Async.fetchAll('SELECT * FROM darkroses_garage_vehicles WHERE plate = @plate AND owner = @owner', {
        ['@plate'] = plate,
        ['@owner'] = owner
    }, function(results)
        if results and results[1] then
            -- Seltener Fall: Fahrzeug existiert bereits (sollte nicht passieren)
            -- Update auf state = 0 (eingeparkt)
            MySQL.Async.execute('UPDATE darkroses_garage_vehicles SET state = 0, stored_time = NOW(), vehicle_data = @vehicleData, garage = @garage WHERE plate = @plate AND owner = @owner', {
                ['@plate'] = plate,
                ['@owner'] = owner,
                ['@vehicleData'] = vehicleData,
                ['@garage'] = garage
            })
            print('[DarkRoses Garage] WARNUNG: Fahrzeug ' .. plate .. ' war bereits in DB (UPDATE)')
        else
            -- Normaler Fall: Erstelle neuen Eintrag
            MySQL.Async.execute('INSERT INTO darkroses_garage_vehicles (owner, plate, vehicle, garage, state, stored_time, vehicle_data) VALUES (@owner, @plate, @vehicle, @garage, 0, NOW(), @vehicleData)', {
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
    TriggerClientEvent('darkroses_garage:client:deleteVehicle', -1, plate)
    
    print('[DarkRoses Garage] Fahrzeug ' .. plate .. ' automatisch eingeparkt (Timeout)')
end

-- Hole alle Garagen (Config + Custom)
ESX.RegisterServerCallback('darkroses_garage:getGarages', function(source, cb)
    local allGarages = {}
    
    -- Config-Garagen hinzufügen
    for name, data in pairs(Config.Garages) do
        allGarages[name] = data
    end
    
    -- Custom-Garagen hinzufügen
    for name, data in pairs(garageCache) do
        allGarages[name] = data
    end
    
    cb(allGarages)
end)

-- Hole Fahrzeuge in einer Garage
ESX.RegisterServerCallback('darkroses_garage:getVehicles', function(source, cb, garageName)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        cb({})
        return
    end
    
    -- Hole alle Fahrzeuge in der Garage
    MySQL.Async.fetchAll('SELECT * FROM darkroses_garage_vehicles WHERE garage = @garage AND state = 0', {
        ['@garage'] = garageName
    }, function(allVehicles)
        if not allVehicles then
            cb({})
            return
        end
        
        -- Filtere Fahrzeuge: Nur die, für die Spieler Owner ist ODER einen Schlüssel hat
        local accessibleVehicles = {}
        local keys = exports["VehicleKeyChain"]:GetPlayerKeys(source)
        
        -- Erstelle eine Tabelle mit allen Plates, für die der Spieler einen Schlüssel hat
        local keyPlates = {}
        for i = 1, #keys do
            keyPlates[keys[i][1]] = true
        end
        
        for _, vehicle in ipairs(allVehicles) do
            local hasAccess = false
            
            -- Prüfe ob Spieler Owner ist
            if vehicle.owner == xPlayer.identifier then
                hasAccess = true
            -- Prüfe ob Spieler einen Schlüssel hat
            elseif keyPlates[vehicle.plate] then
                hasAccess = true
            -- Prüfe auch über VehicleKeyChain ob Owner
            else
                local isOwner = exports["VehicleKeyChain"]:IsVehicleOwnerUsingIdentifier(xPlayer.identifier, vehicle.plate)
                if isOwner then
                    hasAccess = true
                end
            end
            
            if hasAccess then
                table.insert(accessibleVehicles, vehicle)
            end
        end
        
        cb(accessibleVehicles)
    end)
end)

-- Hilfsfunktion: Prüfe ob Spieler einen Schlüssel hat oder Owner ist
function HasVehicleKey(playerId, plate)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    if not xPlayer then
        return false
    end
    
    -- 1. Prüfe ob Spieler einen Schlüssel besitzt
    local keys = exports["VehicleKeyChain"]:GetPlayerKeys(playerId)
    
    for i = 1, #keys do
        if keys[i][1] == plate then
            return true  -- Hat Schlüssel
        end
    end
    
    -- 2. Wenn kein Schlüssel, prüfe ob er der Owner ist
    local isOwner = exports["VehicleKeyChain"]:IsVehicleOwnerUsingIdentifier(xPlayer.identifier, plate)
    
    return isOwner
end

-- Parke Fahrzeug aus
ESX.RegisterServerCallback('darkroses_garage:spawnVehicle', function(source, cb, vehicleId, spawnPoint, garageName)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        cb(false)
        return
    end
    
    -- Hole Fahrzeug aus Garage (ohne Owner-Prüfung)
    MySQL.Async.fetchAll('SELECT * FROM darkroses_garage_vehicles WHERE id = @id', {
        ['@id'] = vehicleId
    }, function(results)
        if results and results[1] then
            local vehicle = results[1]
            
            -- Prüfe ob Spieler einen Schlüssel für das Fahrzeug hat ODER Owner ist
            local hasKey = HasVehicleKey(source, vehicle.plate)
            
            if not hasKey then
                cb(false, nil, 'no_key')
                return
            end
            
            -- Lösche Fahrzeug aus Garage
            MySQL.Async.execute('DELETE FROM darkroses_garage_vehicles WHERE id = @id', {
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
RegisterNetEvent('darkroses_garage:server:startTracking')
AddEventHandler('darkroses_garage:server:startTracking', function(vehicleProps, garageName, plate)
    local _source = source  -- Speichere source für Callbacks
    local xPlayer = ESX.GetPlayerFromId(_source)
    
    if not xPlayer then
        return
    end
    
    -- Hole Fahrzeugmodell (Hash als int)
    local vehicleModel = vehicleProps.model
    if not vehicleModel then
        TriggerClientEvent('darkroses_garage:client:notify', _source, _('invalid_vehicle_data'), 'error')
        return
    end
    
    -- 1. Prüfe ob Spieler KeyOwner ist
    local isKeyOwner = exports["VehicleKeyChain"]:IsKeyOwner(_source, plate, vehicleModel)
    local hasAccess = false
    
    if isKeyOwner then
        hasAccess = true
    else
        -- 2. Wenn nicht KeyOwner, prüfe ob er einen Schlüssel hat
        local keys = exports["VehicleKeyChain"]:GetPlayerKeys(_source)
        
        for i = 1, #keys do
            if keys[i][1] == plate then
                hasAccess = true
                break
            end
        end
    end
    
    if not hasAccess then
        -- Weder KeyOwner noch Schlüssel → Fehler
        TriggerClientEvent('darkroses_garage:client:notify', _source, _('no_vehicle_key'), 'error')
        return
    end
    
    -- 3. Spieler hat Zugriff → verwende ihn als Owner (er parkt das Fahrzeug ein)
    local vehicleOwner = xPlayer.identifier
    
    -- ⚠️ WICHTIG: Fahrzeug wird NICHT in darkroses_garage_vehicles gespeichert!
    -- Es wird nur im Tracking gespeichert und erst nach Ablauf der Zeit
    -- automatisch in die Garage (darkroses_garage_vehicles) verschoben.
    
    -- Füge zum Tracking hinzu (Fahrzeug bleibt draußen)
    MySQL.Async.execute('INSERT INTO darkroses_garage_tracking (plate, owner, garage, spawn_time, last_interaction, vehicle_data) VALUES (@plate, @owner, @garage, NOW(), NOW(), @vehicleData) ON DUPLICATE KEY UPDATE last_interaction = NOW(), vehicle_data = @vehicleData', {
        ['@plate'] = plate,
        ['@owner'] = vehicleOwner,
        ['@garage'] = garageName,
        ['@vehicleData'] = json.encode(vehicleProps)
    })
    
    -- Hole Garage-spezifischen Timeout für korrekte Benachrichtigung
    local garage = garageCache[garageName] or Config.Garages[garageName]
    local parkingTimeout = (garage and garage.parkingTimeout) or Config.ParkingTimeout
    local hours = math.floor(parkingTimeout / 3600)
    TriggerClientEvent('darkroses_garage:client:notify', _source, _('vehicle_tracking_started', hours), 'success')
end)

-- ⚠️ Update-Interaktion wurde entfernt
-- Tracking startet nur beim manuellen "Einparken"
-- Keine Aktualisierung der last_interaction mehr - Fahrzeug verschwindet nach fester Zeit

-- Stoppe Tracking wenn Spieler in Fahrzeug einsteigt
RegisterNetEvent('darkroses_garage:server:playerEnteredVehicle')
AddEventHandler('darkroses_garage:server:playerEnteredVehicle', function(plate)
    local _source = source
    
    -- Prüfe ob Fahrzeug im Tracking ist
    MySQL.Async.fetchAll('SELECT * FROM darkroses_garage_tracking WHERE plate = @plate', {
        ['@plate'] = plate
    }, function(results)
        if results and results[1] then
            -- Fahrzeug war im Tracking - beende es
            MySQL.Async.execute('DELETE FROM darkroses_garage_tracking WHERE plate = @plate', {
                ['@plate'] = plate
            })
            
            print('[DarkRoses Garage] Tracking abgebrochen für ' .. plate .. ' (Spieler eingestiegen)')
            TriggerClientEvent('darkroses_garage:client:notify', _source, _('tracking_cancelled'), 'info')
        end
    end)
end)

-- Prüfe Spawn-Punkt
ESX.RegisterServerCallback('darkroses_garage:checkSpawnPoint', function(source, cb, coords, radius)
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

print('[DarkRoses Garage] Server-Script erfolgreich geladen')

