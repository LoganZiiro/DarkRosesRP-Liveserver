-- ══════════════════════════════════════════════════════════════════════════
-- App: Nachrichten — Client
-- ══════════════════════════════════════════════════════════════════════════

-- Konversationen abrufen
RegisterNUICallback('getMessages', function(_, cb)
    TriggerServerEvent('homelands_phone:messages:get')
    cb({ ok = true })
end)

-- Nachricht senden
RegisterNUICallback('sendMessage', function(data, cb)
    local targetId = tonumber(data.targetId)
    local text     = tostring(data.text or ''):gsub('%s+', ' ')

    if not targetId or text == '' or #text > 256 then
        cb({ ok = false, error = 'Ungültige Nachricht' })
        return
    end

    TriggerServerEvent('homelands_phone:messages:send', targetId, text)
    cb({ ok = true })
end)

-- Server schickt Konversationen zurück
RegisterNetEvent('homelands_phone:messages:receive', function(messages)
    SendNUIMessage({ action = 'receiveMessages', data = { messages = messages } })
end)

-- Eingehende Nachricht (Echtzeit)
RegisterNetEvent('homelands_phone:messages:incoming', function(msg)
    SendNUIMessage({ action = 'receiveMessage', data = msg })
end)
