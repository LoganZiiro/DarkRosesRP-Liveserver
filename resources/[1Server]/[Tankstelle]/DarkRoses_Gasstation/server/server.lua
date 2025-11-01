ESX = exports['es_extended']:getSharedObject()

-- Callback um zu prüfen ob Spieler genug Geld hat
ESX.RegisterServerCallback('darkroses_gasstation:checkPayment', function(source, cb, paymentMethod, price)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        cb(false)
        return
    end
    
    if paymentMethod == 'cash' then
        local money = xPlayer.getMoney()
        cb(money >= price)
    elseif paymentMethod == 'bank' then
        local bank = xPlayer.getAccount('bank').money
        cb(bank >= price)
    else
        cb(false)
    end
end)

-- Event um die Zahlung durchzuführen
RegisterNetEvent('darkroses_gasstation:payFuel', function(paymentMethod, price)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then return end
    
    if paymentMethod == 'cash' then
        local money = xPlayer.getMoney()
        if money >= price then
            xPlayer.removeMoney(price)
            TriggerClientEvent('ox_lib:notify', source, {
                title = 'Tankstelle',
                description = string.format('Du hast $%d in bar bezahlt', price),
                type = 'success'
            })
            
            -- Log für Administratoren (optional)
            print(string.format('[GASSTATION] %s (%s) hat $%d bar für Benzin bezahlt', 
                xPlayer.getName(), xPlayer.identifier, price))
        else
            TriggerClientEvent('ox_lib:notify', source, {
                title = 'Tankstelle',
                description = 'Du hast nicht genug Bargeld!',
                type = 'error'
            })
        end
    elseif paymentMethod == 'bank' then
        local bank = xPlayer.getAccount('bank').money
        if bank >= price then
            xPlayer.removeAccountMoney('bank', price)
            TriggerClientEvent('ox_lib:notify', source, {
                title = 'Tankstelle',
                description = string.format('Du hast $%d mit Karte bezahlt', price),
                type = 'success'
            })
            
            -- Log für Administratoren (optional)
            print(string.format('[GASSTATION] %s (%s) hat $%d per Karte für Benzin bezahlt', 
                xPlayer.getName(), xPlayer.identifier, price))
        else
            TriggerClientEvent('ox_lib:notify', source, {
                title = 'Tankstelle',
                description = 'Dein Bankkonto hat nicht genug Guthaben!',
                type = 'error'
            })
        end
    end
end)

