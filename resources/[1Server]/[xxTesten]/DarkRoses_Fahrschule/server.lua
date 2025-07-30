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

-- Spieler Lizenzen abrufen
ESX.RegisterServerCallback('dmv:getUserLicenses', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then
        cb({})
        return
    end

    local identifier = xPlayer.identifier
    
    -- Alle Lizenzen des Spielers abrufen
    MySQL.query('SELECT * FROM user_licenses WHERE owner = ?', {
        identifier
    }, function(licenses)
        -- Theorie-Ergebnisse abrufen
        MySQL.query('SELECT * FROM dmv_theory_results WHERE identifier = ? AND passed = 1', {
            identifier
        }, function(theoryResults)
            local userLicenses = {}
            
            -- Verfügbare Lizenztypen durchgehen
            for licenseKey, licenseData in pairs(Config.LicenseTypes) do
                local hasLicense = false
                local hasTheory = false
                
                -- Prüfen ob Spieler die Lizenz hat
                for _, license in ipairs(licenses) do
                    if license.type == licenseData.license then
                        hasLicense = true
                        break
                    end
                end
                
                -- Prüfen ob Spieler die Theorie bestanden hat
                for _, theory in ipairs(theoryResults) do
                    if theory.license_type == licenseKey then
                        hasTheory = true
                        break
                    end
                end
                
                table.insert(userLicenses, {
                    id = licenseKey,
                    theory = hasTheory,
                    practice = hasLicense
                })
            end
            
            cb(userLicenses)
        end)
    end)
end)

-- Geld des Spielers abrufen
ESX.RegisterServerCallback('dmv:getPlayerMoney', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then
        cb({money = 0, bank = 0})
        return
    end

    cb({
        money = xPlayer.getMoney(),
        bank = xPlayer.getAccount('bank').money
    })
end)

-- Prüfen ob Spieler genug Geld hat
ESX.RegisterServerCallback('dmv:canAfford', function(source, cb, amount)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then
        cb(false)
        return
    end

    local totalMoney = xPlayer.getMoney() + xPlayer.getAccount('bank').money
    cb(totalMoney >= amount)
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

-- Geld entfernen
RegisterNetEvent('dmv:removeMoney', function(account, amount)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        return
    end

    if account == "money" then
        if xPlayer.getMoney() >= amount then
            xPlayer.removeMoney(amount)
        else
            TriggerClientEvent('esx:showNotification', source, 'Nicht genug Bargeld!')
        end
    elseif account == "bank" then
        if xPlayer.getAccount('bank').money >= amount then
            xPlayer.removeAccountMoney('bank', amount)
        else
            TriggerClientEvent('esx:showNotification', source, 'Nicht genug Geld auf der Bank!')
        end
    end
    
    if Config.Debug then
        print('^2[DMV]^7 Spieler ' .. xPlayer.getName() .. ' hat $' .. amount .. ' bezahlt (' .. account .. ').')
    end
end)

-- Theorie bestanden
RegisterNetEvent('dmv:theoryOk', function(license)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        return
    end

    local identifier = xPlayer.identifier
    
    -- Lizenz-Typ ohne "dmv" Suffix
    local licenseType = string.gsub(license, "dmv", "")
    
    MySQL.insert('INSERT INTO dmv_theory_results (identifier, license_type, passed, score) VALUES (?, ?, ?, ?)', {
        identifier, licenseType, 1, 100
    }, function(insertId)
        if Config.Debug then
            print('^2[DMV]^7 Theorie für ' .. xPlayer.getName() .. ' bestanden: ' .. licenseType)
        end
        
        TriggerClientEvent('esx:showNotification', source, 'Theorieprüfung bestanden!')
        
        -- Aktualisierte Lizenzen an Client senden
        ESX.TriggerServerCallback('dmv:getUserLicenses', source, function(licenses)
            TriggerClientEvent('dmv:updateLicenses', source, licenses)
        end)
    end)
end)

-- Praktische Prüfung bestanden
RegisterNetEvent('dmv:practiceOk', function(license)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        return
    end

    local identifier = xPlayer.identifier
    local licenseData = Config.LicenseTypes[license]
    
    if not licenseData then
        return
    end

    local actualLicense = licenseData.license

    -- Prüfen ob Spieler bereits die Lizenz hat
    MySQL.query('SELECT * FROM user_licenses WHERE owner = ? AND type = ?', {
        identifier, actualLicense
    }, function(result)
        if #result > 0 then
            TriggerClientEvent('esx:showNotification', source, 'Sie haben bereits diese Lizenz!')
            return
        end

        -- Lizenz hinzufügen
        MySQL.insert('INSERT INTO user_licenses (type, owner) VALUES (?, ?)', {
            actualLicense, identifier
        }, function(insertId)
            if insertId then
                TriggerClientEvent('esx:showNotification', source, 'Herzlichen Glückwunsch! Sie haben Ihren ' .. licenseData.label .. ' erhalten!')
                
                if Config.Debug then
                    print('^2[DMV]^7 Lizenz ' .. actualLicense .. ' an ' .. xPlayer.getName() .. ' vergeben.')
                end
                
                -- Aktualisierte Lizenzen an Client senden
                ESX.TriggerServerCallback('dmv:getUserLicenses', source, function(licenses)
                    TriggerClientEvent('dmv:updateLicenses', source, licenses)
                end)
            end
        end)
    end)
end)

-- Praktische Prüfung starten
RegisterNetEvent('dmv:startPractice', function(license)
    local source = source
    TriggerClientEvent('dmv:startPracticalTest', source, license)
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
                TriggerClientEvent('esx:showNotification', targetId, 'Ihre Lizenz ' .. licenseType .. ' wurde entzogen.')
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
                    TriggerClientEvent('esx:showNotification', targetId, 'Sie haben die Lizenz ' .. licenseType .. ' erhalten!')
                end
            end)
        end)
    end, false)
end

-- Version Check (Optional)
CreateThread(function()
    local resourceName = GetCurrentResourceName()
    print('^2[DMV]^7 Deutsche DMV Fahrschule geladen - Version 1.0')
    print('^2[DMV]^7 Entwickelt für: ' .. resourceName)
end)