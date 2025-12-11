
ESX = exports["es_extended"]:getSharedObject()


local nearRadius = 1.0
local isAtVending = false
local currVending
local currentVendingCoords
local currentVendingProp
local currentVendingObject
-- local objectModelHash = GetHashKey("prop_vend_soda_02")

-- Menu stuff
local _menuPool

if not Config.useOxMenu then
	_menuPool = NativeUI.CreatePool()
end
local manageMenu
local buyMenu
local vendingBuyMenu

--
local closestLoc

-- checks for nearby objects
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(350)

        local playerPos = GetEntityCoords(PlayerPedId())
        closestLoc = 1000.0
		isAtVending = false

		for k, v in pairs(Config.vendingObjects) do
			local nearbyObjects = GetClosestObjectOfType(playerPos, nearRadius, GetHashKey(v.prop), false, false, false)

			-- print(nearbyObjects)
			if nearbyObjects ~= 0 then
				
				local entityCoords = GetEntityCoords(nearbyObjects)
				local dist = #(GetEntityCoords(PlayerPedId()) - entityCoords)
					-- print(dist)
				
				if dist < closestLoc then
					closestLoc = dist
					currentVendingCoords = {x = math.round(entityCoords.x, 2), y = math.round(entityCoords.y, 2), z = math.round(entityCoords.z, 2)}
					currentVendingProp = v.prop
					currentVendingObject = nearbyObjects
					currVending = v
					isAtVending = true
				end
				-- closestLoc = 1000.0
			end
		end
        
    end
end)

Citizen.CreateThread(function()
	while true do
		if isAtVending then

			if not Config.useOxMenu and _menuPool ~= nil then
				if _menuPool:IsAnyMenuOpen() then
					_menuPool:ProcessMenus()
				end
			end

			showInfobar(Translation[Config.Locale]['infobar'])

			if IsControlJustReleased(0, 38) then
				ESX.TriggerServerCallback('myVending:checkIsOwner', function(isOwner, vendingID)
					if vendingID ~= nil then 
						if Config.useOxMenu then
							openBuyMenu_ox(vendingID)
						else
							openBuyMenu(vendingID)
						end
					else
						-- not owned vending machine
						if currVending.defaultContent ~= nil and #currVending.defaultContent > 0 then
							if Config.useOxMenu then
								openBuyMenu_Default_ox(currVending.defaultContent)
							else
								openBuyMenu_Default(currVending.defaultContent)
							end
						else
							ShowNotification(Translation[Config.Locale]['not_owned'])
						end
						
						

					end
				end, currentVendingProp, currentVendingCoords)
				
			elseif IsControlJustReleased(0, 47) then

				-- TriggerServerEvent('myVending:buyMachine', currentVendingProp, currentVendingCoords, 10)
				ESX.TriggerServerCallback('myVending:checkIsOwner', function(isOwner, vendingID)
					if isOwner then
						if Config.useOxMenu then
							openManageMenu_ox(vendingID)
						else
							openManageMenu(vendingID)
						end
					elseif vendingID ~= nil then
						-- vending is owned by somebody
						ShowNotification(Translation[Config.Locale]['not_owned_self'])
					elseif vendingID == nil then
						-- license check optional 
						if currVending.requiredLicense ~= nil then
							ESX.TriggerServerCallback('myVending:getPlayerLicenses', function(plicenses)
								if has_License(plicenses, currVending.requiredLicense) then
									if Config.useOxMenu then
										openVendingMachineBuyMenu_ox()
									else
										openVendingMachineBuyMenu()
									end
								else
									ShowNotification('~r~License missing!')
								end
							end)
							
						else
							if Config.useOxMenu then
								openVendingMachineBuyMenu_ox()
							else
								openVendingMachineBuyMenu()
							end
						end
		
					end
				
				end, currentVendingProp, currentVendingCoords)
				
			end

			if Config.ShowMarker then
				DrawMarker(27, currentVendingCoords.x, currentVendingCoords.y, GetEntityCoords(PlayerPedId()).z - 0.95, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0*1.3, 1.0*1.3, 0.5, 10, 164, 235, 235, false, false, 2, false, false, false, false)
			end
		end

		Citizen.Wait(2)
	end
end)

RegisterNetEvent('myVending:BuyVendingInteract_OX')
AddEventHandler('myVending:BuyVendingInteract_OX', function()
	ESX.TriggerServerCallback('myVending:hasEnoughMoney', function(hasEnoughMoney)
		if hasEnoughMoney then
			ShowNotification(Translation[Config.Locale]['vending_owned'] .. currVending.price .. Translation[Config.Locale]['vending_owned2'])
			TriggerServerEvent('myVending:buyMachine', currentVendingProp, currentVendingCoords, currVending.price)
		else
			ShowNotification(Translation[Config.Locale]['not_enough_money'])
		end
	end, currVending.price)
end)

