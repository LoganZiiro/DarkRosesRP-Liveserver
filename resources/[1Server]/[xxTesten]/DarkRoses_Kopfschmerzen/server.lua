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
    
    -- Alte Einträge bereinigen
    MySQL.Async.execute('DELETE FROM vehicle_seats WHERE last_updated < DATE_SUB(NOW(), INTERVAL 1 DAY)', {}, function(rowsChanged)
        print('Alte Einträge bereinigt: ' .. rowsChanged .. ' Zeilen gelöscht')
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
    else
        print('Fehler: Spieler nicht gefunden für source ' .. source)
    end
end)

-- Letzte Fahrzeugdaten abrufen
ESX.RegisterServerCallback('vehicle_seat_manager:getLastVehicleData', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if xPlayer then
        local identifier = xPlayer.getIdentifier()
        
        MySQL.Async.fetchAll('SELECT vehicle_id, seat_index, plate FROM vehicle_seats WHERE identifier = @identifier', {
            ['@identifier'] = identifier
        }, function(results)
            if results[1] then
                cb({
                    vehicle_id = results[1].vehicle_id,
                    seat_index = results[1].seat_index,
                    plate = results[1].plate
                })
            else
                cb(nil)
            end
        end)
    else
        cb(nil)
    end
end)