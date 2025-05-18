ESX = nil

TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)

local chargingVehicles = {}

MySQL.ready(function()
    --MySQL.Async.execute('DELETE FROM ev_charging_vehicles', {}, function(rowsChanged)
    --    print("^2[ev_charging] Cleared ev_charging_vehicles table on script start.^0")
    --end)
end)

RegisterServerEvent('ev_charging:addChargingVehicle')
AddEventHandler('ev_charging:addChargingVehicle', function(vehicleData)
    table.insert(chargingVehicles, vehicleData)
    MySQL.Async.execute('INSERT INTO ev_charging_vehicles (plate, model, x, y, z, speed, fuel, remainingTime) VALUES (@plate, @model, @x, @y, @z, @speed, @fuel, @remainingTime)', {
        ['@plate'] = vehicleData.plate,
        ['@model'] = vehicleData.model,
        ['@x'] = vehicleData.x,
        ['@y'] = vehicleData.y,
        ['@z'] = vehicleData.z,
        ['@speed'] = vehicleData.speed,
        ['@fuel'] = vehicleData.fuel,
        ['@remainingTime'] = vehicleData.remainingTime
    })
end)

RegisterServerEvent('ev_charging:updateChargingVehicle')
AddEventHandler('ev_charging:updateChargingVehicle', function(vehicleData)
    for i, v in ipairs(chargingVehicles) do
        if v.plate == vehicleData.plate then
            chargingVehicles[i] = vehicleData
            break
        end
    end
    MySQL.Async.execute('UPDATE ev_charging_vehicles SET x = @x, y = @y, z = @z, speed = @speed, fuel = @fuel, remainingTime = @remainingTime WHERE plate = @plate', {
        ['@plate'] = vehicleData.plate,
        ['@x'] = vehicleData.x,
        ['@y'] = vehicleData.y,
        ['@z'] = vehicleData.z,
        ['@speed'] = vehicleData.speed,
        ['@fuel'] = vehicleData.fuel,
        ['@remainingTime'] = vehicleData.remainingTime
    })
end)

RegisterServerEvent('ev_charging:removeChargingVehicle')
AddEventHandler('ev_charging:removeChargingVehicle', function(plate)
    for i, v in ipairs(chargingVehicles) do
        if v.plate == plate then
            table.remove(chargingVehicles, i)
            break
        end
    end
    MySQL.Async.execute('DELETE FROM ev_charging_vehicles WHERE plate = @plate', {
        ['@plate'] = plate
    })
end)