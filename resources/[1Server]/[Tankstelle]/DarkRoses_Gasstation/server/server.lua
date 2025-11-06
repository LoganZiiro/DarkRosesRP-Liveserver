ESX = exports['es_extended']:getSharedObject()

-- Event um Tankstand für alle Spieler im Fahrzeug zu synchronisieren
RegisterNetEvent('darkroses_gasstation:syncFuel', function(vehicleNetId, fuelAmount)
    -- Setze Entity State (wird automatisch an alle Clients synchronisiert)
    -- Entity State wird über das Fahrzeug-Network-ID gesetzt
    local vehicle = NetworkGetEntityFromNetworkId(vehicleNetId)
    
    if vehicle and vehicle ~= 0 then
        Entity(vehicle).state:set('fuel', fuelAmount, true)
    end
    
    -- Sende explizit an alle Clients (Entity State sollte ausreichen, aber zur Sicherheit)
    -- Alle Clients in der Nähe werden das Update erhalten
    TriggerClientEvent('darkroses_gasstation:updateFuel', -1, vehicleNetId, fuelAmount)
end)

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

