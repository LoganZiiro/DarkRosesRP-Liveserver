
if (not useNativeUI) then
	return
end

if (NativeUI == nil) then
	LogError("NativeUI was not properly initialized! Make sure to install NativeUI and start it before this resource!")
	return
end

menuPoolNativeUI = NativeUI.CreatePool()
local keymakerMenuNativeUI = NativeUI.CreateMenu(Localization[Lang].keymakerTitle, Localization[Lang].keymakerSub)
local keyInvMenuNativeUI = NativeUI.CreateMenu(Localization[Lang].keyInvTitle, Localization[Lang].keyInvSub)

local CB = exports["kimi_callbacks"]



-- keymaker menu
local function BuyNewKey(menu, item, plate, model)
	local result = CB:Trigger("VKC:buyNewKey", plate, 1)

	if (type(result) == "boolean" and result == true) then
		ShowNotification(Localization[Lang].createSuccess:format(model))

		if (menu:Visible()) then
			local oldCount = item:RightLabel():gsub("x", "")
			item:RightLabel(("x%s"):format(tonumber(oldCount) + 1))
		end
	elseif (type(result) == "string" and result == "noMoney") then
		ShowNotification(Localization[Lang].createNoMoney:format(model))
	else
		ShowNotification(Localization[Lang].createFailed:format(model))
	end
end

