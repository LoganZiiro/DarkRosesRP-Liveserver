-- Enhanced YACA Voice Integration
-- This file provides improved YACA Voice System integration with channel management

local YacaIntegration = {}
local activeChannels = {}

-- Create a voice channel for phone calls
function YacaIntegration.createPhoneChannel(callId)
    if activeChannels[callId] then
        print(string.format("[YACA Integration] Channel %d already exists", callId))
        return
    end
    
    -- Mark channel as active
    activeChannels[callId] = {
        created = os.time(),
        players = {}
    }
    
    -- Try different methods to create a channel
    -- Method 1: Direct channel creation events
    TriggerEvent('yaca:createChannel', callId)
    TriggerEvent('yaca:createPhoneChannel', callId)
    TriggerEvent('yaca:phone:createChannel', callId)
    
    -- Method 2: Export-based channel creation
    local success, hasExports = pcall(function()
        return exports['yaca-voice'] ~= nil
    end)
    
    if success and hasExports then
        local createFunctions = {
            'createChannel',
            'CreateChannel',
            'createPhoneChannel',
            'CreatePhoneChannel',
            'createCall',
            'CreateCall'
        }
        
        for _, funcName in ipairs(createFunctions) do
            local exportSuccess = pcall(function()
                if exports['yaca-voice'][funcName] then
                    exports['yaca-voice'][funcName](callId)
                    print(string.format("[YACA Integration] Created channel %d using export '%s'", callId, funcName))
                end
            end)
        end
    end
    
    print(string.format("[YACA Integration] Phone channel %d created", callId))
end

-- Enhanced function to add player to call with channel management
function YacaIntegration.addPlayerToPhoneCall(callId, playerId)
    -- Ensure channel exists
    if not activeChannels[callId] then
        YacaIntegration.createPhoneChannel(callId)
        Wait(100) -- Small delay to ensure channel is created
    end
    
    -- Add player to our tracking
    if activeChannels[callId] then
        table.insert(activeChannels[callId].players, playerId)
    end
    
    print(string.format("[YACA Integration] Adding player %d to phone call %d", playerId, callId))
    
    -- Method 1: Phone-specific YACA events
    TriggerEvent('yaca:phone:addPlayer', callId, playerId)
    TriggerEvent('yaca:addPlayerToPhoneCall', callId, playerId)
    TriggerClientEvent('yaca:phone:joinCall', playerId, callId)
    
    -- Method 2: Standard YACA channel events
    TriggerEvent('yaca:addPlayerToChannel', callId, playerId)
    TriggerEvent('yaca:joinChannel', playerId, callId)
    TriggerClientEvent('yaca:joinChannel', playerId, callId)
    
    -- Method 3: Alternative event names
    TriggerEvent('yaca:connect', playerId, callId)
    TriggerClientEvent('yaca:connect', playerId, callId)
    
    -- Method 4: Export-based (with pcall for safety)
    local success, hasExports = pcall(function()
        return exports['yaca-voice'] ~= nil
    end)
    
    if success and hasExports then
        -- Try phone-specific exports first
        local phoneExports = {
            'addPlayerToPhoneCall',
            'AddPlayerToPhoneCall',
            'phoneAddPlayer',
            'PhoneAddPlayer'
        }
        
        for _, funcName in ipairs(phoneExports) do
            pcall(function()
                if exports['yaca-voice'][funcName] then
                    exports['yaca-voice'][funcName](callId, playerId)
                    print(string.format("[YACA Integration] Added player using export '%s'", funcName))
                end
            end)
        end
        
        -- Try standard channel exports
        local channelExports = {
            'addPlayerToChannel',
            'AddPlayerToChannel',
            'joinChannel',
            'JoinChannel'
        }
        
        for _, funcName in ipairs(channelExports) do
            pcall(function()
                if exports['yaca-voice'][funcName] then
                    exports['yaca-voice'][funcName](callId, playerId)
                    print(string.format("[YACA Integration] Added player using export '%s'", funcName))
                end
            end)
        end
    end
end

