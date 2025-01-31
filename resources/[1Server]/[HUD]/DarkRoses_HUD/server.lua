ESX = nil
ESX = exports['es_extended']:getSharedObject()

ESX.RegisterServerCallback('Lux_hudv2:Getmoney', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer ~= nil then 
        local xMoney = xPlayer.getAccount('money').money

        cb(xMoney)
    end
end)

if Config.useMilage then 
    ESX.RegisterServerCallback('Lux_hudv2:GetKM', function(source, cb, plate)
        MySQL.Async.fetchAll('SELECT * FROM owned_vehicles WHERE plate = @plate', {
            ['@plate'] = plate,
        }, function(result)
            if (#result > 0) then
                cb(result[1].milage)
            else 
                cb(0)
            end
        end)
    end)
end

ESX.RegisterServerCallback('Lux_hudv2:IsPlayerMuted', function(source, cb)
    if MumbleIsPlayerMuted(source) then 
        cb(true)
    else
        cb(false)
    end
end)