Config.Functions = {
	onCamerastart = function()
		-- print("camera is starting to form..")
	end,
	onCameraEnd = function()
		-- print("camera is finishing")
	end,
	openidentity = function()
		-- IF YOU HAVE YOUR OWN IDENTITY PUT IT HERE, HAS TO BE IN A WHILE LOOP
		-- IF YOU DONT HAVE YOUR OWN IDENTITY, DONT TOUCH THIS

		ownidentity = false -- SET THIS TO TRUE IF YOU USE YOUR OWN IDENTITY
		--TriggerEvent('esx_identity:showRegisterIdentity')
		-- add your own identity trigger here
		-- be careful your identity will take over how spawning works in the first time, and it will take over the way that a player spawns.

		-- this event here should be triggered when the player is done with the identity
		-- 1 = spawnpoint coords, 2 = isnew, 3 = id
		-- data = { [1] = nil, [2] = true [3] = 1}
		--TriggerClientEvent("myMultichar:SpawnCharacterr", data)
	end,
	-- NOTE: BECAUSE OF HOW THE MULTICHAR IS SET UP DIFFERENT IDENTITIES WILL WORK WITH THIS SCRIPT BUT THEY NEED TO BE MODIFIED, IF YOU WANT FURTHER EXPLANATION READ THE README.MD ABOUT THIS!!
	onRegister = function(firstname, lastname, dob, sex, height, charid)
		-- print ("im in registered!")
	end,
	onPlay = function(isnew)
	-- print("ive spawned!")

		if isnew then 
			-- print("im new!")
		else
			-- print("im not new!")
		end
	
	end,
	onSwitching = function(oldcamera, newcamera)
		-- this function is one line before switching :)
	end,

	whileincharselectthread = function()
		DisableAllControlActions(0)
		EnableControlAction(0, 1)
		EnableControlAction(0, 2)
		EnableControlAction(0, 4)
		EnableControlAction(0, 6)
		EnableControlAction(0, 10)
		EnableControlAction(0, 11)
		EnableControlAction(0, 18)
		EnableControlAction(0, 202) -- ESC ONE OF BOTH IS ESC LOL
		EnableControlAction(0, 200) --ESC
		DisableControlAction(0, 73)
		DisableControlAction(0, 0)
		DisableControlAction(0, 18)
		DisableControlAction(0, 24)
		DisableControlAction(0, 25)
		DisableControlAction(0, 47)
		DisableControlAction(0, 58)
		DisableControlAction(0, 73)
		HideHudComponentThisFrame(11)
		HideHudComponentThisFrame(12)
		HideHudComponentThisFrame(21)
		HideHudAndRadarThisFrame()
		DisplayRadar(false)
		SetEntityInvincible(PlayerPedId(), true)
		SetEntityVisible(PlayerPedId(), true)
		-- print("in char select")
	end,

	whilenotincharselectthread = function()
		-- print("not in charselect")
	end,

	notify = function(txt, source, type)
		if type == true then
			-- server side
			local xPlayer = ESX.GetPlayerFromId(source)
			xPlayer.showNotification(txt)
		else
			ESX.ShowNotification(txt)
			-- client side
		end
	end,

	openskinmenu = function()
		if GetResourceState("myCharCreator") == "missing" then
			TriggerEvent("esx_skin:openSaveableMenu", function()
				finished = true
			end, function()
				finished = true
			end)
			repeat
				Wait(200)
			until finished
		else
			TriggerEvent("myCreator:openMenu")
		end
	end,

	Isaboat = function(vehicleModelHash, vehicletablesql)
		-- List of known boat model hashes
		local boatModelHashes = {
			GetHashKey("seashark"),
			GetHashKey("dinghy"),
			GetHashKey("speeder"),
			GetHashKey("jetmax"),
			GetHashKey("tropic"),
			GetHashKey("tug"),
			-- Add more boat model hashes here
		}

		for _, boatHash in pairs(boatModelHashes) do
			if vehicleModelHash == boatHash or not IsThisModelACar(vehicleModelHash) then
				return true
			end
		end

		return false -- or vehicletablesql.type == "car"
	end,
}

function istable(table)
	if table == nil then
		return false
	end
	return type(table) == "table"
end
