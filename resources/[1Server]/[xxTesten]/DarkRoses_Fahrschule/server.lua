local ESX = nil

-- Framework initialisieren (moderne ESX Methode)
ESX = exports["es_extended"]:getSharedObject()

-- Prüfen ob Spieler eine Lizenz hat
ESX.RegisterServerCallback('dmv:hasLicense', function(source, cb, licenseType)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then
        cb(false)
        return
    end

    local identifier = xPlayer.identifier
    
    MySQL.query('SELECT * FROM user_licenses WHERE owner = ? AND type = ?', {
        identifier, licenseType
    }, function(result)
        cb(#result > 0)
    end)
end)

-- Prüfen ob Spieler genug Geld hat
ESX.RegisterServerCallback('dmv:canAfford', function(source, cb, amount)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then
        cb(false)
        return
    end

    cb(xPlayer.getMoney() >= amount)
end)

-- Prüfen ob Theorietest bestanden wurde
ESX.RegisterServerCallback('dmv:hasTheoryPassed', function(source, cb, licenseType)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then
        cb(false)
        return
    end

    local identifier = xPlayer.identifier
    
    MySQL.query('SELECT * FROM dmv_theory_results WHERE identifier = ? AND license_type = ? AND passed = 1 ORDER BY date DESC LIMIT 1', {
        identifier, licenseType
    }, function(result)
        cb(#result > 0)
    end)
end)

-- Events

-- Für Test bezahlen
RegisterNetEvent('dmv:payForTest', function(amount)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        return
    end

    if xPlayer.getMoney() >= amount then
        xPlayer.removeMoney(amount)
        
        if Config.Debug then
            print('^2[DMV]^7 Spieler ' .. xPlayer.getName() .. ' hat $' .. amount .. ' für einen Test bezahlt.')
        end
    else
        TriggerClientEvent('DarkRoses_Notify:Notify', source, 'Fahrschule', Config.Translations['not_enough_money'], 'error', 5000, '', 'error.ogg')
    end
end)

-- Theorie-Ergebnis speichern
RegisterNetEvent('dmv:saveTheoryResult', function(licenseType, passed)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        return
    end

    local identifier = xPlayer.identifier
    local score = passed and 100 or 0 -- Vereinfacht, könnte aus Client-Daten kommen
    
    MySQL.insert('INSERT INTO dmv_theory_results (identifier, license_type, passed, score) VALUES (?, ?, ?, ?)', {
        identifier, licenseType, passed and 1 or 0, score
    }, function(insertId)
        if Config.Debug then
            print('^2[DMV]^7 Theorie-Ergebnis für ' .. xPlayer.getName() .. ' gespeichert: ' .. licenseType .. ' - ' .. (passed and 'Bestanden' or 'Durchgefallen'))
        end
    end)
end)

-- Lizenz gewähren
RegisterNetEvent('dmv:grantLicense', function(licenseType)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        return
    end

    local identifier = xPlayer.identifier
    local licenseData = Config.LicenseTypes[licenseType]
    
    if not licenseData then
        return
    end

    local actualLicense = licenseData.license

    -- Prüfen ob Spieler bereits die Lizenz hat
    MySQL.query('SELECT * FROM user_licenses WHERE owner = ? AND type = ?', {
        identifier, actualLicense
    }, function(result)
        if #result > 0 then
            TriggerClientEvent('DarkRoses_Notify:Notify', source, 'Fahrschule', Config.Translations['already_have_license'], 'warning', 5000, '', 'warning.ogg')
            return
        end

        -- Lizenz hinzufügen
        MySQL.insert('INSERT INTO user_licenses (type, owner) VALUES (?, ?)', {
            actualLicense, identifier
        }, function(insertId)
            if insertId then
                -- ESX Lizenz auch im Spieler-Objekt aktualisieren
                TriggerEvent('esx_license:addLicense', source, actualLicense, function()
                    TriggerClientEvent('DarkRoses_Notify:Notify', source, 'Fahrschule', 'Herzlichen Glückwunsch! Sie haben Ihren ' .. licenseData.label .. ' erhalten!', 'success', 8000, '', 'chime.ogg')
                    
                    if Config.Debug then
                        print('^2[DMV]^7 Lizenz ' .. actualLicense .. ' an ' .. xPlayer.getName() .. ' vergeben.')
                    end
                end)
            end
        end)
    end)
end)

-- Admin Befehle (Optional)
if Config.Debug then
    -- Alle Lizenzen eines Spielers anzeigen
    RegisterCommand('dmv:licenses', function(source, args, rawCommand)
        local xPlayer = ESX.GetPlayerFromId(source)
        if not xPlayer then return end
        
        if xPlayer.getGroup() ~= 'admin' then
            return
        end

        local targetId = tonumber(args[1]) or source
        local targetPlayer = ESX.GetPlayerFromId(targetId)
        
        if not targetPlayer then
            TriggerClientEvent('chatMessage', source, 'DMV', {255, 0, 0}, 'Spieler nicht gefunden.')
            return
        end

        MySQL.query('SELECT * FROM user_licenses WHERE owner = ?', {
            targetPlayer.identifier
        }, function(licenses)
            TriggerClientEvent('chatMessage', source, 'DMV', {0, 255, 0}, 'Lizenzen für ' .. targetPlayer.getName() .. ':')
            for _, license in ipairs(licenses) do
                TriggerClientEvent('chatMessage', source, 'DMV', {255, 255, 255}, '- ' .. license.type)
            end
        end)
    end, false)

    -- Lizenz entfernen
    RegisterCommand('dmv:removelicense', function(source, args, rawCommand)
        local xPlayer = ESX.GetPlayerFromId(source)
        if not xPlayer then return end
        
        if xPlayer.getGroup() ~= 'admin' then
            return
        end

        local targetId = tonumber(args[1])
        local licenseType = args[2]
        
        if not targetId or not licenseType then
            TriggerClientEvent('chatMessage', source, 'DMV', {255, 0, 0}, 'Verwendung: /dmv:removelicense [playerid] [lizenztyp]')
            return
        end

        local targetPlayer = ESX.GetPlayerFromId(targetId)
        if not targetPlayer then
            TriggerClientEvent('chatMessage', source, 'DMV', {255, 0, 0}, 'Spieler nicht gefunden.')
            return
        end

        MySQL.update('DELETE FROM user_licenses WHERE owner = ? AND type = ?', {
            targetPlayer.identifier, licenseType
        }, function(affectedRows)
            if affectedRows > 0 then
                TriggerClientEvent('chatMessage', source, 'DMV', {0, 255, 0}, 'Lizenz ' .. licenseType .. ' von ' .. targetPlayer.getName() .. ' entfernt.')
                TriggerClientEvent('DarkRoses_Notify:Notify', targetId, 'Fahrschule', 'Ihre Lizenz ' .. licenseType .. ' wurde entzogen.', 'error', 5000, '', 'error.ogg')
            else
                TriggerClientEvent('chatMessage', source, 'DMV', {255, 0, 0}, 'Lizenz nicht gefunden.')
            end
        end)
    end, false)

    -- Lizenz hinzufügen
    RegisterCommand('dmv:addlicense', function(source, args, rawCommand)
        local xPlayer = ESX.GetPlayerFromId(source)
        if not xPlayer then return end
        
        if xPlayer.getGroup() ~= 'admin' then
            return
        end

        local targetId = tonumber(args[1])
        local licenseType = args[2]
        
        if not targetId or not licenseType then
            TriggerClientEvent('chatMessage', source, 'DMV', {255, 0, 0}, 'Verwendung: /dmv:addlicense [playerid] [lizenztyp]')
            return
        end

        local targetPlayer = ESX.GetPlayerFromId(targetId)
        if not targetPlayer then
            TriggerClientEvent('chatMessage', source, 'DMV', {255, 0, 0}, 'Spieler nicht gefunden.')
            return
        end

        MySQL.query('SELECT * FROM user_licenses WHERE owner = ? AND type = ?', {
            targetPlayer.identifier, licenseType
        }, function(result)
            if #result > 0 then
                TriggerClientEvent('chatMessage', source, 'DMV', {255, 0, 0}, 'Spieler hat bereits diese Lizenz.')
                return
            end

            MySQL.insert('INSERT INTO user_licenses (type, owner) VALUES (?, ?)', {
                licenseType, targetPlayer.identifier
            }, function(insertId)
                if insertId then
                    TriggerClientEvent('chatMessage', source, 'DMV', {0, 255, 0}, 'Lizenz ' .. licenseType .. ' an ' .. targetPlayer.getName() .. ' vergeben.')
                    TriggerClientEvent('DarkRoses_Notify:Notify', targetId, 'Fahrschule', 'Sie haben die Lizenz ' .. licenseType .. ' erhalten!', 'success', 5000, '', 'chime.ogg')
                end
            end)
        end)
    end, false)

    -- Theorie-Ergebnisse anzeigen
    RegisterCommand('dmv:theoryresults', function(source, args, rawCommand)
        local xPlayer = ESX.GetPlayerFromId(source)
        if not xPlayer then return end
        
        if xPlayer.getGroup() ~= 'admin' then
            return
        end

        local targetId = tonumber(args[1]) or source
        local targetPlayer = ESX.GetPlayerFromId(targetId)
        
        if not targetPlayer then
            TriggerClientEvent('chatMessage', source, 'DMV', {255, 0, 0}, 'Spieler nicht gefunden.')
            return
        end

        MySQL.query('SELECT * FROM dmv_theory_results WHERE identifier = ? ORDER BY date DESC LIMIT 10', {
            targetPlayer.identifier
        }, function(results)
            TriggerClientEvent('chatMessage', source, 'DMV', {0, 255, 0}, 'Letzte Theorie-Ergebnisse für ' .. targetPlayer.getName() .. ':')
            for _, result in ipairs(results) do
                local status = result.passed == 1 and 'Bestanden' or 'Durchgefallen'
                TriggerClientEvent('chatMessage', source, 'DMV', {255, 255, 255}, '- ' .. result.license_type .. ': ' .. status .. ' (' .. result.score .. '%) - ' .. result.date)
            end
        end)
    end, false)
end

-- Version Check (Optional)
CreateThread(function()
    local resourceName = GetCurrentResourceName()
    print('^2[DMV]^7 Deutsche DMV Fahrschule geladen - Version 1.0')
    print('^2[DMV]^7 Entwickelt für: ' .. resourceName)
end)