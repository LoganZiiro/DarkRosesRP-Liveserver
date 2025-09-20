-- Simplified YACA-Voice Integration
-- This single file replaces all the separate yaca-* files with a clean, direct approach
-- Uses YACA-Voice exports directly instead of multiple fallback methods

local YacaIntegration = {}

-- Check if YACA-Voice is available
local function hasYacaVoice()
    return GetResourceState('yaca-voice') == 'started' and exports['yaca-voice'] ~= nil
end

-- Server-side functions
if IsDuplicityVersion() then
    
    -- Add player to phone call using YACA direct exports
    function YacaIntegration.addPlayerToCall(callId, playerId)
        if not hasYacaVoice() then
            print("[YACA Integration] YACA-Voice resource not available")
            return false
        end
        
        local success = pcall(function()
            exports['yaca-voice']:AddPlayerToCall(tostring(callId), playerId)
        end)
        
        if success then
            print(string.format("[YACA Integration] Added player %d to call %d", playerId, callId))
            return true
        else
            print(string.format("[YACA Integration] Failed to add player %d to call %d", playerId, callId))
            return false
        end
    end
    
    -- Remove player from phone call using YACA direct exports
    function YacaIntegration.removePlayerFromCall(callId, playerId)
        if not hasYacaVoice() then
            return false
        end
        
        local success = pcall(function()
            exports['yaca-voice']:RemovePlayerFromCall(tostring(callId), playerId)
        end)
        
        if success then
            print(string.format("[YACA Integration] Removed player %d from call %d", playerId, callId))
            return true
        else
            print(string.format("[YACA Integration] Failed to remove player %d from call %d", playerId, callId))
            return false
        end
    end
    
    -- Initialize a phone call between two players
    function YacaIntegration.initializePhoneCall(callId, caller, receiver)
        print(string.format("[YACA Integration] Initializing phone call %d between %d and %d", callId, caller, receiver))
        
        -- Add both players to the call
        local callerAdded = YacaIntegration.addPlayerToCall(callId, caller)
        local receiverAdded = YacaIntegration.addPlayerToCall(callId, receiver)
        
        if callerAdded and receiverAdded then
            -- Notify clients that the call is initialized
            TriggerClientEvent('yaca:phone:callInitialized', caller, callId, receiver)
            TriggerClientEvent('yaca:phone:callInitialized', receiver, callId, caller)
            return true
        else
            print(string.format("[YACA Integration] Failed to initialize call %d", callId))
            return false
        end
    end
    
    -- End a phone call
    function YacaIntegration.endPhoneCall(callId, caller, receiver)
        print(string.format("[YACA Integration] Ending phone call %d", callId))
        
        YacaIntegration.removePlayerFromCall(callId, caller)
        YacaIntegration.removePlayerFromCall(callId, receiver)
        
        -- Notify clients that the call ended
        TriggerClientEvent('yaca:phone:callEnded', caller, callId)
        TriggerClientEvent('yaca:phone:callEnded', receiver, callId)
    end
    
    -- Mute/unmute player on phone
    function YacaIntegration.muteOnPhone(playerId, state)
        if not hasYacaVoice() then
            print("[YACA Integration] YACA-Voice resource not available for mute")
            return false
        end
        
        local success = pcall(function()
            -- Use the official YACA-Voice muteOnPhone export as documented
            exports['yaca-voice']:muteOnPhone(playerId, state)
        end)
        
        if success then
            print(string.format("[YACA Integration] Set phone mute state for player %d to %s", playerId, tostring(state)))
            return true
        else
            print(string.format("[YACA Integration] Failed to set phone mute state for player %d", playerId))
            return false
        end
    end
    
    -- Server event handler for client mute requests
    RegisterNetEvent('yaca:muteOnPhone')
    AddEventHandler('yaca:muteOnPhone', function(playerId, state)
        YacaIntegration.muteOnPhone(playerId, state)
    end)
    
    -- Export server functions
    exports('yacaInitializePhoneCall', YacaIntegration.initializePhoneCall)
    exports('yacaEndPhoneCall', YacaIntegration.endPhoneCall)
    exports('yacaAddPlayerToCall', YacaIntegration.addPlayerToCall)
    exports('yacaRemovePlayerFromCall', YacaIntegration.removePlayerFromCall)
    exports('muteOnPhone', YacaIntegration.muteOnPhone)
    
    -- Backwards compatibility
    exports('yacaAddPlayerToPhoneCall', YacaIntegration.addPlayerToCall)
    exports('yacaRemovePlayerFromPhoneCall', YacaIntegration.removePlayerFromCall)
    exports('yacaPhoneCallStarted', YacaIntegration.initializePhoneCall)

