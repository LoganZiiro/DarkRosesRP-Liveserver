-- DarkRoses Kopfschmerzen - Fahrzeug Crash System
-- Einfaches System für Fahrzeug-Wiederherstellung nach Crash

local ESX = nil

-- ESX initialisieren
TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)

-- Datenbank Setup beim Start
AddEventHandler('onResourceStart', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    
    print('[DarkRoses] Kopfschmerzen System gestartet')
    
    -- Erweiterte Tabelle für Fahrzeugdaten mit Spieler-Tracking
    MySQL.Async.execute([[
        CREATE TABLE IF NOT EXISTS vehicle_crash_data (
            identifier VARCHAR(50) PRIMARY KEY,
            vehicle_netid INT NOT NULL,
            seat_index INT NOT NULL,
            plate VARCHAR(12),
            vehicle_model INT,
            last_seen TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
        )
    ]], {}, function(rowsChanged)
        print('[DarkRoses] Datenbank Setup abgeschlossen')
    end)
    
    -- Tabelle für aktive Spieler in Fahrzeugen
    MySQL.Async.execute([[
        CREATE TABLE IF NOT EXISTS vehicle_players (
            identifier VARCHAR(50) PRIMARY KEY,
            vehicle_netid INT NOT NULL,
            seat_index INT NOT NULL,
            plate VARCHAR(12),
            player_name VARCHAR(100),
            last_seen TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
        )
    ]], {}, function(rowsChanged)
        print('[DarkRoses] Spieler-Tracking Setup abgeschlossen')
    end)
    
    -- Alte Einträge bereinigen (älter als 1 Stunde)
    MySQL.Async.execute('DELETE FROM vehicle_crash_data WHERE last_seen < DATE_SUB(NOW(), INTERVAL 1 HOUR)', {})
    MySQL.Async.execute('DELETE FROM vehicle_players WHERE last_seen < DATE_SUB(NOW(), INTERVAL 1 HOUR)', {})
end)

-- Spieler steigt in Fahrzeug ein - Daten speichern
RegisterNetEvent('darkroses:saveVehicleData')
AddEventHandler('darkroses:saveVehicleData', function(vehicleNetId, seat, plate, vehicleModel)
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
        REPLACE INTO vehicle_crash_data (identifier, vehicle_netid, seat_index, plate, vehicle_model, last_seen)
        VALUES (@identifier, @vehicle_netid, @seat_index, @plate, @vehicle_model, NOW())
    ]], {
        ['@identifier'] = identifier,
        ['@vehicle_netid'] = vehicleNetId,
        ['@seat_index'] = seat,
        ['@plate'] = plate,
        ['@vehicle_model'] = vehicleModel or 0
    }, function(rowsChanged)
        if rowsChanged > 0 then
            print('[DarkRoses] Fahrzeugdaten gespeichert für ' .. xPlayer.getName() .. ' in ' .. plate .. ' (NetID: ' .. vehicleNetId .. ')')
        end
    end)
    
    -- Spieler in vehicle_players Tabelle eintragen
    MySQL.Async.execute([[
        REPLACE INTO vehicle_players (identifier, vehicle_netid, seat_index, plate, player_name, last_seen)
        VALUES (@identifier, @vehicle_netid, @seat_index, @plate, @player_name, NOW())
    ]], {
        ['@identifier'] = identifier,
        ['@vehicle_netid'] = vehicleNetId,
        ['@seat_index'] = seat,
        ['@plate'] = plate,
        ['@player_name'] = xPlayer.getName()
    }, function(rowsChanged)
        if rowsChanged > 0 then
            print('[DarkRoses] Spieler-Tracking aktualisiert für ' .. xPlayer.getName())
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
    
    -- Spieler aus vehicle_players Tabelle entfernen
    MySQL.Async.execute('DELETE FROM vehicle_players WHERE identifier = @identifier', {
        ['@identifier'] = identifier
    }, function(rowsChanged)
        if rowsChanged > 0 then
            print('[DarkRoses] Spieler-Tracking gelöscht für ' .. xPlayer.getName())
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
                vehicle_model = results[1].vehicle_model
            })
        else
            cb(nil)
        end
    end)
end)

-- Fahrzeugdaten aktualisieren (wenn Spieler noch im Fahrzeug ist)
RegisterNetEvent('darkroses:updateVehicleData')
AddEventHandler('darkroses:updateVehicleData', function(vehicleNetId)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then return end
    
    local identifier = xPlayer.getIdentifier()
    
    MySQL.Async.execute([[
        UPDATE vehicle_crash_data 
        SET vehicle_netid = @vehicle_netid, last_seen = NOW()
        WHERE identifier = @identifier
    ]], {
        ['@identifier'] = identifier,
        ['@vehicle_netid'] = vehicleNetId
    }, function(rowsChanged)
        if rowsChanged > 0 then
            print('[DarkRoses] Fahrzeugdaten aktualisiert für ' .. xPlayer.getName() .. ' (NetID: ' .. vehicleNetId .. ')')
        end
    end)
    
    -- Spieler-Tracking aktualisieren
    MySQL.Async.execute([[
        UPDATE vehicle_players 
        SET vehicle_netid = @vehicle_netid, last_seen = NOW()
        WHERE identifier = @identifier
    ]], {
        ['@identifier'] = identifier,
        ['@vehicle_netid'] = vehicleNetId
    }, function(rowsChanged)
        if rowsChanged > 0 then
            print('[DarkRoses] Spieler-Tracking aktualisiert für ' .. xPlayer.getName())
        end
    end)
end)

