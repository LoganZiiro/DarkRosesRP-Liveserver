
keymakerPeds = {}

CreateThread(function()
	AddTextEntry("VKC_KEYMAKER", "~a~")

	for i = 1, #Keymakers do
		RequestModel(Keymakers[i].model)
		while (not HasModelLoaded(Keymakers[i].model)) do
			Wait(0)
		end
		local ped = CreatePed(0, Keymakers[i].model, Keymakers[i].position, Keymakers[i].heading, false, true)

		SetBlockingOfNonTemporaryEvents(ped, true)
		FreezeEntityPosition(ped, true)
		SetEntityInvincible(ped, true)

		keymakerPeds[#keymakerPeds + 1] = ped

		local blip = AddBlipForCoord(Keymakers[i].position)
		SetBlipSprite(blip, 134)
		SetBlipColour(blip, 0)
		SetBlipScale(blip, 1.0)
		SetBlipDisplay(blip, 2)
		SetBlipAsShortRange(blip, true)

		BeginTextCommandSetBlipName("VKC_KEYMAKER")
		AddTextComponentSubstringPlayerName(Localization[Lang].keymaker)
		EndTextCommandSetBlipName(blip)
	end
end)



-- light pattern and door sound
local function PlayDoorLockEffects(vehicle, lock)
	local _, lightsOn = GetVehicleLightsState(vehicle)

	if (lock) then
		PlayVehicleDoorCloseSound(vehicle, 0)

		CreateThread(function()
			if (lightsOn) then
				SetVehicleLights(vehicle, 1)
				Wait(200)
			end

			SetVehicleLights(vehicle, 2)
			Wait(500)
			SetVehicleLights(vehicle, 1)
			Wait(200)
			SetVehicleLights(vehicle, 0)
		end)
	else
		PlayVehicleDoorOpenSound(vehicle, 0)

		CreateThread(function()
			if (lightsOn) then
				SetVehicleLights(vehicle, 1)
				Wait(100)
			end

			SetVehicleLights(vehicle, 2)
			for i = 1, 5 do
				Wait(100)
				SetVehicleLights(vehicle, 1)
				Wait(100)
				SetVehicleLights(vehicle, 2)
			end

			Wait(200)
			SetVehicleLights(vehicle, 0)
		end)
	end
end

-- play lock animation
local REMOTE_PROP_HASH <const>	= `lr_prop_carkey_fob`
local REMOTE_ANIM_DICT <const>	= "anim@mp_player_intmenu@key_fob@"
local REMOTE_ANIM <const>		= "fob_click_fp"
local REMOTE_HAND_BONE <const>	= "IK_R_Hand"
local REMOTE_OFFSET <const>		= vector3(0.08, 0.025, -0.01)
local REMOTE_ROT_OFFSET <const>	= vector3(0, 70, 140)
local function PlayRemoteAnimation()
	CreateThread(function()
		if (not HasModelLoaded(REMOTE_PROP_HASH)) then RequestModel(REMOTE_PROP_HASH) end
		if (not HasAnimDictLoaded(REMOTE_ANIM_DICT)) then RequestAnimDict(REMOTE_ANIM_DICT) end
		while (not HasModelLoaded(REMOTE_PROP_HASH) and not HasAnimDictLoaded(REMOTE_ANIM_DICT)) do Wait(0) end

		local playerPed = PlayerPedId()

		local keyObj = CreateObjectNoOffset(REMOTE_PROP_HASH, GetEntityCoords(playerPed), true, true, false)
		SetEntityCollision(keyObj, false, false)
		SetModelAsNoLongerNeeded(REMOTE_PROP_HASH)

		AttachEntityToEntity(keyObj, playerPed, GetEntityBoneIndexByName(playerPed, REMOTE_HAND_BONE), REMOTE_OFFSET, REMOTE_ROT_OFFSET, false, false, true, false, 2, true)

		TaskPlayAnim(playerPed, REMOTE_ANIM_DICT, REMOTE_ANIM, 8.0, 8.0, -1, 48, 1, false, false, false)
		RemoveAnimDict(REMOTE_ANIM_DICT)

		Wait(1500)

		if (DoesEntityExist(keyObj)) then
			DeleteEntity(keyObj)
		end
	end)
end

-- closes all vehicle doors one by one only if they are open (prevents "car wobble")
function CloseAllVehicleDoors(vehicle)
	for doorIndex = 0, 7 do
		if (DoesVehicleHaveDoor(vehicle, doorIndex) and GetVehicleDoorAngleRatio(vehicle, doorIndex) > 0) then
			SetVehicleDoorShut(vehicle, doorIndex, false)
		end
	end
end

-- displays a notification and returns its handle
function ShowNotification(text)
	SetNotificationTextEntry("STRING")
	AddTextComponentSubstringPlayerName(text)
	return DrawNotification(false, true)
end

-- show text in upper left corner
function ShowHelpText(text)
	BeginTextCommandDisplayHelp("STRING")
	AddTextComponentSubstringPlayerName(text)
	EndTextCommandDisplayHelp(0, false, true, -1)
end

-- check if an entity is a keymaker ped
function IsEntityAKeymaker(entity)
	for i = 1, #keymakerPeds do
		if (entity == keymakerPeds[i]) then
			return true
		end
	end

	return false
end



if (Controls.Lock) then
	RegisterCommand("+vehiclelock", function()
		TriggerServerEvent("VKC:toggleLock")
	end, false)
	RegisterCommand("-vehiclelock", function() end, false)

	RegisterKeyMapping("+vehiclelock", Controls.Lock.description, Controls.Lock.inputType, Controls.Lock.key)
	if (Controls.Lock.altInputType and Controls.Lock.altKey) then
		RegisterKeyMapping("~!+vehiclelock", Controls.Lock.description, Controls.Lock.altInputType, Controls.Lock.altKey)
	end
end

if (useNativeUI) then
	distanceToKeymaker = 10000.0

	if (Controls.Menu) then
		RegisterCommand("+openmenu", function()
			OpenInventoryMenu()
		end, false)
		RegisterCommand("-openmenu", function() end, false)
		RegisterKeyMapping("+openmenu", Controls.Menu.description, Controls.Menu.inputType, Controls.Menu.key)
		if (Controls.Menu.altInputType and Controls.Menu.altKey) then
			RegisterKeyMapping("~!+openmenu", Controls.Menu.description, Controls.Menu.altInputType, Controls.Menu.altKey)
		end
	end

	if (Controls.Interact and not useOxTarget) then
		RegisterCommand("+interact", function()
			if (distanceToKeymaker > 4.0) then return end

			OpenKeymakerMenu()
		end, false)
		RegisterCommand("-interact", function() end, false)
		RegisterKeyMapping("+interact", Controls.Interact.description, Controls.Interact.inputType, Controls.Interact.key)
		if (Controls.Interact.altInputType and Controls.Interact.altKey) then
			RegisterKeyMapping("~!+interact", Controls.Interact.description, Controls.Interact.altInputType, Controls.Interact.altKey)
		end
	end

	if (#Keymakers > 0) then
		CreateThread(function()
			while (true) do
				distanceToKeymaker = 5000.0

				local pos = GetEntityCoords(PlayerPedId())
				for i = 1, #Keymakers do
					local tempDist = #(pos - Keymakers[i].position)
					if (tempDist < distanceToKeymaker) then
						distanceToKeymaker = tempDist
					end
				end

				-- Only show help text if not using ox_target
				if (not useOxTarget and distanceToKeymaker < 4.0 and not menuPoolNativeUI:IsAnyMenuOpen()) then
					ShowHelpText(Localization[Lang].helpText)
				end

				Wait(distanceToKeymaker - 2)
			end
		end)
	end

	if (keyMenuCommand) then
		RegisterCommand(keyMenuCommand, function(source, args, raw)
			OpenInventoryMenu()
		end, false)
	end
end

local lockNotif = nil
RegisterNetEvent("VKC:lockNotifAndAnim", function(networkId, lock)
	local vehicle = NetworkGetEntityFromNetworkId(networkId)
	if (not DoesEntityExist(vehicle)) then return end

	if (lockNotif) then
		RemoveNotification(lockNotif)
	end
	lockNotif = ShowNotification((lock and Localization[Lang].lockNotif or Localization[Lang].unlockNotif):format(GetNameFromVehicle(vehicle)))

	if (not IsPedInAnyVehicle(PlayerPedId())) then
		PlayRemoteAnimation()
	end
end)

RegisterNetEvent("VKC:closeDoors", function(vehicleNetId, lock)
	if (not NetworkDoesEntityExistWithNetworkId(vehicleNetId)) then return end

	local vehicle = NetworkGetEntityFromNetworkId(vehicleNetId)
	if (not DoesEntityExist(vehicle) or not NetworkHasControlOfEntity(vehicle)) then return end

	if (lock) then
		CloseAllVehicleDoors(vehicle)
		PlaySoundFromEntity(-1, "Remote_Control_Close", vehicle, "PI_Menu_Sounds", 1, 0)
	else
		PlaySoundFromEntity(-1, "Remote_Control_Open", vehicle, "PI_Menu_Sounds", 1, 0)
	end
end)

RegisterNetEvent("VKC:playDoorLockEffects", function(vehicleNetId, lock)
	if (not NetworkDoesEntityExistWithNetworkId(vehicleNetId)) then return end

	local vehicle = NetworkGetEntityFromNetworkId(vehicleNetId)
	if (not DoesEntityExist(vehicle)) then return end

	PlayDoorLockEffects(vehicle, lock)
end)



RegisterNetEvent("VKC:giveKeyNotif", function(plate)
	ShowNotification(Localization[Lang].giveSuccessPly:format(plate))
end)

RegisterNetEvent("VKC:giveVehicleNotif", function(plate)
	ShowNotification(Localization[Lang].giveMasterSuccessPly:format(plate))
end)



-- exports
local CB = exports["kimi_callbacks"]

function IsVehicleOwner(vehicle)
	assert(DoesEntityExist(vehicle), "Parameter \"vehicle\" was nil or vehicle does not exist!")

	return CB:Trigger("VKC:isVehicleOwner", GetVehicleNumberPlateText(vehicle))
end
exports("IsVehicleOwner", IsVehicleOwner)

function IsKeyOwner(vehicle)
	assert(DoesEntityExist(vehicle), "Parameter \"vehicle\" was nil or vehicle does not exist!")

	return CB:Trigger("VKC:isKeyOwner", GetVehicleNumberPlateText(vehicle), GetEntityModel(vehicle))
end
exports("IsKeyOwner", IsKeyOwner)

function IsVehicleOrKeyOwner(vehicle)
	assert(DoesEntityExist(vehicle), "Parameter \"vehicle\" was nil or vehicle does not exist!")

	return CB:Trigger("VKC:isVehicleOrKeyOwner", GetVehicleNumberPlateText(vehicle), GetEntityModel(vehicle))
end
exports("IsVehicleOrKeyOwner", IsVehicleOrKeyOwner)

function GetPlayerVehicles()
	return CB:Trigger("VKC:getPlayerVehicles")
end
exports("GetPlayerVehicles", GetPlayerVehicles)

function GetPlayerKeys()
	return CB:Trigger("VKC:getPlayerKeys")
end
exports("GetPlayerKeys", GetPlayerKeys)

function GetPlayerVehiclesAndKeys()
	return CB:Trigger("VKC:getPlayerVehiclesAndKeys")
end
exports("GetPlayerVehiclesAndKeys", GetPlayerVehiclesAndKeys)

function GetPlayerVehiclesAndKeyCount()
	return CB:Trigger("VKC:getPlayerVehiclesAndKeyCount")
end
exports("GetPlayerVehiclesAndKeyCount", GetPlayerVehiclesAndKeyCount)

function GetPlayerTempKeys()
	return CB:Trigger("VKC:getPlayerTempKeys")
end
exports("GetPlayerTempKeys", GetPlayerTempKeys)

exports("ToggleLock", function()
	TriggerServerEvent("VKC:toggleLock")
end)
