if NativeUI and Config.Menu == "NativeUI" then
	function menu_doblackoutuntilready()
		CreateThread(function()
			blackout = true
			DoScreenFadeOut(0)
			Wait(1500)
			DoScreenFadeIn(0)
		end)
	end

	function functions_containsWordsOrNumbers(inputString)
		if inputString == nil then
			return false
		end

		local wordPattern = "%a+"
		local numberPattern = "%d+"

		if string.find(inputString, wordPattern) or string.find(inputString, numberPattern) then
			return true
		else
			return false
		end
	end

	function functions_isDate(inputString)
		if inputString == nil then
			return false
		end
		local datePattern = "^%d?%d%.%d?%d%.%d%d%d%d$"

		if string.match(inputString, datePattern) then
			return true
		else
			return false
		end
	end

	function isInMulticharSelection()
		return charselect
	end

	_menuPool = NativeUI.CreatePool()
	CreateThread(function()
		while true do
			Wait(1)
			if _menuPool:IsAnyMenuOpen() then
				_menuPool:ProcessMenus()
			else
				Wait(150)
			end
		end
	end)

	function openCharMenu(characters, slots, newchar)
		Timeout = false
		ESX.SetTimeout(2000, function()
			print("loaded")
			Timeout = true
		end)
		menu_doblackoutuntilready()
		ShutdownLoadingScreen()
		ShutdownLoadingScreenNui()
		DebugPrint("open..")

		_menuPool:CloseAllMenus()

		if _menuPool:IsAnyMenuOpen() then
			return
		end

		IsOnline = false
		if _menuPool:IsAnyMenuOpen() == false or open then
			TriggerEvent("myMultichar:GotCharData")
			charselect = true
			camera_CreateCameraForMultichar(characters)
			count = 1
			if #characters ~= 0 then
				mainmenu = NativeUI.CreateMenu(
					framework_Locale("MainMenuname"),
					"",
					Config.NativeUIMenuOptions.Position.X,
					Config.NativeUIMenuOptions.Position.Y,
					nil,
					nil,
					nil,
					Config.NativeUIMenuOptions.Color.R,
					Config.NativeUIMenuOptions.Color.G,
					Config.NativeUIMenuOptions.Color.B,
					Config.NativeUIMenuOptions.Color.A
				)

				if Config.NativeUIBanner ~= nil then
					background = Sprite.New(
						Config.NativeUIBanner[1],
						Config.NativeUIBanner[2],
						0,
						0,
						Config.NativeUIBanner[3] or 512,
						Config.NativeUIBanner[4] or 128
					)
					mainmenu:SetBannerSprite(background, true)
				end

				_menuPool:ControlDisablingEnabled(false)
				mainmenu.Controls.Back.Enabled = false
				mainmenu.Title.Font = 1 or Config.NativeUIMenuOptions.Font
				_menuPool:Add(mainmenu)
				_menuPool:RefreshIndex()
				_menuPool:MouseControlsEnabled(false)
				_menuPool:MouseEdgeEnabled(false)
				_menuPool:ControlDisablingEnabled(false)





				mainmenu:Visible(true)

				characternames = {}

				for k, v in pairs(characters) do
					table.insert(characternames, v.firstname .. " " .. v.lastname)
				end

				local numCoords = #Config.Locations[characters[1].multicharlocation].coords
				shark = characters[1].id
				if Config.IgnoreLocationSize == false then
					for i = #characternames, 1, -1 do
						if i > numCoords then
							table.remove(characternames, i)
						end
					end
					for i = #characters, 1, -1 do
						if i > numCoords then
							table.remove(characters, i)
						end
					end
				end
				DebugPrint(characternames)
				DebugPrint(characters[1])
				if Config.NativeUIOldMode == false then
					charactersitem = NativeUI.CreateListItem(framework_Locale("characters"), characternames, 1)
					mainmenu:AddItem(charactersitem)
					money = NativeUI.CreateItem(framework_Locale("money"), "")
					bank = NativeUI.CreateItem(framework_Locale("bank"), "")
					cash = NativeUI.CreateItem(framework_Locale("cash"), "")
					job = NativeUI.CreateItem(framework_Locale("job"), "")
					dateofbirth = NativeUI.CreateItem(framework_Locale("dateofbirth"), "")
					sex = NativeUI.CreateItem(framework_Locale("sex"), "")
					job_grade = NativeUI.CreateItem(framework_Locale("job_grade"), "")
					ide = NativeUI.CreateItem(framework_Locale("id"), "")
					height = NativeUI.CreateItem(framework_Locale("height"), "")
					last_seen = NativeUI.CreateItem(framework_Locale("last_seen"), "")
					created_at = NativeUI.CreateItem(framework_Locale("created_at"), "")
					thirst = NativeUI.CreateItem(framework_Locale("thirst"), "")
					hunger = NativeUI.CreateItem(framework_Locale("hunger"), "")
					deathcount = NativeUI.CreateItem(framework_Locale("deathcount"), "")
					if characters[1].hunger then
						hunger.Label.Text._Text = tostring(characters[1].hunger) .. " %"
					else
						hunger.Label.Text._Text = "0 %"
					end
					if characters[1].thirst then
						thirst.Label.Text._Text = tostring(characters[1].thirst) .. " %"
					else
						thirst.Label.Text._Text = "0 %"
					end
					job.Label.Text._Text = tostring(characters[1].jobname)
					if characters[1].sex == "m" then
						sexx = "♂"
					else
						sexx = "♀"
					end
					sex.Label.Text._Text = tostring(sexx)
					ide.Label.Text._Text = tostring(characters[1].id)

					job_grade.Label.Text._Text = tostring(characters[1].gradename)
					dateofbirth.Label.Text._Text = tostring(characters[1].dateofbirth)
					deathcount.Label.Text._Text = tostring(characters[1].MaxDeath)
					money.Label.Text._Text = tostring("~g~" .. characters[1].money .. framework_Locale("$"))
					bank.Label.Text._Text = tostring("~g~" .. characters[1].bank .. framework_Locale("$"))
					cash.Label.Text._Text =
						tostring("~g~" .. characters[1].bank + characters[1].money .. framework_Locale("$"))
					height.Label.Text._Text = tostring(characters[1].height .. "cm")
					if Config.MenuItems.last_seen then
						ESX.TriggerServerCallback("myMultichar:GetDate", function(date)
							last_seen.Label.Text._Text = tostring(date)
						end, characters[1].last_seen)
					end
					if Config.MenuItems.created_at then
						ESX.TriggerServerCallback("myMultichar:GetDate", function(date)
							created_at.Label.Text._Text = tostring(date)
						end, characters[1].created_at)
					end

					if Config.MenuItems.money then
						mainmenu:AddItem(money)
					end
					if Config.MenuItems.bank then
						mainmenu:AddItem(bank)
					end
					if Config.MenuItems.cash then
						mainmenu:AddItem(cash)
					end
					if Config.MenuItems.job then
						mainmenu:AddItem(job)
					end
					if Config.MenuItems.job_grade == true then
						mainmenu:AddItem(job_grade)
					end

					if Config.MenuItems.dateofbirth then
						mainmenu:AddItem(dateofbirth)
					end
					if Config.MenuItems.sex == true then
						mainmenu:AddItem(sex)
					end

					if Config.MenuItems.height == true then
						mainmenu:AddItem(height)
					end

					if Config.MenuItems.last_seen == true then
						mainmenu:AddItem(last_seen)
					end
					if Config.MenuItems.created_at == true then
						mainmenu:AddItem(created_at)
					end
					if Config.MenuItems.hunger == true then
						mainmenu:AddItem(hunger)
					end
					if Config.MenuItems.thirst == true then
						mainmenu:AddItem(thirst)
					end
					if Config.MenuItems.id == true then
						mainmenu:AddItem(ide)
					end

					if Config.MaxDeath ~= 0 and Config.MenuItems.MaxDeath then
						mainmenu:AddItem(deathcount)
					end

					if Config.DeleteCharacters then
						del = _menuPool:AddSubMenu(mainmenu, Translation[Config.Locale]["delete"], "", true, true)

						local deleteConfirm = NativeUI.CreateItem(framework_Locale("confirmdelete"), "")
						deleteConfirm.Activated = function(sender, index)
							TriggerServerEvent("MyMultichar:relog")

							DebugPrint("Lösche char.." .. shark)
							canRelog = true
							TriggerServerEvent("MyMultichar:relog")
							TriggerServerEvent("myMultichar:DeleteCharacter", shark)
						end
						del.SubMenu:AddItem(deleteConfirm)
						del.Item._Text.Padding = { X = 150 }

						del.SubMenu.Description = framework_Locale("sure")
					end
					if #characters < characters[1].slots then
						local firstnameStr = firstnameOld
						local lastnameStr = lastnameOld
						local dateofbirthStr = dobOld
						local heightStr = heightOld
						local sexStr = sexOld or "m"
						registerMenu =
							_menuPool:AddSubMenu(mainmenu, Translation[Config.Locale]["register_title"], "", true, true)

						registerMenu.Item._Text.Padding = { X = 150 }

						local gender = {
							Translation[Config.Locale]["gender_m"],
							Translation[Config.Locale]["gender_f"],
						}

						local firstname = NativeUI.CreateItem(Translation[Config.Locale]["name"], "")
						firstname:RightLabel(firstnameStr)
						local lastname = NativeUI.CreateItem(Translation[Config.Locale]["lastname"], "")
						lastname:RightLabel(lastnameStr)
						local dateofbirth = NativeUI.CreateItem(Translation[Config.Locale]["dob"], "")
						dateofbirth:RightLabel(dateofbirthStr)
						local height = NativeUI.CreateItem(Translation[Config.Locale]["height"], "")
						height:RightLabel(heightStr)
						local sex = NativeUI.CreateListItem(Translation[Config.Locale]["sex"], gender, 1, nil)

						registerMenu.SubMenu:AddItem(firstname)
						registerMenu.SubMenu:AddItem(lastname)
						registerMenu.SubMenu:AddItem(dateofbirth)
						registerMenu.SubMenu:AddItem(height)
						registerMenu.SubMenu:AddItem(sex)

						local spacer = NativeUI.CreateItem("", "")
						registerMenu.SubMenu:AddItem(spacer)
						if
							Config.SpawnSelection.FirstJoin
							and Config.SpawnSelectorLocations
							and #Config.SpawnSelectorLocations >= 1
						then
							registerMenu.SubMenu.OnListChange = function(sender, item, index)
								if index == 1 then
									sexStr = "m"
								else
									sexStr = "f"
								end
							end
							confirm = _menuPool:AddSubMenu(
								registerMenu.SubMenu,
								Translation[Config.Locale]["confirm"],
								"",
								true,
								true
							)
							confirm.Item._Text.Padding = { X = 150 }
							menu = confirm.SubMenu
							menu.OnIndexChange = function(item, index)
								camera_DefaultSpawnSelectorCam(index)
							end
							for k, v in ipairs(Config.SpawnSelectorLocations) do
								local item = NativeUI.CreateItem(v.label or "", v.description or "")

								item.Activated = function(sender, index)
									if
										functions_containsWordsOrNumbers(firstnameStr)
										and functions_containsWordsOrNumbers(lastnameStr)
										and functions_isDate(dateofbirthStr)
										and isnumber(heightStr)
									then
										Config.Functions.onRegister(firstnameStr,
											lastnameStr,
											dateofbirthStr,
											sexStr,
											heightStr,
											newchar)
										TriggerServerEvent(
											"myMultichar:updateAccount",
											firstnameStr,
											lastnameStr,
											dateofbirthStr,
											sexStr,
											heightStr,
											newchar
										)
										Wait(500)

										_menuPool:CloseAllMenus()
										SetEntityCoords(
											PlayerPedId(),
											v.coords.x,
											v.coords.y,
											functions_GetSafeZCoords(v.coords)
										)
										SetEntityVisible(PlayerPedId(), true)
										DebugPrint("spawning char upon new creation")
										SetCamActive(cam, false)

										TriggerServerEvent(
											"myMultichar:CharacterChosen",
											getmissingnumber(characters),
											true,
											nil,
											v.coords
										)
										TriggerEvent("myMultichar:SpawnCharacterr", { [1] = v.coords, [2] = true })
									else
										Config.Functions.notify(
											Translation[Config.Locale]["register_error"],
											source,
											false
										)
									end
								end
								menu:AddItem(item)
								menu.OnMenuClosed = function(sender)
									switchcam(characters[count].id or 1, characters)
								end
							end
						else
							registerMenu.SubMenu.OnListChange = function(sender, item, index)
								if index == 1 then
									sexStr = "m"
								else
									sexStr = "f"
								end
							end
							confirm = NativeUI.CreateItem(
								Translation[Config.Locale]["confirm"],
								Translation[Config.Locale]["confirm_desc"]
							)
							confirm:RightLabel("~b~→→→")
							registerMenu.SubMenu:AddItem(confirm)
							confirm.Activated = function(sender, index)
								if
									functions_containsWordsOrNumbers(firstnameStr)
									and functions_containsWordsOrNumbers(lastnameStr)
									and functions_isDate(dateofbirthStr)
									and isnumber(heightStr)
								then
									Config.Functions.onRegister(firstnameStr,
										lastnameStr,
										dateofbirthStr,
										sexStr,
										heightStr,
										newchar)
									TriggerServerEvent(
										"myMultichar:updateAccount",
										firstnameStr,
										lastnameStr,
										dateofbirthStr,
										sexStr,
										heightStr,
										newchar
									)
									Wait(500)
									_menuPool:CloseAllMenus()
									SetEntityCoords(
										PlayerPedId(),
										Config.DefaultSpawn.x,
										Config.DefaultSpawn.y,
										functions_GetSafeZCoords(Config.DefaultSpawn)
									)
									SetEntityVisible(PlayerPedId(), true)

									TriggerServerEvent(
										"myMultichar:CharacterChosen",
										getmissingnumber(characters),
										true,
										nil
									)
								end
							end
						end
						firstname.Activated = function(sender, index)
							local inserted =
								functions_KeyBoardInput(Translation[Config.Locale]["insert_name"], firstnameStr, 20)
							if tostring(inserted) then
								local firstname_res = tostring(inserted)
								firstname:RightLabel(firstname_res)
								firstnameStr = firstname_res
							end
						end
						lastname.Activated = function(sender, index)
							local inserted =
								functions_KeyBoardInput(Translation[Config.Locale]["insert_lastname"], lastnameStr, 20)
							if tostring(inserted) then
								local lastname_res = tostring(inserted)
								lastname:RightLabel(lastname_res)
								lastnameStr = lastname_res
							end
						end

						dateofbirth.Activated = function(sender, index)
							local inserted =
								functions_KeyBoardInput(Translation[Config.Locale]["insert_dob"], dateofbirthStr, 20)
							if tostring(inserted) then
								local dob_res = tostring(inserted)
								dateofbirth:RightLabel(dob_res)
								dateofbirthStr = dob_res
							end
						end
						height.Activated = function(sender, index)
							local inserted =
								functions_KeyBoardInput(Translation[Config.Locale]["insert_height"], heightStr, 20)
							if tostring(inserted) then
								local height_res = tostring(inserted)
								height:RightLabel(height_res .. Translation[Config.Locale]["height_unit"])
								heightStr = height_res
							end
						end
					end

					if
						Config.SpawnSelection.Everybody
						and Config.SpawnSelectorLocations
						and #Config.SpawnSelectorLocations >= 1
					then
						playmenu = _menuPool:AddSubMenu(mainmenu, Translation[Config.Locale]["play"], "", true, true)
						play = playmenu.Item
						play._Text.Padding = { X = 200 }
						menu = playmenu.SubMenu
						for k, v in ipairs(Config.SpawnSelectorLocations) do
							local item = NativeUI.CreateItem(v.label or "", v.description or "")
							menu:AddItem(item)
							item.Activated = function(sender, index)
								charselect = false
								makeplayerunreadyforcam()
								menu:Visible(false)
								if oldcam then
									SetCamActive(oldcam, false)
									DestroyCam(oldcam, false)
								end
								makeplayerunreadyforcam()
								functions_PlayChar(characters[count].id, false, characters[count], v.coords)
							end
						end

						menu.OnMenuClosed = function(sender)
							if charselect == false then
								switchcam(count, characters)
							end
						end

						ESX.TriggerServerCallback("myMultichar:Getpos", function(coords)
							if coords ~= nil then
								lastcoords = NativeUI.CreateItem(framework_Locale("last_location"), "")
								menu:AddItem(lastcoords)
								lastcoords.Activated = function(sender, index)
									functions_PlayChar(characters[count].id, false, characters[count])
									charselect = false
									makeplayerunreadyforcam()
									menu:Visible(false)
									if oldcam then
										SetCamActive(oldcam, false)
										DestroyCam(oldcam, false)
									end
								end
							end

							menu.OnIndexChange = function(item, index)
								if coords ~= nil and index == #menu.Items then
									camera_SpawnSelectionCamera(coords)
								else
									camera_DefaultSpawnSelectorCam(index)
								end
							end
						end, characters[count].id)
					else
						play = NativeUI.CreateItem(framework_Locale("play"), "")
						play._Text.Padding = { X = 200 }
						mainmenu:AddItem(play)
						play.Activated = function(sender, index)
							print(Timeout)
							if ESX.IsPlayerLoaded() == false and Timeout == true then
								functions_PlayChar(characters[count].id, false, characters[count])
								DeleteEntity(camvehicle)
							end
						end
					end

					mainmenu.OnListChange = function(sender, item, index)
						if item == charactersitem then
							count = index or 1
							if #characters > 1 then
								switchcam(count, characters)
							end
							if characters[index].firstname then
								money.Label.Text._Text =
									tostring("~g~" .. characters[index].money .. framework_Locale("$"))
								bank.Label.Text._Text =
									tostring("~g~" .. characters[index].bank .. framework_Locale("$"))
								cash.Label.Text._Text = tostring(
									"~g~" .. characters[index].bank + characters[index].money .. framework_Locale("$")
								)
								job.Label.Text._Text = tostring(characters[index].jobname)
								shark = characters[index].id
								dateofbirth.Label.Text._Text = tostring(characters[index].dateofbirth)
								if characters[index].sex == "m" then
									sexx = "♂"
								else
									sexx = "♀"
								end
								if sex.Label then
									sex.Label.Text._Text = tostring(sexx)
								end

								ide.Label.Text._Text = tostring(characters[index].id)
								height.Label.Text._Text = tostring(characters[index].height .. "cm")
								hunger.Label.Text._Text = tostring(characters[index].hunger) .. " %"
								thirst.Label.Text._Text = tostring(characters[index].thirst) .. " %"
								job_grade.Label.Text._Text = tostring(characters[index].gradename)
								if characters[count].disabled == true then
									play:Enabled(false)

									play.Label.Text._Text = "~r~⛔"
								else
									play.Label.Text._Text = "~g~🛫"
									play:Enabled(true)
								end
							else
								keys = #mainmenu.Items
								for i = 1, keys do
									if keys ~= 1 then
										mainmenu:RemoveItemAt(keys)
									end
								end
							end
						end
					end

					if characters[1].disabled == true then
						play.Label.Text._Text = "~r~⛔"
						play:Enabled(false)
					else
						play.Label.Text._Text = "~g~🛫"

						play:Enabled(true)
					end
				else
					count = 1
					mainmenu.OnIndexChange = function(item, index)
						if index <= #characters then
							count = index
							if #characters > 1 then
								switchcam(index, characters)
							end
						end
					end

					for k, v in pairs(characters) do
						item = _menuPool:AddSubMenu(mainmenu, v.firstname .. " " .. v.lastname, "", true, true)
						item.Item._Text.Padding = { X = 150 }
						item.Item:RightLabel("~g~>")

						money = NativeUI.CreateItem(framework_Locale("money"), "")
						bank = NativeUI.CreateItem(framework_Locale("bank"), "")
						cash = NativeUI.CreateItem(framework_Locale("cash"), "")
						job = NativeUI.CreateItem(framework_Locale("job"), "")
						dateofbirth = NativeUI.CreateItem(framework_Locale("dateofbirth"), "")
						sex = NativeUI.CreateItem(framework_Locale("sex"), "")
						job_grade = NativeUI.CreateItem(framework_Locale("job_grade"), "")
						ide = NativeUI.CreateItem(framework_Locale("id"), "")
						height = NativeUI.CreateItem(framework_Locale("height"), "")
						last_seen = NativeUI.CreateItem(framework_Locale("last_seen"), "")
						created_at = NativeUI.CreateItem(framework_Locale("created_at"), "")
						thirst = NativeUI.CreateItem(framework_Locale("thirst"), "")
						hunger = NativeUI.CreateItem(framework_Locale("hunger"), "")
						deathcount = NativeUI.CreateItem(framework_Locale("deathcount"), "")

						if characters[k].hunger then
							hunger.Label.Text._Text = tostring(characters[k].hunger) .. " %"
						else
							hunger.Label.Text._Text = "0 %"
						end

						if characters[k].thirst then
							thirst.Label.Text._Text = tostring(characters[k].thirst) .. " %"
						else
							thirst.Label.Text._Text = "0 %"
						end
						if next(v.accounts) == nil then
							moneyy = 0
							black_money = 0
							bankk = 0
						end
						for x, y in pairs(json.decode(v.accounts)) do
							if x == "money" then
								moneyy = y
							elseif x == "black_money" then
								black_money = y
							elseif x == "bank" then
								bankk = y
							end
						end
						if moneyy == nil then money = 0 end
						if black_money == nil then black_money = 0 end
						if bankk == nil then bankk = 0 end

						money.Label.Text._Text = tostring("~g~" .. moneyy .. framework_Locale("$"))
						bank.Label.Text._Text = tostring("~g~" .. bankk .. framework_Locale("$"))
						cash.Label.Text._Text = tostring("~g~" .. bankk + moneyy .. framework_Locale("$"))
						deathcount.Label.Text._Text = tostring(characters[k].MaxDeath)
						job.Label.Text._Text = tostring(characters[k].jobname)

						if characters[k].height then
							height.Label.Text._Text = tostring(characters[k].height .. "cm")
						else
							height.Label.Text._Text = tostring(0 .. "cm")
						end

						if characters[k].sex then
							if characters[k].sex == "m" then
								sexx = "♂"
							else
								sexx = "♀"
							end
							sex.Label.Text._Text = tostring(sexx)
						end

						if characters[k].id then
							ide.Label.Text._Text = tostring(characters[k].id)
						end

						if characters[k].job_grade then
							job_grade.Label.Text._Text = tostring(characters[k].job_grade)
						end

						if characters[k].dateofbirth then
							dateofbirth.Label.Text._Text = tostring(characters[k].dateofbirth)
						end

						if Config.MenuItems.last_seen then
							ESX.TriggerServerCallback("myMultichar:GetDate", function(date)
								last_seen.Label.Text._Text = tostring(date)
							end, characters[1].last_seen)
						end
						if Config.MenuItems.created_at then
							ESX.TriggerServerCallback("myMultichar:GetDate", function(date)
								created_at.Label.Text._Text = tostring(date)
							end, characters[1].created_at)
						end

						if Config.MenuItems.money then
							item.SubMenu:AddItem(money)
						end
						if Config.MenuItems.bank then
							item.SubMenu:AddItem(bank)
						end
						if Config.MenuItems.cash then
							item.SubMenu:AddItem(cash)
						end
						if Config.MenuItems.job then
							item.SubMenu:AddItem(job)
						end
						if Config.MenuItems.job_grade == true then
							item.SubMenu:AddItem(job_grade)
						end

						if Config.MenuItems.dateofbirth then
							item.SubMenu:AddItem(dateofbirth)
						end
						if Config.MenuItems.sex == true then
							item.SubMenu:AddItem(sex)
						end

						if Config.MenuItems.height == true then
							item.SubMenu:AddItem(height)
						end

						if Config.MenuItems.last_seen == true then
							item.SubMenu:AddItem(last_seen)
						end
						if Config.MenuItems.created_at == true then
							item.SubMenu:AddItem(created_at)
						end
						if Config.MenuItems.hunger == true then
							item.SubMenu:AddItem(hunger)
						end
						if Config.MenuItems.thirst == true then
							item.SubMenu:AddItem(thirst)
						end
						if Config.MenuItems.id == true then
							item.SubMenu:AddItem(ide)
						end

						if Config.MaxDeath ~= 0 and Config.MenuItems.MaxDeath then
							item.SubMenu:AddItem(deathcount)
						end

						play = NativeUI.CreateItem(framework_Locale("play"), "")
						item.SubMenu:AddItem(play)

						play.Activated = function(sender, index)
							if ESX.IsPlayerLoaded() == false and Timeout == true then
								if camvehicle then
									DeleteEntity(camvehicle)
								end
								functions_PlayChar(v.id, false, v)
							end
						end

						money = NativeUI.CreateItem(framework_Locale("money"), "")
						item.SubMenu:AddItem(dateofbirth)
					end

					if Config.DeleteCharacters then
						del = _menuPool:AddSubMenu(item.SubMenu, Translation[Config.Locale]["delete"], "", true, true)
						yes = NativeUI.CreateItem(framework_Locale("confirmdelete"), "")
						del.SubMenu:AddItem(yes)
						yes.Activated = function(sender, index)
							DebugPrint("Lösche char.." .. v.id)
							canRelog = true

							TriggerServerEvent("MyMultichar:relog")

							TriggerServerEvent("myMultichar:DeleteCharacter", v.id)
						end
					end
				end
			end
		else
		end
		_menuPool:RefreshIndex()
		_menuPool:MouseControlsEnabled(false)
		_menuPool:MouseEdgeEnabled(false)
		_menuPool:ControlDisablingEnabled(false)
		if #characters ~= 0 then
			while GetEntityModel(PlayerPedId()) == GetHashKey("player_zero") do
				Wait(1)
			end
		end
	end

	AddEventHandler("onResourceStop", function(resourceName)
		if GetCurrentResourceName() == resourceName then
			if camvehicle then
				DeleteEntity(camvehicle)
			end
			if ESX.IsPlayerLoaded() == false then
				if mainmenu then
					mainmenu:Visible(false)
				end
				if Config.Routingbuckets then
					TriggerServerEvent("einreise:resetroutingbucket")
				end
				TriggerServerEvent("relog")
				return
			end
		end
	end)
