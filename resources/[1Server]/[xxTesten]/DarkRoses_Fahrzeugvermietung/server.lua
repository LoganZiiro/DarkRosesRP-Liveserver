ESX = nil
local activeRentals = {}

TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)

-- Bessere Kennzeichen-Normalisierung
function NormalizePlate(plateText)
    if not plateText then return "" end
    -- Entferne alle Leerzeichen und konvertiere zu Uppercase
    local normalized = string.upper(plateText)
    normalized = string.gsub(normalized, "%s", "")
    return normalized
end

-- Zufällige Nummernschilder für Mietfahrzeuge generieren (MV XXXX Format)
function GenerateRentalPlate()
    local numbers = "0123456789"
    local plate = Config.PlatePrefix
    
    -- Füge Zahlen hinzu ohne Leerzeichen
    for i = 1, 4 do
        local rand = math.random(#numbers)
        plate = plate .. string.sub(numbers, rand, rand)
    end
    
    return string.upper(plate)
end

-- Überprüfe ob Nummernschild bereits existiert (RAM + Datenbank + owned_vehicles)
function IsPlateAvailable(plate, callback)
    local normalizedPlate = NormalizePlate(plate)
    
    -- Prüfe erst im RAM
    for playerId, rental in pairs(activeRentals) do
        if NormalizePlate(rental.plate) == normalizedPlate then
            callback(false)
            return
        end
    end
    
    -- Prüfe in Rental-Datenbank
    MySQL.Async.fetchAll('SELECT COUNT(*) as count FROM darkroses_vehicle_rentals WHERE plate = @plate', {
        ['@plate'] = normalizedPlate
    }, function(results)
        if results[1].count > 0 then
            callback(false)
            return
        end
        
        -- Prüfe auch in owned_vehicles Tabelle
        MySQL.Async.fetchAll('SELECT COUNT(*) as count FROM owned_vehicles WHERE plate = @plate', {
            ['@plate'] = normalizedPlate
        }, function(ownedResults)
            callback(ownedResults[1].count == 0)
        end)
    end)
end

-- Generiere einzigartiges Miet-Nummernschild
function GenerateUniqueRentalPlate(callback)
    local function tryGenerate(attempts)
        if attempts > 100 then
            callback(nil) -- Fehler nach 100 Versuchen
            return
        end
        
        local plate = GenerateRentalPlate()
        IsPlateAvailable(plate, function(available)
            if available then
                callback(plate)
            else
                tryGenerate(attempts + 1)
            end
        end)
    end
    
    tryGenerate(1)
end

-- Fahrzeug in owned_vehicles Tabelle als Mietfahrzeug einfügen
function AddRentalToOwnedVehicles(xPlayer, vehicleModel, plate, callback)
    local vehicleProps = json.encode({
        model = GetHashKey(vehicleModel),
        plate = plate,
        plateIndex = 0,
        bodyHealth = 1000.0,
        engineHealth = 1000.0,
        tankHealth = 1000.0,
        fuelLevel = 100.0,
        dirtLevel = 0.0,
        color1 = 0,
        color2 = 0,
        pearlescentColor = 0,
        wheelColor = 0,
        wheels = 0,
        windowTint = 0,
        xenonColor = 255,
        customPrimaryColor = {0, 0, 0},
        customSecondaryColor = {0, 0, 0},
        smokeColor = {255, 255, 255},
        neonEnabled = {false, false, false, false},
        neonColor = {255, 0, 255},
        tyreSmokeColor = {255, 255, 255},
        modSpoilers = -1,
        modFrontBumper = -1,
        modRearBumper = -1,
        modSideSkirt = -1,
        modExhaust = -1,
        modFrame = -1,
        modGrille = -1,
        modHood = -1,
        modFender = -1,
        modRightFender = -1,
        modRoof = -1,
        modEngine = -1,
        modBrakes = -1,
        modTransmission = -1,
        modHorns = -1,
        modSuspension = -1,
        modArmor = -1,
        modTurbo = false,
        modSmokeEnabled = false,
        modXenon = false,
        extras = {},
        neonEnabled = {false, false, false, false},
        tyreBurst = {false, false, false, false, false, false}
    })
    
    MySQL.Async.execute('INSERT INTO owned_vehicles (owner, plate, vehicle, type, stored, parking) VALUES (@owner, @plate, @vehicle, @type, @stored, @parking)', {
        ['@owner'] = xPlayer.identifier,
        ['@plate'] = plate,
        ['@vehicle'] = vehicleProps,
        ['@type'] = 'rental', -- Markiere als Mietfahrzeug
        ['@stored'] = 0,
        ['@parking'] = 'rental_active'
    }, function(affectedRows)
        if Config.Debug then
            print("[ESX_RENTAL] Mietfahrzeug in owned_vehicles eingefügt: " .. plate)
        end
        if callback then callback(affectedRows > 0) end
    end)
end

-- Fahrzeug aus owned_vehicles Tabelle entfernen
function RemoveRentalFromOwnedVehicles(plate, callback)
    local normalizedPlate = NormalizePlate(plate)
    
    MySQL.Async.execute('DELETE FROM owned_vehicles WHERE plate = @plate AND type = @type', {
        ['@plate'] = normalizedPlate,
        ['@type'] = 'rental'
    }, function(affectedRows)
        if Config.Debug then
            print("[ESX_RENTAL] Mietfahrzeug aus owned_vehicles entfernt: " .. normalizedPlate .. " (Rows: " .. affectedRows .. ")")
        end
        if callback then callback(affectedRows > 0) end
    end)
end

-- Beim Resource-Start: Lade aktive Mieten aus Datenbank
Citizen.CreateThread(function()
    Citizen.Wait(5000) -- Warte bis ESX geladen ist
    LoadActiveRentalsFromDatabase()
    StartExpiryCheckTimer()
end)

-- Lade aktive Mieten aus Datenbank
function LoadActiveRentalsFromDatabase()
    MySQL.Async.fetchAll('SELECT * FROM darkroses_vehicle_rentals WHERE end_time > @currentTime', {
        ['@currentTime'] = os.time()
    }, function(results)
        local loadedCount = 0
        
        for i = 1, #results do
            local row = results[i]
            local playerId = GetPlayerFromIdentifier(row.identifier)
            
            if playerId then
                -- Spieler ist online, lade Mietdaten
                activeRentals[playerId] = {
                    shopIndex = row.shop_index,
                    vehicleIndex = row.vehicle_index,
                    plate = row.plate,
                    startTime = row.start_time,
                    endTime = row.end_time,
                    days = row.days,
                    deposit = row.deposit,
                    price = row.price,
                    paymentMethod = row.payment_method,
                    playerName = row.player_name,
                    playerIdentifier = row.identifier,
                    isSpawned = row.is_spawned == 1
                }
                loadedCount = loadedCount + 1
                
                if Config.Debug then
                    print("[ESX_RENTAL] Mietdaten für " .. row.player_name .. " geladen (" .. row.plate .. ")")
                end
            else
                -- Spieler offline - stelle sicher dass owned_vehicles Eintrag existiert
                local xOfflinePlayer = ESX.GetPlayerFromIdentifier(row.identifier)
                if xOfflinePlayer then
                    local shop = Config.Shops[row.shop_index]
                    local vehicle = shop.vehicles[row.vehicle_index]
                    
                    -- Prüfe ob owned_vehicles Eintrag existiert
                    MySQL.Async.fetchAll('SELECT COUNT(*) as count FROM owned_vehicles WHERE plate = @plate AND type = @type', {
                        ['@plate'] = row.plate,
                        ['@type'] = 'rental'
                    }, function(ownedResults)
                        if ownedResults[1].count == 0 then
                            -- Eintrag fehlt, erstelle ihn
                            AddRentalToOwnedVehicles(xOfflinePlayer, vehicle.model, row.plate)
                        end
                    end)
                end
            end
        end
        
        if Config.Debug then
            print("[ESX_RENTAL] " .. loadedCount .. " aktive Mieten aus Datenbank geladen")
        end
    end)
end

-- Hilfsfunktion: Spieler ID von Identifier
function GetPlayerFromIdentifier(identifier)
    local players = ESX.GetPlayers()
    for i = 1, #players do
        local xPlayer = ESX.GetPlayerFromId(players[i])
        if xPlayer and xPlayer.identifier == identifier then
            return players[i]
        end
    end
    return nil
end

-- Speichere Mietdaten in Datenbank
function SaveRentalToDatabase(source, rental)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end
    
    local shop = Config.Shops[rental.shopIndex]
    local vehicle = shop.vehicles[rental.vehicleIndex]
    
    MySQL.Async.execute('INSERT INTO darkroses_vehicle_rentals (identifier, player_name, shop_index, vehicle_index, vehicle_model, vehicle_name, plate, start_time, end_time, days, price, deposit, payment_method, is_spawned) VALUES (@identifier, @player_name, @shop_index, @vehicle_index, @vehicle_model, @vehicle_name, @plate, @start_time, @end_time, @days, @price, @deposit, @payment_method, @is_spawned)', {
        ['@identifier'] = xPlayer.identifier,
        ['@player_name'] = xPlayer.getName(),
        ['@shop_index'] = rental.shopIndex,
        ['@vehicle_index'] = rental.vehicleIndex,
        ['@vehicle_model'] = vehicle.model,
        ['@vehicle_name'] = vehicle.name,
        ['@plate'] = rental.plate,
        ['@start_time'] = rental.startTime,
        ['@end_time'] = rental.endTime,
        ['@days'] = rental.days,
        ['@price'] = rental.price,
        ['@deposit'] = rental.deposit,
        ['@payment_method'] = rental.paymentMethod,
        ['@is_spawned'] = rental.isSpawned and 1 or 0
    }, function(affectedRows)
        if Config.Debug then
            print("[ESX_RENTAL] Mietdaten in Datenbank gespeichert für " .. xPlayer.getName())
        end
    end)
end

-- Update Spawn-Status in Datenbank
function UpdateSpawnStatusInDatabase(identifier, isSpawned)
    MySQL.Async.execute('UPDATE darkroses_vehicle_rentals SET is_spawned = @is_spawned WHERE identifier = @identifier', {
        ['@identifier'] = identifier,
        ['@is_spawned'] = isSpawned and 1 or 0
    })
end

-- Entferne Mietdaten aus Datenbank und owned_vehicles
function RemoveRentalFromDatabase(identifier, plate)
    MySQL.Async.execute('DELETE FROM darkroses_vehicle_rentals WHERE identifier = @identifier', {
        ['@identifier'] = identifier
    }, function(affectedRows)
        if Config.Debug then
            print("[ESX_RENTAL] Mietdaten aus Datenbank entfernt für Identifier: " .. identifier)
        end
        
        -- Auch aus owned_vehicles entfernen
        if plate then
            RemoveRentalFromOwnedVehicles(plate)
        end
    end)
end

-- Bereinige abgelaufene Mieten aus Datenbank und owned_vehicles
function CleanupExpiredRentals()
    -- Hole zuerst die Kennzeichen der abgelaufenen Mieten
    MySQL.Async.fetchAll('SELECT plate FROM darkroses_vehicle_rentals WHERE end_time < @currentTime', {
        ['@currentTime'] = os.time()
    }, function(expiredPlates)
        if #expiredPlates > 0 then
            -- Entferne aus owned_vehicles
            for i = 1, #expiredPlates do
                RemoveRentalFromOwnedVehicles(expiredPlates[i].plate)
            end
            
            -- Entferne aus rental Tabelle
            MySQL.Async.execute('DELETE FROM darkroses_vehicle_rentals WHERE end_time < @currentTime', {
                ['@currentTime'] = os.time()
            }, function(affectedRows)
                if affectedRows > 0 and Config.Debug then
                    print("[ESX_RENTAL] " .. affectedRows .. " abgelaufene Mieten aus Datenbank bereinigt")
                end
            end)
        end
    end)
end

-- Timer für regelmäßige Bereinigung
function StartExpiryCheckTimer()
    Citizen.CreateThread(function()
        while true do
            Citizen.Wait(300000) -- Alle 5 Minuten
            
            -- Bereinige abgelaufene Mieten aus Datenbank
            CleanupExpiredRentals()
            
            -- Prüfe aktive Mieten auf Ablauf
            for playerId, rental in pairs(activeRentals) do
                if os.time() > rental.endTime then
                    -- Mietzeit abgelaufen
                    local xPlayer = ESX.GetPlayerFromId(playerId)
                    if xPlayer then
                        TriggerClientEvent('esx_rental:rentalExpired', playerId, rental)
                        
                        -- DarkRoses_Schlusselsystem Schlüssel entfernen
                        if GetResourceState("DarkRoses_Schlusselsystem") == "started" then
                            exports["DarkRoses_Schlusselsystem"]:RemoveKey(playerId, rental.plate)
                        end
                    end
                    
                    -- Aus RAM, Datenbank und owned_vehicles entfernen
                    RemoveRentalFromDatabase(rental.playerIdentifier, rental.plate)
                    activeRentals[playerId] = nil
                    
                    if Config.Debug then
                        print("[ESX_RENTAL] Abgelaufene Miete bereinigt: " .. rental.playerName .. " (" .. rental.plate .. ")")
                    end
                end
            end
        end
    end)
end

-- Player Loaded Event - Lade Mietdaten wenn Spieler beitritt
AddEventHandler('esx:playerLoaded', function(playerId, xPlayer)
    Citizen.Wait(2000) -- Kurz warten bis Spieler vollständig geladen
    
    -- Prüfe ob Spieler eine aktive Miete hat
    MySQL.Async.fetchAll('SELECT * FROM darkroses_vehicle_rentals WHERE identifier = @identifier AND end_time > @currentTime', {
        ['@identifier'] = xPlayer.identifier,
        ['@currentTime'] = os.time()
    }, function(results)
        if #results > 0 then
            local row = results[1]
            
            -- Lade Mietdaten in RAM
            activeRentals[playerId] = {
                shopIndex = row.shop_index,
                vehicleIndex = row.vehicle_index,
                plate = row.plate,
                startTime = row.start_time,
                endTime = row.end_time,
                days = row.days,
                deposit = row.deposit,
                price = row.price,
                paymentMethod = row.payment_method,
                playerName = row.player_name,
                playerIdentifier = row.identifier,
                isSpawned = row.is_spawned == 1
            }
            
            -- Stelle sicher dass owned_vehicles Eintrag existiert
            local shop = Config.Shops[row.shop_index]
            local vehicle = shop.vehicles[row.vehicle_index]
            
            MySQL.Async.fetchAll('SELECT COUNT(*) as count FROM owned_vehicles WHERE plate = @plate AND type = @type', {
                ['@plate'] = row.plate,
                ['@type'] = 'rental'
            }, function(ownedResults)
                if ownedResults[1].count == 0 then
                    -- Eintrag fehlt, erstelle ihn
                    AddRentalToOwnedVehicles(xPlayer, vehicle.model, row.plate)
                end
            end)
            
            if Config.Debug then
                print("[ESX_RENTAL] Aktive Miete für " .. xPlayer.getName() .. " geladen (" .. row.plate .. ")")
            end
        end
    end)
end)

-- Rental Request Handler mit Zahlungsmethode
RegisterServerEvent('esx_rental:requestRental')
AddEventHandler('esx_rental:requestRental', function(shopIndex, vehicleIndex, days, paymentMethod)
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)
    
    if not xPlayer then return end
    
    -- Validiere Zahlungsmethode
    if paymentMethod ~= 'cash' and paymentMethod ~= 'bank' then
        TriggerClientEvent('esx_rental:rentalDenied', _source, "Ungültige Zahlungsmethode!")
        return
    end
    
    -- Überprüfe ob Spieler bereits ein Fahrzeug gemietet hat
    if activeRentals[_source] then
        TriggerClientEvent('esx_rental:rentalDenied', _source, "Du hast bereits ein Fahrzeug gemietet!")
        return
    end
    
    local shop = Config.Shops[shopIndex]
    local vehicle = shop.vehicles[vehicleIndex]
    
    if not shop or not vehicle then
        TriggerClientEvent('esx_rental:rentalDenied', _source, "Ungültiges Fahrzeug!")
        return
    end
    
    -- Überprüfe maximale Mietdauer
    if days > shop.maxRentalDays then
        TriggerClientEvent('esx_rental:rentalDenied', _source, "Maximale Mietdauer: " .. shop.maxRentalDays .. " Tage!")
        return
    end
    
    -- Führerschein überprüfen (kompatibel mit allen ESX Versionen)
    if shop.requireLicense then
        -- Direkte Datenbank-Abfrage (funktioniert mit allen ESX Versionen)
        MySQL.Async.fetchAll('SELECT * FROM user_licenses WHERE owner = @owner AND type = @type', {
            ['@owner'] = xPlayer.identifier,
            ['@type'] = shop.licenseType
        }, function(result)
            if #result == 0 then
                TriggerClientEvent('esx_rental:rentalDenied', _source, "Du benötigst einen gültigen Führerschein!")
                return
            end
            ProcessRental(_source, xPlayer, shopIndex, vehicleIndex, days, shop, vehicle, paymentMethod)
        end)
    else
        ProcessRental(_source, xPlayer, shopIndex, vehicleIndex, days, shop, vehicle, paymentMethod)
    end
end)

