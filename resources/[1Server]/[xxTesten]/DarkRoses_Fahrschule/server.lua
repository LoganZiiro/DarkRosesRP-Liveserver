local ESX = nil

-- Framework initialisieren - KORRIGIERT UND VEREINFACHT
print("^2[DMV]^7 Server startet...")

-- Versuche ESX zu laden
if exports["es_extended"] and exports["es_extended"].getSharedObject then
    local status, result = pcall(function()
        return exports["es_extended"]:getSharedObject()
    end)
    if status and result then
        ESX = result
        print("^2[DMV]^7 ESX geladen via exports")
    end
else
    -- Fallback für ältere ESX Versionen
    TriggerEvent('esx:getSharedObject', function(obj) 
        ESX = obj 
        print("^2[DMV]^7 ESX geladen via TriggerEvent")
    end)
end

-- Warten bis ESX verfügbar ist
Citizen.CreateThread(function()
    local attempts = 0
    while ESX == nil and attempts < 50 do
        Citizen.Wait(100)
        attempts = attempts + 1
        if attempts % 10 == 0 then
            print("^3[DMV]^7 Warte auf ESX... Versuch " .. attempts)
        end
    end
    
    if ESX then
        print("^2[DMV]^7 ESX Server erfolgreich initialisiert")
        RegisterCallbacksAndEvents()
    else
        print("^1[DMV]^7 FEHLER: ESX konnte nicht geladen werden!")
    end
end)

-- HILFSFUNKTION: Benutzer-Lizenzen abrufen und updaten
function GetUserLicensesAndUpdate(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end
    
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
            
            TriggerClientEvent('dmv:updateLicenses', source, userLicenses)
            print("^2[DMV]^7 Lizenz-Update an Client gesendet")
        end)
    end)
end

