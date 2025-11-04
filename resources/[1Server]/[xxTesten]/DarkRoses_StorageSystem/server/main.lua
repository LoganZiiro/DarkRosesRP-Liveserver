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

-- Hilfsfunktion: Berechne Status eines Lagers
-- Status: 'active', 'overdue', 'locked', 'inactive'
local function calculateStorageStatus(rentUntilUnix)
    local currentTime = os.time()
    local rentUntil = tonumber(rentUntilUnix) or 0
    
    if rentUntil >= currentTime then
        -- Miete ist noch bezahlt
        return 'active'
    end
    
    local expiredSeconds = currentTime - rentUntil
    local expiredDays = expiredSeconds / (24 * 60 * 60)
    
    if expiredDays < Config.OverdueDays then
        -- Unter 2 Tagen: Überfällig (kann noch zugreifen)
        return 'overdue'
    elseif expiredDays < Config.InactiveDays then
        -- Zwischen 2 und 7 Tagen: Gesperrt (kann noch bezahlen, aber nicht zugreifen)
        return 'locked'
    else
        -- Über 7 Tagen: Inaktiv (kann übertragen werden)
        return 'inactive'
    end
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
    
    -- Debug: Zeige RAW Wert
    print('^1[DarkRoses Storage Debug RAW]^7 Lager accessStorage: ' .. storageNumber .. ' | is_anonymous RAW: ' .. tostring(storage.is_anonymous) .. ' (Typ: ' .. type(storage.is_anonymous) .. ')')
    
    -- Normalisiere is_anonymous (MySQL gibt oft String zurück)
    -- WICHTIG: MySQL TINYINT(1) kann als String "1" oder "0" zurückkommen
    local rawValue = storage.is_anonymous
    if type(rawValue) == "string" then
        storage.is_anonymous = (rawValue == "1" or rawValue == "true") and 1 or 0
    elseif type(rawValue) == "boolean" then
        storage.is_anonymous = rawValue and 1 or 0
    else
        storage.is_anonymous = tonumber(rawValue) or 0
    end
    
    print('^3[DarkRoses Storage Debug]^7 Lager accessStorage: ' .. storageNumber .. ' | is_anonymous NORMALISIERT: ' .. storage.is_anonymous)
    
    -- Normalisiere is_locked (MySQL gibt oft String zurück)
    local rawLockValue = storage.is_locked
    if type(rawLockValue) == "string" then
        storage.is_locked = (rawLockValue == "1" or rawLockValue == "true") and 1 or 0
    elseif type(rawLockValue) == "boolean" then
        storage.is_locked = rawLockValue and 1 or 0
    else
        storage.is_locked = tonumber(rawLockValue) or 0
    end
    
    print('^3[DarkRoses Storage Debug]^7 Lager accessStorage: ' .. storageNumber .. ' | is_locked NORMALISIERT: ' .. storage.is_locked .. ' (Typ: ' .. type(storage.is_locked) .. ')')
    
    -- Prüfe ob Spieler einen autorisierten Job hat (einmalig für alle Prüfungen)
    local hasAuthorizedJob = false
    local playerJob = xPlayer.job.name
    for _, job in ipairs(Config.AuthorizedJobs) do
        if playerJob == job then
            hasAuthorizedJob = true
            break
        end
    end
    
    print('^3[DarkRoses Storage Debug]^7 Spieler Job: ' .. playerJob .. ' | hasAuthorizedJob: ' .. tostring(hasAuthorizedJob))
    
    -- Prüfe ob Lager gesperrt ist (nur Behörden können auf gesperrte Lager zugreifen)
    -- Extra sichere Prüfung mit tonumber() für den Fall dass die Normalisierung nicht geklappt hat
    local isLocked = tonumber(storage.is_locked) or 0
    if isLocked == 1 or storage.is_locked == 1 then
        print('^1[DarkRoses Storage Debug]^7 Lager ist GESPERRT! Prüfe Zugriff...')
        print('^1[DarkRoses Storage Debug]^7 isLocked Wert: ' .. tostring(isLocked) .. ' | storage.is_locked: ' .. tostring(storage.is_locked))
        if not hasAuthorizedJob then
            print('^1[DarkRoses Storage Debug]^7 Zugriff VERWEIGERT - Spieler hat keinen autorisierten Job')
            cb({success = false, message = _U('storage_is_locked')})
            return
        else
            print('^2[DarkRoses Storage Debug]^7 Zugriff ERLAUBT - Spieler hat autorisierten Job')
        end
    end
    
    -- Prüfe Passwort (außer bei autorisiertem Job mit leerem Passwort)
    if not (hasAuthorizedJob and password == "") and not verifyPassword(password, storage.password) then
        cb({success = false, message = _U('wrong_password')})
        return
    end
    
    -- Prüfe Status des Lagers
    local currentTime = os.time()
    local rentUntil = tonumber(storage.rent_unix) or 0
    local status = calculateStorageStatus(rentUntil)
    
    print('^3[DarkRoses Storage Debug]^7 Aktuelle Zeit: ' .. currentTime .. ' | Miete bis: ' .. rentUntil .. ' | Status: ' .. status)
    
    -- Prüfe Zugriff basierend auf Status
    if status == 'locked' then
        -- Gesperrt: Nur Besitzer kann bezahlen, Behörden können zugreifen
        if not hasAuthorizedJob and storage.owner_identifier ~= xPlayer.identifier then
            cb({success = false, message = _U('storage_locked_overdue')})
            return
        elseif storage.owner_identifier == xPlayer.identifier and not hasAuthorizedJob then
            -- Besitzer kann bezahlen, aber nicht zugreifen (außer Behörden)
            cb({success = false, message = _U('storage_locked_pay_first')})
            return
        end
    elseif status == 'inactive' then
        -- Inaktiv: Nur Transfer-Job kann zugreifen
        if xPlayer.job.name ~= Config.StorageTransferJob then
            cb({success = false, message = _U('storage_inactive')})
            return
        end
    elseif status == 'overdue' then
        -- Überfällig: Warnung, aber noch zugänglich (wird im Client angezeigt)
    end
    
    -- Log Zugriff
    local accessType = (hasAuthorizedJob and password == "") and 'BEHÖRDENZUGRIFF' or 'ZUGRIFF'
    logAccess(storageNumber, xPlayer.identifier, xPlayer.getName(), accessType)
    
    -- Benachrichtige Besitzer bei Behördenzugriff (nur wenn kein Passwort verwendet wurde)
    if hasAuthorizedJob and password == "" and storage.is_anonymous == 0 then
        -- Finde den Besitzer online
        local allPlayers = ESX.GetExtendedPlayers()
        for _, targetPlayer in ipairs(allPlayers) do
            if targetPlayer.identifier == storage.owner_identifier then
                -- Sende Benachrichtigung an Besitzer
                TriggerClientEvent('darkroses_storage:notifyOwner', targetPlayer.source, {
                    storageNumber = storageNumber,
                    accessedBy = xPlayer.getName(),
                    accessedByJob = xPlayer.job.label or xPlayer.job.name,
                    time = os.date("%H:%M:%S")
                })
                print('^2[DarkRoses Storage]^7 Benachrichtige Besitzer über Behördenzugriff')
                break
            end
        end
    end
    
    -- Öffne Inventory
    local isOwner = storage.owner_identifier == xPlayer.identifier
    
    -- Zeige anonymisierten Namen wenn anonymisiert (für ALLE, auch Besitzer)
    local ownerDisplay = storage.is_anonymous == 1 and _U('hidden_name') or storage.owner_name
    
    local stashLabel = 'Lager #' .. storageNumber .. ' (' .. storage.storage_size .. ')'
    
    cb({
        success = true,
        isOwner = isOwner,
        status = status, -- Status hinzufügen für Client-Warnungen
        storage = {
            number = storage.storage_number,
            owner = ownerDisplay,
            size = storage.storage_size,
            rentUntil = storage.rent_paid_until,
            is_anonymous = storage.is_anonymous,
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
    
    local result = MySQL.query.await('SELECT *, UNIX_TIMESTAMP(rent_paid_until) as rent_unix, UNIX_TIMESTAMP(last_anonymize) as last_anonymize_unix FROM darkroses_storage WHERE owner_identifier = ?', {xPlayer.identifier})
    
    if result and #result > 0 then
        local currentTime = os.time()
        local cooldownSeconds = Config.AnonymizeCooldown * 60 * 60
        
        -- Formatiere Datum für jedes Lager und normalisiere is_anonymous
        for _, storage in ipairs(result) do
            -- Debug: Zeige RAW Wert VOR Normalisierung
            print('^1[DarkRoses Storage Debug RAW]^7 Lager ' .. storage.storage_number .. ' | is_anonymous RAW: ' .. tostring(storage.is_anonymous) .. ' (Typ: ' .. type(storage.is_anonymous) .. ')')
            
            local timestamp = tonumber(storage.rent_unix) or 0
            if timestamp > 0 then
                storage.rent_paid_until_formatted = os.date("%d.%m.%Y %H:%M", timestamp)
            else
                storage.rent_paid_until_formatted = "Unbekannt"
            end
            
            -- Normalisiere is_anonymous (MySQL gibt oft String zurück)
            -- WICHTIG: MySQL TINYINT(1) kann als String "1" oder "0" zurückkommen
            local rawValue = storage.is_anonymous
            if type(rawValue) == "string" then
                storage.is_anonymous = (rawValue == "1" or rawValue == "true") and 1 or 0
            elseif type(rawValue) == "boolean" then
                storage.is_anonymous = rawValue and 1 or 0
            else
                storage.is_anonymous = tonumber(rawValue) or 0
            end
            
            print('^3[DarkRoses Storage Debug]^7 Lager ' .. storage.storage_number .. ' | is_anonymous NORMALISIERT: ' .. storage.is_anonymous .. ' (Typ: ' .. type(storage.is_anonymous) .. ')')
            
            -- Prüfe ob Cooldown abgelaufen ist und automatisch de-anonymisieren
            if storage.is_anonymous == 1 and storage.last_anonymize_unix then
                local lastAnonymize = tonumber(storage.last_anonymize_unix) or 0
                if lastAnonymize > 0 then
                    local cooldownEnd = lastAnonymize + cooldownSeconds
                    print('^3[DarkRoses Storage Debug]^7 Lager ' .. storage.storage_number .. ' | Cooldown-End: ' .. cooldownEnd .. ' | Aktuelle Zeit: ' .. currentTime)
                    if currentTime >= cooldownEnd then
                        -- Cooldown abgelaufen, automatisch de-anonymisieren
                        MySQL.execute('UPDATE darkroses_storage SET is_anonymous = 0, last_anonymize = NULL WHERE storage_number = ?', {storage.storage_number})
                        storage.is_anonymous = 0
                        storage.last_anonymize_unix = nil
                        print('^2[DarkRoses Storage]^7 Lager ' .. storage.storage_number .. ' automatisch de-anonymisiert für Besitzer')
                    else
                        -- Berechne verbleibende Cooldown-Zeit
                        local hoursLeft = math.ceil((cooldownEnd - currentTime) / 3600)
                        storage.anonymize_cooldown_hours = hoursLeft
                        print('^3[DarkRoses Storage Debug]^7 Lager ' .. storage.storage_number .. ' | Cooldown noch aktiv: ' .. hoursLeft .. ' Stunden')
                    end
                end
            end
            
            -- Für Besitzer: Zeige immer den echten Namen (auch wenn anonymisiert)
            -- storage.owner_name bleibt unverändert für Besitzer
            
            -- Berechne Status
            storage.status = calculateStorageStatus(storage.rent_unix)
            
            -- Berechne überfällige Kosten wenn nötig
            if storage.status ~= 'active' then
                local rentUntil = tonumber(storage.rent_unix) or 0
                local expiredSeconds = currentTime - rentUntil
                local expiredDays = expiredSeconds / (24 * 60 * 60)
                
                -- Finde Storage Size
                local storageSize = nil
                for _, size in ipairs(Config.StorageSizes) do
                    if size.name == storage.storage_size then
                        storageSize = size
                        break
                    end
                end
                
                if storageSize then
                    local baseCost = storageSize.pricePerWeek
                    local lateFee = math.floor(baseCost * (Config.LateFeeMultiplier - 1.0)) -- Nur der Zuschlag
                    storage.overdue_cost = baseCost + lateFee
                    storage.late_fee = lateFee
                    storage.overdue_days = math.floor(expiredDays)
                end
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
    
    -- Berechne Status des Lagers
    local currentTime = os.time()
    local rentUntil = tonumber(storage.rent_unix) or 0
    local status = calculateStorageStatus(rentUntil)
    
    -- Prüfe ob Lager überfällig oder gesperrt ist - normale Miete kann nicht verlängert werden
    if status == 'overdue' or status == 'locked' then
        cb({success = false, message = _U('storage_locked_pay_first')})
        return
    end
    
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
    
    -- Debug: Zeige RAW Wert
    print('^1[DarkRoses Storage Debug RAW]^7 anonymizeStorage: ' .. storageNumber .. ' | is_anonymous RAW: ' .. tostring(storage.is_anonymous) .. ' (Typ: ' .. type(storage.is_anonymous) .. ')')
    
    -- Normalisiere is_anonymous (MySQL gibt oft String zurück)
    -- WICHTIG: MySQL TINYINT(1) kann als String "1" oder "0" zurückkommen
    local rawValue = storage.is_anonymous
    if type(rawValue) == "string" then
        storage.is_anonymous = (rawValue == "1" or rawValue == "true") and 1 or 0
    elseif type(rawValue) == "boolean" then
        storage.is_anonymous = rawValue and 1 or 0
    else
        storage.is_anonymous = tonumber(rawValue) or 0
    end
    
    print('^3[DarkRoses Storage Debug]^7 anonymizeStorage: ' .. storageNumber .. ' | is_anonymous NORMALISIERT: ' .. storage.is_anonymous)
    
    -- Prüfe ob bereits anonymisiert - KEINE manuelle De-anonymisierung erlaubt!
    if storage.is_anonymous == 1 then
        cb({success = false, message = 'Das Lager ist bereits anonymisiert und kann nicht manuell de-anonymisiert werden. Es wird automatisch nach ' .. Config.AnonymizeCooldown .. ' Stunden wieder sichtbar.', is_anonymous = 1})
        return
    end
    
    -- Prüfe Geld
    if xPlayer.getMoney() < Config.AnonymizeCost then
        cb({success = false, message = _U('not_enough_money', Config.AnonymizeCost, _UCurrency())})
        return
    end
    
    -- Nur Anonymisieren erlaubt (kein De-anonymisieren)
    MySQL.update.await('UPDATE darkroses_storage SET is_anonymous = 1, last_anonymize = NOW() WHERE storage_number = ?', {storageNumber})
    
    -- Zahlung
    xPlayer.removeMoney(Config.AnonymizeCost)
    
    print('^3[DarkRoses Storage]^7 Anonymisierung: ' .. storageNumber .. ' wurde anonymisiert')
    
    -- Log
    logAccess(storageNumber, xPlayer.identifier, xPlayer.getName(), 'ANONYMISIERT')
    
    cb({
        success = true, 
        message = _U('storage_anonymized'),
        is_anonymous = 1
    })
end)

-- Event: Bezahle überfällige Rechnung
ESX.RegisterServerCallback('darkroses_storage:payOverdueBill', function(source, cb, storageNumber)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        cb({success = false, message = _U('player_not_found')})
        return
    end
    
    -- Hole Lager Daten
    local result = MySQL.query.await('SELECT *, UNIX_TIMESTAMP(rent_paid_until) as rent_unix FROM darkroses_storage WHERE storage_number = ? AND owner_identifier = ?', {
        storageNumber,
        xPlayer.identifier
    })
    
    if not result or #result == 0 then
        cb({success = false, message = _U('not_owner')})
        return
    end
    
    local storage = result[1]
    local currentTime = os.time()
    local rentUntil = tonumber(storage.rent_unix) or 0
    local status = calculateStorageStatus(rentUntil)
    
    -- Nur wenn überfällig oder gesperrt
    if status ~= 'overdue' and status ~= 'locked' then
        cb({success = false, message = _U('no_overdue_bill')})
        return
    end
    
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
    
    -- Berechne Kosten (1 Woche + Strafgebühr)
    local baseCost = storageSize.pricePerWeek
    local lateFee = math.floor(baseCost * (Config.LateFeeMultiplier - 1.0))
    local totalCost = baseCost + lateFee
    
    -- Prüfe Geld
    if xPlayer.getMoney() < totalCost then
        cb({success = false, message = _U('not_enough_money', totalCost, _UCurrency())})
        return
    end
    
    -- Verlängere Miete um 1 Woche ab jetzt
    local newRentUntil = currentTime + (7 * 24 * 60 * 60)
    
    MySQL.update.await('UPDATE darkroses_storage SET rent_paid_until = FROM_UNIXTIME(?) WHERE storage_number = ?', {
        newRentUntil,
        storageNumber
    })
    
    -- Zahlung durchführen
    xPlayer.removeMoney(totalCost)
    
    -- Log
    logAccess(storageNumber, xPlayer.identifier, xPlayer.getName(), 'ÜBERFÄLLIGE_RECHNUNG_BEZAHLT')
    
    cb({
        success = true,
        message = _U('overdue_paid', totalCost, _UCurrency(), lateFee, _UCurrency()),
        newRentUntil = os.date("%d.%m.%Y %H:%M", newRentUntil)
    })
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

-- Cron Job: Automatische De-Anonymisierung nach 48 Stunden
CreateThread(function()
    while true do
        Wait(60 * 60 * 1000) -- Jede Stunde prüfen
        
        local currentTime = os.time()
        local cooldownSeconds = Config.AnonymizeCooldown * 60 * 60
        
        MySQL.query('SELECT storage_number, UNIX_TIMESTAMP(last_anonymize) as last_anonymize_unix FROM darkroses_storage WHERE is_anonymous = 1 AND last_anonymize IS NOT NULL', {}, function(result)
            if result and #result > 0 then
                for _, storage in ipairs(result) do
                    local lastAnonymize = tonumber(storage.last_anonymize_unix) or 0
                    if lastAnonymize > 0 then
                        local cooldownEnd = lastAnonymize + cooldownSeconds
                        if currentTime >= cooldownEnd then
                            -- Cooldown abgelaufen, de-anonymisieren
                            MySQL.execute('UPDATE darkroses_storage SET is_anonymous = 0, last_anonymize = NULL WHERE storage_number = ?', {storage.storage_number})
                            print('[DarkRoses Storage] Lager ' .. storage.storage_number .. ' wurde automatisch de-anonymisiert (Cooldown abgelaufen)')
                        end
                    end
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

-- Event: Hole alle nicht-anonymen Lager für Behörden
ESX.RegisterServerCallback('darkroses_storage:getAllStoragesForAuthority', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        cb({})
        return
    end
    
    -- Prüfe ob Spieler einen autorisierten Job hat
    local hasAuthorizedJob = false
    local playerJob = xPlayer.job.name
    for _, job in ipairs(Config.AuthorizedJobs) do
        if playerJob == job then
            hasAuthorizedJob = true
            break
        end
    end
    
    if not hasAuthorizedJob then
        cb({})
        return
    end
    
    -- Hole alle nicht-anonymen Lager mit Standort-Namen
    local query = [[
        SELECT 
            s.*,
            UNIX_TIMESTAMP(s.rent_paid_until) as rent_unix,
            CASE 
                WHEN s.location_id = 1 THEN 'Sandy Shores'
                WHEN s.location_id = 2 THEN 'Paleto Bay'
                WHEN s.location_id = 3 THEN 'La Mesa'
                WHEN s.location_id = 4 THEN 'Vespucci Beach'
                ELSE 'Unbekannt'
            END as location_name
        FROM darkroses_storage s
        WHERE s.is_anonymous = 0
        ORDER BY s.storage_number ASC
    ]]
    
    local result = MySQL.query.await(query)
    
    if result and #result > 0 then
        -- Normalisiere is_locked für alle Einträge
        for _, storage in ipairs(result) do
            local rawValue = storage.is_locked
            if type(rawValue) == "string" then
                storage.is_locked = (rawValue == "1" or rawValue == "true") and 1 or 0
            elseif type(rawValue) == "boolean" then
                storage.is_locked = rawValue and 1 or 0
            else
                storage.is_locked = tonumber(rawValue) or 0
            end
        end
        cb(result)
    else
        cb({})
    end
end)

-- Event: Sperre/Entsperre Lager (nur für Behörden)
ESX.RegisterServerCallback('darkroses_storage:toggleStorageLock', function(source, cb, storageNumber, lock, reason)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        cb({success = false, message = _U('player_not_found')})
        return
    end
    
    -- Prüfe ob Spieler einen autorisierten Job hat
    local hasAuthorizedJob = false
    local playerJob = xPlayer.job.name
    for _, job in ipairs(Config.AuthorizedJobs) do
        if playerJob == job then
            hasAuthorizedJob = true
            break
        end
    end
    
    if not hasAuthorizedJob then
        cb({success = false, message = _U('no_permission')})
        return
    end
    
    -- Hole Lager
    local result = MySQL.query.await('SELECT * FROM darkroses_storage WHERE storage_number = ?', {storageNumber})
    
    if not result or #result == 0 then
        cb({success = false, message = _U('storage_not_found')})
        return
    end
    
    local storage = result[1]
    
    if lock then
        -- Sperre Lager
        MySQL.execute('UPDATE darkroses_storage SET is_locked = 1, locked_by = ?, locked_at = NOW(), lock_reason = ? WHERE storage_number = ?', {
            xPlayer.getName() .. ' (' .. xPlayer.job.label .. ')',
            reason or 'Keine Angabe',
            storageNumber
        })
        
        -- Log Aktion
        logAccess(storageNumber, xPlayer.identifier, xPlayer.getName(), 'GESPERRT')
        
        cb({success = true, message = _U('storage_locked_success')})
    else
        -- Entsperre Lager
        MySQL.execute('UPDATE darkroses_storage SET is_locked = 0, locked_by = NULL, locked_at = NULL, lock_reason = NULL WHERE storage_number = ?', {
            storageNumber
        })
        
        -- Log Aktion
        logAccess(storageNumber, xPlayer.identifier, xPlayer.getName(), 'ENTSPERRT')
        
        cb({success = true, message = _U('storage_unlocked_success')})
    end
end)

-- Event: Hole inaktive Lager (nur für Transfer-Job)
ESX.RegisterServerCallback('darkroses_storage:getExpiredStorages', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        cb({})
        return
    end
    
    -- Prüfe ob Spieler den Transfer-Job hat
    if xPlayer.job.name ~= Config.StorageTransferJob then
        cb({})
        return
    end
    
    -- Hole alle inaktiven Lager (Status = 'inactive')
    local currentTime = os.time()
    local inactiveTime = currentTime - (Config.InactiveDays * 24 * 60 * 60)
    
    local query = [[
        SELECT 
            s.*,
            UNIX_TIMESTAMP(s.rent_paid_until) as rent_unix,
            CASE 
                WHEN s.location_id = 1 THEN 'Sandy Shores'
                WHEN s.location_id = 2 THEN 'Paleto Bay'
                WHEN s.location_id = 3 THEN 'La Mesa'
                WHEN s.location_id = 4 THEN 'Vespucci Beach'
                ELSE 'Unbekannt'
            END as location_name
        FROM darkroses_storage s
        WHERE UNIX_TIMESTAMP(s.rent_paid_until) < ?
        ORDER BY s.rent_paid_until ASC
    ]]
    
    local result = MySQL.query.await(query, {inactiveTime})
    
    if result and #result > 0 then
        -- Filtere nur inactive Lager
        local inactiveStorages = {}
        for _, storage in ipairs(result) do
            local status = calculateStorageStatus(storage.rent_unix)
            if status == 'inactive' then
                local expiredTime = tonumber(storage.rent_unix) or 0
                local expiredSeconds = currentTime - expiredTime
                local expiredDays = math.floor(expiredSeconds / (24 * 60 * 60))
                
                if expiredDays > 0 then
                    storage.expired_since = _U('expired_days', expiredDays)
                else
                    storage.expired_since = _U('expired_recently')
                end
                
                table.insert(inactiveStorages, storage)
            end
        end
        cb(inactiveStorages)
    else
        cb({})
    end
end)

-- Event: Übertrage Lager an neuen Besitzer (nur für inactive Lager)
ESX.RegisterServerCallback('darkroses_storage:transferStorage', function(source, cb, storageNumber)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        cb({success = false, message = _U('player_not_found')})
        return
    end
    
    -- Prüfe ob Spieler den Transfer-Job hat
    if xPlayer.job.name ~= Config.StorageTransferJob then
        cb({success = false, message = _U('no_permission')})
        return
    end
    
    -- Prüfe ob Lager inactive ist
    local storage = MySQL.query.await('SELECT *, UNIX_TIMESTAMP(rent_paid_until) as rent_unix FROM darkroses_storage WHERE storage_number = ?', {storageNumber})
    
    if not storage or #storage == 0 then
        cb({success = false, message = _U('storage_not_found')})
        return
    end
    
    local currentTime = os.time()
    local rentUntil = tonumber(storage[1].rent_unix) or 0
    local status = calculateStorageStatus(rentUntil)
    
    if status ~= 'inactive' then
        cb({success = false, message = 'Dieses Lager ist noch nicht inaktiv! Nur inaktive Lager können weitergegeben werden.'})
        return
    end
    
    -- Finde Spieler in der Nähe
    local location = Config.StorageLocations[storage[1].location_id]
    if not location then
        cb({success = false, message = _U('unknown_location')})
        return
    end
    
    local storageCoords = location.coords
    local nearbyPlayers = {}
    
    -- Hole alle online Spieler und prüfe Entfernung
    local allPlayers = ESX.GetExtendedPlayers()
    
    for _, targetPlayer in ipairs(allPlayers) do
        if targetPlayer.source ~= source then
            -- Versuche Koordinaten zu holen (FiveM Native)
            local targetPed = GetPlayerPed(targetPlayer.source)
            if targetPed and targetPed > 0 then
                local targetCoords = GetEntityCoords(targetPed)
                if targetCoords then
                    local distance = #(vector3(storageCoords.x, storageCoords.y, storageCoords.z) - targetCoords)
                    if distance <= Config.TransferMaxDistance then
                        table.insert(nearbyPlayers, {
                            source = targetPlayer.source,
                            identifier = targetPlayer.identifier,
                            name = targetPlayer.getName()
                        })
                    end
                end
            end
        end
    end
    
    if #nearbyPlayers == 0 then
        cb({success = false, message = _U('no_nearby_players', Config.TransferMaxDistance)})
        return
    end
    
    -- Zufällig einen Spieler auswählen
    local selectedPlayer = nearbyPlayers[math.random(1, #nearbyPlayers)]
    
    -- Übertrage Lager (ohne Passwort setzen - das macht der neue Besitzer)
    MySQL.update.await('UPDATE darkroses_storage SET owner_identifier = ?, owner_name = ?, password = ? WHERE storage_number = ?', {
        selectedPlayer.identifier,
        selectedPlayer.name,
        '',  -- Leeres Passwort - wird vom neuen Besitzer gesetzt
        storageNumber
    })
    
    -- Log Transfer
    logAccess(storageNumber, selectedPlayer.identifier, selectedPlayer.name, 'ZUGEWIESEN_DURCH_TRANSFER')
    logAccess(storageNumber, xPlayer.identifier, xPlayer.getName(), 'TRANSFER_DURCHGEFÜHRT')
    
    -- Benachrichtige neuen Besitzer
    TriggerClientEvent('darkroses_storage:storageTransferred', selectedPlayer.source, {
        storageNumber = storageNumber,
        transferredBy = xPlayer.getName()
    })
    
    cb({
        success = true,
        message = _U('transfer_success', storageNumber, selectedPlayer.name),
        newOwner = selectedPlayer.name
    })
end)

-- Event: Setze neues Passwort für übertragenes Lager
ESX.RegisterServerCallback('darkroses_storage:setStoragePassword', function(source, cb, storageNumber, password)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        cb({success = false, message = _U('player_not_found')})
        return
    end
    
    -- Prüfe ob Spieler der Besitzer ist
    local storage = MySQL.query.await('SELECT owner_identifier, password FROM darkroses_storage WHERE storage_number = ?', {storageNumber})
    
    if not storage or #storage == 0 then
        cb({success = false, message = _U('storage_not_found')})
        return
    end
    
    if storage[1].owner_identifier ~= xPlayer.identifier then
        cb({success = false, message = _U('not_owner')})
        return
    end
    
    -- Prüfe ob Passwort leer ist (nur bei übertragenen Lagern erlaubt)
    local isTransferred = (storage[1].password == '')
    
    if not isTransferred then
        cb({success = false, message = 'Dieses Lager hat bereits ein Passwort!'})
        return
    end
    
    -- Setze neues Passwort
    local hashedPassword = hashPassword(password)
    
    -- Wenn übertragenes Lager: Setze Passwort UND schenke 1 Woche Miete
    local currentTime = os.time()
    local newRentUntil = currentTime + (7 * 24 * 60 * 60) -- 1 Woche ab jetzt
    
    MySQL.update.await('UPDATE darkroses_storage SET password = ?, rent_paid_until = FROM_UNIXTIME(?) WHERE storage_number = ?', {
        hashedPassword,
        newRentUntil,
        storageNumber
    })
    
    -- Log
    logAccess(storageNumber, xPlayer.identifier, xPlayer.getName(), 'PASSWORT_GESETZT_NACH_TRANSFER_MIETE_GESCHENKT')
    
    local newRentUntilFormatted = os.date("%d.%m.%Y %H:%M", newRentUntil)
    cb({
        success = true, 
        message = _U('password_set_success', storageNumber) .. ' Du hast 1 Woche Miete geschenkt bekommen! (bis ' .. newRentUntilFormatted .. ')',
        newRentUntil = newRentUntilFormatted
    })
end)

print('^2[DarkRoses Storage]^7 Server erfolgreich gestartet^0')
