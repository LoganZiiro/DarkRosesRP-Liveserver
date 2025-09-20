-- Enhanced YACA Client Integration
-- This file provides improved client-side YACA Voice System integration

local YacaClient = {}
local currentCall = nil

-- Join a phone call channel
function YacaClient.joinPhoneCall(callId)
    currentCall = callId
    print(string.format("[YACA Client] Joining phone call %d", callId))
    
    -- Method 1: Phone-specific events
    TriggerEvent('yaca:phone:joinCall', callId)
    TriggerEvent('yaca:phone:connect', callId)
    
    -- Method 2: Standard channel events
    TriggerEvent('yaca:joinChannel', callId)
    TriggerEvent('yaca:connectToChannel', callId)
    
    -- Method 3: Generic events
    TriggerEvent('yaca:join', callId)
    TriggerEvent('yaca:connect', callId)
    
    -- Method 4: Export-based (with pcall for safety)
    local success, hasExports = pcall(function()
        return exports['yaca-voice'] ~= nil
    end)
    
    if success and hasExports then
        -- Try phone-specific exports
        local phoneExports = {
            'joinPhoneCall',
            'JoinPhoneCall',
            'phoneConnect',
            'PhoneConnect'
        }
        
        for _, funcName in ipairs(phoneExports) do
            pcall(function()
                if exports['yaca-voice'][funcName] then
                    exports['yaca-voice'][funcName](callId)
                    print(string.format("[YACA Client] Joined call using export '%s'", funcName))
                end
            end)
        end
        
        -- Try standard channel exports
        local channelExports = {
            'joinChannel',
            'JoinChannel',
            'connectToChannel',
            'ConnectToChannel'
        }
        
        for _, funcName in ipairs(channelExports) do
            pcall(function()
                if exports['yaca-voice'][funcName] then
                    exports['yaca-voice'][funcName](callId)
                    print(string.format("[YACA Client] Joined call using export '%s'", funcName))
                end
            end)
        end
    end
    
    -- Notify server that we joined
    TriggerServerEvent('yaca:client:joinedCall', callId)
end

-- Leave a phone call channel
function YacaClient.leavePhoneCall(callId)
    if not callId then
        callId = currentCall
    end
    
    if not callId then
        print("[YACA Client] No call to leave")
        return
    end
    
    currentCall = nil
    print(string.format("[YACA Client] Leaving phone call %d", callId))
    
    -- Method 1: Phone-specific events
    TriggerEvent('yaca:phone:leaveCall', callId)
    TriggerEvent('yaca:phone:disconnect', callId)
    
    -- Method 2: Standard channel events
    TriggerEvent('yaca:leaveChannel', callId)
    TriggerEvent('yaca:disconnectFromChannel', callId)
    
    -- Method 3: Generic events
    TriggerEvent('yaca:leave', callId)
    TriggerEvent('yaca:disconnect', callId)
    
    -- Method 4: Export-based (with pcall for safety)
    local success, hasExports = pcall(function()
        return exports['yaca-voice'] ~= nil
    end)
    
    if success and hasExports then
        -- Try phone-specific exports
        local phoneExports = {
            'leavePhoneCall',
            'LeavePhoneCall',
            'phoneDisconnect',
            'PhoneDisconnect'
        }
        
        for _, funcName in ipairs(phoneExports) do
            pcall(function()
                if exports['yaca-voice'][funcName] then
                    exports['yaca-voice'][funcName](callId)
                    print(string.format("[YACA Client] Left call using export '%s'", funcName))
                end
            end)
        end
        
        -- Try standard channel exports
        local channelExports = {
            'leaveChannel',
            'LeaveChannel',
            'disconnectFromChannel',
            'DisconnectFromChannel'
        }
        
        for _, funcName in ipairs(channelExports) do
            pcall(function()
                if exports['yaca-voice'][funcName] then
                    exports['yaca-voice'][funcName](callId)
                    print(string.format("[YACA Client] Left call using export '%s'", funcName))
                end
            end)
        end
    end
    
    -- Notify server that we left
    TriggerServerEvent('yaca:client:leftCall', callId)
end

-- Event handlers for server commands
RegisterNetEvent('yaca:phone:joinCall')
AddEventHandler('yaca:phone:joinCall', function(callId)
    YacaClient.joinPhoneCall(callId)
end)

RegisterNetEvent('yaca:phone:leaveCall')
AddEventHandler('yaca:phone:leaveCall', function(callId)
    YacaClient.leavePhoneCall(callId)
end)

-- Event handler for call initialization
RegisterNetEvent('yaca:phone:callInitialized')
AddEventHandler('yaca:phone:callInitialized', function(callId, otherPlayer)
    print(string.format("[YACA Client] Phone call %d initialized with player %d", callId, otherPlayer))
    -- Additional setup if needed
end)

-- Export the functions
exports('yacaJoinPhoneCall', YacaClient.joinPhoneCall)
exports('yacaLeavePhoneCall', YacaClient.leavePhoneCall)

-- Backwards compatibility
exports('yacaAddPlayerToCall', YacaClient.joinPhoneCall)
exports('yacaRemovePlayerFromCall', YacaClient.leavePhoneCall)

-- Clean up on resource stop
AddEventHandler('onResourceStop', function(resourceName)
    if resourceName == GetCurrentResourceName() and currentCall then
        YacaClient.leavePhoneCall(currentCall)
    end
end)

print("[YACA Client] Enhanced phone integration loaded")