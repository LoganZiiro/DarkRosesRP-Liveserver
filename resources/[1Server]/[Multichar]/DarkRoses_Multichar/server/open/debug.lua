function DebugPrint(msg)
	if Config.DebugPrints then
		local source = debug.getinfo(2).short_src or ""
		local line = debug.getinfo(2).currentline or ""
		if type(msg) == "table" then
			print(
				"\27[35m[DEBUG] [table] \27[34m"
				.. table.concat(msg, ", ")
				.. " at line "
				.. line
				.. " in file "
				.. source
				.. "\27[0m"
			)
		elseif msg == nil then
			print("\27[35m[DEBUG] [nil] at line " .. line .. " in file " .. source .. "\27[0m")
		else
			print(
				"\27[35m[DEBUG] [string] \27[34m"
				.. msg
				.. "\27[35m at line "
				.. line
				.. " in file "
				.. source
				.. "\27[0m"
			)
		end
	end
end

if Config.DebugPrints then
	RegisterCommand("testid", function(source, args, rawCommand)
		local xPlayer = ESX.GetPlayerFromId(source)
		local identifier = xPlayer.getIdentifier()
		DebugPrint(identifier)
		TriggerEvent("chatMessage", "[DEBUG]", { 255, 0, 0 }, "Check console for identifier " .. identifier)
	end)
end
