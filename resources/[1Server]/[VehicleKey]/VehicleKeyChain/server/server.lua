
local ESX, QB
local VEHICLE_TABLE_NAME, OWNER_COLUMN_NAME
if (GetResourceState("es_extended") == "started") then
	if (exports["es_extended"] and exports["es_extended"].getSharedObject) then
		ESX = exports["es_extended"]:getSharedObject()
	else
		TriggerEvent("esx:getSharedObject", function(obj) ESX = obj end)
	end

	VEHICLE_TABLE_NAME	= "owned_vehicles"
	OWNER_COLUMN_NAME	= "owner"
elseif (GetResourceState("qb-core") == "started") then
	QB = exports["qb-core"]:GetCoreObject()

	VEHICLE_TABLE_NAME	= "player_vehicles"
	OWNER_COLUMN_NAME	= "citizenid"
else
	LogError("Could not find es_extended or qb-core.")
	return
end

local CB = exports["kimi_callbacks"]

local LockStatus = {
	Unlocked = 1,
	Locked = 2
}

local tempKeys = {}

local lockCooldown = {}
function ToggleLockOnClosestVehicle(playerId)
	if (playerId == nil) then return end

	-- prevent spamming
	if (lockCooldown[playerId]) then return	end
	lockCooldown[playerId] = true
	CreateThread(function()
		Wait(1000)
		lockCooldown[playerId] = nil
	end)

	local ped = GetPlayerPed(playerId)
	local position = GetEntityCoords(ped)

	local vehicle = GetClosestVehicle(position, lockDistance, GetAllOwnedVehiclesInRadius(playerId, position, lockDistance))
	if (not vehicle) then return end

	local lock = GetVehicleDoorLockStatus(vehicle) ~= LockStatus.Locked
	SetVehicleDoorsLocked(vehicle, lock and LockStatus.Locked or LockStatus.Unlocked)

	local networkId = NetworkGetNetworkIdFromEntity(vehicle)
	TriggerClientEvent("VKC:lockNotifAndAnim", playerId, networkId, lock)
	TriggerClientEvent("VKC:closeDoors", NetworkGetEntityOwner(vehicle), networkId, lock)
	TriggerClientEvent("VKC:playDoorLockEffects", -1, networkId, lock)
end

RegisterNetEvent("VKC:toggleLock", function()
	ToggleLockOnClosestVehicle(source)
end, false)

--if (lockCommand) then
--	RegisterCommand(lockCommand, function(source, args, raw)
--		ToggleLockOnClosestVehicle(source)
--	end, false)
--end

-- get player identifier
local function GetIdentifier(playerId)
	if (ESX) then
		local playerData = ESX.GetPlayerFromId(playerId)
		assert(playerData ~= nil, "\"playerData\" was nil for id " .. tostring(playerId))

		return playerData.identifier
	elseif (QB) then
		local player = QB.Functions.GetPlayer(playerId)
		assert(player and player.PlayerData, "\"playerData\" was nil for id " .. tostring(playerId))

		return player.PlayerData.citizenid
	end
end

function GetPlayerVehiclesAndKeyCount(playerId)
	local result = {}

	if (ESX) then
		local rows = MySQL.Sync.fetchAll(
			[[SELECT `owned_vehicles`.`plate`, `owned_vehicles`.`vehicle`, `vehicle_keys`.`count`
				FROM `owned_vehicles` LEFT JOIN `vehicle_keys`
				ON `owned_vehicles`.`plate` = `vehicle_keys`.`plate` AND `owned_vehicles`.`owner` = `vehicle_keys`.`owner`
				WHERE `owned_vehicles`.`owner` = @owner;]],
			{
				["@owner"] = GetIdentifier(playerId)
			}
		)

		for i = 1, #rows do
			result[i] = {}
			result[i][1] = rows[i].plate
			result[i][2] = json.decode(rows[i].vehicle).model
			result[i][3] = rows[i].count or 0
		end
	elseif (QB) then
		local rows = MySQL.Sync.fetchAll(
			[[SELECT `player_vehicles`.`plate`, `player_vehicles`.`hash`, `vehicle_keys`.`count`
				FROM `player_vehicles` LEFT JOIN `vehicle_keys`
				ON `player_vehicles`.`plate` = `vehicle_keys`.`plate` AND `player_vehicles`.`citizenid` = `vehicle_keys`.`owner`
				WHERE `player_vehicles`.`citizenid` = @owner;]],
			{
				["@owner"] = GetIdentifier(playerId)
			}
		)

		for i = 1, #rows do
			result[i] = {}
			result[i][1] = rows[i].plate
			result[i][2] = tonumber(rows[i].hash)
			result[i][3] = rows[i].count or 0
		end
	end

	return result
