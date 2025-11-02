
if (not useContextMenu) then
	return
end

if (GetResourceState("ContextMenu") ~= "started") then
	LogError("ContextMenu needs to be started before this resource starts! Make sure to either \n"
		.. "start ContextMenu first or add it as a dependency in the fxmanifest!")
	return
end

local CB = exports["kimi_callbacks"]
local ECM = exports["ContextMenu"]

-- player menu
local function BuildPlayerMenu()
	local vehicleData, keyData = CB:Trigger("VKC:getPlayerVehiclesAndKeys")
	SortKeyTable(vehicleData)
	SortKeyTable(keyData)

	-- owned vehicles
	local ownVehMenu, ownVehMenuItem
	if (#vehicleData <= subCategoryThreshhold) then
		ownVehMenu, ownVehMenuItem = ECM:AddSubmenu(0, Localization[Lang].vehiclesTitle)
	else
		ownVehMenu, ownVehMenuItem = ECM:AddPageSubmenu(0, Localization[Lang].vehiclesTitle)
	end

	local itemList = {}
	if (#vehicleData == 0) then
		itemList[#itemList + 1] = {
			ownVehMenu,
			Localization[Lang].noVehiclesOwned
		}
	end
	for i = 1, #vehicleData do
		itemList[#itemList + 1] = {
			ownVehMenu,
			GetNameFromVehicleModel(vehicleData[i][2]) .. " " .. vehicleData[i][1]
		}
	end
	ECM:AddItems(itemList)

	-- owned keys
	local ownKeyMenu, ownKeyMenuItem
	if (#keyData <= subCategoryThreshhold) then
		ownKeyMenu, ownKeyMenuItem = ECM:AddSubmenu(0, Localization[Lang].keysTitle)
	else
		ownKeyMenu, ownKeyMenuItem = ECM:AddPageSubmenu(0, Localization[Lang].keysTitle)
	end

	if (#keyData == 0) then
		ECM:AddItem(ownKeyMenu, Localization[Lang].noKeysOwned)
	end
	for i = 1, #keyData do
		local item = ECM:AddItem(ownKeyMenu, GetNameFromVehicleModel(keyData[i][2]) .. " " .. keyData[i][1])
		ECM:RightText(item, "x" .. keyData[i][3])
	end
end

-- keymaker menu
local function BuyNewKey(item, plate, vehicleName)
	local result = CB:Trigger("VKC:buyNewKey", plate, 1)

	if (type(result) == "boolean" and result == true) then
		ShowNotification(Localization[Lang].createSuccess:format(vehicleName .. " " .. plate))

		local oldCount = tonumber(ECM:RightText(item):sub(2, -1))
		ECM:RightText(item, "x" .. tostring(oldCount + 1))
	elseif (type(result) == "string" and result == "noMoney") then
		ShowNotification(Localization[Lang].createNoMoney:format(vehicleName .. " " .. plate))
	else
		ShowNotification(Localization[Lang].createFailed:format(vehicleName .. " " .. plate))
	end
end

local function ExchangeLocks(plate, vehicleName)
	local result = CB:Trigger("VKC:exchangeLocks", plate)

	if (type(result) == "boolean" and result == true) then
		ShowNotification(Localization[Lang].deleteKeys:format(vehicleName .. " " .. plate))
	elseif (type(result) == "string" and result == "noMoney") then
		ShowNotification(Localization[Lang].removeNoMoney:format(vehicleName .. " " .. plate))
	else
		ShowNotification(Localization[Lang].removeFailed:format(vehicleName .. " " .. plate))
	end
end

local function BuildKeymakerMenu()
	local vehicleData = CB:Trigger("VKC:getPlayerVehiclesAndKeyCount")
	SortKeyTable(vehicleData)

	local createKeyMenu, createKeyMenuItem
	if (#vehicleData <= subCategoryThreshhold) then
		createKeyMenu, createKeyMenuItem = ECM:AddSubmenu(0, Localization[Lang].createKeyTitle)
	else
		createKeyMenu, createKeyMenuItem = ECM:AddPageSubmenu(0, Localization[Lang].createKeyTitle)
	end

	if (#vehicleData == 0) then
		ECM:AddItem(createKeyMenu, Localization[Lang].noVehiclesOwned)
	end
	for i = 1, #vehicleData do
		local plate = vehicleData[i][1]
		local model = vehicleData[i][2]
		local vehicleName = GetNameFromVehicleModel(model)

		local keyItem = ECM:AddItem(createKeyMenu, vehicleName .. " " .. plate)
		ECM:RightText(keyItem, "x" .. tostring(vehicleData[i][3]))
		ECM:OnActivate(keyItem, function()
			if (TableContains(modelBlacklist, model)) then
				ShowNotification(string.format(Localization[Lang].createFailed, vehicleName .. " " .. plate))
				return
			end

			BuyNewKey(keyItem, plate, vehicleName)
		end)
	end

	local invalidateKeyMenu, invalidateKeyMenuItem
	if (#vehicleData <= subCategoryThreshhold) then
		invalidateKeyMenu, invalidateKeyMenuItem = ECM:AddSubmenu(0, Localization[Lang].invalKeyTitle)
	else
		invalidateKeyMenu, invalidateKeyMenuItem = ECM:AddPageSubmenu(0, Localization[Lang].invalKeyTitle)
	end

	if (#vehicleData == 0) then
		ECM:AddItem(invalidateKeyMenu, Localization[Lang].noVehiclesOwned)
	end
	for i = 1, #vehicleData do
		local plate = vehicleData[i][1]
		local model = vehicleData[i][2]
		local vehicleName = GetNameFromVehicleModel(model)

		local item = ECM:AddItem(invalidateKeyMenu, vehicleName .. " " .. plate)
		ECM:CloseOnActivate(item, true)
		ECM:OnActivate(item, function()
			if (TableContains(modelBlacklist, model)) then
				ShowNotification(Localization[Lang].removeFailed:format(vehicleName .. " " .. plate))
				return
			end

			ExchangeLocks(plate, vehicleName)
		end)
	end
end

-- other player menu
local function GiveVehicle(entity, plate, vehicleName)
	local player = GetPlayerFromPed(entity)
	if (not player) then
		ShowNotification(Localization[Lang].giveMasterFailed:format(vehicleName .. " " .. plate))
		return
	end

	local success = CB:Trigger("VKC:giveVehicleToPlayer", plate, GetPlayerServerId(player))

	if (success) then
		ShowNotification(Localization[Lang].giveMasterSuccess:format(vehicleName .. " " .. plate))
	else
		ShowNotification(Localization[Lang].giveMasterFailed:format(vehicleName .. " " .. plate))
	end
end

local function GiveKey(entity, plate, vehicleName)
	local player = GetPlayerFromPed(entity)
	if (not player) then
		ShowNotification(Localization[Lang].giveMasterFailed:format(vehicleName .. " " .. plate))
		return
	end

	local success = CB:Trigger("VKC:giveKeyToPlayer", plate, GetPlayerServerId(player))
	if (success) then
		ShowNotification(Localization[Lang].giveSuccess:format(vehicleName .. " " .. plate))
	else
		ShowNotification(Localization[Lang].giveFailed:format(vehicleName .. " " .. plate))
	end
end

local function BuildOtherPlayerMenu()
	local vehicleData, keyData = CB:Trigger("VKC:getPlayerVehiclesAndKeys")
	SortKeyTable(vehicleData)
	SortKeyTable(keyData)

	local giveVehicleMenu, giveVehicleMenuItem
	if (#vehicleData <= subCategoryThreshhold) then
		giveVehicleMenu, giveVehicleMenuItem = ECM:AddSubmenu(0, Localization[Lang].giveVehicle)
	else
		giveVehicleMenu, giveVehicleMenuItem = ECM:AddPageSubmenu(0, Localization[Lang].giveVehicle)
	end

	if (#vehicleData == 0) then
		ECM:AddItem(giveVehicleMenu, Localization[Lang].noVehiclesOwned)
	end
	for i = 1, #vehicleData do
		local plate = vehicleData[i][1]
		local model = vehicleData[i][2]
		local vehicleName = GetNameFromVehicleModel(model)

		if (enableGiveAwayVehicle) then
			local vehicleConfirmMenu, vehicleConfirmMenuItem = ECM:AddSubmenu(giveVehicleMenu, vehicleName .. " " .. plate)

			local textItem = ECM:AddTextItem(vehicleConfirmMenu, Localization[Lang].safetyConfirm)
			local confirmItem = ECM:AddItem(vehicleConfirmMenu, Localization[Lang].safetyConfirmYes)
			ECM:CloseOnActivate(confirmItem, true)

			ECM:OnActivate(confirmItem, function()
				if (TableContains(modelBlacklist, model)) then
					ShowNotification(Localization[Lang].giveMasterFailed:format(vehicleName .. " " .. plate))
					return
				end

				GiveVehicle(hitEntity, plate, vehicleName)
			end)
		else
			local vehicleItem = ECM:AddItem(giveVehicleMenu, vehicleName .. " " .. plate)
		end
	end

	local giveKeyMenu, giveKeyMenuItem
	if (#vehicleData <= subCategoryThreshhold) then
		giveKeyMenu, giveKeyMenuItem = ECM:AddSubmenu(0, Localization[Lang].giveKey)
	else
		giveKeyMenu, giveKeyMenuItem = ECM:AddPageSubmenu(0, Localization[Lang].giveKey)
	end

	if (#keyData == 0) then
		ECM:AddItem(giveKeyMenu, Localization[Lang].noKeysOwned)
	end
	for i = 1, #keyData do
		local plate = keyData[i][1]
		local model = keyData[i][2]
		local vehicleName = GetNameFromVehicleModel(model)

		local keyItem = ECM:AddItem(giveKeyMenu, vehicleName .. " " .. plate)
		ECM:RightText(keyItem, "x" .. keyData[i][3])
		ECM:CloseOnActivate(keyItem, true)
		ECM:OnActivate(keyItem, function()
			if (TableContains(modelBlacklist, model)) then
				ShowNotification(Localization[Lang].giveFailed:format(vehicleName .. " " .. plate))
				return
			end

			GiveKey(hitEntity, plate, vehicleName)
		end)
	end
end

ECM:Register(function(screenPosition, hitSomething, worldPosition, hitEntity, normalDirection)
	local playerPed = PlayerPedId()
	if (#(worldPosition - GetEntityCoords(playerPed)) > maxDistance) then
		return
	end

	if (hitEntity == playerPed) then
		BuildPlayerMenu()
	elseif (IsEntityAKeymaker(hitEntity)) then
		BuildKeymakerMenu()
	elseif (IsEntityAPed(hitEntity) and IsPedAPlayer(hitEntity)) then
		BuildOtherPlayerMenu()
	end
end)