end

function openfirstidentity()
	Config.Functions.openidentity()
	if ownidentity == false then
		DebugPrint("opening identity for the first person..")
		_menuPool:CloseAllMenus()
		collectgarbage()
		local firstnameStr = firstnameOld
		local lastnameStr = lastnameOld
		local dateofbirthStr = dobOld
		local heightStr = heightOld
		local sexStr = sexOld or "m"

		registerMenu = NativeUI.CreateMenu(
			Translation[Config.Locale]["register_title"],
			Translation[Config.Locale]["register_title_desc"],
			Config.NativeUIMenuOptions.Position.X,
			Config.NativeUIMenuOptions.Position.Y,
			nil,
			nil,
			nil,
			Config.NativeUIMenuOptions.Color.R,
			Config.NativeUIMenuOptions.Color.G,
			Config.NativeUIMenuOptions.Color.B,
			Config.NativeUIMenuOptions.Color.A
		)
		_menuPool:ControlDisablingEnabled(false)

		if Config.NativeUIBanner ~= nil then
			background = Sprite.New(
				Config.NativeUIBanner[1],
				Config.NativeUIBanner[2],
				0,
				0,
				Config.NativeUIBanner[3] or 512,
				Config.NativeUIBanner[4] or 128
			)
			registerMenu:SetBannerSprite(background, true)
		end

		registerMenu.Controls.Back.Enabled = false
		_menuPool:Add(registerMenu)

		local gender = {
			Translation[Config.Locale]["gender_m"],
			Translation[Config.Locale]["gender_f"],
		}

		local firstname = NativeUI.CreateItem(Translation[Config.Locale]["name"], "")
		firstname:RightLabel(firstnameStr)
		local lastname = NativeUI.CreateItem(Translation[Config.Locale]["lastname"], "")
		lastname:RightLabel(lastnameStr)
		local dateofbirth = NativeUI.CreateItem(Translation[Config.Locale]["dob"], "")
		dateofbirth:RightLabel(dateofbirthStr)
		local height = NativeUI.CreateItem(Translation[Config.Locale]["height"], "")
		height:RightLabel(heightStr)
		local sex = NativeUI.CreateListItem(Translation[Config.Locale]["sex"], gender, 1, nil)

		registerMenu:AddItem(firstname)
		registerMenu:AddItem(lastname)
		registerMenu:AddItem(dateofbirth)
		registerMenu:AddItem(height)
		registerMenu:AddItem(sex)

		local spacer = NativeUI.CreateItem("", "")
		registerMenu:AddItem(spacer)

		if
			Config.SpawnSelection.FirstJoin
			and Config.SpawnSelectorLocations
			and #Config.SpawnSelectorLocations >= 1
		then
			confirm = _menuPool:AddSubMenu(registerMenu, Translation[Config.Locale]["confirm"], "", true, true)

			confirm.Item._Text.Padding = { X = 150 }
			menu = confirm.SubMenu
			menu.OnIndexChange = function(item, index)
				camera_DefaultSpawnSelectorCam(index)
			end
			for k, v in ipairs(Config.SpawnSelectorLocations) do
				local item = NativeUI.CreateItem(v.label or "", v.description or "")

				item.Activated = function(sender, index)
					if
						functions_containsWordsOrNumbers(firstnameStr)
						and functions_containsWordsOrNumbers(lastnameStr)
						and functions_isDate(dateofbirthStr)
						and isnumber(heightStr)
					then
						Config.Functions.onRegister(firstnameStr,
							lastnameStr,
							dateofbirthStr,
							sexStr,
							heightStr,
							newchar)
						TriggerServerEvent(
							"myMultichar:updateAccount",
							firstnameStr,
							lastnameStr,
							dateofbirthStr,
							sexStr,
							heightStr,
							newchar
						)
						Wait(500)
						_menuPool:CloseAllMenus()
						SetEntityCoords(PlayerPedId(), v.coords.x, v.coords.y, functions_GetSafeZCoords(v.coords))
						SetEntityVisible(PlayerPedId(), true)
						DebugPrint("spawning char upon new creation")
						SetCamActive(cam, false)

						TriggerServerEvent("myMultichar:CharacterChosen", 1, true, nil, v.coords)
						TriggerEvent("myMultichar:SpawnCharacterr", { [1] = v.coords, [2] = true })
					else
						Config.Functions.notify(Translation[Config.Locale]["register_error"], source, false)
					end
				end

				menu:AddItem(item)
			end
		else
			confirm =
				NativeUI.CreateItem(Translation[Config.Locale]["confirm"], Translation[Config.Locale]["confirm_desc"])
			confirm:RightLabel("~b~→→→")
			registerMenu:AddItem(confirm)
		end

		registerMenu.OnListChange = function(sender, item, index)
			if item == sex then
				if gender[index] == Translation[Config.Locale]["gender_m"] then
					sexStr = "m"
				elseif gender[index] == Translation[Config.Locale]["gender_f"] then
					sexStr = "f"
				end
			end
		end

		registerMenu.OnItemSelect = function(sender, item, index)
			if item == firstname then
				local inserted = functions_KeyBoardInput(Translation[Config.Locale]["insert_name"], firstnameStr, 20)
				if tostring(inserted) then
					local firstname_res = tostring(inserted)
					firstname:RightLabel(firstname_res)
					firstnameStr = firstname_res
				end
			elseif item == lastname then
				local inserted = functions_KeyBoardInput(Translation[Config.Locale]["insert_lastname"], lastnameStr, 20)
				if tostring(inserted) then
					local lastname_res = tostring(inserted)
					lastname:RightLabel(lastname_res)
					lastnameStr = lastname_res
				end
			elseif item == dateofbirth then
				local inserted = functions_KeyBoardInput(Translation[Config.Locale]["insert_dob"], dateofbirthStr, 20)
				if tostring(inserted) then
					local dob_res = tostring(inserted)
					dateofbirth:RightLabel(dob_res)
					dateofbirthStr = dob_res
				end
			elseif item == height then
				local inserted = functions_KeyBoardInput(Translation[Config.Locale]["insert_height"], heightStr, 20)
				if tostring(inserted) then
					local height_res = tostring(inserted)
					height:RightLabel(height_res .. Translation[Config.Locale]["height_unit"])
					heightStr = height_res
				end
			elseif item == confirm then
				if
					functions_containsWordsOrNumbers(firstnameStr)
					and functions_containsWordsOrNumbers(lastnameStr)
					and functions_isDate(dateofbirthStr)
					and isnumber(heightStr)
				then
					Config.Functions.onRegister(firstnameStr,
						lastnameStr,
						dateofbirthStr,
						sexStr,
						heightStr,
						1)
					TriggerServerEvent(
						"myMultichar:updateAccount",
						firstnameStr,
						lastnameStr,
						dateofbirthStr,
						sexStr,
						heightStr,
						1
					)

					Wait(500)
					_menuPool:CloseAllMenus()
					SetEntityVisible(PlayerPedId(), true)

					DebugPrint("spawning char upon new creation")

					TriggerServerEvent("myMultichar:CharacterChosen", 1, true, nil)
				else
					Config.Functions.notify(Translation[Config.Locale]["register_error"], source, false)
				end
			end
		end

		registerMenu:Visible(true)
		ShutdownLoadingScreen()
		ShutdownLoadingScreenNui()
		coords = Config.FirstRegisterCamera
		loadArea(coords.camera[1], coords.camera[2], coords.camera[3])

		_menuPool:RefreshIndex()
		_menuPool:MouseControlsEnabled(false)
	else
	end

	formatedCoords = vector3(
		Config.FirstRegisterCamera.camera[1],
		Config.FirstRegisterCamera.camera[2],
		Config.FirstRegisterCamera.camera[3]
	)
	SetEntityCoords(PlayerPedId(), formatedCoords.x, formatedCoords.y, formatedCoords.z, 0, 0, 0, 0)
	local heightAboveGround = GetEntityHeightAboveGround(PlayerPedId())
	SetEntityCoords(PlayerPedId(), formatedCoords.x, formatedCoords.y, formatedCoords.z + heightAboveGround, 0, 0, 0, 0)
	SetFocusEntity(PlayerPedId())