end
CB:Register("VKC:getPlayerVehiclesAndKeyCount", GetPlayerVehiclesAndKeyCount)
exports("GetPlayerVehiclesAndKeyCount", GetPlayerVehiclesAndKeyCount)

function GetPlayerVehicles(playerId)
	local result = {}

	if (ESX) then
		local rows = MySQL.Sync.fetchAll(
			[[SELECT `plate`, `vehicle`
				FROM `owned_vehicles`
				WHERE `owned_vehicles`.`owner` = @owner;]],
			{
				["@owner"] = GetIdentifier(playerId)
			}
		)

		for i = 1, #rows do
			result[i] = {}
			result[i][1] = rows[i].plate
			result[i][2] = json.decode(rows[i].vehicle).model
		end
	else
		local rows = MySQL.Sync.fetchAll(
			[[SELECT `plate`, `hash`
				FROM `player_vehicles`
				WHERE `player_vehicles`.`citizenid` = @owner;]],
			{
				["@owner"] = GetIdentifier(playerId)
			}
		)

		for i = 1, #rows do
			result[i] = {}
			result[i][1] = rows[i].plate
			result[i][2] = tonumber(rows[i].hash)
		end
	end

	return result
end
CB:Register("VKC:getPlayerVehicles", GetPlayerVehicles)
exports("GetPlayerVehicles", GetPlayerVehicles)

function GetPlayerKeys(playerId)
	local result = {}

	if (ESX) then
		local rows = MySQL.Sync.fetchAll(
			[[SELECT `vehicle_keys`.`plate`, `vehicle_keys`.`count`, `owned_vehicles`.`vehicle`
				FROM `vehicle_keys` INNER JOIN `owned_vehicles`
				ON `vehicle_keys`.`plate` = `owned_vehicles`.`plate`
				WHERE `vehicle_keys`.`owner` = @owner;]],
			{
				["@owner"] = GetIdentifier(playerId)
			}
		)

		for i = 1, #rows do
			result[i] = {}
			result[i][1] = rows[i].plate
			result[i][2] = json.decode(rows[i].vehicle).model
			result[i][3] = rows[i].count
		end
	else
		local rows = MySQL.Sync.fetchAll(
			[[SELECT `vehicle_keys`.`plate`, `vehicle_keys`.`count`, `player_vehicles`.`hash`
				FROM `vehicle_keys` INNER JOIN `player_vehicles`
				ON `vehicle_keys`.`plate` = `player_vehicles`.`plate`
				WHERE `vehicle_keys`.`owner` = @owner;]],
			{
				["@owner"] = GetIdentifier(playerId)
			}
		)

		for i = 1, #rows do
			result[i] = {}
			result[i][1] = rows[i].plate
			result[i][2] = tonumber(rows[i].hash)
			result[i][3] = rows[i].count
		end
	end

	return result
end
CB:Register("VKC:getPlayerKeys", GetPlayerKeys)
exports("GetPlayerKeys", GetPlayerKeys)

function GetPlayerTempKeys(playerId)
	local identifier = GetIdentifier(playerId)

	return tempKeys[identifier]
end
CB:Register("VKC:getPlayerTempKeys", GetPlayerTempKeys)
exports("GetPlayerTempKeys", GetPlayerTempKeys)

function GetPlayerVehiclesAndKeys(playerId)
	local vehicleData, keyData

	CreateThread(function()
		vehicleData = GetPlayerVehicles(playerId)
	end)
	CreateThread(function()
		keyData = GetPlayerKeys(playerId)
	end)
	while (keyData == nil or vehicleData == nil) do
		Wait(0)
	end

	return vehicleData, keyData
end
CB:Register("VKC:getPlayerVehiclesAndKeys", GetPlayerVehiclesAndKeys)
exports("GetPlayerVehiclesAndKeys", GetPlayerVehiclesAndKeys)