-- Alle Callbacks und Events in einer Funktion
function RegisterCallbacksAndEvents()
    print("^2[DMV]^7 Registriere Server-Callbacks und Events...")
    
    -- =============== CALLBACKS ===============
    
    -- Spieler Lizenzen abrufen
    ESX.RegisterServerCallback('dmv:getUserLicenses', function(source, cb)
        print("^2[DMV]^7 SERVER CALLBACK: getUserLicenses für Spieler " .. source)
        local xPlayer = ESX.GetPlayerFromId(source)
        if not xPlayer then
            print("^1[DMV]^7 FEHLER: Spieler " .. source .. " nicht gefunden")
            cb({})
            return
        end

        local identifier = xPlayer.identifier
        print("^2[DMV]^7 Lade Lizenzen für Identifier:", identifier)
        
        -- Alle Lizenzen des Spielers abrufen
        MySQL.query('SELECT * FROM user_licenses WHERE owner = ?', {
            identifier
        }, function(licenses)
            print("^2[DMV]^7 Gefundene user_licenses:", #licenses)
            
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
        print("^2[DMV]^7 SERVER CALLBACK: getPlayerMoney für Spieler " .. source)
        local xPlayer = ESX.GetPlayerFromId(source)
        if not xPlayer then
            print("^1[DMV]^7 FEHLER: Spieler " .. source .. " nicht gefunden für getPlayerMoney")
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

    -- NEU: Cooldown-Check für praktische Prüfung
    ESX.RegisterServerCallback('dmv:canTakePractice', function(source, cb, licenseType)
        print("^2[DMV]^7 SERVER CALLBACK: canTakePractice für Spieler " .. source .. ", Lizenz: " .. tostring(licenseType))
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
                print("^3[DMV]^7 Cooldown aktiv für Spieler " .. source .. ", Lizenz: " .. licenseType)
                local lastFailure = result[1]
                local timeLeft = MySQL.scalar.await('SELECT TIMESTAMPDIFF(SECOND, NOW(), DATE_ADD(?, INTERVAL 24 HOUR))', {lastFailure.date})
                
                if timeLeft > 0 then
                    local hoursLeft = math.ceil(timeLeft / 3600)
                    cb(false, "Sie müssen noch " .. hoursLeft .. " Stunde(n) warten, bevor Sie die praktische Prüfung wiederholen können.")
                    return
                end
            end
            
            print("^2[DMV]^7 Praktische Prüfung erlaubt für Spieler " .. source .. ", Lizenz: " .. licenseType)
            cb(true, "")
        end)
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
    
    -- =============== EVENTS ===============
    
    -- Geld entfernen
    RegisterNetEvent('dmv:removeMoney', function(account, amount)
        local source = source
        print("^2[DMV]^7 SERVER EVENT: removeMoney - Spieler " .. source .. ", Konto: " .. account .. ", Betrag: " .. amount)
        local xPlayer = ESX.GetPlayerFromId(source)
        
        if not xPlayer then
            print("^1[DMV]^7 FEHLER: Spieler " .. source .. " nicht gefunden für removeMoney")
            return
        end

        if account == "money" then
            if xPlayer.getMoney() >= amount then
                xPlayer.removeMoney(amount)
                print("^2[DMV]^7 Bargeld entfernt:", amount)
            else
                TriggerClientEvent('showNotification', source, 'Fahrschule', 'Nicht genug Bargeld!', 'error', 5000)
                print("^1[DMV]^7 Nicht genug Bargeld")
            end
        elseif account == "bank" then
            if xPlayer.getAccount('bank').money >= amount then
                xPlayer.removeAccountMoney('bank', amount)
                print("^2[DMV]^7 Bank-Geld entfernt:", amount)
            else
                TriggerClientEvent('showNotification', source, 'Fahrschule', 'Nicht genug Geld auf der Bank!', 'error', 5000)
                print("^1[DMV]^7 Nicht genug Bank-Geld")
            end
        end
        
        if Config.Debug then
            print('^2[DMV]^7 Spieler ' .. xPlayer.getName() .. ' hat $' .. amount .. ' bezahlt (' .. account .. ').')
        end
    end)

    -- KORRIGIERT: Theorie bestanden
    RegisterNetEvent('dmv:theoryOk', function(license)
        local source = source
        print("^2[DMV]^7 SERVER EVENT: theoryOk - Spieler " .. source .. ", Lizenz: " .. license)
        local xPlayer = ESX.GetPlayerFromId(source)
        
        if not xPlayer then
            print("^1[DMV]^7 FEHLER: Spieler " .. source .. " nicht gefunden für theoryOk")
            return
        end

        local identifier = xPlayer.identifier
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
                
                TriggerClientEvent('showNotification', source, 'Fahrschule', 'Theorieprüfung bestanden!', 'success', 5000)
                
                -- FIX: Direkte Funktion statt ESX.TriggerServerCallback
                GetUserLicensesAndUpdate(source)
            else
                print("^1[DMV]^7 Fehler beim Speichern der Theorie")
            end
        end)
    end)

    -- KORRIGIERT: Praktische Prüfung starten
    RegisterNetEvent('dmv:startPractice', function(license)
        local source = source
        print("^2[DMV]^7 SERVER EVENT: startPractice - Spieler " .. source .. ", Lizenz: " .. license)
        local xPlayer = ESX.GetPlayerFromId(source)
        
        if not xPlayer then
            print("^1[DMV]^7 FEHLER: Spieler " .. source .. " nicht gefunden für startPractice")
            return
        end
        
        print("^2[DMV]^7 Prüfe Cooldown für Spieler " .. source .. ", Lizenz: " .. license)
        
        -- Direkte MySQL Abfrage statt Callback
        local identifier = xPlayer.identifier
        
        MySQL.query('SELECT * FROM dmv_practice_attempts WHERE identifier = ? AND license_type = ? AND passed = 0 AND date > DATE_SUB(NOW(), INTERVAL 24 HOUR) ORDER BY date DESC LIMIT 1', {
            identifier, license
        }, function(result)
            if #result > 0 then
                print("^3[DMV]^7 Cooldown aktiv für Spieler " .. source .. ", Lizenz: " .. license)
                local lastFailure = result[1]
                local timeLeft = MySQL.scalar.await('SELECT TIMESTAMPDIFF(SECOND, NOW(), DATE_ADD(?, INTERVAL 24 HOUR))', {lastFailure.date})
                
                if timeLeft > 0 then
                    local hoursLeft = math.ceil(timeLeft / 3600)
                    local message = "Sie müssen noch " .. hoursLeft .. " Stunde(n) warten, bevor Sie die praktische Prüfung wiederholen können."
                    TriggerClientEvent('showNotification', source, 'Fahrschule', message, 'warning', 5000)
                    print("^3[DMV]^7 Praktische Prüfung verweigert für " .. xPlayer.getName() .. ": " .. message)
                    -- UI wieder öffnen wenn verweigert
                    TriggerClientEvent('dmv:reopenUI', source)
                    return
                end
            end
            
            print("^2[DMV]^7 Starte praktische Prüfung für Spieler " .. source .. ", Lizenz: " .. license)
            TriggerClientEvent('dmv:startPracticalTest', source, license)
        end)
    end)

    -- NEU: Praktische Prüfung fehlgeschlagen - 24h Cooldown aktivieren
    RegisterNetEvent('dmv:practiceFailed', function(license, errors, reason)
        local source = source
        print("^2[DMV]^7 SERVER EVENT: practiceFailed - Spieler " .. source .. ", Lizenz: " .. license .. ", Fehler: " .. errors .. ", Grund: " .. reason)
        local xPlayer = ESX.GetPlayerFromId(source)
        
        if not xPlayer then
            print("^1[DMV]^7 FEHLER: Spieler " .. source .. " nicht gefunden für practiceFailed")
            return
        end

        local identifier = xPlayer.identifier
        
        -- Fehlgeschlagenen Versuch in Datenbank speichern
        MySQL.insert('INSERT INTO dmv_practice_attempts (identifier, license_type, passed, errors, failure_reason) VALUES (?, ?, ?, ?, ?)', {
            identifier, license, 0, errors, reason
        }, function(insertId)
            if insertId then
                print("^2[DMV]^7 Praktischer Test Fehlschlag gespeichert mit ID:", insertId)
                TriggerClientEvent('showNotification', source, 'Fahrschule', 'Praktische Prüfung nicht bestanden! Sie müssen 24 Stunden warten, bevor Sie es erneut versuchen können.', 'error', 5000)
            else
                print("^1[DMV]^7 Fehler beim Speichern des praktischen Test Fehlschlags")
            end
        end)
    end)

    -- KORRIGIERT: Praktische Prüfung bestanden
    RegisterNetEvent('dmv:practiceOk', function(license)
        local source = source
        print("^2[DMV]^7 SERVER EVENT: practiceOk - Spieler " .. source .. ", Lizenz: " .. license)
        local xPlayer = ESX.GetPlayerFromId(source)
        
        if not xPlayer then
            print("^1[DMV]^7 FEHLER: Spieler " .. source .. " nicht gefunden für practiceOk")
            return
        end

        local identifier = xPlayer.identifier
        local licenseData = Config.LicenseTypes[license]
        
        if not licenseData then
            print("^1[DMV]^7 FEHLER: Unbekannter Lizenz-Typ:", license)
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
                TriggerClientEvent('showNotification', source, 'Fahrschule', 'Sie haben bereits diese Lizenz!', 'warning', 5000)
                print("^3[DMV]^7 Spieler hat bereits Lizenz:", actualLicense)
                return
            end

            -- Lizenz hinzufügen
            MySQL.insert('INSERT INTO user_licenses (type, owner) VALUES (?, ?)', {
                actualLicense, identifier
            }, function(insertId)
                if insertId then
                    TriggerClientEvent('showNotification', source, 'Fahrschule', 'Herzlichen Glückwunsch! Sie haben Ihren ' .. licenseData.label .. ' erhalten!', 'success', 5000)
                    print("^2[DMV]^7 Lizenz vergeben - ID:", insertId, "Typ:", actualLicense)
                    
                    if Config.Debug then
                        print('^2[DMV]^7 Lizenz ' .. actualLicense .. ' an ' .. xPlayer.getName() .. ' vergeben.')
                    end
                    
                    -- FIX: Direkte Funktion statt ESX.TriggerServerCallback
                    GetUserLicensesAndUpdate(source)
                else
                    print("^1[DMV]^7 Fehler beim Vergeben der Lizenz")
                end
            end)
        end)
    end)
    
    print("^2[DMV]^7 Alle Server-Callbacks und Events registriert")
end

-- Automatische Bereinigung alter Einträge (täglich)
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(24 * 60 * 60 * 1000) -- Einmal täglich
        
        -- Theorie-Ergebnisse bereinigen (älter als 30 Tage und nicht bestanden)
        MySQL.Async.execute('DELETE FROM dmv_theory_results WHERE date < DATE_SUB(NOW(), INTERVAL 30 DAY) AND passed = 0', {}, function(affectedRows)
            if affectedRows > 0 then
                print('[DMV] Alte Theorie-Ergebnisse bereinigt: ' .. affectedRows .. ' Einträge')
            end
        end)
        
        -- NEU: Praktische Test Versuche bereinigen (älter als 30 Tage)
        MySQL.Async.execute('DELETE FROM dmv_practice_attempts WHERE date < DATE_SUB(NOW(), INTERVAL 30 DAY)', {}, function(affectedRows)
            if affectedRows > 0 then
                print('[DMV] Alte praktische Test-Versuche bereinigt: ' .. affectedRows .. ' Einträge')
            end
        end)
    end
end)