end

function isnumber(input)
	local num = tonumber(input)
	return num ~= nil
end

RegisterNetEvent("myMultichar:OpenAdminMenu")
AddEventHandler("myMultichar:OpenAdminMenu", function(chardata)
	menu = NativeUI.CreateMenu(
		framework_Locale("editmenu"),
		"",
		Config.NativeUIMenuOptions.Position.X,
		Config.NativeUIMenuOptions.Position.Y,
		nil,
		nil,
		nil,
		Config.NativeUIMenuOptions.Color.R,
		Config.NativeUIMenuOptions.Color.G,
		Config.NativeUIMenuOptions.Color.B,
		Config.NativeUIMenuOptions.Color.A
	)
	if Config.NativeUIBanner ~= nil then
		background = Sprite.New(
			Config.NativeUIBanner[1],
			Config.NativeUIBanner[2],
			0,
			0,
			Config.NativeUIBanner[3] or 512,
			Config.NativeUIBanner[4] or 128
		)
		menu:SetBannerSprite(background, true)
	end

	_menuPool:Add(menu)
	_menuPool:RefreshIndex()
	_menuPool:MouseControlsEnabled(false)
	_menuPool:MouseEdgeEnabled(false)
	_menuPool:ControlDisablingEnabled(false)
	menu:Visible(true)
	changedstuff = {}
	for k, v in pairs(chardata) do
		char = _menuPool:AddSubMenu(menu, v.firstname .. " | " .. v.lastname or "NAMENOTFOUND", "", true, true)
		char.Item:RightLabel(v.id)
		_menuPool:RefreshIndex()
		_menuPool:MouseControlsEnabled(false)
		_menuPool:MouseEdgeEnabled(false)
		_menuPool:ControlDisablingEnabled(false)
		firstname = NativeUI.CreateItem(framework_Locale("name"), "")
		lastname = NativeUI.CreateItem(framework_Locale("lastname"), "")
		money = NativeUI.CreateItem(framework_Locale("money"), "")
		bank = NativeUI.CreateItem(framework_Locale("bank"), "")
		cash = NativeUI.CreateItem(framework_Locale("cash"), "")
		job = NativeUI.CreateItem(framework_Locale("job"), "")
		job_grade = NativeUI.CreateItem(framework_Locale("job_grade"), "")
		dateofbirth = NativeUI.CreateItem(framework_Locale("dateofbirth"), "")
		sex = NativeUI.CreateItem(framework_Locale("sex"), "")
		id = NativeUI.CreateItem(framework_Locale("id"), "")
		height = NativeUI.CreateItem(framework_Locale("height"), "")
		last_seen = NativeUI.CreateItem(framework_Locale("last_seen"), "")
		created_at = NativeUI.CreateItem(framework_Locale("created_at"), "")
		hunger = NativeUI.CreateItem(framework_Locale("hunger"), "")
		thirst = NativeUI.CreateItem(framework_Locale("thirst"), "")
		pedmode = NativeUI.CreateItem(framework_Locale("pedmode"), "")
		ped = NativeUI.CreateCheckboxItem(framework_Locale("ped"), "", v.pedallowed)
		deathcount = NativeUI.CreateItem(framework_Locale("deathcount"), "")

		char.SubMenu:AddItem(firstname)
		char.SubMenu:AddItem(lastname)
		char.SubMenu:AddItem(money)
		char.SubMenu:AddItem(bank)
		char.SubMenu:AddItem(cash)
		char.SubMenu:AddItem(job)
		char.SubMenu:AddItem(dateofbirth)
		char.SubMenu:AddItem(sex)
		char.SubMenu:AddItem(id)
		char.SubMenu:AddItem(height)
		char.SubMenu:AddItem(last_seen)
		char.SubMenu:AddItem(created_at)
		char.SubMenu:AddItem(pedmode)
		char.SubMenu:AddItem(ped)
		char.SubMenu:AddItem(hunger)
		char.SubMenu:AddItem(thirst)
		char.SubMenu:AddItem(deathcount)
		for k, v in pairs(json.decode(v.accounts)) do
			if k == "money" then
				moneyy = 0 or v
			elseif k == "black_money" then
				black_money = 0 or v
			elseif k == "bank" then
				bankk = 0 or v
			else
				moneyy = 0
				black_money = 0
				bankk = 0
			end
		end
		function add(number1, number2)
			if number2 == nil or number1 == nil then return 0 end
			return number1 + number2
		end

		ESX.TriggerServerCallback("myMultichar:GetDate", function(date)
			lst = tostring(date)
			last_seen:RightLabel(lst)
		end, v.last_seen)
		ESX.TriggerServerCallback("myMultichar:GetDate", function(date)
			crt = tostring(date)
			created_at:RightLabel(crt)
		end, v.created_at)
		firstname:RightLabel(v.firstname)
		lastname:RightLabel(v.lastname)
		money:RightLabel(tostring(moneyy) .. framework_Locale("$"))
		bank:RightLabel(tostring(bankk) .. framework_Locale("$"))
		cash:RightLabel(add(bankk, moneyy) .. framework_Locale("$"))
		job:RightLabel(v.job)
		dateofbirth:RightLabel(v.dateofbirth)
		height:RightLabel(v.height .. "cm")
		ped.Checked = v.pedallowed
		pedmode:RightLabel(v.pedmode)
		id:RightLabel(v.id)
		hunger:RightLabel(0 or v.hunger .. " %")
		thirst:RightLabel(0 or v.thirst .. " %")
		job_grade:RightLabel(v.job_grade)
		deathcount:RightLabel(v.deathcounter)


		cash._Enabled = false
		id._Enabled = false
		last_seen._Enabled = false
		created_at._Enabled = false
		hunger._Enabled = false
		thirst._Enabled = false

		if v.sex == "m" then
			sexx = "♂"
		else
			sexx = "♀"
		end
		sex:RightLabel(sexx)
		sex._Enabled = false
		firstname.Activated = function(sender, index)
			inserted = functions_KeyBoardInput(framework_Locale("insertfirstname"), "", 20)
			change = tostring(inserted)

			if change and change ~= "" then
				index:RightLabel(change)
				TriggerServerEvent("myMultichar:Changefirstname", v.identifier, change)
			end
		end

		lastname.Activated = function(sender, index)
			inserted = functions_KeyBoardInput(framework_Locale("insertlastname"), "", 20)
			change = tostring(inserted)

			if change and change ~= "" then
				index:RightLabel(change)
				TriggerServerEvent("myMultichar:Changelastname", v.identifier, change)
			end
		end

		money.Activated = function(sender, index)
			inserted = functions_KeyBoardInput(framework_Locale("insertmoney"), "", 20)
			change = tonumber(inserted)
			if change then
				moneyy = change
				index:RightLabel(moneyy .. framework_Locale("$"))
				TriggerServerEvent("myMultichar:Changemoney", v.identifier, change)
			end
		end

		bank.Activated = function(sender, index)
			inserted = functions_KeyBoardInput(framework_Locale("insertbank"), "", 20)
			change = tonumber(inserted)
			if change then
				index:RightLabel(change .. framework_Locale("$"))
				TriggerServerEvent("myMultichar:Changebank", v.identifier, change)
			end
		end

		job.Activated = function(sender, index)
			inserted = functions_KeyBoardInput(framework_Locale("insertjob"), "", 20)
			change = tostring(inserted)

			if change and change ~= "" then
				index:RightLabel(change)
				TriggerServerEvent("myMultichar:Changejob", v.identifier, change)
			end
		end

		dateofbirth.Activated = function(sender, index)
			inserted = functions_KeyBoardInput(framework_Locale("insertdateofbirth"), "", 20)
			change = tostring(inserted)
			if change and change ~= "" then
				index:RightLabel(change)
				TriggerServerEvent("myMultichar:Changedateofbirth", v.identifier, change)
			end
		end

		height.Activated = function(sender, index)
			inserted = functions_KeyBoardInput(framework_Locale("insertheight"), "", 20)
			change = tonumber(inserted)
			if change then
				index:RightLabel(change .. "cm")
				TriggerServerEvent("myMultichar:Changeheight", v.identifier, change)
			end
		end

		job_grade.Activated = function(sender, index)
			inserted = functions_KeyBoardInput(framework_Locale("insertjob_grade"), "", 20)
			change = tostring(inserted)
			if change and change ~= "" then
				index:RightLabel(change)
				TriggerServerEvent("myMultichar:Changejob_grade", v.identifier, change)
			end
		end

		pedmode.Activated = function(sender, index)
			inserted = functions_KeyBoardInput(framework_Locale("insertpedmode"), "", 20)
			change = tostring(inserted)
			if change and change ~= "" then
				index:RightLabel(change)
				TriggerServerEvent("myMultichar:Changepedmode", v.identifier, change)
			end
		end

		ped.CheckboxEvent = function(menu, item, checked)
			TriggerServerEvent("myMultichar:Changepedallow", v.identifier, checked)
		end

		deathcount.Activated = function(sender, index)
			inserted = functions_KeyBoardInput(framework_Locale("insertdeathcount"), "", 20)
			change = tonumber(inserted)
			if change then
				index:RightLabel(change)
				TriggerServerEvent("myMultichar:Changedeathcount", v.identifier, change)
			end
		end
	end

	nitem = NativeUI.CreateItem("", "")
	menu:AddItem(nitem)

	mlocation = NativeUI.CreateItem(framework_Locale("multicharlocation"), "")
	menu:AddItem(mlocation)

	mslots = NativeUI.CreateItem(framework_Locale("multicharslots"), "")
	menu:AddItem(mslots)

	ESX.TriggerServerCallback("myMultichar:Getlocation2", function(location)
		mlocation:RightLabel(location or Config.DefaultLocation)
	end, chardata[1].identifier)

	ESX.TriggerServerCallback("myMultichar:Getslots", function(slots)
		mslots:RightLabel(slots or Config.Slots)
	end, chardata[1].identifier)

	locationnames = {}
	for k, v in pairs(Config.Locations) do
		table.insert(locationnames, v.name)
	end

	mlocation.Activated = function(sender, index)
		inserted = functions_KeyBoardInput(framework_Locale("insertlocation"), "", 20)
		change = tostring(inserted)
		if change and change ~= "" and functions_TableContains(locationnames, change) then
			TriggerServerEvent("myMultichar:Changemulticharlocation2", change, chardata[1].identifier)
			mlocation:RightLabel(tostring(inserted))
		else
			Config.Functions.notify(framework_Locale("locationnotfound"), source, false)
		end
	end

	mslots.Activated = function(sender, index)
		inserted = functions_KeyBoardInput(framework_Locale("insertslots"), "", 20)
		change = tonumber(inserted)
		if change and change ~= "" then
			TriggerServerEvent("myMultichar:Changeslots", change, chardata[1].identifier)
			mslots:RightLabel(tostring(inserted))
		end
	end
end)