-- auto-add table if not exists
MySQL.ready(function()
	if (DoesTableExist("vehicle_keys")) then return end

	if (ESX) then
		local users_identifier = GetColumnData("users", "identifier")
		local owned_vehicles_plate = GetColumnData("owned_vehicles", "plate")

		MySQL.Async.execute(
			([[CREATE TABLE IF NOT EXISTS `vehicle_keys` (
				`owner` %s CHARACTER SET %s NOT NULL COLLATE %s,
				`plate` %s CHARACTER SET %s NOT NULL COLLATE %s,
				`count` smallint(6) unsigned NOT NULL,
				KEY `owner` (`owner`),
				KEY `plate` (`plate`),
				CONSTRAINT `FK_owned_vehicles_plate` FOREIGN KEY (`plate`)
					REFERENCES `owned_vehicles` (`plate`)
					ON DELETE CASCADE ON UPDATE CASCADE,
				CONSTRAINT `FK_users_identifier` FOREIGN KEY (`owner`)
					REFERENCES `users` (`identifier`)
					ON DELETE CASCADE ON UPDATE CASCADE
			);]]):format(
				users_identifier.colType, users_identifier.charSet, users_identifier.collation, 
				owned_vehicles_plate.colType, owned_vehicles_plate.charSet, owned_vehicles_plate.collation
			)
		)
	elseif (QB) then
		local players_citizenid = GetColumnData("players", "citizenid")
		local player_vehicles_plate = GetColumnData("player_vehicles", "plate")

		MySQL.Async.execute(
			([[CREATE TABLE IF NOT EXISTS `vehicle_keys` (
				`owner` %s CHARACTER SET %s NOT NULL COLLATE %s,
				`plate` %s CHARACTER SET %s NOT NULL COLLATE %s,
				`count` smallint(6) unsigned NOT NULL,
				KEY `owner` (`owner`),
				KEY `plate` (`plate`),
				CONSTRAINT `FK_player_vehicles_plate` FOREIGN KEY (`plate`)
					REFERENCES `player_vehicles` (`plate`)
					ON DELETE CASCADE ON UPDATE CASCADE,
				CONSTRAINT `FK_players_citizenid` FOREIGN KEY (`owner`)
					REFERENCES `players` (`citizenid`)
					ON DELETE CASCADE ON UPDATE CASCADE
			);]]):format(
				players_citizenid.colType, players_citizenid.charSet, players_citizenid.collation, 
				player_vehicles_plate.colType, player_vehicles_plate.charSet, player_vehicles_plate.collation
			)
		)
	end
end)



-- normal keys
function AddKey(playerId, plate, count)
	assert(playerId ~= nil and type(playerId) == "number", "Parameter \"playerId\" must be a number!")

	return AddKeyUsingIdentifier(GetIdentifier(playerId), plate, count)
end
exports("AddKey", AddKey)

function AddKeyUsingIdentifier(identifier, plate, count)
	assert(identifier ~= nil and type(identifier) == "string", "Parameter \"identifier\" must be a string!")
	assert(plate ~= nil and type(plate) == "string", "Parameter \"plate\" must be a string!")
	assert(count ~= nil and type(count) == "number" and count > 0, "Parameter \"count\" must be a positive number!")

	LogDebug("Trying to add %s key(s) for player with identifier \"%s\" with plate \"%s\".", count, identifier, plate)

	plate = plate:upper()
	local trimmedPlate = Trim(plate)

	local rows = MySQL.Sync.execute(
		[[UPDATE `vehicle_keys`
			SET `count` = `count` + @count
			WHERE `owner` = @owner AND (`plate` = @plate OR `plate` = @trimmedPlate);]],
		{
			["@owner"]			= identifier,
			["@plate"]			= plate,
			["@trimmedPlate"]	= trimmedPlate,
			["@count"]			= count
		}
	)
	if (rows == 0) then
		rows = MySQL.Sync.execute(
			[[INSERT INTO `vehicle_keys` (`owner`, `plate`, `count`)
				VALUES (@owner, @trimmedPlate, @count);]],
			{
				["@owner"]			= identifier,
				["@trimmedPlate"]	= trimmedPlate,
				["@count"]			= count
			}
		)
	end

	return rows > 0
end
exports("AddKeyUsingIdentifier", AddKeyUsingIdentifier)

