-- apps/phone/server.lua - MIT VOLLSTÄNDIGER ANRUFKOSTENABRECHNUNG + GRUPPENANRUFEN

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

-- KOSTENABRECHNUNG FUNKTIONEN

-- Prüft, ob ein Spieler genug Guthaben für einen Anruf hat
local function CanAffordCall(source, duration)
    if not Config.PhoneApp.EnableCallCost then
        return true -- Keine Kosten
    end

    -- Kosten pro Minute in Sekunden umrechnen
    local costPerSecond = Config.PhoneApp.CallCostPerMinute / 60
    local totalCost = duration * costPerSecond

    -- Mindestkosten von 10 Sekunden
    if totalCost < (Config.PhoneApp.CallCostPerMinute / 6) then
        totalCost = Config.PhoneApp.CallCostPerMinute / 6
    end

    -- Prüfen, ob genug Guthaben vorhanden
    local currentBalance = exports.DarkRoses_Phone:getPhoneBalance(source)

    if Config.Debug then
        print("^3[DEBUG][CallCost] ^7Spieler " .. source .. " - Guthaben: " .. currentBalance .. "$, Kosten: " .. totalCost .. "$")
    end

    return currentBalance >= totalCost
end

-- Berechnet die Kosten für einen Anruf
local function CalculateCallCost(duration)
    if not Config.PhoneApp.EnableCallCost then
        return 0
    end

    -- Kosten pro Minute in Sekunden umrechnen
    local costPerSecond = Config.PhoneApp.CallCostPerMinute / 60
    local totalCost = duration * costPerSecond

    -- Mindestkosten von 10 Sekunden
    if totalCost < (Config.PhoneApp.CallCostPerMinute / 6) then
        totalCost = Config.PhoneApp.CallCostPerMinute / 6
    end

    return totalCost
end

-- Zieht die Anrufkosten vom Guthaben ab
local function ChargeCallCost(source, duration)
    if not Config.PhoneApp.EnableCallCost then
        return true
    end

    local cost = CalculateCallCost(duration)

    if cost <= 0 then
        return true
    end

    -- Kosten vom Guthaben abziehen (negativ addieren)
    local success = exports.DarkRoses_Phone:addPhoneBalance(source, -cost)

    if success then
        if Config.Debug then
            print("^2[DEBUG][CallCost] ^7Spieler " .. source .. " wurden " .. cost .. "$ für " .. duration .. "s Anruf berechnet")
        end

        -- Spieler über Kosten informieren
        TriggerClientEvent('esx:showNotification', source,
            '📞 Anrufkosten: -' .. string.format("%.2f", cost) .. '$')

        return true
    else
        if Config.Debug then
            print("^1[DEBUG][CallCost] ^7Fehler beim Abziehen der Anrufkosten für Spieler " .. source)
        end
        return false
    end
end

-- GRUPPENANRUF- / TEILNEHMER-VERWALTUNG
-- Jeder Call besitzt jetzt `call.participants`, ein Dict von source -> {number, identifier, status, isHost, joinTime}
-- call.caller/call.target bleiben als "ursprüngliches Paar" für Abwärtskompatibilität (Abrechnung, Admin-Befehle) erhalten.

-- Gesamtzahl der Teilnehmer eines Anrufs (aktiv + klingelnd)
local function CountParticipants(call)
    local count = 0
    for _ in pairs(call.participants) do
        count = count + 1
    end
    return count
end

-- Zusammenfassung aller Teilnehmer für die UI
local function GetParticipantsSummary(call)
    local summary = {}
    for _, participant in pairs(call.participants) do
        table.insert(summary, {
            number = participant.number,
            status = participant.status,
            isHost = participant.isHost
        })
    end
    return summary
end

