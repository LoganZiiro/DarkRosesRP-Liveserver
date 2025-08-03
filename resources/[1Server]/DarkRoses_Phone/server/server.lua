-- server.lua

local ESX = nil
local playerPhoneBalance = {}

TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)

-- Guthaben beim Serverstart aus der Datenbank laden
Citizen.CreateThread(function()
    -- Verzögerung, um sicherzustellen, dass die DB-Verbindung bereit ist
    Citizen.Wait(2000)
    
    -- Alle Guthaben aus der Datenbank laden
    MySQL.Async.fetchAll(
        'SELECT * FROM phone_balance',
        {},
        function(results)
            for _, result in ipairs(results) do
                -- Speichern des Guthabens in der Server-Tabelle
                playerPhoneBalance[result.identifier] = result.amount
            end
            if Config.Debug then
                print("^2[DarkRoses_Phone] ^7Alle Telefon-Guthaben aus der Datenbank geladen.")
            end
        end
    )
end)

-- Funktion zum Speichern des Guthabens in der Datenbank
function SavePhoneBalance(identifier, amount)
    if not identifier or not amount then return end
    
    MySQL.Async.execute(
        'INSERT INTO phone_balance (identifier, amount) VALUES (@identifier, @amount) ON DUPLICATE KEY UPDATE amount = @amount',
        {
            ['@identifier'] = identifier,
            ['@amount'] = amount
        },
        function(rowsChanged)
            if Config.Debug then
                print("^2[DarkRoses_Phone] ^7Guthaben für " .. identifier .. " aktualisiert: " .. amount)
            end
        end
    )
end

-- Zufällige Telefonnummer generieren
function GenerateRandomPhoneNumber()
    local number = "555"
    for i = 1, 6 do
        number = number .. tostring(math.random(0, 9))
    end
    return number
end

-- Telefonnummer eines Spielers abrufen
function GetPlayerPhoneNumber(identifier, cb)
    MySQL.Async.fetchScalar(
        'SELECT phone_number FROM users WHERE identifier = @identifier',
        {['@identifier'] = identifier},
        function(phoneNumber)
            if phoneNumber and phoneNumber ~= '' then
                cb(phoneNumber)
            else
                -- Wenn keine Nummer in der DB, generiere eine neue
                local newNumber = GenerateRandomPhoneNumber()
                
                -- Speichere die neue Nummer in der Datenbank
                MySQL.Async.execute(
                    'UPDATE users SET phone_number = @phone_number WHERE identifier = @identifier',
                    {
                        ['@phone_number'] = newNumber,
                        ['@identifier'] = identifier
                    }
                )
                
                cb(newNumber)
            end
        end
    )
end

-- Guthaben verwalten
RegisterServerEvent('phone:addBalance')
AddEventHandler('phone:addBalance', function(target, amount)
    if type(target) ~= "number" then return end
    if type(amount) ~= "number" then return end
    
    local xPlayer = ESX.GetPlayerFromId(target)
    if not xPlayer then return end
    
    local identifier = xPlayer.getIdentifier()
    
    -- Guthaben aus der Datenbank abrufen
    local currentBalance = MySQL.Sync.fetchScalar(
        'SELECT amount FROM phone_balance WHERE identifier = @identifier',
        {['@identifier'] = identifier}
    ) or 0
    
    -- Neues Guthaben berechnen
    local newBalance = currentBalance + amount
    
    -- In der Datenbank speichern
    SavePhoneBalance(identifier, newBalance)
    
    -- Auch im Speicher aktualisieren für die aktuelle Sitzung
    playerPhoneBalance[identifier] = newBalance
    
    -- Spieler benachrichtigen
    TriggerClientEvent('esx:showNotification', target, "Telefonkonto: +" .. amount .. "$ aufgeladen")
end)