function BuyNewKey(playerId, plate, count)
	assert(playerId ~= nil and type(playerId) == "number", "Parameter \"playerId\" must be a number!")
	assert(plate ~= nil and type(plate) == "string", "Parameter \"plate\" must be a string!")
	assert(count ~= nil and type(count) == "number" and count > 0, "Parameter \"count\" must be a positive number!")

	LogDebug("Trying to buy %s key(s) for player \"%s\" with plate \"%s\".", count, GetPlayerName(playerId), plate)

	local playerData, player, costs, noCash
	if (ESX) then
		playerData = ESX.GetPlayerFromId(playerId)
		assert(playerData ~= nil, "\"playerData\" was nil while adding key for id " .. tostring(playerId))

		costs = newKeyCosts * count
		noCash = false
		if (playerData.getMoney() < costs) then
			noCash = true
		end
		if (noCash and playerData.getAccount("bank").money < costs) then
			return "noMoney"
		end
	else
		player = QB.Functions.GetPlayer(playerId)
		assert(player, "\"player\" was nil for id " .. tostring(playerId))

		costs = newKeyCosts * count
		noCash = false
		if (player.Functions.GetMoney("cash") < costs) then
			noCash = true
		end
		if (noCash and player.Functions.GetMoney("bank").money < costs) then
			return "noMoney"
		end
	end

	if (not AddKey(playerId, plate, count)) then
		return false
	end

	if (ESX) then
		if (noCash) then
			playerData.removeAccountMoney("bank", costs)
		else
			playerData.removeMoney(costs)
		end
	else
		if (noCash) then
			player.Functions.RemoveMoney("bank", costs)
		else
			player.Functions.RemoveMoney("cash", costs)
		end
	end

	return true
end
exports("BuyNewKey", BuyNewKey)
CB:Register("VKC:buyNewKey", BuyNewKey)

function RemoveKey(playerId, plate, count)
	assert(playerId ~= nil and type(playerId) == "number", "Parameter \"playerId\" must be a number!")

	return RemoveKeyUsingIdentifier(GetIdentifier(playerId), plate, count)
end
exports("RemoveKey", RemoveKey)
CB:Register("VKC:removeKey", RemoveKey)

function RemoveKeyUsingIdentifier(identifier, plate, count)
	assert(identifier ~= nil and type(identifier) == "string", "Parameter \"identifier\" must be a string!")
	assert(plate ~= nil and type(plate) == "string", "Parameter \"plate\" must be a string!")
	assert(count ~= nil and type(count) == "number" and count > 0, "Parameter \"count\" must be nil or a positive number!")

	LogDebug("Trying to remove %s key(s) from player with identifier \"%s\" with plate \"%s\".", count, identifier, plate)

	plate = plate:upper()
	local trimmedPlate = Trim(plate)

	local rows = MySQL.Sync.execute(
		[[DELETE FROM `vehicle_keys`
			WHERE `owner` = @owner AND (`plate` = @plate OR `plate` = @trimmedPlate) AND `count` = @count;]],
		{
			["@owner"]			= identifier,
			["@plate"]			= plate,
			["@trimmedPlate"]	= trimmedPlate,
			["@count"]			= count
		}
	)
	if (rows == 0) then
		rows = MySQL.Sync.execute(
			[[UPDATE `vehicle_keys`
				SET `count` = `count` - @count
				WHERE `owner` = @owner AND (`plate` = @plate OR `plate` = @trimmedPlate);]],
			{
				["@owner"]			= identifier,
				["@plate"]			= plate,
				["@trimmedPlate"]	= trimmedPlate,
				["@count"]			= count
			}
		)
	end

	return rows > 0
end
exports("RemoveKeyUsingIdentifier", RemoveKeyUsingIdentifier)

function ChangeKeyOwner(playerIdSender, playerIdReceiver, plate, count)
	assert(playerIdSender ~= nil and type(playerIdSender) == "number", "Parameter \"playerIdSender\" must be a number!")
	assert(playerIdReceiver ~= nil and type(playerIdReceiver) == "number", "Parameter \"playerIdReceiver\" must be a number!")

	return ChangeKeyOwnerUsingIdentifier(GetIdentifier(playerIdSender), GetIdentifier(playerIdReceiver), plate, count)
end
exports("ChangeKeyOwner", ChangeKeyOwner)

function ChangeKeyOwnerUsingIdentifier(identifierSender, identifierReceiver, plate, count)
	assert(identifierSender ~= nil and type(identifierSender) == "string", "Parameter \"identifierSender\" must be a string!")
	assert(identifierReceiver ~= nil and type(identifierReceiver) == "string", "Parameter \"identifierReceiver\" must be a string!")
	assert(plate ~= nil and type(plate) == "string", "Parameter \"plate\" must be a string!")
	assert(count ~= nil and type(count) == "number" and count > 0, "Parameter \"count\" must be nil or a positive number!")

	LogDebug("Trying to change key owner from \"%s\" to \"%s\" with plate \"%s\".", identifierSender, identifierReceiver, plate)

	-- try removing key from sender
	if (not RemoveKeyUsingIdentifier(identifierSender, plate, count)) then
		return false
	end

	-- try adding key to receiver
	if (not AddKeyUsingIdentifier(identifierReceiver, plate, count)) then
		-- re-add to sender if adding to receiver failed
		if (not AddKeyUsingIdentifier(identifierSender, plate, count)) then
			LogError("Adding key back to sender \"%s\" failed after adding key to receiver \"%s\"!", identifierSender, identifierReceiver)
		end

		return false
	end

	return true
