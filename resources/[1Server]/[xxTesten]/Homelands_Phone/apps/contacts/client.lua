-- ══════════════════════════════════════════════════════════════════════════
-- App: Kontakte — Client
-- ══════════════════════════════════════════════════════════════════════════

-- Kontakte abrufen
RegisterNUICallback('getContacts', function(_, cb)
    TriggerServerEvent('homelands_phone:contacts:get')
    cb({ ok = true })
end)

-- Kontakt speichern
RegisterNUICallback('saveContact', function(data, cb)
    if not data.name or data.name == '' then
        cb({ ok = false, error = 'Name fehlt' })
        return
    end
    TriggerServerEvent('homelands_phone:contacts:save', {
        name   = tostring(data.name),
        number = tostring(data.number or ''),
    })
    cb({ ok = true })
end)

-- Kontakt löschen
RegisterNUICallback('deleteContact', function(data, cb)
    local id = tonumber(data.id)
    if not id then
        cb({ ok = false, error = 'Ungültige ID' })
        return
    end
    TriggerServerEvent('homelands_phone:contacts:delete', id)
    cb({ ok = true })
end)

-- Server schickt aktualisierte Liste
RegisterNetEvent('homelands_phone:contacts:receive', function(contacts)
    SendNUIMessage({ action = 'receiveContacts', data = { contacts = contacts } })
end)
