
-- shortcut
local ECM = exports["ContextMenu"]
local CB = exports["kimi_callbacks"]
local CM = Config.MenuOptions
local CS = Config.Strings

local isOpeningMenu = false

ECM:Register(function(screenPosition, hitSomething, worldPosition, hitEntity, normalDirection)
	if (not isOpeningMenu) then
		CreateMenu(screenPosition, worldPosition, hitEntity)
	end
end)

function CreateMenu(screenPosition, worldPosition, hitEntity)
	if (Vdist(worldPosition, GetEntityCoords(PlayerPedId())) > Config.maxDistance) then
		return
	end

	isOpeningMenu = true

	if (hitEntity ~= nil and DoesEntityExist(hitEntity) and IsEntityAVehicle(hitEntity)) then
		local vehicle = hitEntity
		local class = GetVehicleClass(vehicle)

		local playerPed = PlayerPedId()
		local isInVehicle = vehicle == GetVehiclePedIsIn(playerPed, false)
		local isDriver = isInVehicle and GetPedInVehicleSeat(vehicle, -1) == playerPed

		local isVehicleOwned, group, isKeyOwned = CB:Trigger("VI:getOwnerAndGroup", GetVehicleNumberPlateText(vehicle), GetEntityModel(vehicle))

		-- lock / unlock
		if (CM.lock) then
			local lockItem = ECM:AddItem(0, CS.lockstatus)
			ECM:Enabled(lockItem, isVehicleOwned or isKeyOwned)
			local isLocked = GetVehicleDoorLockStatus(vehicle) == 2
			ECM:RightText(lockItem, isLocked and CS.locked or CS.unlocked)
			ECM:OnActivate(lockItem, function()
				isLocked = not isLocked
				ToggleLock(vehicle, isLocked)

				ECM:RightText(lockItem, isLocked and CS.locked or CS.unlocked)
			end)
		end
		
		-- door menu
		if (CM.doorMenu and class ~= VehicleClass.Cycle and class ~= VehicleClass.Motorcycle and GetNumberOfVehicleDoors(vehicle) > 0) then
			local doorSubmenu, doorSubmenuItem = ECM:AddSubmenu(0, CS.doorsAndSeats)

			-- enter closest seat
			if (CM.enterClosestSeat) then
				local closestSeat = GetClosestSeat(vehicle, worldPosition)
				local enterClosestDoorItem = ECM:AddItem(doorSubmenu, CS.enterClosestSeat)
				ECM:Enabled(enterClosestDoorItem, not isInVehicle and closestSeat ~= nil and IsVehicleSeatFree(vehicle, closestSeat))
				ECM:OnActivate(enterClosestDoorItem, function()
					EnterClosestSeat(vehicle, worldPosition)
				end)
			end

			-- open / close all doors
			local doorAccessSubmenu, doorAccessSubmenuItem = ECM:AddSubmenu(doorSubmenu, CS.allDoors)
			ECM:OnActivate(doorAccessSubmenuItem, function()
				if (isVehicleOwned or isKeyOwned) then
					ToggleAllDoors(vehicle)
				end
			end)

			-- open / close single door
			for door = 0, 7, 1 do
				if (DoesVehicleHaveDoor(vehicle, door)) then
					local doorItem = ECM:AddItem(doorAccessSubmenu, CS.doors[door + 1])
					ECM:Enabled(doorItem, isVehicleOwned or isKeyOwned or (door <= 3 and GetPedInVehicleSeat(vehicle, door - 1) == PlayerPedId()))
					ECM:OnActivate(doorItem, function()
						ToggleDoor(vehicle, door)
					end)
				end
			end

			-- windows
			if (CM.openWindows) then
				local windowsSubmenu = ECM:AddSubmenu(doorSubmenu, CS.windows)
				for window = 1, 4, 1 do
					local windowItem = ECM:AddItem(windowsSubmenu, CS.windowNames[window])
					ECM:Enabled(windowItem, isVehicleOwned or isKeyOwned or isDriver or GetPedInVehicleSeat(vehicle, window - 2) == PlayerPedId())
					ECM:OnActivate(windowItem, function()
						ToggleWindow(vehicle, window - 1)
					end)
				end
			end
		end

		-- engine on / off
		if (CM.engine) then
			local engineItem = ECM:AddItem(0, CS.toggleEngine)
			ECM:Enabled(engineItem, ((isVehicleOwned or isKeyOwned) or (isDriver and (not Config.canOnlyToggleEngineOnOwnedVehicles or (Config.canOnlyToggleEngineOnOwnedVehicles and (isVehicleOwned or isKeyOwned))))) and class ~= VehicleClass.Cycle)
			ECM:OnActivate(engineItem, function()
				ToggleEngine(vehicle, isInVehicle, isDriver)
			end)
		end

		-- headlights on / off
		if (CM.headlights) then
			local headlightItem = ECM:AddItem(0, CS.toggleHeadlights)
			ECM:Enabled(headlightItem, not isInVehicle and (isVehicleOwned or isKeyOwned))
			ECM:OnActivate(headlightItem, function()
				ToggleHeadlights(vehicle)
			end)
		end

		-- neonlights
		if (CM.neonlights) then
			local r, g, b = GetVehicleNeonLightsColour(vehicle)
			local neonToggleItem = ECM:AddItem(0, CS.toggleNeons)
			ECM:Enabled(neonToggleItem, (isVehicleOwned or isKeyOwned or isDriver) and not (r == 255 and g == 0 and b == 255) and class ~= VehicleClass.Cycle and class ~= VehicleClass.Motorcycle)
			ECM:OnActivate(neonToggleItem, function()
				ToggleNeonLights(vehicle)
			end)
		end

		-- radio submenu
		if (CM.radio) then
			local radioSubmenu, radioSubmenuItem = ECM:AddSubmenu(0, CS.radioSubmenu)
			ECM:Enabled(radioSubmenuItem, (isVehicleOwned or isKeyOwned or isDriver or GetPedInVehicleSeat(vehicle, 0) == PlayerPedId()) and class ~= VehicleClass.Cycle)

			-- submenu for station selection
			local stationSubmenu = ECM:AddSubmenu(radioSubmenu, CS.radioStation)
			for k, station in pairs(radioStations) do
				local stationItem = ECM:AddItem(stationSubmenu, station.label)
				ECM:OnActivate(stationItem, function()
					ToggleRadio(vehicle, station.name)
				end)
			end

			-- make radio loud
			local toggleRadioLoudItem = ECM:AddItem(radioSubmenu, CS.radioLoud)
			ECM:OnActivate(toggleRadioLoudItem, function()
				ToggleRadioLoud(vehicle)
			end)
		end

		-- toggle alarm
		if (CM.alarm) then
			local toggleAlarmItem = ECM:AddItem(0, CS.toggleAlarm)
			ECM:Enabled(toggleAlarmItem, isVehicleOwned or isKeyOwned)
			ECM:OnActivate(toggleAlarmItem, function()
				ToggleAlarm(vehicle)
			end)
		end

		-- shuffle seat
		if (CM.shuffleSeat) then
			local shuffleItem = ECM:AddItem(0, CS.shuffleSeat)

			local playerSeat = GetPlayerSeat()
			local targetSeat = nil
			if (playerSeat ~= nil) then
				targetSeat = playerSeat + ((playerSeat % 2 == 1) and 1 or -1)
			end

			ECM:Enabled(shuffleItem, isInVehicle and IsVehicleSeatFree(vehicle, targetSeat) and playerSeat ~= nil)
			ECM:OnActivate(shuffleItem, function()
				ShuffleSeat()
			end)
		end

		local Wheels = {
			FrontLeft	= 0,
			FrontRight	= 1,
			RearLeft	= 4,
			RearRight	= 5
		}
		local hydraulics = {
			front	= { Wheels.FrontLeft, Wheels.FrontRight },
			rear	= { Wheels.RearLeft, Wheels.RearRight },
			left	= { Wheels.FrontLeft, Wheels.RearLeft },
			right	= { Wheels.FrontRight, Wheels.RearRight },
		}

		-- hydraulics
		if (CM.hydraulics and ((isVehicleOwned or isKeyOwned) and not isInVehicle and GetVehicleMod(vehicle, 38) ~= -1 or GetEntityModel(vehicle) == `faction3`)) then
			local hydraulicsSubmenu, hydraulicsSubmenuItem = ECM:AddSubmenu(0, CS.hydraulicsSubmenu)

			local toggleHydraulicsItemAll = ECM:AddItem(hydraulicsSubmenu, CS.hydraulicControls.raiseLower)
			ECM:OnActivate(toggleHydraulicsItemAll, function()
				SetHydraulicRaised(vehicle, true)
			end)
			ECM:OnRelease(toggleHydraulicsItemAll, function()
				SetHydraulicRaised(vehicle, false)
			end)

			for name, wheels in pairs(hydraulics) do
				local toggleHydraulicsItem = ECM:AddItem(hydraulicsSubmenu, CS.hydraulicControls[name])
				ECM:OnActivate(toggleHydraulicsItem, function()
					SetHydraulicState(vehicle, wheels[1], 1.0)
					SetHydraulicState(vehicle, wheels[2], 1.0)
				end)
				ECM:OnRelease(toggleHydraulicsItem, function()
					SetHydraulicState(vehicle, wheels[1], 0.0)
					SetHydraulicState(vehicle, wheels[2], 0.0)
				end)
			end

			local wheelsSubmenu = ECM:AddSubmenu(hydraulicsSubmenu, CS.hydraulicControls.wheels)
			for i = 0, 3, 1 do
				local wheelItem = ECM:AddItem(wheelsSubmenu, CS.hydraulicControls.wheel .. " " .. i)
				if (i >= 2) then
					ECM:OnActivate(wheelItem, function()
						SetHydraulicState(vehicle, i + 2, 1.0)
					end)
					ECM:OnRelease(wheelItem, function()
						SetHydraulicState(vehicle, i + 2, 0.0)
					end)
				else
					ECM:OnActivate(wheelItem, function()
						SetHydraulicState(vehicle, i, 1.0)
					end)
					ECM:OnRelease(wheelItem, function()
						SetHydraulicState(vehicle, i, 0.0)
					end)
				end
			end
		end

		-- toggle extras
		if (CM.extras and DoesVehicleHaveAnyExtra(vehicle)) then
			local extrasSubmenu, extrasSubmenuItem = ECM:AddSubmenu(0, CS.extrasSubmenu)
			ECM:Enabled(extrasSubmenuItem, isVehicleOwned and isDriver)
			if (isDriver or not IsAnyPedInVehicle(vehicle)) then
				for i = 1, 20, 1 do
					if (DoesExtraExist(vehicle, i)) then
						local extraItem = ECM:AddCheckboxItem(extrasSubmenu, CS.extra .. " " .. i, IsVehicleExtraTurnedOn(vehicle, i))
						ECM:OnValueChanged(extraItem, function(checked)
							-- get health values
							local health            = GetEntityHealth(vehicle)
							local bodyHealth        = GetVehicleBodyHealth(vehicle)
							local engineHealth      = GetVehicleEngineHealth(vehicle)
							local petrolTankHealth  = GetVehiclePetrolTankHealth(vehicle)
							local tiresBurst = {}
							for i = 0, 5, 1 do
								if (IsVehicleTyreBurst(vehicle, i, true)) then
									table.insert(tiresBurst, { i, true })
								elseif (IsVehicleTyreBurst(vehicle, i, false)) then
									table.insert(tiresBurst, { i, false })
								end
							end

							-- change extra
							SetVehicleExtra(vehicle, i, checked and 0 or 1)

							-- set health values
							SetEntityHealth(vehicle, health)
							SetVehicleBodyHealth(vehicle, bodyHealth)
							SetVehicleEngineHealth(vehicle, engineHealth)
							SetVehiclePetrolTankHealth(vehicle, petrolTankHealth)

							for i = 1, #tiresBurst, 1 do
								SetVehicleTyreBurst(vehicle, tiresBurst[i][1], tiresBurst[i][2], 1000.0)
							end
						end)
					end
				end
			end
		end

		if (Config.useAsAdminMenu and HasPermissions(group)) then
			local adminSubmenu = ECM:AddSubmenu(0, CS.adminMenu)
			-- delete vehicle
			if (CM.delete) then
				local itemDelete = ECM:AddItem(adminSubmenu, CS.deleteVehicle)
				ECM:CloseOnActivate(itemDelete, true)
				ECM:OnActivate(itemDelete, function()
					if (not DoesEntityExist(vehicle)) then
						return
					end

					if (GetResourceState("AdvancedParking") == "started") then
						exports["AdvancedParking"]:DeleteVehicle(vehicle)
					else
						SetEntityAsMissionEntity(vehicle, false, true)
						DeleteVehicle(vehicle)
					end
				end)
			end

			-- restore vehicle
			if (CM.restore) then
				local itemRestore = ECM:AddItem(adminSubmenu, CS.restoreVehicle)
				ECM:OnActivate(itemRestore, function()
					if (not DoesEntityExist(vehicle)) then
						return
					end

					RestoreVehicle(vehicle)
				end)
			end

			-- set vehicle back on wheels
			if (CM.setOnWheels) then
				local itemSetOnWheels = ECM:AddItem(adminSubmenu, CS.setOnWheels)
				ECM:OnActivate(itemSetOnWheels, function()
					if (not DoesEntityExist(vehicle)) then
						return
					end

					SetVehicleOnWheels(vehicle)
				end)
			end	
		end
	end

	isOpeningMenu = false
end