end
exports("ChangeKeyOwnerUsingIdentifier", ChangeKeyOwnerUsingIdentifier)

function IsKeyOwner(playerId, plate, model)
	assert(playerId ~= nil and type(playerId) == "number", "Parameter \"playerId\" must be a number!")
	assert(plate ~= nil and type(plate) == "string", "Parameter \"plate\" must be a string!")

	local job, rank
	if (ESX) then
		local playerData = ESX.GetPlayerFromId(playerId)
		assert(playerData ~= nil, "\"playerData\" was nil getting vehicle data for id " .. tostring(playerId))
		job = playerData.job.name
		rank = playerData.job.grade_name
	else
		local player = QB.Functions.GetPlayer(playerId)
		assert(player and player.PlayerData, "\"playerData\" was nil for id " .. tostring(playerId))

		job = player.PlayerData.job.name
		rank = player.PlayerData.job.grade.name
	end

	if (IsTempKeyOwner(playerId, plate)) then
		return true
	end

	if (IsJobVehicle(job, rank, plate, model)) then
		return true
	end

	return IsKeyOwnerUsingIdentifier(GetIdentifier(playerId), plate)
end
exports("IsKeyOwner", IsKeyOwner)
CB:Register("VKC:isKeyOwner", IsKeyOwner)

function IsKeyOwnerUsingIdentifier(identifier, plate)
	assert(identifier ~= nil and type(identifier) == "string", "Parameter \"identifier\" must be a string!")
	assert(plate ~= nil and type(plate) == "string", "Parameter \"plate\" must be a string!")

	plate = plate:upper()

	return 0 < MySQL.Sync.fetchScalar(
		[[SELECT COUNT(`plate`)
			FROM `vehicle_keys`
			WHERE `owner` = @owner AND (`plate` = @plate OR `plate` = @trimmedPlate)]],
		{
			["@owner"]          = identifier,
			["@plate"]          = plate,
			["@trimmedPlate"]   = Trim(plate)
		}
	)
end
exports("IsKeyOwnerUsingIdentifier", IsKeyOwnerUsingIdentifier)

-- vehicle ownership
function ChangeVehicleOwner(playerIdSender, playerIdReceiver, plate)
	assert(playerIdSender ~= nil and type(playerIdSender) == "number", "Parameter \"playerIdSender\" must be a number!")
	assert(playerIdReceiver ~= nil and type(playerIdReceiver) == "number", "Parameter \"playerIdReceiver\" must be a number!")

	return ChangeVehicleOwnerUsingIdentifier(GetIdentifier(playerIdSender), GetIdentifier(playerIdReceiver), plate)
end
exports("ChangeVehicleOwner", ChangeVehicleOwner)

function ChangeVehicleOwnerUsingIdentifier(identifierSender, identifierReceiver, plate)
	assert(identifierSender ~= nil and type(identifierSender) == "string", "Parameter \"identifierSender\" must be a string!")
	assert(identifierReceiver ~= nil and type(identifierReceiver) == "string", "Parameter \"identifierReceiver\" must be a string!")
	assert(plate ~= nil and type(plate) == "string", "Parameter \"plate\" must be a string!")

	LogDebug("Trying to change vehicle owner from \"%s\" to \"%s\" with plate \"%s\".", identifierSender, identifierReceiver, plate)

	plate = plate:upper()
	local trimmedPlate = Trim(plate)

	return 0 < MySQL.Sync.execute(
		([[UPDATE `%s`
			SET `%s` = @newOwner
			WHERE `%s` = @oldOwner AND (`plate` = @plate OR `plate` = @trimmedPlate);]]):format(VEHICLE_TABLE_NAME, OWNER_COLUMN_NAME, OWNER_COLUMN_NAME),
		{
			["@newOwner"]		= identifierReceiver,
			["@oldOwner"]		= identifierSender,
			["@plate"]			= plate,
			["@trimmedPlate"]	= trimmedPlate
		}
	)
end
exports("ChangeVehicleOwnerUsingIdentifier", ChangeVehicleOwnerUsingIdentifier)

