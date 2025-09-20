-- YACA Voice Wrapper
-- This wrapper handles the integration with YACA Voice System
-- It provides a compatibility layer for the phone system

local YacaWrapper = {}

-- Function to add a player to a call
function YacaWrapper.addPlayerToCall(callId, playerId)
    -- Try different possible export names that YACA might use
    if exports['yaca-voice'] then
        -- Try common variations
        if exports['yaca-voice']['addPlayerToCall'] then
            exports['yaca-voice']:addPlayerToCall(callId, playerId)
        elseif exports['yaca-voice']['AddPlayerToCall'] then
            exports['yaca-voice']:AddPlayerToCall(callId, playerId)
        elseif exports['yaca-voice']['addToCall'] then
            exports['yaca-voice']:addToCall(callId, playerId)
        elseif exports['yaca-voice']['joinCall'] then
            exports['yaca-voice']:joinCall(callId, playerId)
        else
            -- If no matching export found, trigger an event instead
            TriggerEvent('yaca:external:addPlayerToCall', callId, playerId)
            TriggerClientEvent('yaca:external:addPlayerToCall', playerId, callId)
        end
    end
end

-- Function to remove a player from a call
function YacaWrapper.removePlayerFromCall(callId, playerId)
    -- Try different possible export names that YACA might use
    if exports['yaca-voice'] then
        -- Try common variations
        if exports['yaca-voice']['removePlayerFromCall'] then
            exports['yaca-voice']:removePlayerFromCall(callId, playerId)
        elseif exports['yaca-voice']['RemovePlayerFromCall'] then
            exports['yaca-voice']:RemovePlayerFromCall(callId, playerId)
        elseif exports['yaca-voice']['removeFromCall'] then
            exports['yaca-voice']:removeFromCall(callId, playerId)
        elseif exports['yaca-voice']['leaveCall'] then
            exports['yaca-voice']:leaveCall(callId, playerId)
        elseif exports['yaca-voice']['endCall'] then
            exports['yaca-voice']:endCall(callId, playerId)
        else
            -- If no matching export found, trigger an event instead
            TriggerEvent('yaca:external:removePlayerFromCall', callId, playerId)
            TriggerClientEvent('yaca:external:removePlayerFromCall', playerId, callId)
        end
    end
end

-- Function to start a phone call (triggers YACA event)
function YacaWrapper.phoneCallStarted(callId, source, target)
    if exports['yaca-voice'] then
        -- Try to trigger the phone call started event
        TriggerEvent('yaca:external:phoneCallStarted', callId, source, target)
    end
end

-- Export the wrapper functions
exports('yacaAddPlayerToCall', YacaWrapper.addPlayerToCall)
exports('yacaRemovePlayerFromCall', YacaWrapper.removePlayerFromCall)
exports('yacaPhoneCallStarted', YacaWrapper.phoneCallStarted)

return YacaWrapper