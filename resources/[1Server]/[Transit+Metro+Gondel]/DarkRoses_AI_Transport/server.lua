local ESX = exports["es_extended"]:getSharedObject()

-- Initialize database table if it doesn't exist
MySQL.ready(function()
    MySQL.Async.execute([[
        CREATE TABLE IF NOT EXISTS `bus_tickets` (
            `id` int(11) NOT NULL AUTO_INCREMENT,
            `identifier` varchar(50) NOT NULL,
            `ticket_type` varchar(20) NOT NULL,
            `expiry` DATETIME NOT NULL,
            PRIMARY KEY (`id`),
            KEY `identifier` (`identifier`)
        )
    ]], {})
    
    if Config.Debug then
        print('[DarkRoses_Transport] Bus tickets database table initialized')
    end
    
    -- Schedule automatic cleanup of expired tickets
    CreateThread(function()
        while true do
            -- Delete expired tickets
            MySQL.Async.execute('DELETE FROM `bus_tickets` WHERE `expiry` < NOW()', {})
            
            if Config.Debug then
                print('[DarkRoses_Transport] Cleaned up expired tickets')
            end
            
            -- Run this check once an hour
            Wait(3600000)
        end
    end)
end)

-- Check if player has valid ticket
ESX.RegisterServerCallback('DarkRoses_Transport:checkTicket', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    local identifier = xPlayer.getIdentifier()
    
    MySQL.Async.fetchAll('SELECT *, UNIX_TIMESTAMP(expiry) as expiry_unix FROM `bus_tickets` WHERE `identifier` = @identifier AND `expiry` > NOW()', {
        ['@identifier'] = identifier
    }, function(result)
        if result and #result > 0 then
            -- Player has valid ticket
            local ticketInfo = result[1]
            
            -- Debug info
            if Config.Debug then
                print('[DarkRoses_Transport] Ticket expiry raw: ', ticketInfo.expiry)
                print('[DarkRoses_Transport] Ticket expiry unix: ', ticketInfo.expiry_unix)
            end
            
            -- Convert to Unix timestamp and then format it
            local expiryUnix = ticketInfo.expiry_unix
            local expiryDate
            
            if expiryUnix and tonumber(expiryUnix) > 0 then
                expiryDate = os.date('%d.%m.%Y %H:%M', tonumber(expiryUnix))
                if Config.Debug then
                    print('[DarkRoses_Transport] Formatted date: ', expiryDate)
                end
            else
                expiryDate = "Unbekannt"
                if Config.Debug then
                    print('[DarkRoses_Transport] Cannot format date, using fallback')
                end
            end
            
            cb(true, expiryDate)
        else
            -- No valid ticket
            if Config.Debug then
                print('[DarkRoses_Transport] No valid ticket found')
            end
            cb(false, nil)
        end
    end)
end)