function IsVehicleOwner(playerId, plate)
	assert(playerId ~= nil and type(playerId) == "number", "Parameter \"playerId\" must be a number!")

	return IsVehicleOwnerUsingIdentifier(GetIdentifier(playerId), plate)
end
exports("IsVehicleOwner", IsVehicleOwner)
CB:Register("VKC:isVehicleOwner", IsVehicleOwner)

function IsVehicleOwnerUsingIdentifier(identifier, plate)
	assert(identifier ~= nil and type(identifier) == "string", "Parameter \"identifier\" must be a string!")
	assert(plate ~= nil and type(plate) == "string", "Parameter \"plate\" must be a string!")

	plate = plate:upper()

	return 0 < MySQL.Sync.fetchScalar(
		([[SELECT COUNT(`plate`)
			FROM `%s`
			WHERE `%s` = @owner AND (`plate` = @plate OR `plate` = @trimmedPlate)]]):format(VEHICLE_TABLE_NAME, OWNER_COLUMN_NAME),
		{
			["@owner"]          = identifier,
			["@plate"]          = plate,
			["@trimmedPlate"]   = Trim(plate)
		}
	)
end
exports("IsVehicleOwnerUsingIdentifier", IsVehicleOwnerUsingIdentifier)

-- exchange vehicle locks
function ExchangeLocks(playerId, plate)
	assert(playerId ~= nil and type(playerId) == "number", "Parameter \"playerId\" must be a number!")

	LogDebug("Trying to exchange locks from player \"%s\" with plate \"%s\"", GetPlayerName(playerId), plate)

	if (ESX) then
		local playerData = ESX.GetPlayerFromId(playerId)
		assert(playerData ~= nil, "\"playerData\" was nil while adding key for id " .. tostring(playerId))

		local noCash = false
		if (playerData.getMoney() < exchangeLocksCosts) then
			noCash = true
		end
		if (noCash and playerData.getAccount("bank").money < exchangeLocksCosts) then
			return "noMoney"
		end

		if (not ExchangeLocksUsingIdentifier(playerData.identifier, plate)) then
			return false
		end

		if (noCash) then
			playerData.removeAccountMoney("bank", exchangeLocksCosts)
		else
			playerData.removeMoney(exchangeLocksCosts)
		end
	else
		player = QB.Functions.GetPlayer(playerId)
		assert(player and player.PlayerData, "\"playerData\" was nil for id " .. tostring(playerId))

		noCash = false
		if (player.Functions.GetMoney("cash") < exchangeLocksCosts) then
			noCash = true
		end
		if (noCash and player.Functions.GetMoney("bank").money < exchangeLocksCosts) then
			return "noMoney"
		end

		if (not ExchangeLocksUsingIdentifier(player.PlayerData.citizenid, plate)) then
			return false
		end

		if (noCash) then
			player.Functions.RemoveMoney("bank", exchangeLocksCosts)
		else
			player.Functions.RemoveMoney("cash", exchangeLocksCosts)
		end
	end

	return true
end
exports("ExchangeLocks", ExchangeLocks)
CB:Register("VKC:exchangeLocks", ExchangeLocks)

function ExchangeLocksUsingIdentifier(identifier, plate)
	assert(identifier ~= nil and type(identifier) == "string", "Parameter \"identifier\" must be a string!")
	assert(plate ~= nil and type(plate) == "string", "Parameter \"plate\" must be a string!")

	LogDebug("Trying to exchange locks from player \"%s\" with plate \"%s\"", identifier, plate)

	plate = plate:upper()
	local trimmedPlate = Trim(plate)

	-- check ownership
	local rows = MySQL.Sync.fetchScalar(
		([[SELECT COUNT(`plate`)
			FROM `%s`
			WHERE `%s` = @owner AND (`plate` = @plate OR `plate` = @trimmedPlate);]]):format(VEHICLE_TABLE_NAME, OWNER_COLUMN_NAME),
		{
			["@owner"]			= identifier,
			["@plate"]			= plate,
			["@trimmedPlate"]	= trimmedPlate
		}
	)
	if (rows == 0) then
		return false
	end

	RemoveAllKeysUsingPlate(plate)

	return true
end
exports("ExchangeLocksUsingIdentifier", ExchangeLocksUsingIdentifier)

function RemoveAllKeysUsingPlate(plate)
	assert(plate ~= nil and type(plate) == "string", "Parameter \"plate\" must be a string!")

	LogDebug("Trying to remove all keys using plate \"%s\".", plate)

	plate = plate:upper()
	local trimmedPlate = Trim(plate)

	MySQL.Async.execute(
		[[DELETE FROM `vehicle_keys`
			WHERE `plate` = @plate OR `plate` = @trimmedPlate;]],
		{
			["@plate"]			= plate,
			["@trimmedPlate"]	= trimmedPlate
		}
	)

	for identifier, _ in pairs(tempKeys) do
		RemoveTempKeyUsingIdentifier(identifier, plate)
	end
