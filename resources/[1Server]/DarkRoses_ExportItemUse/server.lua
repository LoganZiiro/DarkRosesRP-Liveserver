-- server-side
RegisterServerEvent('msk_handcuffs:server:cuff')
AddEventHandler('msk_handcuffs:server:cuff', function(targetId)
    local source = source
    -- Die Server-ID wird an den Client übergeben, der Client konvertiert sie dann mit GetPlayerFromServerId
    TriggerClientEvent('msk_handcuffs:cuff', source, nil, targetId)
end)

RegisterServerEvent('msk_handcuffs:server:hardcuff')
AddEventHandler('msk_handcuffs:server:hardcuff', function(targetId)
    local source = source
    -- Die Server-ID wird an den Client übergeben, der Client konvertiert sie dann mit GetPlayerFromServerId
    TriggerClientEvent('msk_handcuffs:hardcuff', source, nil, targetId)
end)

RegisterServerEvent('msk_handcuffs:server:uncuff')
AddEventHandler('msk_handcuffs:server:uncuff', function(targetId)
    local source = source
    -- Die Server-ID wird an den Client übergeben, der Client konvertiert sie dann mit GetPlayerFromServerId
    TriggerClientEvent('msk_handcuffs:uncuff', source, nil, targetId)
end)

RegisterServerEvent('msk_handcuffs:server:setAnkletracker')
AddEventHandler('msk_handcuffs:server:setAnkletracker', function(targetId)
    local source = source
    -- Die Server-ID wird an den Client übergeben, der Client konvertiert sie dann mit GetPlayerFromServerId
    TriggerClientEvent('msk_handcuffs:setAnkletracker', source, targetId)
end)

RegisterServerEvent('msk_handcuffs:server:setHeadbag')
AddEventHandler('msk_handcuffs:server:setHeadbag', function(targetId)
    local source = source
    -- Die Server-ID wird an den Client übergeben, der Client konvertiert sie dann mit GetPlayerFromServerId
    TriggerClientEvent('msk_handcuffs:setHeadbag', source, targetId)
end)

RegisterServerEvent('msk_handcuffs:server:setTape')
AddEventHandler('msk_handcuffs:server:setTape', function(targetId)
    local source = source
    -- Die Server-ID wird an den Client übergeben, der Client konvertiert sie dann mit GetPlayerFromServerId
    TriggerClientEvent('msk_handcuffs:setTape', source, targetId)
end)

RegisterServerEvent('msk_handcuffs:server:ankleTrackerPlayer')
AddEventHandler('msk_handcuffs:server:ankleTrackerPlayer', function(targetId)
    local source = source
    -- Export auf dem Client des Quellspielers aufrufen
    TriggerClientEvent('msk_handcuffs:client:ankleTrackerPlayer', source, targetId)
end)

RegisterServerEvent('msk_handcuffs:server:headbagPlayer')
AddEventHandler('msk_handcuffs:server:headbagPlayer', function(targetId)
    local source = source
    -- Export auf dem Client des Quellspielers aufrufen
    TriggerClientEvent('msk_handcuffs:client:headbagPlayer', source, targetId)
end)

RegisterServerEvent('msk_handcuffs:server:tapePlayer')
AddEventHandler('msk_handcuffs:server:tapePlayer', function(targetId)
    local source = source
    -- Export auf dem Client des Quellspielers aufrufen
    TriggerClientEvent('msk_handcuffs:client:tapePlayer', source, targetId)
end)