function openVendingMachineBuyMenu_ox()

	lib.registerContext({
		id = 'buyvendmenu',
		title = Translation[Config.Locale]['buy_vending'],
		options = {
			{
				title = Translation[Config.Locale]['price'] .. currVending.price .. '$',
			},
			{
				title = Translation[Config.Locale]['buy_vending'],
				icon = 'fas fa-shopping-cart',
				event = 'myVending:BuyVendingInteract_OX'
			}
		},
	})

	lib.showContext('buyvendmenu')

end

function openVendingMachineBuyMenu()
	if vendingBuyMenu ~= nil and vendingBuyMenu:Visible() then
		vendingBuyMenu:Visible(false)
	end
    -- 

	-- vendingBuyMenu = NativeUI.CreateMenu(Translation[Config.Locale]['buy_vending2'], Translation[Config.Locale]['buy_vending2_desc'])
	vendingBuyMenu = NativeUI.CreateMenu('', Translation[Config.Locale]['buy_vending2_desc'])
	_menuPool:Add(vendingBuyMenu)

	local background = Sprite.New('banner', currVending.banner, 0, 0, 512, 128)
	vendingBuyMenu:SetBannerSprite(background, true)

	local priceItem = NativeUI.CreateItem(Translation[Config.Locale]['price'], '')
	priceItem:RightLabel('~o~$' .. currVending.price)
	vendingBuyMenu:AddItem(priceItem)

	local buyItem = NativeUI.CreateItem(Translation[Config.Locale]['buy_vend_confirm'], '')
	vendingBuyMenu:AddItem(buyItem)

	buyItem.Activated = function(sender, index)
		ESX.TriggerServerCallback('myVending:hasEnoughMoney', function(hasEnoughMoney)
			if hasEnoughMoney then
				ShowNotification(Translation[Config.Locale]['vending_owned'] .. currVending.price .. Translation[Config.Locale]['vending_owned2'])
				TriggerServerEvent('myVending:buyMachine', currentVendingProp, currentVendingCoords, currVending.price)
				_menuPool:CloseAllMenus()
			else
				ShowNotification(Translation[Config.Locale]['not_enough_money'])
			end
		end, currVending.price)

	end

	vendingBuyMenu:Visible(true)
	_menuPool:MouseControlsEnabled (false)

end

RegisterNetEvent('myVending:buyItem_Default_ox')
AddEventHandler('myVending:buyItem_Default_ox', function(args)
	local v = args[1]
	local itemsInVending = args[2]
	local amount = CreateDialog(Translation[Config.Locale]['how_much_buy'])
	if amount ~= nil and tonumber(amount) then
		if tonumber(amount) <= v.amount then
			TriggerServerEvent('myVending:buyItemFromDefault', v.itemname, v.itemlabel, tonumber(amount), v.price)
			if Config.itemProps[v.itemname] ~= nil then
				doAnimation(currentVendingObject, Config.itemProps[v.itemname])
			else
				doAnimation(currentVendingObject, Config.defaultProp)
			end
			Citizen.Wait(250)
			openBuyMenu_Default_ox(itemsInVending)
		else
			ShowNotification(Translation[Config.Locale]['not_enough_items'])
		end
	end

end)


function openBuyMenu_Default_ox(itemsInVending)
	local options_from_items = {}

	
	for k, v in pairs(itemsInVending) do
		-- print(v.itemlabel)
		table.insert(options_from_items, 
		{
			title = v.itemlabel .. ' (' .. v.price .. '$)',
			description = '' .. v.amount .. Translation[Config.Locale]['_stored'],
			args = {v, itemsInVending},
			event = 'myVending:buyItem_Default_ox',
		})

	end

	lib.registerContext({
		id = 'buymenu',
		title = 'Automat',
		options = options_from_items
	})

	lib.showContext('buymenu')



end

RegisterNetEvent('myVending:BuyItemInteract_OX')
AddEventHandler('myVending:BuyItemInteract_OX', function(args)
	local v = args[1]
	local vendingID = args[2]
	local amount = CreateDialog(Translation[Config.Locale]['how_much_buy'])
	if amount ~= nil and tonumber(amount) then
		if tonumber(amount) <= v.amount then
			TriggerServerEvent('myVending:buyItem', vendingID, v.itemname, v.itemlabel, tonumber(amount), v.price)
			if Config.itemProps[v.itemname] ~= nil then
				doAnimation(currentVendingObject, Config.itemProps[v.itemname])
			else
				doAnimation(currentVendingObject, Config.defaultProp)
			end
			Citizen.Wait(250)
			openBuyMenu_ox(vendingID)
		else
			ShowNotification(Translation[Config.Locale]['not_enough_items'])
		end
	end

end)


