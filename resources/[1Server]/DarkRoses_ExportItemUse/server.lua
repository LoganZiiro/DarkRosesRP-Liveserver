-- server-side
RegisterServerEvent('msk_handcuffs:server:cuff')
AddEventHandler('msk_handcuffs:server:cuff', function(targetId)
    local source = source
    TriggerClientEvent('msk_handcuffs:cuff', source, nil, GetPlayerFromServerId(targetId))
end)

RegisterServerEvent('msk_handcuffs:server:hardcuff')
AddEventHandler('msk_handcuffs:server:hardcuff', function(targetId)
    local source = source
    TriggerClientEvent('msk_handcuffs:hardcuff', source, nil, GetPlayerFromServerId(targetId))
end)

RegisterServerEvent('msk_handcuffs:server:uncuff')
AddEventHandler('msk_handcuffs:server:uncuff', function(targetId)
    local source = source
    TriggerClientEvent('msk_handcuffs:uncuff', source, nil, GetPlayerFromServerId(targetId))
end)

RegisterServerEvent('msk_handcuffs:server:setAnkletracker')
AddEventHandler('msk_handcuffs:server:setAnkletracker', function(targetId)
    local source = source
    TriggerClientEvent('msk_handcuffs:setAnkletracker', source, GetPlayerFromServerId(targetId))
end)

RegisterServerEvent('msk_handcuffs:server:setHeadbag')
AddEventHandler('msk_handcuffs:server:setHeadbag', function(targetId)
    local source = source
    TriggerClientEvent('msk_handcuffs:setHeadbag', source, GetPlayerFromServerId(targetId))
end)

RegisterServerEvent('msk_handcuffs:server:setTape')
AddEventHandler('msk_handcuffs:server:setTape', function(targetId)
    local source = source
    TriggerClientEvent('msk_handcuffs:setTape', source, GetPlayerFromServerId(targetId))
end)