end
exports("RemoveAllKeysUsingPlate", RemoveAllKeysUsingPlate)

-- temporary keys
function AddTempKey(playerId, plate)
	assert(playerId ~= nil and type(playerId) == "number", "Parameter \"playerId\" must be a number!")

	return AddTempKeyUsingIdentifier(GetIdentifier(playerId), plate)
end
exports("AddTempKey", AddTempKey)

function AddTempKeyUsingIdentifier(identifier, plate)
	assert(identifier ~= nil and type(identifier) == "string", "Parameter \"identifier\" must be a string!")
	assert(plate ~= nil and type(plate) == "string", "Parameter \"plate\" must be a string!")

	LogDebug("Trying to add temp key to player \"%s\" with plate \"%s\".", identifier, plate)

	if (tempKeys[identifier] == nil) then
		tempKeys[identifier] = {}
	end

	plate = Trim(plate:upper())
	if (not tempKeys[identifier][plate]) then
		tempKeys[identifier][plate] = TryGetModelFromPlate(plate) or -1
	end

	return true
end
exports("AddTempKeyUsingIdentifier", AddTempKeyUsingIdentifier)

function RemoveTempKey(playerId, plate)
	assert(playerId ~= nil and type(playerId) == "number", "Parameter \"playerId\" must be a number!")

	return RemoveTempKeyUsingIdentifier(GetIdentifier(playerId), plate)
end
exports("RemoveTempKey", RemoveTempKey)

function RemoveTempKeyUsingIdentifier(identifier, plate)
	assert(identifier ~= nil and type(identifier) == "string", "Parameter \"identifier\" must be a string!")
	assert(plate ~= nil and type(plate) == "string", "Parameter \"plate\" must be a string!")

	LogDebug("Trying to remove temp key from player \"%s\" with plate \"%s\".", identifier, plate)

	if (tempKeys[identifier]) then
		tempKeys[identifier][Trim(plate:upper())] = nil
	end

	return true
end
exports("RemoveTempKeyUsingIdentifier", RemoveTempKeyUsingIdentifier)

function IsTempKeyOwner(playerId, plate)
	assert(playerId ~= nil and type(playerId) == "number", "Parameter \"playerId\" must be a number!")
	assert(plate ~= nil and type(plate) == "string", "Parameter \"plate\" must be a string!")

	local identifier = GetIdentifier(playerId)

	return tempKeys[identifier] and tempKeys[identifier][Trim(plate:upper())] ~= nil
end
exports("IsTempKeyOwner", IsTempKeyOwner)

-- vehicle or keys
function IsVehicleOrKeyOwner(playerId, plate, model)
	assert(playerId ~= nil and type(playerId) == "number", "Parameter \"playerId\" must be a number!")
	assert(plate ~= nil and type(plate) == "string", "Parameter \"plate\" must be a string!")

	if (IsTempKeyOwner(playerId, plate)) then
		return true
	end

	local job, rank
	if (ESX) then
		local playerData = ESX.GetPlayerFromId(playerId)
		assert(playerData ~= nil, "\"playerData\" was nil getting vehicle data for id " .. tostring(playerId))
		job = playerData.job.name
		rank = playerData.job.grade_name
	else
		local player = QB.Functions.GetPlayer(playerId)
		assert(player and player.PlayerData, "\"playerData\" was nil for id " .. tostring(playerId))
		job = player.PlayerData.job.name
		rank = player.PlayerData.job.grade.name
	end

	if (IsJobVehicle(job, rank, plate, model)) then
		return true
	end

	return IsVehicleOrKeyOwnerUsingIdentifier(GetIdentifier(playerId), plate)
end
exports("IsVehicleOrKeyOwner", IsVehicleOrKeyOwner)
CB:Register("VKC:isVehicleOrKeyOwner", IsVehicleOrKeyOwner)

function IsVehicleOrKeyOwnerUsingIdentifier(identifier, plate)
	if (IsVehicleOwnerUsingIdentifier(identifier, plate)) then
		return true
	end

	return IsKeyOwnerUsingIdentifier(identifier, plate)
end
exports("IsVehicleOrKeyOwnerUsingIdentifier", IsVehicleOrKeyOwnerUsingIdentifier)

