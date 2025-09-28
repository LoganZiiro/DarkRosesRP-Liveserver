local ESX = nil

Citizen.CreateThread(function()
    while ESX == nil do
        TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
        Citizen.Wait(0)
    end
end)

local function ensureString(value)
    if value == nil then return nil end
    return tostring(value)
end

RegisterNUICallback('getMessages', function(data, cb)
    ESX.TriggerServerCallback('phone:getMessageThreads', function(threads)
        cb({ threads = threads or {} })
    end)
end)

RegisterNUICallback('getMessageThread', function(data, cb)
    local threadId = data and data.threadId

    if not threadId then
        cb({ success = false, message = 'Ungültige Unterhaltung.' })
        return
    end

    ESX.TriggerServerCallback('phone:getMessageThread', function(response)
        cb(response or { success = false, message = 'Keine Daten.' })
    end, ensureString(threadId))
end)

RegisterNUICallback('sendMessage', function(data, cb)
    local threadId = data and data.threadId
    local message = data and data.message

    if not threadId or not message or message == '' then
        cb({ success = false, message = 'Nachricht fehlt.' })
        return
    end

    ESX.TriggerServerCallback('phone:sendMessage', function(response)
        cb(response or { success = false, message = 'Unbekannter Fehler.' })
    end, ensureString(threadId), message)
end)

RegisterNUICallback('createMessageThread', function(data, cb)
    local number = data and data.number
    local message = data and data.message

    if not number or number == '' or not message or message == '' then
        cb({ success = false, message = 'Nummer oder Nachricht fehlt.' })
        return
    end

    ESX.TriggerServerCallback('phone:createMessageThread', function(response)
        cb(response or { success = false, message = 'Fehler beim Erstellen.' })
    end, ensureString(number), message)
end)

RegisterNUICallback('deleteMessageThread', function(data, cb)
    local threadId = data and data.threadId

    if not threadId then
        cb({ success = false, message = 'Ungültige Unterhaltung.' })
        return
    end

    ESX.TriggerServerCallback('phone:deleteMessageThread', function(success)
        cb({ success = success == true })
    end, ensureString(threadId))
end)

RegisterNUICallback('getSmsBalance', function(data, cb)
    ESX.TriggerServerCallback('phone:getSmsBalance', function(response)
        cb(response or { balance = 0, smsCost = 0, costEnabled = false, maxLength = 160 })
    end)
end)

RegisterNUICallback('getMessengerContacts', function(data, cb)
    ESX.TriggerServerCallback('phone:getMessengerContacts', function(contacts)
        cb({ contacts = contacts or {} })
    end)
end)

RegisterNetEvent('phone:messengerReceive')
AddEventHandler('phone:messengerReceive', function(payload)
    if not payload then return end

    if payload.notify then
        ESX.ShowNotification(payload.notify)
    end

    SendNUIMessage({
        action = payload.action or 'messengerIncomingMessage',
        threadId = payload.threadId,
        from = payload.from,
        preview = payload.preview,
        refresh = payload.refresh,
        force = payload.force
    })
end)

RegisterNetEvent('phone:messengerRefresh')
AddEventHandler('phone:messengerRefresh', function(data)
    SendNUIMessage({
        action = 'messengerRefresh',
        threadId = data and data.threadId,
        from = data and data.from,
        preview = data and data.preview
    })
end)