-- Überprüft, ob ausreichend Guthaben vorhanden ist
function CheckPhoneBalance(source, cost)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false end
    
    local identifier = xPlayer.getIdentifier()
    
    -- Guthaben aus der Datenbank abrufen oder von der laufenden Sitzung verwenden
    local currentBalance = playerPhoneBalance[identifier]
    
    if currentBalance == nil then
        currentBalance = MySQL.Sync.fetchScalar(
            'SELECT amount FROM phone_balance WHERE identifier = @identifier',
            {['@identifier'] = identifier}
        ) or 0
        playerPhoneBalance[identifier] = currentBalance
    end
    
    -- Prüfen, ob genug Guthaben vorhanden ist
    if currentBalance >= cost then
        -- Guthaben reduzieren
        local newBalance = currentBalance - cost
        playerPhoneBalance[identifier] = newBalance
        
        -- In der Datenbank aktualisieren
        SavePhoneBalance(identifier, newBalance)
        
        TriggerClientEvent('esx:showNotification', source, "Telefonkosten: -" .. cost .. "$")
        return true
    else
        -- Nicht genug Guthaben vorhanden
        TriggerClientEvent('esx:showNotification', source, "Nicht genug Telefonguthaben! Bitte zuerst aufladen.")
        return false
    end
end

