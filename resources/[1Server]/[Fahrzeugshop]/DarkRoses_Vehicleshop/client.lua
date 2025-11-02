ESX = nil


Citizen.CreateThread(function()
	if Config.useESXExports then
		ESX = exports["es_extended"]:getSharedObject()
	else
		while ESX == nil do
			TriggerEvent(Config.ESXEvent, function(obj) ESX = obj end)
			Citizen.Wait(0)
		end
	end
	

    while ESX.GetPlayerData().job == nil do
        Citizen.Wait(100)
    end

    ESX.PlayerData = ESX.GetPlayerData()
end)

_menuPool = NativeUI.CreatePool()

local isNearCardealer = false
local isAtCardealer = false
local isNearShowroom = false
local currentCardealer 

local isNPCLoaded = false
local NPCPed
local lastPedModel
local lastNPCID = 0
local oxTargetOptions = {}

-- Performance-Optimierung: Globale Variable um zu tracken ob Spieler in der Nähe ist
local isNearAnyShop = false

-- Performance-Optimierung: Funktion um Distanz-Checks zu optimieren
local function getDistanceToShop(shop, playerLocation)
	return Vdist(playerLocation, shop.location.x, shop.location.y, shop.location.z)
end

local cardealerMenu
local spawnedVehicle

local cam

local favouriteVehicles
local categorySubMenu
local brandsSubMenu

local isInTestDrive = false
local remainingTestDriveTime = 0
local testDriveVehicle
local testDrivePlate

local isNearSellZone = false
local isAtSellZone = false

local mapBlips = {}
local itemsAddedFor = {}

-- Blips

Citizen.CreateThread(function()
	Citizen.Wait(1000)
	refreshBlips()
end)

RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
    ESX.PlayerData = xPlayer
    print('registered Job: ' .. xPlayer.job.name)
	refreshBlips()
end)

RegisterNetEvent('esx:setJob')
AddEventHandler('esx:setJob', function(job)
	ESX.PlayerData.job = job
    Citizen.Wait(100)
    refreshBlips()
end)

function refreshBlips()

	for k, v in pairs(mapBlips) do
		RemoveBlip(v)
	end

	ESX.TriggerServerCallback('myVehicleshop:getJob', function(jobname)
		for k, v in pairs(Config.vehicleShops) do
			local hasJobAccess = false
			if v.requiredJob ~= nil and #v.requiredJob > 0 then
				for k2, v2 in pairs(v.requiredJob) do
					if v2 == jobname then
						hasJobAccess = true
						break
					end

				end
			end

			if v.blip ~= nil and not v.blip.hide then
				if (hasJobAccess) or (v.requiredJob == nil and v.blip ~= nil and not v.blip.hide) then
					local blip = AddBlipForCoord(v.location.x, v.location.y)
					SetBlipSprite (blip, v.blip.Sprite)
					SetBlipColour (blip, v.blip.Color)
					SetBlipDisplay(blip, v.blip.Display)
					SetBlipScale  (blip, v.blip.Scale)
					SetBlipAsShortRange(blip, true)
				
					BeginTextCommandSetBlipName("STRING")
					AddTextComponentString(v.name)
					EndTextCommandSetBlipName(blip)
					table.insert(mapBlips, blip)
				end
			end
		end
	end)
end

-- blips end


RegisterCommand('importFromVehicles', function(source, args, rawCommand)
	ESX.TriggerServerCallback('myVehicleshop:importFromVehicles', function(vehicles_import)

		for k, v in pairs(vehicles_import) do
			local manufacturerLabel = firstToUpper(string.lower(GetMakeNameFromVehicleModel(v.model)))
			print(manufacturerLabel .. ' ' .. v.name)
			print(' -- ')
			local cat = string.upper(v.category)
			TriggerServerEvent('myVehicleshop:addToDatabase', cat, manufacturerLabel, v.name, v.model, v.price)
		end


	end)
end, false)

-- RegisterCommand('addVehicle', function(source, args, rawCommand)
-- 	local category = string.upper(args[1])
-- 	local spawnName = args[2]
-- 	local modelLabel = args[3]
-- 	local price = args[4]
-- 	local manufacturer =  firstToUpper(string.lower(GetMakeNameFromVehicleModel(spawnName)))
-- 	TriggerServerEvent('myVehicleshop:addToDatabase', category, manufacturer, modelLabel, spawnName, price)
-- 	ShowNotification(category .. ' ' .. spawnName .. ' ' .. modelLabel .. ' ' .. price .. ' ' .. manufacturer)
-- end, false)

Citizen.CreateThread(function()

	while true do

		local playerPed = PlayerPedId()
		local playerLocation = GetEntityCoords(playerPed)

		isNearCardealer = false
		isAtCardealer = false
		isNearShowroom = false
		isNearSellZone = false
		isAtSellZone = false

		local closestDistance = 10000
		isNearAnyShop = false

		for k, v in pairs(Config.vehicleShops) do
			-- Performance-Optimierung: Erst Hauptdistanz prüfen
			local distance = getDistanceToShop(v, playerLocation)
			
			if distance < closestDistance then
				closestDistance = distance
				currentCardealer = v
				currentCardealer.id = k
			end

			-- Performance-Optimierung: Nur weitere Berechnungen wenn in der Nähe
			if distance < 25.0 then -- Erweitert um 5 Einheiten für bessere Performance
				local distanceShowroom = Vdist(playerLocation, v.showroom.x, v.showroom.y, v.showroom.z)
				local distanceSellZone = Vdist(playerLocation, v.sellZone.x, v.sellZone.y, v.sellZone.z)
				
				if distance < 20.0 or distanceSellZone < 20.0 or distanceShowroom < 5.0 then
					isNearAnyShop = true
					local hasJobAccess = false
					if v.requiredJob ~= nil and #v.requiredJob > 0 then
						for k2, v2 in pairs(v.requiredJob) do
							if ESX.PlayerData ~= nil and ESX.PlayerData.job ~= nil and ESX.PlayerData.job.name == v2 then
								hasJobAccess = true
								break
							end
						end
					end
					if (v.requiredJob == nil) or (hasJobAccess) then
						if distanceShowroom < 5.0 then
							isNearShowroom = true
						end

						if distanceSellZone < 2.5 then
							isNearSellZone = true
							isAtSellZone = true
						elseif distanceSellZone < 20.0 then
							isNearSellZone = true
						end

						if distance < 1.5 then
							isNearCardealer = true
							isAtCardealer = true
						elseif distance < 20.0 then
							isNearCardealer = true
						end
					end
				end
			end
		end

		if isNearCardealer then
			if currentCardealer ~= nil and isNPCLoaded and lastNPCID ~= currentCardealer.id then
				-- Entferne Ox_Target Optionen vor dem Löschen des alten NPCs
				if Config.useOxTarget then
					removeOxTargetOptions(lastNPCID)
				end
				DeleteEntity(NPCPed)
				SetModelAsNoLongerNeeded(GetHashKey(lastPedModel))
				isNPCLoaded = false
			end

			-- print('check: ' .. tostring(currentCardealer))
			-- print(currentCardealer.useNPC)
			-- print(lastNPCID)
			-- print(currentCardealer.id)
			if currentCardealer ~= nil and currentCardealer.useNPC and (lastNPCID ~= currentCardealer.id) then
				lastNPCID = currentCardealer.id
				RequestModel(GetHashKey(currentCardealer.pedModel))
				while not HasModelLoaded(GetHashKey(currentCardealer.pedModel)) do
					Wait(1)
				end
				NPCPed = CreatePed(4, GetHashKey(currentCardealer.pedModel), currentCardealer.npc.x, currentCardealer.npc.y, currentCardealer.npc.z - 1.0, currentCardealer.npc.rot, false, true)
				FreezeEntityPosition(NPCPed, true)	
				SetEntityHeading(NPCPed, currentCardealer.npc.rot)
				SetEntityInvincible(NPCPed, true)
				SetBlockingOfNonTemporaryEvents(NPCPed, true)
				lastPedModel = currentCardealer.pedModel                 
				isNPCLoaded = true
				
				-- Ox_Target Integration
				if Config.useOxTarget then
					createOxTargetOptions(currentCardealer)
				end
			end
		end

		if (not isNearCardealer and isNPCLoaded) then
			-- Entferne Ox_Target Optionen vor dem Löschen des NPCs
			if Config.useOxTarget then
				removeOxTargetOptions(lastNPCID)
			end
			DeleteEntity(NPCPed)
			SetModelAsNoLongerNeeded(GetHashKey(lastPedModel))
			isNPCLoaded = false
			lastNPCID = 0
		end

		-- Performance-Optimierung: Dynamische Wait-Zeit basierend auf Distanz
		if isNearAnyShop then
			Citizen.Wait(350) -- Normale Geschwindigkeit wenn in der Nähe
		elseif closestDistance > 100.0 then
			Citizen.Wait(2000) -- Sehr langsam wenn weit weg
		elseif closestDistance > 50.0 then
			Citizen.Wait(1000) -- Langsam wenn mittelweit weg
		else
			Citizen.Wait(500) -- Mittlere Geschwindigkeit
		end
	end

end)

