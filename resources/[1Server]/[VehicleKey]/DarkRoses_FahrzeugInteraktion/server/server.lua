
local CB = exports["kimi_callbacks"]

ESX = nil
if (Config.useESX) then
	TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
end
QBCore = nil
if (Config.useQB) then
	QBCore = exports['qb-core']:GetCoreObject()
end

-- get ownership and group of player
CB:Register("VI:getOwnerAndGroup", function(playerId, plate, model)
	local isOwner = true
	local group = ""
	local isKeyOwner = false
	if (Config.useESX or Config.useQB) then
		isOwner = IsOwnerOfVehicle(playerId, plate)
		group = GetPlayerGroupName(playerId)

		if (GetResourceState("VehicleKeyChain") == "started") then
			isKeyOwner = exports["VehicleKeyChain"]:IsKeyOwner(playerId, plate, model)
		end
	end

	return isOwner, group, isKeyOwner
end)

-- get vehicle ownership
function IsOwnerOfVehicle(playerServerId, plate)
	if (Config.useESX) then
		local playerData = ESX.GetPlayerFromId(playerServerId)
		if (playerData) then
			local results = MySQL.Sync.fetchScalar("SELECT COUNT(plate) FROM owned_vehicles WHERE (plate = @plate OR plate = @trimmedPlate) AND owner = @identifier", {
				['@plate']			= plate,
				['@trimmedPlate']	= plate:gsub("^%s*(.-)%s*$", "%1"),
				['@identifier']		= playerData.identifier
			})
			return results > 0
		end
	elseif (Config.useQB) then
		local player = QBCore.Functions.GetPlayer(playerServerId)
		if (player) then
			local results = MySQL.Sync.fetchScalar("SELECT COUNT(plate) FROM player_vehicles WHERE (plate = @plate OR plate = @trimmedPlate) AND citizenid = @citizenid", {
				['@plate']			= plate,
				['@trimmedPlate']	= plate:gsub("^%s*(.-)%s*$", "%1"),
				['@citizenid']		= player.PlayerData.citizenid
			})
			return results > 0
		end
	end

	return false
end

-- get group from playerId
function GetPlayerGroupName(playerServerId)
	if (Config.useESX) then
		local playerData = ESX.GetPlayerFromId(playerServerId)
		local group = playerData.getGroup()

		-- getGroup sometimes takes time??? prevent errors through waiting
		while (group == nil) do
			Citizen.Wait(0)
		end

		return group
	elseif (Config.useQB) then
		return QBCore.Functions.GetPermission(playerServerId)
	end

	return ""
end