-- Rental Verarbeitung mit Zahlungsmethode und Datenbank-Speicherung
function ProcessRental(source, xPlayer, shopIndex, vehicleIndex, days, shop, vehicle, paymentMethod)
    local totalPrice = vehicle.price + (vehicle.dailyPrice * (days - 1))  -- Erster Tag = Grundpreis
    local totalCost = totalPrice + vehicle.deposit
    
    -- Geld überprüfen je nach Zahlungsmethode
    local hasEnoughMoney = false
    local paymentText = ""
    
    if paymentMethod == 'cash' then
        hasEnoughMoney = xPlayer.getMoney() >= totalCost
        paymentText = "Bargeld"
    elseif paymentMethod == 'bank' then
        hasEnoughMoney = xPlayer.getAccount('bank').money >= totalCost
        paymentText = "Bankkonto"
    end
    
    if not hasEnoughMoney then
        TriggerClientEvent('esx_rental:rentalDenied', source, "Du hast nicht genug Geld auf deinem " .. paymentText .. "! Benötigt: " .. Config.CurrencySymbol .. totalCost)
        return
    end
    
    -- Einzigartiges Miet-Nummernschild generieren
    GenerateUniqueRentalPlate(function(plate)
        if not plate then
            TriggerClientEvent('esx_rental:rentalDenied', source, "Fehler beim Generieren des Kennzeichens!")
            return
        end
        
        -- Geld abziehen je nach Zahlungsmethode
        if paymentMethod == 'cash' then
            xPlayer.removeMoney(totalCost)
        elseif paymentMethod == 'bank' then
            xPlayer.removeAccountMoney('bank', totalCost)
        end
        
        -- Rental erstellen
        local rentalEndTime = os.time() + (days * 86400) -- 86400 Sekunden = 1 Tag
        local rental = {
            shopIndex = shopIndex,
            vehicleIndex = vehicleIndex,
            plate = plate,
            startTime = os.time(),
            endTime = rentalEndTime,
            days = days,
            deposit = vehicle.deposit,
            price = totalPrice,
            paymentMethod = paymentMethod,
            playerName = xPlayer.getName(),
            playerIdentifier = xPlayer.identifier,
            isSpawned = true
        }
        
        -- In owned_vehicles Tabelle einfügen für Schlüsselsystem
        AddRentalToOwnedVehicles(xPlayer, vehicle.model, plate, function(success)
            if not success then
                TriggerClientEvent('esx_rental:rentalDenied', source, "Fehler beim Erstellen des Fahrzeugeintrags!")
                -- Geld zurückgeben bei Fehler
                if paymentMethod == 'cash' then
                    xPlayer.addMoney(totalCost)
                elseif paymentMethod == 'bank' then
                    xPlayer.addAccountMoney('bank', totalCost)
                end
                return
            end
            
            -- In RAM speichern
            activeRentals[source] = rental
            
            -- In Datenbank speichern
            SaveRentalToDatabase(source, rental)
            
            -- Client benachrichtigen
            TriggerClientEvent('esx_rental:rentalApproved', source, shopIndex, vehicleIndex, plate, days, paymentMethod)
            
            -- DarkRoses_Schlusselsystem Export - Schlüssel hinzufügen
            if GetResourceState("DarkRoses_Schlusselsystem") == "started" then
                Citizen.Wait(500) -- Kurz warten damit owned_vehicles Eintrag verfügbar ist
                local keySuccess = exports["DarkRoses_Schlusselsystem"]:AddKey(source, plate, 1)
                if Config.Debug then
                    print("[ESX_RENTAL] DarkRoses_Schlusselsystem AddKey result: " .. tostring(keySuccess))
                end
            end
            
            -- Log
            if Config.Debug then
                print("[ESX_RENTAL] " .. xPlayer.getName() .. " (" .. xPlayer.identifier .. ") hat ein " .. vehicle.name .. " für " .. days .. " Tage gemietet (Preis: " .. Config.CurrencySymbol .. totalPrice .. ", Kaution: " .. Config.CurrencySymbol .. vehicle.deposit .. ", Bezahlung: " .. paymentText .. ")")
            end
        end)
    end)
