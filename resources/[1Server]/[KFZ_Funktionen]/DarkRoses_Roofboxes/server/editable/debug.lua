
RegisterCommand(GetCurrentResourceName() .. '_restart', function(source)
    local _source = source
    
    TriggerClientEvent(GetCurrentResourceName() .. ':client:safeRestart', -1, _source)
end, true)

RegisterCommand(GetCurrentResourceName() .. '_debug', function(source, args)
    local player = args[1] or source
    
    print('Debug mode enabled for player: ' .. source)
    TriggerClientEvent(GetCurrentResourceName() .. ':client:toggleDebug', tonumber(player), true)
    Config.debug = true
end, true)

RegisterCommand(GetCurrentResourceName() .. '_debugoff', function(source, args)
    local player = args[1] or source
    
    Config.debug = false
    
    print('Debug mode disabled for player: ' .. source)
    TriggerClientEvent(GetCurrentResourceName() .. ':client:toggleDebug', tonumber(player), false)
end, true)
