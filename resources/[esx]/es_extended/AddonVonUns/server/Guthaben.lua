-- Command zum Aufladen des Telefons
RegisterCommand("aufladentelefon", function(source, args)
    local amount = tonumber(args[1])
    
    if not amount or amount <= 0 then
        TriggerClientEvent('esx:showNotification', source, "Ungültiger Betrag!")
        return
    end
    
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        return -- Spieler nicht gefunden
    end
    
    if xPlayer.getMoney() < amount then
        TriggerClientEvent('esx:showNotification', source, "Du hast nicht genug Bargeld dabei!")
        return
    end
    
    xPlayer.removeMoney(amount)
    exports['Homelands_Phone']:addPhoneBalance(source, amount)
    TriggerClientEvent('esx:showNotification', source, "Du hast dein Telefon mit " .. amount .. "$ aufgeladen!")
end, false)

-- Optional: Event-basierte Alternative zum Command
RegisterServerEvent('telefon:aufladen')
AddEventHandler('telefon:aufladen', function(amount)
    local source = source
    local amount = tonumber(amount)
    
    if not amount or amount <= 0 then
        TriggerClientEvent('esx:showNotification', source, "Ungültiger Betrag!")
        return
    end
    
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        return
    end
    
    if xPlayer.getMoney() < amount then
        TriggerClientEvent('esx:showNotification', source, "Du hast nicht genug Bargeld dabei!")
        return
    end
    
    xPlayer.removeMoney(amount)
    exports['Homelands_Phone']:addPhoneBalance(source, amount)
    TriggerClientEvent('esx:showNotification', source, "Du hast dein Telefon mit " .. amount .. "$ aufgeladen!")
end)