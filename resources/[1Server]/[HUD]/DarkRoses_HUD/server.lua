ESX = nil
ESX = exports['es_extended']:getSharedObject()

-- Tabelle, um den Anschnallstatus aller Spieler zu speichern
local seatbeltStatus = {}

-- Server-seitige Benachrichtigungsfunktion, die DarkRoses_Notify verwendet
function NotifyPlayer(playerId, message, type)
    -- Standard-Werte festlegen
    local title = "System"
    local notifyType = type or "primary"
    local length = 5000
    local icon = nil
    local sound = nil
    
    -- Icon basierend auf Typ auswählen
    if notifyType == "success" then
        icon = "fa-circle-check"
        sound = "chime.ogg"
    elseif notifyType == "error" then
        icon = "fa-circle-exclamation"
        sound = "error.ogg"
    elseif notifyType == "warning" then
        icon = "fa-triangle-exclamation"
        sound = "warning.ogg"
    elseif notifyType == "primary" then
        icon = "fa-info-circle"
        sound = "click.ogg"
    end
    
    -- Notify an Client senden
    TriggerClientEvent('DarkRoses_Notify:Notify', playerId, title, message, notifyType, length, icon, sound)
end

-- Funktion zur Zuweisung einer zufälligen Blutgruppe basierend auf den konfigurierten Prozentsätzen
function AssignRandomBloodType()
    local random = math.random(1, 100)
    local cumulativePercentage = 0
    
    for i = 1, 8 do
        cumulativePercentage = cumulativePercentage + (Config.BloodTypes[i].percentage or 0)
        if random <= cumulativePercentage then
            return i
        end
    end
    
    -- Fallback für den unwahrscheinlichen Fall, dass die Prozentsätze nicht 100% ergeben
    return 1 -- Verwende A+ als Fallback
end

-- Verbesserte Blutgruppen-Zuweisung und Synchronisierung
RegisterNetEvent('DarkRoses_Bloodgroup')
AddEventHandler('DarkRoses_Bloodgroup', function(state)
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)
    
    -- Warte, bis der Spieler vollständig verbunden ist
    Citizen.Wait(2000)
    
    if xPlayer then
        -- Überprüfe, ob der Spieler bereits eine Blutgruppe hat
        MySQL.Async.fetchScalar('SELECT bloodtype FROM users WHERE identifier = @identifier', {
            ['@identifier'] = xPlayer.identifier
        }, function(result)
            local bloodType = tonumber(result) or 0
            
            -- Nur wenn bloodtype 0 ist, eine neue Blutgruppe zuweisen
            if bloodType == 0 then
                -- Zuweisung einer neuen Blutgruppe basierend auf den konfigurierten Prozentsätzen
                bloodType = AssignRandomBloodType()
                
                -- Speichere die neue Blutgruppe in der Datenbank
                MySQL.Async.execute('UPDATE users SET bloodtype = @bloodtype WHERE identifier = @identifier', {
                    ['@bloodtype'] = bloodType,
                    ['@identifier'] = xPlayer.identifier
                }, function()
                    --print("Neue Blutgruppe für Spieler " .. _source .. ": " .. Config.BloodTypes[bloodType].name)
                    
                    -- Informiere den Client über die Blutgruppe
                    TriggerClientEvent('Lux_hudv2:UpdateBloodType', _source, bloodType)
                    
                    -- Notify über neu zugewiesene Blutgruppe
                    NotifyPlayer(_source, "Dir wurde die Blutgruppe " .. Config.BloodTypes[bloodType].name .. " zugewiesen.", "primary")
                end)
            else
                -- Selbst wenn die Blutgruppe bereits existiert, sende sie zur Synchronisierung
                TriggerClientEvent('Lux_hudv2:UpdateBloodType', _source, bloodType)
            end
        end)
    end
end)