end

-- Fahrzeug ausparken
RegisterServerEvent('esx_rental:spawnRentedVehicle')
AddEventHandler('esx_rental:spawnRentedVehicle', function(shopIndex)
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)
    
    if not xPlayer or not activeRentals[_source] then
        TriggerClientEvent('esx_rental:spawnDenied', _source, "Du hast kein gemietetes Fahrzeug!")
        return
    end
    
    local rental = activeRentals[_source]
    
    -- Überprüfe ob Mietzeit noch gültig
    if os.time() > rental.endTime then
        TriggerClientEvent('esx_rental:spawnDenied', _source, "Deine Mietzeit ist abgelaufen!")
        -- Bereinige abgelaufene Miete
        RemoveRentalFromDatabase(rental.playerIdentifier, rental.plate)
        activeRentals[_source] = nil
        return
    end
    
    -- Überprüfe ob Fahrzeug bereits ausgeparkt ist
    if rental.isSpawned then
        TriggerClientEvent('esx_rental:spawnDenied', _source, "Dein Fahrzeug ist bereits ausgeparkt! Du musst es erst einparken.")
        return
    end
    
    -- Fahrzeug als ausgeparkt markieren
    activeRentals[_source].isSpawned = true
    UpdateSpawnStatusInDatabase(rental.playerIdentifier, true)
    
    -- Client benachrichtigen
    TriggerClientEvent('esx_rental:vehicleSpawned', _source, rental.shopIndex, rental.vehicleIndex, rental.plate)
    
    if Config.Debug then
        print("[ESX_RENTAL] " .. xPlayer.getName() .. " hat sein gemietetes Fahrzeug ausgeparkt (" .. rental.plate .. ")")
    end