-- Enhanced function to remove player from call
function YacaIntegration.removePlayerFromPhoneCall(callId, playerId)
    -- Update our tracking
    if activeChannels[callId] and activeChannels[callId].players then
        for i, player in ipairs(activeChannels[callId].players) do
            if player == playerId then
                table.remove(activeChannels[callId].players, i)
                break
            end
        end
    end
    
    print(string.format("[YACA Integration] Removing player %d from phone call %d", playerId, callId))
    
    -- Method 1: Phone-specific YACA events
    TriggerEvent('yaca:phone:removePlayer', callId, playerId)
    TriggerEvent('yaca:removePlayerFromPhoneCall', callId, playerId)
    TriggerClientEvent('yaca:phone:leaveCall', playerId, callId)
    
    -- Method 2: Standard YACA channel events
    TriggerEvent('yaca:removePlayerFromChannel', callId, playerId)
    TriggerEvent('yaca:leaveChannel', playerId, callId)
    TriggerClientEvent('yaca:leaveChannel', playerId, callId)
    
    -- Method 3: Alternative event names
    TriggerEvent('yaca:disconnect', playerId, callId)
    TriggerClientEvent('yaca:disconnect', playerId, callId)
    
    -- Method 4: Export-based (with pcall for safety)
    local success, hasExports = pcall(function()
        return exports['yaca-voice'] ~= nil
    end)
    
    if success and hasExports then
        -- Try phone-specific exports first
        local phoneExports = {
            'removePlayerFromPhoneCall',
            'RemovePlayerFromPhoneCall',
            'phoneRemovePlayer',
            'PhoneRemovePlayer'
        }
        
        for _, funcName in ipairs(phoneExports) do
            pcall(function()
                if exports['yaca-voice'][funcName] then
                    exports['yaca-voice'][funcName](callId, playerId)
                    print(string.format("[YACA Integration] Removed player using export '%s'", funcName))
                end
            end)
        end
        
        -- Try standard channel exports
        local channelExports = {
            'removePlayerFromChannel',
            'RemovePlayerFromChannel',
            'leaveChannel',
            'LeaveChannel'
        }
        
        for _, funcName in ipairs(channelExports) do
            pcall(function()
                if exports['yaca-voice'][funcName] then
                    exports['yaca-voice'][funcName](callId, playerId)
                    print(string.format("[YACA Integration] Removed player using export '%s'", funcName))
                end
            end)
        end
    end
    
    -- Clean up empty channels
    if activeChannels[callId] and #activeChannels[callId].players == 0 then
        YacaIntegration.destroyPhoneChannel(callId)
    end
end

-- Destroy a voice channel
function YacaIntegration.destroyPhoneChannel(callId)
    if not activeChannels[callId] then
        return
    end
    
    -- Remove from tracking
    activeChannels[callId] = nil
    
    -- Try different methods to destroy the channel
    TriggerEvent('yaca:destroyChannel', callId)
    TriggerEvent('yaca:deleteChannel', callId)
    TriggerEvent('yaca:phone:destroyChannel', callId)
    
    -- Export-based destruction
    local success, hasExports = pcall(function()
        return exports['yaca-voice'] ~= nil
    end)
    
    if success and hasExports then
        local destroyFunctions = {
            'destroyChannel',
            'DestroyChannel',
            'deleteChannel',
            'DeleteChannel',
            'endCall',
            'EndCall'
        }
        
        for _, funcName in ipairs(destroyFunctions) do
            pcall(function()
                if exports['yaca-voice'][funcName] then
                    exports['yaca-voice'][funcName](callId)
                    print(string.format("[YACA Integration] Destroyed channel %d using export '%s'", callId, funcName))
                end
            end)
        end
    end
    
    print(string.format("[YACA Integration] Phone channel %d destroyed", callId))
end

-- Initialize phone call (creates channel and adds both players)
function YacaIntegration.initializePhoneCall(callId, caller, receiver)
    print(string.format("[YACA Integration] Initializing phone call %d between %d and %d", callId, caller, receiver))
    
    -- Create the channel first
    YacaIntegration.createPhoneChannel(callId)
    
    -- Small delay to ensure channel is created
    Wait(100)
    
    -- Add both players to the call
    YacaIntegration.addPlayerToPhoneCall(callId, caller)
    YacaIntegration.addPlayerToPhoneCall(callId, receiver)
    
    -- Send initialization event
    TriggerEvent('yaca:phone:callInitialized', callId, caller, receiver)
    TriggerClientEvent('yaca:phone:callInitialized', caller, callId, receiver)
    TriggerClientEvent('yaca:phone:callInitialized', receiver, callId, caller)
end

-- Export all functions
exports('yacaCreatePhoneChannel', YacaIntegration.createPhoneChannel)
exports('yacaAddPlayerToPhoneCall', YacaIntegration.addPlayerToPhoneCall)
exports('yacaRemovePlayerFromPhoneCall', YacaIntegration.removePlayerFromPhoneCall)
exports('yacaDestroyPhoneChannel', YacaIntegration.destroyPhoneChannel)
exports('yacaInitializePhoneCall', YacaIntegration.initializePhoneCall)

-- Backwards compatibility exports (use the new functions)
exports('yacaAddPlayerToCall', YacaIntegration.addPlayerToPhoneCall)
exports('yacaRemovePlayerFromCall', YacaIntegration.removePlayerFromPhoneCall)
exports('yacaPhoneCallStarted', YacaIntegration.initializePhoneCall)

-- Clean up old channels periodically
CreateThread(function()
    while true do
        Wait(300000) -- Every 5 minutes
        local now = os.time()
        for callId, channel in pairs(activeChannels) do
            -- Remove channels older than 1 hour with no players
            if #channel.players == 0 and (now - channel.created) > 3600 then
                YacaIntegration.destroyPhoneChannel(callId)
            end
        end
    end
end)

print("[YACA Integration] Enhanced phone integration loaded with channel management")

return YacaIntegration