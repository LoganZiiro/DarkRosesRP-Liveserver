-- Ohrhoerer-Logik: Lautsprecher an = KEIN Ohrhoerer drin (Umgebung hoert den Funk mit).
-- Nutzt den Radio-Speaker-Patch in yaca-voice (siehe yaca-voice/RADIO-SPEAKER.md).

RegisterNetEvent('homelands_funk:toggleSpeaker', function()
    local src = source
    local newState = not exports['yaca-voice']:isRadioSpeakerEnabled(src)

    exports['yaca-voice']:enableRadioSpeaker(src, newState)
    TriggerClientEvent('homelands_funk:speakerState', src, newState)
end)

RegisterNetEvent('homelands_funk:requestSpeakerState', function()
    local src = source
    TriggerClientEvent('homelands_funk:speakerState', src, exports['yaca-voice']:isRadioSpeakerEnabled(src))
end)
