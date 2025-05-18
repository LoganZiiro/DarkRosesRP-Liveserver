-- apps/phone/server.lua

-- ESX initialisieren
local ESX = nil
local activeCalls = {}
local nextCallId = 1

TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)

-- Utility-Funktionen
local function GenerateCallId()
    local id = nextCallId
    nextCallId = nextCallId + 1
    return id
end

local function GetPlayerByPhoneNumber(number)
    if not number then return nil end
    
    local result = MySQL.Sync.fetchAll("SELECT identifier FROM users WHERE phone_number = @number", {
        ['@number'] = number
    })
    
    if result and result[1] then
        return ESX.GetPlayerFromIdentifier(result[1].identifier)
    end
    
    return nil
end

local function GetPlayerIdentifierFromPhoneNumber(number)
    if not number then return nil end
    
    local result = MySQL.Sync.fetchAll("SELECT identifier FROM users WHERE phone_number = @number", {
        ['@number'] = number
    })
    
    if result and result[1] then
        return result[1].identifier
    end
    
    return nil
end

local function GetContactName(ownerIdentifier, number)
    if not ownerIdentifier or not number then return nil end
    
    local result = MySQL.Sync.fetchAll("SELECT name FROM phone_contacts WHERE owner = @owner AND number = @number LIMIT 1", {
        ['@owner'] = ownerIdentifier,
        ['@number'] = number
    })
    
    if result and result[1] then
        return result[1].name
    end
    
    return nil
end

-- Anrufliste eines Spielers abrufen
ESX.RegisterServerCallback('phone:getCallHistory', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        cb({})
        return
    end
    
    local identifier = xPlayer.getIdentifier()
    
    MySQL.Async.fetchAll(
        'SELECT * FROM phone_calls WHERE owner = @owner ORDER BY time DESC LIMIT 30',
        {['@owner'] = identifier},
        function(results)
            if not results then
                cb({})
                return
            end
            
            -- Kontaktnamen für jede Nummer nachschlagen
            for i, call in ipairs(results) do
                local contactName = GetContactName(identifier, call.num)
                if contactName then
                    results[i].name = contactName
                else
                    results[i].name = nil
                end
            end
            
            cb(results)
        end
    )
end)

-- Anruf starten
ESX.RegisterServerCallback('phone:startCall', function(source, cb, number)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        cb(false)
        return
    end
    
    -- Prüfen, ob die Nummer existiert
    local targetPlayer = GetPlayerByPhoneNumber(number)
    if not targetPlayer then
        -- Nummer existiert nicht oder Spieler ist nicht online
        cb(false)
        return
    end
    
    -- Eigene Nummer abrufen
    local playerPhoneNumber = nil
    
    if exports.DarkRoses_Phone and exports.DarkRoses_Phone.getPlayerPhoneNumber then
        playerPhoneNumber = exports.DarkRoses_Phone:getPlayerPhoneNumber(source)
    else
        local result = MySQL.Sync.fetchScalar("SELECT phone_number FROM users WHERE identifier = @identifier", {
            ['@identifier'] = xPlayer.getIdentifier()
        })
        playerPhoneNumber = result
    end
    
    if not playerPhoneNumber then
        cb(false)
        return
    end
    
    -- Anruf-ID generieren
    local callId = GenerateCallId()
    
    -- Anruf-Daten speichern
    local callData = {
        id = callId,
        caller = source,
        callerNumber = playerPhoneNumber,
        callerIdentifier = xPlayer.getIdentifier(),
        target = targetPlayer.source,
        targetNumber = number,
        targetIdentifier = targetPlayer.getIdentifier(),
        startTime = os.time(),
        status = "ringing"
    }
    
    -- Anruf aktivieren
    activeCalls[callId] = callData
    
    -- Ziel-Spieler benachrichtigen
    local contactName = GetContactName(targetPlayer.getIdentifier(), playerPhoneNumber)
    TriggerClientEvent('phone:incomingCall', targetPlayer.source, {
        id = callId,
        name = contactName,
        number = playerPhoneNumber
    })
    
    -- Erfolg zurückgeben
    cb(true, {
        id = callId,
        number = number,
        status = "ringing"
    })
    
    -- Debug-Ausgabe
    if Config.Debug then
        print("^3[DEBUG][phone:startCall] ^7Anruf gestartet: " .. playerPhoneNumber .. " -> " .. number)
        print("^3[DEBUG][phone:startCall] ^7Call ID: " .. callId)
    end
end)