else
    -- Client-side functions
    
    local currentCall = nil
    local isPhoneMuted = false
    
    -- Join a phone call
    function YacaIntegration.joinPhoneCall(callId)
        currentCall = callId
        isPhoneMuted = false -- Reset mute state when joining a new call
        print(string.format("[YACA Client] Joining phone call %d", callId))
        
        if not hasYacaVoice() then
            print("[YACA Client] YACA-Voice resource not available")
            return false
        end
        
        -- Try to use YACA client exports if available
        local success = pcall(function()
            if exports['yaca-voice'].JoinCall then
                exports['yaca-voice']:JoinCall(tostring(callId))
            elseif exports['yaca-voice'].JoinChannel then
                exports['yaca-voice']:JoinChannel(tostring(callId))
            else
                -- Fallback to events
                TriggerEvent('yaca:joinCall', callId)
            end
        end)
        
        if success then
            print(string.format("[YACA Client] Successfully joined call %d", callId))
            return true
        else
            print(string.format("[YACA Client] Failed to join call %d", callId))
            return false
        end
    end
    
    -- Leave a phone call
    function YacaIntegration.leavePhoneCall(callId)
        if not callId then
            callId = currentCall
        end
        
        if not callId then
            print("[YACA Client] No call to leave")
            return false
        end
        
        currentCall = nil
        print(string.format("[YACA Client] Leaving phone call %d", callId))
        
        if not hasYacaVoice() then
            return false
        end
        
        local success = pcall(function()
            if exports['yaca-voice'].LeaveCall then
                exports['yaca-voice']:LeaveCall(tostring(callId))
            elseif exports['yaca-voice'].LeaveChannel then
                exports['yaca-voice']:LeaveChannel(tostring(callId))
            else
                -- Fallback to events
                TriggerEvent('yaca:leaveCall', callId)
            end
        end)
        
        if success then
            print(string.format("[YACA Client] Successfully left call %d", callId))
            return true
        else
            print(string.format("[YACA Client] Failed to leave call %d", callId))
            return false
        end
    end
    
    -- Client-side mute toggle function
    function YacaIntegration.togglePhoneMute()
        if not currentCall then
            print("[YACA Client] No active call to mute/unmute")
            return false
        end
        
        isPhoneMuted = not isPhoneMuted
        local playerId = GetPlayerServerId(PlayerId())
        
        -- Trigger server-side mute
        TriggerServerEvent('yaca:muteOnPhone', playerId, isPhoneMuted)
        
        print(string.format("[YACA Client] Phone mute toggled to %s", tostring(isPhoneMuted)))
        return isPhoneMuted
    end
    
    -- Get current mute state
    function YacaIntegration.getPhoneMuteState()
        return isPhoneMuted
    end
    
    -- Event handlers for server commands
    RegisterNetEvent('yaca:phone:joinCall')
    AddEventHandler('yaca:phone:joinCall', function(callId)
        YacaIntegration.joinPhoneCall(callId)
    end)
    
    RegisterNetEvent('yaca:phone:leaveCall')
    AddEventHandler('yaca:phone:leaveCall', function(callId)
        YacaIntegration.leavePhoneCall(callId)
    end)
    
    RegisterNetEvent('yaca:phone:callInitialized')
    AddEventHandler('yaca:phone:callInitialized', function(callId, otherPlayer)
        print(string.format("[YACA Client] Phone call %d initialized with player %d", callId, otherPlayer))
    end)
    
    RegisterNetEvent('yaca:phone:callEnded')
    AddEventHandler('yaca:phone:callEnded', function(callId)
        print(string.format("[YACA Client] Phone call %d ended", callId))
        if currentCall == callId then
            currentCall = nil
            isPhoneMuted = false -- Reset mute state when call ends
        end
    end)
    
    -- Export client functions
    exports('yacaJoinPhoneCall', YacaIntegration.joinPhoneCall)
    exports('yacaLeavePhoneCall', YacaIntegration.leavePhoneCall)
    exports('yacaTogglePhoneMute', YacaIntegration.togglePhoneMute)
    exports('yacaGetPhoneMuteState', YacaIntegration.getPhoneMuteState)
    
    -- Backwards compatibility
    exports('yacaAddPlayerToCall', YacaIntegration.joinPhoneCall)
    exports('yacaRemovePlayerFromCall', YacaIntegration.leavePhoneCall)
    
    -- Clean up on resource stop
    AddEventHandler('onResourceStop', function(resourceName)
        if resourceName == GetCurrentResourceName() and currentCall then
            YacaIntegration.leavePhoneCall(currentCall)
        end
    end)
    
end

print("[YACA Integration] Simplified YACA-Voice integration loaded")

return YacaIntegration