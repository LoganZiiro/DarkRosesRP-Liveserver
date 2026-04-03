function SendNotification(source, message, type)
    if not source or not message then
        return
    end
    
    TriggerClientEvent('homelands_garage:client:notify', source, message, type or 'info')
end

function SendNotificationToAll(message, type)
    if not message then
        return
    end
    
    TriggerClientEvent('homelands_garage:client:notify', -1, message, type or 'info')
end

