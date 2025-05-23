-- Variablen, um den aktuellen Zustand des Lautsprechers und der Stummschaltung zu speichern
local speakerState = false
local muteState = false

-- Befehl zum Umschalten des Lautsprechers
RegisterCommand('togglePhoneSpeaker', function(source, args, rawCommand)
    -- Um den Lautsprecher ein- oder auszuschalten, wird der Zustand umgekehrt
    speakerState = not speakerState  -- Umkehren des aktuellen Zustands

    -- Aktivieren oder Deaktivieren des Lautsprechers
    exports['yaca-voice']:enablePhoneSpeaker(source, speakerState)

    -- Rückmeldung an den Spieler
    if speakerState then
        TriggerClientEvent('chat:addMessage', source, {
            args = { '^2[Lautsprecher]', 'Der Lautsprecher wurde aktiviert.' }
        })
    else
        TriggerClientEvent('chat:addMessage', source, {
            args = { '^1[Lautsprecher]', 'Der Lautsprecher wurde deaktiviert.' }
        })
    end
end, false)

-- Befehl zum Umschalten der Stummschaltung
RegisterCommand('toggleMutePhone', function(source, args, rawCommand)
    -- Um die Stummschaltung ein- oder auszuschalten, wird der Zustand umgekehrt
    muteState = not muteState  -- Umkehren des aktuellen Zustands

    -- Aktivieren oder Deaktivieren der Stummschaltung
    exports['yaca-voice']:muteOnPhone(source, muteState)

    -- Rückmeldung an den Spieler
    if muteState then
        TriggerClientEvent('chat:addMessage', source, {
            args = { '^1[Stummschaltung]', 'Du bist stummgeschaltet.' }
        })
    else
        TriggerClientEvent('chat:addMessage', source, {
            args = { '^2[Stummschaltung]', 'Du bist wieder hörbar.' }
        })
    end
end, false)
