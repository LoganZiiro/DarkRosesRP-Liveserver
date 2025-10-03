local EmailApp = {}

EmailApp.config = {
    appName = 'email',
    appTitle = 'E-Mail',
    maxAccounts = 3
}

local function sendNuiMessage(payload)
    SendNUIMessage(payload)
end

local function triggerServer(event, ...)
    TriggerServerEvent(event, ...)
end

function EmailApp.init()
    print('[EmailApp] Client initialisiert')
end

function EmailApp.open()
    sendNuiMessage({
        type = 'openApp',
        app = EmailApp.config.appName,
        data = {
            title = EmailApp.config.appTitle
        }
    })

    triggerServer('tablet:email:init')
end

function EmailApp.close()
    sendNuiMessage({
        type = 'closeApp',
        app = EmailApp.config.appName
    })
end

local function forwardToNui(type, data)
    sendNuiMessage({
        type = type,
        data = data
    })
end

RegisterNetEvent('tablet:email:initData')
AddEventHandler('tablet:email:initData', function(payload)
    print('[EmailApp] DEBUG: Received initData:', json.encode(payload))
    forwardToNui('email:initData', payload)
end)

RegisterNetEvent('tablet:email:accountCreated')
AddEventHandler('tablet:email:accountCreated', function(payload)
    forwardToNui('email:accountCreated', payload)
end)

RegisterNetEvent('tablet:email:accountError')
AddEventHandler('tablet:email:accountError', function(message)
    forwardToNui('email:accountError', { message = message })
end)

RegisterNetEvent('tablet:email:accountRemoved')
AddEventHandler('tablet:email:accountRemoved', function(payload)
    forwardToNui('email:accountRemoved', payload)
end)

RegisterNetEvent('tablet:email:messages')
AddEventHandler('tablet:email:messages', function(payload)
    forwardToNui('email:messages', payload)
end)

RegisterNetEvent('tablet:email:sendResult')
AddEventHandler('tablet:email:sendResult', function(payload)
    forwardToNui('email:sendResult', payload)
end)

RegisterNUICallback('email:init', function(_, cb)
    triggerServer('tablet:email:init')
    cb({ success = true })
end)

RegisterNUICallback('email:createAccount', function(data, cb)
    if not data then
        cb({ success = false, message = 'Ungültige Daten' })
        return
    end
    triggerServer('tablet:email:createAccount', data)
    cb({ success = true })
end)

RegisterNUICallback('email:removeAccount', function(data, cb)
    if not data or not data.accountId then
        cb({ success = false, message = 'Account ID fehlt' })
        return
    end
    triggerServer('tablet:email:removeAccount', data.accountId)
    cb({ success = true })
end)

RegisterNUICallback('email:fetchMessages', function(data, cb)
    if not data or not data.accountId or not data.folder then
        cb({ success = false, message = 'Ungültige Parameter' })
        return
    end
    triggerServer('tablet:email:fetchMessages', data.accountId, data.folder)
    cb({ success = true })
end)

RegisterNUICallback('email:refresh', function(_, cb)
    triggerServer('tablet:email:refresh')
    cb({ success = true })
end)

RegisterNUICallback('email:send', function(data, cb)
    if not data or not data.accountId then
        cb({ success = false, message = 'Account fehlt' })
        return
    end
    triggerServer('tablet:email:send', data)
    cb({ success = true })
end)

return EmailApp

