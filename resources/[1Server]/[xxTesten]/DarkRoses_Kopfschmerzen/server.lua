-- DarkRoses Kopfschmerzen - Fahrzeug Crash System
-- Einfaches System für Fahrzeug-Wiederherstellung nach Crash

local ESX = nil

-- ESX initialisieren
TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)

-- Datenbank Setup beim Start
AddEventHandler('onResourceStart', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    
    print('[DarkRoses] Kopfschmerzen System gestartet')
    
    -- Erweiterte Tabelle für Fahrzeugdaten
    MySQL.Async.execute([[
        CREATE TABLE IF NOT EXISTS vehicle_crash_data (
            identifier VARCHAR(50) PRIMARY KEY,
            vehicle_netid INT NOT NULL,
            seat_index INT NOT NULL,
            plate VARCHAR(12),
            vehicle_model INT,
            coords_x FLOAT,
            coords_y FLOAT,
            coords_z FLOAT,
            heading FLOAT,
            last_seen TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
        )
    ]], {}, function(rowsChanged)
        print('[DarkRoses] Datenbank Setup abgeschlossen')
    end)
    
    -- Alte Einträge bereinigen (älter als 1 Stunde)
    MySQL.Async.execute('DELETE FROM vehicle_crash_data WHERE last_seen < DATE_SUB(NOW(), INTERVAL 1 HOUR)', {})
end)

-- Spieler steigt in Fahrzeug ein - Daten speichern
RegisterNetEvent('darkroses:saveVehicleData')
AddEventHandler('darkroses:saveVehicleData', function(vehicleNetId, seat, plate, vehicleModel, coords, heading)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then return end
    
    local identifier = xPlayer.getIdentifier()
    
    -- Validierung der Daten
    if not vehicleNetId or vehicleNetId == 0 then
        print('[DarkRoses] Ungültige Network ID für ' .. xPlayer.getName())
        return
    end
    
    if not plate or plate == "" then
        plate = "UNKNOWN"
    end
    
    MySQL.Async.execute([[
        REPLACE INTO vehicle_crash_data (identifier, vehicle_netid, seat_index, plate, vehicle_model, coords_x, coords_y, coords_z, heading, last_seen)
        VALUES (@identifier, @vehicle_netid, @seat_index, @plate, @vehicle_model, @coords_x, @coords_y, @coords_z, @heading, NOW())
    ]], {
        ['@identifier'] = identifier,
        ['@vehicle_netid'] = vehicleNetId,
        ['@seat_index'] = seat,
        ['@plate'] = plate,
        ['@vehicle_model'] = vehicleModel or 0,
        ['@coords_x'] = coords and coords.x or 0.0,
        ['@coords_y'] = coords and coords.y or 0.0,
        ['@coords_z'] = coords and coords.z or 0.0,
        ['@heading'] = heading or 0.0
    }, function(rowsChanged)
        if rowsChanged > 0 then
            print('[DarkRoses] Fahrzeugdaten gespeichert für ' .. xPlayer.getName() .. ' in ' .. plate .. ' (NetID: ' .. vehicleNetId .. ')')
        end
    end)
end)

-- Spieler steigt aus Fahrzeug aus - Daten löschen
RegisterNetEvent('darkroses:clearVehicleData')
AddEventHandler('darkroses:clearVehicleData', function()
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then return end
    
    local identifier = xPlayer.getIdentifier()
    
    MySQL.Async.execute('DELETE FROM vehicle_crash_data WHERE identifier = @identifier', {
        ['@identifier'] = identifier
    }, function(rowsChanged)
        if rowsChanged > 0 then
            print('[DarkRoses] Fahrzeugdaten gelöscht für ' .. xPlayer.getName())
        end
    end)
end)

-- Spieler Daten beim Reconnect abrufen
ESX.RegisterServerCallback('darkroses:getVehicleData', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        cb(nil)
        return
    end
    
    local identifier = xPlayer.getIdentifier()
    
    MySQL.Async.fetchAll('SELECT * FROM vehicle_crash_data WHERE identifier = @identifier', {
        ['@identifier'] = identifier
    }, function(results)
        if results[1] then
            cb({
                vehicle_netid = results[1].vehicle_netid,
                seat_index = results[1].seat_index,
                plate = results[1].plate,
                vehicle_model = results[1].vehicle_model,
                coords = {
                    x = results[1].coords_x,
                    y = results[1].coords_y,
                    z = results[1].coords_z
                },
                heading = results[1].heading
            })
        else
            cb(nil)
        end
    end)
end)

-- Fahrzeugdaten aktualisieren (wenn Spieler noch im Fahrzeug ist)
RegisterNetEvent('darkroses:updateVehicleData')
AddEventHandler('darkroses:updateVehicleData', function(vehicleNetId, coords, heading)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then return end
    
    local identifier = xPlayer.getIdentifier()
    
    MySQL.Async.execute([[
        UPDATE vehicle_crash_data 
        SET coords_x = @coords_x, coords_y = @coords_y, coords_z = @coords_z, heading = @heading, last_seen = NOW()
        WHERE identifier = @identifier AND vehicle_netid = @vehicle_netid
    ]], {
        ['@identifier'] = identifier,
        ['@vehicle_netid'] = vehicleNetId,
        ['@coords_x'] = coords.x,
        ['@coords_y'] = coords.y,
        ['@coords_z'] = coords.z,
        ['@heading'] = heading
    }, function(rowsChanged)
        if rowsChanged > 0 then
            print('[DarkRoses] Fahrzeugdaten aktualisiert für ' .. xPlayer.getName())
        end
    end)
end)

-- Fahrzeugdaten nach erfolgreichem Wiedereinsetzen löschen
RegisterNetEvent('darkroses:vehicleRestored')
AddEventHandler('darkroses:vehicleRestored', function()
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then return end
    
    local identifier = xPlayer.getIdentifier()
    
    MySQL.Async.execute('DELETE FROM vehicle_crash_data WHERE identifier = @identifier', {
        ['@identifier'] = identifier
    }, function(rowsChanged)
        if rowsChanged > 0 then
            print('[DarkRoses] Fahrzeugdaten nach Wiederherstellung gelöscht für ' .. xPlayer.getName())
        end
    end)
end)