Citizen.CreateThread(function()
	while true do
		-- Performance-Optimierung: Nur ausführen wenn in der Nähe von Shops oder Menüs offen sind
		local shouldProcess = isNearCardealer or isNearShowroom or isNearSellZone or _menuPool:IsAnyMenuOpen() or isInTestDrive or (spawnedVehicle ~= nil)

		if shouldProcess then
			if isNearCardealer then
				if currentCardealer.useMarker then
					DrawMarker(27, currentCardealer.location.x, currentCardealer.location.y, currentCardealer.location.z - 0.98, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0*1.2, 1.0*1.2, 1.0, 255, 50, 0, 75, false, false, 2, false, false, false, false)
				end
			end

			if isNearSellZone then
				DrawMarker(1, currentCardealer.sellZone.x, currentCardealer.sellZone.y, currentCardealer.sellZone.z - 0.98, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0*2.75, 1.0*2.75, 1.0, 255, 50, 0, 75, false, false, 2, false, false, false, false)
			end

			if isAtCardealer then
				-- Zeige nur Infobar wenn Ox_Target nicht verwendet wird
				if not Config.useOxTarget then
					showInfobar(Translation[Config.Locale]['infobar_npc'])
					if IsControlJustReleased(0, Config.AccessKey) then
						openCardealerMenu()
					end
				end
			end

			if isNearShowroom and Config.openCardealerInShowroom then
				-- Zeige nur Infobar wenn Ox_Target nicht verwendet wird
				if not Config.useOxTarget then
					showInfobar(Translation[Config.Locale]['infobar_npc'])
					if IsControlJustReleased(0, Config.AccessKey) then
						openCardealerMenu()
					end
				end
			end

			if isAtSellZone then
				if isInTestDrive then
					showInfobar(Translation[Config.Locale]['end_testdrive'])
					if IsControlJustReleased(0, 38) then
						endDriveExp(true)
					end
				else
					if IsPedInAnyVehicle(PlayerPedId(), true) then
						showInfobar(Translation[Config.Locale]['sell_vehicle'])
						if IsControlJustReleased(0, 38) then
							ESX.TriggerServerCallback('myVehicleshop:checkIfVehicleIsYours', function(isOwned)

								local differentOwner = nil
								local awaitingResult
			
								awaitingResult = true
								ESX.TriggerServerCallback('myVehicleshop:checkIfVehicleHasSocietyIdentifier', function(hasSocietyIdentifier, societyIdentifier)
									if hasSocietyIdentifier then
										ESX.TriggerServerCallback('myVehicleshop:getJob', function(jobname)
											local jobSociety = 'society_' .. jobname
											--print(societyIdentifier .. ' ' .. jobSociety)
											if societyIdentifier == jobSociety then
												isOwned = true
												differentOwner = societyIdentifier
											end
											awaitingResult = false
										end)
									else
										awaitingResult = false
									end
								end, GetVehicleNumberPlateText(GetVehiclePedIsIn(PlayerPedId())))
								
								while awaitingResult do
									Citizen.Wait(50)
								end
			
								if isOwned then
									-- open sell menu
									openVehicleSellMenu(differentOwner)
								else
									ShowNotification(Translation[Config.Locale]['vehicle_is_not_yours'])
								end
							end, GetVehicleNumberPlateText(GetVehiclePedIsIn(PlayerPedId())))
						end
					end
				end
			end

			-- NativeUI Process menus
			if _menuPool:IsAnyMenuOpen() then
				_menuPool:ProcessMenus()

				if cardealerMenu ~= nil and cardealerMenu:Visible() and not isAtCardealer and not isNearShowroom then
					_menuPool:CloseAllMenus()
				end
			end
			

			-- disable the cam when player is not in selection
			--if cardealerMenu ~= nil and favouriteVehicles ~= nil and categorySubMenu ~= nil and brandsSubMenu ~= nil then
			if cardealerMenu ~= nil then
				--if (not (favouriteVehicles.SubMenu:Visible() or categorySubMenu.SubMenu:Visible() or brandsSubMenu.SubMenu:Visible())) then -- deckt die category submenus etc. nicht mit ab
				if cardealerMenu:Visible() then
					if cam ~= nil and IsCamActive(cam) then
						SetCamActive(cam, false)
						DestroyCam(cam, true)
						RenderScriptCams(false, true, 500, true, true)
					end

					if spawnedVehicle ~= nil then
						deleteVehicle(spawnedVehicle)
					end

					if Config.teleportBackOnExit then
						if not isAtCardealer then
							local teleportLocation = currentCardealer.teleportBackLocation or currentCardealer.npc or currentCardealer.location
							SetEntityCoords(PlayerPedId(), teleportLocation.x, teleportLocation.y, teleportLocation.z)
						end
					end
				end
			end

			-- check if player leaves vehicle
			if _menuPool:IsAnyMenuOpen() and IsDisabledControlPressed(0, 75) then
				if cam ~= nil and IsCamActive(cam) then
					SetCamActive(cam, false)
					DestroyCam(cam, true)
					RenderScriptCams(false, true, 1000, true, true)
				end

				if spawnedVehicle ~= nil then
					deleteVehicle(spawnedVehicle)
				end

				if Config.teleportBackOnExit then
					if not isAtCardealer then
						local teleportLocation = currentCardealer.teleportBackLocation or currentCardealer.npc or currentCardealer.location
						SetEntityCoords(PlayerPedId(), teleportLocation.x, teleportLocation.y, teleportLocation.z)
					end
				end
			end
			--
			
			if spawnedVehicle ~= nil then
				if IsDisabledControlPressed(0, 174) then
					local rot = GetEntityHeading(spawnedVehicle)
					SetEntityHeading(spawnedVehicle, rot+1.0)
				elseif IsDisabledControlPressed(0, 175) then
					local rot = GetEntityHeading(spawnedVehicle)
					SetEntityHeading(spawnedVehicle, rot-1.0)
				end
				
			end

			if isInTestDrive then
				text('~y~' .. remainingTestDriveTime .. Translation[Config.Locale]['countdown'])
			end

			Citizen.Wait(1) -- Schnelle Verarbeitung wenn aktiv
		else
			Citizen.Wait(500) -- Langsamere Verarbeitung wenn nicht aktiv
		end
	end
end)


