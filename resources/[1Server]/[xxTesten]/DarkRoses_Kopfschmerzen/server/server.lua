ESX = exports['es_extended']:getSharedObject()

-- Funktion zum Debuggen
local function DebugPrint(message)
    if Config.Debug then
        print('[DarkRoses_Kopfschmerzen] ' .. message)
    end
end

-- Funktion zum Bereinigen alter Einträge
local function CleanupOldEntries()
    -- Bereinige alte Spieler-Einträge
    MySQL.query('DELETE FROM crash_recovery_players WHERE last_update < DATE_SUB(NOW(), INTERVAL ? MINUTE)', {
        Config.CleanupTime
    }, function(result)
        if result then
            DebugPrint('Alte Spieler-Einträge wurden bereinigt')
        end
    end)
    
    -- Bereinige alte Fahrzeug-Einträge
    MySQL.query('DELETE FROM crash_recovery_vehicles WHERE last_update < DATE_SUB(NOW(), INTERVAL ? MINUTE)', {
        Config.CleanupTime
    }, function(result)
        if result then
            DebugPrint('Alte Fahrzeug-Einträge wurden bereinigt')
        end
    end)
end

-- Cleanup beim Start und dann alle 10 Minuten
CreateThread(function()
    CleanupOldEntries()
    while true do
        Wait(600000) -- 10 Minuten
        CleanupOldEntries()
    end
end)

-- Event: Spieler ist in Fahrzeug eingestiegen
RegisterNetEvent('darkroses_kopfschmerzen:playerEnteredVehicle', function(vehicleData)
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)
    
    if not xPlayer then return end
    
    DebugPrint('Spieler ' .. xPlayer.getName() .. ' ist in Fahrzeug eingestiegen (Sitz: ' .. vehicleData.seatIndex .. ')')
    
    -- 1. Speichere/Update Fahrzeugposition (geteilt von allen Spielern)
    MySQL.query('SELECT * FROM crash_recovery_vehicles WHERE vehicle_plate = ?', {
        vehicleData.plate
    }, function(result)
        if result[1] then
            -- Update existierende Fahrzeugposition
            MySQL.update('UPDATE crash_recovery_vehicles SET vehicle_coords = ?, vehicle_heading = ?, last_update = NOW() WHERE vehicle_plate = ?', {
                json.encode(vehicleData.coords),
                vehicleData.heading,
                vehicleData.plate
            })
        else
            -- Neues Fahrzeug erstellen
            MySQL.insert('INSERT INTO crash_recovery_vehicles (vehicle_plate, vehicle_model, vehicle_coords, vehicle_heading) VALUES (?, ?, ?, ?)', {
                vehicleData.plate,
                vehicleData.model,
                json.encode(vehicleData.coords),
                vehicleData.heading
            })
        end
    end)
    
    -- 2. Speichere Spieler-Sitz-Zuordnung
    MySQL.query('SELECT * FROM crash_recovery_players WHERE identifier = ?', {
        xPlayer.identifier
    }, function(result)
        if result[1] then
            -- Update existierenden Spieler
            MySQL.update('UPDATE crash_recovery_players SET vehicle_plate = ?, seat_index = ?, is_in_vehicle = 1, last_update = NOW() WHERE identifier = ?', {
                vehicleData.plate,
                vehicleData.seatIndex,
                xPlayer.identifier
            })
        else
            -- Neuen Spieler-Eintrag erstellen
            MySQL.insert('INSERT INTO crash_recovery_players (identifier, vehicle_plate, seat_index, is_in_vehicle) VALUES (?, ?, ?, 1)', {
                xPlayer.identifier,
                vehicleData.plate,
                vehicleData.seatIndex
            })
        end
    end)
end)

