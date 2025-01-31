if Config.Relog then
	RegisterCommand('relog', function(source, args, rawCommand)
		if IsOnline == true or ESX.IsPlayerLoaded() then
			IsOnline = false
			TriggerServerEvent("MyMultichar:relog")
			ESX.SetTimeout(10000, function()
				IsOnline = true
			end)
		else
			Config.Functions.notify(framework_Locale("nouser"), source, false)
		end
	end)
end


