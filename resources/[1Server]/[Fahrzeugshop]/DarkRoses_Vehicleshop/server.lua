local ESX = nil

if Config.useESXExports then
    ESX = exports["es_extended"]:getSharedObject()
else
    TriggerEvent(Config.ESXEvent, function(obj) 
        ESX = obj 
    end)
end

ESX.RegisterServerCallback('myVehicleshop:getAllShopVehicles', function(source, cb)

    MySQL.Async.fetchAll('SELECT * FROM mycardealer', {},
    function(result)
        cb(result)
    end)

end)

ESX.RegisterServerCallback('myVehicleshop:importFromVehicles', function(source, cb)

    MySQL.Async.fetchAll('SELECT * FROM vs_trucks', {},
    function(result)
        cb(result)
    end)

end)

RegisterServerEvent('myVehicleshop:addToDatabase')
AddEventHandler('myVehicleshop:addToDatabase', function(category, manufacturer, vehicle, model, price)

    MySQL.Async.execute('INSERT INTO mycardealer (category, manufacturer, vehicle, model, price) VALUES (@category, @manufacturer, @vehicle, @model, @price)', {
        ['@category'] = category,
        ['@manufacturer'] = manufacturer,
        ['@vehicle'] = vehicle,
        ['@model'] = model,
        ['@price'] = price,
    })

end)

RegisterServerEvent('myVehicleShop:updateVehicleProps')
AddEventHandler('myVehicleShop:updateVehicleProps', function(vehicleData, plate)

    local encodedData = json.encode(vehicleData)
    plate = plate:upper()
    local trimmedPlate = Trim(plate)
    print(tostring(encodedData))

    MySQL.Async.execute(
        'UPDATE owned_vehicles SET vehicle = @vehicle WHERE (`plate` = @plate OR `plate` = @trimmedPlate) LIMIT 1', {
            ["@vehicle"]          = encodedData,
            ["@plate"]          = plate,
            ["@trimmedPlate"]   = trimmedPlate
    })
    
           
end)

ESX.RegisterServerCallback('myVehicleshop:getFavouriteVehicles', function(source, cb)

    local xPlayer = ESX.GetPlayerFromId(source)

    MySQL.Async.fetchAll('SELECT markedVehicles FROM mycardealer_marked WHERE identifier = @identifier LIMIT 1', {
        ['@identifier'] = xPlayer.identifier
    },
    function(result)
        if result[1] ~= nil then
            if result[1].markedVehicles ~= nil then
                local decodedList = json.decode(result[1].markedVehicles)
                result[1].markedVehicles = decodedList

                cb(result[1])
            else
                local emptyTable = {}
                emptyTable.markedVehicles = {}
                cb(emptyTable)
            end
            
        else
            local emptyTable = {}
            emptyTable.markedVehicles = {}
            cb(emptyTable)
        end
       
    end)

end)