local function SetupBuyKeyMenu(menu)
	local vehicleData = CB:Trigger("VKC:getPlayerVehiclesAndKeyCount")
	SortKeyTable(vehicleData)

	if (#vehicleData == 0) then
		local emptyItem = NativeUI.CreateItem(Localization[Lang].noVehiclesOwned, "")
		menu:AddItem(emptyItem)
	end

	for i = 1, #vehicleData do
		local plate = vehicleData[i][1]
		local model = vehicleData[i][2]
		local keyCount = vehicleData[i][3]
		local vehicleName = GetNameFromVehicleModel(model)

		local vehItem = NativeUI.CreateItem(("%s %s"):format(vehicleName, plate), Localization[Lang].createVehicleKey:format(vehicleName, plate))
		vehItem:RightLabel(("x%s"):format(keyCount))
		vehItem.Activated = function(menu, item)
			if (TableContains(modelBlacklist, model)) then
				ShowNotification(Localization[Lang].createFailed:format(vehicleName))
				return
			end

			CreateThread(function()
				BuyNewKey(menu, item, plate, vehicleName)
			end)
		end
		menu:AddItem(vehItem)
	end

	menuPoolNativeUI:RefreshIndex()
end

local function ExchangeLocks(plate, name)
	local result = CB:Trigger("VKC:exchangeLocks", plate)

	if (type(result) == "boolean" and result == true) then
		ShowNotification(Localization[Lang].deleteKeys:format(name))
	elseif (type(result) == "string" and result == "noMoney") then
		ShowNotification(Localization[Lang].removeNoMoney:format(name))
	else
		ShowNotification(Localization[Lang].removeFailed:format(name))
	end
end

local function SetupExchangeLocksMenu(menu)
	local vehicleData = CB:Trigger("VKC:getPlayerVehicles")
	SortKeyTable(vehicleData)

	if (#vehicleData == 0) then
		local emptyItem = NativeUI.CreateItem(Localization[Lang].noVehiclesOwned, "")
		menu:AddItem(emptyItem)
	end

	for i = 1, #vehicleData do
		local plate = vehicleData[i][1]
		local model = vehicleData[i][2]
		local vehicleName = GetNameFromVehicleModel(model)

		local keyItem = NativeUI.CreateItem(("%s %s"):format(vehicleName, plate), Localization[Lang].invalVehicleKey:format(vehicleName, plate))
		keyItem.Activated = function(menu, item)
			if (TableContains(modelBlacklist, model)) then
				ShowNotification(Localization[Lang].removeFailed:format(vehicleName))
				return
			end

			CreateThread(function()
				ExchangeLocks(plate, vehicleName)
			end)
		end
		menu:AddItem(keyItem)
	end

	menuPoolNativeUI:RefreshIndex()
end

function GenerateKeymakerMenuNativeUI()
	keymakerMenuNativeUI:Clear()

	keymakerMenuNativeUI = NativeUI.CreateMenu(Localization[Lang].keymakerMenuTitle, Localization[Lang].keymakerMenuSub)
	menuPoolNativeUI:Add(keymakerMenuNativeUI)

	-- buy keys
	local submenuCreateKey = menuPoolNativeUI:AddSubMenu(keymakerMenuNativeUI, Localization[Lang].createKeyTitle, Localization[Lang].createKeyDesc)
	submenuCreateKey.ParentItem:RightLabel(">")
	submenuCreateKey.Subtitle.Text._Text = "~b~" .. Localization[Lang].createKeyTitle

	submenuCreateKey.ParentItem.Activated = function(menu, item)
		CreateThread(function()
			SetupBuyKeyMenu(submenuCreateKey)
		end)
	end
	submenuCreateKey.OnMenuClosed = function(menu)
		submenuCreateKey:Clear()
		keymakerMenuNativeUI:CurrentSelection(0)
	end

	-- exchange locks
	local submenuInvalidateKey = menuPoolNativeUI:AddSubMenu(keymakerMenuNativeUI, Localization[Lang].invalKeyTitle, Localization[Lang].invalKeyDesc)
	submenuInvalidateKey.ParentItem:RightLabel(">")
	submenuInvalidateKey.Subtitle.Text._Text = "~b~" .. Localization[Lang].invalKeyTitle

	submenuInvalidateKey.ParentItem.Activated = function(menu, item)
		CreateThread(function()
			SetupExchangeLocksMenu(submenuInvalidateKey)
		end)
	end
	submenuInvalidateKey.OnMenuClosed = function(menu)
		submenuInvalidateKey:Clear()
		keymakerMenuNativeUI:CurrentSelection(1)
	end
	
	menuPoolNativeUI:ControlDisablingEnabled(false)
	menuPoolNativeUI:MouseControlsEnabled(false)
	menuPoolNativeUI:RefreshIndex()
end



-- key inventory
local function GiveVehicle(plate, vehicleName)
	local player = GetClosestPlayer(2.0)
	if (not player) then
		ShowNotification(Localization[Lang].giveMasterFailed:format(vehicleName .. " " .. plate))
		return
	end

	local success = CB:Trigger("VKC:giveVehicleToPlayer", plate, GetPlayerServerId(player))
	if (not success) then
		ShowNotification(Localization[Lang].giveMasterFailed:format(vehicleName .. " " .. plate))
		return
	end

	ShowNotification(Localization[Lang].giveMasterSuccess:format(vehicleName .. " " .. plate))

	menuPoolNativeUI:CloseAllMenus()
end

local function SetupVehiclesMenu(menu)
	local vehicleData = CB:Trigger("VKC:getPlayerVehicles")
	SortKeyTable(vehicleData)

	if (#vehicleData == 0) then
		local emptyItem = NativeUI.CreateItem(Localization[Lang].noVehiclesOwned, "")
		menu:AddItem(emptyItem)
	end

	for i = 1, #vehicleData do
		local plate = vehicleData[i][1]
		local model = vehicleData[i][2]
		local vehicleName = GetNameFromVehicleModel(model)

		if (enableGiveAwayVehicle) then
			local submenuVehicle = menuPoolNativeUI:AddSubMenu(menu, vehicleName .. " " .. plate, Localization[Lang].giveVehicleDesc)
			submenuVehicle.ParentItem:RightLabel(">")
			submenuVehicle.Subtitle.Text._Text = "~b~" .. submenuVehicle.Subtitle.Text._Text

			local giveItem = NativeUI.CreateItem(Localization[Lang].giveVehicleTitle, Localization[Lang].giveVehicleDesc)
			giveItem.Activated = function(menu, item)
				if (TableContains(modelBlacklist, model)) then
					ShowNotification(Localization[Lang].giveMasterFailed:format(vehicleName .. " " .. plate))
					return
				end

				CreateThread(function()
					GiveVehicle(plate, vehicleName)
				end)
			end
			submenuVehicle:AddItem(giveItem)
		else
			local vehItem = NativeUI.CreateItem(vehicleName .. " " .. plate, "")
			menu:AddItem(vehItem)
		end
	end

	menuPoolNativeUI:ControlDisablingEnabled(false)
	menuPoolNativeUI:MouseControlsEnabled(false)

	menuPoolNativeUI:RefreshIndex()
end

local function GiveKey(plate)
	local player = GetClosestPlayer(2.0)
	if (not player) then
		ShowNotification(Localization[Lang].giveFailed:format(plate))
		return
	end

	local success = CB:Trigger("VKC:giveKeyToPlayer", plate, GetPlayerServerId(player))
	if (success) then
		ShowNotification(Localization[Lang].giveSuccess:format(plate))
	else
		ShowNotification(Localization[Lang].giveFailed:format(plate))
	end
end

local function RemoveKey(plate, parentMenu, menu)
	local success = CB:Trigger("VKC:removeKey", plate, 1)
	if (not success) then
		ShowNotification(Localization[Lang].removeFailed:format(plate))
		return
	end

	ShowNotification(Localization[Lang].removeSuccess:format(plate))
						
	if (parentMenu:Visible() or menu:Visible()) then
		local oldCount = menu.ParentItem:RightLabel():gsub("x", "")
		oldCount = oldCount:gsub(" >", "")
		menu.ParentItem:RightLabel("x" .. tostring(tonumber(oldCount) - 1) .. " >")
	end
end

local function SetupKeysMenu(parentMenu)
	local keyData = CB:Trigger("VKC:getPlayerKeys")
	SortKeyTable(keyData)

	if (#keyData == 0) then
		local emptyItem = NativeUI.CreateItem(Localization[Lang].noKeysOwned, "")
		parentMenu:AddItem(emptyItem)
	end

	for i = 1, #keyData do
		local plate = keyData[i][1]
		local model = keyData[i][2]
		local count = keyData[i][3]
		local vehicleName = GetNameFromVehicleModel(model)

		local submenuKey = menuPoolNativeUI:AddSubMenu(parentMenu, vehicleName .. " " .. plate, "")
		submenuKey.ParentItem:RightLabel("x" .. tostring(count) .. " >")
		submenuKey.Subtitle.Text._Text = "~b~" .. vehicleName .. " " .. plate

		local giveItem = NativeUI.CreateItem(Localization[Lang].giveKeyTitle, Localization[Lang].giveKeyDesc)
		giveItem.Activated = function(menu, item)
			if (TableContains(modelBlacklist, model)) then
				ShowNotification(Localization[Lang].giveFailed:format(plate))
				return
			end

			CreateThread(function()
				GiveKey(plate, parentMenu, submenuKey)
			end)
		end
		submenuKey:AddItem(giveItem)

		local removeItem = NativeUI.CreateItem(Localization[Lang].removeKeyTitle, Localization[Lang].removeKeyDesc)
		removeItem.Activated = function(menu, item)
			if (TableContains(modelBlacklist, model)) then
				ShowNotification(Localization[Lang].removeFailed:format(plate))
				return
			end

			CreateThread(function()
				RemoveKey(plate, parentMenu, submenuKey)
			end)
		end
		submenuKey:AddItem(removeItem)
	end

	menuPoolNativeUI:ControlDisablingEnabled(false)
	menuPoolNativeUI:MouseControlsEnabled(false)

	menuPoolNativeUI:RefreshIndex()
end

local function SetupTempKeysMenu(parentMenu)
	local tempKeyData = CB:Trigger("VKC:getPlayerTempKeys")

	if (tempKeyData) then
		for plate, model in pairs(tempKeyData) do
			local vehicleName = (model ~= -1) and (GetNameFromVehicleModel(model) .. " " .. plate) or plate

			local tempKeyItem = NativeUI.CreateItem(vehicleName, "")
			parentMenu:AddItem(tempKeyItem)
		end
	else
		local tempKeyItem = NativeUI.CreateItem(Localization[Lang].noTempKeys, "")
		parentMenu:AddItem(tempKeyItem)
	end

	menuPoolNativeUI:ControlDisablingEnabled(false)
	menuPoolNativeUI:MouseControlsEnabled(false)

	menuPoolNativeUI:RefreshIndex()
end

function GenerateKeyInventoryNativeUI()
	keyInvMenuNativeUI:Clear()

	keyInvMenuNativeUI = NativeUI.CreateMenu(Localization[Lang].keyInventoryTitle, Localization[Lang].keyInventorySub)
	menuPoolNativeUI:Add(keyInvMenuNativeUI)

	-- vehicles
	local submenuShowVehicles = menuPoolNativeUI:AddSubMenu(keyInvMenuNativeUI, Localization[Lang].vehiclesTitle, Localization[Lang].vehiclesDesc)
	submenuShowVehicles.ParentItem:RightLabel(">")
	submenuShowVehicles.Subtitle.Text._Text = "~b~" .. submenuShowVehicles.Subtitle.Text._Text

	submenuShowVehicles.ParentItem.Activated = function(menu, item)
		CreateThread(function()
			SetupVehiclesMenu(submenuShowVehicles)
		end)
	end
	submenuShowVehicles.OnMenuClosed = function(menu)
		submenuShowVehicles:Clear()
		keyInvMenuNativeUI:CurrentSelection(0)
	end

	-- keys
	local submenuShowKeys = menuPoolNativeUI:AddSubMenu(keyInvMenuNativeUI, Localization[Lang].keysTitle, Localization[Lang].keysDesc)
	submenuShowKeys.ParentItem:RightLabel(">")
	submenuShowKeys.Subtitle.Text._Text = "~b~" .. Localization[Lang].keysTitle

	submenuShowKeys.ParentItem.Activated = function(menu, item)
		CreateThread(function()
			SetupKeysMenu(submenuShowKeys)
		end)
	end
	submenuShowKeys.OnMenuClosed = function(menu)
		submenuShowKeys:Clear()
		keyInvMenuNativeUI:CurrentSelection(1)
	end

	-- temp keys
	if (showTempKeysInMenu) then
		local submenuShowTempKeys = menuPoolNativeUI:AddSubMenu(keyInvMenuNativeUI, Localization[Lang].tempKeysTitle, Localization[Lang].tempKeysDesc)
		submenuShowTempKeys.ParentItem:RightLabel(">")
		submenuShowTempKeys.Subtitle.Text._Text = "~b~" .. Localization[Lang].tempKeysTitle

		submenuShowTempKeys.ParentItem.Activated = function(menu, item)
			CreateThread(function()
				SetupTempKeysMenu(submenuShowTempKeys)
			end)
		end
		submenuShowTempKeys.OnMenuClosed = function(menu)
			submenuShowTempKeys:Clear()
			keyInvMenuNativeUI:CurrentSelection(1)
		end
	end

	menuPoolNativeUI:ControlDisablingEnabled(false)
	menuPoolNativeUI:MouseControlsEnabled(false)

	menuPoolNativeUI:RefreshIndex()
end



-- open menu functions
function OpenInventoryMenu()
	if (menuPoolNativeUI:IsAnyMenuOpen()) then
		menuPoolNativeUI:CloseAllMenus()
		return
	end

	GenerateKeyInventoryNativeUI()
	keyInvMenuNativeUI:Visible(true)

	CreateThread(function()
		while (menuPoolNativeUI:IsAnyMenuOpen()) do
			menuPoolNativeUI:ProcessMenus()
			Wait(0)
		end
	end)
end
exports("OpenInventory", OpenInventoryMenu)

function OpenKeymakerMenu()
	if (menuPoolNativeUI:IsAnyMenuOpen()) then
		menuPoolNativeUI:CloseAllMenus()
		return
	end

	GenerateKeymakerMenuNativeUI()
	keymakerMenuNativeUI:Visible(true)

	CreateThread(function()
		while (menuPoolNativeUI:IsAnyMenuOpen() and distanceToKeymaker < 2.0) do
			menuPoolNativeUI:ProcessMenus()
			Wait(0)
		end

		if (menuPoolNativeUI:IsAnyMenuOpen()) then
			menuPoolNativeUI:CloseAllMenus()
		end
	end)
end