-- Beendet einen Anruf komplett für alle Teilnehmer (Voice trennen, abrechnen, Historie speichern)
local function EndEntireCall(callId)
    local call = activeCalls[callId]
    if not call then return end

    -- Lautsprecher aller Teilnehmer deaktivieren
    for src, _ in pairs(call.participants) do
        if GetPlayerSpeakerStatus(src) then
            EnableYacaSpeaker(src, false)
            TriggerClientEvent('phone:speakerStatusChanged', src, false)
        end
    end

    -- Voice-Mesh zwischen allen aktiven Teilnehmern trennen
    if Config.EnableVoiceChat and IsYacaVoiceAvailable() then
        local actives = {}
        for src, participant in pairs(call.participants) do
            if participant.status == "active" then
                table.insert(actives, src)
            end
        end

        for i = 1, #actives do
            for j = i + 1, #actives do
                DisconnectYacaVoice(actives[i], actives[j])
            end
        end
    end

    -- Kostenabrechnung (nur der ursprüngliche Anrufer/Host wird belastet)
    local duration = 0
    if call.status == "active" and call.acceptTime then
        duration = os.time() - call.acceptTime
    end

    if call.status == "active" and duration > 0 and Config.PhoneApp.EnableCallCost then
        local success = ChargeCallCost(call.caller, duration)

        if not success then
            print("^1[ERROR][phone:endCall] ^7Fehler bei der Kostenabrechnung für Anruf " .. callId)
        end

        local cost = CalculateCallCost(duration)
        if cost > 0 then
            local minutes = math.floor(duration / 60)
            local seconds = duration % 60

            TriggerClientEvent('esx:showNotification', call.caller,
                string.format('📞 Anrufdauer: %02d:%02d - Kosten: %.2f$', minutes, seconds, cost))
        end
    end

    -- Alle Teilnehmer benachrichtigen und Historie speichern
    for src, participant in pairs(call.participants) do
        TriggerClientEvent('phone:callEnded', src, callId)

        local entryDuration = 0
        if participant.status == "active" then
            entryDuration = os.time() - (participant.joinTime or call.acceptTime or call.startTime)
        end

        local logNumber = participant.isHost and (call.targetNumber or call.callerNumber) or call.callerNumber
        local logType = participant.isHost and "outgoing" or "incoming"

        MySQL.Async.execute(
            'INSERT INTO phone_calls (owner, num, time, type, duration) VALUES (@owner, @num, @time, @type, @duration)',
            {
                ['@owner'] = participant.identifier,
                ['@num'] = logNumber,
                ['@time'] = call.startTime,
                ['@type'] = logType,
                ['@duration'] = entryDuration
            }
        )

        TriggerClientEvent('phone:updateCallHistory', src)
    end

    activeCalls[callId] = nil

    if Config.Debug then
        print("^3[DEBUG][phone:endCall] ^7Anruf komplett beendet: " .. callId .. ", Dauer: " .. duration .. "s")
    end
end

-- Ein einzelner Teilnehmer verlässt einen laufenden Gruppenanruf, ohne ihn für die anderen zu beenden
local function HandlePartialLeave(callId, source)
    local call = activeCalls[callId]
    if not call then return end

    local participant = call.participants[source]
    if not participant then return end

    if GetPlayerSpeakerStatus(source) then
        EnableYacaSpeaker(source, false)
        TriggerClientEvent('phone:speakerStatusChanged', source, false)
    end

    if participant.status == "active" and Config.EnableVoiceChat and IsYacaVoiceAvailable() then
        for otherSrc, otherParticipant in pairs(call.participants) do
            if otherSrc ~= source and otherParticipant.status == "active" then
                DisconnectYacaVoice(source, otherSrc)
            end
        end
    end

    if participant.status == "active" then
        local duration = os.time() - (participant.joinTime or call.acceptTime or call.startTime)
        local logNumber = participant.isHost and (call.targetNumber or call.callerNumber) or call.callerNumber
        local logType = participant.isHost and "outgoing" or "incoming"

        MySQL.Async.execute(
            'INSERT INTO phone_calls (owner, num, time, type, duration) VALUES (@owner, @num, @time, @type, @duration)',
            {
                ['@owner'] = participant.identifier,
                ['@num'] = logNumber,
                ['@time'] = call.startTime,
                ['@type'] = logType,
                ['@duration'] = duration
            }
        )

        TriggerClientEvent('phone:updateCallHistory', source)
    end

    call.participants[source] = nil

    for otherSrc, otherParticipant in pairs(call.participants) do
        if otherParticipant.status == "active" then
            TriggerClientEvent('phone:groupParticipantLeft', otherSrc, {
                callId = callId,
                number = participant.number,
                status = participant.status
            })
        end
    end

    if Config.Debug then
        print("^3[DEBUG][phone:endCall] ^7Teilnehmer " .. source .. " hat Gruppenanruf " .. callId .. " verlassen")
    end