end)

-- Fahrzeug zurückgeben mit Rückerstattung und Datenbank-Update
RegisterServerEvent('esx_rental:returnVehicle')
AddEventHandler('esx_rental:returnVehicle', function(plate, damagePercent)
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)
    
    if not xPlayer then
        return
    end
    
    -- Normalisiere das empfangene Kennzeichen
    local normalizedPlate = NormalizePlate(plate)
    
    if Config.Debug then
        print("[DEBUG] Rückgabe-Request von " .. xPlayer.getName() .. " mit Kennzeichen: '" .. plate .. "'")
        print("[DEBUG] Normalisiertes Kennzeichen: '" .. normalizedPlate .. "'")
    end
    
    -- Überprüfe ob Spieler überhaupt eine aktive Miete hat
    if not activeRentals[_source] then
        TriggerClientEvent('esx_rental:rentalDenied', _source, "Du hast kein gemietetes Fahrzeug!")
        if Config.Debug then
            print("[DEBUG] Keine aktive Miete für Spieler " .. _source)
        end
        return
    end
    
    local rental = activeRentals[_source]
    local normalizedRentalPlate = NormalizePlate(rental.plate)
    
    if Config.Debug then
        print("[DEBUG] Gespeichertes Kennzeichen in Miete: '" .. rental.plate .. "'")
        print("[DEBUG] Normalisiertes Miete-Kennzeichen: '" .. normalizedRentalPlate .. "'")
        print("[DEBUG] Vergleiche: '" .. normalizedPlate .. "' vs '" .. normalizedRentalPlate .. "'")
    end
    
    -- Überprüfe ob es das richtige Fahrzeug ist (normalisiert)
    if normalizedRentalPlate ~= normalizedPlate then
        TriggerClientEvent('esx_rental:rentalDenied', _source, "Das ist nicht dein gemietetes Fahrzeug! (Erwartet: " .. rental.plate .. ", Erhalten: " .. plate .. ")")
        if Config.Debug then
            print("[DEBUG] Kennzeichen stimmt nicht überein! Erwartet: '" .. normalizedRentalPlate .. "', Erhalten: '" .. normalizedPlate .. "'")
        end
        return
    end
    
    local shop = Config.Shops[rental.shopIndex]
    local vehicle = shop.vehicles[rental.vehicleIndex]
    
    -- Schaden berechnen und von Kaution abziehen
    local damageDeduction = math.floor((damagePercent / 100) * rental.deposit)
    local refund = rental.deposit - damageDeduction
    
    -- Rückerstattung je nach ursprünglicher Zahlungsmethode
    if refund > 0 then
        if rental.paymentMethod == 'cash' then
            xPlayer.addMoney(refund)
        elseif rental.paymentMethod == 'bank' then
            xPlayer.addAccountMoney('bank', refund)
        end
    end
    
    -- DarkRoses_Schlusselsystem Export - Schlüssel entfernen
    if GetResourceState("DarkRoses_Schlusselsystem") == "started" then
        local keySuccess = exports["DarkRoses_Schlusselsystem"]:RemoveTempKey(_source, rental.plate)
        if Config.Debug then
            print("[ESX_RENTAL] DarkRoses_Schlusselsystem RemoveTempKey result: " .. tostring(keySuccess))
        end
    end
    
    -- Aus RAM, Datenbank und owned_vehicles entfernen
    RemoveRentalFromDatabase(rental.playerIdentifier, rental.plate)
    activeRentals[_source] = nil
    
    -- Client benachrichtigen
    TriggerClientEvent('esx_rental:returnComplete', _source, damagePercent, refund)
    
    -- Log
    local paymentText = rental.paymentMethod == 'cash' and "Bargeld" or "Bankkonto"
    if Config.Debug then
        print("[ESX_RENTAL] " .. xPlayer.getName() .. " hat ein " .. vehicle.name .. " zurückgegeben. Schaden: " .. string.format("%.1f", damagePercent) .. "%, Rückerstattung: " .. Config.CurrencySymbol .. refund .. " auf " .. paymentText)
    end
