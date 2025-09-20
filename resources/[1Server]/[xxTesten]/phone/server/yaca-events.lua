-- YACA Event-based Integration
-- This file provides event handlers for YACA Voice System integration
-- It listens for events from the phone system and forwards them to YACA

-- Handle adding player to call via events
RegisterServerEvent('phone:yaca:addPlayerToCall')
AddEventHandler('phone:yaca:addPlayerToCall', function(callId, playerId)
    -- Forward to various YACA event names
    TriggerEvent('yaca:addPlayerToCall', callId, playerId)
    TriggerEvent('yaca:joinCall', playerId, callId)
    TriggerEvent('yaca:connect', playerId, callId)
    
    -- Client events
    TriggerClientEvent('yaca:addPlayerToCall', playerId, callId)
    TriggerClientEvent('yaca:joinCall', playerId, callId)
    
    print(string.format("[YACA Events] Player %d added to call %d via events", playerId, callId))
end)

-- Handle removing player from call via events
RegisterServerEvent('phone:yaca:removePlayerFromCall')
AddEventHandler('phone:yaca:removePlayerFromCall', function(callId, playerId)
    -- Forward to various YACA event names
    TriggerEvent('yaca:removePlayerFromCall', callId, playerId)
    TriggerEvent('yaca:leaveCall', playerId, callId)
    TriggerEvent('yaca:disconnect', playerId, callId)
    
    -- Client events
    TriggerClientEvent('yaca:removePlayerFromCall', playerId, callId)
    TriggerClientEvent('yaca:leaveCall', playerId, callId)
    
    print(string.format("[YACA Events] Player %d removed from call %d via events", playerId, callId))
end)

-- Handle phone call started
RegisterServerEvent('phone:yaca:phoneCallStarted')
AddEventHandler('phone:yaca:phoneCallStarted', function(callId, source, target)
    -- Forward to YACA
    TriggerEvent('yaca:phoneCallStarted', callId, source, target)
    TriggerEvent('yaca:callStarted', callId, source, target)
    
    -- Client events for both players
    TriggerClientEvent('yaca:phoneCallStarted', source, callId, target)
    TriggerClientEvent('yaca:phoneCallStarted', target, callId, source)
    
    print(string.format("[YACA Events] Phone call %d started between %d and %d", callId, source, target))
end)

-- Alternative event names that YACA might use
RegisterServerEvent('yaca:external:addPlayerToCall')
AddEventHandler('yaca:external:addPlayerToCall', function(callId, playerId)
    -- This might be triggered by YACA itself, log it
    print(string.format("[YACA Events] External add player %d to call %d", playerId, callId))
end)

RegisterServerEvent('yaca:external:removePlayerFromCall')
AddEventHandler('yaca:external:removePlayerFromCall', function(callId, playerId)
    -- This might be triggered by YACA itself, log it
    print(string.format("[YACA Events] External remove player %d from call %d", playerId, callId))
end)

-- Mute handling
RegisterServerEvent('phone:yaca:mutePlayer')
AddEventHandler('phone:yaca:mutePlayer', function(muted)
    local source = source
    TriggerEvent('yaca:mutePlayer', source, muted)
    TriggerEvent('yaca:setMuted', source, muted)
    TriggerClientEvent('yaca:setMuted', source, muted)
end)

-- Speaker handling
RegisterServerEvent('phone:yaca:setSpeaker')
AddEventHandler('phone:yaca:setSpeaker', function(speaker)
    local source = source
    TriggerEvent('yaca:setSpeaker', source, speaker)
    TriggerEvent('yaca:enableSpeaker', source, speaker)
    TriggerClientEvent('yaca:setSpeaker', source, speaker)
end)

print("[YACA Events] Event-based integration loaded")