end

-- Entscheidet, ob ein Anruf für alle beendet wird, oder nur der auflegende Teilnehmer entfernt wird
local function LeaveOrEndCall(callId, source)
    local call = activeCalls[callId]
    if not call or not call.participants[source] then
        return false
    end

    local isHost = call.caller == source
    local totalParticipants = CountParticipants(call)

    -- Bei 1:1-Anrufen oder wenn der Host auflegt, wird der gesamte Anruf beendet.
    -- Bei einem Gruppenanruf kann ein einzelner Teilnehmer die Runde verlassen, ohne sie zu beenden.
    if isHost or totalParticipants <= 2 then
        EndEntireCall(callId)
    else
        HandlePartialLeave(callId, source)
    end

    return true
end

-- Prüft, ob ein Anruf aufgrund mangelnden Guthabens beendet werden muss
local function CheckCallAffordability(callId)
    local call = activeCalls[callId]
    if not call or call.status ~= "active" then
        return true
    end

    if not Config.PhoneApp.EnableCallCost then
        return true
    end

    -- Aktuelle Anrufdauer berechnen
    local currentDuration = os.time() - (call.acceptTime or call.startTime)

    -- Kosten für die nächsten 30 Sekunden prüfen
    local futureDuration = currentDuration + 30

    if not CanAffordCall(call.caller, futureDuration) then
        if Config.Debug then
            print("^1[DEBUG][CallCost] ^7Anruf " .. callId .. " wird beendet - Anrufer hat nicht genug Guthaben")
        end

        for src, _ in pairs(call.participants) do
            local message = (src == call.caller)
                and '📞 Anruf beendet - Nicht genug Guthaben!'
                or '📞 Anruf beendet - Gesprächspartner hat kein Guthaben mehr'
            TriggerClientEvent('esx:showNotification', src, message)
        end

        EndEntireCall(callId)

        return false
    end

    return true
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

-- Anruf starten - MIT KOSTENPRÜFUNG
ESX.RegisterServerCallback('phone:startCall', function(source, cb, number)
    local xPlayer = ESX.GetPlayerFromId(source)

    if not xPlayer then
        cb(false)
        return
    end

    -- KOSTENPRÜFUNG: Prüfe, ob der Spieler sich mindestens 1 Minute Anruf leisten kann
    if Config.PhoneApp.EnableCallCost then
        local minCallDuration = 60 -- 1 Minute
        if not CanAffordCall(source, minCallDuration) then
            TriggerClientEvent('esx:showNotification', source,
                '📞 Nicht genug Guthaben für einen Anruf! Benötigt: ' ..
                string.format("%.2f", CalculateCallCost(minCallDuration)) .. '$')
            cb(false)
            return
        end
    end

    -- Prüfen, ob die Nummer existiert
    local targetPlayer = GetPlayerByPhoneNumber(number)
    if not targetPlayer then
        -- Nummer existiert nicht oder Spieler ist nicht online
        TriggerClientEvent('esx:showNotification', source, '📞 Nummer nicht erreichbar')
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
        status = "ringing",
        costCharged = 0, -- Tracking der bereits berechneten Kosten
        participants = {}
    }

    -- Teilnehmer-Liste initialisieren: Host (aktiv) + ursprüngliches Ziel (klingelnd)
    callData.participants[source] = {
        source = source,
        number = playerPhoneNumber,
        identifier = callData.callerIdentifier,
        status = "active",
        isHost = true
    }

    callData.participants[targetPlayer.source] = {
        source = targetPlayer.source,
        number = number,
        identifier = callData.targetIdentifier,
        status = "ringing",
        isHost = false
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
        if Config.PhoneApp.EnableCallCost then
            print("^3[DEBUG][phone:startCall] ^7Anrufkosten aktiviert: " .. Config.PhoneApp.CallCostPerMinute .. "$/Min")
        end
    end
end)

