


RegisterServerEvent("PlasmaKart:ServerSpawnedKartFunction")
AddEventHandler("PlasmaKart:ServerSpawnedKartFunction", function(kartID,kartPlate)
	local player = source
	local kart = NetworkGetEntityFromNetworkId(kartID)
	-- This is Called when the kart is created
	-- You can add here all that you need (server side)

	if kartPlate and type(kartPlate) == "string" and kartPlate ~= "" then
		local success
		local resourceState = GetResourceState("VehicleKeyChain")

		if resourceState == "started" or resourceState == "starting" then
			success = exports["VehicleKeyChain"]:AddTempKey(player, kartPlate)
		end

		if success == false then
			print(("[PlasmaKart] AddTempKey fehlgeschlagen für Spieler %s mit Kennzeichen %s"):format(player, kartPlate))
		elseif success == nil then
			print("[PlasmaKart] VehicleKeyChain Export nicht verfügbar oder Ressource nicht gestartet.")
		end
	else
		print("[PlasmaKart] Kein gültiges Kennzeichen übergeben, Schlüssel wird nicht erstellt.")
	end
end)

RegisterServerEvent("PlasmaKart:ExtCpPassed")
AddEventHandler("PlasmaKart:ExtCpPassed", function(currentShop,curCP,curLap,kart)
	local player = source
	-- This is called each time the kart pass a checkpoint
	-- you can add here all that you need (server side)

	local vehicle = kart
	if not (type(vehicle) == "number" and DoesEntityExist(vehicle)) then
		if type(kart) == "number" then
			vehicle = NetworkGetEntityFromNetworkId(kart)
		elseif type(kart) == "string" then
			vehicle = NetworkGetEntityFromNetworkId(tonumber(kart) or 0)
		else
			vehicle = nil
		end
	end

	if vehicle and vehicle ~= 0 and DoesEntityExist(vehicle) then
		local resourceState = GetResourceState("VehicleDeformation")
		if resourceState == "started" or resourceState == "starting" then
			local fixSuccess = exports["VehicleDeformation"]:FixVehicleDeformation(vehicle)
			if fixSuccess == false then
				print(("[PlasmaKart] FixVehicleDeformation fehlgeschlagen für Spieler %s"):format(player))
			end
		else
			print("[PlasmaKart] VehicleDeformation Export nicht verfügbar oder Ressource nicht gestartet.")
		end
	else
		print("[PlasmaKart] Fahrzeug konnte beim Checkpoint nicht gefunden werden, keine Reparatur durchgeführt.")
	end
end)

RegisterServerEvent("PlasmaKart:EXTDeleteKart")
AddEventHandler("PlasmaKart:EXTDeleteKart", function(kartID)
	local player = source
	local kart = NetworkGetEntityFromNetworkId(kartID)
	-- This is called each time the kart is deleted
	-- You can add here all that you need (server side)
	-- remove key func etc...
	-- 

	-- kartID this is the kart entity ID
	if kart ~= 0 then
		local plate = GetVehicleNumberPlateText(kart)
		if plate and type(plate) == "string" then
			plate = plate:gsub("^%s*(.-)%s*$", "%1")
		end

		if plate and plate ~= "" then
			local removeSuccess
			local resourceState = GetResourceState("VehicleKeyChain")

			if resourceState == "started" or resourceState == "starting" then
				removeSuccess = exports["VehicleKeyChain"]:RemoveTempKey(player, plate)
			end

			if removeSuccess == false then
				print(("[PlasmaKart] RemoveTempKey fehlgeschlagen für Spieler %s mit Kennzeichen %s"):format(player, plate))
			elseif removeSuccess == nil then
				print("[PlasmaKart] VehicleKeyChain Export nicht verfügbar oder Ressource nicht gestartet.")
			else
				print(("[PlasmaKart] Temp. Schlüssel entfernt für Spieler %s, Kennzeichen %s"):format(player, plate))
			end
		else
			print("[PlasmaKart] Kein Kennzeichen gefunden, RemoveTempKey übersprungen.")
		end
	else
		print("[PlasmaKart] Ungültiges Fahrzeug beim Entfernen des Schlüssels erhalten.")
	end
end)