end)

-- Spieler Disconnect Handler
AddEventHandler('playerDropped', function(reason)
    local _source = source
    
    if activeRentals[_source] then
        local rental = activeRentals[_source]
        
        -- DarkRoses_Schlusselsystem Export - Schlüssel entfernen bei Disconnect
        if GetResourceState("DarkRoses_Schlusselsystem") == "started" then
            local keySuccess = exports["DarkRoses_Schlusselsystem"]:RemoveTempKey(_source, rental.plate)
            if Config.Debug then
                print("[ESX_RENTAL] DarkRoses_Schlusselsystem RemoveTempKey (disconnect) result: " .. tostring(keySuccess))
                print("[ESX_RENTAL] Spieler mit aktiver Miete hat den Server verlassen. Fahrzeug als eingeparkt markiert.")
            end
        end
        
        -- Fahrzeug als eingeparkt markieren (nicht löschen!)
        UpdateSpawnStatusInDatabase(rental.playerIdentifier, false)
        activeRentals[_source] = nil
    end
end)

-- ESX Callback für Rental Status
ESX.RegisterServerCallback('esx_rental:getRentalStatus', function(source, cb)
    local _source = source
    cb(activeRentals[_source])
end)

-- ESX Callback für verbleibende Zeit
ESX.RegisterServerCallback('esx_rental:getRentalTimeLeft', function(source, cb)
    local _source = source
    if activeRentals[_source] then
        local rental = activeRentals[_source]
        local timeLeft = rental.endTime - os.time()
        local hoursLeft = math.max(0, math.ceil(timeLeft / 3600))
        cb({hoursLeft = hoursLeft, timeLeft = timeLeft})
    else
        cb(nil)
    end
end)

