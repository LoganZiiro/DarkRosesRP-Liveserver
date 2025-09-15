-- server/events/standing_orders_events.lua

-- Dauerauftrag erstellen
RegisterNetEvent('DarkRoses_Banking:createStandingOrder')
AddEventHandler('DarkRoses_Banking:createStandingOrder', function(data)
    local source = source
    local success, result = StandingOrders.CreateStandingOrder(source, data)
    
    if success then
        TriggerClientEvent('DarkRoses_Notify:Notify', source,
            'Bank',
            'Dauerauftrag erfolgreich erstellt (ID: ' .. result .. ')',
            'success',
            5000,
            'fas fa-calendar-check'
        )
        TriggerClientEvent('DarkRoses_Banking:updateUI', source)
    else
        TriggerClientEvent('DarkRoses_Notify:Notify', source,
            'Bank',
            result,
            'error',
            5000,
            'fas fa-times-circle'
        )
    end
end)

-- Dauerauftrag löschen
RegisterNetEvent('DarkRoses_Banking:deleteStandingOrder')
AddEventHandler('DarkRoses_Banking:deleteStandingOrder', function(orderId)
    local source = source
    local success, result = StandingOrders.DeleteStandingOrder(source, orderId)
    
    if success then
        TriggerClientEvent('DarkRoses_Notify:Notify', source,
            'Bank',
            result,
            'success',
            5000,
            'fas fa-trash'
        )
        TriggerClientEvent('DarkRoses_Banking:updateStandingOrders', source)
    else
        TriggerClientEvent('DarkRoses_Notify:Notify', source,
            'Bank',
            result,
            'error',
            5000,
            'fas fa-times-circle'
        )
    end
end)

-- Dauerauftrag pausieren
RegisterNetEvent('DarkRoses_Banking:pauseStandingOrder')
AddEventHandler('DarkRoses_Banking:pauseStandingOrder', function(orderId)
    local source = source
    local success, result = StandingOrders.ToggleStandingOrder(source, orderId, 'pause')
    
    if success then
        TriggerClientEvent('DarkRoses_Notify:Notify', source,
            'Bank',
            result,
            'warning',
            5000,
            'fas fa-pause'
        )
        TriggerClientEvent('DarkRoses_Banking:updateStandingOrders', source)
    else
        TriggerClientEvent('DarkRoses_Notify:Notify', source,
            'Bank',
            result,
            'error',
            5000,
            'fas fa-times-circle'
        )
    end
end)

-- Dauerauftrag wieder aktivieren
RegisterNetEvent('DarkRoses_Banking:resumeStandingOrder')
AddEventHandler('DarkRoses_Banking:resumeStandingOrder', function(orderId)
    local source = source
    local success, result = StandingOrders.ToggleStandingOrder(source, orderId, 'resume')
    
    if success then
        TriggerClientEvent('DarkRoses_Notify:Notify', source,
            'Bank',
            result,
            'success',
            5000,
            'fas fa-play'
        )
        TriggerClientEvent('DarkRoses_Banking:updateStandingOrders', source)
    else
        TriggerClientEvent('DarkRoses_Notify:Notify', source,
            'Bank',
            result,
            'error',
            5000,
            'fas fa-times-circle'
        )
    end
end)

-- Admin Commands für Daueraufträge
if Config.Admin.enabled then
    -- Manuelle Ausführung aller fälligen Daueraufträge
    RegisterCommand('banking_process_standing_orders', function(source)
        local xPlayer = ESX.GetPlayerFromId(source)
        if not xPlayer then return end
        
        local group = xPlayer.getGroup()
        local isAdmin = false
        for i = 1, #Config.Admin.groups do
            if group == Config.Admin.groups[i] then
                isAdmin = true
                break
            end
        end
        
        if isAdmin then
            local processed, failed = StandingOrders.ProcessDueOrders()
            TriggerClientEvent('DarkRoses_Notify:Notify', source,
                'Admin',
                'Daueraufträge verarbeitet: ' .. processed .. ' erfolgreich, ' .. failed .. ' fehlgeschlagen',
                'success',
                8000
            )
        else
            TriggerClientEvent('DarkRoses_Notify:Notify', source,
                'System',
                'Keine Berechtigung',
                'error',
                3000
            )
        end
    end, false)
    
    -- Alle Daueraufträge anzeigen (Admin)
    RegisterCommand('banking_standing_orders_admin', function(source)
        local xPlayer = ESX.GetPlayerFromId(source)
        if not xPlayer then return end
        
        local group = xPlayer.getGroup()
        local isAdmin = false
        for i = 1, #Config.Admin.groups do
            if group == Config.Admin.groups[i] then
                isAdmin = true
                break
            end
        end
        
        if isAdmin then
            TriggerClientEvent('DarkRoses_Banking:openStandingOrdersAdmin', source)
        else
            TriggerClientEvent('DarkRoses_Notify:Notify', source,
                'System',
                'Keine Berechtigung',
                'error',
                3000
            )
        end
    end, false)
end

print('^2[DarkRoses Banking]^7 Dauerauftrag Events geladen!')