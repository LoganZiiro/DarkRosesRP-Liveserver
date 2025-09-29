-- Vehicle Seat Manager - Server
-- Serverseite für Datenbankoperationen

local ESX = nil

-- ESX initialisieren
TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)

-- Beim Serverstart
AddEventHandler('onResourceStart', function(resourceName)
    if (GetCurrentResourceName() ~= resourceName) then
        return
    end
    print('Vehicle Seat Manager gestartet')
    
    -- Datenbank-Setup
    MySQL.Async.execute([[
        CREATE TABLE IF NOT EXISTS vehicle_seats (
            identifier VARCHAR(50) PRIMARY KEY,
            vehicle_id INT NOT NULL,
            seat_index INT NOT NULL,
            plate VARCHAR(12) DEFAULT 'UNKNOWN',
            player_source INT,
            last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
        )
    ]], {}, function(rowsChanged)
        print('Datenbank-Setup für vehicle_seats abgeschlossen')
    end)

    MySQL.Async.execute([[
        CREATE TABLE IF NOT EXISTS vehicle_last_positions (
            identifier VARCHAR(50) PRIMARY KEY,
            vehicle_id INT NOT NULL,
            plate VARCHAR(12) DEFAULT 'UNKNOWN',
            pos_x DOUBLE NOT NULL,
            pos_y DOUBLE NOT NULL,
            pos_z DOUBLE NOT NULL,
            heading DOUBLE DEFAULT 0,
            last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
        )
    ]], {}, function(rowsChanged)
        print('Datenbank-Setup für vehicle_last_positions abgeschlossen')
    end)
    
    -- Alte Einträge bereinigen
    MySQL.Async.execute('DELETE FROM vehicle_seats WHERE last_updated < DATE_SUB(NOW(), INTERVAL 1 DAY)', {}, function(rowsChanged)
        print('Alte Einträge bereinigt: ' .. rowsChanged .. ' Zeilen gelöscht')
    end)

    MySQL.Async.execute('DELETE FROM vehicle_last_positions WHERE last_updated < DATE_SUB(NOW(), INTERVAL 1 DAY)', {}, function(rowsChanged)
        print('Alte Positionsdaten bereinigt: ' .. rowsChanged .. ' Zeilen gelöscht')
    end)
end)

-- Position speichern (mit Kennzeichen)
RegisterNetEvent('vehicle_seat_manager:savePosition')
AddEventHandler('vehicle_seat_manager:savePosition', function(vehicleNetId, seat, plate)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if xPlayer then
        local identifier = xPlayer.getIdentifier()
        local player = source
        
        print('[DEBUG] Server empfing savePosition: Spieler=' .. identifier .. ', FahrzeugID=' .. vehicleNetId .. ', Kennzeichen=' .. plate .. ', Sitz=' .. seat)
        
        -- Speichern, welcher Spieler in welchem Fahrzeug sitzt (mit Kennzeichen)
        MySQL.Async.execute([[
            REPLACE INTO vehicle_seats 
            (identifier, vehicle_id, seat_index, plate, player_source, last_updated) 
            VALUES (@identifier, @vehicle_id, @seat_index, @plate, @player_source, NOW())
        ]], {
            ['@identifier'] = identifier,
            ['@vehicle_id'] = vehicleNetId,
            ['@seat_index'] = seat,
            ['@plate'] = plate,
            ['@player_source'] = player
        }, function(rowsChanged)
            if rowsChanged > 0 then
                print('[ERFOLG] Sitzposition gespeichert für ' .. identifier .. ' in Fahrzeug ' .. plate .. ' auf Sitz ' .. seat)
            else
                print('[FEHLER] Sitzposition konnte nicht gespeichert werden für ' .. identifier)
            end
            
            -- Zur Überprüfung direkt den gespeicherten Datensatz abrufen
            MySQL.Async.fetchAll('SELECT * FROM vehicle_seats WHERE identifier = @identifier', {
                ['@identifier'] = identifier
            }, function(results)
                if results and results[1] then
                    print('[VERIFY] Gespeicherter Datensatz: ' .. json.encode(results[1]))
                else
                    print('[FEHLER] Kein Datensatz gefunden nach dem Speichern!')
                end
            end)
        end)
    else
        print('[FEHLER] Spieler nicht gefunden für source ' .. source)
    end
end)

ESX.RegisterServerCallback('vehicle_seat_manager:getLastKnownSeat', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)

    if xPlayer then
        local identifier = xPlayer.getIdentifier()

        MySQL.Async.fetchAll('SELECT seat_index FROM vehicle_seats WHERE identifier = @identifier', {
            ['@identifier'] = identifier
        }, function(results)
            if results and results[1] then
                cb(results[1].seat_index)
            else
                cb(nil)
            end
        end)
    else
        cb(nil)
    end
