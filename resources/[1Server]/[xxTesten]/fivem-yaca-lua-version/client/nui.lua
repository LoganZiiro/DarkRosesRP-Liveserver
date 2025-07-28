-- client/nui.lua

YACA.NUI.isReady = false -- Status, ob die NUI geladen und bereit ist

function YACA.NUI.Init()
    if Config.Debug then
        print('^[YACA-LUA]^: NUI-Modul initialisiert.')
    end

    -- Registriere einen Callback, um Nachrichten VON der NUI zu empfangen.
    -- 'nuiReady' ist ein von uns definierter Nachrichten-Typ, den das JS senden wird.
    RegisterNUICallback('nuiReady', function(data, cb)
        YACA.NUI.isReady = true
        if Config.Debug then
            print('^[YACA-LUA]^: NUI ist jetzt bereit (nuiReady Nachricht von JS empfangen).')
        end

        -- Nachdem die NUI bereit ist, könnten wir initiale Daten senden,
        -- z.B. die aktuelle Sprachreichweite.
        local currentCoreRange = YACA.Core.GetCurrentVoiceRange()
        if currentCoreRange then
             YACA.NUI.UpdateVoiceSettings({
                rangeName = currentCoreRange.name,
                rangeValue = currentCoreRange.range
            })
        end
        -- Und den aktuellen Sprechstatus (sollte initial false sein)
        YACA.NUI.SetTalkingState(YACA.Core.isTalking)


        cb('ok') -- Wichtig: Bestätigungs-Callback an NUI zurücksenden.
    end)
end

-- Funktion, um der NUI den Sprechstatus mitzuteilen
function YACA.NUI.SetTalkingState(isTalking)
    if not YACA.NUI.isReady then
        if Config.Debug then
            print('^[YACA-LUA]^: Warnung - NUI nicht bereit für SetTalkingState. Nachricht wird ggf. später gesendet oder verworfen.')
        end
        return -- Nicht senden, wenn NUI nicht bereit ist (oder in eine Warteschlange packen)
    end
    SendNUIMessage({
        type = "setTalkingState",
        state = isTalking
    })
    if Config.Debug then
        print('^[YACA-LUA]^: NUI-Nachricht gesendet: setTalkingState - ' .. tostring(isTalking))
    end
end

-- Funktion, um der NUI die geänderte Sprachreichweite und andere Einstellungen mitzuteilen
function YACA.NUI.UpdateVoiceSettings(payload)
    if not YACA.NUI.isReady then
        if Config.Debug then
            print('^[YACA-LUA]^: Warnung - NUI nicht bereit für UpdateVoiceSettings. Nachricht wird ggf. später gesendet oder verworfen.')
        end
        return -- Nicht senden, wenn NUI nicht bereit ist
    end
    SendNUIMessage({
        type = "updateVoiceSettings",
        payload = payload -- payload kann z.B. { rangeName = "Flüstern", rangeValue = 3.0 } sein
    })
    if Config.Debug then
        print('^[YACA-LUA]^: NUI-Nachricht gesendet: updateVoiceSettings mit Payload: rangeName=' .. Zustand.payload.rangeName)
    end
end