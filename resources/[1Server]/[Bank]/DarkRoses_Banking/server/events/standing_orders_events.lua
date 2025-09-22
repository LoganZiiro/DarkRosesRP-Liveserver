-- server/events/standing_orders_events.lua

-- Dauerauftrag erstellen
RegisterNetEvent('DarkRoses_Banking:createStandingOrder')
AddEventHandler('DarkRoses_Banking:createStandingOrder', function(data)
    local source = source
    local success, result = StandingOrders.CreateStandingOrder(source, data)
    
    if success then
        -- Notification entfernt
        TriggerClientEvent('DarkRoses_Banking:updateUI', source)
    else
        -- Notification entfernt
    end
end)

-- Dauerauftrag löschen
RegisterNetEvent('DarkRoses_Banking:deleteStandingOrder')
AddEventHandler('DarkRoses_Banking:deleteStandingOrder', function(orderId)
    local source = source
    local success, result = StandingOrders.DeleteStandingOrder(source, orderId)
    
    if success then
        -- Notification entfernt
        TriggerClientEvent('DarkRoses_Banking:updateStandingOrders', source)
    else
        -- Notification entfernt
    end
end)

-- Dauerauftrag pausieren
RegisterNetEvent('DarkRoses_Banking:pauseStandingOrder')
AddEventHandler('DarkRoses_Banking:pauseStandingOrder', function(orderId)
    local source = source
    local success, result = StandingOrders.ToggleStandingOrder(source, orderId, 'pause')
    
    if success then
        -- Notification entfernt
        TriggerClientEvent('DarkRoses_Banking:updateStandingOrders', source)
    else
        -- Notification entfernt
    end
end)

-- Dauerauftrag wieder aktivieren
RegisterNetEvent('DarkRoses_Banking:resumeStandingOrder')
AddEventHandler('DarkRoses_Banking:resumeStandingOrder', function(orderId)
    local source = source
    local success, result = StandingOrders.ToggleStandingOrder(source, orderId, 'resume')
    
    if success then
        -- Notification entfernt
        TriggerClientEvent('DarkRoses_Banking:updateStandingOrders', source)
    else
        -- Notification entfernt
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
            -- Notification entfernt
        else
            -- Notification entfernt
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
            -- Notification entfernt
        end
    end, false)
end

print('^2[DarkRoses Banking]^7 Dauerauftrag Events geladen!')