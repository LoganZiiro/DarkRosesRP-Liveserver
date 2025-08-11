local ESX = nil

-- Framework initialisieren - KORRIGIERT
Citizen.CreateThread(function()
    print("^2[DMV]^7 Versuche ESX zu laden...")
    
    -- Mehrere Methoden versuchen
    local success = false
    
    -- Methode 1: Moderne ESX
    if exports["es_extended"] and exports["es_extended"].getSharedObject then
        local status, result = pcall(function()
            return exports["es_extended"]:getSharedObject()
        end)
        if status and result then
            ESX = result
            success = true
            print("^2[DMV]^7 ESX geladen via exports (moderne Methode)")
        end
    end
    
    -- Methode 2: Alte ESX Methode
    if not success then
        TriggerEvent('esx:getSharedObject', function(obj) 
            ESX = obj 
            success = true
            print("^2[DMV]^7 ESX geladen via TriggerEvent (alte Methode)")
        end)
    end
    
    -- Warten bis ESX verfügbar ist
    local attempts = 0
    while ESX == nil and attempts < 100 do
        Citizen.Wait(100)
        attempts = attempts + 1
        if attempts % 10 == 0 then
            print("^3[DMV]^7 Warte auf ESX... Versuch " .. attempts)
        end
    end
    
    if ESX then
        print("^2[DMV]^7 ESX Server erfolgreich initialisiert")
        -- Callbacks nach ESX-Load registrieren
        RegisterCallbacks()
    else
        print("^1[DMV]^7 FEHLER: ESX konnte nicht geladen werden!")
    end
end)