function openBuyMenu_ox(vendingID)

	local options_from_items = {}

	
	ESX.TriggerServerCallback('myVending:getVendingItems', function(itemsInVending)
		for k, v in pairs(itemsInVending) do
			-- print(v.itemlabel)
			table.insert(options_from_items, 
			{
				title = v.itemlabel .. ' (' .. v.price .. '$)',
				description = '' .. v.amount .. Translation[Config.Locale]['_stored'],
				args = {v, vendingID},
				event = 'myVending:BuyItemInteract_OX',
			})
	
		end

		lib.registerContext({
			id = 'buymenu',
			title = 'Automat',
			options = options_from_items
		})

		lib.showContext('buymenu')

	end, vendingID)


end

function openBuyMenu_Default(itemsInVending)
	if buyMenu ~= nil and buyMenu:Visible() then
		buyMenu:Visible(false)
	end

	local buyMenu = NativeUI.CreateMenu('', nil)
	_menuPool:Add(buyMenu)

	local background = Sprite.New('banner', currVending.banner, 0, 0, 512, 128)
	buyMenu:SetBannerSprite(background, true)

	for k, v in pairs(itemsInVending) do
		local vendingItem = NativeUI.CreateItem(v.itemlabel, '~b~' .. v.amount .. Translation[Config.Locale]['_stored2'])
		vendingItem:RightLabel('$' .. v.price)
		buyMenu:AddItem(vendingItem)

		vendingItem.Activated = function(sender, index)
			local amount = CreateDialog(Translation[Config.Locale]['how_much_buy'])
			-- print(amount)
			if amount ~= nil and tonumber(amount) then
				if tonumber(amount) <= v.amount then
					TriggerServerEvent('myVending:buyItemFromDefault', v.itemname, v.itemlabel, tonumber(amount), v.price)
					if Config.itemProps[v.itemname] ~= nil then
						doAnimation(currentVendingObject, Config.itemProps[v.itemname])
					else
						doAnimation(currentVendingObject, Config.defaultProp)
					end
					_menuPool:CloseAllMenus()
					Citizen.Wait(250)
					openBuyMenu_Default(itemsInVending)
				else
					ShowNotification(Translation[Config.Locale]['not_enough_items'])
				end
			end
			

		end

	end

	buyMenu:Visible(true)
	_menuPool:MouseControlsEnabled (false)
end


function openBuyMenu(vendingID)
	if buyMenu ~= nil and buyMenu:Visible() then
		buyMenu:Visible(false)
	end

	ESX.TriggerServerCallback('myVending:getVendingItems', function(itemsInVending)
		
		local buyMenu = NativeUI.CreateMenu('', nil)
		_menuPool:Add(buyMenu)

		local background = Sprite.New('banner', currVending.banner, 0, 0, 512, 128)
		buyMenu:SetBannerSprite(background, true)

		for k, v in pairs(itemsInVending) do
			local vendingItem = NativeUI.CreateItem(v.itemlabel, '~b~' .. v.amount .. Translation[Config.Locale]['_stored2'])
			vendingItem:RightLabel('$' .. v.price)
			buyMenu:AddItem(vendingItem)

			vendingItem.Activated = function(sender, index)
				local amount = CreateDialog(Translation[Config.Locale]['how_much_buy'])
				-- print(amount)
				if amount ~= nil and tonumber(amount) then
					if tonumber(amount) <= v.amount then
						TriggerServerEvent('myVending:buyItem', vendingID, v.itemname, v.itemlabel, tonumber(amount), v.price)
						if Config.itemProps[v.itemname] ~= nil then
							doAnimation(currentVendingObject, Config.itemProps[v.itemname])
						else
							doAnimation(currentVendingObject, Config.defaultProp)
						end
						_menuPool:CloseAllMenus()
						Citizen.Wait(250)
						openBuyMenu(vendingID)
					else
						ShowNotification(Translation[Config.Locale]['not_enough_items'])
					end
				end
				

			end

		end

	
		buyMenu:Visible(true)
		_menuPool:MouseControlsEnabled (false)
	end, vendingID)

end

