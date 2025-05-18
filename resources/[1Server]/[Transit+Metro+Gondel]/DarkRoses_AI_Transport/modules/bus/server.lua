local ESX = exports["es_extended"]:getSharedObject()

-- Active buses with passenger info
local activeBuses = {}

-- Event for bus boarding (removed payment requirement)
RegisterServerEvent('DarkRoses_Transport:boardBusAfterPayment')
AddEventHandler('DarkRoses_Transport:boardBusAfterPayment', function(routeId, stopIndex)
    local source = source
    -- Direct boarding without payment check
    TriggerClientEvent('DarkRoses_Transport:boardBusAfterPayment', source, routeId, stopIndex)
end)

-- Register a new bus with the system
RegisterServerEvent('DarkRoses_Transport:registerBus')
AddEventHandler('DarkRoses_Transport:registerBus', function(busNetId, routeId)
    local busId = busNetId
    
    -- Create an entry for this bus if it doesn't exist
    if not activeBuses[busId] then
        activeBuses[busId] = {
            routeId = routeId,
            passengers = {},
            passengerCount = 0
        }
        
        if Config.Debug then
            print('[DarkRoses_Transport] Bus registered: ' .. busId .. ' on route ' .. routeId)
        end
    end
end)

-- Add passenger to bus
RegisterServerEvent('DarkRoses_Transport:addPassengerToBus')
AddEventHandler('DarkRoses_Transport:addPassengerToBus', function(busNetId)
    local source = source
    local busId = busNetId
    
    if activeBuses[busId] then
        -- Check if bus is at max capacity
        if activeBuses[busId].passengerCount >= Config.BusSystem.MaxPassengers then
            TriggerClientEvent('DarkRoses_Notify:Notify', source, 'Bus', 
                Config.Locales[Config.Locale]['bus_full'], 
                'warning', 5000, 'fas fa-bus', 'warning.ogg')
            return
        end
        
        -- Add player to bus passenger list
        activeBuses[busId].passengers[source] = true
        activeBuses[busId].passengerCount = activeBuses[busId].passengerCount + 1
        
        TriggerClientEvent('DarkRoses_Notify:Notify', source, 'Bus', 
            Config.Locales[Config.Locale]['board_bus'], 
            'success', 3000, 'fas fa-bus', 'chime.ogg')
            
        if Config.Debug then
            print('[DarkRoses_Transport] Player ' .. source .. ' boarded bus ' .. busId)
        end
    else
        if Config.Debug then
            print('[DarkRoses_Transport] Error: Bus ' .. busId .. ' not found in active buses')
        end
    end
end)

-- Remove passenger from bus
RegisterServerEvent('DarkRoses_Transport:removePassengerFromBus')
AddEventHandler('DarkRoses_Transport:removePassengerFromBus', function(busNetId)
    local source = source
    local busId = busNetId
    
    if activeBuses[busId] and activeBuses[busId].passengers[source] then
        -- Remove player from bus passenger list
        activeBuses[busId].passengers[source] = nil
        activeBuses[busId].passengerCount = activeBuses[busId].passengerCount - 1
        
        TriggerClientEvent('DarkRoses_Notify:Notify', source, 'Bus', 
            Config.Locales[Config.Locale]['leave_bus'], 
            'primary', 3000, 'fas fa-bus', 'click.ogg')
            
        if Config.Debug then
            print('[DarkRoses_Transport] Player ' .. source .. ' left bus ' .. busId)
        end
    end
end)

-- Announce next stop to all passengers
RegisterServerEvent('DarkRoses_Transport:announceNextStop')
AddEventHandler('DarkRoses_Transport:announceNextStop', function(busNetId, stopName)
    local busId = busNetId
    
    if activeBuses[busId] then
        for passengerId, _ in pairs(activeBuses[busId].passengers) do
            TriggerClientEvent('DarkRoses_Notify:Notify', passengerId, 'Bus Info', 
                string.format(Config.Locales[Config.Locale]['next_stop'], stopName), 
                'primary', 5000, 'fas fa-info-circle')
        end
    end
end)

-- Announce arrival at stop to all passengers
RegisterServerEvent('DarkRoses_Transport:announceArrival')
AddEventHandler('DarkRoses_Transport:announceArrival', function(busNetId, stopName)
    local busId = busNetId
    
    if activeBuses[busId] then
        for passengerId, _ in pairs(activeBuses[busId].passengers) do
            TriggerClientEvent('DarkRoses_Notify:Notify', passengerId, 'Bus Info', 
                string.format(Config.Locales[Config.Locale]['arriving_at'], stopName), 
                'success', 5000, 'fas fa-map-marker-alt')
            
            -- Trigger client event to show exit option
            TriggerClientEvent('DarkRoses_Transport:busArrivedAtStop', passengerId)
        end
    end
end)

-- Unregister a bus when it's removed
RegisterServerEvent('DarkRoses_Transport:unregisterBus')
AddEventHandler('DarkRoses_Transport:unregisterBus', function(busNetId)
    local busId = busNetId
    
    if activeBuses[busId] then
        -- Notify all passengers that they need to exit
        for passengerId, _ in pairs(activeBuses[busId].passengers) do
            TriggerClientEvent('DarkRoses_Transport:forceBusExit', passengerId)
        end
        
        -- Remove the bus from active buses
        activeBuses[busId] = nil
        
        if Config.Debug then
            print('[DarkRoses_Transport] Bus unregistered: ' .. busId)
        end
    end
end)

-- Handle player disconnecting while on bus
AddEventHandler('playerDropped', function()
    local source = source
    
    -- Check all buses for this player
    for busId, busData in pairs(activeBuses) do
        if busData.passengers[source] then
            -- Remove player from bus passenger list
            busData.passengers[source] = nil
            busData.passengerCount = busData.passengerCount - 1
            
            if Config.Debug then
                print('[DarkRoses_Transport] Player ' .. source .. ' disconnected while on bus ' .. busId)
            end
        end
    end
end)