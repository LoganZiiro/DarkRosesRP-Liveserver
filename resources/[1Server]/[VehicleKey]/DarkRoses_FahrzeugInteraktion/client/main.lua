
local CB = exports["kimi_callbacks"]

local vehicle = nil
local isInVehicle = false
local isDriver = false

Citizen.CreateThread(function()
	AddRadioChannels()

	while (true) do
		Citizen.Wait(0)

		local playerPed = PlayerPedId()

		-- keep engine off
		if (Config.keepEngineOff) then
			KeepEngineOff(playerPed)
		end

		-- check if player is in a vehicle
		if (IsPedInAnyVehicle(playerPed, false) and not isInVehicle) then
			isInVehicle = true

			vehicle = GetVehiclePedIsIn(playerPed, false)

			-- reset vehicle lights
			SetVehicleLights(vehicle, 0)
		elseif (not IsPedInAnyVehicle(playerPed, false) and isInVehicle) then
			isInVehicle = false
			isDriver = false
		end

		if (isInVehicle) then
			-- prevent player from exiting vehicle
			if (Config.cannotExitLockedVehicle and GetVehicleDoorLockStatus(vehicle) == 2) then
				PreventExitingVehicle()
			end

			-- turn engine on on keypress
			if (Config.engineOnByButton and isDriver and IsControlJustPressed(0, Config.Controls.EngineButton)) then
				local isVehicleOwned, group, isKeyOwned = CB:Trigger("VI:getOwnerAndGroup", GetVehicleNumberPlateText(vehicle), GetEntityModel(vehicle))

				if (not Config.canOnlyToggleEngineOnOwnedVehicles or (Config.canOnlyToggleEngineOnOwnedVehicles and (isVehicleOwned or isKeyOwned))) then
					SetVehicleEngineOn(vehicle, not GetIsVehicleEngineRunning(vehicle), false, true)
				end
			end

			-- turn engine on when accelerating
			if (Config.engineOnByAccelerating and isDriver and not GetIsVehicleEngineRunning(vehicle) and (IsControlPressed(0, Config.Controls.Accelerate) or IsControlPressed(0, Config.Controls.Brake))) then
				local isVehicleOwned, group, isKeyOwned = CB:Trigger("VI:getOwnerAndGroup", GetVehicleNumberPlateText(vehicle), GetEntityModel(vehicle))

				if (not Config.canOnlyToggleEngineOnOwnedVehicles or (Config.canOnlyToggleEngineOnOwnedVehicles and (isVehicleOwned or isKeyOwned))) then
					SetVehicleEngineOn(vehicle, true, false, true)
				end
			end

			-- keep engine on when exiting
			if (Config.keepEngineOn and isDriver) then
				KeepEngineOn(playerPed, vehicle)
			end

			-- indicators
			if (Config.canControlIndicators and isDriver) then
				ControlIndicators(vehicle)
			end

			-- disable air controls
			if (Config.cannotUseAirControls and IsEntityInAir(vehicle)) then
				PreventUsingAirControls()
			end

			-- disable auto roll
			if (Config.cannotAutoRollVehicle) then
				PreventRollingVehicle(vehicle)
			end

			-- lock vehicle with button
			if (Config.lockButton and IsControlJustReleased(0, Config.Controls.Lock)) then
				local isVehicleOwned, group, isKeyOwned = CB:Trigger("VI:getOwnerAndGroup", GetVehicleNumberPlateText(vehicle), GetEntityModel(vehicle))
				
				if (isVehicleOwned or isKeyOwned) then
					ToggleLock(vehicle, GetVehicleDoorLockStatus(vehicle) ~= 2)
				end
			end
		else
			-- lock vehicle with button
			if (Config.lockButton and IsControlJustReleased(0, Config.Controls.Lock)) then
				LockClosestVehicle(GetEntityCoords(playerPed))
			end

			-- flip vehicle when outside
			if (Config.canFlipVehicle) then
				FlipVehicle(playerPed)
			end
		end
	end
end)

Citizen.CreateThread(function()
	while (true) do
		Citizen.Wait(200)

		local playerPed = PlayerPedId()

		if (Config.disableAutoShuffle) then
			-- disable auto shuffle config flag
			if (not GetPedConfigFlag(playerPed, 184, 1)) then
				SetPedConfigFlag(playerPed, 184, true)
			end
		end

		if (isInVehicle) then
			-- if player is in driver seat
			isDriver = GetPedInVehicleSeat(vehicle, -1) == playerPed

			if (Config.disableAutoShuffle) then
				-- prevent auto shuffle to driver seat
				PreventAutoShuffle(playerPed, vehicle)
			end

			if (Config.canShuffleToFreeSeat) then
				-- player shuffle with button
				ShuffleToFreeSeat()
			end
		else
			-- if "EnterClosestDoor" is active
			if (GetIsTaskActive(playerPed, 160)) then
				if (enterSeat == -1) then
					SetPedConfigFlag(playerPed, 184, false)
				end

				-- cancel enter when moving character
				if (GetControlNormal(0, 30) ~= 0.0 or GetControlNormal(0, 31) ~= 0.0) then
					ClearPedTasks(playerPed)
				end

				-- enter while running
				if (IsControlPressed(0, 21) and enterVehicle and enterSeat and not enterSprint) then
					enterSprint = true
					ClearPedTasks(playerPed)
					TaskEnterVehicle(playerPed, enterVehicle, -1, enterSeat, 2.0, 1, 0)
				end
			end

			-- flip vehicle
			if (Config.canFlipVehicle) then
				GetVehicleForFlipping(playerPed)
			end
		end
	end
end)



if (Config.canFlipVehicle) then
	local flippedVehicles = {}

	RegisterNetEvent("VI:flipVehicleStart")
	AddEventHandler("VI:flipVehicleStart", function(vehicleNetId, offset)
		local veh = NetworkGetEntityFromNetworkId(vehicleNetId)
		if (DoesEntityExist(veh)) then
			-- should probably rework force calculation at some point

			if (flippedVehicles[vehicleNetId]) then
				flippedVehicles[vehicleNetId] = flippedVehicles[vehicleNetId] + 1
			else
				flippedVehicles[vehicleNetId] = 1

				Citizen.CreateThread(function()
					while (flippedVehicles[vehicleNetId] ~= nil and DoesEntityExist(veh)) do
						ApplyForceToEntity(veh, 3, 0.0, 0.0, -0.06 * Config.flipForceMultiplier * flippedVehicles[vehicleNetId], offset.x, offset.y, 0.0, 0, true, true, true, false, true)

						Citizen.Wait(0)
					end
				end)
			end
		end
	end)

	RegisterNetEvent("VI:flipVehicleStop")
	AddEventHandler("VI:flipVehicleStop", function(vehicleNetId)
		if (flippedVehicles[vehicleNetId]) then
			flippedVehicles[vehicleNetId] = flippedVehicles[vehicleNetId] - 1
			if (flippedVehicles[vehicleNetId] <= 0) then
				flippedVehicles[vehicleNetId] = nil
			end
		end
	end)
end
