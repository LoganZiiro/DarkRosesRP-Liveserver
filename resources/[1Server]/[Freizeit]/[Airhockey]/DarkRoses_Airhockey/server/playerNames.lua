local ESX = exports["es_extended"]:getSharedObject()

RegisterNetEvent('airhockey:requestPlayerName')
AddEventHandler('airhockey:requestPlayerName', function(targetPlayerId)
    local source = source
    local targetPlayer = ESX.GetPlayerFromId(targetPlayerId)
    
    if targetPlayer then
        local firstName = targetPlayer.get('firstName') or 'Unbekannt'
        local lastName = targetPlayer.get('lastName') or ''
        
        -- Sende den Namen zurück an den anfragenden Client
        TriggerClientEvent('airhockey:receivePlayerName', source, targetPlayerId, firstName, lastName)
        
        -- Optional: Sende auch an andere Clients in der Nähe
        -- TriggerClientEvent('airhockey:receivePlayerName', -1, targetPlayerId, firstName, lastName)
    else
        -- Fallback wenn ESX-Daten nicht verfügbar sind
        local playerName = GetPlayerName(targetPlayerId) or 'Unbekannt'
        TriggerClientEvent('airhockey:receivePlayerName', source, targetPlayerId, playerName, '')
    end
end)