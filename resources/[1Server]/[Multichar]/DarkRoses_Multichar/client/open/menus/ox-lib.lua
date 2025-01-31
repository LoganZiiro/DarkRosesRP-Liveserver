if Config.Menu == "ox-lib" and GetResourceState("ox_lib") ~= "missing" then
	DebugPrint("using ox-lib menu")

	function as(value, type)
		if value == nil then
			return ""
		end
		if type == nil then
			return tostring(" " .. value)
		else
			return tostring(" | " .. value)
		end
	end

	function openInput(name, heading, type, menu)
		if type == "date" then
			input = lib.inputDialog(name, {
				{
					type = "date",
					label = name,
					icon = { "far", "calendar" },
					default = true,
					format = "DD/MM/YYYY",
					returnString = true,
				},
			})
		elseif type == "number" then
			input = lib.inputDialog(name, {
				{ type = "number", label = name, description = heading, icon = "hashtag" },
			})
		else
			input = lib.inputDialog(name, {
				{ type = "input", label = name, description = heading, required = true, min = 4, max = 16 },
			})
		end
		lib.showMenu(menu)
		return input[1]
	end

	function addmulticharstuff(index, menu, characters)
		lib.hideMenu(false)
		menu.options = {}
		table.insert(
			menu.options,
			{
				label = "List button with default index",
				values = {},
				defaultIndex = index,
				close = false,
				icon = "otter",
			}
		)
		for _, value in ipairs(characternames) do
			table.insert(menu.options[1].values, value)
		end
		if Config.MenuItems.money and characters[index].money then
			table.insert(menu.options, {
				label = framework_Locale("money") .. characters[index].money .. framework_Locale("$"),
				icon = "money-bill",
				close = false,
			})
		end
		if Config.MenuItems.bank and characters[index].bank then
			table.insert(menu.options, {
				label = framework_Locale("bank") .. " " .. characters[index].bank .. framework_Locale("$"),
				icon = "bank",
				close = false,
			})
		end
		if Config.MenuItems.cash and characters[index].bank and characters[index].money then
			table.insert(menu.options, {
				label = framework_Locale("cash")
					.. " "
					.. characters[index].money + characters[index].bank
					.. framework_Locale("$"),
				icon = "wallet",
				close = false,
			})
		end
		if Config.MenuItems.job and characters[index].jobname then
			table.insert(
				menu.options,
				{
					label = framework_Locale("job") .. " " .. characters[index].jobname,
					icon = "briefcase",
					close = false,
				}
			)
		end
		if Config.MenuItems.job_grade then
			table.insert(
				menu.options,
				{
					label = framework_Locale("job_grade") .. " " .. characters[index].gradename,
					icon = "check",
					close = false,
				}
			)
		end
		if Config.MenuItems.dateofbirth and characters[index].dateofbirth then
			table.insert(
				menu.options,
				{
					label = framework_Locale("dateofbirth") .. " " .. characters[index].dateofbirth,
					icon = "cake-candles",
					close = false,
				}
			)
		end
		if Config.MenuItems.sex and characters[index].sex then
			if characters[index].sex == "m" then
				sexx = "♂"
				sexxicon = "mars"
			else
				sexx = "♀"
				sexxicon = "venus"
			end

			table.insert(
				menu.options,
				{ label = framework_Locale("sex") .. ":  " .. sexx, icon = sexxicon, close = false }
			)
		end

		if Config.MenuItems.id then
			table.insert(
				menu.options,
				{ label = framework_Locale("id") .. " " .. characters[index].id, icon = "hashtag", close = false }
			)
		end
		if Config.MenuItems.height then
			table.insert(
				menu.options,
				{
					label = framework_Locale("height") .. " " .. characters[index].height,
					icon = "text-height",
					close = false,
				}
			)
		end
		if Config.MenuItems.hunger then
			table.insert(
				menu.options,
				{
					label = framework_Locale("hunger") .. " " .. 0 or characters[index].hunger,
					icon = "bowl-food",
					close = false,
				}
			)
		end
		if Config.MenuItems.thirst then
			table.insert(
				menu.options,
				{
					label = framework_Locale("thirst") .. " " .. 0 or characters[index].thirst,
					icon = "glass-water",
					close = false,
				}
			)
		end

		if Config.DeleteCharacters then
			table.insert(
				menu.options,
				{
					label = framework_Locale("delete"),
					icon = "trash",
					args = { "delete", characters[index].id or index },
				}
			)
		end

		if #characters < characters[1].slots then
			table.insert(menu.options, { label = framework_Locale("register_title"), icon = "plus", args = { "new" } })
		end

		if Config.MenuItems.last_seen then
			ESX.TriggerServerCallback("myMultichar:GetDate", function(date)
				table.insert(
					menu.options,
					{ label = framework_Locale("last_seen") .. " " .. tostring(date), icon = "eye", close = false }
				)
			end, characters[index].last_seen)
			contentloaded1 = true
		end
		if Config.MenuItems.created_at then
			ESX.TriggerServerCallback("myMultichar:GetDate", function(date)
				table.insert(
					menu.options,
					{
						label = framework_Locale("created_at") .. " " .. tostring(date),
						icon = "hourglass-start",
						close = false,
					}
				)
				contentloaded2 = true
			end, characters[index].created_at)
		end

		table.insert(menu.options, { label = framework_Locale("play"), icon = "play", args = { "play", index } })

		while
			Config.MenuItems.last_seen and contentloaded1 == nil
			or Config.MenuItems.created_at and contentloaded2 == nil
		do
			Wait(0)
		end
	end

	function openCharMenu(characters, index, isnew)
		camera_CreateCameraForMultichar(characters)
		if #characters == 0 then
			return
		end
		local numCoords = #Config.Locations[characters[1].multicharlocation].coords
		characternames = {}
		for _, value in ipairs(characters) do
			table.insert(characternames, value.firstname .. " " .. value.lastname)
		end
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

		count = 1
		TriggerEvent("myMultichar:GotCharData")
		Wait(1000)
		charselect = true
		camera_CreateCameraForMultichar(characters)
		menu = {
			id = "multichar",
			title = "Character Selection",
			close = false,
			controls = false,
			canClose = false,
			position = Config.OxLibMenuPosition,
			onSideScroll = function(selected, scrollIndex, args)
				if #characters ~= 1 then
					addmulticharstuff(scrollIndex, menu, characters)
					time = switchcam(scrollIndex, characters)
					lib.hideMenu()
					lib.registerMenu(menu, function(selected, scrollIndex, args)
						if args then
							if args[1] == "delete" then
								areyousuremenu(characters, args[2])
							elseif args[1] == "play" then
								if Config.SpawnSelection.Everybody then
									openspawnselector(false, "multichar", characters, args[2])
								else
									functions_PlayChar(characters[args[2]].id, false, characters[args[2]])
								end
							elseif args[1] == "new" then
								lib.hideMenu()
								openidentity(#characters + 1, args[2], characters)
							end
						end
					end)
					if GetIsLoadingScreenActive() then
						Wait(Config.LoadingWait)
						ShutdownLoadingScreen()
						ShutdownLoadingScreenNui()
					end
					if Config.ScreenFade == true then
						Wait(1000)
						DoScreenFadeIn(1000)
					end
					Wait(time or 0)
					lib.showMenu("multichar")
				end
			end,
			options = {},
		}

		addmulticharstuff(1 or index, menu, characters)

		lib.registerMenu(menu, function(selected, scrollIndex, args)
			if args then
				if args[1] == "delete" then
					areyousuremenu(characters, args[2])
				elseif args[1] == "play" then
					if Config.SpawnSelection.Everybody then
						openspawnselector(false, "multichar", characters, args[2])
					else
						functions_PlayChar(characters[args[2]].id, false, characters[args[2]])
					end
				elseif args[1] == "new" then
					lib.hideMenu()
					openidentity(#characters + 1, args[2], characters)
				end
			end
		end)
		ShutdownLoadingScreen()
		ShutdownLoadingScreenNui()
		FreezeEntityPosition(PlayerPedId(), false)

		lib.showMenu("multichar")
	end

	AddEventHandler("onResourceStop", function(resourceName)
		if GetCurrentResourceName() == resourceName then
			lib.hideMenu(false)
		end
	end)

	function areyousuremenu(characters, index)
		menu = {
			id = "areyousure",
			title = "Are you sure?",
			close = false,
			controls = false,
			canClose = true,
			onClose = function()
				openCharMenu(characters, index)
			end,
			position = Config.OxLibMenuPosition,
			options = {
				{ label = framework_Locale("no"), icon = "no" },
				{ label = framework_Locale("yes"), icon = "yes" },
			},
		}
		lib.registerMenu(menu, function(selected, scrollIndex, args)
			if selected == 2 then
				TriggerServerEvent("myMultichar:DeleteCharacter", index)
				openCharMenu(characters, index)
				lib.hideMenu()
			elseif selected == 1 then
				openCharMenu(characters, index)
			end
		end)
		lib.showMenu("areyousure")
	end

	function openidentity(chars, currentindex, characters)
		sex = "m"
		menu = {
			id = "identity",
			title = framework_Locale("register_title"),
			controls = true,
			canClose = true,
			position = Config.OxLibMenuPosition,
			options = {
				{
					label = framework_Locale("name"),
					icon = "icon1",
					value = "firstname",
				},
				{
					label = framework_Locale("lastname"),
					icon = "icon2",
					value = "lastname",
				},
				{
					label = framework_Locale("dateofbirth"),
					icon = "birthday-cake",
					value = "dateofbirth",
				},
				{
					label = framework_Locale("sex"),
					values = { framework_Locale("gender_m"), framework_Locale("gender_f") },
					defaultIndex = 1,
				},
				{
					label = framework_Locale("height"),
					icon = "text-height",
					value = "height",
				},
				{
					label = framework_Locale("confirm"),
					icon = "checkmark",
					value = "confirm",
				},
			},
			onSideScroll = function(selected, scrollIndex, args)
				if selected == framework_Locale("gender_m") then
					sex = "m"
				else
					sex = "f"
				end
			end,
			onClose = function()
				openCharMenu(characters, currentindex, true)
			end,
		}
		lib.registerMenu(menu, function(selected, scrollIndex, args)
			if selected == 1 then
				firstnameStr = openInput(framework_Locale("insert_name"), framework_Locale("name"), nil, "identity")
			elseif selected == 2 then
				lastnameStr =
					openInput(framework_Locale("insertlastname"), framework_Locale("lastname"), "string", "identity")
			elseif selected == 3 then
				dateofbirthStr = openInput(
					framework_Locale("insertdateofbirth"),
					framework_Locale("dateofbirth"),
					"date",
					"identity"
				)
			elseif selected == 5 then
				heightStr =
					openInput(framework_Locale("insertheight"), framework_Locale("height"), "number", "identity")
			elseif selected == 6 then
				if
					functions_containsWordsOrNumbers(firstnameStr)
					and functions_containsWordsOrNumbers(lastnameStr)
					and type(heightStr) == "number"
				then
					if Config.SpawnSelection.FirstJoin then
						openspawnselector(true, "identity")
					else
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
						SetEntityVisible(PlayerPedId(), true)
						DebugPrint("spawning char upon new creation")
						TriggerServerEvent("myMultichar:CharacterChosen", chars, true, nil)
					end
				else
					Config.Functions.notify(Translation[Config.Locale]["register_error"], source, false)
					lib.showMenu("identity")
				end
			end
		end)
		lib.showMenu("identity")

		ShutdownLoadingScreen()
		ShutdownLoadingScreenNui()
		FreezeEntityPosition(PlayerPedId(), false)
	end

	function openfirstidentity()
		sex = "m"
		menu = {
			id = "firstidentity",
			title = "First Identity",
			close = false,
			controls = false,
			canClose = false,
			position = Config.OxLibMenuPosition,
			options = {
				{
					label = framework_Locale("name"),
					icon = "icon1",
					value = "firstname",
				},
				{
					label = framework_Locale("lastname"),
					icon = "icon2",
					value = "lastname",
				},
				{
					label = framework_Locale("dateofbirth"),
					icon = "birthday-cake",
					value = "dateofbirth",
				},
				{
					label = framework_Locale("sex"),
					values = { framework_Locale("gender_m"), framework_Locale("gender_f") },
					defaultIndex = 1,
				},
				{
					label = framework_Locale("height"),
					icon = "text-height",
					value = "height",
				},
				{
					label = framework_Locale("confirm"),
					icon = "checkmark",
					value = "confirm",
				},
			},
			onSideScroll = function(selected, scrollIndex, args)
				if selected == framework_Locale("gender_m") then
					sex = "m"
				else
					sex = "f"
				end
			end,
		}
		lib.registerMenu(menu, function(selected, scrollIndex, args)
			if selected == 1 then
				firstnameStr =
					openInput(framework_Locale("insert_name"), framework_Locale("name"), nil, "firstidentity")
			elseif selected == 2 then
				lastnameStr = openInput(
					framework_Locale("insertlastname"),
					framework_Locale("lastname"),
					"string",
					"firstidentity"
				)
			elseif selected == 3 then
				dateofbirthStr = openInput(
					framework_Locale("insertdateofbirth"),
					framework_Locale("dateofbirth"),
					"date",
					"firstidentity"
				)
			elseif selected == 5 then
				heightStr =
					openInput(framework_Locale("insertheight"), framework_Locale("height"), "number", "firstidentity")
			elseif selected == 6 then
				if
					functions_containsWordsOrNumbers(firstnameStr)
					and functions_containsWordsOrNumbers(lastnameStr)
					and type(heightStr) == "number"
				then
					if Config.SpawnSelection.FirstJoin then
						openspawnselector(true, "firstidentity")
					else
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
						SetEntityVisible(PlayerPedId(), true)
						DebugPrint("spawning char upon new creation")
						TriggerServerEvent("myMultichar:CharacterChosen", 1, true, nil)
					end
				else
					Config.Functions.notify(Translation[Config.Locale]["register_error"], source, false)
					lib.showMenu("firstidentity")
				end
			end
		end)
		lib.showMenu("firstidentity")
		ShutdownLoadingScreen()
		ShutdownLoadingScreenNui()
		FreezeEntityPosition(PlayerPedId(), false)
	end

	function openspawnselector(isNew, lastmenu, characters, index)
		if isNew then
			menu = {
				id = "spawnselector",
				title = "Spawn Selector",
				close = false,
				controls = false,
				canClose = false,
				position = Config.OxLibMenuPosition,
				options = {},
				onSelected = function(selected, secondary, args)
					camera_DefaultSpawnSelectorCam(selected)
				end,
			}

			for k, v in ipairs(Config.SpawnSelectorLocations) do
				table.insert(menu.options, { label = v.label, icon = "icon1", value = k })
			end

			lib.registerMenu(menu, function(selected, scrollIndex, args)
				coords = Config.SpawnSelectorLocations[selected].coords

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
				SetEntityCoords(PlayerPedId(), coords.x, coords.y, coords.z)
				SetEntityVisible(PlayerPedId(), true)
				DebugPrint("spawning char upon new creation")
				SetCamActive(cam, false)

				TriggerServerEvent("myMultichar:CharacterChosen", 1, true, nil, coords)
				TriggerEvent("myMultichar:SpawnCharacterr", { [1] = coords, [2] = true })
			end)
			lib.showMenu("spawnselector")
		else
			menu = {
				id = "spawnselector",
				title = "Spawn Selector",
				close = false,
				controls = false,
				canClose = true,
				position = Config.OxLibMenuPosition,
				options = {},
				onSelected = function(selected, secondary, args)
					camera_DefaultSpawnSelectorCam(selected)
				end,
				onClose = function()
					openCharMenu(characters, index)
				end,
			}

			for k, v in ipairs(Config.SpawnSelectorLocations) do
				table.insert(menu.options, { label = v.label, icon = "icon1", value = k })
			end

			table.insert(
				menu.options,
				{ label = framework_Locale("last_location"), icon = "checkmark", value = "confirm", args = { "last" } }
			)

			lib.registerMenu(menu, function(selected, scrollIndex, args)
				if args == nil then
					coords = Config.SpawnSelectorLocations[selected].coords

					makeplayerunreadyforcam()
					lib.hideMenu(false)
					functions_PlayChar(characters[index].id, false, characters[index], coords)
				else
					makeplayerunreadyforcam()
					lib.hideMenu(false)
					functions_PlayChar(characters[count].id, false, characters[count])
				end
			end)
			lib.showMenu("spawnselector")
		end
	end

	function openpedmenu()
		menu = {
			id = "pedmenu",
			title = "Ped Menu",
			close = false,
			controls = false,
			canClose = false,
			position = Config.OxLibMenuPosition,
			options = {},
		}
		for k, v in pairs(Config.Peds) do
			table.insert(menu.options, { label = v.name, args = { k, v } })
		end

		lib.registerMenu(menu, function(selected, scrollIndex, args)
			v = args[2]
			TriggerServerEvent("myMultichar:ChangePed", v.hash, source)

			if v.hash == "none" then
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
				player = PlayerPedId()
				SetPedDefaultComponentVariation(player)
			end
			lib.hideMenu()
		end)

		lib.showMenu("pedmenu")
	end

	function adminmenu(chardata)
		menu = {
			id = "adminmenu",
			title = framework_Locale("editmenu"),
			close = true,
			controls = true,
			canClose = true,
			position = Config.OxLibMenuPosition,
			options = {},
		}

		for k, v in pairs(chardata) do
			table.insert(menu.options, { label = v.firstname .. "|" .. v.lastname, args = { k, v, chardata } })
		end

		ESX.TriggerServerCallback("myMultichar:Getlocation2", function(location)
			table.insert(
				menu.options,
				{
					label = framework_Locale("multicharlocation" .. as(location or Config.DefaultLocation)),
					icon = "house",
					args = {},
				}
			)
		end, chardata[1].identifier)

		ESX.TriggerServerCallback("myMultichar:Getslots", function(slots)
			table.insert(
				menu.options,
				{ label = framework_Locale("multicharslots" .. as(slots or Config.Slots)), icon = "user", args = {} }
			)
		end, chardata[1].identifier)

		lib.registerMenu(menu, function(selected, scrollIndex, args)
			if args[1] == "multicharslots" then
				inserted = functions_KeyBoardInput(framework_Locale("insertslots"), "", 20)
				change = tonumber(inserted)
				lib.hideMenu()
				adminmenu(charData)
				if change and change ~= "" then
					TriggerServerEvent("myMultichar:Changeslots", change, chardata[1].identifier)
				end
			elseif args[1] == "multicharlocation" then
				inserted = functions_KeyBoardInput(framework_Locale("insertlocation"), "", 20)
				change = tostring(inserted)
				if change and change ~= "" and functions_TableContains(locationnames, change) then
					TriggerServerEvent("myMultichar:Changemulticharlocation2", change, chardata[1].identifier)
					lib.hideMenu()
					adminmenu(charData)
				else
					Config.Functions.notify(framework_Locale("locationnotfound"), source, false)
				end
			else
				openadminsubmenu(args[2], args[1], args[3])
			end
		end)

		lib.showMenu("adminmenu")
	end

	function openadminsubmenu(chardata, index, lastdata)
		menu = {
			id = "adminsubmenu",
			title = framework_Locale("editmenu"),
			close = false,
			controls = false,
			canClose = true,
			position = Config.OxLibMenuPosition,
			options = {},
			onCheck = function(selected, checked, args)
				TriggerServerEvent("myMultichar:Changepedallow", args[2].identifier, checked)
			end,
			onClose = function()
				adminmenu(lastdata)
			end,
		}

		v = chardata
		for x, y in pairs(json.decode(v.accounts)) do
			if x == "money" then
				moneyy = y
			elseif x == "black_money" then
				black_money = y
			elseif x == "bank" then
				bankk = y
			end
		end

		table.insert(
			menu.options,
			{ label = framework_Locale("name") .. as(v.firstname, 1), args = { "firstname", chardata, index } }
		)
		table.insert(
			menu.options,
			{ label = framework_Locale("lastname") .. as(v.lastname, 1), args = { "lastname", chardata, index } }
		)
		table.insert(
			menu.options,
			{ label = framework_Locale("money") .. as(0 or moneyy, 1), args = { "money", chardata, index } }
		)
		table.insert(
			menu.options,
			{ label = framework_Locale("bank") .. as(0 or bankk, 1), args = { "bank", chardata, index } }
		)
		table.insert(
			menu.options,
			{ label = framework_Locale("cash") .. as(0 or moneyy + bankk, 1), args = { "cash", chardata, index } }
		)
		table.insert(
			menu.options,
			{ label = framework_Locale("job") .. as(v.job, 1), args = { "job", chardata, index } }
		)
		table.insert(
			menu.options,
			{ label = framework_Locale("dateofbirth") .. as(v.dateofbirth), args = { "dateofbirth", chardata, index } }
		)
		table.insert(menu.options, { label = framework_Locale("id") .. as(v.id, 1), args = { "id", chardata, index } })
		table.insert(
			menu.options,
			{ label = framework_Locale("height") .. as(v.height, 1), args = { "height", chardata, index } }
		)

		table.insert(
			menu.options,
			{ label = framework_Locale("pedmode") .. as(v.pedmode, 1), args = { "pedmode", chardata, index } }
		)
		table.insert(
			menu.options,
			{
				label = framework_Locale("ped") .. as(v.ped, 1),
				checked = chardata.pedallowed,
				args = { "ped", chardata, index },
			}
		)

		lib.registerMenu(menu, function(selected, scrollIndex, args)
			if selected == 1 then
				newfirstname = openInput(framework_Locale("insert_name"), framework_Locale("name"), nil, "adminmenu")
				TriggerServerEvent("myMultichar:Changefirstname", args[2].identifier, newfirstname)
			elseif selected == 2 then
				newlastname =
					openInput(framework_Locale("insertlastname"), framework_Locale("lastname"), "string", "adminmenu")
				TriggerServerEvent("myMultichar:Changelastname", args[2].identifier, newlastname)
			elseif selected == 3 then
				newmoney = openInput(framework_Locale("insertmoney"), framework_Locale("money"), "number", "adminmenu")
				TriggerServerEvent("myMultichar:Changemoney", args[2].identifier, newmoney)
			elseif selected == 4 then
				newbank = openInput(framework_Locale("insertbank"), framework_Locale("bank"), "number", "adminmenu")
				TriggerServerEvent("myMultichar:Changebank", args[2].identifier, newbank)
			elseif selected == 6 then
				newjob = openInput(framework_Locale("insertjob"), framework_Locale("job"), nil, "adminmenu")
				TriggerServerEvent("myMultichar:Changejob", args[2].identifier, newjob)
			elseif selected == 7 then
				newdateofbirth = openInput(
					framework_Locale("insertdateofbirth"),
					framework_Locale("dateofbirth"),
					"date",
					"adminmenu"
				)
				TriggerServerEvent("myMultichar:Changedateofbirth", args[2].identifier, newdateofbirth)
			elseif selected == 9 then
				newheight =
					openInput(framework_Locale("insertheight"), framework_Locale("height"), "number", "adminmenu")
				TriggerServerEvent("myMultichar:Changeheight", args[2].identifier, newheight)
			elseif selected == "job_grade" then
				newjob_grade =
					openInput(framework_Locale("insertjob_grade"), framework_Locale("job_grade"), "number", "adminmenu")
				TriggerServerEvent("myMultichar:Changejob_grade", args[2].identifier, newjob_grade)
			elseif selected == 10 then
				newpedmode =
					openInput(framework_Locale("insertpedmode"), framework_Locale("pedmode"), "string", "adminmenu")
				TriggerServerEvent("myMultichar:Changepedmode", args[2].identifier, newpedmode)
			end
		end)
		lib.showMenu("adminsubmenu")
	end

	function functions_IsLocationAllowed(job, group, identifier, jobs, groups, identifiers)
		if jobs == nil and groups == nil and identifiers == nil then
			return true
		elseif functions_TableContains(jobs, job) then
			return true
		elseif functions_TableContains(groups, group) then
			return true
		elseif functions_TableContains(identifiers, identifier) then
		else
			return false
		end
	end

	function selectlocationmenu(data)
		job = data[1]
		group = data[2]
		identifier = data[3]

		menu = {
			id = "selectlocation",
			title = framework_Locale("locationselectormenu"),
			close = false,
			controls = true,
			canClose = true,
			position = Config.OxLibMenuPosition,
			options = {},
		}
		for k, v in pairs(Config.Locations) do
			if
				functions_IsLocationAllowed(job, group, identifier, v.allowedjobs, v.allowedgroups, v.allowedidentifier)
			then
				table.insert(menu.options, { label = v.label, args = { k, v } })
			end
		end
		if #menu.options == 0 then
			Config.Functions.notify(framework_Locale("nopermission"), source, true)
		end
		lib.registerMenu(menu, function(selected, scrollIndex, args)
			TriggerServerEvent("myMultichar:Changemulticharlocation", args[2].name)
			lib.hideMenu()
		end)
		lib.showMenu("selectlocation")
	end

	RegisterNetEvent("myMultichar:OpenPedMenu")
	AddEventHandler("myMultichar:OpenPedMenu", function()
		openpedmenu()
	end)
	RegisterNetEvent("myMultichar:OpenLocationMenu")
	AddEventHandler("myMultichar:OpenLocationMenu", function(data)
		selectlocationmenu(data)
	end)

	RegisterNetEvent("myMultichar:OpenAdminMenu")
	AddEventHandler("myMultichar:OpenAdminMenu", function(chardata)
		adminmenu(chardata)
	end)
end
