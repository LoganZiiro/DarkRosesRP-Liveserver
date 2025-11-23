-- ESX = nil
-- TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)

ESX = exports["es_extended"]:getSharedObject()

ESX.RegisterServerCallback('myImpound:retrieveImpoundVehicles', function(source, cb, impoundName)
    MySQL.Async.fetchAll(
    'SELECT * FROM impound_vehicles WHERE impoundName = @impoundName',
    {
      ['@impoundName'] = impoundName,
    },
      function(vehicles)
        cb(vehicles)
      end
    )
end)

ESX.RegisterServerCallback('myImpound:retrieveOwnedImpoundedVehicles', function(source, cb, impoundName)
  local xPlayer = ESX.GetPlayerFromId(source)

  MySQL.Async.fetchAll(
    'SELECT * FROM impound_vehicles WHERE owner = @owner AND impoundName = @impoundName',
    {
      ['@owner'] = xPlayer.identifier,
      ['@impoundName'] = impoundName,
    },
      function(vehicles)
        cb(vehicles)
      end
    )
end)

ESX.RegisterServerCallback('myImpound:fetchVehiclesFromPlayer', function(source, cb)

	local xPlayer = ESX.GetPlayerFromId(source)

	MySQL.Async.fetchAll('SELECT * from owned_vehicles WHERE owner = @identifier', {
		['@identifier'] = xPlayer.identifier
	},
	function(result)

		if #result > 0 then
			for k, v in pairs(result) do
				local decodedVehicleData = json.decode(v.vehicle)
				v.vehicle = decodedVehicleData

        if Config.useMyGarageDeformation then
          local decodedVehicleDeformation = json.decode(v.garageDeformation)
          v.garageDeformation = decodedVehicleDeformation
        end
			end
		end
		cb(result)
	end
	)
end)


ESX.RegisterServerCallback('myImpound:fetchVehiclesFromSociety', function(source, cb, society)

	local xPlayer = ESX.GetPlayerFromId(source)

	MySQL.Async.fetchAll('SELECT * from owned_vehicles WHERE owner = @society', {
		['@society'] = society
	},
	function(result)

		if #result > 0 then
			for k, v in pairs(result) do
				local decodedVehicleData = json.decode(v.vehicle)
				v.vehicle = decodedVehicleData

				local decodedVehicleDeformation = json.decode(v.garageDeformation)
				v.garageDeformation = decodedVehicleDeformation
			end
		end
		cb(result)
	end
	)
end)

ESX.RegisterServerCallback('myImpound:getJobname', function(source, cb)

    local xPlayer = ESX.GetPlayerFromId(source)

    if xPlayer ~= nil then
        cb(xPlayer.job.name)
    end
end)