-- Guthaben abrufen (Export-Funktion)
exports('getPhoneBalance', function(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return 0 end
    
    local identifier = xPlayer.getIdentifier()
    
    -- Wenn nicht im Speicher, aus der Datenbank laden
    if playerPhoneBalance[identifier] == nil then
        local amount = MySQL.Sync.fetchScalar(
            'SELECT amount FROM phone_balance WHERE identifier = @identifier',
            {['@identifier'] = identifier}
        ) or 0
        
        playerPhoneBalance[identifier] = amount
    end
    
    return playerPhoneBalance[identifier]
end)

-- Guthaben hinzufügen (Export-Funktion)
exports('addPhoneBalance', function(source, amount)
    TriggerEvent('phone:addBalance', source, amount)
    return true
end)

-- Telefonnummer abrufen (Export-Funktion)
exports('getPlayerPhoneNumber', function(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return nil end
    
    local identifier = xPlayer.getIdentifier()
    local phoneNumber = nil
    
    phoneNumber = MySQL.Sync.fetchScalar(
        'SELECT phone_number FROM users WHERE identifier = @identifier',
        {['@identifier'] = identifier}
    )
    
    if not phoneNumber or phoneNumber == '' then
        phoneNumber = GenerateRandomPhoneNumber()
        
        MySQL.Async.execute(
            'UPDATE users SET phone_number = @phone_number WHERE identifier = @identifier',
            {
                ['@phone_number'] = phoneNumber,
                ['@identifier'] = identifier
            }
        )
    end
    
    return phoneNumber
end)

-- Nutzbares Item registrieren
ESX.RegisterUsableItem('phone', function(source)
    local src = source
    TriggerClientEvent('phone:usePhone', src)
end)

-- Spielerdaten für die Einstellungen-App abrufen
ESX.RegisterServerCallback('phone:getPlayerInfo', function(source, cb)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    
    if not xPlayer then
        cb({
            firstName = "Spieler nicht gefunden",
            lastName = "",
            phoneNumber = "",
            balance = 0,
            wallpaper = Config.DefaultWallpaper,
            themeMode = "dark",
            positionX = 50,
            positionY = 50
        })
        return
    end
    
    local identifier = xPlayer.getIdentifier()
    
    -- Telefonguthaben abrufen
    local phoneBalance = 0
    
    -- Prüfen, ob die Export-Funktion existiert
    phoneBalance = exports.DarkRoses_Phone:getPhoneBalance(src) or 0
    
    -- Spielername, Wallpaper, Theme Mode und Position aus der Datenbank abrufen
    MySQL.Async.fetchAll(
        'SELECT u.firstname, u.lastname, u.phone_number, ' ..
        'COALESCE(ps.wallpaper, @defaultWallpaper) as wallpaper, ' ..
        'COALESCE(ps.theme_mode, "dark") as theme_mode, ' ..
        'COALESCE(ps.position_x, 50) as position_x, ' ..
        'COALESCE(ps.position_y, 50) as position_y ' ..
        'FROM users u LEFT JOIN phone_settings ps ON u.identifier = ps.identifier ' ..
        'WHERE u.identifier = @identifier',
        {
            ['@identifier'] = identifier,
            ['@defaultWallpaper'] = Config.DefaultWallpaper
        },
        function(result)
            if result and result[1] then
                local playerInfo = {
                    firstName = result[1].firstname or "Nicht verfügbar",
                    lastName = result[1].lastname or "Nicht verfügbar",
                    phoneNumber = result[1].phone_number or "Nicht verfügbar",
                    balance = phoneBalance,
                    wallpaper = result[1].wallpaper,
                    themeMode = result[1].theme_mode,
                    positionX = result[1].position_x,
                    positionY = result[1].position_y
                }
                
                cb(playerInfo)
            else
                -- Wenn keine Daten gefunden wurden
                local phoneNumber = "Unbekannt"
                
                -- Versuche, die Telefonnummer auf andere Weise zu bekommen
                if exports.DarkRoses_Phone and exports.DarkRoses_Phone.getPlayerPhoneNumber then
                    phoneNumber = exports.DarkRoses_Phone:getPlayerPhoneNumber(src) or "Unbekannt"
                end
                
                cb({
                    firstName = "Nicht gesetzt",
                    lastName = "Nicht gesetzt",
                    phoneNumber = phoneNumber,
                    balance = phoneBalance,
                    wallpaper = Config.DefaultWallpaper,
                    themeMode = "dark",
                    positionX = 50,
                    positionY = 50
                })
            end
        end
    )
end)

-- Admin-Command zum Hinzufügen von Telefonguthaben
RegisterCommand('addphonebalance', function(source, args, rawCommand)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        return
    end
    
    -- Prüfen, ob der Spieler Admin-Rechte hat
    if xPlayer.getGroup() ~= 'admin' and xPlayer.getGroup() ~= 'superadmin' then
        TriggerClientEvent('esx:showNotification', source, '~r~Du hast keine Berechtigung für diesen Befehl!')
        return
    end
    
    -- Argumente prüfen
    if #args < 2 then
        TriggerClientEvent('esx:showNotification', source, '~o~Verwendung: /addphonebalance [ID] [Betrag]')
        return
    end
    
    local targetId = tonumber(args[1])
    local amount = tonumber(args[2])
    
    if not targetId or not amount then
        TriggerClientEvent('esx:showNotification', source, '~r~Ungültige ID oder Betrag!')
        return
    end
    
    local targetPlayer = ESX.GetPlayerFromId(targetId)
    
    if not targetPlayer then
        TriggerClientEvent('esx:showNotification', source, '~r~Spieler nicht gefunden!')
        return
    end
    
    -- Guthaben hinzufügen
    TriggerEvent('phone:addBalance', targetId, amount)
    
    -- Bestätigungen senden
    TriggerClientEvent('esx:showNotification', source, 
        '~g~' .. amount .. '$ Telefonguthaben zu ' .. targetPlayer.getName() .. ' hinzugefügt!')
    
    if Config.Debug then
        print("^2[ADMIN] ^7" .. xPlayer.getName() .. " hat " .. amount .. "$ Telefonguthaben zu " .. targetPlayer.getName() .. " hinzugefügt")
    end
end, false)

-- Admin-Command zum Anzeigen des Telefonguthabens
RegisterCommand('checkphonebalance', function(source, args, rawCommand)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        return
    end
    
    -- Prüfen, ob der Spieler Admin-Rechte hat
    if xPlayer.getGroup() ~= 'admin' and xPlayer.getGroup() ~= 'superadmin' then
        TriggerClientEvent('esx:showNotification', source, '~r~Du hast keine Berechtigung für diesen Befehl!')
        return
    end
    
    local targetId = source -- Standard: eigenes Guthaben
    
    -- Wenn eine ID angegeben wurde
    if #args >= 1 then
        targetId = tonumber(args[1])
        
        if not targetId then
            TriggerClientEvent('esx:showNotification', source, '~r~Ungültige Spieler-ID!')
            return
        end
        
        local targetPlayer = ESX.GetPlayerFromId(targetId)
        
        if not targetPlayer then
            TriggerClientEvent('esx:showNotification', source, '~r~Spieler nicht gefunden!')
            return
        end
    end
    
    -- Guthaben abrufen
    local balance = exports.DarkRoses_Phone:getPhoneBalance(targetId)
    local targetPlayerName = ESX.GetPlayerFromId(targetId).getName()
    
    TriggerClientEvent('esx:showNotification', source, 
        '~b~Telefonguthaben von ' .. targetPlayerName .. ': ~g~' .. balance .. '$')
    
end, false)

-- Admin-Command zum Setzen des Telefonguthabens (auf einen bestimmten Wert)
RegisterCommand('setphonebalance', function(source, args, rawCommand)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        return
    end
    
    -- Prüfen, ob der Spieler Admin-Rechte hat
    if xPlayer.getGroup() ~= 'admin' and xPlayer.getGroup() ~= 'superadmin' then
        TriggerClientEvent('esx:showNotification', source, '~r~Du hast keine Berechtigung für diesen Befehl!')
        return
    end
    
    -- Argumente prüfen
    if #args < 2 then
        TriggerClientEvent('esx:showNotification', source, '~o~Verwendung: /setphonebalance [ID] [Betrag]')
        return
    end
    
    local targetId = tonumber(args[1])
    local amount = tonumber(args[2])
    
    if not targetId or not amount then
        TriggerClientEvent('esx:showNotification', source, '~r~Ungültige ID oder Betrag!')
        return
    end
    
    if amount < 0 then
        TriggerClientEvent('esx:showNotification', source, '~r~Betrag kann nicht negativ sein!')
        return
    end
    
    local targetPlayer = ESX.GetPlayerFromId(targetId)
    
    if not targetPlayer then
        TriggerClientEvent('esx:showNotification', source, '~r~Spieler nicht gefunden!')
        return
    end
    
    local identifier = targetPlayer.getIdentifier()
    
    -- Aktuelles Guthaben abrufen
    local currentBalance = exports.DarkRoses_Phone:getPhoneBalance(targetId)
    
    -- Differenz berechnen
    local difference = amount - currentBalance
    
    -- Guthaben auf den gewünschten Wert setzen
    if difference ~= 0 then  -- KORRIGIERT: ~= statt !=
        TriggerEvent('phone:addBalance', targetId, difference)
    end
    
    -- Bestätigung senden
    TriggerClientEvent('esx:showNotification', source, 
        '~g~Telefonguthaben von ' .. targetPlayer.getName() .. ' auf ' .. amount .. '$ gesetzt!')
    
    if Config.Debug then
        print("^2[ADMIN] ^7" .. xPlayer.getName() .. " hat das Telefonguthaben von " .. targetPlayer.getName() .. " auf " .. amount .. "$ gesetzt")
    end
end, false)

-- Admin-Command um alle Spieler mit niedrigem Guthaben zu finden
RegisterCommand('lowphonebalance', function(source, args, rawCommand)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        return
    end
    
    -- Prüfen, ob der Spieler Admin-Rechte hat
    if xPlayer.getGroup() ~= 'admin' and xPlayer.getGroup() ~= 'superadmin' then
        TriggerClientEvent('esx:showNotification', source, '~r~Du hast keine Berechtigung für diesen Befehl!')
        return
    end
    
    local threshold = 5.0 -- Standard: unter 5$
    
    -- Schwellenwert aus Argumenten übernehmen, falls angegeben
    if #args >= 1 then
        threshold = tonumber(args[1]) or 5.0
    end
    
    local lowBalancePlayers = {}
    
    -- Alle online Spieler durchgehen
    for _, playerId in ipairs(GetPlayers()) do
        local targetPlayer = ESX.GetPlayerFromId(tonumber(playerId))
        
        if targetPlayer then
            local balance = exports.DarkRoses_Phone:getPhoneBalance(tonumber(playerId))
            
            if balance < threshold then
                table.insert(lowBalancePlayers, {
                    id = playerId,
                    name = targetPlayer.getName(),
                    balance = balance
                })
            end
        end
    end
    
    -- Ergebnisse anzeigen
    if #lowBalancePlayers == 0 then
        TriggerClientEvent('esx:showNotification', source, 
            '~g~Alle Spieler haben mindestens ' .. threshold .. '$ Telefonguthaben!')
    else
        TriggerClientEvent('esx:showNotification', source, 
            '~o~' .. #lowBalancePlayers .. ' Spieler haben weniger als ' .. threshold .. '$ Telefonguthaben!')
        
        -- Liste in der Konsole ausgeben
        print("^3[ADMIN] ^7Spieler mit niedrigem Telefonguthaben (unter " .. threshold .. "$):")
        for _, player in ipairs(lowBalancePlayers) do
            print("^7ID: " .. player.id .. " | Name: " .. player.name .. " | Guthaben: " .. player.balance .. "$")
        end
    end
end, false)