RegisterServerEvent('myVehicleshop:toggleFavourite')
AddEventHandler('myVehicleshop:toggleFavourite', function(vehicleID, markedVehicles)

    local xPlayer = ESX.GetPlayerFromId(source)

    print('trigger with ' .. #markedVehicles)
    if markedVehicles ~= nil then
        if #markedVehicles > 0 then
            for k, v in pairs(markedVehicles) do
                if v == vehicleID then

                    table.remove(markedVehicles, k)
                    break
                elseif k == #markedVehicles then

                    table.insert(markedVehicles, vehicleID)
                    break
                end

            end
        else
            table.insert(markedVehicles, vehicleID)
        end

        local results = MySQL.Sync.fetchScalar("SELECT COUNT(`identifier`) FROM `mycardealer_marked` WHERE `identifier` = @identifier", {['@identifier'] = xPlayer.identifier})
        if results > 0 then
            -- player entry is already there
            MySQL.Async.execute('UPDATE mycardealer_marked SET markedVehicles = @markedVehicles WHERE identifier = @identifier', {
                ['@markedVehicles'] = json.encode(markedVehicles),
                ['@identifier'] = xPlayer.identifier,
            })
        else
            -- create player
            MySQL.Async.execute('INSERT mycardealer_marked (identifier, markedVehicles) VALUES (@identifier, @markedVehicles)', {
                ['@markedVehicles'] = json.encode(markedVehicles),
                ['@identifier'] = xPlayer.identifier,
            })
        end
        

    else
        -- create player
        MySQL.Async.execute('INSERT mycardealer_marked (identifier, markedVehicles) VALUES (@identifier, @markedVehicles)', {
            ['@markedVehicles'] = json.encode(markedVehicles),
            ['@identifier'] = xPlayer.identifier,
        })
    end

    

end)


ESX.RegisterServerCallback('myVehicleshop:getJob', function(source, cb)

    local xPlayer = ESX.GetPlayerFromId(source)

    if xPlayer ~= nil then
        cb(xPlayer.job.name, xPlayer.job.grade_name)
    else
        cb(nil)
    end
end)

ESX.RegisterServerCallback('myVehicleshop:checkEnoughMoney', function(source, cb, money_type, amount)

    local xPlayer = ESX.GetPlayerFromId(source)

    if money_type == 'cash' then
        if xPlayer.getMoney() >= amount then
            cb(true)
        else
            cb(false)
        end

    elseif money_type == 'black_money' then
        if xPlayer.getAccount('black_money').money >= amount then
            cb(true)
        else
            cb(false)
        end

    elseif money_type == 'bank' then
        if xPlayer.getAccount('bank').money >= amount then
            cb(true)
        else
            cb(false)
        end

    elseif money_type == 'society' then
        print('check society')
        TriggerEvent('esx_society:getSociety', xPlayer.job.name, function(society)
            if society ~= nil then
                print(society.account)
                TriggerEvent('esx_addonaccount:getSharedAccount', society.account, function(account)
                    print(account.money)
                    print(amount)
                    if account.money >= amount then
                        cb(true)
                    else
                        cb(false)
                    end
                end)
            else
                cb(false)
            end
            
        end)
    
    else
        cb(false)
    end

end)

RegisterServerEvent('myVehicleshop:caution')
AddEventHandler('myVehicleshop:caution', function(type, amount)
    local xPlayer = ESX.GetPlayerFromId(source)
    if type == 'give' then
        xPlayer.addMoney(amount)
    elseif type == 'remove' then
        xPlayer.removeMoney(amount)
		--xPlayer.removeAccountMoney('bank', amount)
    end
end)

ESX.RegisterServerCallback('myVehicleshop:isPlateTaken', function(source, cb, plate)
	MySQL.Async.fetchAll('SELECT 1 FROM owned_vehicles WHERE plate = @plate', {
		['@plate'] = plate
	}, function(result)
		cb(result[1] ~= nil)
	end)
end)


RegisterServerEvent('myVehicleshop:sellVehicle')
AddEventHandler('myVehicleshop:sellVehicle', function(plate, price, societyIdentifier)

    local xPlayer = ESX.GetPlayerFromId(source)

    local playerIdentifier = societyIdentifier or xPlayer.identifier
    local trimmedPlate = Trim(plate)


    MySQL.Async.execute('DELETE FROM owned_vehicles WHERE owner = @owner AND (plate = @plate OR plate = @trimmedPlate) LIMIT 1',
    {
        ['@owner'] = playerIdentifier,
        ['@plate'] = plate,
        ['@trimmedPlate'] = trimmedPlate,
    })

    if societyIdentifier == nil then
        -- money to player
        xPlayer.addAccountMoney('bank', math.floor(price))
    else
        -- money to society
        TriggerEvent('esx_society:getSociety', xPlayer.job.name, function(society)
            if society ~= nil then
                TriggerEvent('esx_addonaccount:getSharedAccount', society.account, function(account)
                    account.addMoney(math.floor(price))
                end)
            end
        end)
    end

    print('Sell vehicle..should be removed from db: plate being ' .. plate)

end)

RegisterServerEvent('myVehicleshop:buyVehicle')
AddEventHandler('myVehicleshop:buyVehicle', function(money_type, price, model, plate, vehicleLabel, defaultGarageID, category_)

    local xPlayer = ESX.GetPlayerFromId(source)
    local societyName
    --local jobName

    if money_type == 'cash' then

        xPlayer.removeMoney(price)
        -- TriggerServerEvent('okokBilling:CreateCustomInvoice', xPlayer.source, price, "Autokauf", "Autohändler", society_cardealer, "Autohändler")
    elseif money_type == 'black_money' then

        xPlayer.removeAccountMoney('black_money', price)

    elseif money_type == 'bank' then

        xPlayer.removeAccountMoney('bank', price)

    elseif money_type == 'society' then
        TriggerEvent('esx_society:getSociety', xPlayer.job.name, function(society)
            if society ~= nil then
                societyName = society.account
                --jobName = string.gsub(societyName, "society_", "")
                TriggerEvent('esx_addonaccount:getSharedAccount', society.account, function(account)
                    account.removeMoney(price)
                end)
            end
        end)
    end

    local identifierOwner = xPlayer.identifier
    if Config.setSocietyIdentifier and money_type == 'society' then
        identifierOwner = societyName or xPlayer.identifier
    end

    MySQL.Async.execute('INSERT INTO owned_vehicles (owner, plate, vehicle) VALUES (@owner, @plate, @vehicle)', {
        ['@owner']   = identifierOwner,
        ['@plate']   = plate,
        ['@vehicle'] = json.encode({model = model, plate = plate})
    }, function(rowsChanged)
        print('Vehicle successfully sold at Cardealer to ' .. identifierOwner .. '. Plate: ' .. plate)
        
        -- space to add the keys for your vehicle key system
        -- useable values: plate, identifierOwner


        
        --

        local isSocietyVehicle = nil
        if money_type == 'society' then
            isSocietyVehicle = true
        end

        local newGarageID = defaultGarageID
        if Config.spawnVehicleAfterPurchase then
            newGarageID = 0
        elseif Config.useAdvancedGarage then
            newGarageID = 1
        end

        print('send to garage: ' .. newGarageID)
        if Config.useMyGarage then
            MySQL.Async.execute('UPDATE owned_vehicles SET garageID = @garageID, isSocietyVehicle = @isSocietyVehicle WHERE owner = @owner AND plate = @plate LIMIT 1', 
            {
                ['@garageID'] = newGarageID,
                ['@isSocietyVehicle'] = isSocietyVehicle,
                ['@owner'] = identifierOwner,
                ['@plate'] = plate,
            })
        end

        if Config.useAdvancedGarage then
            MySQL.Async.execute('UPDATE owned_vehicles SET stored = @stored, category = @category, name = @name WHERE owner = @owner AND plate = @plate LIMIT 1', 
            {
                ['@stored'] = newGarageID,
                ['@name'] = vehicleLabel,
                ['@category'] = category_,--Config.advancedGarageDefaultCategory,
                ['@owner'] = identifierOwner,
                ['@plate'] = plate,
            })
        end

        if Config.useDNZGarage then
            MySQL.Async.execute('UPDATE owned_vehicles SET type = @category WHERE owner = @owner AND plate = @plate LIMIT 1', 
            {
                ['@category'] = category_,
                ['@owner'] = identifierOwner,
                ['@plate'] = plate,
            })
        end

        if Config.useLoaf_Garage then
            MySQL.Async.execute('UPDATE owned_vehicles SET type = @category, job = @job WHERE owner = @owner AND plate = @plate LIMIT 1', 
            {
                ['@category'] = category_,
                ['@job'] = xPlayer.job.name,
                ['@owner'] = identifierOwner,
                ['@plate'] = plate,
            })
        end

        local jobstring = 'civ'
        if money_type == 'society' then
            jobstring = xPlayer.job.name
        end

        if Config.useTypeSetting then
            local correctType = Config.typeFromCategory[category_] or Config.defaultType
            MySQL.Async.execute('UPDATE owned_vehicles SET type = @category, job = @job WHERE owner = @owner AND plate = @plate LIMIT 1', 
            {
                ['@category'] = correctType,
                ['@job'] = jobstring,
                ['@owner'] = identifierOwner,
                ['@plate'] = plate,
            })
        end

        if Config.useCDGarage then
            TriggerClientEvent('cd_garage:AddKeys', source, plate)
        end

    end)

end)

ESX.RegisterServerCallback('myVehicleshop:checkIfVehicleIsYours', function(source, cb, plateText)
	cb(IsVehicleOwner(source, plateText))
end)

RegisterNetEvent("deleteVehicle100Percent", function(networkId)
    local vehicle = NetworkGetEntityFromNetworkId(networkId)
    if (DoesEntityExist(vehicle)) then
        DeleteEntity(vehicle)
    end
end)


ESX.RegisterServerCallback('myVehicleshop:checkIfVehicleHasSocietyIdentifier', function(source, cb, plateText)

	plateText = plateText:upper()
    local trimmedPlate = Trim(plateText)

	MySQL.Async.fetchAll('SELECT owner from owned_vehicles WHERE (`plate` = @plate OR `plate` = @trimmedPlate) LIMIT 1', {
		['@plate'] = plateText,
		['@trimmedPlate'] = trimmedPlate
	},
	function(result)

		if #result > 0 then
			local ownerString = result[1].owner
			if string.match(ownerString, "society_") then
				cb(true, ownerString)
			else
				cb(false)
			end
		else
			cb(false)
		end
	end
	)
	
end)




RegisterServerEvent('vehiclekeys:buy:givekey')
AddEventHandler('vehiclekeys:buy:givekey', function(plate, veh)
    local count = Config.VehicleKeysCount
    exports["VehicleKeyChain"]:AddKey(source, plate, count)
end)

RegisterServerEvent('vehiclekeys:testdrive:givekey')
AddEventHandler('vehiclekeys:testdrive:givekey', function(plate, veh)
    exports["VehicleKeyChain"]:AddTempKey(source, plate)
end)

RegisterServerEvent('vehiclekeys:testdrive:removekey')
AddEventHandler('vehiclekeys:testdrive:removekey', function(plate, veh)
    exports["VehicleKeyChain"]:RemoveTempKey(source, plate)
end)

-- Event: Setzt das Kennzeichen eines Fahrzeugs sichtbar
-- Verwendung von anderen Scripts: TriggerServerEvent('DarkRoses_Vehicleshop:setVehiclePlate', networkId, plate)
RegisterServerEvent('DarkRoses_Vehicleshop:setVehiclePlate')
AddEventHandler('DarkRoses_Vehicleshop:setVehiclePlate', function(networkId, plate)
    local vehicle = NetworkGetEntityFromNetworkId(networkId)
    if DoesEntityExist(vehicle) and IsEntityAVehicle(vehicle) then
        TriggerClientEvent('DarkRoses_Vehicleshop:client:setVehiclePlate', -1, networkId, plate)
    end
end)

-- Export-Funktion für andere Scripts (Server-seitig)
function SetVehiclePlate(networkId, plate)
    TriggerEvent('DarkRoses_Vehicleshop:setVehiclePlate', networkId, plate)
end

exports('SetVehiclePlate', SetVehiclePlate)