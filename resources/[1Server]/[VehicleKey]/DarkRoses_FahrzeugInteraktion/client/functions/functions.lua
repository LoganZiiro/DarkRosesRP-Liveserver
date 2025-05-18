
local CB = exports["kimi_callbacks"]

-- play animation with remote control
local keyPropHash = `lr_prop_carkey_fob`
function PlayRemoteAnimation()
	Citizen.CreateThread(function()
		RequestModel(keyPropHash)
		RequestAnimDict("anim@mp_player_intmenu@key_fob@")
		while (not HasModelLoaded(keyPropHash) and not HasAnimDictLoaded("anim@mp_player_intmenu@key_fob@")) do
			Citizen.Wait(0)
		end

		local playerPed = PlayerPedId()
		local playerPos = GetEntityCoords(playerPed)

		local keyObj = CreateObjectNoOffset(keyPropHash, playerPos.x, playerPos.y, playerPos.z, true, true, false)
		SetModelAsNoLongerNeeded(keyPropHash)

		SetEntityCollision(keyObj, false, false)

		local boneIndex = GetEntityBoneIndexByName(playerPed, "IK_R_Hand")
		local offset = vector3(0.08, 0.025, -0.01)
		local rotOffset = vector3(0, 70, 140)
		AttachEntityToEntity(keyObj, playerPed, boneIndex, offset.x, offset.y, offset.z, rotOffset.x, rotOffset.y, rotOffset.z, false, false, true, false, 2, true)

		TaskPlayAnim(playerPed, "anim@mp_player_intmenu@key_fob@", "fob_click_fp", 8.0, 8.0, -1, 48, 1, false, false, false)
		RemoveAnimDict("anim@mp_player_intmenu@key_fob@")

		Citizen.Wait(1500)

		DeleteEntity(keyObj)
	end)
end



-- displays a notification and returns its handle
function Notification(text)
	SetNotificationTextEntry('STRING')
	AddTextComponentSubstringPlayerName(text)
	return DrawNotification(false, true)
end

-- displays helptext in the upper left corner
function ShowHelpText(text)
	BeginTextCommandDisplayHelp('STRING')
	AddTextComponentSubstringPlayerName(text)
	EndTextCommandDisplayHelp(0, false, true, -1)
end

-- checks if the group is allowed
function HasPermissions(group, permissionLevel)
	local perm = true

	if (Config.useESX or Config.useQB) then
		perm = false

		for i, gr in ipairs(Config.allowedGroups) do
			if (group == gr) then
				return true
			end
		end
	end

	return perm
end

function AddRadioChannels()
	local gameBuild = CB:Trigger("VI:checkGameBuild")
	if (gameBuild >= 2189) then
		table.insert(radioStations, {
			name = "RADIO_34_DLC_HEI4_KULT",
			label = "Kult FM"
		})
		table.insert(radioStations, {
			name = "RADIO_35_DLC_HEI4_MLR",
			label = "The Music Locker"
		})
	end
end

local tryingToEnter = false
function KeepEngineOff(ped)
	-- check if player is trying to enter a vehicle
	if (not tryingToEnter and GetVehiclePedIsTryingToEnter(ped) ~= 0) then
		tryingToEnter = true

		-- keep the engine off when entering a vehicle
		local veh = GetVehiclePedIsTryingToEnter(ped)
		local engineOnOff = nil

		-- turn on DisableStartEngine
		SetPedConfigFlag(ped, 429, 1)

		if (IsAnyPedInVehicle(veh)) then
			engineOnOff = GetIsVehicleEngineRunning(veh)
		else
			UseNPCForFunction(veh, function()
				engineOnOff = GetIsVehicleEngineRunning(veh)
			end)
		end

		if (not engineOnOff) then
			SetVehicleEngineOn(veh, false, false, true)
			SetVehicleNeedsToBeHotwired(veh, false)
		end
	elseif (tryingToEnter and GetVehiclePedIsTryingToEnter(ped) == 0) then
		tryingToEnter = false
	end
end

local engineState = false
function KeepEngineOn(ped, vehicle)
	if (not GetIsTaskActive(ped, 2)) then
		engineState = GetIsVehicleEngineRunning(vehicle)
	else
		if (DoesEntityExist(vehicle) and engineState) then
			SetVehicleEngineOn(vehicle, true, true, true)
		end

		engineState = false
	end
end

function ControlIndicators(vehicle)
	-- left
	if (IsControlJustReleased(0, Config.Controls.LeftIndicator)) then
		ToggleIndicator(vehicle, 0)
	end
	-- right
	if (IsControlJustReleased(0, Config.Controls.RightIndicator)) then
		ToggleIndicator(vehicle, 1)
	end
end

function PreventExitingVehicle()
	DisableControlAction(0, 23, true)
	DisableControlAction(0, 75, true)
end

function PreventUsingAirControls()
	DisableControlAction(0, 59)
	DisableControlAction(0, 60)
end