RegisterNetEvent('myVending:giveMoney_OX')
AddEventHandler('myVending:giveMoney_OX', function(args)
	local vendingID = args[1]
	local vendingData = args[2]
	
	local insertedAmount = CreateDialog(Translation[Config.Locale]['how_much_pay_out'])
	if insertedAmount ~= nil and tonumber(insertedAmount) then
		if tonumber(insertedAmount) > 0 and tonumber(insertedAmount) <= vendingData.currentProfit then
			TriggerServerEvent('myVending:getRevenue', vendingID, vendingData.currentProfit, tonumber(insertedAmount))
			ShowNotification('~g~$' .. insertedAmount .. Translation[Config.Locale]['payout_complete'])
			-- _menuPool:CloseAllMenus()
			-- Citizen.Wait(250)
			-- openManageMenu(vendingID)
			-- auszahlen
		else
			ShowNotification(Translation[Config.Locale]['payout_impossible'])
		end
		
	end

end)

RegisterNetEvent('myVending:giveItemBack_OX')
AddEventHandler('myVending:giveItemBack_OX', function(args)
	local vendingID = args[1]
	local v = args[2]
	TriggerServerEvent('myVending:giveItemBack', vendingID, v.itemname, v.amount)
	ShowNotification('~w~' .. v.amount .. 'x ' .. v.itemlabel .. Translation[Config.Locale]['took_from_vending'])
end)

RegisterNetEvent('myVending:addItem_OX')
AddEventHandler('myVending:addItem_OX', function(args)
	local vendingID = args[1]
	local v = args[2]
	local allowedItems = args[3]

	local input = lib.inputDialog('Add item: ' .. v.label, {
		{ type = "input", label = Translation[Config.Locale]['amount'], default = v.count},
		{ type = "input", label = Translation[Config.Locale]['price'], icon = 'fa fa-dollar'},
	})

	if input ~= nil and tonumber(input[1]) and tonumber(input[2]) then
		local currAmount = tonumber(input[1])
		local currPrice = tonumber(input[2])

		if Config.ignoreAllowedItems then
			TriggerServerEvent('myVending:addItemToVending', vendingID, v.name, v.label, currAmount, currPrice)
			ShowNotification('~w~' .. currAmount .. 'x ' .. v.label .. Translation[Config.Locale]['added_to_vending'])

		else
			if Table_Contains(allowedItems, v.name) then
				TriggerServerEvent('myVending:addItemToVending', vendingID, v.name, v.label, currAmount, currPrice)
				ShowNotification('~w~' .. currAmount .. 'x ' .. v.label .. Translation[Config.Locale]['added_to_vending'])
			else
				ShowNotification(Translation[Config.Locale]['license_required'])
			end
		end
	end

end)


RegisterNetEvent('myVending:buyLicense_OX')
AddEventHandler('myVending:buyLicense_OX', function(args)
	local vendingID = args[1]
	local v = args[2]

	ESX.TriggerServerCallback('myVending:hasEnoughMoney', function(hasEnoughMoney)
		if hasEnoughMoney then
			ShowNotification(Translation[Config.Locale]['license_unlocked'] .. v.label)
			TriggerServerEvent('myVending:buyLicense', vendingID, v.type, v.price, true)
		else
			ShowNotification(Translation[Config.Locale]['not_enough_money'])
		end

	end, v.price)
end)

RegisterNetEvent('myVending:sellMachine_OX')
AddEventHandler('myVending:sellMachine_OX', function(vendingID)

	TriggerServerEvent('myVending:sellMachine', vendingID, currVending.price * Config.SellMultiplier)
	ShowNotification(Translation[Config.Locale]['vending_sold'] .. currVending.price * Config.SellMultiplier .. '$')

end)