-- ESX Callback für Ablauf-Check
ESX.RegisterServerCallback('esx_rental:checkRentalExpiry', function(source, cb)
    local _source = source
    if activeRentals[_source] then
        local rental = activeRentals[_source]
        local timeLeft = rental.endTime - os.time()
        
        if timeLeft <= 0 then
            -- Mietzeit abgelaufen
            cb({expired = true})
            -- Rental bereinigen
            if GetResourceState("DarkRoses_Schlusselsystem") == "started" then
                exports["DarkRoses_Schlusselsystem"]:RemoveTempKey(_source, rental.plate)
            end
            RemoveRentalFromDatabase(rental.playerIdentifier, rental.plate)
            activeRentals[_source] = nil
        elseif timeLeft <= Config.WarningTime / 1000 then
            -- Warnung senden
            local hoursLeft = math.ceil(timeLeft / 3600)
            cb({warning = true, hoursLeft = hoursLeft})
        else
            -- Alles in Ordnung
            cb({expired = false, warning = false})
        end
    else
        cb(nil)
    end
end)

-- Admin Commands
ESX.RegisterCommand('clearrentals', 'admin', function(xPlayer, args, showError)
    local count = 0
    local platesToRemove = {}
    
    for playerId, rental in pairs(activeRentals) do
        count = count + 1
        table.insert(platesToRemove, rental.plate)
        
        -- DarkRoses_Schlusselsystem Export - Schlüssel entfernen vor Bereinigung
        if GetResourceState("DarkRoses_Schlusselsystem") == "started" then
            local keySuccess = exports["DarkRoses_Schlusselsystem"]:RemoveKey(playerId, rental.plate)
            if Config.Debug then
                print("[ESX_RENTAL] DarkRoses_Schlusselsystem RemoveTempKey (admin clear) result: " .. tostring(keySuccess))
            end
        end
        
        TriggerClientEvent('esx_rental:rentalExpired', playerId, rental)
    end
    
    -- Alle Mieten aus RAM löschen
    activeRentals = {}
    
    -- Alle Mieten aus Datenbank löschen
    MySQL.Async.execute('DELETE FROM darkroses_vehicle_rentals', {}, function(affectedRows)
        if Config.Debug then
            print("[ESX_RENTAL] " .. affectedRows .. " Mieten aus Datenbank gelöscht")
        end
    end)
    
    -- Alle Mietfahrzeuge aus owned_vehicles entfernen
    for i = 1, #platesToRemove do
        RemoveRentalFromOwnedVehicles(platesToRemove[i])
    end
    
    TriggerClientEvent('DarkRoses_Notify:Notify', xPlayer.source, "Admin", "Alle Fahrzeugmieten wurden bereinigt. (" .. count .. " Mieten)", "success", 4000, "fa-broom", "chime.ogg")
end, false, {help = 'Bereinigt alle aktiven Fahrzeugmieten'})