RegisterNetEvent("myMultichar:OpenPedMenu")
AddEventHandler("myMultichar:OpenPedMenu", function()
	mainmenu = NativeUI.CreateMenu(
		framework_Locale("pedmenu"),
		"",
		Config.NativeUIMenuOptions.Position.X,
		Config.NativeUIMenuOptions.Position.Y,
		nil,
		nil,
		nil,
		Config.NativeUIMenuOptions.Color.R,
		Config.NativeUIMenuOptions.Color.G,
		Config.NativeUIMenuOptions.Color.B,
		Config.NativeUIMenuOptions.Color.A
	)
	_menuPool:ControlDisablingEnabled(false)
	if Config.NativeUIBanner ~= nil then
		background = Sprite.New(
			Config.NativeUIBanner[1],
			Config.NativeUIBanner[2],
			0,
			0,
			Config.NativeUIBanner[3] or 512,
			Config.NativeUIBanner[4] or 128
		)
		mainmenu:SetBannerSprite(background, true)
	end

	_menuPool:Add(mainmenu)
	_menuPool:RefreshIndex()
	_menuPool:MouseControlsEnabled(false)
	_menuPool:MouseEdgeEnabled(false)
	_menuPool:ControlDisablingEnabled(false)
	mainmenu:Visible(true)

	for k, v in pairs(Config.Peds) do
		local item = NativeUI.CreateItem(v.name, "")
		mainmenu:AddItem(item)
		item.Activated = function(sender, index)
			TriggerServerEvent("myMultichar:ChangePed", v.hash, true)
			if v.hash == "none" then
				TriggerServerEvent("myMultichar:ClearPedComponent")
				TriggerEvent("skinchanger:getSkin", function(skin)
					if skin.sex == 0 then
						spawn_LoadModel("mp_m_freemode_01")
						SetPlayerModel(PlayerId(), GetHashKey("mp_m_freemode_01"))
						TriggerEvent("skinchanger:loadSkin", skin)
					else
						spawn_LoadModel("mp_f_freemode_01")
						SetPlayerModel(PlayerId(), GetHashKey("mp_f_freemode_01"))
						TriggerEvent("skinchanger:loadSkin", skin)
					end
				end)
			else
				sex = v.hash
				RequestModel(GetHashKey(sex))
				while not HasModelLoaded(GetHashKey(sex)) do
					Wait(1)
				end
				spawn_LoadModel(v.hash)
				SetPlayerModel(PlayerId(), v.hash)
				SetPedDefaultComponentVariation(PlayerPedId())
			end
		end
	end

	-- Define component IDs
	local componentIDs = {
		[0] = framework_Locale("head"),
		[1] = framework_Locale("beard"),
		[2] = framework_Locale("hair"),
		[3] = framework_Locale("upper"),
		[4] = framework_Locale("lower"),
		[5] = framework_Locale("hand"),
		[6] = framework_Locale("feet"),
		[7] = framework_Locale("teeth"),
		[8] = framework_Locale("accessiores"),
		[9] = framework_Locale("task"),
		[10] = framework_Locale("decl"),
		[11] = framework_Locale("jbib"),
	}

	-- Function to check if a component has valid variations
	local function hasValidVariations(componentID)
		return GetNumberOfPedDrawableVariations(PlayerPedId(), componentID) > 0
	end

	components = _menuPool:AddSubMenu(mainmenu, framework_Locale("components"), "", true, true)
	components.Item:RightLabel("~g~>")
	for componentID, componentName in pairs(componentIDs) do
		if hasValidVariations(componentID) then
			local submenu = _menuPool:AddSubMenu(components.SubMenu, componentName, "", true, true)
			submenu.Item:RightLabel("~g~>")
			local numDrawables = GetNumberOfPedDrawableVariations(PlayerPedId(), componentID)
			for drawableID = 0, numDrawables - 1 do
				local numTextures = GetNumberOfPedTextureVariations(PlayerPedId(), componentID, drawableID)
				for textureID = 0, numTextures - 1 do
					local menuItem = NativeUI.CreateItem("Drawable " .. drawableID .. ", Texture " .. textureID, "")
					submenu.SubMenu:AddItem(menuItem)
					menuItem.Activated = function(sender, item)
						TriggerServerEvent("myMultichar:SetPedComponent", componentID, drawableID, textureID)
						SetPedComponentVariation(PlayerPedId(), componentID, drawableID, textureID, 0)
						functions_saveSkin()
					end
				end
			end
		end
	end

	_menuPool:RefreshIndex()
	_menuPool:MouseControlsEnabled(false)
	_menuPool:MouseEdgeEnabled(false)
	_menuPool:ControlDisablingEnabled(false)

	-- function makenumbertotable(number)
	-- 	id = 0

	-- 	if
	-- 		number == 1 and GetNumberOfPedTextureVariations(PlayerPedId(), id, 0) >= 1
	-- 		or GetNumberOfPedTextureVariations(PlayerPedId(), id, 1) >= 1
	-- 	then
	-- 		number = number + 1
	-- 	end
	-- 	id += id
	-- 	if tonumber(number) == nil or number == 0 then
	-- 		return false
	-- 	end
	-- 	local t = {}
	-- 	for i = 1, number do
	-- 		table.insert(t, i)
	-- 	end
	-- 	return t, extra
	-- end

	-- components = _menuPool:AddSubMenu(mainmenu, framework_Locale("components"), "", true, true)
	-- _menuPool:RefreshIndex()
	-- _menuPool:MouseControlsEnabled(false)
	-- _menuPool:MouseEdgeEnabled(false)
	-- _menuPool:ControlDisablingEnabled(false)
	-- components.Item:RightLabel("~g~>")
	-- howmanyheadcomponents = makenumbertotable(GetNumberOfPedTextureVariations(PlayerPedId(), 0))
	-- howmanybeard = makenumbertotable(GetNumberOfPedTextureVariations(PlayerPedId(), 1, 0))
	-- howmanyhair = makenumbertotable(GetNumberOfPedTextureVariations(PlayerPedId(), 2, 0))
	-- howmanyuppr = makenumbertotable(GetNumberOfPedTextureVariations(PlayerPedId(), 3, 0))
	-- howmanylowr = makenumbertotable(GetNumberOfPedTextureVariations(PlayerPedId(), 4, 0))
	-- howmanyhand = makenumbertotable(GetNumberOfPedTextureVariations(PlayerPedId(), 5, 0))
	-- howmanyfeet = makenumbertotable(GetNumberOfPedTextureVariations(PlayerPedId(), 6, 0))
	-- howmanyteef = makenumbertotable(GetNumberOfPedTextureVariations(PlayerPedId(), 7, 0))
	-- howmanyaccs = makenumbertotable(GetNumberOfPedTextureVariations(PlayerPedId(), 8, 0))
	-- howmanytask = makenumbertotable(GetNumberOfPedTextureVariations(PlayerPedId(), 9, 0))
	-- howmanydecl = makenumbertotable(GetNumberOfPedTextureVariations(PlayerPedId(), 10, 0))
	-- howmanyjbib = makenumbertotable(GetNumberOfPedTextureVariations(PlayerPedId(), 11, 0))
	-- howmanymax = makenumbertotable(GetNumberOfPedTextureVariations(PlayerPedId(), 12, 0))

	-- if howmanyheadcomponents then
	-- 	head = NativeUI.CreateListItem(framework_Locale("head"), howmanyheadcomponents, 0, nil)
	-- 	components.SubMenu:AddItem(head)
	-- 	head.OnListChanged = function(sender, item, index)
	-- 		print(index)
	-- 		SetPedComponentVariation(PlayerPedId(), 0, 0, index, 0)
	-- 	end
	-- end

	-- if howmanybeard then
	-- 	beard = NativeUI.CreateListItem(framework_Locale("beard"), howmanybeard, 0, nil)
	-- 	components.SubMenu:AddItem(beard)
	-- 	beard.OnListChanged = function(sender, item, index)
	-- 		print(index)
	-- 		SetPedComponentVariation(PlayerPedId(), 1, 0, index, 0)
	-- 	end
	-- end

	-- print(GetNumberOfPedTextureVariations(PlayerPedId(), 3, 0))

	-- if howmanyhair then
	-- 	hair = NativeUI.CreateListItem(framework_Locale("hair"), howmanyhair, 0, nil)
	-- 	components.SubMenu:AddItem(hair)
	-- 	hair.OnListChanged = function(sender, item, index)
	-- 		print(index)
	-- 		SetPedComponentVariation(PlayerPedId(), 2, 0, index, 0)
	-- 	end
	-- end

	-- if howmanyuppr then
	-- 	uppr = NativeUI.CreateListItem(framework_Locale("uppr"), howmanyuppr, 0, nil)
	-- 	components.SubMenu:AddItem(uppr)
	-- 	uppr.OnListChanged = function(sender, item, index)
	-- 		print(index)
	-- 		if functions_TableContains(howmanyheadcomponents, true) then
	-- 			index = index - 1
	-- 			drawable = 1
	-- 		end
	-- 		SetPedComponentVariation(PlayerPedId(), 3, 0, index, drawable or 0)
	-- 	end
	-- end

	-- if howmanylowr then
	-- 	lowr = NativeUI.CreateListItem(framework_Locale("lowr"), howmanylowr, 0, nil)
	-- 	components.SubMenu:AddItem(lowr)
	-- 	lowr.OnListChanged = function(sender, item, index)
	-- 		print(index - 1)
	-- 		SetPedComponentVariation(PlayerPedId(), 4, 0, index - 1, 0)
	-- 	end
	-- end

	-- if howmanyhand then
	-- 	hand = NativeUI.CreateListItem(framework_Locale("hand"), howmanyhand, 0, nil)
	-- 	components.SubMenu:AddItem(hand)
	-- 	hand.OnListChanged = function(sender, item, index)
	-- 		print(index - 1)
	-- 		SetPedComponentVariation(PlayerPedId(), 5, 0, index - 1, 0)
	-- 	end
	-- end

	-- if howmanyfeet then
	-- 	feet = NativeUI.CreateListItem(framework_Locale("feet"), howmanyfeet, 0, nil)
	-- 	components.SubMenu:AddItem(feet)
	-- 	feet.OnListChanged = function(sender, item, index)
	-- 		print(index - 1)
	-- 		SetPedComponentVariation(PlayerPedId(), 6, 0, index - 1, 0)
	-- 	end
	-- end

	-- if howmanyteef then
	-- 	teef = NativeUI.CreateListItem(framework_Locale("teef"), howmanyteef, 0, nil)
	-- 	components.SubMenu:AddItem(teef)
	-- 	teef.OnListChanged = function(sender, item, index)
	-- 		print(index - 1)
	-- 		SetPedComponentVariation(PlayerPedId(), 7, 0, index - 1, 0)
	-- 	end
	-- end

	-- if howmanyaccs then
	-- 	accs = NativeUI.CreateListItem(framework_Locale("accs"), howmanyaccs, 0, nil)
	-- 	components.SubMenu:AddItem(accs)
	-- 	accs.OnListChanged = function(sender, item, index)
	-- 		print(index - 1)
	-- 		SetPedComponentVariation(PlayerPedId(), 8, 0, index - 1, 0)
	-- 	end
	-- end

	-- if howmanytask then
	-- 	task = NativeUI.CreateListItem(framework_Locale("task"), howmanytask, 0, nil)
	-- 	components.SubMenu:AddItem(task)
	-- 	task.OnListChanged = function(sender, item, index)
	-- 		print(index - 1)
	-- 		SetPedComponentVariation(PlayerPedId(), 9, 0, index - 1, 0)
	-- 	end
	-- end

	-- if howmanydecl then
	-- 	decl = NativeUI.CreateListItem(framework_Locale("decl"), howmanydecl, 0, nil)
	-- 	components.SubMenu:AddItem(decl)
	-- 	decl.OnListChanged = function(sender, item, index)
	-- 		print(index - 1)
	-- 		SetPedComponentVariation(PlayerPedId(), 10, 0, index - 1, 0)
	-- 	end
	-- end

	-- if howmanyjbib then
	-- 	jbib = NativeUI.CreateListItem(framework_Locale("jbib"), howmanyjbib, 0, nil)
	-- 	components.SubMenu:AddItem(jbib)
	-- 	jbib.OnListChanged = function(sender, item, index)
	-- 		print(index - 1)
	-- 		SetPedComponentVariation(PlayerPedId(), 11, 0, index - 1, 0)
	-- 	end
	-- end

	-- beard = NativeUI.CreateListItem(framework_Locale("beard"), howmanybeard, 0, nil)
	-- hair = NativeUI.CreateListItem(framework_Locale("hair"), howmanyhair, 0, nil)
	-- uppr = NativeUI.CreateListItem(framework_Locale("uppr"), howmanyuppr, 0, nil)
	-- lowr = NativeUI.CreateListItem(framework_Locale("lowr"), howmanylowr, 0, nil)
	-- hand = NativeUI.CreateListItem(framework_Locale("hand"), howmanyhand, 0, nil)
	-- feet = NativeUI.CreateListItem(framework_Locale("feet"), howmanyfeet, 0, nil)
	-- teef = NativeUI.CreateListItem(framework_Locale("teef"), howmanyteef, 0, nil)
	-- accs = NativeUI.CreateListItem(framework_Locale("accs"), howmanyaccs, 0, nil)
	-- task = NativeUI.CreateListItem(framework_Locale("task"), howmanytask, 0, nil)
	-- decl = NativeUI.CreateListItem(framework_Locale("decl"), howmanydecl, 0, nil)
	-- jbib = NativeUI.CreateListItem(framework_Locale("jbib"), howmanyjbib, 0, nil)
	-- components.SubMenu:AddItem(beard)
	-- components.SubMenu:AddItem(hair)
	-- components.SubMenu:AddItem(uppr)
	-- components.SubMenu:AddItem(lowr)
	-- components.SubMenu:AddItem(hand)
	-- components.SubMenu:AddItem(feet)
	-- components.SubMenu:AddItem(teef)
	-- components.SubMenu:AddItem(accs)
	-- components.SubMenu:AddItem(task)
	-- components.SubMenu:AddItem(decl)
	-- components.SubMenu:AddItem(jbib)
end)