-- Anruf annehmen
ESX.RegisterServerCallback('phone:acceptCall', function(source, cb, callId)
    -- Prüfen, ob der Anruf existiert
    local call = activeCalls[callId]
    if not call then
        cb(false)
        return
    end
    
    -- Prüfen, ob der Spieler der Anrufempfänger ist
    if call.target ~= source then
        cb(false)
        return
    end
    
    -- Anrufstatus aktualisieren
    call.status = "active"
    call.acceptTime = os.time()
    
    -- Anrufer benachrichtigen
    TriggerClientEvent('phone:callAccepted', call.caller, callId)
    
    -- Voice-Chat verbinden über yaca-voice
    if Config.EnableVoiceChat then
        if Config.Debug then
            print("^3[DEBUG][phone:acceptCall] ^7Voice-Chat verbinden:", call.caller, call.target)
        end
        
        -- yaca-voice Export aufrufen, um die Spieler zu verbinden
        exports["yaca-voice"]:callPlayer(call.caller, call.target, true)
    end
    
    -- Erfolg zurückgeben
    cb(true)
    
    -- Debug-Ausgabe
    if Config.Debug then
        print("^3[DEBUG][phone:acceptCall] ^7Anruf angenommen: " .. callId)
    end
end)

-- Anruf ablehnen
ESX.RegisterServerCallback('phone:rejectCall', function(source, cb, callId)
    -- Prüfen, ob der Anruf existiert
    local call = activeCalls[callId]
    if not call then
        cb(false)
        return
    end
    
    -- Prüfen, ob der Spieler der Anrufempfänger ist
    if call.target ~= source then
        cb(false)
        return
    end
    
    -- Anrufer benachrichtigen
    TriggerClientEvent('phone:callRejected', call.caller, callId)
    
    -- Anruf in Anrufliste speichern (verpasster Anruf)
    MySQL.Async.execute(
        'INSERT INTO phone_calls (owner, num, time, type, duration) VALUES (@owner, @num, @time, @type, @duration)',
        {
            ['@owner'] = call.targetIdentifier,
            ['@num'] = call.callerNumber,
            ['@time'] = call.startTime,
            ['@type'] = "incoming",
            ['@duration'] = 0
        }
    )
    
    -- Anruflisten aktualisieren
    TriggerClientEvent('phone:updateCallHistory', call.target)
    
    -- Anruf entfernen
    activeCalls[callId] = nil
    
    -- Erfolg zurückgeben
    cb(true)
    
    -- Debug-Ausgabe
    if Config.Debug then
        print("^3[DEBUG][phone:rejectCall] ^7Anruf abgelehnt: " .. callId)
    end
end)

-- Anruf beenden
ESX.RegisterServerCallback('phone:endCall', function(source, cb, callId, duration)
    -- Prüfen, ob der Anruf existiert
    local call = activeCalls[callId]
    if not call then
        cb(false)
        return
    end
    
    -- Prüfen, ob der Spieler an dem Anruf beteiligt ist
    if call.caller ~= source and call.target ~= source then
        cb(false)
        return
    end
    
    -- Voice-Chat trennen über yaca-voice
    if Config.EnableVoiceChat and call.status == "active" then
        if Config.Debug then
            print("^3[DEBUG][phone:endCall] ^7Voice-Chat trennen:", call.caller, call.target)
        end
        
        -- yaca-voice Export aufrufen, um die Spieler zu trennen
        exports["yaca-voice"]:callPlayer(call.caller, call.target, false)
    end
    
    -- Anruftypen bestimmen
    local callerType = "outgoing"
    local targetType = "incoming"
    
    -- Dauer berechnen, wenn nicht übergeben
    if not duration or duration <= 0 then
        if call.status == "active" and call.acceptTime then
            duration = os.time() - call.acceptTime
        else
            duration = 0
        end
    end
    
    -- Beide Spieler benachrichtigen
    if call.caller then
        TriggerClientEvent('phone:callEnded', call.caller, callId)
    end
    
    if call.target then
        TriggerClientEvent('phone:callEnded', call.target, callId)
    end
    
    -- Anruf in Anruflisten speichern
    MySQL.Async.execute(
        'INSERT INTO phone_calls (owner, num, time, type, duration) VALUES (@owner, @num, @time, @type, @duration)',
        {
            ['@owner'] = call.callerIdentifier,
            ['@num'] = call.targetNumber,
            ['@time'] = call.startTime,
            ['@type'] = callerType,
            ['@duration'] = duration
        }
    )
    
    MySQL.Async.execute(
        'INSERT INTO phone_calls (owner, num, time, type, duration) VALUES (@owner, @num, @time, @type, @duration)',
        {
            ['@owner'] = call.targetIdentifier,
            ['@num'] = call.callerNumber,
            ['@time'] = call.startTime,
            ['@type'] = targetType,
            ['@duration'] = duration
        }
    )
    
    -- Anruflisten aktualisieren
    if call.caller then
        TriggerClientEvent('phone:updateCallHistory', call.caller)
    end
    
    if call.target then
        TriggerClientEvent('phone:updateCallHistory', call.target)
    end
    
    -- Anruf entfernen
    activeCalls[callId] = nil
    
    -- Erfolg zurückgeben
    cb(true)
    
    -- Debug-Ausgabe
    if Config.Debug then
        print("^3[DEBUG][phone:endCall] ^7Anruf beendet: " .. callId .. ", Dauer: " .. duration .. "s")
    end
end)

