-- YACA Client Event-based Integration
-- This file provides client-side event handlers for YACA Voice System integration

-- Listen for add to call events
RegisterNetEvent('yaca:external:addPlayerToCall')
AddEventHandler('yaca:external:addPlayerToCall', function(callId)
    print(string.format("[YACA Client Events] Received add to call %d", callId))
    -- Forward to local YACA events
    TriggerEvent('yaca:joinCall', callId)
    TriggerEvent('yaca:connectToCall', callId)
end)

-- Listen for remove from call events
RegisterNetEvent('yaca:external:removePlayerFromCall')
AddEventHandler('yaca:external:removePlayerFromCall', function(callId)
    print(string.format("[YACA Client Events] Received remove from call %d", callId))
    -- Forward to local YACA events
    TriggerEvent('yaca:leaveCall', callId)
    TriggerEvent('yaca:disconnectFromCall', callId)
end)

-- Listen for phone call started
RegisterNetEvent('yaca:phoneCallStarted')
AddEventHandler('yaca:phoneCallStarted', function(callId, otherPlayer)
    print(string.format("[YACA Client Events] Phone call %d started with player %d", callId, otherPlayer))
    -- Forward to local YACA events
    TriggerEvent('yaca:startCall', callId, otherPlayer)
end)

-- Alternative event handlers
RegisterNetEvent('phone:yaca:joinCall')
AddEventHandler('phone:yaca:joinCall', function(callId)
    TriggerEvent('yaca:joinCall', callId)
end)

RegisterNetEvent('phone:yaca:leaveCall')
AddEventHandler('phone:yaca:leaveCall', function(callId)
    TriggerEvent('yaca:leaveCall', callId)
end)

-- Mute handling
RegisterNetEvent('yaca:setMuted')
AddEventHandler('yaca:setMuted', function(muted)
    print(string.format("[YACA Client Events] Set muted: %s", tostring(muted)))
    -- Try to trigger local YACA mute events
    TriggerEvent('yaca:mute', muted)
    TriggerEvent('yaca:setMute', muted)
end)

-- Speaker handling
RegisterNetEvent('yaca:setSpeaker')
AddEventHandler('yaca:setSpeaker', function(speaker)
    print(string.format("[YACA Client Events] Set speaker: %s", tostring(speaker)))
    -- Try to trigger local YACA speaker events
    TriggerEvent('yaca:speaker', speaker)
    TriggerEvent('yaca:enableSpeaker', speaker)
end)

print("[YACA Client Events] Event-based integration loaded")