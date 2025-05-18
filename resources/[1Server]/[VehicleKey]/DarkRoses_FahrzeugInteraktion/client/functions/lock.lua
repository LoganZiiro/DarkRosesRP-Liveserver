local lockNotif = nil

local LockStatus = {
	Unlocked = 1,
	Locked = 2
}

function ToggleLock(vehicle, lock)
	if (lock == nil) then
		lock = GetVehicleDoorLockStatus(vehicle) == LockStatus.Unlocked
	end

	if (NetworkHasControlOfEntity(vehicle)) then
		ToggleLockOnVehicle(vehicle, lock)
	else
		TriggerServerEvent("VI:toggleLockNet", NetworkGetNetworkIdFromEntity(vehicle), lock)
	end

	-- play sound
	TriggerServerEvent("VI:playDoorLockEffects_sv", NetworkGetNetworkIdFromEntity(vehicle), lock)

	-- play remote animation
	if (not IsPedInAnyVehicle(PlayerPedId(), false)) then
		PlayRemoteAnimation()
	end

	local vehicleName = GetNameFromVehicle(vehicle)

	-- show notification
	if (lockNotif) then
		RemoveNotification(lockNotif)
	end
	lockNotif = Notification(string.format(not lock and Config.Strings.unlockedNotif or Config.Strings.lockedNotif, vehicleName))
end

function ToggleLockOnVehicle(vehicle, lock)
	if (lock) then
		SetVehicleDoorsShut(vehicle, false)
		SetVehicleDoorsLocked(vehicle, LockStatus.Locked)
		PlaySoundFromEntity(-1, "Remote_Control_Close", vehicle, "PI_Menu_Sounds", 1, 0)
	else
		SetVehicleDoorsLocked(vehicle, LockStatus.Unlocked)
		PlaySoundFromEntity(-1, "Remote_Control_Open", vehicle, "PI_Menu_Sounds", 1, 0)
	end
end

function PlayDoorLockEffects(vehicle, lock)
	if (lock) then
		-- close
		PlayVehicleDoorCloseSound(vehicle, 0)

		Citizen.CreateThread(function()
			local _, lightsOn, highbeamsOn = GetVehicleLightsState(vehicle)

			if (lightsOn) then
				SetVehicleLights(vehicle, 1)
				Citizen.Wait(200)
			end

			SetVehicleLights(vehicle, 2)
			Citizen.Wait(500)
			SetVehicleLights(vehicle, 1)

			Citizen.Wait(200)
			SetVehicleLights(vehicle, 0)
		end)
	else
		-- open
		PlayVehicleDoorOpenSound(vehicle, 0)

		Citizen.CreateThread(function()
			local _, lightsOn, highbeamsOn = GetVehicleLightsState(vehicle)

			if (lightsOn) then
				SetVehicleLights(vehicle, 1)
				Citizen.Wait(100)
			end

			SetVehicleLights(vehicle, 2)
			for i = 1, 5 do
				Citizen.Wait(100)
				SetVehicleLights(vehicle, 1)
				Citizen.Wait(100)
				SetVehicleLights(vehicle, 2)
			end

			Citizen.Wait(200)
			SetVehicleLights(vehicle, 0)
		end)
	end
end

RegisterNetEvent("VI:toggleLockOnPlayer")
AddEventHandler("VI:toggleLockOnPlayer", function(vehicleNetId, unlocked)
	local vehicle = NetworkGetEntityFromNetworkId(vehicleNetId)
	if (DoesEntityExist(vehicle) and NetworkHasControlOfEntity(vehicle)) then
		local lockStatus = GetVehicleDoorLockStatus(vehicle)
		ToggleLockOnVehicle(vehicle, unlocked)
	end
end)

RegisterNetEvent("VI:playDoorLockEffects")
AddEventHandler("VI:playDoorLockEffects", function(vehicleNetId, lock)
	local vehicle = NetworkGetEntityFromNetworkId(vehicleNetId)
	if (DoesEntityExist(vehicle)) then
		PlayDoorLockEffects(vehicle, lock)
	end
end)
