-- apps/settings/server.lua

-- ESX initialisieren
local ESX = nil
TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)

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
            themeMode = "dark"
        })
        return
    end
    
    local identifier = xPlayer.getIdentifier()
    
    -- Telefonguthaben abrufen
    local phoneBalance = 0
    -- Prüfen, ob die Export-Funktion existiert
    if exports.DarkRoses_Phone and exports.DarkRoses_Phone.getPhoneBalance then
        phoneBalance = exports.DarkRoses_Phone:getPhoneBalance(src) or 0
    end
    
    -- Spielername, Wallpaper und Theme Mode aus der Datenbank abrufen
    MySQL.Async.fetchAll(
        'SELECT u.firstname, u.lastname, u.phone_number, ' ..
        'COALESCE(ps.wallpaper, @defaultWallpaper) as wallpaper, ' ..
        'COALESCE(ps.theme_mode, "dark") as theme_mode ' ..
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
                    themeMode = result[1].theme_mode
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
                    themeMode = "dark"
                })
            end
        end
    )
end)

-- Liste der verfügbaren Hintergrundbilder abrufen
ESX.RegisterServerCallback('phone:getAvailableWallpapers', function(source, cb)
    -- Debug-Ausgabe, um zu sehen, was zurückgegeben wird
    if Config.Debug then
        print("Sending wallpapers to client: " .. json.encode(Config.AvailableWallpapers))
    end
    
    -- Callback mit den verfügbaren Hintergrundbildern
    cb(Config.AvailableWallpapers)
end)

-- Hintergrundbild speichern
RegisterServerEvent('phone:setWallpaper')
AddEventHandler('phone:setWallpaper', function(wallpaperUrl)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    
    if not xPlayer then
        return
    end
    
    -- Überprüfen, ob die URL gültig ist
    if not wallpaperUrl or wallpaperUrl == "" then
        TriggerClientEvent('esx:showNotification', src, 'Ungültige URL!')
        return
    end
    
    local identifier = xPlayer.getIdentifier()
    
    -- Hintergrundbild in der Datenbank speichern
    MySQL.Async.execute(
        'INSERT INTO phone_settings (identifier, wallpaper) VALUES (@identifier, @wallpaper) ON DUPLICATE KEY UPDATE wallpaper = @wallpaper',
        {
            ['@identifier'] = identifier,
            ['@wallpaper'] = wallpaperUrl
        },
        function(rowsChanged)
            TriggerClientEvent('esx:showNotification', src, 'Hintergrundbild geändert!')
            -- Den Client direkt mit dem neuen Hintergrundbild aktualisieren
            TriggerClientEvent('phone:updateWallpaper', src, wallpaperUrl)
        end
    )
end)

-- Hintergrundbild auf Standard zurücksetzen
RegisterServerEvent('phone:resetWallpaper')
AddEventHandler('phone:resetWallpaper', function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    
    if not xPlayer then
        return
    end
    
    local identifier = xPlayer.getIdentifier()
    
    -- Hintergrundbild in der Datenbank auf NULL setzen
    MySQL.Async.execute(
        'UPDATE phone_settings SET wallpaper = NULL WHERE identifier = @identifier',
        {
            ['@identifier'] = identifier
        },
        function(rowsChanged)
            TriggerClientEvent('esx:showNotification', src, 'Hintergrundbild zurückgesetzt!')
            -- Den Client direkt mit dem Standard-Hintergrundbild aktualisieren
            TriggerClientEvent('phone:updateWallpaper', src, Config.DefaultWallpaper)
        end
    )
end)

-- Hintergrundbild abrufen
ESX.RegisterServerCallback('phone:getWallpaper', function(source, cb)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    
    if not xPlayer then
        cb(Config.DefaultWallpaper)
        return
    end
    
    local identifier = xPlayer.getIdentifier()
    
    MySQL.Async.fetchScalar(
        'SELECT wallpaper FROM phone_settings WHERE identifier = @identifier',
        {['@identifier'] = identifier},
        function(wallpaper)
            if wallpaper then
                cb(wallpaper)
            else
                cb(Config.DefaultWallpaper)
            end
        end
    )
end)

-- Theme-Modus speichern
RegisterServerEvent('phone:setThemeMode')
AddEventHandler('phone:setThemeMode', function(themeMode)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    
    if not xPlayer then
        return
    end
    
    -- Überprüfen, ob der Theme-Modus gültig ist
    if themeMode ~= "dark" and themeMode ~= "light" then
        TriggerClientEvent('esx:showNotification', src, 'Ungültiger Theme-Modus!')
        return
    end
    
    local identifier = xPlayer.getIdentifier()
    
    -- Theme-Modus in der Datenbank speichern
    MySQL.Async.execute(
        'INSERT INTO phone_settings (identifier, theme_mode) VALUES (@identifier, @theme_mode) ON DUPLICATE KEY UPDATE theme_mode = @theme_mode',
        {
            ['@identifier'] = identifier,
            ['@theme_mode'] = themeMode
        },
        function(rowsChanged)
            TriggerClientEvent('esx:showNotification', src, 'Darstellung geändert!')
            -- Den Client direkt mit dem neuen Theme-Modus aktualisieren
            TriggerClientEvent('phone:updateThemeMode', src, themeMode)
        end
    )
end)

-- Theme-Modus abrufen
ESX.RegisterServerCallback('phone:getThemeMode', function(source, cb)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    
    if not xPlayer then
        cb({themeMode = "dark"})
        return
    end
    
    local identifier = xPlayer.getIdentifier()
    
    MySQL.Async.fetchScalar(
        'SELECT theme_mode FROM phone_settings WHERE identifier = @identifier',
        {['@identifier'] = identifier},
        function(themeMode)
            if themeMode then
                cb({themeMode = themeMode})
            else
                cb({themeMode = "dark"})
            end
        end
    )
end)