-- Event: Fahrzeugposition aktualisieren (alle 5 Sekunden)
RegisterNetEvent('darkroses_kopfschmerzen:updateVehiclePosition', function(vehicleData)
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)
    
    if not xPlayer then return end
    
    -- Update nur die Fahrzeugposition (wird von allen Spielern geteilt)
    MySQL.update('UPDATE crash_recovery_vehicles SET vehicle_coords = ?, vehicle_heading = ?, last_update = NOW() WHERE vehicle_plate = ?', {
        json.encode(vehicleData.coords),
        vehicleData.heading,
        vehicleData.plate
    })
end)

-- Event: Spieler hat Fahrzeug verlassen
RegisterNetEvent('darkroses_kopfschmerzen:playerLeftVehicle', function(vehiclePlate)
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)
    
    if not xPlayer then return end
    
    DebugPrint('Spieler ' .. xPlayer.getName() .. ' hat Fahrzeug verlassen')
    
    -- Markiere Spieler als nicht mehr im Fahrzeug
    MySQL.update('UPDATE crash_recovery_players SET is_in_vehicle = 0 WHERE identifier = ?', {
        xPlayer.identifier
    })
    
    -- Prüfe ob noch andere Spieler im Fahrzeug sind
    if vehiclePlate then
        MySQL.query('SELECT COUNT(*) as count FROM crash_recovery_players WHERE vehicle_plate = ? AND is_in_vehicle = 1', {
            vehiclePlate
        }, function(result)
            if result[1] and result[1].count == 0 then
                -- Keine Spieler mehr im Fahrzeug, lösche Fahrzeug-Eintrag
                MySQL.query('DELETE FROM crash_recovery_vehicles WHERE vehicle_plate = ?', {
                    vehiclePlate
                })
                DebugPrint('Fahrzeug ' .. vehiclePlate .. ' aus Recovery-System entfernt (keine Spieler mehr)')
            end
        end)
    end
end)

-- Event: Spieler joined - Prüfen ob Crash Recovery nötig ist
RegisterNetEvent('darkroses_kopfschmerzen:playerReady', function()
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)
    
    if not xPlayer then 
        DebugPrint('ERROR: xPlayer ist nil in playerReady Event!')
        return 
    end
    
    DebugPrint('========================================')
    DebugPrint('CRASH RECOVERY CHECK gestartet')
    DebugPrint('Spieler: ' .. xPlayer.getName() .. ' (' .. xPlayer.identifier .. ')')
    DebugPrint('========================================')
    
    -- Prüfe ob Spieler im Fahrzeug war
    MySQL.query('SELECT * FROM crash_recovery_players WHERE identifier = ? AND is_in_vehicle = 1', {
        xPlayer.identifier
    }, function(playerResult)
        if playerResult and playerResult[1] then
            local playerData = playerResult[1]
            
            DebugPrint('✓ Spieler war im Fahrzeug: ' .. playerData.vehicle_plate .. ' (Sitz: ' .. playerData.seat_index .. ')')
            
            -- Hole Fahrzeugposition
            MySQL.query('SELECT * FROM crash_recovery_vehicles WHERE vehicle_plate = ?', {
                playerData.vehicle_plate
            }, function(vehicleResult)
                if vehicleResult and vehicleResult[1] then
                    local vehicleData = vehicleResult[1]
                    local coords = json.decode(vehicleData.vehicle_coords)
                    
                    DebugPrint('✓ Fahrzeugdaten gefunden: ' .. vehicleData.vehicle_model)
                    DebugPrint('✓ Position: X=' .. coords.x .. ' Y=' .. coords.y .. ' Z=' .. coords.z)
                    DebugPrint('→ Starte Crash Recovery für Spieler ' .. xPlayer.getName())
                    
                    -- Sende Daten an Client zum Suchen des Fahrzeugs
                    TriggerClientEvent('darkroses_kopfschmerzen:searchAndEnterVehicle', _source, {
                        plate = playerData.vehicle_plate,
                        coords = coords,
                        seatIndex = playerData.seat_index,
                        model = vehicleData.vehicle_model
                    })
                else
                    DebugPrint('✗ Fahrzeug ' .. playerData.vehicle_plate .. ' nicht mehr in Datenbank gefunden')
                    DebugPrint('→ Bereinige Spieler-Eintrag')
                    
                    -- Setze Spieler auf nicht im Fahrzeug
                    MySQL.update('UPDATE crash_recovery_players SET is_in_vehicle = 0 WHERE identifier = ?', {
                        xPlayer.identifier
                    })
                end
            end)
        else
            DebugPrint('✓ Kein Crash Recovery nötig (Spieler war nicht im Fahrzeug)')
        end
        
        DebugPrint('========================================')
    end)