function openManageMenu_ox(vendingID)
	local options_from_items = {}
	
	ESX.TriggerServerCallback('myVending:getVendingData', function(vendingData, vendingItems)

		local allowedItems = currVending.allowedItems
		if not Config.ignoreAllowedItems then
			if vendingData.licenses ~= nil and #vendingData.licenses > 0 then
				for k, v in pairs(vendingData.licenses) do
					if Config.Licenses[v].allowedItems ~= nil and #Config.Licenses[v].allowedItems > 0 then

						for k2, v2 in pairs(Config.Licenses[v].allowedItems) do
							table.insert(allowedItems, v2)
						end
					end
				end
			end
		end

		options_from_items = {
			{	
				title = Translation[Config.Locale]['manage_income'],
				menu = 'income',
				icon = 'fas fa-money-bill',
				arrow = true,
			},
			{title = Translation[Config.Locale]['items']},
		}

		lib.registerContext({
			id = 'income',
			title = Translation[Config.Locale]['manage_income'],
			menu = 'manage_menu',
			options = {
				-- ['Nothing here'] = {}
				{title = Translation[Config.Locale]['money_in_vending'] .. vendingData.currentProfit .. '$'},
				{title = Translation[Config.Locale]['take_money'], icon = 'fas fa-money-bill', arrow = true, args = {vendingID, vendingData}, event = 'myVending:giveMoney_OX'}
			}
		})

		if vendingItems ~= nil and #vendingItems > 0 then
			for k, v in pairs(vendingItems) do
				table.insert(options_from_items, {title = '' .. v.itemlabel .. ' (' .. v.amount .. 'x | ' .. v.price .. '$)', icon = 'fas fa-list', description = Translation[Config.Locale]['click_remove'], args = {vendingID, v}, event = 'myVending:giveItemBack_OX'})
			end
		end

		table.insert(options_from_items, {title = Translation[Config.Locale]['add_items'], arrow = true, menu = 'myitems'})

		local optionsMyItems = {}
		ESX.TriggerServerCallback('myVending:getPlayerInventory', function(invitems)
			-- print(#invitems)
			if invitems ~= nil and #invitems > 0 then
				for k, v in pairs(invitems) do
					if v.count ~= 0 then
						table.insert(optionsMyItems, {title = v.count .. 'x ' .. v.label, description = Translation[Config.Locale]['item_added'] .. v.label .. Translation[Config.Locale]['item_added2'], icon = 'fas fa-list', args = {vendingID, v, allowedItems}, event = 'myVending:addItem_OX'})
					end

				end

			end

			lib.registerContext({
				id = 'myitems',
				title = Translation[Config.Locale]['add_items'],
				menu = 'manage_menu',
				options = optionsMyItems
			})
		end)

		table.insert(options_from_items, {title = Translation[Config.Locale]['licenses'], description = Translation[Config.Locale]['unlock_licenses'], arrow = true, icon = 'fa-id-card', menu = 'licensebuy'})

		local optionsLicense = {}
		if vendingData.licenses ~= nil and #vendingData.licenses > 0 then
			for k, v in pairs(Config.Licenses) do

				-- check if machine has license
				for k2, v2 in pairs(vendingData.licenses) do
					if v.type == v2 then
						table.insert(optionsLicense, {title = v.label , icon = 'fa-check'})
						break
					elseif k2 == #vendingData.licenses then
						table.insert(optionsLicense, {title = v.label .. ' (' .. v.price .. '$)', icon = 'fa-lock', args = {vendingID, v}, event = 'myVending:buyLicense_OX'})
					end
				end

			end
		else
			-- vending has no licenses at all
			for k, v in pairs(Config.Licenses) do
				table.insert(optionsLicense, {title = v.label .. ' (' .. v.price .. '$)', icon = 'fa-lock', args = {vendingID, v}, event = 'myVending:buyLicense_OX'})
			end
		end

		lib.registerContext({
			id = 'licensebuy',
			title = Translation[Config.Locale]['buy_license'],
			menu = 'manage_menu',
			options = optionsLicense
		})

		if Config.useLog then
			
			table.insert(options_from_items, {title = Translation[Config.Locale]['log'], description = Translation[Config.Locale]['log_desc'], arrow = true, menu = 'log_menu'})

			local optionsLog = {}
			ESX.TriggerServerCallback('myVending:getLog', function(logEntries)

				if logEntries ~= nil and #logEntries > 0 then
					for k, v in pairs(logEntries) do
						table.insert(optionsLog, {title = v.timestamp .. ': ' .. v.amount .. 'x ' ..  v.itemlabel})
					end
				end

				lib.registerContext({
					id = 'log_menu',
					title = Translation[Config.Locale]['log2'],
					menu = 'manage_menu',
					options = optionsLog
				})
			
			end, vendingID)
		end

		table.insert(options_from_items, {title = Translation[Config.Locale]['sell_vending_OX'], icon = 'fa-solid fa-x', description = Translation[Config.Locale]['sell_vending_desc'] .. currVending.price * Config.SellMultiplier.. '$', args = vendingID, event = 'myVending:sellMachine_OX'})

		-- final menu

		lib.registerContext({
			id = 'manage_menu',
			title = Translation[Config.Locale]['manage_vending'],
			options = options_from_items,
		})
		lib.showContext('manage_menu')

	end, vendingID)



end

function openManageMenu(vendingID)
	if manageMenu ~= nil and manageMenu:Visible() then
		manageMenu:Visible(false)
	end

	local allowedItems = currVending.allowedItems

	ESX.TriggerServerCallback('myVending:getVendingData', function(vendingData, vendingItems)

		if not Config.ignoreAllowedItems then
			if vendingData.licenses ~= nil and #vendingData.licenses > 0 then
				for k, v in pairs(vendingData.licenses) do
					if Config.Licenses[v].allowedItems ~= nil and #Config.Licenses[v].allowedItems > 0 then

						for k2, v2 in pairs(Config.Licenses[v].allowedItems) do
							table.insert(allowedItems, v2)
						end
					end
				end
			end
		end

		manageMenu = NativeUI.CreateMenu('', Translation[Config.Locale]['profit_desc'] .. vendingData.totalProfit .. '$', Config.MenuPosition.x, Config.MenuPosition.y)
		-- manageMenu = NativeUI.CreateMenu(Translation[Config.Locale]['manage_vending'], Translation[Config.Locale]['profit_desc'] .. vendingData.totalProfit .. '$', Config.MenuPosition.x, Config.MenuPosition.y)
		_menuPool:Add(manageMenu)

		local background = Sprite.New('banner', currVending.banner, 0, 0, 512, 128)
		manageMenu:SetBannerSprite(background, true)

		local moneyManagement = _menuPool:AddSubMenu(manageMenu, Translation[Config.Locale]['manage_income'])

		moneyManagement.SubMenu:SetBannerSprite(background, true)

		moneyManagement.SubMenu.ParentItem:RightLabel('~g~→→→')
		local haveMoneyItem = NativeUI.CreateItem(Translation[Config.Locale]['money_in_vending'], '')

		haveMoneyItem:RightLabel('~g~' .. vendingData.currentProfit .. '$')
		moneyManagement.SubMenu:AddItem(haveMoneyItem)

		local getMoney = NativeUI.CreateItem(Translation[Config.Locale]['payout_confirm'], '')
		moneyManagement.SubMenu:AddItem(getMoney)

		getMoney.Activated = function(sender, index)
			local insertedAmount = CreateDialog(Translation[Config.Locale]['how_much_pay_out'])
			if insertedAmount ~= nil and tonumber(insertedAmount) then
				if tonumber(insertedAmount) > 0 and tonumber(insertedAmount) <= vendingData.currentProfit then
					TriggerServerEvent('myVending:getRevenue', vendingID, vendingData.currentProfit, tonumber(insertedAmount))
					ShowNotification('~g~$' .. insertedAmount .. Translation[Config.Locale]['payout_complete'])
					_menuPool:CloseAllMenus()
					Citizen.Wait(250)
					openManageMenu(vendingID)
					-- auszahlen
				else
					ShowNotification(Translation[Config.Locale]['payout_impossible'])
				end
				
			end
		end

		local spacer1 = NativeUI.CreateItem('~b~', '')
		manageMenu:AddItem(spacer1)

		local myItemsTitle = NativeUI.CreateItem(Translation[Config.Locale]['items2'], '')
		manageMenu:AddItem(myItemsTitle)

		
		-- ESX.TriggerServerCallback('myVending:getVendingItems', function(vendingItems)
		print(#vendingItems)
		if vendingItems ~= nil and #vendingItems > 0 then
			for k, v in pairs(vendingItems) do
				local itemSell = NativeUI.CreateItem('- ' .. v.itemlabel .. ' (~s~' .. v.amount .. 'x~s~)', Translation[Config.Locale]['click_remove2'])
				itemSell:RightLabel('$' .. v.price)
				manageMenu:AddItem(itemSell)

				itemSell.Activated = function(sender, item, index)
					-- restore item
					TriggerServerEvent('myVending:giveItemBack', vendingID, v.itemname, v.amount)
					ShowNotification('~w~' .. v.amount .. 'x ' .. v.itemlabel .. Translation[Config.Locale]['took_from_vending'])
					_menuPool:CloseAllMenus()
					Citizen.Wait(250)
					openManageMenu(vendingID)
				end
			end
		end
		-- end, vendingID)

		local addItemSub = _menuPool:AddSubMenu(manageMenu, Translation[Config.Locale]['add_item'])

		addItemSub.SubMenu:SetBannerSprite(background, true)

		ESX.TriggerServerCallback('myVending:getPlayerInventory', function(invitems)
			-- print(#invitems)
			if invitems ~= nil and #invitems > 0 then
				for k, v in pairs(invitems) do
					if v.count ~= 0 then
						local inventoryItemEntry = _menuPool:AddSubMenu(addItemSub.SubMenu, v.label, Translation[Config.Locale]['click_add'] .. v.label .. Translation[Config.Locale]['click_add2'])

						inventoryItemEntry.SubMenu:SetBannerSprite(background, true)

						inventoryItemEntry.SubMenu.ParentItem:RightLabel(v.count .. 'x')
						
						local currPrice = 1
						local priceItem = NativeUI.CreateItem(Translation[Config.Locale]['price'], '')
						priceItem:RightLabel('~s~' .. currPrice .. '$')
						inventoryItemEntry.SubMenu:AddItem(priceItem)

						priceItem.Activated = function(sender, index)
							local newPrice = CreateDialog('Preis ändern')
							if newPrice ~= nil and tonumber(newPrice) and tonumber(newPrice) > 0 then
								currPrice = newPrice
								priceItem:RightLabel('~s~' .. currPrice .. '$')
							end
						end


						local currAmount = v.count
						local amountItem = NativeUI.CreateItem(Translation[Config.Locale]['amount'], '')
						amountItem:RightLabel(currAmount .. 'x')
						inventoryItemEntry.SubMenu:AddItem(amountItem)

						amountItem.Activated = function(sender, index)
							local newAmount = CreateDialog(Translation[Config.Locale]['change_amount'])
							if newAmount ~= nil and tonumber(newAmount) and tonumber(newAmount) > 0 and tonumber(newAmount) <= v.count then
								currAmount = newAmount
								amountItem:RightLabel(currAmount .. 'x')
							end
						end

						local confirmItem = NativeUI.CreateItem(Translation[Config.Locale]['confirm_add_item'], '')
						confirmItem:RightLabel('~g~→→→')
						inventoryItemEntry.SubMenu:AddItem(confirmItem)

						confirmItem.Activated = function(sender, index)
							-- print('add ' .. v.name .. ' (' .. currAmount .. 'x) for $' .. currPrice)
							if Config.ignoreAllowedItems then
								TriggerServerEvent('myVending:addItemToVending', vendingID, v.name, v.label, currAmount, currPrice)
								_menuPool:CloseAllMenus()
								Citizen.Wait(250)
								ShowNotification('~w~' .. currAmount .. 'x ' .. v.label .. Translation[Config.Locale]['added_to_vending'])
								openManageMenu(vendingID)
							else
								if Table_Contains(allowedItems, v.name) then
									TriggerServerEvent('myVending:addItemToVending', vendingID, v.name, v.label, currAmount, currPrice)
									_menuPool:CloseAllMenus()
									Citizen.Wait(250)
									ShowNotification('~w~' .. currAmount .. 'x ' .. v.label .. Translation[Config.Locale]['added_to_vending'])
									openManageMenu(vendingID)
								else
									ShowNotification(Translation[Config.Locale]['license_required'])
								end
							end
						end

					end
				end
			else
				local noitems = NativeUI.CreateItem(Translation[Config.Locale]['no_items'], '')
				addItemSub.SubMenu:AddItem(noitems)
			end
			_menuPool:MouseControlsEnabled (false)
			_menuPool:RefreshIndex()
		end)

		local spacer2 = NativeUI.CreateItem('~b~', '')
		manageMenu:AddItem(spacer2)

		local licensesSubMenu = _menuPool:AddSubMenu(manageMenu, Translation[Config.Locale]['licenses'], Translation[Config.Locale]['unlock_licenses'])

		licensesSubMenu.SubMenu:SetBannerSprite(background, true)

		licensesSubMenu.SubMenu.ParentItem:RightLabel('~b~→→→')
		-- sowas wie alkohollizenz

		if vendingData.licenses ~= nil and #vendingData.licenses > 0 then
			for k, v in pairs(Config.Licenses) do

				-- check if machine has license
				for k2, v2 in pairs(vendingData.licenses) do
					if v.type == v2 then
						local licenseItemOn = NativeUI.CreateItem(v.label, '')
						licenseItemOn:SetRightBadge(BadgeStyle.Tick)
						licensesSubMenu.SubMenu:AddItem(licenseItemOn)
						break
					elseif k2 == #vendingData.licenses then
						local licenseItemOff = NativeUI.CreateItem('~c~' .. v.label, '')
						licenseItemOff:RightLabel('~o~$' .. v.price)
						licensesSubMenu.SubMenu:AddItem(licenseItemOff)

						licenseItemOff.Activated = function(sender, index)
							ESX.TriggerServerCallback('myVending:hasEnoughMoney', function(hasEnoughMoney)
								if hasEnoughMoney then
									ShowNotification(Translation[Config.Locale]['license_unlocked'] .. v.label)
									TriggerServerEvent('myVending:buyLicense', vendingID, v.type, v.price, false)
									_menuPool:CloseAllMenus()
									Citizen.Wait(250)
									openManageMenu(vendingID)
								else
									ShowNotification(Translation[Config.Locale]['not_enough_money'])
								end
							
							end, v.price)
						end
					end
				end

			end
		else
			-- vending has no licenses at all
			for k, v in pairs(Config.Licenses) do
				local licenseItemOff = NativeUI.CreateItem('~c~' .. v.label, '')
				licenseItemOff:RightLabel('~r~$' .. v.price)
				licensesSubMenu.SubMenu:AddItem(licenseItemOff)

				licenseItemOff.Activated = function(sender, index)
					ESX.TriggerServerCallback('myVending:hasEnoughMoney', function(hasEnoughMoney)
						if hasEnoughMoney then
							ShowNotification(Translation[Config.Locale]['license_unlocked'] .. v.label)
							TriggerServerEvent('myVending:buyLicense', vendingID, v.type, v.price, true)
							_menuPool:CloseAllMenus()
							Citizen.Wait(250)
							openManageMenu(vendingID)
						else
							ShowNotification(Translation[Config.Locale]['not_enough_money'])
						end
					
					end, v.price)
				end
			end
		end
		
		if Config.useLog then
			local logSubMenu = _menuPool:AddSubMenu(manageMenu, Translation[Config.Locale]['log'], nil)
			logSubMenu.SubMenu:SetBannerSprite(background, true)
			logSubMenu.SubMenu.ParentItem:RightLabel('~b~→→→')
			

			ESX.TriggerServerCallback('myVending:getLog', function(logEntries)
				print(logEntries)
				if logEntries ~= nil and #logEntries > 0 then
					for k, v in pairs(logEntries) do
						local logItem = NativeUI.CreateItem('~y~' .. v.timestamp .. '~s~: ' .. v.amount .. 'x ' ..  v.itemlabel, '')
						logItem:RightLabel('~g~' .. v.revenue .. '$')
						logSubMenu.SubMenu:AddItem(logItem)
					end
					

				end
			
			end, vendingID)
		end

		local sellVendingSub = _menuPool:AddSubMenu(manageMenu, Translation[Config.Locale]['sell_vending'], Translation[Config.Locale]['sell_vending_desc2'] .. currVending.price * Config.SellMultiplier .. Translation[Config.Locale]['sell_vending_desc3'])

		sellVendingSub.SubMenu:SetBannerSprite(background, true)

		sellVendingSub.SubMenu.ParentItem:SetRightBadge(BadgeStyle.Alert)

		local confirmItem = NativeUI.CreateItem(Translation[Config.Locale]['confirm'], Translation[Config.Locale]['confirm_desc'])
		sellVendingSub.SubMenu:AddItem(confirmItem)

		confirmItem.Activated = function(sender, index)
			TriggerServerEvent('myVending:sellMachine', vendingID, currVending.price * Config.SellMultiplier)
			_menuPool:CloseAllMenus()
			ShowNotification(Translation[Config.Locale]['vending_sold'] .. currVending.price * Config.SellMultiplier .. '$')
		end

		manageMenu:Visible(true)
		_menuPool:MouseControlsEnabled (false)

	end, vendingID)

end


Table_Contains = function(table, value)
    for k, v in pairs(table) do
        if v == value then
            return true
        end
    end
    return false
end


has_License = function(licenses, licensename)
	for k, v in pairs(licenses) do
		if v.type == licensename then
			return true
		end
	end
	return false
end

function debug(msg)
	print(msg)
end

function showPictureNotification(icon, msg, title, subtitle)
    SetNotificationTextEntry("STRING")
    AddTextComponentString(msg);
    SetNotificationMessage(icon, icon, true, 1, title, subtitle);
    DrawNotification(false, true);
end

function showInfobar(msg)

	CurrentActionMsg  = msg
	SetTextComponentFormat('STRING')
	AddTextComponentString(CurrentActionMsg)
	DisplayHelpTextFromStringLabel(0, 0, 1, -1)

end

function CreateDialog(OnScreenDisplayTitle_shopmenu) --general OnScreenDisplay for KeyboardInput
	if Config.useOxInputs then
		local input = lib.inputDialog('Automat', {
			{ type = "input", label = OnScreenDisplayTitle_shopmenu }
		})
		if input == nil then
			return nil
		else
			return input[1]
		end
	else

		AddTextEntry(OnScreenDisplayTitle_shopmenu, OnScreenDisplayTitle_shopmenu)
		DisplayOnscreenKeyboard(1, OnScreenDisplayTitle_shopmenu, "", "", "", "", "", 32)
		while (UpdateOnscreenKeyboard() == 0) do
			DisableAllControlActions(0);
			Wait(0);
		end
		if (GetOnscreenKeyboardResult()) then
			local displayResult = GetOnscreenKeyboardResult()
			return displayResult
		end
	end
end

function ShowNotification(text)
	SetNotificationTextEntry('STRING')
    AddTextComponentString(text)
	DrawNotification(false, true)
end