-- Kontakt nach Nummer suchen
ESX.RegisterServerCallback('phone:findContactByNumber', function(source, cb, number)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        cb(nil)
        return
    end
    
    local identifier = xPlayer.getIdentifier()
    
    MySQL.Async.fetchAll(
        'SELECT * FROM phone_contacts WHERE owner = @owner AND number = @number LIMIT 1',
        {
            ['@owner'] = identifier,
            ['@number'] = number
        },
        function(results)
            if results and results[1] then
                cb(results[1])
            else
                cb(nil)
            end
        end
    )
end)

-- Spieler-Verbindung verloren
AddEventHandler('playerDropped', function()
    local source = source
    
    -- Aktive Anrufe des Spielers beenden
    for id, call in pairs(activeCalls) do
        if call.caller == source or call.target == source then
            -- Voice-Chat trennen, wenn der Anruf aktiv war
            if call.status == "active" and Config.EnableVoiceChat then
                -- Bestimmen, wer noch verbunden ist
                local caller = call.caller
                local target = call.target
                
                if Config.Debug then
                    print("^3[DEBUG][phone:playerDropped] ^7Voice-Chat trennen:", caller, target)
                end
                
                -- yaca-voice Export aufrufen, um die Spieler zu trennen
                exports["yaca-voice"]:callPlayer(caller, target, false)
            end
            
            -- Den anderen Spieler benachrichtigen
            local otherPlayer = nil
            if call.caller == source then
                otherPlayer = call.target
            else
                otherPlayer = call.caller
            end
            
            if otherPlayer then
                TriggerClientEvent('phone:callEnded', otherPlayer, id)
            end
            
            -- Debug-Ausgabe
            if Config.Debug then
                print("^3[DEBUG][phone:playerDropped] ^7Anruf beendet wegen Verbindungsverlust: " .. id)
            end
            
            -- Anruf entfernen
            activeCalls[id] = nil
        end
    end
end)

-- Beim Serverstart die Tabelle für Anrufe prüfen/erstellen
Citizen.CreateThread(function()
    -- Verzögerung, um sicherzustellen, dass die DB-Verbindung bereit ist
    Citizen.Wait(2000)
    
    -- Anruf-Tabelle erstellen, falls nicht vorhanden
    MySQL.Async.execute([[
        CREATE TABLE IF NOT EXISTS `phone_calls` (
            `id` int(11) NOT NULL AUTO_INCREMENT,
            `owner` varchar(50) NOT NULL,
            `num` varchar(10) NOT NULL,
            `time` int(11) NOT NULL,
            `type` varchar(10) NOT NULL,
            `duration` int(11) DEFAULT 0,
            PRIMARY KEY (`id`)
        )
    ]], {}, function(rowsChanged)
        if Config.Debug then
            print("^2[DarkRoses_Phone] ^7Phone_calls Tabelle überprüft/erstellt")
        end
    end)
    
    -- Index für bessere Performance
    MySQL.Async.execute([[
        CREATE INDEX IF NOT EXISTS `phone_calls_owner` ON `phone_calls` (`owner`)
    ]], {})
end)