function openVehicleSellMenu(societyIdentifier)
	local sellMenu = NativeUI.CreateMenu('', nil)
	_menuPool:Add(sellMenu)
	local background
	if currentCardealer.banner ~= nil then
		background = Sprite.New(currentCardealer.banner.dict, currentCardealer.banner.bannername, 0, 0, 512, 128)
	else
		background = Sprite.New(Config.defaultBanner.dict, Config.defaultBanner.bannername, 0, 0, 512, 128)
	end
	 
	sellMenu:SetBannerSprite(background, true)

	local playerVehicle = GetVehiclePedIsIn(PlayerPedId())
	local vehicleModel = GetEntityModel(playerVehicle)
	

	ESX.TriggerServerCallback('myVehicleshop:getAllShopVehicles', function(vehicles)
		local sellPrice = calculateSellPrice(vehicles, vehicleModel)
		local realSellPrice = sellPrice * Config.SellMultiplier 

		local sellPriceItem = NativeUI.CreateItem(Translation[Config.Locale]['price_sell'], '~b~')
		sellPriceItem:RightLabel(reformatInt(realSellPrice) .. '$')
		sellMenu:AddItem(sellPriceItem)

		local prefixSell = '~g~'
		if realSellPrice == 0 then
			prefixSell = '~c~'
		end

		local sellItem = NativeUI.CreateItem(prefixSell .. Translation[Config.Locale]['sell_button'], '~b~')
		sellItem:RightLabel(prefixSell .. '→→→')
		sellMenu:AddItem(sellItem)

		if realSellPrice ~= 0 then
			sellItem.Activated = function(sender, index)
				-- sell vehicle
				_menuPool:CloseAllMenus()
				if societyIdentifier ~= nil then
					ESX.TriggerServerCallback('myVehicleshop:getJob', function(jobname, jobgrade)
						if Config.gradesAllowedForSocietyMoney ~= nil and #Config.gradesAllowedForSocietyMoney > 0 then
							for j, allowed_grade in pairs(Config.gradesAllowedForSocietyMoney) do
								if allowed_grade == jobgrade then

									-- access to sell society vehicle
									TriggerServerEvent('myVehicleshop:sellVehicle', GetVehicleNumberPlateText(playerVehicle), realSellPrice, societyIdentifier)
									showPictureNotification(currentCardealer.notificationPicture, Translation[Config.Locale]['vehicle_sold'] .. realSellPrice .. Translation[Config.Locale]['vehicle_sold2'], currentCardealer.name, '')
									deleteVehicle(playerVehicle)
									

									break
								elseif j == #Config.gradesAllowedForSocietyMoney then
									ShowNotification(Translation[Config.Locale]['vehicle_is_not_yours'])
								end
							end
						else
							ShowNotification(Translation[Config.Locale]['vehicle_is_not_yours'])
						end
					end)
				else
					-- non society vehicle
					showPictureNotification(currentCardealer.notificationPicture, Translation[Config.Locale]['vehicle_sold_non_society'] .. realSellPrice .. Translation[Config.Locale]['vehicle_sold_non_society2'], currentCardealer.name, '')
					TriggerServerEvent('myVehicleshop:sellVehicle', GetVehicleNumberPlateText(playerVehicle), realSellPrice, societyIdentifier)
					deleteVehicle(playerVehicle)
				end
				
				


			end
		end
		_menuPool:RefreshIndex()
	end)

	sellMenu:Visible(true)
	_menuPool:MouseControlsEnabled (false)


end


