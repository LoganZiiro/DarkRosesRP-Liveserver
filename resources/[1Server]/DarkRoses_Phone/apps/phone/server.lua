-- apps/phone/server.lua - KOMPLETTE VERSION MIT YACA INTEGRATION

-- ESX initialisieren
local ESX = nil
local activeCalls = {}
local nextCallId = 1
local playerSpeakerStatus = {} -- Tracking für Lautsprecher-Status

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

-- YACA Voice Integration - Utility-Funktionen
local function IsYacaVoiceAvailable()
    local success, result = pcall(function()
        return exports["yaca-voice"] ~= nil
    end)
    return success and result
end

local function ConnectYacaVoice(caller, target)
    if not Config.EnableVoiceChat or not IsYacaVoiceAvailable() then
        return false
    end
    
    if Config.Debug then
        print("^3[DEBUG][YACA] ^7Verbinde Voice:", caller, "↔", target)
    end
    
    local success, errorMsg = pcall(function()
        exports["yaca-voice"]:callPlayer(caller, target, true)
    end)
    
    if success then
        if Config.Debug then
            print("^2[DEBUG][YACA] ^7Voice erfolgreich verbunden!")
        end
        
        -- Optional: Event für andere Ressourcen auslösen
        TriggerEvent('yaca:external:phoneCall', caller, target, true, "PHONE")
        return true
    else
        print("^1[ERROR][YACA] ^7Voice Verbindungsfehler: " .. tostring(errorMsg))
        return false
    end
end

local function DisconnectYacaVoice(caller, target)
    if not Config.EnableVoiceChat or not IsYacaVoiceAvailable() then
        return false
    end
    
    if Config.Debug then
        print("^3[DEBUG][YACA] ^7Trenne Voice:", caller, "↔", target)
    end
    
    local success, errorMsg = pcall(function()
        exports["yaca-voice"]:callPlayer(caller, target, false)
    end)
    
    if success then
        if Config.Debug then
            print("^2[DEBUG][YACA] ^7Voice erfolgreich getrennt!")
        end
        
        -- Event für andere Ressourcen auslösen
        TriggerEvent('yaca:external:phoneCall', caller, target, false, "PHONE")
        return true
    else
        print("^1[ERROR][YACA] ^7Voice Trenn-Fehler: " .. tostring(errorMsg))
        return false
    end
end

-- YACA Lautsprecher-Funktionen
local function EnableYacaSpeaker(source, state)
    if not Config.EnableVoiceChat or not IsYacaVoiceAvailable() then
        return false
    end
    
    if not Config.YacaVoice.speaker.autoSpeaker then
        return false
    end
    
    if Config.Debug then
        print("^3[DEBUG][YACA Speaker] ^7Setze Lautsprecher für Spieler " .. source .. " auf: " .. tostring(state))
    end
    
    local success, errorMsg = pcall(function()
        exports["yaca-voice"]:enablePhoneSpeaker(source, state)
    end)
    
    if success then
        -- Status tracking
        playerSpeakerStatus[source] = state
        
        if Config.Debug then
            print("^2[DEBUG][YACA Speaker] ^7Lautsprecher " .. (state and "aktiviert" or "deaktiviert") .. " für Spieler " .. source)
        end
        
        -- Event für UI-Updates auslösen
        TriggerEvent('yaca:external:phoneSpeaker', source, state)
        
        return true
    else
        print("^1[ERROR][YACA Speaker] ^7Fehler beim Setzen des Lautsprechers: " .. tostring(errorMsg))
        return false
    end
end

local function GetPlayerSpeakerStatus(source)
    return playerSpeakerStatus[source] or false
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

-- Anruf annehmen - MIT ERWEITETER YACA INTEGRATION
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
    
    -- YACA Voice-Chat verbinden - ERWEITERT
    if Config.EnableVoiceChat then
        if IsYacaVoiceAvailable() then
            local voiceConnected = ConnectYacaVoice(call.caller, call.target)
            
            if voiceConnected then
                -- Beide Spieler über erfolgreiche Voice-Verbindung informieren
                TriggerClientEvent('esx:showNotification', call.caller, 'Voice-Chat verbunden')
                TriggerClientEvent('esx:showNotification', call.target, 'Voice-Chat verbunden')
            else
                -- Warnung bei Voice-Problemen
                TriggerClientEvent('esx:showNotification', call.caller, '~y~Anruf verbunden (Voice-Chat Problem)')
                TriggerClientEvent('esx:showNotification', call.target, '~y~Anruf verbunden (Voice-Chat Problem)')
            end
        else
            print("^1[ERROR][phone:acceptCall] ^7YACA Voice nicht verfügbar! Prüfe Dependencies.")
            TriggerClientEvent('esx:showNotification', call.caller, '~y~Anruf verbunden (ohne Voice)')
            TriggerClientEvent('esx:showNotification', call.target, '~y~Anruf verbunden (ohne Voice)')
        end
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

