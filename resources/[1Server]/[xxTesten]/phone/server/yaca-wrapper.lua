-- YACA Voice Wrapper
-- This wrapper handles the integration with YACA Voice System
-- It provides a compatibility layer for the phone system

local YacaWrapper = {}

-- Function to add a player to a call
function YacaWrapper.addPlayerToCall(callId, playerId)
    print(string.format("[YACA Events] External add player %d to call %d", playerId, callId))
    
    -- First, try event-based communication (most common for YACA)
    TriggerEvent('yaca:external:addPlayerToCall', callId, playerId)
    TriggerClientEvent('yaca:external:addPlayerToCall', playerId, callId)
    
    -- Alternative event names that YACA might use
    TriggerEvent('yaca:joinCall', playerId, callId)
    TriggerClientEvent('yaca:joinCall', playerId, callId)
    
    -- Legacy support: Try exports if available (wrapped in pcall to prevent errors)
    local success, hasExports = pcall(function()
        return exports['yaca-voice'] ~= nil
    end)
    
    if success and hasExports then
        -- Try common variations
        local exportFunctions = {
            'addPlayerToCall',
            'AddPlayerToCall',
            'addToCall',
            'joinCall',
            'enterCall',
            'connectToCall'
        }
        
        for _, funcName in ipairs(exportFunctions) do
            local exportSuccess, exportExists = pcall(function()
                return exports['yaca-voice'][funcName] ~= nil
            end)
            
            if exportSuccess and exportExists then
                local callSuccess, result = pcall(function()
                    return exports['yaca-voice'][funcName](callId, playerId)
                end)
                if callSuccess then
                    print(string.format("[YACA Wrapper] Successfully called export '%s' for player %d in call %d", funcName, playerId, callId))
                    break
                end
            end
        end
    end
    
    -- Additional fallback: Try direct server events
    TriggerEvent('server:yaca:addPlayerToCall', playerId, callId)
end

-- Function to remove a player from a call
function YacaWrapper.removePlayerFromCall(callId, playerId)
    print(string.format("[YACA Events] External remove player %d from call %d", playerId, callId))
    
    -- First, try event-based communication (most common for YACA)
    TriggerEvent('yaca:external:removePlayerFromCall', callId, playerId)
    TriggerClientEvent('yaca:external:removePlayerFromCall', playerId, callId)
    
    -- Alternative event names that YACA might use
    TriggerEvent('yaca:leaveCall', playerId, callId)
    TriggerClientEvent('yaca:leaveCall', playerId, callId)
    
    -- Legacy support: Try exports if available (wrapped in pcall to prevent errors)
    local success, hasExports = pcall(function()
        return exports['yaca-voice'] ~= nil
    end)
    
    if success and hasExports then
        -- Try common variations
        local exportFunctions = {
            'removePlayerFromCall',
            'RemovePlayerFromCall',
            'removeFromCall',
            'leaveCall',
            'exitCall',
            'disconnectFromCall',
            'endCall'
        }
        
        for _, funcName in ipairs(exportFunctions) do
            local exportSuccess, exportExists = pcall(function()
                return exports['yaca-voice'][funcName] ~= nil
            end)
            
            if exportSuccess and exportExists then
                local callSuccess, result = pcall(function()
                    return exports['yaca-voice'][funcName](callId, playerId)
                end)
                if callSuccess then
                    print(string.format("[YACA Wrapper] Successfully called export '%s' for player %d in call %d", funcName, playerId, callId))
                    break
                end
            end
        end
    end
    
    -- Additional fallback: Try direct server events
    TriggerEvent('server:yaca:removePlayerFromCall', playerId, callId)
end

-- Function to start a phone call (triggers YACA event)
function YacaWrapper.phoneCallStarted(callId, source, target)
    print(string.format("[YACA Events] Phone call started - Call ID: %d, Source: %d, Target: %d", callId, source, target))
    
    -- Trigger multiple event variations that YACA might listen to
    TriggerEvent('yaca:external:phoneCallStarted', callId, source, target)
    TriggerEvent('yaca:phoneCallStarted', callId, source, target)
    TriggerEvent('server:yaca:phoneCallStarted', callId, source, target)
    
    -- Also trigger client events for both players
    TriggerClientEvent('yaca:phoneCallStarted', source, callId, target)
    TriggerClientEvent('yaca:phoneCallStarted', target, callId, source)
    
    -- Legacy support: Try exports if available (wrapped in pcall to prevent errors)
    local success, hasExports = pcall(function()
        return exports['yaca-voice'] ~= nil
    end)
    
    if success and hasExports then
        local exportFunctions = {
            'phoneCallStarted',
            'PhoneCallStarted',
            'startPhoneCall',
            'initiateCall'
        }
        
        for _, funcName in ipairs(exportFunctions) do
            local exportSuccess, exportExists = pcall(function()
                return exports['yaca-voice'][funcName] ~= nil
            end)
            
            if exportSuccess and exportExists then
                local callSuccess, result = pcall(function()
                    return exports['yaca-voice'][funcName](callId, source, target)
                end)
                if callSuccess then
                    print(string.format("[YACA Wrapper] Successfully called export '%s' for call %d", funcName, callId))
                    break
                end
            end
        end
    end
end

-- Export the wrapper functions
exports('yacaAddPlayerToCall', YacaWrapper.addPlayerToCall)
exports('yacaRemovePlayerFromCall', YacaWrapper.removePlayerFromCall)
exports('yacaPhoneCallStarted', YacaWrapper.phoneCallStarted)

return YacaWrapper