function openCardealerMenu()

	--_menuPool:Remove()
	if cardealerMenu ~= nil then
		print('clear vs')
		cardealerMenu:Clear()
	end
	collectgarbage()
	itemsAddedFor = {}

	cardealerMenu = NativeUI.CreateMenu('', nil)
	_menuPool:Add(cardealerMenu)

	local background
	if currentCardealer.banner ~= nil then
		background = Sprite.New(currentCardealer.banner.dict, currentCardealer.banner.bannername, 0, 0, 512, 128)
	else
		background = Sprite.New(Config.defaultBanner.dict, Config.defaultBanner.bannername, 0, 0, 512, 128)
	end
	 
	cardealerMenu:SetBannerSprite(background, true)

	ESX.TriggerServerCallback('myVehicleshop:getAllShopVehicles', function(vehicles)

		ESX.TriggerServerCallback('myVehicleshop:getFavouriteVehicles', function(markedVehiclesTable)
		
			-- table with vehicles in this cardealer
			local vehiclesInCardealer = {}

			for k, veh in pairs(vehicles) do
				for k2, currentClassAllowed in pairs(currentCardealer.classes) do
					local vehCategoryString = tostring(veh.category)
					local currentCategoryString = tostring(currentClassAllowed)

					if vehCategoryString:upper() == currentCategoryString:upper() then
						veh.isFavourite = isVehicleMarked(markedVehiclesTable, veh.id)
						if veh.grade ~= nil and ESX.PlayerData ~= nil and ESX.PlayerData.job.grade ~= nil and veh.grade <= ESX.PlayerData.job.grade then
							table.insert(vehiclesInCardealer, veh)
						end
						--table.insert(vehiclesInCardealer, veh)
						--print('Added ' .. veh.vehicle)
					end
				end
			end

			-- favourites
			favouriteVehicles = _menuPool:AddSubMenu(cardealerMenu, Translation[Config.Locale]['favourties'])
			favouriteVehicles.SubMenu:SetBannerSprite(background, true)
			cardealerMenu.Items[1]:SetLeftBadge(BadgeStyle.Star)	

			local favCount = 0
			local favVehicles = {}
			for k, v in pairs(vehiclesInCardealer) do
				if v.isFavourite then
					table.insert(favVehicles, v)
					favCount = favCount + 1

					local vehicleLabel = v.manufacturer .. ' ' .. v.vehicle
					local vehicleSubmenu = _menuPool:AddSubMenu(favouriteVehicles.SubMenu, vehicleLabel)
					vehicleSubmenu.SubMenu:SetBannerSprite(background, true)
					favouriteVehicles.SubMenu.Items[favCount]:RightLabel('$' .. reformatInt(v.price))
					favouriteVehicles.SubMenu.Items[favCount]:SetLeftBadge(BadgeStyle.Star)

					vehicleSubmenu.SubMenu.ParentItem.Activated = function(sender, index)
						if Config.loadVehicleOnClick then
							spawnVehicleLocal(GetHashKey(v.model), currentCardealer.showroom, v.livery)
						end
						if #vehicleSubmenu.SubMenu.Items == 0 then
							createVehicleOverview(v, vehicleSubmenu, markedVehiclesTable)
						end
					end
					--
				end
			end

			favouriteVehicles.SubMenu.OnIndexChange = function(sender, index)
				local vehicleModel = favVehicles[index].model
				if not Config.loadVehicleOnClick then
					spawnVehicleLocal(GetHashKey(vehicleModel), currentCardealer.showroom, favVehicles[index].livery)
				end
			end

			-- categories
			local allCategories = getAllCategories(vehiclesInCardealer)

			categorySubMenu = _menuPool:AddSubMenu(cardealerMenu, Translation[Config.Locale]['categories'])
			categorySubMenu.SubMenu:SetBannerSprite(background, true)
			cardealerMenu.Items[2]:RightLabel('~p~→→→')

			for k, v in pairs(allCategories) do

				local catSubmenu = _menuPool:AddSubMenu(categorySubMenu.SubMenu, v)
				catSubmenu.SubMenu:SetBannerSprite(background, true)
				
				categorySubMenu.SubMenu.Items[k]:RightLabel('~b~→→→')

				catSubmenu.SubMenu.ParentItem.Activated = function(sender, index)
					if #catSubmenu.SubMenu.Items == 0 then
						local vehiclesInCat = getVehiclesFromCategory(vehiclesInCardealer, v)
						for k2, v2 in pairs(vehiclesInCat) do

							local vehicleLabel = v2.manufacturer .. ' ' .. v2.vehicle
							local vehicleSubmenu = _menuPool:AddSubMenu(catSubmenu.SubMenu, vehicleLabel)
							vehicleSubmenu.SubMenu:SetBannerSprite(background, true)
							catSubmenu.SubMenu.Items[k2]:RightLabel('$' .. reformatInt(v2.price))
							if v2.isFavourite then
								catSubmenu.SubMenu.Items[k2]:SetLeftBadge(BadgeStyle.Star)
							end

							-- vehicle overview
							vehicleSubmenu.SubMenu.ParentItem.Activated = function(sender, index)
								if Config.loadVehicleOnClick then
									spawnVehicleLocal(GetHashKey(v2.model), currentCardealer.showroom, v2.livery)
								end
								if #vehicleSubmenu.SubMenu.Items == 0 then
									createVehicleOverview(v2, vehicleSubmenu, markedVehiclesTable)
								end
							end
							--createVehicleOverview(v2, vehicleSubmenu, markedVehiclesTable)

							catSubmenu.SubMenu.OnIndexChange = function(sender, index)
								local vehicleModel = vehiclesInCat[index].model
								if not Config.loadVehicleOnClick then
									spawnVehicleLocal(GetHashKey(vehicleModel), currentCardealer.showroom, vehiclesInCat[index].livery)
								end
							end

						end
						_menuPool:RefreshIndex()
					end
				end

			end

			-- car brands
			local allBrands = getAllBrands(vehiclesInCardealer)

			brandsSubMenu = _menuPool:AddSubMenu(cardealerMenu, Translation[Config.Locale]['car_brands'])
			brandsSubMenu.SubMenu:SetBannerSprite(background, true)
			cardealerMenu.Items[3]:RightLabel('~b~→→→')

			for k, v in pairs(allBrands) do

				local brandSub = _menuPool:AddSubMenu(brandsSubMenu.SubMenu, v)
				brandSub.SubMenu:SetBannerSprite(background, true)
				
				brandsSubMenu.SubMenu.Items[k]:RightLabel('~b~→→→')

				brandSub.SubMenu.ParentItem.Activated = function(sender, index)
					if #brandSub.SubMenu.Items == 0 then
						local vehiclesFromBrand = getVehiclesFromBrand(vehiclesInCardealer, v)

						for k2, v2 in pairs(vehiclesFromBrand) do
		
							local vehicleLabel = v2.manufacturer .. ' ' .. v2.vehicle
							local vehicleSubmenu = _menuPool:AddSubMenu(brandSub.SubMenu, vehicleLabel)
							vehicleSubmenu.SubMenu:SetBannerSprite(background, true)
							brandSub.SubMenu.Items[k2]:RightLabel('$' .. reformatInt(v2.price))
							if v2.isFavourite then
								brandSub.SubMenu.Items[k2]:SetLeftBadge(BadgeStyle.Star)
							end
		
							vehicleSubmenu.SubMenu.ParentItem.Activated = function(sender, index)
								--print('submenu item count: ' .. #vehicleSubmenu.SubMenu.Items)
								if Config.loadVehicleOnClick then
									spawnVehicleLocal(GetHashKey(v2.model), currentCardealer.showroom, v2.livery)
								end
								if #vehicleSubmenu.SubMenu.Items == 0 then
									createVehicleOverview(v2, vehicleSubmenu, markedVehiclesTable)
								end
							end
							--createVehicleOverview(v2, vehicleSubmenu, markedVehiclesTable)
							
							brandSub.SubMenu.OnIndexChange = function(sender, index)
								local vehicleModel = vehiclesFromBrand[index].model
								if not Config.loadVehicleOnClick then
									spawnVehicleLocal(GetHashKey(vehicleModel), currentCardealer.showroom, vehiclesFromBrand[index].livery)
								end
							end
						end
					end

				end

			end

			cardealerMenu.OnItemSelect = function(sender, item, index)
				if index == 1 then
					if favVehicles ~= nil and #favVehicles > 0 then
						createShowroomCam()
						local vehicleModel = favVehicles[1].model
						if not Config.loadVehicleOnClick then
							spawnVehicleLocal(GetHashKey(vehicleModel), currentCardealer.showroom, favVehicles[1].livery)
						end
						_menuPool:RefreshIndex()
					end
				end
			end

			categorySubMenu.SubMenu.OnItemSelect = function(sender, item, index)
				local currCat = allCategories[index]
				local vehiclesInCat = getVehiclesFromCategory(vehiclesInCardealer, currCat)
				createShowroomCam()
				local vehicleModel = vehiclesInCat[1].model
				if not Config.loadVehicleOnClick then
					spawnVehicleLocal(GetHashKey(vehicleModel), currentCardealer.showroom, vehiclesInCat[1].livery)
				end
				_menuPool:RefreshIndex()
			end

			brandsSubMenu.SubMenu.OnItemSelect = function(sender, item, index)
				local currBrand = allBrands[index]
				local vehiclesFromBrand = getVehiclesFromBrand(vehiclesInCardealer, currBrand)
				createShowroomCam()
				local vehicleModel = vehiclesFromBrand[1].model
				if not Config.loadVehicleOnClick then
					spawnVehicleLocal(GetHashKey(vehicleModel), currentCardealer.showroom, vehiclesFromBrand[1].livery)
				end
				_menuPool:RefreshIndex()
			end


			_menuPool:RefreshIndex()
			_menuPool:MouseControlsEnabled (false)

		end)


	end)

	cardealerMenu:Visible(true)
	_menuPool:MouseControlsEnabled (false)

end

function createShowroomCam()

	if cam ~= nil or not IsCamActive(cam) then
		cam = CreateCamWithParams("DEFAULT_SCRIPTED_CAMERA", currentCardealer.showroomCam.x, currentCardealer.showroomCam.y, currentCardealer.showroomCam.z, 300.00, 0.00 ,0.00, 70.00, false, 0)
		PointCamAtCoord(cam, currentCardealer.showroom.x, currentCardealer.showroom.y, currentCardealer.showroom.z)
		SetCamActive(cam, true)
		RenderScriptCams(true, false, 1, true, true)
	end

end

local isCurrentlySpawning = false

function spawnVehicleLocal(modelHash, pos, livery)
	while isCurrentlySpawning do
		Wait(100)
	end

	isCurrentlySpawning = true

    if (spawnedVehicle) then
        deleteVehicle(spawnedVehicle)
    end
    Citizen.CreateThread(function()
        local model = modelHash
        RequestModel(model)
        while not HasModelLoaded(model) do
            Citizen.Wait(1)
        end
        spawnedVehicle = CreateVehicle(model, pos.x, pos.y, pos.z-0.4, pos.rot, false, false)
        SetModelAsNoLongerNeeded(model)
        SetVehicleOnGroundProperly(spawnedVehicle)
        SetPedIntoVehicle(PlayerPedId(), spawnedVehicle, - 1)
		-- SetEntityAsMissionEntity(spawnedVehicle, true, true)
        SetVehicleRadioEnabled(spawnedVehicle, false)
        -- SetVehicleEngineOn(spawnedVehicle, false, true, true)
        FreezeEntityPosition(spawnedVehicle, true)
        SetEntityCompletelyDisableCollision(spawnedVehicle, false, true)
        SetEntityHeading(spawnedVehicle,  pos.rot+0.1)
        SetVehicleLightsMode(spawnedVehicle, 2)
        if livery ~= nil and livery > -1 then
            SetVehicleLivery(spawnedVehicle, livery)
        end
		isCurrentlySpawning = false
		-- SetVehicleNumberPlateText(spawnedVehicle, 'CAR')
		--SetVehicleCustomPrimaryColour(spawnedVehicle, 0, 0, 0)
    end)
end

function spawnVehicle(modelHash, pos, forTestDrive, plate)
    Citizen.CreateThread(function()
        local model = modelHash
        RequestModel(model)
        while not HasModelLoaded(model) do
            Citizen.Wait(1)
        end
        veh = CreateVehicle(model, pos.x, pos.y, pos.z-0.4, pos.rot, true, false)
        SetModelAsNoLongerNeeded(model)
        SetVehicleOnGroundProperly(veh)
        SetPedIntoVehicle(PlayerPedId(), veh, - 1)
        SetEntityHeading(veh,  pos.rot+0.1)
		if forTestDrive then
			testDriveVehicle = veh
			SetVehicleNumberPlateText(veh, plate)
			TriggerServerEvent('vehiclekeys:testdrive:givekey', plate, veh)
		else
			SetVehicleNumberPlateText(veh, plate)

			TriggerServerEvent('vehiclekeys:buy:givekey', plate, veh)

			local vehicleProps = ESX.Game.GetVehicleProperties(veh)
			TriggerServerEvent('myVehicleShop:updateVehicleProps', vehicleProps, plate)
		end

		if Config.useLegacyFuel then
			exports["DarkRoses_Gasstation"]:SetFuel(veh, 100)
		end
		
		-- SetVehicleCustomPrimaryColour(spawnedVehicle, 0, 0, 0)
    end)
end

-- function deleteVehicle(veh)
--     TriggerServerEvent("AdvancedParking:deleteVehicle", GetVehicleNumberPlateText(vehicle), true)
--     SetEntityAsMissionEntity(veh, true, true)
--     DeleteVehicle(veh)
-- end

-- function deleteVehicle(vehicle)
--     if (not DoesEntityExist(vehicle)) then return end

--     if (NetworkGetEntityIsNetworked(vehicle)) then
--         TriggerServerEvent("deleteVehicle100Percent", NetworkGetNetworkIdFromEntity(vehicle))
--         return
--     end

-- 	if Config.AdvancedParkingSaveMode then
-- 		TriggerServerEvent("AdvancedParking:deleteVehicle", GetVehicleNumberPlateText(vehicle), true)
-- 	end


--     SetEntityAsMissionEntity(vehicle, true, true)
--     DeleteVehicle(vehicle)
-- end

function deleteVehicle(vehicle)
    if (not DoesEntityExist(vehicle)) then return end

    if (GetResourceState("AdvancedParking") == "started") then
        exports["AdvancedParking"]:DeleteVehicle(vehicle)
        return
    end

    if (NetworkGetEntityIsNetworked(vehicle)) then
        TriggerServerEvent("deleteVehicle100Percent", NetworkGetNetworkIdFromEntity(vehicle))
        return
    end

    SetEntityAsMissionEntity(vehicle, true, true)
    DeleteVehicle(vehicle)
end

function createVehicleOverview(v2, vehicleSubmenu, markedVehiclesTable)
	local background
	if currentCardealer.banner ~= nil then
		background = Sprite.New(currentCardealer.banner.dict, currentCardealer.banner.bannername, 0, 0, 512, 128)
	else
		background = Sprite.New('cardealerbanner', 'motorsportbanner', 0, 0, 512, 128)
	end
	local vehicleLabel = v2.manufacturer .. ' ' .. v2.vehicle

	-- mark as fav
	local markAsFavourite = NativeUI.CreateItem(Translation[Config.Locale]['mark_as_favourite'], '~b~')
	vehicleSubmenu.SubMenu:AddItem(markAsFavourite)
	if v2.isFavourite then
		markAsFavourite:SetRightBadge(BadgeStyle.Star)
	else
		markAsFavourite:SetRightBadge(BadgeStyle.None)
	end

	markAsFavourite.Activated = function(sender, item, index)
		print(#markedVehiclesTable.markedVehicles)
		TriggerServerEvent('myVehicleshop:toggleFavourite', v2.id, markedVehiclesTable.markedVehicles)
		if v2.isFavourite then
			v2.isFavourite = false
			for k3, v3 in pairs(markedVehiclesTable.markedVehicles) do
				if v3 == v2.id then
					table.remove(markedVehiclesTable.markedVehicles, k3)
					break
				end
			end
			markAsFavourite:SetRightBadge(BadgeStyle.None)
			ShowNotification(vehicleLabel .. Translation[Config.Locale]['not_marked_as_favourite'])

		else
			v2.isFavourite = true
			table.insert(markedVehiclesTable.markedVehicles, v2.id)
			markAsFavourite:SetRightBadge(BadgeStyle.Star)
			ShowNotification(vehicleLabel .. Translation[Config.Locale]['marked_as_favourite'])

		end
	end
	--

	local spacerItem = NativeUI.CreateItem('~b~', '~b~')
	vehicleSubmenu.SubMenu:AddItem(spacerItem)

	-- vehicle seats
	local vehicleSeats = GetVehicleModelNumberOfSeats(v2.model)
	local seatsItem = NativeUI.CreateItem(Translation[Config.Locale]['seats'], '~b~')

	local seatsLabelText = '~y~•'
	for i=1, vehicleSeats-1, 1 do
		seatsLabelText = seatsLabelText .. ' •'
	end

	seatsItem:RightLabel(seatsLabelText)
	vehicleSubmenu.SubMenu:AddItem(seatsItem)
	--

	-- max speed
	local vehicleMaxSpeed
	if Config.MileageUnit == 'mph' then
		vehicleMaxSpeed = math.round(GetVehicleModelEstimatedMaxSpeed(v2.model), 2)
	else
		vehicleMaxSpeed = math.round(GetVehicleModelEstimatedMaxSpeed(v2.model) * 3.6, 2)
	end

	local speedItem = NativeUI.CreateItem(Translation[Config.Locale]['speed'], Translation[Config.Locale]['estMaxSpeedDesc'] .. vehicleMaxSpeed .. Translation[Config.Locale][Config.MileageUnit])
	if Config.MileageUnit == 'mph' then
		speedItem:RightLabel(getBenchmarkString('speed', vehicleMaxSpeed * 3.6))
	else
		speedItem:RightLabel(getBenchmarkString('speed', vehicleMaxSpeed))
	end
	vehicleSubmenu.SubMenu:AddItem(speedItem)
	-- 

	-- accleartion
	local vehicleAccleration = math.round(GetVehicleModelAcceleration(v2.model), 2)
	local acclerationItem = NativeUI.CreateItem(Translation[Config.Locale]['acclearation'], '~b~')
	acclerationItem:RightLabel(getBenchmarkString('accleration', vehicleAccleration))
	vehicleSubmenu.SubMenu:AddItem(acclerationItem)
	--

	-- breaking 
	local vehicleBreaking = math.round(GetVehicleModelMaxBraking(v2.model), 2)
	local breakingItem = NativeUI.CreateItem(Translation[Config.Locale]['breaks'], '~b~')
	breakingItem:RightLabel(getBenchmarkString('breaking', vehicleBreaking))
	vehicleSubmenu.SubMenu:AddItem(breakingItem)
	--

	-- handling
	local vehicleTraction = math.round(GetVehicleModelMaxTraction(v2.model), 2)
	local handlingItem = NativeUI.CreateItem(Translation[Config.Locale]['handling'], '~b~')
	handlingItem:RightLabel(getBenchmarkString('traction', vehicleTraction))
	vehicleSubmenu.SubMenu:AddItem(handlingItem)
	--

	-- NEW SECTION: Additional vehicle information from database
	-- Fuel Type
	if v2.fuel_type then
		local fuelTypeItem = NativeUI.CreateItem(Translation[Config.Locale]['fuel_type'], '~b~')
		fuelTypeItem:RightLabel('~b~' .. (v2.fuel_type))
		vehicleSubmenu.SubMenu:AddItem(fuelTypeItem)
	end

	-- Trunk Size
	if v2.trunk_size then
		local trunkSizeItem = NativeUI.CreateItem(Translation[Config.Locale]['trunk_size'], '~b~')
		trunkSizeItem:RightLabel('~b~' .. (v2.trunk_size) .. ' Slots')
		vehicleSubmenu.SubMenu:AddItem(trunkSizeItem)
	end

	-- Trunk Max Weight
	if v2.trunk_max_weight then
		local trunkWeightItem = NativeUI.CreateItem(Translation[Config.Locale]['trunk_max_weight'], '~b~')
		trunkWeightItem:RightLabel('~b~' .. (v2.trunk_max_weight) .. ' kg')
		vehicleSubmenu.SubMenu:AddItem(trunkWeightItem)
	end
	-- END OF NEW SECTION

	local spacerItem2 = NativeUI.CreateItem('~b~', '~b~')
	vehicleSubmenu.SubMenu:AddItem(spacerItem2)

	if currentCardealer.enableTestDrives ~= nil and currentCardealer.enableTestDrives then
		local testDriveSub = _menuPool:AddSubMenu(vehicleSubmenu.SubMenu, Translation[Config.Locale]['test_drive'], '~b~')
		testDriveSub.SubMenu:SetBannerSprite(background, true)

		local cautionItem = NativeUI.CreateItem(Translation[Config.Locale]['caution'], '~b~')
		cautionItem:RightLabel('~o~' .. reformatInt(Config.testDriveCaution) .. '$')
		testDriveSub.SubMenu:AddItem(cautionItem)

		local startTestDrive = NativeUI.CreateItem(Translation[Config.Locale]['start_test_drive'], '~b~')
		-- Check if license is required and available
		if currentCardealer.license ~= nil then
			ESX.TriggerServerCallback('esx_license:checkLicense', function(hasLicense)
				if hasLicense then
					startTestDrive:RightLabel('~g~→→→')
				else
					startTestDrive:RightLabel('~r~Keine Lizenz')
				end
			end, GetPlayerServerId(PlayerId()), currentCardealer.license)
		else
			startTestDrive:RightLabel('~g~→→→')
		end
		testDriveSub.SubMenu:AddItem(startTestDrive)

		startTestDrive.Activated = function(sender, index)
			-- Check license first
			if currentCardealer.license ~= nil then
				ESX.TriggerServerCallback('esx_license:checkLicense', function(hasLicense)
					if hasLicense then
						_menuPool:CloseAllMenus()
						ESX.TriggerServerCallback('myVehicleshop:checkEnoughMoney', function(hasMoney)
							if hasMoney then
								startDriveExp(v2.model)
							else
								ShowNotification(Translation[Config.Locale]['not_enough_money'])
								if cam ~= nil and IsCamActive(cam) then
									SetCamActive(cam, false)
									DestroyCam(cam, true)
									RenderScriptCams(false, true, 500, true, true)
								end
								deleteVehicle(spawnedVehicle)
							end
						end, 'cash', Config.testDriveCaution)
					else
						-- Show notification with custom message if available
						local message = currentCardealer.licenseMessage or Translation[Config.Locale]['no_license']
						ShowNotification(message)
					end    
				end, GetPlayerServerId(PlayerId()), currentCardealer.license)
			else
				-- No license requirement for this shop
				_menuPool:CloseAllMenus()
				ESX.TriggerServerCallback('myVehicleshop:checkEnoughMoney', function(hasMoney)
					if hasMoney then
						startDriveExp(v2.model)
					else
						ShowNotification(Translation[Config.Locale]['not_enough_money'])
						if cam ~= nil and IsCamActive(cam) then
							SetCamActive(cam, false)
							DestroyCam(cam, true)
							RenderScriptCams(false, true, 500, true, true)
						end
						deleteVehicle(spawnedVehicle)
					end
				end, 'cash', Config.testDriveCaution)
			end
		end
	end

	local buyVehicleSub = _menuPool:AddSubMenu(vehicleSubmenu.SubMenu, Translation[Config.Locale]['buy_veh'], '~b~')
	buyVehicleSub.SubMenu:SetBannerSprite(background, true)
	vehicleSubmenu.SubMenu.Items[#vehicleSubmenu.SubMenu.Items]:RightLabel('~g~$' .. reformatInt(v2.price))

	local payCashItem
	if currentCardealer.paymentMethods.cash then
		payCashItem = NativeUI.CreateItem(Translation[Config.Locale]['cash'], '~b~')
		-- Check if license is required and available
		if currentCardealer.license ~= nil then
			ESX.TriggerServerCallback('esx_license:checkLicense', function(hasLicense)
				if hasLicense then
					payCashItem:RightLabel('~g~$' .. reformatInt(v2.price))
				else
					payCashItem:RightLabel('~r~Keine Lizenz')
				end
			end, GetPlayerServerId(PlayerId()), currentCardealer.license)
		else
			payCashItem:RightLabel('~g~$' .. reformatInt(v2.price))
		end
		buyVehicleSub.SubMenu:AddItem(payCashItem)
		_menuPool:MouseControlsEnabled (false)
	end
	local payBlackmoneyItem
	if currentCardealer.paymentMethods.black_money then
		payBlackmoneyItem = NativeUI.CreateItem(Translation[Config.Locale]['black_money'], '~b~')
		-- Check if license is required and available
		if currentCardealer.license ~= nil then
			ESX.TriggerServerCallback('esx_license:checkLicense', function(hasLicense)
				if hasLicense then
					payBlackmoneyItem:RightLabel('~r~$' .. reformatInt(v2.price))
				else
					payBlackmoneyItem:RightLabel('~r~Keine Lizenz')
				end
			end, GetPlayerServerId(PlayerId()), currentCardealer.license)
		else
			payBlackmoneyItem:RightLabel('~r~$' .. reformatInt(v2.price))
		end
		buyVehicleSub.SubMenu:AddItem(payBlackmoneyItem)
		_menuPool:MouseControlsEnabled (false)
	end
	local payBankItem
	if currentCardealer.paymentMethods.bank then
		payBankItem = NativeUI.CreateItem(Translation[Config.Locale]['bank'], '~b~')
		-- Check if license is required and available
		if currentCardealer.license ~= nil then
			ESX.TriggerServerCallback('esx_license:checkLicense', function(hasLicense)
				if hasLicense then
					payBankItem:RightLabel('~g~$' .. reformatInt(v2.price))
				else
					payBankItem:RightLabel('~r~Keine Lizenz')
				end
			end, GetPlayerServerId(PlayerId()), currentCardealer.license)
		else
			payBankItem:RightLabel('~g~$' .. reformatInt(v2.price))
		end
		buyVehicleSub.SubMenu:AddItem(payBankItem)
		_menuPool:MouseControlsEnabled (false)
	end
	local paySocietyItem
	if currentCardealer.paymentMethods.society then
		if ESX.PlayerData ~= nil and ESX.PlayerData.job ~= nil then
			for j, allowed_grade in pairs(Config.gradesAllowedForSocietyMoney) do
				if allowed_grade == ESX.PlayerData.job.grade_name then
					paySocietyItem = NativeUI.CreateItem(Translation[Config.Locale]['society'], '~b~')
					-- Check if license is required and available
					if currentCardealer.license ~= nil then
						ESX.TriggerServerCallback('esx_license:checkLicense', function(hasLicense)
							if hasLicense then
								paySocietyItem:RightLabel('~g~$' .. reformatInt(v2.price))
							else
								paySocietyItem:RightLabel('~r~Keine Lizenz')
							end
						end, GetPlayerServerId(PlayerId()), currentCardealer.license)
					else
						paySocietyItem:RightLabel('~g~$' .. reformatInt(v2.price))
					end
					buyVehicleSub.SubMenu:AddItem(paySocietyItem)
					_menuPool:MouseControlsEnabled (false)
					break
				end	
			end
		end
	end

	buyVehicleSub.SubMenu.OnItemSelect = function(sender, item, index)
		-- Check license first
		if currentCardealer.license ~= nil then
			ESX.TriggerServerCallback('esx_license:checkLicense', function(hasLicense)
				if hasLicense then
					local moneyType

					if item == payCashItem then
						moneyType = 'cash'
					elseif item == payBlackmoneyItem then
						moneyType = 'black_money'
					elseif item == payBankItem then
						moneyType = 'bank'
					elseif item == paySocietyItem then
						moneyType = 'society'
					end

					ESX.TriggerServerCallback('myVehicleshop:checkEnoughMoney', function(hasMoney)
						
						if hasMoney then
							-- buy vehicle
							local newVehiclePlate = GeneratePlate(currentCardealer.platePrefix)
							local vehicleLabel = v2.manufacturer .. ' ' .. v2.vehicle

							_menuPool:CloseAllMenus()
							if cam ~= nil and IsCamActive(cam) then
								SetCamActive(cam, false)
								DestroyCam(cam, true)
								RenderScriptCams(false, true, 1000, true, true)
							end
				
							if spawnedVehicle ~= nil then
								deleteVehicle(spawnedVehicle)
							end

							showPictureNotification(currentCardealer.notificationPicture, Translation[Config.Locale]['vehicle_purchased'] .. vehicleLabel .. ' ~s~(~p~' .. newVehiclePlate .. Translation[Config.Locale]['vehicle_purchased2'], currentCardealer.name, '')
							TriggerServerEvent('myVehicleshop:buyVehicle', moneyType, v2.price, v2.model, newVehiclePlate, vehicleLabel, currentCardealer.defaultGarageID, v2.category)
							TriggerServerEvent('vehiclekeys:server:givekey', newVehiclePlate, v2.model)

							if Config.spawnVehicleAfterPurchase then
								spawnVehicle(GetHashKey(v2.model), currentCardealer.vehicleSpawn, false, newVehiclePlate)
							end
						else
							ShowNotification(Translation[Config.Locale]['not_enough_money'])
						end
					
					end, moneyType, v2.price)
				else
					-- Show notification with custom message if available
					local message = currentCardealer.licenseMessage or Translation[Config.Locale]['no_license']
					ShowNotification(message)
				end    
			end, GetPlayerServerId(PlayerId()), currentCardealer.license)
		else
			-- No license requirement for this shop
			local moneyType

			if item == payCashItem then
				moneyType = 'cash'
			elseif item == payBlackmoneyItem then
				moneyType = 'black_money'
			elseif item == payBankItem then
				moneyType = 'bank'
			elseif item == paySocietyItem then
				moneyType = 'society'
			end

			ESX.TriggerServerCallback('myVehicleshop:checkEnoughMoney', function(hasMoney)
				
				if hasMoney then
					-- buy vehicle
					local newVehiclePlate = GeneratePlate(currentCardealer.platePrefix)
					local vehicleLabel = v2.manufacturer .. ' ' .. v2.vehicle

					_menuPool:CloseAllMenus()
					if cam ~= nil and IsCamActive(cam) then
						SetCamActive(cam, false)
						DestroyCam(cam, true)
						RenderScriptCams(false, true, 1000, true, true)
					end
		
					if spawnedVehicle ~= nil then
						deleteVehicle(spawnedVehicle)
					end

					showPictureNotification(currentCardealer.notificationPicture, Translation[Config.Locale]['vehicle_purchased'] .. vehicleLabel .. ' ~s~(~p~' .. newVehiclePlate .. Translation[Config.Locale]['vehicle_purchased2'], currentCardealer.name, '')
					TriggerServerEvent('myVehicleshop:buyVehicle', moneyType, v2.price, v2.model, newVehiclePlate, vehicleLabel, currentCardealer.defaultGarageID, v2.category)
					TriggerServerEvent('vehiclekeys:server:givekey', newVehiclePlate, v2.model)

					if Config.spawnVehicleAfterPurchase then
						spawnVehicle(GetHashKey(v2.model), currentCardealer.vehicleSpawn, false, newVehiclePlate)
					end
				else
					ShowNotification(Translation[Config.Locale]['not_enough_money'])
				end
			
			end, moneyType, v2.price)
		end

		_menuPool:MouseControlsEnabled (false)
	end
end

function startDriveExp(model)
	if testDriveVehicle ~= nil then
		deleteVehicle(testDriveVehicle)
	end

	remainingTestDriveTime = Config.TestDriveTime
	isInTestDrive = true
	deleteVehicle(spawnedVehicle)
	

	if cam ~= nil and IsCamActive(cam) then
		SetCamActive(cam, false)
		DestroyCam(cam, true)
		RenderScriptCams(false, true, 500, true, true)
	end

	math.randomseed(GetGameTimer())
	testDrivePlate = "TEST " .. GetRandomNumber(3)
	spawnVehicle(GetHashKey(model), currentCardealer.vehicleSpawn, true, testDrivePlate)
	TriggerServerEvent('myVehicleshop:caution', 'remove', Config.testDriveCaution)
end

function endDriveExp(atSeller)
	isInTestDrive = false
	if testDriveVehicle ~= nil then
		deleteVehicle(testDriveVehicle)
	end
	if atSeller ~= nil and atSeller then
		ShowNotification(Translation[Config.Locale]['test_drive_end_success'])
		TriggerServerEvent('myVehicleshop:caution', 'give', Config.testDriveCaution)
		TriggerServerEvent('vehiclekeys:testdrive:removekey', testDrivePlate, testDriveVehicle)
	else
		-- if currentCardealer ~= nil then
		-- 	SetEntityCoords(PlayerPedId(), currentCardealer.sellZone.x, currentCardealer.sellZone.y, currentCardealer.sellZone.z)
		-- end
		ShowNotification(Translation[Config.Locale]['test_drive_end_fail'])
	end
	
end

Citizen.CreateThread(function()
	while true do
		if isInTestDrive then
			remainingTestDriveTime = remainingTestDriveTime - 1
			if remainingTestDriveTime < 1 then
				endDriveExp(false)
			end
			Citizen.Wait(1000) -- Normale Geschwindigkeit während Testdrive
		else
			Citizen.Wait(5000) -- Langsamere Verarbeitung wenn kein Testdrive aktiv
		end
	end
end)

function text(content) 
    SetTextFont(2)
    SetTextProportional(0)
    SetTextScale(0.60,0.60)
    SetTextEntry("STRING")
    AddTextComponentString(content)
    DrawText(0.425,0.8)
end

function calculateSellPrice(allvehicles, vehModel)
	
	local price = 0

	for k, v in pairs(allvehicles) do
		if GetHashKey(v.model) == vehModel then
			price = v.price
			break
		elseif k == #allvehicles then
			price = 0
		end
	end

	return price

end

function getBenchmarkString(benchmark, value)
	assert(Config.benchmarks[benchmark] ~= nil, 'Config.benchmarks does not contain all values')

	local level = 0
	local maxLevel = #Config.benchmarks[benchmark]
	for k, v in pairs(Config.benchmarks[benchmark]) do
		if ((value >= v.beginValue and value < v.endValue) or value == v.endValue) then
			level = v.level
		elseif value >= v.beginValue and k == #Config.benchmarks[benchmark] then
			level = v.level
		end
	end

	local labelText = '~g~•'
	for i=2, maxLevel, 1 do
		if i <= level then
			labelText = labelText .. ' ~g~•'
		else
			labelText = labelText .. ' ~s~•'
		end
	end

	return labelText
end

function isVehicleMarked(markedVehiclesTable, vehicleID)

	if markedVehiclesTable.markedVehicles ~= nil and #markedVehiclesTable.markedVehicles > 0 then
		
		for k, v in pairs(markedVehiclesTable.markedVehicles) do
			if vehicleID == v then
				return true
			elseif k == #markedVehiclesTable then
				return false
			end
		end

	else
		return false
	end

end

function getVehiclesFromBrand(vehicles, brand)

	local vehiclesFromBrand = {}

	for k, v in pairs(vehicles) do
		if v.manufacturer == brand then
			table.insert(vehiclesFromBrand, v)
		end
	end

	return vehiclesFromBrand

end

function getVehiclesFromCategory(vehicles, category)

	local vehiclesInCategory = {}

	for k, v in pairs(vehicles) do
		local vehCategoryString = tostring(v.category)
		if vehCategoryString:upper() == category then
			table.insert(vehiclesInCategory, v)
		end

	end

	return vehiclesInCategory

end

function getAllBrands(vehicles)

	local brands = {}
	
	for k, v in pairs(vehicles) do
		if #brands > 0 then
			for k2, v2 in pairs(brands) do
				local currVehicleBrand = tostring(v.manufacturer)
				if v2 == currVehicleBrand then
					-- do not insert
					break
				elseif k2 == #brands then
					table.insert(brands, currVehicleBrand)
				end
			end
		else
			local brandName = tostring(v.manufacturer)
			table.insert(brands, brandName)
		end
	end

	return brands

end

function getAllCategories(vehicles)

	local categories = {}

	for k, v in pairs(vehicles) do
		if #categories > 0 then
			for k2, v2 in pairs(categories) do
				local currVehicleCategory = tostring(v.category)
				
				if v2 == currVehicleCategory:upper() then
					-- do not insert
					--print('do not insert ' .. currVehicleCategory)
					break
				elseif k2 == #categories then
					-- print('compare ' .. v2 .. ' and ' .. currVehicleCategory:upper())
					-- print('insert ' .. currVehicleCategory)
					table.insert(categories, currVehicleCategory:upper())
				end
			end
		else
			local categoryName = tostring(v.category)
			table.insert(categories, categoryName:upper())
		end
		-- print('turn: ' .. k .. ' and cat count: ' .. #categories)
	end

	return categories
end

-- CARDEALER UTILS
local NumberCharset = {}
local Charset = {}

for i = 48,  57 do table.insert(NumberCharset, string.char(i)) end

for i = 65,  90 do table.insert(Charset, string.char(i)) end
for i = 97, 122 do table.insert(Charset, string.char(i)) end

function GeneratePlate(customPrefix)
	local generatedPlate
	local doBreak = false

	while true do
		Citizen.Wait(2)
		math.randomseed(GetGameTimer())
		if customPrefix ~= nil then
			local strLength = #customPrefix
			if #customPrefix <= 6 then
				local numberAmount = 7-strLength
				generatedPlate = string.upper(customPrefix .. ' ' .. GetRandomNumber(numberAmount))
			else
				local numberAmount = 8-strLength
				generatedPlate = string.upper(customPrefix .. GetRandomNumber(numberAmount))
			end
			
		else
			if Config.PlateUseSpace then
				generatedPlate = string.upper(GetRandomLetter(Config.PlateLetters) .. ' ' .. GetRandomNumber(Config.PlateNumbers))
			else
				generatedPlate = string.upper(GetRandomLetter(Config.PlateLetters) .. GetRandomNumber(Config.PlateNumbers))
			end
		end


		ESX.TriggerServerCallback('myVehicleshop:isPlateTaken', function(isPlateTaken)
			if not isPlateTaken then
				doBreak = true
			end
		end, generatedPlate)

		if doBreak then
			break
		end
	end

	return generatedPlate
end

-- mixing async with sync tasks
function IsPlateTaken(plate)
	local callback = 'waiting'

	ESX.TriggerServerCallback('myVehicleshop:isPlateTaken', function(isPlateTaken)
		callback = isPlateTaken
	end, plate)

	while type(callback) == 'string' do
		Citizen.Wait(0)
	end

	return callback
end

function GetRandomNumber(length)
	Citizen.Wait(0)
	math.randomseed(GetGameTimer())
	if length > 0 then
		return GetRandomNumber(length - 1) .. NumberCharset[math.random(1, #NumberCharset)]
	else
		return ''
	end
end

function GetRandomLetter(length)
	Citizen.Wait(0)
	math.randomseed(GetGameTimer())
	if length > 0 then
		return GetRandomLetter(length - 1) .. Charset[math.random(1, #Charset)]
	else
		return ''
	end
end

function reformatInt(i)
	return tostring(i):reverse():gsub("%d%d%d", "%1,"):reverse():gsub("^,", "")
end

function firstToUpper(str)
    return (str:gsub("^%l", string.upper))
end

function showInfobar(msg)
	CurrentActionMsg  = msg
	SetTextComponentFormat('STRING')
	AddTextComponentString(CurrentActionMsg)
	DisplayHelpTextFromStringLabel(0, 0, 1, -1)
end

function createOxTargetOptions(cardealer)
	if not cardealer or not cardealer.useNPC or not NPCPed then
		return
	end
	
	-- Prüfe ob Ox_Target verfügbar ist
	if not exports.ox_target then
		print("^1[DarkRoses_Vehicleshop] Ox_Target ist nicht verfügbar!")
		return
	end
	
	-- Entferne alte Optionen falls vorhanden
	if oxTargetOptions[cardealer.id] then
		pcall(function()
			exports.ox_target:removeLocalEntity(NPCPed, oxTargetOptions[cardealer.id])
		end)
		oxTargetOptions[cardealer.id] = nil
	end
	
	-- Erstelle neue Ox_Target Optionen
	local options = {
		{
			name = 'open_vehicleshop',
			label = 'Fahrzeughändler öffnen',
			icon = 'fas fa-car',
			onSelect = function()
				openCardealerMenu()
			end
		}
	}
	
	-- Füge Ox_Target Optionen zum NPC hinzu
	local success, result = pcall(function()
		return exports.ox_target:addLocalEntity(NPCPed, options)
	end)
	
	if success then
		oxTargetOptions[cardealer.id] = result
	else
		print("^1[DarkRoses_Vehicleshop] Fehler beim Hinzufügen der Ox_Target Optionen: " .. tostring(result))
	end
end

function removeOxTargetOptions(cardealerId)
	if oxTargetOptions[cardealerId] and NPCPed then
		pcall(function()
			exports.ox_target:removeLocalEntity(NPCPed, oxTargetOptions[cardealerId])
		end)
		oxTargetOptions[cardealerId] = nil
	end
end

function showPictureNotification(icon, msg, title, subtitle)
    SetNotificationTextEntry("STRING")
    AddTextComponentString(msg);
    SetNotificationMessage(icon, icon, true, 1, title, subtitle);
    DrawNotification(false, true);
end

function ShowNotification(text)
	SetNotificationTextEntry('STRING')
    AddTextComponentString(text)
	DrawNotification(false, true)
end