-- Test-Befehl für Server-Callbacks
RegisterCommand('dmvtest', function(source)
    if source == 0 then -- Console
        print("^2[DMV]^7 Server Test - ESX Status:", ESX and "GELADEN" or "NICHT GELADEN")
        print("^2[DMV]^7 Config geladen:", Config and "JA" or "NEIN")
        if Config then
            print("^2[DMV]^7 Lizenztypen verfügbar:", json.encode(Config.LicenseTypes))
            print("^2[DMV]^7 Route Wegpunkte:", #Config.PracticalTest.route)
        end
        return
    end
    
    print("^2[DMV]^7 Teste Server für Spieler:", source)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer then
        print("^2[DMV]^7 Spieler gefunden:", xPlayer.getName(), "ID:", xPlayer.identifier)
        TriggerClientEvent('chatMessage', source, 'DMV', {0, 255, 0}, 'Server funktioniert! ESX: ' .. (ESX and "OK" or "FEHLER"))
    else
        print("^1[DMV]^7 Spieler nicht gefunden:", source)
    end
end, false)

-- Version Check und Startup
CreateThread(function()
    -- Warten bis ESX geladen ist
    while ESX == nil do
        Citizen.Wait(100)
    end
    
    local resourceName = GetCurrentResourceName()
    print('^2[DMV]^7 =================================')
    print('^2[DMV]^7 Deutsche DMV Fahrschule geladen')
    print('^2[DMV]^7 Version: 1.4 (FIXED)')
    print('^2[DMV]^7 Entwickelt für: ' .. resourceName)
    print('^2[DMV]^7 ESX Status: Verbunden und funktionsfähig')
    print('^2[DMV]^7 Debug-Modus: ' .. (Config.Debug and "AN" or "AUS"))
    print('^2[DMV]^7 Praktische Prüfung 24h Cooldown: AKTIVIERT')
    print('^2[DMV]^7 Erweiterte Features: ALLE AKTIV')
    print('^2[DMV]^7 - Detaillierte Route mit Geschwindigkeitszonen')
    print('^2[DMV]^7 - NPC Prüfer für Auto/LKW')
    print('^2[DMV]^7 - Folge-Fahrzeug für Motorrad')
    print('^2[DMV]^7 - Spawn-Platz Prüfung mit Backup')
    print('^2[DMV]^7 - Alle 3 Sekunden Geschwindigkeitsprüfung')
    print('^2[DMV]^7 - Fahrzeugschaden-Erkennung')
    print('^2[DMV]^7 - Fahrer-Validierung')
    print('^2[DMV]^7 PROBLEM BEHOBEN: TriggerServerCallback entfernt')
    print('^2[DMV]^7 =================================')
    
    -- Test ob Config korrekt geladen wurde
    if Config and Config.PracticalTest and Config.PracticalTest.route then
        print('^2[DMV]^7 Route geladen: ' .. #Config.PracticalTest.route .. ' Wegpunkte')
    else
        print('^1[DMV]^7 WARNUNG: Config oder Route nicht korrekt geladen!')
    end
end)