RegisterNetEvent("myMultichar:OpenLocationMenu")
AddEventHandler("myMultichar:OpenLocationMenu", function()
	mainmenu = NativeUI.CreateMenu(
		framework_Locale("locationselectormenu"),
		"",
		Config.NativeUIMenuOptions.Position.X,
		Config.NativeUIMenuOptions.Position.Y,
		nil,
		nil,
		nil,
		Config.NativeUIMenuOptions.Color.R,
		Config.NativeUIMenuOptions.Color.G,
		Config.NativeUIMenuOptions.Color.B,
		Config.NativeUIMenuOptions.Color.A
	)
	_menuPool:ControlDisablingEnabled(false)
	_menuPool:Add(mainmenu)
	_menuPool:RefreshIndex()
	_menuPool:MouseControlsEnabled(false)
	_menuPool:MouseEdgeEnabled(false)
	_menuPool:ControlDisablingEnabled(false)
	if Config.NativeUIBanner ~= nil then
		background = Sprite.New(
			Config.NativeUIBanner[1],
			Config.NativeUIBanner[2],
			0,
			0,
			Config.NativeUIBanner[3] or 512,
			Config.NativeUIBanner[4] or 128
		)
		mainmenu:SetBannerSprite(background, true)
	end

	for k, v in pairs(Config.Locations) do
		if v.allowedjobs and v.allowedgroups and v.allowedidentifier then
			ESX.TriggerServerCallback("myMultichar:GetAllowedlocations", function(allowed)
				if allowed then
					local item = NativeUI.CreateItem(v.name or "", "")
					mainmenu:AddItem(item)

					item.Activated = function(sender, index)
						_menuPool:CloseAllMenus()
						TriggerServerEvent("myMultichar:Changemulticharlocation", v.name)
					end
					ESX.TriggerServerCallback("myMultichar:Getlocation", function(mylocation)
						if mylocation == v.name then
							item:RightLabel("✅")
						else
							item:RightLabel("❌")
						end
					end)
				else
				end
			end, v.allowedjobs, v.allowedgroups, v.allowedidentifier)
		else
			local item = NativeUI.CreateItem(v.name or "", "")
			mainmenu:AddItem(item)

			item.Activated = function(sender, index)
				_menuPool:CloseAllMenus()
				TriggerServerEvent("myMultichar:Changemulticharlocation", v.name)
			end
			ESX.TriggerServerCallback("myMultichar:Getlocation", function(mylocation)
				if mylocation == v.name then
					item:RightLabel("✅")
				else
					item:RightLabel("❌")
				end
			end)
		end
	end
	Wait(2000)
	mainmenu:Visible(true)
end)