-- Initialisiert den Seatbelt-Bloodgruppen-Status
AddEventHandler('playerJoining', function()
    local _source = source
    
    -- Warte, bis der Spieler vollständig verbunden ist
    Citizen.Wait(5000)
    
    local xPlayer = ESX.GetPlayerFromId(_source)
    if xPlayer then
        -- Überprüfe, ob der Spieler bereits eine Blutgruppe hat
        MySQL.Async.fetchScalar('SELECT bloodtype FROM users WHERE identifier = @identifier', {
            ['@identifier'] = xPlayer.identifier
        }, function(result)
            local bloodType = tonumber(result) or 0
            
            -- Nur wenn bloodtype 0 ist, eine neue Blutgruppe zuweisen
            if bloodType == 0 then
                -- Zuweisung einer neuen Blutgruppe basierend auf den konfigurierten Prozentsätzen
                bloodType = AssignRandomBloodType()
                
                -- Speichere die neue Blutgruppe in der Datenbank
                MySQL.Async.execute('UPDATE users SET bloodtype = @bloodtype WHERE identifier = @identifier', {
                    ['@bloodtype'] = bloodType,
                    ['@identifier'] = xPlayer.identifier
                }, function()
                    print("Neue Blutgruppe für Spieler " .. _source .. ": " .. Config.BloodTypes[bloodType].name)
                    
                    -- Informiere den Client über die Blutgruppe
                    TriggerClientEvent('Lux_hudv2:UpdateBloodType', _source, bloodType)
                    
                    -- Notify über die zugewiesene Blutgruppe
                    NotifyPlayer(_source, "Dir wurde die Blutgruppe " .. Config.BloodTypes[bloodType].name .. " zugewiesen.", "primary")
                end)
            else
                -- Selbst wenn die Blutgruppe bereits existiert, sende sie zur Synchronisierung
                TriggerClientEvent('Lux_hudv2:UpdateBloodType', _source, bloodType)
            end
        end)
        
        -- Lade Seatbelt-Status aus der Datenbank
        MySQL.Async.fetchScalar('SELECT seatbelt FROM users WHERE identifier = @identifier', {
            ['@identifier'] = xPlayer.identifier
        }, function(result)
            if result ~= nil then
                seatbeltStatus[_source] = result
                print("Spieler " .. _source .. " Seatbelt-Status aus DB geladen: " .. result)
            else
                seatbeltStatus[_source] = 0
                print("Spieler " .. _source .. " kein Seatbelt-Status in DB gefunden, Standard: 0")
            end
            
            -- Synchronisiere mit dem Client
            TriggerClientEvent('Lux_hudv2:SyncSeatbelt', _source, _source, seatbeltStatus[_source])
        end)
    else
        seatbeltStatus[_source] = 0 -- Default
    end
end)

-- Event zum Aktualisieren des Anschnallstatus
RegisterNetEvent('Lux_hudv2:SetSeatbeltStatus')
AddEventHandler('Lux_hudv2:SetSeatbeltStatus', function(state)
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)
    
    if xPlayer then
        -- Aktualisiere Status im Server-Cache
        seatbeltStatus[_source] = state
        
        -- Speichere Status in der Datenbank
        MySQL.Async.execute('UPDATE users SET seatbelt = @seatbelt WHERE identifier = @identifier', {
            ['@seatbelt'] = state,
            ['@identifier'] = xPlayer.identifier
        }, function(rowsChanged)
            print("Spieler " .. _source .. " Seatbelt-Status in DB aktualisiert: " .. state)
        end)
        
        -- Synchronisiere mit allen Clients
        TriggerClientEvent('Lux_hudv2:SyncSeatbelt', -1, _source, state)
    end
end)

-- Callback, um den aktuellen Anschnallstatus eines Spielers abzurufen
ESX.RegisterServerCallback('Lux_hudv2:GetSeatbeltStatus', function(source, cb)
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)
    
    -- Falls noch nicht im Cache
    if seatbeltStatus[_source] == nil and xPlayer then
        -- Versuche aus der Datenbank zu laden
        MySQL.Async.fetchScalar('SELECT seatbelt FROM users WHERE identifier = @identifier', {
            ['@identifier'] = xPlayer.identifier
        }, function(result)
            if result ~= nil then
                seatbeltStatus[_source] = result
                cb(result)
            else
                seatbeltStatus[_source] = 0
                cb(0)
            end
        end)
    else
        -- Aus dem Cache zurückgeben
        cb(seatbeltStatus[_source] or 0)
    end
end)

-- Verbesserte Callback-Funktion für die Blutgruppe
ESX.RegisterServerCallback('Lux_hudv2:GetBloodType', function(source, cb)
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)
    
    if xPlayer then
        MySQL.Async.fetchScalar('SELECT bloodtype FROM users WHERE identifier = @identifier', {
            ['@identifier'] = xPlayer.identifier
        }, function(result)
            local bloodType = tonumber(result) or 0
            
            if bloodType > 0 and bloodType <= 8 then
                -- Wenn ein gültiger Bluttyp gefunden wurde
                cb(bloodType)
            else
                -- Nur wenn keine Blutgruppe oder ungültige Blutgruppe gefunden wurde, eine neue zuweisen
                local newBloodType = AssignRandomBloodType()
                
                -- Die neue Blutgruppe in der Datenbank speichern
                MySQL.Async.execute('UPDATE users SET bloodtype = @bloodtype WHERE identifier = @identifier', {
                    ['@bloodtype'] = newBloodType,
                    ['@identifier'] = xPlayer.identifier
                }, function()
                    print("Neue Blutgruppe für Spieler " .. _source .. " zugewiesen: " .. Config.BloodTypes[newBloodType].name)
                    
                    -- Informiere den Client über die neue Blutgruppe
                    TriggerClientEvent('Lux_hudv2:UpdateBloodType', _source, newBloodType)
                    
                    -- Notify über neu zugewiesene Blutgruppe
                    NotifyPlayer(_source, "Dir wurde die Blutgruppe " .. Config.BloodTypes[newBloodType].name .. " zugewiesen.", "primary")
                    
                    cb(newBloodType)
                end)
            end
        end)
    else
        -- Fallback, wenn kein xPlayer vorhanden ist
        cb(1) -- Benutze A+ als Standard-Fallback
    end