-- Anruf beenden - MIT ERWEITETER YACA INTEGRATION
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
    
    -- Lautsprecher automatisch deaktivieren
    if GetPlayerSpeakerStatus(call.caller) then
        EnableYacaSpeaker(call.caller, false)
        TriggerClientEvent('phone:speakerStatusChanged', call.caller, false)
    end
    if GetPlayerSpeakerStatus(call.target) then
        EnableYacaSpeaker(call.target, false)
        TriggerClientEvent('phone:speakerStatusChanged', call.target, false)
    end
    
    -- YACA Voice-Chat trennen - ERWEITERT
    if Config.EnableVoiceChat and call.status == "active" then
        if IsYacaVoiceAvailable() then
            local voiceDisconnected = DisconnectYacaVoice(call.caller, call.target)
            
            if voiceDisconnected then
                if Config.Debug then
                    print("^2[DEBUG][phone:endCall] ^7Voice-Chat erfolgreich getrennt")
                end
            else
                print("^1[ERROR][phone:endCall] ^7Fehler beim Trennen des Voice-Chats")
            end
        end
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

-- YACA LAUTSPRECHER EVENTS

-- Telefon wegstecken (Lautsprecher AN)
RegisterServerEvent('phone:putPhoneAway')
AddEventHandler('phone:putPhoneAway', function(inCall)
    local src = source
    
    if Config.Debug then
        print("^3[DEBUG][Phone Away] ^7Spieler " .. src .. " steckt Telefon weg. In Call: " .. tostring(inCall))
    end
    
    -- Nur wenn im Anruf und Auto-Speaker aktiviert
    if inCall and Config.YacaVoice.speaker.autoOnPhonePutAway then
        local speakerEnabled = EnableYacaSpeaker(src, true)
        
        if speakerEnabled then
            -- Spieler benachrichtigen
            TriggerClientEvent('esx:showNotification', src, '📢 Lautsprecher aktiviert')
            
            -- UI über Speaker-Status informieren
            TriggerClientEvent('phone:speakerStatusChanged', src, true)
        end
    end
end)

-- Telefon rausholen (Lautsprecher AUS)
RegisterServerEvent('phone:takePhoneOut')
AddEventHandler('phone:takePhoneOut', function(inCall)
    local src = source
    
    if Config.Debug then
        print("^3[DEBUG][Phone Out] ^7Spieler " .. src .. " holt Telefon raus. In Call: " .. tostring(inCall))
    end
    
    -- Nur wenn im Anruf und Auto-Speaker aktiviert
    if inCall and Config.YacaVoice.speaker.autoOffPhoneTakeOut then
        local currentSpeakerStatus = GetPlayerSpeakerStatus(src)
        
        if currentSpeakerStatus then
            local speakerDisabled = EnableYacaSpeaker(src, false)
            
            if speakerDisabled then
                -- Spieler benachrichtigen
                TriggerClientEvent('esx:showNotification', src, '🔇 Lautsprecher deaktiviert')
                
                -- UI über Speaker-Status informieren
                TriggerClientEvent('phone:speakerStatusChanged', src, false)
            end
        end
    end
end)

-- Manueller Lautsprecher-Toggle (für UI-Button)
RegisterServerEvent('phone:toggleSpeaker')
AddEventHandler('phone:toggleSpeaker', function()
    local src = source
    local currentStatus = GetPlayerSpeakerStatus(src)
    local newStatus = not currentStatus
    
    local success = EnableYacaSpeaker(src, newStatus)
    
    if success then
        -- Spieler benachrichtigen
        local message = newStatus and '📢 Lautsprecher aktiviert' or '🔇 Lautsprecher deaktiviert'
        TriggerClientEvent('esx:showNotification', src, message)
        
        -- UI über Speaker-Status informieren
        TriggerClientEvent('phone:speakerStatusChanged', src, newStatus)
    else
        TriggerClientEvent('esx:showNotification', src, '~r~Lautsprecher-Fehler')
    end
end)

-- NEUE CALLBACKS FÜR YACA INTEGRATION

-- Prüfen ob YACA Voice verfügbar ist
ESX.RegisterServerCallback('phone:checkYacaVoice', function(source, cb)
    cb({
        available = IsYacaVoiceAvailable(),
        enabled = Config.EnableVoiceChat
    })
end)

-- Lautsprecher-Status abrufen
ESX.RegisterServerCallback('phone:getSpeakerStatus', function(source, cb)
    cb({
        enabled = GetPlayerSpeakerStatus(source),
        available = Config.YacaVoice.speaker.autoSpeaker and IsYacaVoiceAvailable()
    })
end)

