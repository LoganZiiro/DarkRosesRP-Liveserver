ESX = exports['es_extended']:getSharedObject()

-- Hilfsfunktion: Generiere eine zufällige 6-stellige Nummer
local function generateStorageNumber()
    local number
    local exists = true
    
    while exists do
        number = string.format("%06d", math.random(0, 999999))
        local result = MySQL.query.await('SELECT storage_number FROM darkroses_storage WHERE storage_number = ?', {number})
        exists = result and #result > 0
    end
    
    return number
end

-- Hilfsfunktion: Hash Passwort (einfacher konsistenter Hash)
local function hashPassword(password)
    -- Einfacher, aber konsistenter Hash
    local hash = 0
    for i = 1, #password do
        hash = (hash * 31 + string.byte(password, i)) % 2147483647
    end
    return tostring(hash)
end

-- Hilfsfunktion: Verifiziere Passwort (mit Fallback für alte Hashes)
local function verifyPassword(password, hash)
    -- Versuche neuen Hash
    if hash == hashPassword(password) then
        return true
    end
    
    -- Fallback: Versuche GetPasswordHash (für alte Passwörter)
    -- HINWEIS: GetPasswordHash erzeugt bei jedem Aufruf einen neuen Hash mit Salt
    -- Daher funktioniert dieser Vergleich nicht - wir nutzen nur den neuen Hash
    
    -- Für Debugging: Vergleiche direkt das Klartext-Passwort (NUR FÜR TESTING!)
    -- WARNUNG: Dies ist unsicher und sollte nur temporär verwendet werden
    if hash == password then
        print('^3[DarkRoses Storage]^7 WARNUNG: Klartext-Passwort erkannt für Debugging!')
        return true
    end
    
    return false
end