end)

ESX.RegisterServerCallback('Lux_hudv2:Getmoney', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer ~= nil then 
        local xMoney = xPlayer.getAccount('money').money

        cb(xMoney)
    end
end)

if Config.useMilage then 
    ESX.RegisterServerCallback('Lux_hudv2:GetKM', function(source, cb, plate)
        MySQL.Async.fetchAll('SELECT * FROM owned_vehicles WHERE plate = @plate', {
            ['@plate'] = plate,
        }, function(result)
            if (#result > 0) then
                cb(result[1].milage)
            else 
                cb(0)
            end
        end)
    end)
end

-- Admin-Befehl, um Blutgruppen-Statistik zu sehen
ESX.RegisterCommand('bloodstats', 'admin', function(xPlayer, args, showError)
    MySQL.Async.fetchAll('SELECT bloodtype, COUNT(*) as count FROM users GROUP BY bloodtype ORDER BY bloodtype', {}, function(results)
        local totalPlayers = 0
        local stats = {}
        
        -- Initialisiere Statistik für alle Blutgruppen mit 0
        for i = 1, 8 do
            stats[i] = 0
        end
        
        -- Fülle die tatsächlichen Werte ein
        for _, row in ipairs(results) do
            local bloodType = tonumber(row.bloodtype)
            local count = tonumber(row.count)
            
            if bloodType >= 1 and bloodType <= 8 then
                stats[bloodType] = count
                totalPlayers = totalPlayers + count
            end
        end
        
        -- Baue eine Nachricht für den Admin
        local message = "Blutgruppen-Statistik (Gesamt: " .. totalPlayers .. " Spieler):\n"
        
        for i = 1, 8 do
            local percentage = totalPlayers > 0 and math.floor((stats[i] / totalPlayers) * 100) or 0
            local targetPercentage = Config.BloodTypes[i].percentage or 0
            local diff = percentage - targetPercentage
            
            message = message .. Config.BloodTypes[i].name .. ": " .. stats[i] .. " Spieler (" .. percentage .. "%) "
            
            if diff > 2 then
                message = message .. "[Ziel: " .. targetPercentage .. "%, zu viele]\n"
            elseif diff < -2 then
                message = message .. "[Ziel: " .. targetPercentage .. "%, zu wenige]\n"
            else
                message = message .. "[Ziel: " .. targetPercentage .. "%, ideal]\n"
            end
        end
        
        -- Sende Nachricht an den Admin mit DarkRoses_Notify
        NotifyPlayer(xPlayer.source, message, "primary")
    end)
end, false)

-- Admin-Befehl, um Blutgruppen aller Spieler basierend auf dem Prozentwert neu zu verteilen
ESX.RegisterCommand('redistributeblood', 'admin', function(xPlayer, args, showError)
    MySQL.Async.fetchAll('SELECT identifier FROM users', {}, function(users)
        local totalUsers = #users
        local assignedBloodTypes = {}
        
        -- Berechne, wie viele Spieler jede Blutgruppe haben sollte
        for i = 1, 8 do
            assignedBloodTypes[i] = 0
        end
        
        -- Zufällig verteilen, aber die Prozentsätze einhalten
        for i, user in ipairs(users) do
            -- Bestimme Blutgruppe basierend auf Zufallszahl und Prozentsätzen
            local bloodType = AssignRandomBloodType()
            
            -- Aktualisiere Datenbank
            MySQL.Async.execute('UPDATE users SET bloodtype = @bloodtype WHERE identifier = @identifier', {
                ['@bloodtype'] = bloodType,
                ['@identifier'] = user.identifier
            })
            
            assignedBloodTypes[bloodType] = assignedBloodTypes[bloodType] + 1
        end
        
        -- Ergebnis-Nachricht erstellen
        local message = "Blutgruppen wurden neu verteilt:\n"
        for i = 1, 8 do
            local percentage = totalUsers > 0 and math.floor((assignedBloodTypes[i] / totalUsers) * 100) or 0
            message = message .. Config.BloodTypes[i].name .. ": " .. assignedBloodTypes[i] .. " Spieler (" .. percentage .. "%)\n"
        end
        
        -- Sende Benachrichtigung mit DarkRoses_Notify
        NotifyPlayer(xPlayer.source, message, "success")
    end)
end, false)