end)

ESX.RegisterServerCallback('vehicle_seat_manager:checkVehiclePresence', function(source, cb, plate)
    if not plate or plate == '' then
        cb(false)
        return
    end

    local normalizedPlate = string.gsub(string.lower(plate), "%s+", "")
    local found = false

    local players = ESX.GetPlayers()
    for _, playerId in ipairs(players) do
        local ped = GetPlayerPed(playerId)
        if ped and DoesEntityExist(ped) then
            local veh = GetVehiclePedIsIn(ped, false)
            if veh and veh ~= 0 then
                local vehPlate = GetVehicleNumberPlateText(veh)
                if vehPlate then
                    local normalizedVehPlate = string.gsub(string.lower(vehPlate), "%s+", "")
                    if normalizedVehPlate == normalizedPlate then
                        found = true
                        break
                    end
                end
            end
        end
    end

    cb(found)
end)

-- Fahrzeugposition speichern
RegisterNetEvent('vehicle_seat_manager:saveVehicleLocation')
AddEventHandler('vehicle_seat_manager:saveVehicleLocation', function(vehicleNetId, plate, posX, posY, posZ, heading)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)

    if xPlayer then
        local identifier = xPlayer.getIdentifier()
        local player = source

        if not plate then
            plate = 'UNKNOWN'
        end

        MySQL.Async.execute([[ 
            REPLACE INTO vehicle_last_positions
            (identifier, vehicle_id, plate, pos_x, pos_y, pos_z, heading, last_updated)
            VALUES (@identifier, @vehicle_id, @plate, @pos_x, @pos_y, @pos_z, @heading, NOW())
        ]], {
            ['@identifier'] = identifier,
            ['@vehicle_id'] = vehicleNetId or 0,
            ['@plate'] = plate,
            ['@pos_x'] = posX,
            ['@pos_y'] = posY,
            ['@pos_z'] = posZ,
            ['@heading'] = heading or 0.0
        }, function(rowsChanged)
            if rowsChanged > 0 then
                print(string.format('[ERFOLG] Fahrzeugposition gespeichert für %s (%s)', identifier, plate))
            else
                print(string.format('[FEHLER] Fahrzeugposition konnte nicht gespeichert werden für %s', identifier))
            end
        end)
    else
        print('[FEHLER] Spieler nicht gefunden für source ' .. source)
    end
end)

-- Position löschen
RegisterNetEvent('vehicle_seat_manager:removePosition')
AddEventHandler('vehicle_seat_manager:removePosition', function()
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if xPlayer then
        local identifier = xPlayer.getIdentifier()
        
        MySQL.Async.execute('DELETE FROM vehicle_seats WHERE identifier = @identifier', {
            ['@identifier'] = identifier
        }, function(rowsChanged)
            print('Sitzposition gelöscht für ' .. identifier)
        end)

        MySQL.Async.execute('DELETE FROM vehicle_last_positions WHERE identifier = @identifier', {
            ['@identifier'] = identifier
        }, function(rowsChanged)
            if rowsChanged > 0 then
                print('Fahrzeugposition gelöscht für ' .. identifier)
            end
        end)
    else
        print('Fehler: Spieler nicht gefunden für source ' .. source)
    end
end)

-- Letzte Fahrzeugdaten abrufen
ESX.RegisterServerCallback('vehicle_seat_manager:getRecoveryData', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if xPlayer then
        local identifier = xPlayer.getIdentifier()
        
        MySQL.Async.fetchAll('SELECT vehicle_id, seat_index, plate FROM vehicle_seats WHERE identifier = @identifier', {
            ['@identifier'] = identifier
        }, function(vehicleResults)
            MySQL.Async.fetchAll('SELECT vehicle_id, plate, pos_x, pos_y, pos_z, heading FROM vehicle_last_positions WHERE identifier = @identifier', {
                ['@identifier'] = identifier
            }, function(positionResults)
                local recoveryData = {
                    vehicle = nil,
                    last_position = nil
                }

                if vehicleResults and vehicleResults[1] then
                    recoveryData.vehicle = {
                        vehicle_id = vehicleResults[1].vehicle_id,
                        seat_index = vehicleResults[1].seat_index,
                        plate = vehicleResults[1].plate
                    }
                end

                if positionResults and positionResults[1] then
                    recoveryData.last_position = {
                        vehicle_id = positionResults[1].vehicle_id,
                        plate = positionResults[1].plate,
                        x = positionResults[1].pos_x,
                        y = positionResults[1].pos_y,
                        z = positionResults[1].pos_z,
                        heading = positionResults[1].heading
                    }
                end

                if recoveryData.vehicle or recoveryData.last_position then
                    cb(recoveryData)
                else
                    cb(nil)
                end
            end)
        end)
    else
        cb(nil)
    end
end)