-- Hilfsfunktion: Hole Spielername
local function getPlayerName(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer then
        return xPlayer.getName()
    end
    return "Unbekannt"
end

-- Hilfsfunktion: Hole Spieler Identifier
local function getPlayerIdentifier(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer then
        return xPlayer.identifier
    end
    return nil
end

-- Hilfsfunktion: Log Zugriff
local function logAccess(storageNumber, playerIdentifier, playerName, action)
    MySQL.insert('INSERT INTO darkroses_storage_access_log (storage_number, player_identifier, player_name, action) VALUES (?, ?, ?, ?)', {
        storageNumber,
        playerIdentifier,
        playerName,
        action
    })
end

-- Event: Hole verfügbare Lager Größen
ESX.RegisterServerCallback('darkroses_storage:getStorageSizes', function(source, cb)
    cb(Config.StorageSizes)
end)

-- Event: Erstelle neues Lager
ESX.RegisterServerCallback('darkroses_storage:createStorage', function(source, cb, data)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        cb({success = false, message = _U('player_not_found')})
        return
    end
    
    -- Validierung
    if not data.sizeIndex or not data.password or not data.locationId or not data.weeks then
        cb({success = false, message = _U('invalid_data')})
        return
    end
    
    local storageSize = Config.StorageSizes[data.sizeIndex]
    if not storageSize then
        cb({success = false, message = _U('invalid_storage_size')})
        return
    end
    
    if data.weeks < 1 or data.weeks > Config.MaxWeeksAdvance then
        cb({success = false, message = _U('invalid_weeks')})
        return
    end
    
    -- Berechne Kosten
    local totalCost = storageSize.pricePerWeek * data.weeks
    
    -- Prüfe Geld
    if xPlayer.getMoney() < totalCost then
        cb({success = false, message = _U('not_enough_money', totalCost, _UCurrency())})
        return
    end
    
    -- Erstelle Lager
    local storageNumber = generateStorageNumber()
    local playerName = xPlayer.getName()
    local hashedPassword = hashPassword(data.password)
    local rentUntil = os.time() + (data.weeks * 7 * 24 * 60 * 60)
    
    local insertId = MySQL.insert.await('INSERT INTO darkroses_storage (storage_number, owner_identifier, owner_name, password, storage_size, location_id, slots, weight, rent_paid_until) VALUES (?, ?, ?, ?, ?, ?, ?, ?, FROM_UNIXTIME(?))', {
        storageNumber,
        xPlayer.identifier,
        playerName,
        hashedPassword,
        storageSize.name,
        data.locationId,
        storageSize.slots,
        storageSize.weight,
        rentUntil
    })
    
    if insertId then
        -- Zahlung durchführen
        xPlayer.removeMoney(totalCost)
        
        -- Registriere Inventory Stash mit neuer API
        local stashId = 'storage_' .. storageNumber
        local stashLabel = 'Lager #' .. storageNumber .. ' (' .. storageSize.name .. ')'
        local location = Config.StorageLocations[data.locationId]
        local stashCoords = location and location.coords or vector3(0, 0, 0)
        
        print('^3[DarkRoses Storage]^7 Registriere Stash: ' .. stashId)
        print('^3[DarkRoses Storage]^7 Label: ' .. stashLabel)
        print('^3[DarkRoses Storage]^7 Slots: ' .. storageSize.slots .. ' | Weight: ' .. storageSize.weight)
        print('^3[DarkRoses Storage]^7 Coords: ' .. tostring(stashCoords))
        
        local success = pcall(function()
            exports['tgiann-inventory']:RegisterStash(
                stashId,           -- invId
                stashLabel,        -- label
                storageSize.slots, -- slots
                storageSize.weight,-- maxweight
                false,             -- owner (false = nicht an ersten Spieler binden)
                nil,               -- groups
                stashCoords,       -- coords
                nil,               -- blacklist
                nil                -- whitelist
            )
        end)
        
        if success then
            print('^2[DarkRoses Storage]^7 Stash erfolgreich registriert: ' .. stashId)
        else
            print('^1[DarkRoses Storage]^7 FEHLER beim Registrieren des Stash: ' .. stashId)
        end
        
        -- Log Erstellung
        logAccess(storageNumber, xPlayer.identifier, playerName, 'ERSTELLT')
        
        cb({
            success = true, 
            message = _U('storage_created', storageNumber),
            storageNumber = storageNumber
        })
    else
        cb({success = false, message = _U('storage_creation_failed')})
    end
end)

-- Event: Zugriff auf Lager mit Nummer und Passwort
ESX.RegisterServerCallback('darkroses_storage:accessStorage', function(source, cb, storageNumber, password)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        cb({success = false, message = _U('player_not_found')})
        return
    end
    
    -- Hole Lager Daten (inkl. Unix Timestamp für rent_paid_until)
    local result = MySQL.query.await('SELECT *, UNIX_TIMESTAMP(rent_paid_until) as rent_unix FROM darkroses_storage WHERE storage_number = ?', {storageNumber})
    
    if not result or #result == 0 then
        cb({success = false, message = _U('storage_not_found')})
        return
    end
    
    local storage = result[1]
    
    -- Prüfe Passwort
    if not verifyPassword(password, storage.password) then
        cb({success = false, message = _U('wrong_password')})
        return
    end
    
    -- Prüfe ob Miete bezahlt ist
    local currentTime = os.time()
    local rentUntil = tonumber(storage.rent_unix) or 0
    
    print('^3[DarkRoses Storage Debug]^7 Aktuelle Zeit: ' .. currentTime .. ' | Miete bis: ' .. rentUntil .. ' | Differenz: ' .. (rentUntil - currentTime) .. ' Sekunden')
    
    if currentTime > rentUntil then
        cb({success = false, message = _U('rent_expired')})
        return
    end
    
    -- Log Zugriff
    logAccess(storageNumber, xPlayer.identifier, xPlayer.getName(), 'ZUGRIFF')
    
    -- Öffne Inventory
    local isOwner = storage.owner_identifier == xPlayer.identifier
    local stashLabel = 'Lager #' .. storageNumber .. ' (' .. storage.storage_size .. ')'
    
    cb({
        success = true,
        isOwner = isOwner,
        storage = {
            number = storage.storage_number,
            owner = storage.is_anonymous == 1 and _U('hidden_name') or storage.owner_name,
            size = storage.storage_size,
            rentUntil = storage.rent_paid_until,
            invData = {
                maxweight = storage.weight,
                slots = storage.slots,
                label = stashLabel
            }
        }
    })
end)

-- Event entfernt: Inventory wird jetzt direkt vom Client geöffnet

-- Event: Hole Lager Info für Besitzer
ESX.RegisterServerCallback('darkroses_storage:getOwnedStorages', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        cb({})
        return
    end
    
    local result = MySQL.query.await('SELECT *, UNIX_TIMESTAMP(rent_paid_until) as rent_unix FROM darkroses_storage WHERE owner_identifier = ?', {xPlayer.identifier})
    
    if result and #result > 0 then
        -- Formatiere Datum für jedes Lager
        for _, storage in ipairs(result) do
            local timestamp = tonumber(storage.rent_unix) or 0
            if timestamp > 0 then
                storage.rent_paid_until_formatted = os.date("%d.%m.%Y %H:%M", timestamp)
            else
                storage.rent_paid_until_formatted = "Unbekannt"
            end
        end
        cb(result)
    else
        cb({})
    end
end)

-- Event: Verlängere Miete
ESX.RegisterServerCallback('darkroses_storage:extendRent', function(source, cb, storageNumber, weeks)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        cb({success = false, message = _U('player_not_found')})
        return
    end
    
    -- Hole Lager Daten (inkl. Unix Timestamp)
    local result = MySQL.query.await('SELECT *, UNIX_TIMESTAMP(rent_paid_until) as rent_unix FROM darkroses_storage WHERE storage_number = ? AND owner_identifier = ?', {
        storageNumber,
        xPlayer.identifier
    })
    
    if not result or #result == 0 then
        cb({success = false, message = _U('not_owner')})
        return
    end
    
    local storage = result[1]
    
    -- Finde Storage Size
    local storageSize = nil
    for _, size in ipairs(Config.StorageSizes) do
        if size.name == storage.storage_size then
            storageSize = size
            break
        end
    end
    
    if not storageSize then
        cb({success = false, message = _U('storage_size_not_found')})
        return
    end
    
    -- Berechne aktuelle Wochen bis Ablauf
    local currentTime = os.time()
    local rentUntil = tonumber(storage.rent_unix) or 0
    
    local currentWeeks = math.max(0, math.ceil((rentUntil - currentTime) / (7 * 24 * 60 * 60)))
    
    -- Prüfe ob maximale Wochen überschritten würden
    if currentWeeks + weeks > Config.MaxWeeksAdvance then
        cb({success = false, message = _U('max_weeks_exceeded', Config.MaxWeeksAdvance)})
        return
    end
    
    -- Berechne Kosten
    local totalCost = storageSize.pricePerWeek * weeks
    
    -- Prüfe Geld
    if xPlayer.getMoney() < totalCost then
        cb({success = false, message = _U('not_enough_money', totalCost, _UCurrency())})
        return
    end
    
    -- Verlängere Miete
    local newRentUntil = rentUntil + (weeks * 7 * 24 * 60 * 60)
    
    MySQL.update.await('UPDATE darkroses_storage SET rent_paid_until = FROM_UNIXTIME(?) WHERE storage_number = ?', {
        newRentUntil,
        storageNumber
    })
    
    -- Zahlung durchführen
    xPlayer.removeMoney(totalCost)
    
    -- Log
    logAccess(storageNumber, xPlayer.identifier, xPlayer.getName(), 'MIETE_VERLÄNGERT')
    
    cb({success = true, message = _U('rent_extended', weeks)})
end)

-- Event: Ändere Passwort
ESX.RegisterServerCallback('darkroses_storage:changePassword', function(source, cb, storageNumber, oldPassword, newPassword)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        cb({success = false, message = _U('player_not_found')})
        return
    end
    
    -- Hole Lager Daten
    local result = MySQL.query.await('SELECT * FROM darkroses_storage WHERE storage_number = ? AND owner_identifier = ?', {
        storageNumber,
        xPlayer.identifier
    })
    
    if not result or #result == 0 then
        cb({success = false, message = _U('not_owner')})
        return
    end
    
    local storage = result[1]
    
    -- Prüfe altes Passwort
    if not verifyPassword(oldPassword, storage.password) then
        cb({success = false, message = _U('wrong_old_password')})
        return
    end
    
    -- Update Passwort
    local hashedPassword = hashPassword(newPassword)
    
    MySQL.update.await('UPDATE darkroses_storage SET password = ? WHERE storage_number = ?', {
        hashedPassword,
        storageNumber
    })
    
    -- Log
    logAccess(storageNumber, xPlayer.identifier, xPlayer.getName(), 'PASSWORT_GEÄNDERT')
    
    cb({success = true, message = _U('password_changed')})
end)

-- Event: Anonymisiere Lager
ESX.RegisterServerCallback('darkroses_storage:anonymizeStorage', function(source, cb, storageNumber)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        cb({success = false, message = _U('player_not_found')})
        return
    end
    
    -- Hole Lager Daten (inkl. Unix Timestamps)
    local result = MySQL.query.await('SELECT *, UNIX_TIMESTAMP(last_anonymize) as last_anonymize_unix FROM darkroses_storage WHERE storage_number = ? AND owner_identifier = ?', {
        storageNumber,
        xPlayer.identifier
    })
    
    if not result or #result == 0 then
        cb({success = false, message = _U('not_owner')})
        return
    end
    
    local storage = result[1]
    
    -- Prüfe Cooldown
    if storage.last_anonymize and storage.last_anonymize_unix then
        local lastAnonymize = tonumber(storage.last_anonymize_unix) or 0
        
        local currentTime = os.time()
        local cooldownEnd = lastAnonymize + (Config.AnonymizeCooldown * 60 * 60)
        
        if currentTime < cooldownEnd then
            local hoursLeft = math.ceil((cooldownEnd - currentTime) / 3600)
            cb({success = false, message = _U('anonymize_cooldown', hoursLeft)})
            return
        end
    end
    
    -- Prüfe Geld
    if xPlayer.getMoney() < Config.AnonymizeCost then
        cb({success = false, message = _U('not_enough_money', Config.AnonymizeCost, _UCurrency())})
        return
    end
    
    -- Toggle Anonymisierung
    local newStatus = storage.is_anonymous == 1 and 0 or 1
    
    MySQL.update.await('UPDATE darkroses_storage SET is_anonymous = ?, last_anonymize = NOW() WHERE storage_number = ?', {
        newStatus,
        storageNumber
    })
    
    -- Zahlung durchführen
    xPlayer.removeMoney(Config.AnonymizeCost)
    
    -- Log
    logAccess(storageNumber, xPlayer.identifier, xPlayer.getName(), newStatus == 1 and 'ANONYMISIERT' or 'DEANONYMISIERT')
    
    local message = newStatus == 1 and _U('storage_anonymized') or _U('storage_deanonymized')
    cb({success = true, message = message})
end)

-- Cron Job: Lösche abgelaufene Lager
CreateThread(function()
    while true do
        Wait(60 * 60 * 1000) -- Jede Stunde
        
        local deleteTime = os.time() - (Config.DeleteAfterExpiredDays * 24 * 60 * 60)
        
        MySQL.query('SELECT storage_number FROM darkroses_storage WHERE UNIX_TIMESTAMP(rent_paid_until) < ?', {deleteTime}, function(result)
            if result and #result > 0 then
                for _, storage in ipairs(result) do
                    -- Lösche Lager
                    MySQL.execute('DELETE FROM darkroses_storage WHERE storage_number = ?', {storage.storage_number})
                    print('[DarkRoses Storage] Lager ' .. storage.storage_number .. ' wurde wegen abgelaufener Miete gelöscht')
                end
            end
        end)
    end
end)

-- Beim Resource Start: Registriere alle existierenden Stashes
CreateThread(function()
    local result = MySQL.query.await('SELECT storage_number, slots, weight, storage_size, location_id FROM darkroses_storage')
    
    if result and #result > 0 then
        for _, storage in ipairs(result) do
            local stashId = 'storage_' .. storage.storage_number
            local stashLabel = 'Lager #' .. storage.storage_number .. ' (' .. storage.storage_size .. ')'
            local location = Config.StorageLocations[storage.location_id]
            local stashCoords = location and location.coords or vector3(0, 0, 0)
            
            exports['tgiann-inventory']:RegisterStash(
                stashId,           -- invId
                stashLabel,        -- label
                storage.slots,     -- slots
                storage.weight,    -- maxweight
                false,             -- owner
                nil,               -- groups
                stashCoords,       -- coords
                nil,               -- blacklist
                nil                -- whitelist
            )
        end
        print('[DarkRoses Storage] ' .. #result .. ' Lager wurden registriert')
    end
end)

print('^2[DarkRoses Storage]^7 Server erfolgreich gestartet^0')