-- if the given vehicle is a job vehicle
function IsJobVehicle(job, rank, plate, model)
	if (plate) then
		plate = plate:upper()

		local isSocietyVehicle = MySQL.Sync.fetchScalar(
			([[SELECT COUNT(`plate`)
				FROM `%s`
				WHERE `%s` = @society AND (`plate` = @plate OR `plate` = @trimmedPlate);]]):format(VEHICLE_TABLE_NAME, OWNER_COLUMN_NAME),
			{
				["@society"]		= ("society_%s"):format(job),
				["@plate"]			= plate,
				["@trimmedPlate"]	= Trim(plate)
			}
		) > 0

		if (isSocietyVehicle) then
			return true
		end
	end

	local jobData = JobVehicles[job]
	if (jobData == nil) then return false end

	if (model) then
		if (jobData.models and TableContains(jobData.models, model)) then
			return true
		end

		if (jobData.ranks and jobData.ranks[rank] and jobData.ranks[rank].models and TableContains(jobData.ranks[rank].models, model)) then
			return true
		end
	end

	if (plate) then
		if (jobData.plates) then
			for i = 1, #jobData.plates do
				if (plate:find(jobData.plates[i])) then
					return true
				end
			end
		end

		if (jobData.ranks and jobData.ranks[rank] and jobData.ranks[rank].plates) then
			for i = 1, #jobData.ranks[rank].plates do
				if (plate:find(jobData.ranks[rank].plates[i])) then
					return true
				end
			end
		end
	end

	return false
end

function GetAllOwnedVehiclesInRadius(playerId, position, radius)
	local identifier = GetIdentifier(playerId)

	local vehicleResults = MySQL.Sync.fetchAll(
		([[SELECT `plate`
			FROM `%s`
			WHERE `%s` = @owner]]):format(VEHICLE_TABLE_NAME, OWNER_COLUMN_NAME),
		{
			["@owner"] = identifier
		}
	)
	local keyResults = MySQL.Sync.fetchAll(
		[[SELECT `plate`
			FROM `vehicle_keys`
			WHERE `owner` = @owner]],
		{
			["@owner"] = identifier
		}
	)

	local plates = {}
	for i = 1, #vehicleResults do
		plates[vehicleResults[i].plate] = true
	end
	for i = 1, #keyResults do
		plates[keyResults[i].plate] = true
	end

	local job, rank
	if (ESX) then
		local playerData = ESX.GetPlayerFromId(playerId)
		assert(playerData ~= nil, "\"playerData\" was nil getting vehicle data for id " .. tostring(playerId))

		job = playerData.job.name
		rank = playerData.job.grade_name
	else
		local player = QB.Functions.GetPlayer(playerId)
		assert(player and player.PlayerData, "\"playerData\" was nil for id " .. tostring(playerId))

		job = player.PlayerData.job.name
		rank = player.PlayerData.job.grade.name
	end

	local closeVehicles = {}
	local vehicles = GetAllVehiclesInBucket(GetPlayerRoutingBucket(playerId))
	for i = 1, #vehicles do
		if (DoesEntityExist(vehicles[i]) and #(position - GetEntityCoords(vehicles[i])) < radius) then
			local plate = GetVehicleNumberPlateText(vehicles[i])
			if (plates[Trim(plate)] or IsTempKeyOwner(playerId, plate) or IsJobVehicle(job, rank, plate, GetEntityModel(vehicles[i]))) then
				closeVehicles[#closeVehicles + 1] = vehicles[i]
			end
		end
	end

	return closeVehicles
end



-- additional callbacks
CB:Register("VKC:giveKeyToPlayer", function(source, plate, playerId)
	if (not ChangeKeyOwner(source, playerId, plate, 1)) then
		return false
	end

	TriggerClientEvent("VKC:giveKeyNotif", playerId, plate)
	return true
end)

CB:Register("VKC:giveVehicleToPlayer", function(source, plate, playerId)
	if (not ChangeVehicleOwner(source, playerId, plate)) then
		return false
	end

	TriggerClientEvent("VKC:giveVehicleNotif", playerId, plate)
	return true
end)

CB:Register("VKC:getClosestOwnedVehicle", function(playerId)
	local position = GetEntityCoords(GetPlayerPed(playerId))

	local vehicle = GetClosestVehicle(position, lockDistance, GetAllOwnedVehiclesInRadius(playerId, position, lockDistance))
	if (not vehicle) then return nil end

	return NetworkGetNetworkIdFromEntity(vehicle)
end)
