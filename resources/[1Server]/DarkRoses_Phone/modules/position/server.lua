local ESX = nil

TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)

-- Telefonposition speichern
RegisterServerEvent('phone:setPhonePosition')
AddEventHandler('phone:setPhonePosition', function(positionX, positionY)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    
    if not xPlayer then
        return
    end
    
    -- Positions-Werte validieren
    if type(positionX) ~= "number" or type(positionY) ~= "number" then
        return
    end
    
    if positionX < 0 or positionX > 100 or positionY < 0 or positionY > 100 then
        return
    end
    
    local identifier = xPlayer.getIdentifier()
    
    -- Position in der Datenbank speichern
    MySQL.Async.execute(
        'INSERT INTO phone_settings (identifier, position_x, position_y) VALUES (@identifier, @positionX, @positionY) ' ..
        'ON DUPLICATE KEY UPDATE position_x = @positionX, position_y = @positionY',
        {
            ['@identifier'] = identifier,
            ['@positionX'] = positionX,
            ['@positionY'] = positionY
        },
        function(rowsChanged)
            TriggerClientEvent('esx:showNotification', src, 'Telefonposition gespeichert')
            -- Den Client direkt mit der neuen Position aktualisieren
            TriggerClientEvent('phone:updatePhonePosition', src, positionX, positionY)
        end
    )
end)

-- Telefonposition abrufen
ESX.RegisterServerCallback('phone:getPhonePosition', function(source, cb)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    
    if not xPlayer then
        cb({positionX = 50, positionY = 50})
        return
    end
    
    local identifier = xPlayer.getIdentifier()
    
    MySQL.Async.fetchAll(
        'SELECT position_x, position_y FROM phone_settings WHERE identifier = @identifier',
        {['@identifier'] = identifier},
        function(result)
            if result and result[1] then
                cb({
                    positionX = result[1].position_x or 50,
                    positionY = result[1].position_y or 50
                })
            else
                cb({positionX = 50, positionY = 50})
            end
        end
    )
end)

-- Erweitere die bestehende getPlayerInfo Callback
-- Füge in der SELECT-Anweisung diese Spalten hinzu:
-- position_x, position_y
-- und füge in den response diese Werte hinzu:
-- 
-- Beispiel:
-- MySQL.Async.fetchAll(
--    'SELECT u.firstname, u.lastname, u.phone_number, ' ..
--    'COALESCE(ps.wallpaper, @defaultWallpaper) as wallpaper, ' ..
--    'COALESCE(ps.theme_mode, "dark") as theme_mode, ' ..
--    'COALESCE(ps.position_x, 50) as position_x, ' ..
--    'COALESCE(ps.position_y, 50) as position_y ' ..
--    'FROM users u LEFT JOIN phone_settings ps ON u.identifier = ps.identifier ' ..
--    'WHERE u.identifier = @identifier',
--    ...
--
-- und dann in der Response:
-- local playerInfo = {
--    ...
--    positionX = result[1].position_x,
--    positionY = result[1].position_y
-- }