ESX.RegisterCommand('forcereturn', 'admin', function(xPlayer, args, showError)
    local targetId = tonumber(args.playerId)
    
    if not targetId then
        TriggerClientEvent('DarkRoses_Notify:Notify', xPlayer.source, "Admin", "Verwendung: /forcereturn [Spieler ID]", "error", 4000, "fa-info", "error.ogg")
        return
    end
    
    if activeRentals[targetId] then
        local rental = activeRentals[targetId]
        local shop = Config.Shops[rental.shopIndex]
        local vehicle = shop.vehicles[rental.vehicleIndex]
        
        -- DarkRoses_Schlusselsystem Export - Schlüssel entfernen vor Force Return
        if GetResourceState("DarkRoses_Schlusselsystem") == "started" then
            local keySuccess = exports["DarkRoses_Schlusselsystem"]:RemoveTempKey(targetId, rental.plate)
            if Config.Debug then
                print("[ESX_RENTAL] DarkRoses_Schlusselsystem RemoveTempKey (force return) result: " .. tostring(keySuccess))
            end
        end
        
        TriggerClientEvent('esx_rental:rentalExpired', targetId, rental)
        RemoveRentalFromDatabase(rental.playerIdentifier, rental.plate)
        activeRentals[targetId] = nil
        
        TriggerClientEvent('DarkRoses_Notify:Notify', xPlayer.source, "Admin", "Fahrzeugmiete von Spieler " .. targetId .. " wurde beendet.", "success", 4000, "fa-check", "chime.ogg")
        print("[ESX_RENTAL] Admin " .. xPlayer.getName() .. " hat die Miete von Spieler " .. targetId .. " (" .. vehicle.name .. ") beendet.")
    else
        TriggerClientEvent('DarkRoses_Notify:Notify', xPlayer.source, "Admin", "Dieser Spieler hat keine aktive Fahrzeugmiete.", "warning", 4000, "fa-info", "warning.ogg")
    end
end, false, {help = 'Beendet die Fahrzeugmiete eines Spielers', params = {{name = 'playerId', help = 'ID des Spielers'}}})