-- Anruf annehmen - MIT ERWEITETER YACA INTEGRATION UND KOSTENBERECHNUNG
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

    -- KOSTENPRÜFUNG: Nochmalige Prüfung beim Annehmen
    if Config.PhoneApp.EnableCallCost then
        local minCallDuration = 60 -- 1 Minute
        if not CanAffordCall(call.caller, minCallDuration) then
            TriggerClientEvent('esx:showNotification', call.caller,
                '📞 Anruf beendet - Nicht genug Guthaben!')
            TriggerClientEvent('esx:showNotification', call.target,
                '📞 Anruf kann nicht angenommen werden - Anrufer hat nicht genug Guthaben')

            -- Anruf entfernen
            activeCalls[callId] = nil
            cb(false)
            return
        end
    end

    -- Anrufstatus aktualisieren
    call.status = "active"
    call.acceptTime = os.time()

    if call.participants[call.target] then
        call.participants[call.target].status = "active"
    end

    -- Anrufer benachrichtigen
    TriggerClientEvent('phone:callAccepted', call.caller, callId)

    -- YACA Voice-Chat verbinden
    if Config.EnableVoiceChat then
        if IsYacaVoiceAvailable() then
            local voiceConnected = ConnectYacaVoice(call.caller, call.target)

            if voiceConnected then
                -- Beide Spieler über erfolgreiche Voice-Verbindung informieren
                TriggerClientEvent('esx:showNotification', call.caller, '📞 Voice-Chat verbunden')
                TriggerClientEvent('esx:showNotification', call.target, '📞 Voice-Chat verbunden')
            else
                -- Warnung bei Voice-Problemen
                TriggerClientEvent('esx:showNotification', call.caller, '📞 Anruf verbunden (Voice-Chat Problem)')
                TriggerClientEvent('esx:showNotification', call.target, '📞 Anruf verbunden (Voice-Chat Problem)')
            end
        else
            print("^1[ERROR][phone:acceptCall] ^7YACA Voice nicht verfügbar! Prüfe Dependencies.")
            TriggerClientEvent('esx:showNotification', call.caller, '📞 Anruf verbunden (ohne Voice)')
            TriggerClientEvent('esx:showNotification', call.target, '📞 Anruf verbunden (ohne Voice)')
        end
    end

    -- Erfolg zurückgeben
    cb(true)

    -- KOSTENBERECHNUNG: Starte Überwachung für laufende Kosten
    if Config.PhoneApp.EnableCallCost then
        Citizen.SetTimeout(30000, function() -- Alle 30 Sekunden prüfen
            CheckCallAffordability(callId)
        end)
    end

    -- Debug-Ausgabe
    if Config.Debug then
        print("^3[DEBUG][phone:acceptCall] ^7Anruf angenommen: " .. callId)
        if Config.PhoneApp.EnableCallCost then
            print("^3[DEBUG][phone:acceptCall] ^7Kostenüberwachung gestartet")
        end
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