-- Spieler finden (auch wenn nicht mehr im Fahrzeug)
ESX.RegisterServerCallback('darkroses:findPlayersInVehicle', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        cb(nil)
        return
    end
    
    local identifier = xPlayer.getIdentifier()
    
    -- Hole die Fahrzeugdaten des Spielers
    MySQL.Async.fetchAll('SELECT * FROM vehicle_crash_data WHERE identifier = @identifier', {
        ['@identifier'] = identifier
    }, function(results)
        if results[1] then
            local vehicleNetId = results[1].vehicle_netid
            local plate = results[1].plate
            
            -- Methode 1: Finde andere Spieler im gleichen Fahrzeug
            MySQL.Async.fetchAll('SELECT * FROM vehicle_players WHERE vehicle_netid = @vehicle_netid AND identifier != @identifier', {
                ['@vehicle_netid'] = vehicleNetId,
                ['@identifier'] = identifier
            }, function(players)
                if players[1] then
                    -- Finde den ersten aktiven Spieler
                    for _, playerData in ipairs(players) do
                        local targetPlayer = ESX.GetPlayerFromIdentifier(playerData.identifier)
                        if targetPlayer then
                            cb({
                                playerId = targetPlayer.source,
                                playerName = playerData.player_name,
                                vehicleNetId = vehicleNetId,
                                plate = plate
                            })
                            return
                        end
                    end
                end
                
                -- Methode 2: Suche nach Spielern mit gleichem Kennzeichen
                if plate and plate ~= "UNKNOWN" then
                    MySQL.Async.fetchAll('SELECT * FROM vehicle_players WHERE plate = @plate AND identifier != @identifier', {
                        ['@plate'] = plate,
                        ['@identifier'] = identifier
                    }, function(platePlayers)
                        if platePlayers[1] then
                            for _, playerData in ipairs(platePlayers) do
                                local targetPlayer = ESX.GetPlayerFromIdentifier(playerData.identifier)
                                if targetPlayer then
                                    cb({
                                        playerId = targetPlayer.source,
                                        playerName = playerData.player_name,
                                        vehicleNetId = playerData.vehicle_netid,
                                        plate = plate
                                    })
                                    return
                                end
                            end
                        end
                        
                        -- Methode 3: Suche nach beliebigen Spielern die kürzlich im Fahrzeug waren
                        MySQL.Async.fetchAll('SELECT * FROM vehicle_players WHERE identifier != @identifier ORDER BY last_seen DESC LIMIT 10', {
                            ['@identifier'] = identifier
                        }, function(recentPlayers)
                            if recentPlayers[1] then
                                for _, playerData in ipairs(recentPlayers) do
                                    local targetPlayer = ESX.GetPlayerFromIdentifier(playerData.identifier)
                                    if targetPlayer then
                                        cb({
                                            playerId = targetPlayer.source,
                                            playerName = playerData.player_name,
                                            vehicleNetId = playerData.vehicle_netid,
                                            plate = playerData.plate
                                        })
                                        return
                                    end
                                end
                            end
                            
                            cb(nil)
                        end)
                    end)
                else
                    -- Methode 4: Suche nach beliebigen Spielern die kürzlich im Fahrzeug waren
                    MySQL.Async.fetchAll('SELECT * FROM vehicle_players WHERE identifier != @identifier ORDER BY last_seen DESC LIMIT 10', {
                        ['@identifier'] = identifier
                    }, function(recentPlayers)
                        if recentPlayers[1] then
                            for _, playerData in ipairs(recentPlayers) do
                                local targetPlayer = ESX.GetPlayerFromIdentifier(playerData.identifier)
                                if targetPlayer then
                                    cb({
                                        playerId = targetPlayer.source,
                                        playerName = playerData.player_name,
                                        vehicleNetId = playerData.vehicle_netid,
                                        plate = playerData.plate
                                    })
                                    return
                                end
                            end
                        end
                        
                        cb(nil)
                    end)
                end
            end)
        else
            cb(nil)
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
    
    -- Spieler aus vehicle_players Tabelle entfernen
    MySQL.Async.execute('DELETE FROM vehicle_players WHERE identifier = @identifier', {
        ['@identifier'] = identifier
    }, function(rowsChanged)
        if rowsChanged > 0 then
            print('[DarkRoses] Spieler-Tracking nach Wiederherstellung gelöscht für ' .. xPlayer.getName())
        end
    end)
end)