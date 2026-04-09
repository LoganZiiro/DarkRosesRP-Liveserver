-- ══════════════════════════════════════════════════════════════════════════
-- App: Einstellungen — Client  (inkl. YaCA-Voice Integration)
-- ══════════════════════════════════════════════════════════════════════════

-- ─── YaCA Voice ─────────────────────────────────────────────────────────

local isTalking = false

-- Sprachbereich & verfügbare Stufen an die UI senden
RegisterNUICallback('getVoiceData', function(_, cb)
    if not Config.YaCA.Enabled then
        cb({ ok = false })
        return
    end

    local current = exports['yaca']:getVoiceRange()
    cb({
        ok      = true,
        ranges  = Config.YaCA.Ranges,
        current = current,
    })
end)

-- Sprachbereich setzen
RegisterNUICallback('setVoiceRange', function(data, cb)
    if not Config.YaCA.Enabled then
        cb({ ok = false, error = 'YaCA nicht aktiv' })
        return
    end

    local range = tonumber(data.range)
    if not range then
        cb({ ok = false, error = 'Ungültiger Bereich' })
        return
    end

    exports['yaca']:setVoiceRange(range)
    TriggerServerEvent('homelands_phone:settings:saveVoiceRange', range)
    cb({ ok = true })
end)

-- Sprechstatus überwachen → Voice-Indikator in der Statusleiste
if Config.YaCA.Enabled then
    CreateThread(function()
        while true do
            Wait(100)
            local talking = exports['yaca']:isPlayerTalking(GetPlayerServerId(PlayerId()))
            if talking ~= isTalking then
                isTalking = talking
                SendNUIMessage({ action = 'voiceState', data = { talking = isTalking } })
            end
        end
    end)
end

-- ─── Allgemeine Einstellungen ────────────────────────────────────────────

-- Einstellung speichern (Toggle etc.)
RegisterNUICallback('settings:save', function(data, cb)
    TriggerServerEvent('homelands_phone:settings:save', data)
    cb({ ok = true })
end)

-- Einstellungen laden
RegisterNUICallback('settings:load', function(_, cb)
    TriggerServerEvent('homelands_phone:settings:get')
    cb({ ok = true })
end)

-- Server schickt Einstellungen zurück
RegisterNetEvent('homelands_phone:settings:receive', function(settings)
    SendNUIMessage({ action = 'settings:receive', data = settings })
end)
