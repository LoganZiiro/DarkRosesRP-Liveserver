-- YACA Voice Adapter Example
-- This is an example adapter script that can be used if your YACA installation uses different event names
-- Place this in a separate resource and ensure it starts after both 'yaca-voice' and 'phone'

-- Server-side adapter example
if IsDuplicityVersion() then
    -- Map phone system events to your YACA events
    RegisterNetEvent('yaca:external:addPlayerToCall')
    AddEventHandler('yaca:external:addPlayerToCall', function(callId, playerId)
        -- Replace 'YourYacaEvent:AddToCall' with the actual event your YACA uses
        TriggerEvent('YourYacaEvent:AddToCall', playerId, callId)
        -- Or if YACA uses exports:
        -- exports['yaca-voice']:YourAddFunction(playerId, callId)
    end)
    
    RegisterNetEvent('yaca:joinCall')
    AddEventHandler('yaca:joinCall', function(playerId, callId)
        -- Replace with your YACA event
        TriggerEvent('YourYacaEvent:JoinChannel', playerId, callId)
    end)
    
    RegisterNetEvent('yaca:external:removePlayerFromCall')
    AddEventHandler('yaca:external:removePlayerFromCall', function(callId, playerId)
        -- Replace with your YACA event
        TriggerEvent('YourYacaEvent:RemoveFromCall', playerId, callId)
    end)
    
    RegisterNetEvent('yaca:leaveCall')
    AddEventHandler('yaca:leaveCall', function(playerId, callId)
        -- Replace with your YACA event
        TriggerEvent('YourYacaEvent:LeaveChannel', playerId, callId)
    end)
    
    RegisterNetEvent('yaca:external:phoneCallStarted')
    AddEventHandler('yaca:external:phoneCallStarted', function(callId, source, target)
        -- Handle phone call initialization if needed
        -- Some YACA versions might need channel creation first
        -- TriggerEvent('YourYacaEvent:CreateChannel', callId)
    end)
end

-- Client-side adapter example
if not IsDuplicityVersion() then
    RegisterNetEvent('yaca:external:addPlayerToCall')
    AddEventHandler('yaca:external:addPlayerToCall', function(callId)
        -- Replace with your YACA client event
        TriggerEvent('YourYacaClient:JoinCall', callId)
    end)
    
    RegisterNetEvent('yaca:external:removePlayerFromCall')
    AddEventHandler('yaca:external:removePlayerFromCall', function(callId)
        -- Replace with your YACA client event
        TriggerEvent('YourYacaClient:LeaveCall', callId)
    end)
    
    RegisterNetEvent('yaca:phoneCallStarted')
    AddEventHandler('yaca:phoneCallStarted', function(callId, otherPlayer)
        -- Handle client-side call setup if needed
        -- TriggerEvent('YourYacaClient:SetupCall', callId, otherPlayer)
    end)
end

-- Example for saltychat-like YACA implementations
-- Uncomment and modify if your YACA uses saltychat-compatible events
--[[
if IsDuplicityVersion() then
    RegisterNetEvent('yaca:external:addPlayerToCall')
    AddEventHandler('yaca:external:addPlayerToCall', function(callId, playerId)
        exports['yaca-voice']:AddPlayerToCall(tostring(callId), playerId)
    end)
    
    RegisterNetEvent('yaca:external:removePlayerFromCall')
    AddEventHandler('yaca:external:removePlayerFromCall', function(callId, playerId)
        exports['yaca-voice']:RemovePlayerFromCall(tostring(callId), playerId)
    end)
end
]]