-- Register usable items for tickets
CreateThread(function()
    for _, ticketItem in pairs(Config.TicketSystem.Tickets) do
        ESX.RegisterUsableItem(ticketItem.ItemName, function(source)
            local xPlayer = ESX.GetPlayerFromId(source)
            local identifier = xPlayer.getIdentifier()
            
            -- Check if player already has a valid ticket
            MySQL.Async.fetchAll('SELECT *, UNIX_TIMESTAMP(expiry) as expiry_unix FROM `bus_tickets` WHERE `identifier` = @identifier AND `expiry` > NOW()', {
                ['@identifier'] = identifier
            }, function(result)
                if result and #result > 0 then
                    -- Player already has a valid ticket, show its expiry
                    local currentTicket = result[1]
                    local expiryUnix = currentTicket.expiry_unix
                    local expiryDate = "Unbekannt"
                    
                    if expiryUnix and tonumber(expiryUnix) > 0 then
                        expiryDate = os.date('%d.%m.%Y %H:%M', tonumber(expiryUnix))
                    end
                    
                    TriggerClientEvent('DarkRoses_Notify:Notify', source, 
                        Config.Locales[Config.Locale]['ticket_title'], 
                        string.format(Config.Locales[Config.Locale]['already_have_ticket'], expiryDate),
                        'warning', 5000, 'fas fa-ticket-alt', 'warning.ogg')
                else
                    -- Calculate expiry time based on ticket type
                    local expiryDate = os.time()
                    
                    if ticketItem.Duration == "day" then
                        expiryDate = expiryDate + 86400 -- 24 hours
                    elseif ticketItem.Duration == "week" then
                        expiryDate = expiryDate + 604800 -- 7 days
                    elseif ticketItem.Duration == "month" then
                        expiryDate = expiryDate + 2592000 -- 30 days
                    end
                    
                    -- Debug info
                    if Config.Debug then
                        print('[DarkRoses_Transport] Creating ticket with expiry timestamp: ', expiryDate)
                        print('[DarkRoses_Transport] Formatted as: ', os.date('%d.%m.%Y %H:%M', expiryDate))
                    end
                    
                    -- Insert new ticket into database
                    MySQL.Async.execute('INSERT INTO `bus_tickets` (`identifier`, `ticket_type`, `expiry`) VALUES (@identifier, @ticket_type, FROM_UNIXTIME(@expiry))', {
                        ['@identifier'] = identifier,
                        ['@ticket_type'] = ticketItem.Duration,
                        ['@expiry'] = expiryDate
                    })
                    
                    -- Remove item from inventory
                    xPlayer.removeInventoryItem(ticketItem.ItemName, 1)
                    
                    -- Send notification to player
                    local readableExpiry = os.date('%d.%m.%Y %H:%M', expiryDate)
                    TriggerClientEvent('DarkRoses_Notify:Notify', source, 
                        Config.Locales[Config.Locale]['ticket_title'], 
                        string.format(Config.Locales[Config.Locale]['ticket_activated'], ticketItem.Label, readableExpiry),
                        'success', 5000, 'fas fa-ticket-alt', 'chime.ogg')
                    
                    if Config.Debug then
                        print('[DarkRoses_Transport] Ticket activated for player ' .. source .. ' until ' .. readableExpiry)
                    end
                end
            end)
        end)
    end
end)

-- Send fare evasion dispatch alert
RegisterServerEvent('DarkRoses_Transport:fareEvasionDetected')
AddEventHandler('DarkRoses_Transport:fareEvasionDetected', function(coords)
    -- Check config for dispatch percentage chance
    if math.random(1, 100) <= Config.TicketSystem.FareEvasionDetectionChance then
        -- Send dispatch to configured jobs
        for _, job in pairs(Config.TicketSystem.DispatchJobs) do
            TriggerEvent('emergencydispatch:emergencycall:new', job, Config.Locales[Config.Locale]['fare_evasion_report'], coords, true)
        end
        
        if Config.Debug then
            print('[DarkRoses_Transport] Fare evasion dispatch sent at ' .. coords.x .. ', ' .. coords.y .. ', ' .. coords.z)
        end
    end
end)

-- Check player's ticket status when requested (e.g. from ATM or command)
RegisterCommand('ticketstatus', function(source, args, rawCommand)
    if source == 0 then return end -- Block command from console
    
    local xPlayer = ESX.GetPlayerFromId(source)
    local identifier = xPlayer.getIdentifier()
    
    MySQL.Async.fetchAll('SELECT *, UNIX_TIMESTAMP(expiry) as expiry_unix FROM `bus_tickets` WHERE `identifier` = @identifier AND `expiry` > NOW()', {
        ['@identifier'] = identifier
    }, function(result)
        if result and #result > 0 then
            -- Player has valid ticket
            local ticketInfo = result[1]
            local expiryUnix = ticketInfo.expiry_unix
            local expiryDate = "Unbekannt"
            
            if expiryUnix and tonumber(expiryUnix) > 0 then
                expiryDate = os.date('%d.%m.%Y %H:%M', tonumber(expiryUnix))
            end
            
            TriggerClientEvent('DarkRoses_Notify:Notify', source, 
                Config.Locales[Config.Locale]['ticket_title'], 
                string.format(Config.Locales[Config.Locale]['ticket_status_valid'], expiryDate),
                'primary', 5000, 'fas fa-ticket-alt', 'click.ogg')
        else
            -- No valid ticket
            TriggerClientEvent('DarkRoses_Notify:Notify', source, 
                Config.Locales[Config.Locale]['ticket_title'], 
                Config.Locales[Config.Locale]['ticket_status_invalid'],
                'error', 5000, 'fas fa-ticket-alt', 'error.ogg')
        end
    end)
end, false)