-- Anruf beenden bzw. Gruppenanruf verlassen - MIT VOLLSTÄNDIGER KOSTENABRECHNUNG
ESX.RegisterServerCallback('phone:endCall', function(source, cb, callId, duration)
    local call = activeCalls[callId]
    if not call or not call.participants or not call.participants[source] then
        cb(false)
        return
    end

    LeaveOrEndCall(callId, source)

    cb(true)

    if Config.Debug then
        print("^3[DEBUG][phone:endCall] ^7Anruf/Teilnahme beendet: " .. callId .. " von Spieler " .. source)
    end
end)

-- GRUPPENANRUF: Person zu einem laufenden Anruf einladen
ESX.RegisterServerCallback('phone:inviteToGroupCall', function(source, cb, callId, number)
    if not Config.PhoneApp.EnableGroupCalls then
        TriggerClientEvent('esx:showNotification', source, '📞 Gruppenanrufe sind deaktiviert')
        cb(false)
        return
    end

    local call = activeCalls[callId]
    if not call or call.status ~= "active" then
        cb(false)
        return
    end

    local participant = call.participants[source]
    if not participant or participant.status ~= "active" then
        cb(false)
        return
    end

    local maxParticipants = Config.PhoneApp.MaxGroupCallParticipants or 5
    if CountParticipants(call) >= maxParticipants then
        TriggerClientEvent('esx:showNotification', source, '📞 Maximale Teilnehmerzahl erreicht')
        cb(false)
        return
    end

    local targetPlayer = GetPlayerByPhoneNumber(number)
    if not targetPlayer then
        TriggerClientEvent('esx:showNotification', source, '📞 Nummer nicht erreichbar')
        cb(false)
        return
    end

    if call.participants[targetPlayer.source] then
        TriggerClientEvent('esx:showNotification', source, '📞 Person ist bereits im Anruf')
        cb(false)
        return
    end

    call.participants[targetPlayer.source] = {
        source = targetPlayer.source,
        number = number,
        identifier = targetPlayer.getIdentifier(),
        status = "ringing",
        isHost = false,
        invitedBy = source
    }

    TriggerClientEvent('phone:incomingGroupCall', targetPlayer.source, {
        callId = callId,
        inviterNumber = participant.number,
        participants = GetParticipantsSummary(call)
    })

    cb(true)

    if Config.Debug then
        print("^3[DEBUG][phone:inviteToGroupCall] ^7" .. participant.number .. " lädt " .. number .. " zu Anruf " .. callId .. " ein")
    end
end)

-- GRUPPENANRUF: Einladung annehmen
ESX.RegisterServerCallback('phone:acceptGroupCall', function(source, cb, callId)
    local call = activeCalls[callId]
    if not call then
        cb(false)
        return
    end

    local participant = call.participants[source]
    if not participant or participant.status ~= "ringing" then
        cb(false)
        return
    end

    participant.status = "active"
    participant.joinTime = os.time()

    if Config.EnableVoiceChat and IsYacaVoiceAvailable() then
        for otherSrc, otherParticipant in pairs(call.participants) do
            if otherSrc ~= source and otherParticipant.status == "active" then
                ConnectYacaVoice(source, otherSrc)
            end
        end
    end

    for otherSrc, otherParticipant in pairs(call.participants) do
        if otherSrc ~= source and otherParticipant.status == "active" then
            TriggerClientEvent('phone:groupParticipantJoined', otherSrc, {
                callId = callId,
                number = participant.number
            })
        end
    end

    cb(true, { participants = GetParticipantsSummary(call) })

    if Config.Debug then
        print("^2[DEBUG][phone:acceptGroupCall] ^7" .. participant.number .. " ist Anruf " .. callId .. " beigetreten")
    end
end)

