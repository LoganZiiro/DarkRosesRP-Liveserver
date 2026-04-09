-- ══════════════════════════════════════════════════════════════════════════
-- App: Telefon — Client
-- ══════════════════════════════════════════════════════════════════════════

-- Anruf initiieren
RegisterNUICallback('phone:call', function(data, cb)
    local number = tostring(data.number or '')
    if number == '' then
        cb({ ok = false, error = 'Keine Nummer angegeben' })
        return
    end
    TriggerServerEvent('homelands_phone:phone:call', number)
    cb({ ok = true })
end)

-- Anruf beenden
RegisterNUICallback('phone:hangup', function(_, cb)
    TriggerServerEvent('homelands_phone:phone:hangup')
    cb({ ok = true })
end)

-- Letzte Anrufe abrufen
RegisterNUICallback('phone:getRecents', function(_, cb)
    TriggerServerEvent('homelands_phone:phone:getRecents')
    cb({ ok = true })
end)

-- Server schickt Anrufliste zurück
RegisterNetEvent('homelands_phone:phone:receiveRecents', function(recents)
    SendNUIMessage({ action = 'phone:receiveRecents', data = { recents = recents } })
end)

-- Eingehender Anruf
RegisterNetEvent('homelands_phone:phone:incoming', function(callerName, callerId)
    SendNUIMessage({
        action = 'phone:incoming',
        data   = { name = callerName, id = callerId }
    })
end)
