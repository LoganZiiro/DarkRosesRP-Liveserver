-- Ohrhoerer-Logik: Lautsprecher an = KEIN Ohrhoerer drin (Umgebung hoert den Funk mit).
-- Nutzt den Radio-Speaker-Patch in yaca-voice (siehe yaca-voice/RADIO-SPEAKER.md).

local function getSpeakerEnabled(src)
    local ok, result = pcall(function()
        return exports['yaca-voice']:isRadioSpeakerEnabled(src)
    end)

    if not ok then
        -- Export fehlt -> es laeuft noch das ungepatchte yaca-voice!
        print(('[Funk] FEHLER: isRadioSpeakerEnabled existiert nicht - laeuft das gepatchte yaca-voice? (%s)'):format(tostring(result)))
        return nil
    end

    return result == true
end

RegisterNetEvent('homelands_funk:toggleSpeaker', function()
    local src = source

    local before = getSpeakerEnabled(src)
    if before == nil then
        return
    end

    local wanted = not before
    exports['yaca-voice']:enableRadioSpeaker(src, wanted)

    -- Zustand zuruecklesen statt blind annehmen - wenn YaCA die Aenderung ablehnt,
    -- zeigt die UI sonst einen falschen Zustand an.
    local actual = getSpeakerEnabled(src)

    print(('[Funk] toggleSpeaker Spieler %s: vorher=%s gewollt=%s jetzt=%s'):format(
        src, tostring(before), tostring(wanted), tostring(actual)))

    if actual ~= wanted then
        print(('[Funk] WARNUNG: yaca-voice hat die Aenderung nicht uebernommen (Spieler %s). Ist radioSettings.speaker.enabled=true in yaca-voice config/shared.json5 und wurde yaca-voice seit dem Patch neugestartet?'):format(src))
    end

    TriggerClientEvent('homelands_funk:speakerState', src, actual == true)
end)

RegisterNetEvent('homelands_funk:requestSpeakerState', function()
    local src = source
    local enabled = getSpeakerEnabled(src)
    TriggerClientEvent('homelands_funk:speakerState', src, enabled == true)
end)

-- Diagnose: /funkdiag im Chat/Konsole des Spielers, Ausgabe hier in der Server-Konsole.
RegisterNetEvent('homelands_funk:diag', function()
    local src = source
    print(('[Funk-Diag] Server: Spieler %s speakerEnabled=%s'):format(src, tostring(getSpeakerEnabled(src))))
end)