ESX.RegisterCommand('rentalstatus', 'admin', function(xPlayer, args, showError)
    local count = 0
    for playerId, rental in pairs(activeRentals) do
        count = count + 1
    end
    
    TriggerClientEvent('DarkRoses_Notify:Notify', xPlayer.source, "Admin", "Aktive Fahrzeugmieten: " .. count, "primary", 4000, "fa-info", "chime.ogg")
    
    for playerId, rental in pairs(activeRentals) do
        local shop = Config.Shops[rental.shopIndex]
        local vehicle = shop.vehicles[rental.vehicleIndex]
        local timeLeft = rental.endTime - os.time()
        local status = rental.isSpawned and "Ausgeparkt" or "Eingeparkt"
        local paymentText = rental.paymentMethod == 'cash' and "Bargeld" or "Bankkarte"
        
        print("Spieler ID: " .. playerId .. " | Name: " .. rental.playerName .. " | Fahrzeug: " .. vehicle.name .. " | Nummernschild: " .. rental.plate .. " | Status: " .. status .. " | Bezahlung: " .. paymentText .. " | Zeit übrig: " .. math.max(0, timeLeft) .. "s")
    end
end, false, {help = 'Zeigt alle aktiven Fahrzeugmieten an'})

-- Resource Stop Handler
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        if Config.Debug then
            print("[ESX_RENTAL] Resource wird gestoppt. Bereinige alle aktiven Mieten...")
        end
        
        -- Alle aktiven Mieten bereinigen (nur RAM, Datenbank bleibt bestehen)
        for playerId, rental in pairs(activeRentals) do
            -- DarkRoses_Schlusselsystem Export - Schlüssel entfernen bei Resource Stop
            if GetResourceState("DarkRoses_Schlusselsystem") == "started" then
                local keySuccess = exports["DarkRoses_Schlusselsystem"]:RemoveKey(playerId, rental.plate)
                if Config.Debug then
                    print("[ESX_RENTAL] DarkRoses_Schlusselsystem RemoveTempKey (resource stop) result: " .. tostring(keySuccess))
                end
            end
            
            TriggerClientEvent('esx_rental:rentalExpired', playerId, rental)
        end
        
        activeRentals = {}
    end
end)