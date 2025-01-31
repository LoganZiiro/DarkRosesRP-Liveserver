local activeCharges = {}

-- Ladezustand aus der Datenbank laden
AddEventHandler('onResourceStart', function(resource)
    if resource == GetCurrentResourceName() then
        MySQL.Async.fetchAll('SELECT * FROM vehicle_charges', {}, function(results)
            for _, row in ipairs(results) do
                activeCharges[row.plate] = row.charge
            end
        end)
    end
end)

AddEventHandler('onMySQLReady', function()
    MySQL.Async.fetchAll('SELECT * FROM vehicle_charges', {}, function(result)
        for i = 1, #result, 1 do
            activeCharges[result[i].plate] = result[i].charge
        end
    end)
end)


-- Ladezustand speichern
AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() then
        for plate, charge in pairs(activeCharges) do
            MySQL.Async.execute('REPLACE INTO vehicle_charges (plate, charge) VALUES (@plate, @charge)', {
                ['@plate'] = plate,
                ['@charge'] = charge
            })
        end
    end
end)

-- Ladeprozess starten
RegisterNetEvent('esx_charging_station:startCharge')
AddEventHandler('esx_charging_station:startCharge', function(plate, speed, currentFuel)
    local source = source

    -- Ladezustand aus der Datenbank abrufen
    MySQL.Async.fetchScalar('SELECT charge FROM vehicle_charges WHERE plate = @plate', {
        ['@plate'] = plate
    }, function(storedCharge)
        if storedCharge then
            -- Ladezustand übernehmen
            activeCharges[plate] = storedCharge
        else
            -- Neuen Ladezustand starten
            activeCharges[plate] = currentFuel
        end

        local chargeSpeed = Config.ChargeSpeed[speed]
        TriggerClientEvent('esx_charging_station:notify', source, 'Ladevorgang gestartet.')

        Citizen.CreateThread(function()
            while activeCharges[plate] < 100 do
                Citizen.Wait(chargeSpeed * 1000)

                if not activeCharges[plate] then
                    break -- Ladevorgang abgebrochen
                end

                activeCharges[plate] = math.min(activeCharges[plate] + 1, 100)

                -- Ladezustand in der Datenbank speichern
                MySQL.Async.execute('INSERT INTO vehicle_charges (plate, charge) VALUES (@plate, @charge) ON DUPLICATE KEY UPDATE charge = @charge', {
                    ['@plate'] = plate,
                    ['@charge'] = activeCharges[plate]
                })

                -- Ladezustand an den Client senden
                TriggerClientEvent('esx_charging_station:updateCharge', source, activeCharges[plate])

                if activeCharges[plate] == 100 then
                    -- Ladevorgang abgeschlossen
                    MySQL.Async.execute('DELETE FROM vehicle_charges WHERE plate = @plate', { ['@plate'] = plate })
                    TriggerClientEvent('esx_charging_station:notify', source, 'Ladevorgang abgeschlossen.')
                    activeCharges[plate] = nil
                    break
                end
            end
        end)
    end)
end)

RegisterNetEvent('esx_charging_station:cancelCharge')
AddEventHandler('esx_charging_station:cancelCharge', function(plate, currentFuel)
    if activeCharges[plate] then
        activeCharges[plate] = nil

        -- Ladezustand in der Datenbank speichern (statt löschen)
        MySQL.Async.execute('INSERT INTO vehicle_charges (plate, charge) VALUES (@plate, @charge) ON DUPLICATE KEY UPDATE charge = @charge', {
            ['@plate'] = plate,
            ['@charge'] = currentFuel
        })

        TriggerClientEvent('esx_charging_station:notify', source, 'Ladevorgang abgebrochen.')
    else
        -- Sicherstellen, dass ein unbenutzter Eintrag gelöscht wird
        MySQL.Async.execute('DELETE FROM vehicle_charges WHERE plate = @plate', { ['@plate'] = plate })
    end
end)





-- Ladezustand abrufen
RegisterNetEvent('esx_charging_station:getCharge')
AddEventHandler('esx_charging_station:getCharge', function(plate, cb)
    local source = source
    local currentCharge = activeCharges[plate] or 0
    cb(currentCharge)
end)


RegisterNetEvent('esx_charging_station:updateCharge')
AddEventHandler('esx_charging_station:updateCharge', function(newCharge)
    if charging then
        local playerPed = PlayerPedId()
        local vehicle = GetVehiclePedIsIn(playerPed, false)
        if vehicle ~= 0 then
            -- Erhöhe den Tankstand basierend auf der hinzugefügten Ladung
            local currentFuel = exports['myFuel']:GetFuel(vehicle)
            local newFuelLevel = math.min(currentFuel + (newCharge - currentCharge), 100)
            exports['myFuel']:SetFuel(vehicle, newFuelLevel)

            -- Ladezustand aktualisieren
            currentCharge = newCharge
        end
    end
end)


RegisterNetEvent('esx_charging_station:checkCharge')
AddEventHandler('esx_charging_station:checkCharge', function(plate)
    local source = source
    MySQL.Async.fetchScalar('SELECT charge FROM vehicle_charges WHERE plate = @plate', {
        ['@plate'] = plate
    }, function(charge)
        if charge then
            TriggerClientEvent('esx_charging_station:setFuel', source, charge)
        end
    end)
end)

