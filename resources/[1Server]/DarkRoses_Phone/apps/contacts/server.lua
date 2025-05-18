-- apps/contacts/server.lua

-- ESX initialisieren
local ESX = nil
TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)

-- Kontakte eines Spielers abrufen
ESX.RegisterServerCallback('phone:getContacts', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        cb({})
        return
    end
    
    local identifier = xPlayer.getIdentifier()
    
    if Config.Debug then
        print("^3[DEBUG][phone:getContacts] ^7Rufe Kontakte für " .. identifier .. " ab")
    end
    
    MySQL.Async.fetchAll(
        'SELECT * FROM `phone_contacts` WHERE `owner` = @owner ORDER BY `name` ASC',
        {['@owner'] = identifier},
        function(results)
            if Config.Debug then
                print("^3[DEBUG][phone:getContacts] ^7Anzahl gefundener Kontakte: " .. (results and #results or 0))
                
                -- Prüfen, ob Favoriten vorhanden sind
                if results and #results > 0 then
                    local favoritesCount = 0
                    for _, contact in ipairs(results) do
                        if contact.favorite == 1 then
                            favoritesCount = favoritesCount + 1
                        end
                    end
                    print("^3[DEBUG][phone:getContacts] ^7Davon Favoriten: " .. favoritesCount)
                end
            end
            
            cb(results)
        end
    )
end)

-- Kontakt hinzufügen
ESX.RegisterServerCallback('phone:addContact', function(source, cb, name, number, favorite, avatar)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        cb(false)
        return
    end
    
    local identifier = xPlayer.getIdentifier()
    
    -- Debug-Ausgabe, wenn Debug aktiviert ist
    if Config.Debug then
        print("^3[DEBUG][phone:addContact] ^7Füge Kontakt hinzu für " .. identifier)
        print("^3[DEBUG][phone:addContact] ^7Name: " .. name .. ", Nummer: " .. number .. ", Favorit: " .. tostring(favorite or 0) .. ", Avatar: " .. tostring(avatar or "keiner"))
    end
    
    -- Prüfen, ob der Kontakt bereits existiert
    MySQL.Async.fetchScalar(
        'SELECT COUNT(*) FROM `phone_contacts` WHERE `owner` = @owner AND `number` = @number',
        {
            ['@owner'] = identifier,
            ['@number'] = number
        },
        function(count)
            if count > 0 then
                -- Kontakt existiert bereits
                TriggerClientEvent('esx:showNotification', source, 'Dieser Kontakt existiert bereits')
                cb(false)
            else
                -- Neuen Kontakt einfügen - Doppelte Anführungszeichen um Tabellennamen zur Sicherheit
                MySQL.Async.execute(
                    'INSERT INTO `phone_contacts` (`owner`, `name`, `number`, `favorite`, `avatar`) VALUES (@owner, @name, @number, @favorite, @avatar)',
                    {
                        ['@owner'] = identifier,
                        ['@name'] = name,
                        ['@number'] = number,
                        ['@favorite'] = favorite or 0,
                        ['@avatar'] = avatar or nil
                    },
                    function(rowsChanged)
                        if rowsChanged > 0 then
                            if Config.Debug then
                                print("^2[DEBUG][phone:addContact] ^7Kontakt erfolgreich hinzugefügt!")
                            end
                            TriggerClientEvent('esx:showNotification', source, 'Kontakt hinzugefügt')
                            cb(true)
                        else
                            if Config.Debug then
                                print("^1[DEBUG][phone:addContact] ^7Fehler beim Hinzufügen des Kontakts!")
                            end
                            TriggerClientEvent('esx:showNotification', source, 'Fehler beim Hinzufügen des Kontakts')
                            cb(false)
                        end
                    end
                )
            end
        end
    )
end)

-- Kontakt aktualisieren
ESX.RegisterServerCallback('phone:updateContact', function(source, cb, id, name, number, favorite, avatar)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        cb(false)
        return
    end
    
    local identifier = xPlayer.getIdentifier()
    
    -- Debug-Ausgabe
    if Config.Debug then
        print("^3[DEBUG][phone:updateContact] ^7Aktualisiere Kontakt ID: " .. tostring(id) .. " für " .. identifier)
        print("^3[DEBUG][phone:updateContact] ^7Neue Werte - Name: " .. name .. ", Nummer: " .. number .. ", Favorit: " .. tostring(favorite or 0) .. ", Avatar: " .. tostring(avatar or "keiner"))
    end
    
    -- Favoritenwert normalisieren
    local favoriteValue = 0
    if favorite == true or favorite == 1 or favorite == "1" or favorite == "true" then
        favoriteValue = 1
    end
    
    -- Kontakt aktualisieren
    MySQL.Async.execute(
        'UPDATE `phone_contacts` SET `name` = @name, `number` = @number, `favorite` = @favorite, `avatar` = @avatar WHERE `id` = @id AND `owner` = @owner',
        {
            ['@id'] = id,
            ['@owner'] = identifier,
            ['@name'] = name,
            ['@number'] = number,
            ['@favorite'] = favoriteValue,
            ['@avatar'] = avatar or nil
        },
        function(rowsChanged)
            if rowsChanged > 0 then
                if Config.Debug then
                    print("^2[DEBUG][phone:updateContact] ^7Kontakt erfolgreich aktualisiert!")
                end
                TriggerClientEvent('esx:showNotification', source, 'Kontakt aktualisiert')
                cb(true)
            else
                if Config.Debug then
                    print("^1[DEBUG][phone:updateContact] ^7Fehler beim Aktualisieren des Kontakts!")
                end
                TriggerClientEvent('esx:showNotification', source, 'Fehler beim Aktualisieren des Kontakts')
                cb(false)
            end
        end
    )
end)

-- Kontakt löschen
ESX.RegisterServerCallback('phone:deleteContact', function(source, cb, id)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        cb(false)
        return
    end
    
    local identifier = xPlayer.getIdentifier()
    
    -- Debug-Ausgabe
    if Config.Debug then
        print("^3[DEBUG][phone:deleteContact] ^7Lösche Kontakt ID: " .. tostring(id) .. " für " .. identifier)
    end
    
    -- Kontakt löschen
    MySQL.Async.execute(
        'DELETE FROM `phone_contacts` WHERE `id` = @id AND `owner` = @owner',
        {
            ['@id'] = id,
            ['@owner'] = identifier
        },
        function(rowsChanged)
            if rowsChanged > 0 then
                if Config.Debug then
                    print("^2[DEBUG][phone:deleteContact] ^7Kontakt erfolgreich gelöscht!")
                end
                TriggerClientEvent('esx:showNotification', source, 'Kontakt gelöscht')
                cb(true)
            else
                if Config.Debug then
                    print("^1[DEBUG][phone:deleteContact] ^7Fehler beim Löschen des Kontakts!")
                end
                TriggerClientEvent('esx:showNotification', source, 'Fehler beim Löschen des Kontakts')
                cb(false)
            end
        end
    )
end)

-- Kontakt als Favorit markieren/entmarkieren
ESX.RegisterServerCallback('phone:toggleFavoriteContact', function(source, cb, id, favorite)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        cb(false)
        return
    end
    
    local identifier = xPlayer.getIdentifier()
    
    -- Debug-Ausgabe hinzufügen
    if Config.Debug then
        print("^3[DEBUG][phone:toggleFavoriteContact] ^7ID: " .. tostring(id) .. ", Favorit: " .. tostring(favorite))
        print("^3[DEBUG][phone:toggleFavoriteContact] ^7Favorit Typ: " .. type(favorite))
    end
    
    -- Stellen wir sicher, dass favorite ein numerischer Wert ist (0 oder 1)
    local favoriteValue = 0
    if favorite == true or favorite == 1 or favorite == "1" or favorite == "true" then
        favoriteValue = 1
    end
    
    if Config.Debug then
        print("^3[DEBUG][phone:toggleFavoriteContact] ^7Normalisierter Favorit-Wert: " .. favoriteValue)
    end
    
    -- Favoriten-Status aktualisieren
    MySQL.Async.execute(
        'UPDATE `phone_contacts` SET `favorite` = @favorite WHERE `id` = @id AND `owner` = @owner',
        {
            ['@id'] = id,
            ['@owner'] = identifier,
            ['@favorite'] = favoriteValue
        },
        function(rowsChanged)
            if rowsChanged > 0 then
                local message = favoriteValue == 1
                    and 'Kontakt zu Favoriten hinzugefügt' 
                    or 'Kontakt aus Favoriten entfernt'
                
                if Config.Debug then
                    print("^2[DEBUG][phone:toggleFavoriteContact] ^7Erfolgreich aktualisiert. Neue Werte: " .. favoriteValue)
                    -- Kontaktdaten nach der Aktualisierung abrufen, um zu überprüfen
                    MySQL.Async.fetchAll(
                        'SELECT * FROM `phone_contacts` WHERE `id` = @id AND `owner` = @owner',
                        {
                            ['@id'] = id,
                            ['@owner'] = identifier
                        },
                        function(results)
                            if results and results[1] then
                                print("^3[DEBUG][phone:toggleFavoriteContact] ^7Kontakt nach Update:")
                                print("^3[DEBUG][phone:toggleFavoriteContact] ^7Name: " .. results[1].name .. 
                                      ", Nummer: " .. results[1].number .. 
                                      ", Favorit: " .. tostring(results[1].favorite) ..
                                      ", Avatar: " .. tostring(results[1].avatar or "keiner"))
                            else
                                print("^1[DEBUG][phone:toggleFavoriteContact] ^7Konnte aktualisierten Kontakt nicht abrufen!")
                            end
                        end
                    )
                end
                
                TriggerClientEvent('esx:showNotification', source, message)
                cb(true)
            else
                if Config.Debug then
                    print("^1[DEBUG][phone:toggleFavoriteContact] ^7Fehler beim Aktualisieren!")
                end
                TriggerClientEvent('esx:showNotification', source, 'Fehler beim Aktualisieren des Kontakts')
                cb(false)
            end
        end
    )
end)

-- Spieler-Telefonnummer abrufen
ESX.RegisterServerCallback('phone:getPlayerPhoneNumber', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        cb(nil)
        return
    end
    
    -- Wenn die Export-Funktion existiert, nutze sie
    if exports.DarkRoses_Phone and exports.DarkRoses_Phone.getPlayerPhoneNumber then
        local phoneNumber = exports.DarkRoses_Phone:getPlayerPhoneNumber(source)
        cb(phoneNumber)
    else
        -- Alternativ aus der Datenbank abrufen
        local identifier = xPlayer.getIdentifier()
        
        MySQL.Async.fetchScalar(
            'SELECT `phone_number` FROM `users` WHERE `identifier` = @identifier',
            {['@identifier'] = identifier},
            function(phoneNumber)
                cb(phoneNumber)
            end
        )
    end
end)

-- Validiere Bild-URL auf dem Server
ESX.RegisterServerCallback('phone:validateImageUrl', function(source, cb, url)
    -- Einfache Überprüfung auf wohlgeformte URL
    if not url or url == "" then
        cb(false)
        return
    end

    -- Überprüfen Sie bekannte Bild-Hosts oder Dateiendungen
    local validHosts = {
        "i%.imgur%.com",
        "imgur%.com",
        "i%.pravatar%.cc",
        "picsum%.photos",
        "cloudflare%-ipfs%.com",
        "unsplash%.com"
    }
    
    local validExtensions = {
        "%.jpg$",
        "%.jpeg$",
        "%.png$",
        "%.gif$",
        "%.webp$",
        "%.svg$"
    }
    
    -- Überprüfe, ob die URL mit http oder https beginnt
    local hasProtocol = string.match(url, "^https?://")
    if not hasProtocol then
        cb(false)
        return
    end
    
    -- Überprüfe valide Hosts
    local isValidHost = false
    for _, pattern in ipairs(validHosts) do
        if string.match(url, pattern) then
            isValidHost = true
            break
        end
    end
    
    -- Überprüfe valide Dateiendungen
    local hasValidExtension = false
    for _, ext in ipairs(validExtensions) do
        if string.match(url, ext) then
            hasValidExtension = true
            break
        end
    end
    
    -- Gib true zurück, wenn entweder ein valider Host oder eine valide Dateiendung gefunden wurde
    cb(isValidHost or hasValidExtension)
end)

-- Funktion zum Debuggen des Datenbankschemas
function DebugPhoneContactsTable()
    if not Config.Debug then return end
    
    MySQL.Async.fetchAll('SHOW CREATE TABLE phone_contacts', {}, function(result)
        if result and result[1] and result[1]['Create Table'] then
            print("^3[DEBUG][phone_contacts Schema] ^7" .. result[1]['Create Table'])
        else
            print("^1[DEBUG] ^7Konnte Schema der phone_contacts Tabelle nicht abrufen")
        end
    end)
end

-- Beim Serverstart die Tabellen prüfen, wenn Debug aktiviert ist
Citizen.CreateThread(function()
    Citizen.Wait(5000) -- Warten, damit MySQL-async Zeit hat, sich zu verbinden
    
    if Config.Debug then
        print("^3[DEBUG] ^7Überprüfe phone_contacts Tabelle...")
        DebugPhoneContactsTable()
        
        -- Sicherstellen, dass die Tabelle korrekt existiert
        MySQL.Async.execute([[
            CREATE TABLE IF NOT EXISTS `phone_contacts` (
              `id` int(11) NOT NULL AUTO_INCREMENT,
              `owner` varchar(50) NOT NULL,
              `name` varchar(50) NOT NULL,
              `number` varchar(10) NOT NULL,
              `favorite` tinyint(1) DEFAULT 0,
              `avatar` varchar(255) DEFAULT NULL,
              PRIMARY KEY (`id`)
            )
        ]], {}, function(rowsChanged)
            print("^3[DEBUG] ^7phone_contacts Tabelle geprüft/erstellt")
        end)
        
        -- Überprüfen, ob das avatar-Feld existiert, und wenn nicht, hinzufügen
        MySQL.Async.fetchAll("SHOW COLUMNS FROM `phone_contacts` LIKE 'avatar'", {}, function(result)
            if not result or #result == 0 then
                print("^3[DEBUG] ^7avatar-Spalte existiert nicht, füge sie hinzu...")
                MySQL.Async.execute([[
                    ALTER TABLE `phone_contacts` ADD COLUMN `avatar` varchar(255) DEFAULT NULL
                ]], {}, function()
                    print("^3[DEBUG] ^7avatar-Spalte zur phone_contacts Tabelle hinzugefügt")
                end)
            else
                print("^3[DEBUG] ^7avatar-Spalte existiert bereits")
            end
        end)
    end
end)