-- Callbacks registrieren - NACH ESX Load
function RegisterCallbacks()
    print("^2[DMV]^7 Registriere Server-Callbacks...")
    
    -- Prüfen ob Spieler eine Lizenz hat
    ESX.RegisterServerCallback('dmv:hasLicense', function(source, cb, licenseType)
        local xPlayer = ESX.GetPlayerFromId(source)
        if not xPlayer then
            print("^1[DMV]^7 Fehler: Spieler nicht gefunden für hasLicense")
            cb(false)
            return
        end

        local identifier = xPlayer.identifier
        print("^2[DMV]^7 Prüfe Lizenz für Spieler:", identifier, "Typ:", licenseType)
        
        MySQL.query('SELECT * FROM user_licenses WHERE owner = ? AND type = ?', {
            identifier, licenseType
        }, function(result)
            local hasLicense = #result > 0
            print("^2[DMV]^7 Lizenz-Check Ergebnis:", hasLicense)
            cb(hasLicense)
        end)
    end)

    -- NEU: Prüfen ob Spieler praktische Prüfung machen kann (24h Cooldown Check)
    ESX.RegisterServerCallback('dmv:canTakePractice', function(source, cb, licenseType)
        local xPlayer = ESX.GetPlayerFromId(source)
        if not xPlayer then
            cb(false, "Spieler nicht gefunden")
            return
        end

        local identifier = xPlayer.identifier
        
        -- Prüfen ob in den letzten 24 Stunden ein praktischer Test fehlgeschlagen ist
        MySQL.query('SELECT * FROM dmv_practice_attempts WHERE identifier = ? AND license_type = ? AND passed = 0 AND date > DATE_SUB(NOW(), INTERVAL 24 HOUR) ORDER BY date DESC LIMIT 1', {
            identifier, licenseType
        }, function(result)
            if #result > 0 then
                local lastFailure = result[1]
                local timeLeft = MySQL.scalar.await('SELECT TIMESTAMPDIFF(SECOND, NOW(), DATE_ADD(?, INTERVAL 24 HOUR))', {lastFailure.date})
                
                if timeLeft > 0 then
                    local hoursLeft = math.ceil(timeLeft / 3600)
                    cb(false, "Sie müssen noch " .. hoursLeft .. " Stunde(n) warten, bevor Sie die praktische Prüfung wiederholen können.")
                    return
                end
            end
            
            cb(true, "")
        end)
    end)

    -- Spieler Lizenzen abrufen
    ESX.RegisterServerCallback('dmv:getUserLicenses', function(source, cb)
        local xPlayer = ESX.GetPlayerFromId(source)
        if not xPlayer then
            print("^1[DMV]^7 Fehler: Spieler nicht gefunden für getUserLicenses")
            cb({})
            return
        end

        local identifier = xPlayer.identifier
        print("^2[DMV]^7 Lade Lizenzen für Spieler:", identifier)
        
        -- Alle Lizenzen des Spielers abrufen
        MySQL.query('SELECT * FROM user_licenses WHERE owner = ?', {
            identifier
        }, function(licenses)
            print("^2[DMV]^7 Gefundene Lizenzen:", #licenses)
            
            -- Theorie-Ergebnisse abrufen
            MySQL.query('SELECT * FROM dmv_theory_results WHERE identifier = ? AND passed = 1', {
                identifier
            }, function(theoryResults)
                print("^2[DMV]^7 Gefundene Theorie-Ergebnisse:", #theoryResults)
                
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
                    
                    print("^2[DMV]^7 Lizenz " .. licenseKey .. ": Theorie=" .. tostring(hasTheory) .. ", Praxis=" .. tostring(hasLicense))
                end
                
                print("^2[DMV]^7 Sende Lizenz-Daten an Client:", json.encode(userLicenses))
                cb(userLicenses)
            end)
        end)
    end)

    -- Geld des Spielers abrufen
    ESX.RegisterServerCallback('dmv:getPlayerMoney', function(source, cb)
        local xPlayer = ESX.GetPlayerFromId(source)
        if not xPlayer then
            print("^1[DMV]^7 Fehler: Spieler nicht gefunden für getPlayerMoney")
            cb({money = 0, bank = 0})
            return
        end

        local money = xPlayer.getMoney()
        local bank = xPlayer.getAccount('bank').money
        
        print("^2[DMV]^7 Spieler Geld - Cash:", money, "Bank:", bank)
        
        cb({
            money = money,
            bank = bank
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
    
    print("^2[DMV]^7 Alle Server-Callbacks registriert")
end

-- Events - müssen auch nach ESX Load registriert werden
Citizen.CreateThread(function()
    -- Warten bis ESX geladen ist
    while ESX == nil do
        Citizen.Wait(100)
    end
    
    -- Events registrieren
    RegisterEvents()
end)

function RegisterEvents()
    print("^2[DMV]^7 Registriere Server-Events...")
    
    -- Geld entfernen
    RegisterNetEvent('dmv:removeMoney', function(account, amount)
        local source = source
        local xPlayer = ESX.GetPlayerFromId(source)
        
        if not xPlayer then
            print("^1[DMV]^7 Fehler: Spieler nicht gefunden für removeMoney")
            return
        end

        print("^2[DMV]^7 Entferne Geld - Konto:", account, "Betrag:", amount)

        if account == "money" then
            if xPlayer.getMoney() >= amount then
                xPlayer.removeMoney(amount)
                print("^2[DMV]^7 Bargeld entfernt:", amount)
            else
                TriggerClientEvent('esx:showNotification', source, 'Nicht genug Bargeld!')
                print("^1[DMV]^7 Nicht genug Bargeld")
            end
        elseif account == "bank" then
            if xPlayer.getAccount('bank').money >= amount then
                xPlayer.removeAccountMoney('bank', amount)
                print("^2[DMV]^7 Bank-Geld entfernt:", amount)
            else
                TriggerClientEvent('esx:showNotification', source, 'Nicht genug Geld auf der Bank!')
                print("^1[DMV]^7 Nicht genug Bank-Geld")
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
            print("^1[DMV]^7 Fehler: Spieler nicht gefunden für theoryOk")
            return
        end

        local identifier = xPlayer.identifier
        
        -- Lizenz-Typ ohne "dmv" Suffix
        local licenseType = string.gsub(license, "dmv", "")
        
        print("^2[DMV]^7 Theorie bestanden für:", licenseType, "von Spieler:", xPlayer.getName())
        
        MySQL.insert('INSERT INTO dmv_theory_results (identifier, license_type, passed, score) VALUES (?, ?, ?, ?)', {
            identifier, licenseType, 1, 100
        }, function(insertId)
            if insertId then
                print("^2[DMV]^7 Theorie-Ergebnis gespeichert mit ID:", insertId)
                
                if Config.Debug then
                    print('^2[DMV]^7 Theorie für ' .. xPlayer.getName() .. ' bestanden: ' .. licenseType)
                end
                
                TriggerClientEvent('esx:showNotification', source, 'Theorieprüfung bestanden!')
                
                -- Aktualisierte Lizenzen an Client senden
                ESX.TriggerServerCallback('dmv:getUserLicenses', source, function(licenses)
                    TriggerClientEvent('dmv:updateLicenses', source, licenses)
                end)
            else
                print("^1[DMV]^7 Fehler beim Speichern der Theorie")
            end
        end)
    end)

    -- NEU: Praktische Prüfung fehlgeschlagen - 24h Cooldown aktivieren
    RegisterNetEvent('dmv:practiceFailed', function(license, errors, reason)
        local source = source
        local xPlayer = ESX.GetPlayerFromId(source)
        
        if not xPlayer then
            print("^1[DMV]^7 Fehler: Spieler nicht gefunden für practiceFailed")
            return
        end

        local identifier = xPlayer.identifier
        
        print("^3[DMV]^7 Praktische Prüfung fehlgeschlagen für:", license, "Fehler:", errors, "Grund:", reason)
        
        -- Fehlgeschlagenen Versuch in Datenbank speichern
        MySQL.insert('INSERT INTO dmv_practice_attempts (identifier, license_type, passed, errors, failure_reason) VALUES (?, ?, ?, ?, ?)', {
            identifier, license, 0, errors, reason
        }, function(insertId)
            if insertId then
                print("^2[DMV]^7 Praktischer Test Fehlschlag gespeichert mit ID:", insertId)
                TriggerClientEvent('esx:showNotification', source, 'Praktische Prüfung nicht bestanden! Sie müssen 24 Stunden warten, bevor Sie es erneut versuchen können.')
            else
                print("^1[DMV]^7 Fehler beim Speichern des praktischen Test Fehlschlags")
            end
        end)
    end)

    -- Praktische Prüfung bestanden
    RegisterNetEvent('dmv:practiceOk', function(license)
        local source = source
        local xPlayer = ESX.GetPlayerFromId(source)
        
        if not xPlayer then
            print("^1[DMV]^7 Fehler: Spieler nicht gefunden für practiceOk")
            return
        end

        local identifier = xPlayer.identifier
        local licenseData = Config.LicenseTypes[license]
        
        if not licenseData then
            print("^1[DMV]^7 Fehler: Unbekannter Lizenz-Typ:", license)
            return
        end

        local actualLicense = licenseData.license
        
        print("^2[DMV]^7 Praktische Prüfung bestanden für:", license, "-> Lizenz:", actualLicense)

        -- Bestandenen Versuch in Datenbank speichern
        MySQL.insert('INSERT INTO dmv_practice_attempts (identifier, license_type, passed, errors) VALUES (?, ?, ?, ?)', {
            identifier, license, 1, 0
        }, function(insertId)
            print("^2[DMV]^7 Praktischer Test Erfolg gespeichert mit ID:", insertId)
        end)

        -- Prüfen ob Spieler bereits die Lizenz hat
        MySQL.query('SELECT * FROM user_licenses WHERE owner = ? AND type = ?', {
            identifier, actualLicense
        }, function(result)
            if #result > 0 then
                TriggerClientEvent('esx:showNotification', source, 'Sie haben bereits diese Lizenz!')
                print("^3[DMV]^7 Spieler hat bereits Lizenz:", actualLicense)
                return
            end

            -- Lizenz hinzufügen
            MySQL.insert('INSERT INTO user_licenses (type, owner) VALUES (?, ?)', {
                actualLicense, identifier
            }, function(insertId)
                if insertId then
                    TriggerClientEvent('esx:showNotification', source, 'Herzlichen Glückwunsch! Sie haben Ihren ' .. licenseData.label .. ' erhalten!')
                    print("^2[DMV]^7 Lizenz vergeben - ID:", insertId, "Typ:", actualLicense)
                    
                    if Config.Debug then
                        print('^2[DMV]^7 Lizenz ' .. actualLicense .. ' an ' .. xPlayer.getName() .. ' vergeben.')
                    end
                    
                    -- Aktualisierte Lizenzen an Client senden
                    ESX.TriggerServerCallback('dmv:getUserLicenses', source, function(licenses)
                        TriggerClientEvent('dmv:updateLicenses', source, licenses)
                    end)
                else
                    print("^1[DMV]^7 Fehler beim Vergeben der Lizenz")
                end
            end)
        end)
    end)

    -- Praktische Prüfung starten
    RegisterNetEvent('dmv:startPractice', function(license)
        local source = source
        local xPlayer = ESX.GetPlayerFromId(source)
        
        if not xPlayer then
            print("^1[DMV]^7 Fehler: Spieler nicht gefunden für startPractice")
            return
        end
        
        -- NEU: 24h Cooldown prüfen bevor praktische Prüfung gestartet wird
        ESX.TriggerServerCallback('dmv:canTakePractice', source, function(canTake, message)
            if not canTake then
                TriggerClientEvent('esx:showNotification', source, message)
                print("^3[DMV]^7 Praktische Prüfung verweigert für " .. xPlayer.getName() .. ": " .. message)
                return
            end
            
            print("^2[DMV]^7 Starte praktische Prüfung für:", license)
            TriggerClientEvent('dmv:startPracticalTest', source, license)
        end, license)
    end)
    
    print("^2[DMV]^7 Alle Server-Events registriert")
end

-- Automatische Bereinigung alter Einträge (täglich)
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(24 * 60 * 60 * 1000) -- Einmal täglich
        
        -- Theorie-Ergebnisse bereinigen (älter als 30 Tage und nicht bestanden)
        MySQL.Async.execute('DELETE FROM dmv_theory_results WHERE date < DATE_SUB(NOW(), INTERVAL 30 DAY) AND passed = 0', {}, function()
            print('[DMV] Alte Theorie-Ergebnisse bereinigt')
        end)
        
        -- NEU: Praktische Test Versuche bereinigen (älter als 30 Tage)
        MySQL.Async.execute('DELETE FROM dmv_practice_attempts WHERE date < DATE_SUB(NOW(), INTERVAL 30 DAY)', {}, function()
            print('[DMV] Alte praktische Test-Versuche bereinigt')
        end)
    end
end)

-- Test-Befehl für Server-Callbacks - NACH ESX Load
Citizen.CreateThread(function()
    while ESX == nil do
        Citizen.Wait(100)
    end
    
    RegisterCommand('dmvtestcb', function(source)
        print("^2[DMV]^7 Teste Server-Callbacks für Spieler:", source)
        
        ESX.TriggerServerCallback('dmv:getUserLicenses', source, function(licenses)
            print("^2[DMV]^7 getUserLicenses Callback erfolgreich:", json.encode(licenses))
            
            ESX.TriggerServerCallback('dmv:getPlayerMoney', source, function(money)
                print("^2[DMV]^7 getPlayerMoney Callback erfolgreich:", json.encode(money))
                TriggerClientEvent('chatMessage', source, 'DMV', {0, 255, 0}, 'Server-Callbacks funktionieren!')
            end)
        end)
    end, false)
end)

-- Admin Befehle (Optional) - nur wenn Debug aktiviert
Citizen.CreateThread(function()
    while ESX == nil do
        Citizen.Wait(100)
    end
    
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

        -- NEU: Praktische Test Cooldown zurücksetzen
        RegisterCommand('dmv:resetcooldown', function(source, args, rawCommand)
            local xPlayer = ESX.GetPlayerFromId(source)
            if not xPlayer then return end
            
            if xPlayer.getGroup() ~= 'admin' then
                return
            end

            local targetId = tonumber(args[1])
            local licenseType = args[2]
            
            if not targetId or not licenseType then
                TriggerClientEvent('chatMessage', source, 'DMV', {255, 0, 0}, 'Verwendung: /dmv:resetcooldown [playerid] [lizenztyp]')
                return
            end

            local targetPlayer = ESX.GetPlayerFromId(targetId)
            if not targetPlayer then
                TriggerClientEvent('chatMessage', source, 'DMV', {255, 0, 0}, 'Spieler nicht gefunden.')
                return
            end

            MySQL.update('DELETE FROM dmv_practice_attempts WHERE identifier = ? AND license_type = ? AND passed = 0', {
                targetPlayer.identifier, licenseType
            }, function(affectedRows)
                if affectedRows > 0 then
                    TriggerClientEvent('chatMessage', source, 'DMV', {0, 255, 0}, 'Praktische Test Cooldown für ' .. targetPlayer.getName() .. ' (' .. licenseType .. ') zurückgesetzt.')
                    TriggerClientEvent('esx:showNotification', targetId, 'Ihr praktische Test Cooldown wurde zurückgesetzt.')
                else
                    TriggerClientEvent('chatMessage', source, 'DMV', {255, 0, 0}, 'Kein aktiver Cooldown gefunden.')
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
end)

-- Version Check und Startup
CreateThread(function()
    -- Warten bis ESX geladen ist
    while ESX == nil do
        Citizen.Wait(100)
    end
    
    local resourceName = GetCurrentResourceName()
    print('^2[DMV]^7 Deutsche DMV Fahrschule geladen - Version 1.1 (mit 24h Cooldown)')
    print('^2[DMV]^7 Entwickelt für: ' .. resourceName)
    print('^2[DMV]^7 Debug-Modus:', Config.Debug and "AN" or "AUS")
    print('^2[DMV]^7 ESX Status: Verbunden und funktionsfähig')
    print('^2[DMV]^7 Praktische Prüfung 24h Cooldown: AKTIVIERT')
end)