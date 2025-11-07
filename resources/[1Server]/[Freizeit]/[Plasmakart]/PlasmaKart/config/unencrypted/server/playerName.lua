function GetSpecificPlayerName(player)
	local name = GetPlayerName(player) or ""

	if ESX and ESX.GetPlayerFromId then
		local xPlayer = ESX.GetPlayerFromId(player)
		if xPlayer then
			local firstName, lastName

			if type(xPlayer.get) == "function" then
				firstName = xPlayer.get("firstName") or xPlayer.get("firstname")
				lastName = xPlayer.get("lastName") or xPlayer.get("lastname")
			end

			if firstName and lastName then
				name = (firstName .. " " .. lastName):gsub("^%s*(.-)%s*$", "%1")
			elseif firstName then
				name = firstName
			end

			if (not firstName or not lastName) and type(xPlayer.getName) == "function" then
				local fullName = xPlayer.getName()
				if type(fullName) == "string" and fullName ~= "" then
					name = fullName
				end
			end
		end
	end

	return name
end