-- YACA Voice Status für UI abrufen
ESX.RegisterServerCallback('phone:getVoiceStatus', function(source, cb)
    local isAvailable = IsYacaVoiceAvailable()
    local configEnabled = Config.EnableVoiceChat
    
    cb({
        yacaAvailable = isAvailable,
        voiceEnabled = configEnabled,
        status = isAvailable and configEnabled and "ready" or "unavailable"
    })
end)

-- Spieler-Verbindung verloren
AddEventHandler('playerDropped', function()
    local source = source
    
    -- Speaker-Status entfernen
    if playerSpeakerStatus[source] then
        playerSpeakerStatus[source] = nil
        
        if Config.Debug then
            print("^3[DEBUG][Disconnect] ^7Lautsprecher-Status für Spieler " .. source .. " entfernt")
        end
    end
    
    -- Aktive Anrufe des Spielers beenden
    for id, call in pairs(activeCalls) do
        if call.caller == source or call.target == source then
            -- Voice-Chat trennen, wenn der Anruf aktiv war
            if call.status == "active" and Config.EnableVoiceChat and IsYacaVoiceAvailable() then
                -- Bestimmen, wer noch verbunden ist
                local caller = call.caller
                local target = call.target
                
                if Config.Debug then
                    print("^3[DEBUG][phone:playerDropped] ^7Voice-Chat trennen:", caller, target)
                end
                
                -- YACA Voice trennen
                DisconnectYacaVoice(caller, target)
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

-- ADMIN COMMANDS FÜR YACA UND LAUTSPRECHER TESTING

-- Admin-Command zum Testen der YACA Integration
RegisterCommand('testyacaphone', function(source, args, rawCommand)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        return
    end
    
    -- Prüfen, ob der Spieler Admin-Rechte hat
    if xPlayer.getGroup() ~= 'admin' and xPlayer.getGroup() ~= 'superadmin' then
        TriggerClientEvent('esx:showNotification', source, '~r~Du hast keine Berechtigung für diesen Befehl!')
        return
    end
    
    -- YACA Voice Status prüfen
    local isAvailable = IsYacaVoiceAvailable()
    local configEnabled = Config.EnableVoiceChat
    
    TriggerClientEvent('esx:showNotification', source, 
        '~b~YACA Voice Status:\n' ..
        'Verfügbar: ' .. (isAvailable and '~g~JA' or '~r~NEIN') .. '\n' ..
        '~b~Config aktiviert: ' .. (configEnabled and '~g~JA' or '~r~NEIN'))
    
    -- Konsolen-Log für detaillierte Infos
    print("^3[YACA TEST] ^7=== YACA Voice System Check ===")
    print("^3[YACA TEST] ^7YACA verfügbar: " .. tostring(isAvailable))
    print("^3[YACA TEST] ^7Config aktiviert: " .. tostring(configEnabled))
    
    local activeCallsCount = 0
    for _ in pairs(activeCalls) do
        activeCallsCount = activeCallsCount + 1
    end
    print("^3[YACA TEST] ^7Aktive Anrufe: " .. activeCallsCount)
    
    if args[1] and args[2] then
        local caller = tonumber(args[1])
        local target = tonumber(args[2])
        
        if caller and target and GetPlayerName(caller) and GetPlayerName(target) then
            print("^2[YACA TEST] ^7Teste Verbindung: " .. caller .. " -> " .. target)
            
            if isAvailable then
                ConnectYacaVoice(caller, target)
                
                -- Nach 5 Sekunden wieder trennen
                Citizen.SetTimeout(5000, function()
                    DisconnectYacaVoice(caller, target)
                    print("^3[YACA TEST] ^7Test-Verbindung getrennt")
                end)
            end
        else
            print("^1[YACA TEST] ^7Ungültige Spieler-IDs!")
        end
    end
    
    print("^3[YACA TEST] ^7=== Ende Check ===")
end, false)

-- Admin-Command für Lautsprecher-Tests
RegisterCommand('testspeaker', function(source, args, rawCommand)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        return
    end
    
    -- Prüfen, ob der Spieler Admin-Rechte hat
    if xPlayer.getGroup() ~= 'admin' and xPlayer.getGroup() ~= 'superadmin' then
        TriggerClientEvent('esx:showNotification', source, '~r~Du hast keine Berechtigung für diesen Befehl!')
        return
    end
    
    local playerId = args[1] and tonumber(args[1]) or source
    local state = args[2] == "true" or args[2] == "1" or args[2] == "on"
    
    if GetPlayerName(playerId) then
        local success = EnableYacaSpeaker(playerId, state)
        
        if success then
            TriggerClientEvent('esx:showNotification', source, 
                '~g~Lautsprecher für Spieler ' .. playerId .. ': ' .. (state and 'AN' or 'AUS'))
        else
            TriggerClientEvent('esx:showNotification', source, 
                '~r~Fehler beim Setzen des Lautsprechers')
        end
    else
        TriggerClientEvent('esx:showNotification', source, '~r~Spieler nicht gefunden!')
    end
end, false)

-- Admin-Command zum Anzeigen aktiver Anrufe und Lautsprecher
RegisterCommand('showactivecalls', function(source, args, rawCommand)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        return
    end
    
    -- Prüfen, ob der Spieler Admin-Rechte hat
    if xPlayer.getGroup() ~= 'admin' and xPlayer.getGroup() ~= 'superadmin' then
        TriggerClientEvent('esx:showNotification', source, '~r~Du hast keine Berechtigung für diesen Befehl!')
        return
    end
    
    local activeCallsCount = 0
    print("^3[ADMIN] ^7=== AKTIVE ANRUFE ===")
    
    for callId, call in pairs(activeCalls) do
        activeCallsCount = activeCallsCount + 1
        
        local callerName = GetPlayerName(call.caller) or "Unbekannt"
        local targetName = GetPlayerName(call.target) or "Unbekannt"
        local duration = call.acceptTime and (os.time() - call.acceptTime) or 0
        local callerSpeaker = GetPlayerSpeakerStatus(call.caller) and "JA" or "NEIN"
        local targetSpeaker = GetPlayerSpeakerStatus(call.target) and "JA" or "NEIN"
        
        print("^7Call ID: " .. callId)
        print("^7  Anrufer: " .. callerName .. " (ID: " .. call.caller .. ") - " .. call.callerNumber .. " - Speaker: " .. callerSpeaker)
        print("^7  Angerufener: " .. targetName .. " (ID: " .. call.target .. ") - " .. call.targetNumber .. " - Speaker: " .. targetSpeaker)
        print("^7  Status: " .. call.status)
        print("^7  Dauer: " .. duration .. "s")
        print("^7  ================")
    end
    
    if activeCallsCount == 0 then
        print("^7Keine aktiven Anrufe")
    end
    
    print("^3[ADMIN] ^7=== GESAMT: " .. activeCallsCount .. " ANRUFE ===")
    
    TriggerClientEvent('esx:showNotification', source, 
        '~b~Aktive Anrufe: ~w~' .. activeCallsCount .. '\n~g~Details in der Konsole')
end, false)

-- Lautsprecher-Status für alle Spieler anzeigen (Admin)
RegisterCommand('showspeakers', function(source, args, rawCommand)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        return
    end
    
    -- Prüfen, ob der Spieler Admin-Rechte hat
    if xPlayer.getGroup() ~= 'admin' and xPlayer.getGroup() ~= 'superadmin' then
        TriggerClientEvent('esx:showNotification', source, '~r~Du hast keine Berechtigung für diesen Befehl!')
        return
    end
    
    print("^3[ADMIN] ^7=== LAUTSPRECHER STATUS ===")
    
    local activeCount = 0
    for playerId, speakerStatus in pairs(playerSpeakerStatus) do
        if speakerStatus then
            activeCount = activeCount + 1
            local playerName = GetPlayerName(playerId) or "Unbekannt"
            print("^7Spieler: " .. playerName .. " (ID: " .. playerId .. ") - Lautsprecher: ^2AN")
        end
    end
    
    if activeCount == 0 then
        print("^7Keine aktiven Lautsprecher")
    end
    
    print("^3[ADMIN] ^7=== GESAMT: " .. activeCount .. " AKTIVE LAUTSPRECHER ===")
    
    TriggerClientEvent('esx:showNotification', source, 
        '~b~Aktive Lautsprecher: ~w~' .. activeCount .. '\n~g~Details in der Konsole')
end, false)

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
    
    -- YACA Voice System prüfen
    Citizen.Wait(1000)
    if Config.EnableVoiceChat then
        if IsYacaVoiceAvailable() then
            print("^2[DarkRoses_Phone] ^7YACA Voice Integration: ~g~AKTIV")
            
            if Config.YacaVoice.speaker.autoSpeaker then
                print("^2[DarkRoses_Phone] ^7YACA Lautsprecher-System: ~g~AKTIVIERT")
            else
                print("^3[DarkRoses_Phone] ^7YACA Lautsprecher-System: ~y~DEAKTIVIERT")
            end
        else
            print("^3[DarkRoses_Phone] ^7YACA Voice Integration: ~y~NICHT VERFÜGBAR")
            print("^3[DarkRoses_Phone] ^7Stelle sicher, dass 'yaca-voice' vor 'DarkRoses_Phone' gestartet wird!")
        end
    else
        print("^3[DarkRoses_Phone] ^7YACA Voice Integration: ~y~DEAKTIVIERT (Config)")
    end
end)