end)

-- Event: Crash Recovery erfolgreich
RegisterNetEvent('darkroses_kopfschmerzen:recoverySuccess', function()
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)
    
    if not xPlayer then return end
    
    DebugPrint('Crash Recovery erfolgreich für Spieler ' .. xPlayer.getName())
end)

-- Event: Crash Recovery fehlgeschlagen
RegisterNetEvent('darkroses_kopfschmerzen:recoveryFailed', function(reason)
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)
    
    if not xPlayer then return end
    
    DebugPrint('Crash Recovery fehlgeschlagen für Spieler ' .. xPlayer.getName() .. ' - Grund: ' .. reason)
    
    -- Setze is_in_vehicle auf 0, da Recovery fehlgeschlagen ist
    MySQL.update('UPDATE crash_recovery_players SET is_in_vehicle = 0 WHERE identifier = ?', {
        xPlayer.identifier
    })
end)

-- Event: Überprüfe ob Fahrzeug einem Spieler gehört (für AdvancedParking)
RegisterNetEvent('darkroses_kopfschmerzen:checkVehicleOwnership', function(plate)
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)
    
    if not xPlayer then 
        DebugPrint('⚠ checkVehicleOwnership: xPlayer ist nil')
        return 
    end
    
    -- Bereinige das Kennzeichen (trim whitespace)
    local cleanPlate = plate:gsub("^%s*(.-)%s*$", "%1")
    
    DebugPrint('========================================')
    DebugPrint('FAHRZEUGBESITZ-PRÜFUNG gestartet')
    DebugPrint('Original Kennzeichen: [' .. plate .. ']')
    DebugPrint('Bereinigtes Kennzeichen: [' .. cleanPlate .. ']')
    DebugPrint('========================================')
    
    -- Prüfe ob Fahrzeug in owned_vehicles existiert (Case-Insensitive)
    MySQL.query('SELECT plate, owner FROM owned_vehicles WHERE TRIM(plate) = ? LIMIT 1', {
        cleanPlate
    }, function(result)
        if result then
            DebugPrint('MySQL Abfrage erfolgreich, Anzahl Ergebnisse: ' .. #result)
            
            if result[1] then
                DebugPrint('✓ Fahrzeug [' .. cleanPlate .. '] gefunden in owned_vehicles')
                DebugPrint('  - DB Kennzeichen: [' .. result[1].plate .. ']')
                DebugPrint('  - Besitzer: ' .. (result[1].owner or 'Unbekannt'))
                DebugPrint('  → AdvancedParking Update ERLAUBT')
                TriggerClientEvent('darkroses_kopfschmerzen:vehicleOwnershipResult', _source, plate, true)
            else
                DebugPrint('✗ Fahrzeug [' .. cleanPlate .. '] NICHT gefunden in owned_vehicles')
                DebugPrint('  → AdvancedParking Update VERWEIGERT')
                TriggerClientEvent('darkroses_kopfschmerzen:vehicleOwnershipResult', _source, plate, false)
            end
        else
            DebugPrint('⚠ MySQL Abfrage fehlgeschlagen oder result ist nil')
            DebugPrint('  → Sicherheitshalber AdvancedParking Update VERWEIGERT')
            TriggerClientEvent('darkroses_kopfschmerzen:vehicleOwnershipResult', _source, plate, false)
        end
        DebugPrint('========================================')
    end)
end)

DebugPrint('Server geladen')

