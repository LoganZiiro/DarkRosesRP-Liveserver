--------------------------------------------------------
-- Server-Events für ESX Namen
--------------------------------------------------------

-- Einzelnen ESX-Namen anfordern
RegisterNetEvent(TriggerName("RequestESXName"))
AddEventHandler(TriggerName("RequestESXName"), function(targetSource)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(targetSource)
    
    if xPlayer then
        local esxName = xPlayer.get('firstName') .. " " .. xPlayer.get('lastName')
        TriggerClientEvent(TriggerName("ReceiveESXName"), source, targetSource, esxName)
    else
        -- Fallback: Verwende CFX-Namen
        local playerName = GetPlayerName(targetSource)
        TriggerClientEvent(TriggerName("ReceiveESXName"), source, targetSource, playerName)
    end
end)

-- Mehrere ESX-Namen auf einmal anfordern (effizienter)
RegisterNetEvent(TriggerName("RequestMultipleESXNames"))
AddEventHandler(TriggerName("RequestMultipleESXNames"), function(sourceList)
    local source = source
    local nameData = {}
    
    for _, targetSource in pairs(sourceList) do
        local xPlayer = ESX.GetPlayerFromId(targetSource)
        
        if xPlayer then
            nameData[targetSource] = xPlayer.get('firstName') .. " " .. xPlayer.get('lastName')
        else
            -- Fallback: Verwende CFX-Namen
            nameData[targetSource] = GetPlayerName(targetSource)
        end
    end
    
    TriggerClientEvent(TriggerName("ReceiveMultipleESXNames"), source, nameData)
end)