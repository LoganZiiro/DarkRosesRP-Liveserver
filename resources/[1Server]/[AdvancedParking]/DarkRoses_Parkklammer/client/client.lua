
local attachedClamps = {}

-- handle resource start and entity removal
CreateThread(function()
	Wait(2000)

	-- if resource is restarted, check for all related state bags and apply clamps
	local vehicles = GetAllVehiclesWithStateBag(CLAMPED_WHEELS_STATE_BAG_NAME)
	for vehicle, stateBag in pairs(vehicles) do
		AttachClamps(vehicle, stateBag)
	end

	while (true) do
		Wait(500)

		-- delete clamps when vehicles get unloaded
		for vehicle, clamps in pairs(attachedClamps) do
			if (not DoesEntityExist(vehicle)) then
				RemoveClamps(vehicle)
			end
		end
	end
end)

-- remove all clamps when resource is stopped
AddEventHandler("onResourceStop", function(resourceName)
	if (resourceName ~= GetCurrentResourceName()) then return end

	for vehicle, clamps in pairs(attachedClamps) do
		if (DoesEntityExist(vehicle)) then
			RemoveClamps(vehicle)
		end
	end
end)

-- handbrake workaround
if (useHandbrakeWorkaround and not freezeVehicle) then
	local handbrakeWorkaroundRunning = false

	AddEventHandler("gameEventTriggered", function(eventName, eventData)
		if (handbrakeWorkaroundRunning or eventName ~= "CEventNetworkPlayerEnteredVehicle") then return end

		handbrakeWorkaroundRunning = true

		LogDebug("Started handbrake workaround.")

		local ped = PlayerPedId()
		local vehicle = eventData[2]

		while (DoesEntityExist(vehicle) and GetVehiclePedIsIn(ped) == vehicle) do
			local clampedWheels = Entity(vehicle).state[CLAMPED_WHEELS_STATE_BAG_NAME]
			if (clampedWheels and #clampedWheels > 0) then
				SetVehicleHandbrake(vehicle, true)
			end

			Wait(250)
		end

		handbrakeWorkaroundRunning = false

		LogDebug("Stopped handbrake workaround.")
	end)
end



-- attach clamps to vehicle wheels
function AttachClamps(vehicle, clampedWheels)
	RemoveClamps(vehicle)

	if (clampedWheels == nil or #clampedWheels == 0) then return end

	if (freezeVehicle) then
		FreezeEntityPosition(vehicle, true)
	else
		SetVehicleHandbrake(vehicle, true)
	end

	LoadModel(CLAMP_ANCHOR_MODEL)
	LoadModel(mainClampModel)
	LoadModel(barClampModel)

	attachedClamps[vehicle] = {}

	for i = 1, #clampedWheels do
		LogDebug("Attaching clamp to %s, %s", GetVehicleNumberPlateText(vehicle), clampedWheels[i])

		local wheelRadius, wheelWidth, wheelXOffset = GetVehicleWheelValues(vehicle, clampedWheels[i])
		local xOffset = -wheelWidth * 0.5 - wheelXOffset - 0.03 - 0.02

		local boneIndex = GetEntityBoneIndexByName(vehicle, clampedWheels[i])

		local rotation = GetEntityBoneRotationLocal(vehicle, boneIndex)
		local isLeftSide = IsBoneLeftSideOfVehicle(vehicle, boneIndex)

		local xRotation
		if (rotation.z < -90) then
			xRotation = 180.0 + (isLeftSide and rotation.x or (180.0 - rotation.x))
		else
			xRotation = isLeftSide and -rotation.x or (180.0 + rotation.x)
		end

		local belowVehicle = GetEntityCoords(vehicle) + vector3(0.0, 0.0, -5.0)
		local clampAnchorObject	= CreateObject(CLAMP_ANCHOR_MODEL, belowVehicle.x, belowVehicle.y, belowVehicle.z, false, true)
		SetEntityAlpha(clampAnchorObject, 0)
		SetEntityCollision(clampAnchorObject, false, false)
		local mainClampObject = CreateObject(mainClampModel, belowVehicle.x, belowVehicle.y, belowVehicle.z, false, true)
		local barClampObject = CreateObject(barClampModel, belowVehicle.x, belowVehicle.y, belowVehicle.z, false, true)

		AttachEntityToEntity(
			clampAnchorObject, vehicle, boneIndex, 
			xOffset, 0.0, 0.0, 
			xRotation, 0.0, 0.0, 
			false, false, true, false, 0, true
		)
		AttachEntityToEntity(
			mainClampObject, clampAnchorObject, -1, 
			0.0, wheelRadius - 0.385, 0.0, 
			0.0, 0.0, 0.0, 
			false, false, true, false, 2, true
		)
		AttachEntityToEntity(
			barClampObject, clampAnchorObject, -1, 
			0.0, - (wheelRadius - 0.345), 0.0, 
			0.0, 0.0, 0.0, 
			false, false, true, false, 2, true
		)

		attachedClamps[vehicle][i] = { clampAnchorObject, mainClampObject, barClampObject }
	end
end

-- remove all clamps from vehicle
function RemoveClamps(vehicle)
	if (freezeVehicle) then
		FreezeEntityPosition(vehicle, false)
	else
		SetVehicleHandbrake(vehicle, false)
	end

	if (attachedClamps[vehicle] == nil) then return end

	for i = 1, #attachedClamps[vehicle] do
		LogDebug("Removing clamp from %s, %s", GetVehicleNumberPlateText(vehicle), attachedClamps[vehicle][i])

		if (DoesEntityExist(attachedClamps[vehicle][i][1])) then
			DeleteEntity(attachedClamps[vehicle][i][1])
		end
		if (DoesEntityExist(attachedClamps[vehicle][i][2])) then
			DeleteEntity(attachedClamps[vehicle][i][2])
		end
		if (DoesEntityExist(attachedClamps[vehicle][i][3])) then
			DeleteEntity(attachedClamps[vehicle][i][3])
		end
	end

	attachedClamps[vehicle] = nil
end

AddStateBagChangeHandler(CLAMPED_WHEELS_STATE_BAG_NAME, nil, function(bagName, key, clampedWheels, _unused, replicated)
	if (bagName:find("entity") == nil) then return end

	local networkIdString = bagName:gsub("entity:", "")
	local networkId = tonumber(networkIdString)
	if (not WaitUntilEntityWithNetworkIdExists(networkId, 5000)) then return end

	AttachClamps(NetworkGetEntityFromNetworkId(networkId), clampedWheels)
end)

function StartClampingProcess()
	local vehicle, wheelBone, animOffset, isLeftSide = GetClosestVehicleAndWheelBone(GetEntityCoords(PlayerPedId()))
	if (vehicle == nil or wheelBone == nil) then
		ShowNotification(Localization[Lang].noWheelClose)
		return
	end

	if (not NetworkGetEntityIsNetworked(vehicle) or IsVehicleBlacklisted(vehicle)) then
		ShowNotification(Localization[Lang].vehicleNotEligible)
		return
	end

	local wheelRadius = GetVehicleWheelValues(vehicle, wheelBone)
	if (wheelRadius < minWheelRadius) then
		ShowNotification(Localization[Lang].wheelTooSmall)
		return
	elseif (wheelRadius > maxWheelRadius) then
		ShowNotification(Localization[Lang].wheelTooBig)
		return
	end

	if (IsWheelClamped(vehicle, wheelBone)) then
		ShowNotification(Localization[Lang].alreadyAttached)
		return
	end

	LoadAnimDicts({ "amb@world_human_gardener_plant@male@enter", "amb@world_human_gardener_plant@male@base", "amb@world_human_gardener_plant@male@exit" })

	local ped = PlayerPedId()
	local desiredHeading = GetEntityHeading(vehicle) + (isLeftSide and -90.0 or 90.0)

	TaskGoStraightToCoord(ped, animOffset.x, animOffset.y, animOffset.z, 2.0, 5000, desiredHeading, 0.25)

	Wait(500)

	repeat
		Wait(0)
		local headingDiff = math_abs(desiredHeading - GetEntityPhysicsHeading(ped))
	until ((headingDiff < 5.0 or headingDiff > 355.0) and #(GetEntityCoords(ped) - animOffset) < 1.0)

	TaskPlayAnim(ped, "amb@world_human_gardener_plant@male@enter", "enter", 1.0, 1.0, 2000, 1, 0.0, false, false, false)
	Wait(2000)
	TaskPlayAnim(ped, "amb@world_human_gardener_plant@male@base", "base", 1.0, 1.0, -1, 1, 0.0, false, false, false)
	Wait(5000)

	local status = CB:Trigger("VC:attachClamp", NetworkGetNetworkIdFromEntity(vehicle), wheelBone)
	if (status == StatusCode.Success) then
		ShowNotification(Localization[Lang].attachSuccess)
	elseif (status == StatusCode.Failure) then
		ShowNotification(Localization[Lang].attachFailed)
	elseif (status == StatusCode.MissingItem) then
		ShowNotification(Localization[Lang].missingClampItem)
	end

	TaskPlayAnim(ped, "amb@world_human_gardener_plant@male@exit", "exit", 1.0, 1.0, 2000, 0, 0.0, false, false, false)

	RemoveAnimDicts({ "amb@world_human_gardener_plant@male@enter", "amb@world_human_gardener_plant@male@base", "amb@world_human_gardener_plant@male@exit" })
end
exports("StartClampingProcess", StartClampingProcess)

function StartRemovalProcess()
	local vehicle, wheelBone, animOffset, isLeftSide = GetClosestVehicleAndWheelBone(GetEntityCoords(PlayerPedId()))
	if (vehicle == nil or wheelBone == nil) then
		ShowNotification(Localization[Lang].noWheelClose)
		return
	end

	if (not NetworkGetEntityIsNetworked(vehicle)) then
		ShowNotification(Localization[Lang].removeFailed)
		return
	end

	if (not IsWheelClamped(vehicle, wheelBone)) then
		ShowNotification(Localization[Lang].wheelNotClamped)
		return
	end

	LoadAnimDicts({ "amb@world_human_gardener_plant@male@enter", "amb@world_human_gardener_plant@male@base", "amb@world_human_gardener_plant@male@exit" })

	local ped = PlayerPedId()
	local desiredHeading = GetEntityHeading(vehicle) + (isLeftSide and -90.0 or 90.0)

	TaskGoStraightToCoord(ped, animOffset.x, animOffset.y, animOffset.z, 2.0, 5000, desiredHeading, 0.25)

	Wait(500)

	repeat
		Wait(0)
		local headingDiff = math_abs(desiredHeading - GetEntityPhysicsHeading(ped))
	until ((headingDiff < 5.0 or headingDiff > 355.0) and #(GetEntityCoords(ped) - animOffset) < 1.0)

	TaskPlayAnim(ped, "amb@world_human_gardener_plant@male@enter", "enter", 1.0, 1.0, 2000, 1, 0.0, false, false, false)
	Wait(2000)
	TaskPlayAnim(ped, "amb@world_human_gardener_plant@male@base", "base", 1.0, 1.0, -1, 1, 0.0, false, false, false)
	Wait(5000)

	local state = CB:Trigger("VC:removeClamp", NetworkGetNetworkIdFromEntity(vehicle), wheelBone)
	if (state == StatusCode.Success) then
		ShowNotification(Localization[Lang].removeSuccess)
	elseif (state == StatusCode.Failure) then
		ShowNotification(Localization[Lang].removeFailed)
	elseif (state == StatusCode.MissingItem) then
		ShowNotification(Localization[Lang].missingRemovalItem)
	elseif (state == StatusCode.AddItemFailed) then
		ShowNotification(Localization[Lang].couldNotRetrieveClamp)
	end

	TaskPlayAnim(ped, "amb@world_human_gardener_plant@male@exit", "exit", 1.0, 1.0, 2000, 0, 0.0, false, false, false)

	RemoveAnimDicts({ "amb@world_human_gardener_plant@male@enter", "amb@world_human_gardener_plant@male@base", "amb@world_human_gardener_plant@male@exit" })
end
exports("StartRemovalProcess", StartRemovalProcess)

function StartDestructionProcess()
	local vehicle, wheelBone, animOffset, isLeftSide = GetClosestVehicleAndWheelBone(GetEntityCoords(PlayerPedId()))
	if (vehicle == nil or wheelBone == nil) then
		ShowNotification(Localization[Lang].noWheelClose)
		return
	end

	if (not NetworkGetEntityIsNetworked(vehicle)) then
		ShowNotification(Localization[Lang].destroyFailed)
		return
	end

	if (not IsWheelClamped(vehicle, wheelBone)) then
		ShowNotification(Localization[Lang].wheelNotClamped)
		return
	end

	LoadAnimDicts({ "amb@world_human_gardener_plant@male@enter", "amb@world_human_gardener_plant@male@base", "amb@world_human_gardener_plant@male@exit" })

	local ped = PlayerPedId()
	local desiredHeading = GetEntityHeading(vehicle) + (isLeftSide and -90.0 or 90.0)

	TaskGoStraightToCoord(ped, animOffset.x, animOffset.y, animOffset.z, 2.0, 5000, desiredHeading, 0.25)

	Wait(500)

	repeat
		Wait(0)
		local headingDiff = math_abs(desiredHeading - GetEntityPhysicsHeading(ped))
	until ((headingDiff < 5.0 or headingDiff > 355.0) and #(GetEntityCoords(ped) - animOffset) < 1.0)

	TaskPlayAnim(ped, "amb@world_human_gardener_plant@male@enter", "enter", 1.0, 1.0, 2000, 1, 0.0, false, false, false)
	Wait(2000)
	TaskPlayAnim(ped, "amb@world_human_gardener_plant@male@base", "base", 1.0, 1.0, -1, 1, 0.0, false, false, false)
	Wait(5000)

	local state = CB:Trigger("VC:destroyClamp", NetworkGetNetworkIdFromEntity(vehicle), wheelBone)
	if (state == StatusCode.Success) then
		ShowNotification(Localization[Lang].destroySuccess)
	elseif (state == StatusCode.Failure) then
		ShowNotification(Localization[Lang].destroyFailed)
	elseif (state == StatusCode.MissingItem) then
		ShowNotification(Localization[Lang].missingDestroyItem)
	end

	TaskPlayAnim(ped, "amb@world_human_gardener_plant@male@exit", "exit", 1.0, 1.0, 2000, 0, 0.0, false, false, false)

	RemoveAnimDicts({ "amb@world_human_gardener_plant@male@enter", "amb@world_human_gardener_plant@male@base", "amb@world_human_gardener_plant@male@exit" })
end
exports("StartDestructionProcess", StartDestructionProcess)



function ShowNotification(text, notificationId)
	if (notificationId) then
		RemoveNotification(notificationId)
	end

	SetNotificationTextEntry("STRING")
	AddTextComponentSubstringPlayerName(text)
	return DrawNotification(false, true)
end



RegisterNetEvent("VC:startClampingProcess", function()
	StartClampingProcess()
end)

RegisterNetEvent("VC:startRemovalProcess", function()
	StartRemovalProcess()
end)

RegisterNetEvent("VC:startDestructionProcess", function()
	StartDestructionProcess()
end)



CB:Register("VC:getClosestVehicleWheel", function()
	local vehicle, wheelBone = GetClosestVehicleAndWheelBone(GetEntityCoords(PlayerPedId()))
	return vehicle and NetworkGetNetworkIdFromEntity(vehicle), wheelBone
end)