function getmissingnumber(chardata)
	chars = {}
	for k, v in pairs(chardata) do
		if v.id then
			table.insert(chars, v.id)
		end
	end

	local missing = 1
	table.sort(chars)
	for i = 1, #chars do
		if chars[i] ~= missing then
			return missing
		end
		missing = missing + 1
	end
	return missing
end

if NativeUI and Config.Menu == "NativeUI" then
	function openpedmenu()
		pedmenu = NativeUI.CreateMenu(framework_Locale("changeped"), "")

		_menuPool:Add(pedmenu)
		_menuPool:RefreshIndex()
		_menuPool:MouseControlsEnabled(false)
		_menuPool:MouseEdgeEnabled(false)
		_menuPool:ControlDisablingEnabled(false)
		pedmenu:Visible(true)
		local reset = NativeUI.CreateItem(framework_Locale("resetped"), "")

		pedmenu:AddItem(reset)
		reset.Activated = function(sender, index)
			ESX.TriggerServerCallback("myMultichar:getsexandskin", function(sexandskin)
				if sexandskin[1].sex == "m" then
					ped = "mp_m_freemode_01"
					spawn_LoadModel(ped)
					SetPlayerModel(PlayerId(), ped)
					DebugPrint(sexandskin[1].skin)
					TriggerEvent("skinchanger:loadSkin", json.decode(sexandskin[1].skin) or Config.DefaultSkin)
				else
					ped = "mp_f_freemode_01"
					spawn_LoadModel(ped)
					SetPlayerModel(PlayerId(), ped)
					TriggerEvent("skinchanger:loadSkin", json.decode(sexandskin[1].skin) or Config.DefaultSkin)
				end
			end)
		end
		for k, v in pairs(Config.Peds) do
			item = NativeUI.CreateItem(v.name, "")
			pedmenu:AddItem(item)
			item.Activated = function(ParentMenu, SelectedItem)
				DebugPrint(v.hash)
				spawn_LoadModel(v.hash)
				SetPlayerModel(PlayerId(), v.hash)
				TriggerServerEvent("myMultichar:SetPed", v.hash)
			end
		end
	end

	RegisterNetEvent("myMultichar:SetPedclient")
	AddEventHandler("myMultichar:SetPedclient", function(ped)
		DebugPrint("changing ped..")
		spawn_LoadModel(ped)
		SetPlayerModel(PlayerId(), ped)
		DebugPrint(ped)
	end)
end
