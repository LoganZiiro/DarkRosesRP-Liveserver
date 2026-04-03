function ShowNotification(message, type)
    if not message then
        return
    end
    
    if GetResourceState('ox_lib') == 'started' then
        lib.notify({
            title = _('garage_title'),
            description = message,
            type = type or 'info'
        })
    else
        -- Fallback
        if ESX then
            ESX.ShowNotification(message, type or 'info', 5000)
        end
    end
end

-- Event-Handler für Server-seitige Notifications
RegisterNetEvent('homelands_garage:client:notify')
AddEventHandler('homelands_garage:client:notify', function(message, type)
    ShowNotification(message, type)
end)