-- GRUPPENANRUF: Einladung ablehnen
ESX.RegisterServerCallback('phone:rejectGroupCall', function(source, cb, callId)
    local call = activeCalls[callId]
    if not call then
        cb(false)
        return
    end

    local participant = call.participants[source]
    if not participant or participant.status ~= "ringing" then
        cb(false)
        return
    end

    call.participants[source] = nil

    for otherSrc, otherParticipant in pairs(call.participants) do
        if otherParticipant.status == "active" then
            TriggerClientEvent('phone:groupParticipantLeft', otherSrc, {
                callId = callId,
                number = participant.number,
                status = "declined"
            })
        end
    end

    cb(true)

    if Config.Debug then
        print("^3[DEBUG][phone:rejectGroupCall] ^7" .. participant.number .. " hat Einladung zu Anruf " .. callId .. " abgelehnt")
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

-- Guthabenstatus prüfen
ESX.RegisterServerCallback('phone:checkBalance', function(source, cb)
    local balance = exports.DarkRoses_Phone:getPhoneBalance(source)
    local canAfford1Min = Config.PhoneApp.EnableCallCost and CanAffordCall(source, 60) or true
    local costPerMinute = Config.PhoneApp.EnableCallCost and Config.PhoneApp.CallCostPerMinute or 0

    cb({
        balance = balance,
        canAffordCall = canAfford1Min,
        costPerMinute = costPerMinute,
        costEnabled = Config.PhoneApp.EnableCallCost
    })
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

-- CALLBACKS FÜR YACA INTEGRATION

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

-- KONTINUIERLICHE KOSTENÜBERWACHUNG FÜR AKTIVE ANRUFE
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(30000) -- Alle 30 Sekunden prüfen

        for callId, call in pairs(activeCalls) do
            if call.status == "active" and Config.PhoneApp.EnableCallCost then
                CheckCallAffordability(callId)
            end
        end
    end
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

    -- Aktive Anrufe/Gruppenanrufe des Spielers beenden bzw. verlassen
    for id, call in pairs(activeCalls) do
        if call.participants and call.participants[source] then
            if Config.Debug then
                print("^3[DEBUG][phone:playerDropped] ^7Spieler " .. source .. " hat die Verbindung verloren, Anruf " .. id)
            end

            LeaveOrEndCall(id, source)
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

-- Admin-Command zum Anzeigen aktiver Anrufe mit Kostendetails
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
        local participantCount = CountParticipants(call)

        -- Kostenberechnung
        local currentCost = 0
        if Config.PhoneApp.EnableCallCost and call.status == "active" then
            currentCost = CalculateCallCost(duration)
        end

        print("^7Call ID: " .. callId .. (participantCount > 2 and " [GRUPPENANRUF, " .. participantCount .. " Teilnehmer]" or ""))
        print("^7  Anrufer: " .. callerName .. " (ID: " .. call.caller .. ") - " .. call.callerNumber .. " - Speaker: " .. callerSpeaker)
        print("^7  Angerufener: " .. targetName .. " (ID: " .. call.target .. ") - " .. call.targetNumber .. " - Speaker: " .. targetSpeaker)
        print("^7  Status: " .. call.status)
        print("^7  Dauer: " .. duration .. "s")

        if Config.PhoneApp.EnableCallCost then
            print("^7  Aktuelle Kosten: " .. string.format("%.2f", currentCost) .. "$")
            print("^7  Kosten/Min: " .. Config.PhoneApp.CallCostPerMinute .. "$")
        end

        print("^7  ================")
    end

    if activeCallsCount == 0 then
        print("^7Keine aktiven Anrufe")
    end

    print("^3[ADMIN] ^7=== GESAMT: " .. activeCallsCount .. " ANRUFE ===")

    local costInfo = Config.PhoneApp.EnableCallCost and " (Kosten aktiviert)" or " (Kostenfrei)"
    TriggerClientEvent('esx:showNotification', source,
        '~b~Aktive Anrufe: ~w~' .. activeCallsCount .. costInfo .. '\n~g~Details in der Konsole')
end, false)

-- Admin-Command für Kostenstatistiken
RegisterCommand('callcoststats', function(source, args, rawCommand)
    local xPlayer = ESX.GetPlayerFromId(source)

    if not xPlayer then
        return
    end

    -- Prüfen, ob der Spieler Admin-Rechte hat
    if xPlayer.getGroup() ~= 'admin' and xPlayer.getGroup() ~= 'superadmin' then
        TriggerClientEvent('esx:showNotification', source, '~r~Du hast keine Berechtigung für diesen Befehl!')
        return
    end

    print("^3[ADMIN] ^7=== ANRUFKOSTEN STATISTIKEN ===")
    print("^7Anrufkosten aktiviert: " .. (Config.PhoneApp.EnableCallCost and "JA" or "NEIN"))

    if Config.PhoneApp.EnableCallCost then
        print("^7Kosten pro Minute: " .. Config.PhoneApp.CallCostPerMinute .. "$")
        print("^7Kosten pro Sekunde: " .. string.format("%.4f", Config.PhoneApp.CallCostPerMinute / 60) .. "$")
        print("^7Mindestkosten (10s): " .. string.format("%.2f", Config.PhoneApp.CallCostPerMinute / 6) .. "$")

        -- Beispielkosten anzeigen
        local durations = {30, 60, 120, 300, 600}
        print("^7")
        print("^7Beispiel-Kosten:")
        for _, dur in ipairs(durations) do
            local cost = CalculateCallCost(dur)
            local minutes = math.floor(dur / 60)
            local seconds = dur % 60
            print(string.format("^7  %02d:%02d - %.2f$", minutes, seconds, cost))
        end
    end

    -- Aktuelle Guthaben-Übersicht
    print("^7")
    print("^7=== AKTUELLE SPIELER GUTHABEN ===")
    local playersWithBalance = {}

    for _, playerId in ipairs(GetPlayers()) do
        local targetPlayer = ESX.GetPlayerFromId(tonumber(playerId))
        if targetPlayer then
            local balance = exports.DarkRoses_Phone:getPhoneBalance(tonumber(playerId))
            table.insert(playersWithBalance, {
                id = playerId,
                name = targetPlayer.getName(),
                balance = balance
            })
        end
    end

    -- Sortieren nach Guthaben (niedrigste zuerst)
    table.sort(playersWithBalance, function(a, b)
        return a.balance < b.balance
    end)

    for _, player in ipairs(playersWithBalance) do
        local status = ""
        if Config.PhoneApp.EnableCallCost then
            local canAfford = CanAffordCall(tonumber(player.id), 60)
            status = canAfford and "✓" or "✗"
        end
        print("^7ID: " .. player.id .. " | " .. player.name .. " | " .. player.balance .. "$ " .. status)
    end

    print("^3[ADMIN] ^7=== ENDE STATISTIKEN ===")

    TriggerClientEvent('esx:showNotification', source,
        '~b~Kostenstatistiken in der Konsole angezeigt')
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

    -- Anrufkosten-System Status
    if Config.PhoneApp.EnableCallCost then
        print("^2[DarkRoses_Phone] ^7Anrufkosten-System: ~g~AKTIVIERT")
        print("^2[DarkRoses_Phone] ^7Kosten pro Minute: ~y~" .. Config.PhoneApp.CallCostPerMinute .. "$")
        print("^2[DarkRoses_Phone] ^7Verwende '/callcoststats' für detaillierte Informationen")
    else
        print("^3[DarkRoses_Phone] ^7Anrufkosten-System: ~y~DEAKTIVIERT")
        print("^3[DarkRoses_Phone] ^7Alle Anrufe sind kostenfrei")
    end

    -- Gruppenanruf-System Status
    if Config.PhoneApp.EnableGroupCalls then
        print("^2[DarkRoses_Phone] ^7Gruppenanrufe: ~g~AKTIVIERT (max. " .. (Config.PhoneApp.MaxGroupCallParticipants or 5) .. " Teilnehmer)")
    else
        print("^3[DarkRoses_Phone] ^7Gruppenanrufe: ~y~DEAKTIVIERT")
    end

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
