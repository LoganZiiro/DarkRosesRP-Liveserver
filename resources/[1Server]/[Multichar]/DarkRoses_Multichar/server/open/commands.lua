RegisterCommand(framework_Locale("multicharadmincommand"), function(source, args, rawCommand)
	xPlayer = ESX.GetPlayerFromId(source)
	if
		functions_TableContains(Config.AdminGroups, xPlayer.getGroup())
		or IsPlayerAceAllowed(source, "myMultichar.IsAdmin")
	then
		if args[1] and ESX.GetPlayerFromId(args[1]) ~= nil then
			TriggerClientEvent("myMultichar:OpenAdminMenu", source, sql_GetMulticharData(args[1]))
		else
			Config.Functions.notify(framework_Locale("multicharedithelpnumber"), source, true)
		end
	else
		Config.Functions.notify(framework_Locale("wronggroup"), source, true)
	end
end)

RegisterCommand(framework_Locale("openpedmenuothers"), function(source, args, rawCommand)
	xPlayer = ESX.GetPlayerFromId(source)
	if
		functions_TableContains(Config.AdminGroups, xPlayer.getGroup())
		or IsPlayerAceAllowed(source, "myMultichar.IsAdmin")
	then
		if args[1] and ESX.GetPlayerFromId(args[1]) ~= nil then
			TriggerClientEvent("myMultichar:OpenPedMenu", args[1])
		else
			Config.Functions.notify(framework_Locale("multicharedithelpnumber"), source, true)
		end
	else
		Config.Functions.notify(framework_Locale("wronggroup"), source, true)
	end
end)

RegisterCommand(framework_Locale("openpedmenu"), function(source, args, rawCommand)
	if sql_GetPedMenuAllowed(source) or IsPlayerAceAllowed(source, "myMultichar.OpenPedMenu") then
		TriggerClientEvent("myMultichar:OpenPedMenu", source)
	else
		Config.Functions.notify(framework_Locale("pednotallowed"), source, true)
	end
end)

RegisterCommand(framework_Locale("locationselectioncommand"), function(source, args, rawCommand)
	xPlayer = ESX.GetPlayerFromId(source)
	if xPlayer then
		job = xPlayer.getJob()
		group = xPlayer.getGroup()
		identifier = string.gsub(xPlayer.getIdentifier(), "char%d:", "")
		data = { job, group, identifier }
		TriggerClientEvent("myMultichar:OpenLocationMenu", source, data)
	else
		Config.Functions.notify(framework_Locale("nouser"), source, true)
	end
end)

RegisterCommand(framework_Locale("setslots"), function(source, args, rawCommand)
	if
		functions_TableContains(Config.AdminGroups, xPlayer.getGroup())
		or IsPlayerAceAllowed(source, "myMultichar.IsAdmin")
	then
		if args[1] and args[2] then
			identifierwithoutprefix = string.gsub(args[1], "char%d:", "")

			local slots = MySQL.scalar.await("SELECT `slots` FROM `multicharacter_slots` WHERE identifier = ?", {
				identifierwithoutprefix,
			})
			if slots == nil then
				MySQL.update("INSERT INTO `multicharacter_slots` (`identifier`, `slots`) VALUES (?, ?)", {
					identifierwithoutprefix,
					args[2],
				})
				Config.Functions.notify(framework_Locale("slotsadd", args[1], args[2]), source, true)
			else
				MySQL.update("UPDATE `multicharacter_slots` SET `slots` = ? WHERE `identifier`LIKE ?", {
					args[2],
					args[1],
				})
				Config.Functions.notify(framework_Locale("slotsadd", args[1], args[2]), source, true)
			end
		else
			Config.Functions.notify(framework_Locale("multicharedithelpnumber"), source, true)
		end
	else
		Config.Functions.notify(framework_Locale("wronggroup"), source, true)
	end
end)

RegisterCommand(framework_Locale("resetslots"), function(source, args, rawCommand)
	xPlayer = ESX.GetPlayerFromId(source)
	if
		functions_TableContains(Config.AdminGroups, xPlayer.getGroup())
		or IsPlayerAceAllowed(source, "myMultichar.IsAdmin")
	then
		if args[1] then
			local slots = MySQL.scalar("SELECT `slots` FROM `multicharacter_slots` WHERE identifier = ?", {
				args[1],
			})

			if slots ~= nil then
				MySQL.update("DELETE FROM `multicharacter_slots` WHERE `identifier` = ?", {
					args[1],
				})
				Config.Functions.notify(framework_Locale("slotsresetnotify", args[1]), source, true)
			end
		else
			Config.Functions.notify(framework_Locale("multicharedithelpnumber"), source, true)
		end
	else
		Config.Functions.notify(framework_Locale("wronggroup"), source, true)
	end
end)

RegisterCommand(framework_Locale("enablechar"), function(source, args, rawCommand)
	xPlayer = ESX.GetPlayerFromId(source)
	if
		functions_TableContains(Config.AdminGroups, xPlayer.getGroup())
		or IsPlayerAceAllowed(source, "myMultichar.IsAdmin")
	then
		if args[1] and args[2] then
			local selectedCharacter = "char" .. args[2] .. ":" .. args[1]

			MySQL.update("UPDATE `users` SET `disabled` = 0 WHERE identifier = ?", {
				selectedCharacter,
			}, function(result)
				if result > 0 then
					Config.Functions.notify(framework_Locale("charenabled", args[2], args[1]), source, true)
				else
					Config.Functions.notify(framework_Locale("charnotfound", args[2], args[1]), source, true)
				end
			end)
		else
			Config.Functions.notify(framework_Locale("multicharedithelpnumber"), source, true)
		end
	else
		Config.Functions.notify(framework_Locale("wronggroup"), source, true)
	end
end)

RegisterCommand(framework_Locale("disablechar"), function(source, args, rawCommand)
	xPlayer = ESX.GetPlayerFromId(source)
	if
		functions_TableContains(Config.AdminGroups, xPlayer.getGroup())
		or IsPlayerAceAllowed(source, "myMultichar.IsAdmin")
	then
		if args[1] and args[2] then
			local selectedCharacter = "char" .. args[2] .. ":" .. args[1]

			MySQL.update("UPDATE `users` SET `disabled` = 1 WHERE identifier = ?", {
				selectedCharacter,
			}, function(result)
				if result > 0 then
					Config.Functions.notify(framework_Locale("chardisabled", args[2], args[1]), source, true)
				else
					Config.Functions.notify(framework_Locale("charnotfound", args[2], args[1]), source, true)
				end
			end)
		else
			Config.Functions.notify(framework_Locale("multicharedithelpnumber"), source, true)
		end
	else
		Config.Functions.notify(framework_Locale("wronggroup"), source, true)
	end
end)
