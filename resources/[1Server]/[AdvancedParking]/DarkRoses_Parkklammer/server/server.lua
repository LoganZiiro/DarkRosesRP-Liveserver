
-- callbacks for clamping processes
local CB = exports["kimi_callbacks"]

CB:Register("VC:attachClamp", function(playerId, vehicleNetworkId, wheelBone)
	local vehicle = NetworkGetEntityFromNetworkId(vehicleNetworkId)
	if (not DoesEntityExist(vehicle)) then
		return StatusCode.Failure
	end

	if (clampItemName ~= nil and not GetPlayerHasItem(playerId, clampItemName)) then
		return StatusCode.MissingItem
	end

	local success = AttachClamp(vehicle, wheelBone)
	if (success and clampItemName and removeClampItemOnUse) then
		RemovePlayerItem(playerId, clampItemName)
	end

	return success and StatusCode.Success or StatusCode.Failure
end)

CB:Register("VC:removeClamp", function(playerId, vehicleNetworkId, wheelBone)
	local vehicle = NetworkGetEntityFromNetworkId(vehicleNetworkId)
	if (not DoesEntityExist(vehicle)) then
		return StatusCode.Failure
	end

	if (removalToolItemName ~= nil and not GetPlayerHasItem(playerId, removalToolItemName)) then
		return StatusCode.MissingItem
	end

	if (clampItemName ~= nil) then
		local success = AddPlayerItem(playerId, clampItemName, 1)
		if (not success) then
			return StatusCode.AddItemFailed
		end
	end

	return RemoveClamp(vehicle, wheelBone) and StatusCode.Success or StatusCode.Failure
end)

CB:Register("VC:destroyClamp", function(playerId, vehicleNetworkId, wheelBone)
	local vehicle = NetworkGetEntityFromNetworkId(vehicleNetworkId)
	if (not DoesEntityExist(vehicle)) then
		return StatusCode.Failure
	end

	if (destroyItemName ~= nil and not GetPlayerHasItem(playerId, destroyItemName)) then
		return StatusCode.MissingItem
	end

	return RemoveClamp(vehicle, wheelBone) and StatusCode.Success or StatusCode.Failure
end)



-- commands
function OnAttachClampCommand(playerId)
	local vehicleNetworkId, wheelBone = CB:Trigger("VC:getClosestVehicleWheel", playerId)
	if (not vehicleNetworkId or not wheelBone) then
		LogError("Could not find a vehicle or wheel.")
		return
	end

	local vehicle = NetworkGetEntityFromNetworkId(vehicleNetworkId)
	if (not DoesEntityExist(vehicle)) then
		LogError("Could not find a vehicle on server side.")
		return
	end

	if (IsWheelClamped(vehicle, wheelBone)) then
		LogError("This wheel is already clamped.")
		return
	end

	AttachClamp(vehicle, wheelBone)
end

function OnRemoveClampCommand(playerId)
	local vehicleNetworkId, wheelBone = CB:Trigger("VC:getClosestVehicleWheel", playerId)
	if (not vehicleNetworkId or not wheelBone) then
		LogError("Could not find a vehicle or wheel.")
		return
	end

	local vehicle = NetworkGetEntityFromNetworkId(vehicleNetworkId)
	if (not DoesEntityExist(vehicle)) then
		LogError("Could not find a vehicle on server side.")
		return
	end

	if (not IsWheelClamped(vehicle, wheelBone)) then
		LogError("This wheel is not clamped.")
		return
	end

	RemoveClamp(vehicle, wheelBone)
end
