-- DarkRoses_Gewichtsverhalten - Server Script
ESX = nil

-- Initialize ESX
TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)

-- Callback to get vehicle trunk weight (since this can only be done server-side)
ESX.RegisterServerCallback('DarkRoses_Gewichtsverhalten:getVehicleWeight', function(source, cb, plate)
    if not plate then
        cb(0, 50000, 0) -- Default values if plate is nil
        return
    end
    
    -- Clean plate
    plate = string.gsub(plate, " ", "")
    
    -- Use server-side export to get trunk items
    local trunkItems = {}
    
    -- Wrap in pcall to catch any errors
    local success, result = pcall(function()
        return exports["tgiann-inventory"]:GetSecondaryInventoryItems("trunk", plate)
    end)
    
    if success and result then
        trunkItems = result
    else
        -- If export fails, return default values
        cb(0, 50000, 0)
        return
    end
    
    -- Calculate weight manually by summing items
    local currentWeight = 0
    if trunkItems and type(trunkItems) == "table" then
        for _, item in pairs(trunkItems) do
            if item and item.weight and item.count then
                currentWeight = currentWeight + (item.weight * item.count)
            end
        end
    end
    
    -- Define default max weight
    local maxWeight = 50000 -- Default max weight
    
    -- Calculate percentage (protect against division by zero)
    local weightPercentage = 0
    if maxWeight > 0 then
        weightPercentage = math.floor((currentWeight / maxWeight) * 100)
    end
    
    -- Return the calculated values
    cb(currentWeight, maxWeight, weightPercentage)
end)

-- Event to check if a player has admin permissions
RegisterServerEvent('DarkRoses_Gewichtsverhalten:checkAdmin')
AddEventHandler('DarkRoses_Gewichtsverhalten:checkAdmin', function()
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)
    
    if xPlayer then
        local playerGroup = xPlayer.getGroup()
        if playerGroup == 'admin' or playerGroup == 'superadmin' then
            TriggerClientEvent('DarkRoses_Gewichtsverhalten:adminConfirmed', _source)
        end
    end
end)

-- Log script start
print('^2DarkRoses_Gewichtsverhalten^7: ^5Server-side initialized^7')