function PreventRollingVehicle(vehicle)
	local rotation = GetEntityRotation(vehicle)

	if (rotation.x > 75.0 or rotation.x < -75.0 or rotation.y > 75.0 or rotation.y < -75.0) then
		DisableControlAction(0, 59)
		DisableControlAction(0, 60)
	end
end

function LockClosestVehicle(position)
	local veh = GetClosestVehicle(position, 15.0)
	if (veh == nil) then return	end

	local isVehicleOwned, _, isKeyOwned = CB:Trigger("VI:getOwnerAndGroup", GetVehicleNumberPlateText(veh), GetEntityModel(veh))
	if (isVehicleOwned or isKeyOwned) then
		ToggleLock(veh, GetVehicleDoorLockStatus(veh) ~= 2)
	end
end

local flippedVehicles = {}
local vehicleOnRoof = nil
local lastVehicleOnRoofNetId = nil
local isFlipping = false

function FlipVehicle(ped)
	if (not isFlipping and DoesEntityExist(vehicleOnRoof) and IsControlJustPressed(0, Config.Controls.FlipVehicle)) then
		if (not HasAnimDictLoaded("missbigscore2aig_5")) then
			RequestAnimDict("missbigscore2aig_5")
			while (not HasAnimDictLoaded("missbigscore2aig_5")) do
				Citizen.Wait(0)
			end
		end
		TaskPlayAnim(ped, "missbigscore2aig_5", "push_trolly_walk", 8.0, 8.0, -1, 49, 1, false, false, false)
		RemoveAnimDict("missbigscore2aig_5")

		local dir = GetEntityForwardVector(ped)

		local offset = norm(GetOffsetFromEntityGivenWorldCoords(vehicleOnRoof, GetEntityCoords(ped)))
		local vehicleNetId = NetworkGetNetworkIdFromEntity(vehicleOnRoof)
		lastVehicleOnRoofNetId = vehicleNetId
		isFlipping = true
		TriggerServerEvent("VI:flipVehicleStart", vehicleNetId, vector2(offset.x, offset.y))
	elseif (isFlipping and (not DoesEntityExist(vehicleOnRoof) or IsControlJustReleased(0, Config.Controls.FlipVehicle))) then
		isFlipping = false
		StopAnimTask(ped, "missbigscore2aig_5", "push_trolly_walk", 2.0)
		TriggerServerEvent("VI:flipVehicleStop", lastVehicleOnRoofNetId)
	end

	if (isFlipping) then
		local dir = GetEntityCoords(vehicleOnRoof) - GetEntityCoords(ped)
		local heading = GetHeadingFromVector_2d(dir.x, dir.y)
		SetEntityHeading(ped, heading)
	end

	if (isFlipping or DoesEntityExist(vehicleOnRoof)) then
		ShowHelpText(Config.Strings.flipVehicle)
	end
end

function GetVehicleForFlipping(ped)
	local closestVehicle = GetClosestVehicle(GetEntityCoords(ped), 5.0)
	if (DoesEntityExist(closestVehicle)) then
		local rotation = GetEntityRotation(closestVehicle)

		if (rotation.x > 70.0 or rotation.x < -70.0 or rotation.y > 70.0 or rotation.y < -70.0) then
			vehicleOnRoof = closestVehicle
		else
			vehicleOnRoof = nil
		end
	else
		vehicleOnRoof = nil
	end
end

function PreventAutoShuffle(ped, vehicle)
	if (GetIsTaskActive(ped, 165) and GetSeatPedIsTryingToEnter(ped) == -1 and GetPedConfigFlag(ped, 184, 1)) then
		SetPedIntoVehicle(ped, vehicle, 0)
		SetVehicleCloseDoorDeferedAction(vehicle, 0)
	end
end

local shuffleTimer = 0
local isShuffling = false
function ShuffleToFreeSeat()
	if (IsControlPressed(0, Config.Controls.Shuffle) and not isShuffling) then
		shuffleTimer = shuffleTimer + 1

		if (shuffleTimer > 1) then
			shuffleTimer = 0
			ShuffleSeat()

			isShuffling = true
			Citizen.CreateThread(function()
				Citizen.Wait(2000)
				isShuffling = false
			end)
		end
	else
		shuffleTimer = 0
	end
end

function RestoreVehicle(vehicle)
	-- fix
	SetVehicleFixed(vehicle)
	SetVehicleUndriveable(vehicle, false)
	if (GetResourceState("VehicleDeformation") == "started" and NetworkGetEntityIsNetworked(vehicle)) then
		exports["VehicleDeformation"]:FixVehicleDeformation(vehicle)
	else
		SetVehicleDeformationFixed(vehicle)
	end

	-- dirt level
	SetVehicleDirtLevel(vehicle, 0.0)

	-- fuel level
	if (GetResourceState("DarkRoses_Tankstelle") == "started") then
		exports["DarkRoses_Tankstelle"]:SetFuel(vehicle, 100.0)
	else
		SetVehicleFuelLevel(vehicle, 65.0)
	end
end

function SetVehicleOnWheels(vehicle)
	SetVehicleOnGroundProperly(vehicle)
end