-- Mileage System
ESX.RegisterServerCallback('myImpound:GetKM', function(source, cb, plate)
    MySQL.Async.fetchAll('SELECT * FROM owned_vehicles WHERE plate = @plate', {
        ['@plate'] = plate,
    }, function(result)
        if (#result > 0) then
            cb(result[1].milage or 0)
        else 
            cb(0)
        end
    end)
end)

-- Prüft ob Fahrzeug in Garage oder bei Parkuhr steht
ESX.RegisterServerCallback('myImpound:checkIfVehicleParked', function(source, cb, plate)
    -- Prüfe in darkroses_garage_vehicles (state = 0 = eingeparkt)
    MySQL.Async.fetchAll('SELECT * FROM darkroses_garage_vehicles WHERE plate = @plate AND state = 0', {
        ['@plate'] = plate,
    }, function(garageResult)
        if #garageResult > 0 then
            cb(true) -- Fahrzeug ist in Garage
            return
        end
        
        -- Prüfe in user_parkmeter
        MySQL.Async.fetchAll('SELECT * FROM user_parkmeter WHERE plate = @plate', {
            ['@plate'] = plate,
        }, function(parkmeterResult)
            if #parkmeterResult > 0 then
                cb(true) -- Fahrzeug steht bei Parkuhr
            else
                cb(false) -- Fahrzeug ist nicht geparkt
            end
        end)
    end)
end)

-- Prüft mehrere Fahrzeuge auf einmal (Performance-Optimierung)
ESX.RegisterServerCallback('myImpound:checkParkedVehicles', function(source, cb, plates)
    local parkedPlates = {}
    local checked = 0
    local total = #plates
    
    if total == 0 then
        cb({})
        return
    end
    
    for i, plate in ipairs(plates) do
        -- Prüfe in darkroses_garage_vehicles
        MySQL.Async.fetchAll('SELECT * FROM darkroses_garage_vehicles WHERE plate = @plate AND state = 0', {
            ['@plate'] = plate,
        }, function(garageResult)
            if #garageResult > 0 then
                parkedPlates[plate] = true
            else
                -- Prüfe in user_parkmeter
                MySQL.Async.fetchAll('SELECT * FROM user_parkmeter WHERE plate = @plate', {
                    ['@plate'] = plate,
                }, function(parkmeterResult)
                    if #parkmeterResult > 0 then
                        parkedPlates[plate] = true
                    end
                    checked = checked + 1
                    if checked == total then
                        cb(parkedPlates)
                    end
                end)
                return
            end
            checked = checked + 1
            if checked == total then
                cb(parkedPlates)
            end
        end)
    end
end)

-- Impound management

local lastUsedImpound = {}

RegisterServerEvent('myImpound:releaseVehicleFromImpound')
AddEventHandler('myImpound:releaseVehicleFromImpound', function(plate, price)

	local xPlayer = ESX.GetPlayerFromId(source)

	local currentTime = os.time()
	lastUsedImpound[plate] = currentTime

end)

RegisterServerEvent('myImpound:setLastUsed')
AddEventHandler('myImpound:setLastUsed', function(plate)
	local currentTime = os.time()
	lastUsedImpound[plate] = currentTime
end)

ESX.RegisterServerCallback('myImpound:checkVehicleCooldown', function(source, cb, plate)

	if lastUsedImpound[plate] ~= nil then

		local currentTime = os.time()
		local diff = os.difftime(currentTime, lastUsedImpound[plate])
        local minutes = diff / 60

		if minutes >= Config.ImpoundCooldown then
			cb(nil)
		else
			local minutesLeft = math.floor(Config.ImpoundCooldown - minutes)
			cb(minutesLeft)
		end

	else
		cb(nil)
	end

end)


ESX.RegisterServerCallback('myImpound:decodeProps', function(source, cb, vehProps)
  local decodedProps = json.decode(vehProps)
  cb(decodedProps)
end)

ESX.RegisterServerCallback('myImpound:impoundVehicle', function(source, cb, impoundName, plate, model, cautionAllowed, caution, modelDisplayName, vehProps)

  local officerPlayer = ESX.GetPlayerFromId(source)
  local dateString = os.date("%x")

  -- plate = plate:gsub("^%s*(.-)%s*$", "%1")

  MySQL.Async.fetchAll('SELECT * FROM owned_vehicles WHERE `plate` = @plate LIMIT 1', {['@plate'] = plate}, function(result)
      if #result > 0 then
        local vehicleData = json.decode(result[1].vehicle)

        if vehicleData.model == model or vehicleData.model == string.lower(modelDisplayName) then
            -- vehicle is owned and can be impounded

            local ownerIdentifier = result[1].owner
            local ownerCharname = GetCharName(ownerIdentifier)
            local vehicleProps = json.encode(vehProps)--result[1].vehicle
            local officerCharname = GetCharName(officerPlayer.identifier)

          
            MySQL.Async.execute(
              'INSERT INTO impound_vehicles (timeStamp, impoundName, owner, ownerCharname, vehicleModel, vehiclePlate, vehicleProps, officer, officerCharname, cautionAllowed, caution) VALUES (@timeStamp, @impoundName, @owner, @ownerCharname, @vehicleModel, @vehiclePlate, @vehicleProps, @officer, @officerCharname, @cautionAllowed, @caution)', {
                ['@timeStamp'] = dateString, 
                ['@impoundName'] = impoundName, 
                ['@owner'] = ownerIdentifier, 
                ['@ownerCharname'] = ownerCharname, 
                ['@vehicleModel'] = model, 
                ['@vehiclePlate'] = plate, 
                ['@vehicleProps'] = vehicleProps, 
                ['@officer'] = officerPlayer.identifier, 
                ['@officerCharname'] = officerCharname, 
                ['@cautionAllowed'] = cautionAllowed, 
                ['@caution'] = caution, 

            })

            MySQL.Async.execute(
              'UPDATE owned_vehicles SET `owner` = @ownerNew WHERE `plate` = @plate AND `owner` = @owner', {
                ['@plate'] = plate, 
                ['@owner'] = ownerIdentifier, 
                ['@ownerNew'] = 'Impound', 
            })


            -- Send confirmation to officer and player 
            TriggerClientEvent('myImpound:picturemsg', source, 'CHAR_PROPERTY_TOWING_IMPOUND', Translation[Config.Locale]['vehicle_impounded'] .. plate .. Translation[Config.Locale]['vehicle_impounded2'], Translation[Config.Locale]['impound'], '')
            cb(true)
        end
        
      elseif plate ~= nil then

        MySQL.Async.fetchAll('SELECT * FROM owned_vehicles', {}, function(result)
          local plateWithoutSpaces = string.gsub(plate, ' ', '')
          if #result > 0 then
            for k, v in pairs(result) do
                local resultPlateString = string.gsub(v.plate, ' ', '')
                --print(resultPlateString .. ' with ' .. plateWithoutSpaces)

                if resultPlateString == plateWithoutSpaces then
                  local vehicleData = json.decode(v.vehicle)
        
                  if vehicleData.model == model then
                      --print('vehicle is owned and can be impounded')
          
                      local ownerIdentifier = v.owner
                      local ownerCharname = GetCharName(ownerIdentifier)
                      local vehicleProps = v.vehicle
                      local officerCharname = GetCharName(officerPlayer.identifier)
            
                      
                      MySQL.Async.execute(
                      'INSERT INTO impound_vehicles (timeStamp, impoundName, owner, ownerCharname, vehicleModel, vehiclePlate, vehicleProps, officer, officerCharname, cautionAllowed, caution) VALUES (@timeStamp, @impoundName, @owner, @ownerCharname, @vehicleModel, @vehiclePlate, @vehicleProps, @officer, @officerCharname, @cautionAllowed, @caution)', {
                        ['@timeStamp'] = dateString, 
                        ['@impoundName'] = impoundName, 
                        ['@owner'] = ownerIdentifier, 
                        ['@ownerCharname'] = ownerCharname, 
                        ['@vehicleModel'] = model, 
                        ['@vehiclePlate'] = plate, 
                        ['@vehicleProps'] = vehicleProps, 
                        ['@officer'] = officerPlayer.identifier, 
                        ['@officerCharname'] = officerCharname, 
                        ['@cautionAllowed'] = cautionAllowed, 
                        ['@caution'] = caution, 

                      })
            
                      MySQL.Async.execute(
                      'UPDATE owned_vehicles SET `owner` = @ownerNew WHERE `plate` = @plate AND `owner` = @owner', {
                        ['@plate'] = plate, 
                        ['@owner'] = ownerIdentifier, 
                        ['@ownerNew'] = 'Impound', 
                        })
                    
                      -- Send confirmation to officer and player 
                      TriggerClientEvent('myImpound:picturemsg', source, 'CHAR_PROPERTY_TOWING_IMPOUND', Translation[Config.Locale]['vehicle_impounded'] .. plate .. Translation[Config.Locale]['vehicle_impounded2'], Translation[Config.Locale]['impound'], '')
                      cb(true)
                      break

                  end

                elseif k == #result then
                  cb(false)
                end
            end
          else
            cb(false)
          end

        end)
      end
  end)
end)

ESX.RegisterServerCallback('myImpound:checkCanPayCaution', function(source, cb, price)
    local xPlayer = ESX.GetPlayerFromId(source)

    if xPlayer.getMoney() >= price then
        xPlayer.removeMoney(price)

        if Config.giveCautionToSociety then
            TriggerEvent('esx_addonaccount:getSharedAccount', Config.society, function(account)
              account.addMoney(price)
            end)
        end

        cb(true)
    else
        cb(false)
    end

end)

RegisterServerEvent('myImpound:releaseVehicle')
AddEventHandler('myImpound:releaseVehicle', function(owner, plate, vehicleProps, vehicleType, vehicleJob)


      MySQL.Async.execute('UPDATE owned_vehicles SET owner = @ownerNew WHERE owner = @owner AND plate = @plate', {
          ['@owner']   = 'Impound',
          ['@plate']   = plate,
          ['@ownerNew'] = owner
      }, function(res)
      end)

    MySQL.Async.execute('DELETE FROM impound_vehicles WHERE owner = @owner AND vehiclePlate = @vehiclePlate LIMIT 1', {
        ['@owner'] = owner,
        ['@vehiclePlate'] = plate,
    })

end)

function GetCharName(identifier)
    local doing = true 
    local charname = 'Unknown Unknown'

    if identifier ~= nil then
      MySQL.Async.fetchAll(
      'SELECT firstname, lastname FROM users WHERE identifier = @identifier LIMIT 1',
      {
        ['@identifier'] = identifier,
      },
        function(res)
          if res ~= nil and res[1] ~= nil and res[1].firstname ~= nil then
            charname = res[1].firstname .. ' ' .. res[1].lastname
          else
            charname = 'nil'
          end
          doing = false
        end
      )

      while doing do
          Citizen.Wait(0)
      end

      return charname
    else
      return 'Unknown'
    end
end