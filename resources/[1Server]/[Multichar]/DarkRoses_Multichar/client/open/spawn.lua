
CreateThread(function ()
	while true do
		 Wait(100)
		 if NetworkIsSessionActive() or NetworkIsPlayerActive(PlayerId()) then
		   exports['spawnmanager']:setAutoSpawn(false)
		   Wait(1001)
		   break
		 end
	end
end)


RegisterNetEvent("myMultichar:SpawnCharacterr")
AddEventHandler("myMultichar:SpawnCharacterr", function(data)
	if type(data[1]) == "string" then
		spawn = json.decode(data[1])
	elseif type(data[1]) == "table" or type(data[1]) == "vector3" then
		spawn = data[1]
	else
		spawn = Config.DefaultSpawn
	end

	isnew = data[2]
	charid = data[3]
	if isnew == false or isnew == nil then
		spawn_FinishSpawn(spawn, isnew, charid)
	elseif isnew == true then
		spawn_FinishSpawn(spawn, isnew, charid)
	end
end)

function spawn_FinishSpawn(pos, isnew, charid)
	if isnew == 1 then
		isnew = true
	elseif isnew == 0 then
		isnew = false
	end

	if isnew then
		SetEntityCoords(PlayerPedId(), pos.x, pos.y, functions_GetSafeZCoords(pos))
		SetEntityHeading(PlayerPedId(), pos.w or 200.0)
	end
	TriggerServerEvent("myMultichar:checkforjobs")
	if camvehicle then
		DeleteEntity(camvehicle)
	end

	if Config.Menu == "NativeUI" then
		_menuPool:CloseAllMenus()
	end

	if Config.Routingbuckets then
		TriggerServerEvent("einreise:resetroutingbucket")
	end

	if Config.SpawnCamera then
		camera_PlaySpawningCamera(pos, isnew)
	end
	spawn_MakePlayerActive(isnew, pos)
	if isnew and Config.SpawnSelection.Everybody == false then
		TriggerServerEvent("myMultichar:GetSpawn", pos)
	end

	spawn_AfterSpawn()
	SetEntityInvincible(PlayerPedId(), false)
end

function spawn_AfterSpawn()
	if GetResourceState("xn_tattoos") == "started" then
		ESX.TriggerServerCallback("SmallTattoos:GetPlayerTattoos", function(tattooList)
			if tattooList then
				ClearPedDecorations(PlayerPedId())
				for k, v in pairs(tattooList) do
					if v.Count ~= nil then
						for i = 1, v.Count do
							SetPedDecoration(PlayerPedId(), v.collection, v.nameHash)
						end
					else
						SetPedDecoration(PlayerPedId(), v.collection, v.nameHash)
					end
				end
				currentTattoos = tattooList
			end
		end)
	end

	if GetResourceState("esx_ambulancejob") == "started" then
		ESX.TriggerServerCallback("esx_ambulancejob:getDeathStatus", function(shouldDie)
			if shouldDie then
				Wait(100)
				TriggerEvent("esx:onPlayerDeath")
			end
		end)
	end
end

function spawn_MakePlayerActive(isnew, pos)
	player = PlayerPedId()
	SetEntityHeading(player, pos.w or 200.0)
	SetEntityVisible(player, true)
	SetFocusEntity(player)
	FreezeEntityPosition(player, false)
	SetPedAoBlobRendering(player, true)
	RenderScriptCams(0, false, false, false, false)
	makeplayerunreadyforcam()

	if isnew then
		SetCamActive(cam, false)
		DestroyCam(cam, true)
		DisplayHud(true)
		DisplayRadar(true)
		--TriggerServerEvent("myMultiChar:loadCharacter", ESX.GetPlayerData().job.name)
		FreezeEntityPosition(PlayerPedId(), false)
		SetEntityVisible(PlayerPedId(), true)
		TriggerServerEvent("esx:onPlayerSpawn")
		TriggerEvent("esx:onPlayerSpawn")
		TriggerEvent("playerSpawned")
		TriggerEvent("esx:restoreLoadout")
		TriggerEvent("skinchanger:loadSkin", Config.DefaultSkin)
		if GetResourceState("qs-inventory") == "started" then
			TriggerEvent("inventory:client:GiveStacrterItems")
		else
			TriggerServerEvent("myMultichar:GiveItems")
		end
		DisplayHud(true)
		DisplayRadar(true)
		SetEntityInvincible(player, false)
		if Config.CameraType ~= nil and Config.CameraType == "gtaonline" then
			SetCamActive(cam, false)
		end
		Wait(2000)
		Config.Functions.openskinmenu(isnew)
		Config.Functions.onPlay(true)
		playJoinSound()
		Wait(2000) 
	else
		DisplayHud(true)
		DisplayRadar(true)
		TriggerServerEvent("esx:onPlayerSpawn")
		TriggerEvent("esx:onPlayerSpawn")
		TriggerEvent("playerSpawned")
		TriggerEvent("esx:restoreLoadout")
		TriggerEvent("myMultichar:loaded")
		TriggerServerEvent("myMultiChar:loadCharacter")
		TriggerEvent("myMultichar:loadPedSkin")
		ismale = GetEntityModel(PlayerPedId()) == GetHashKey("mp_m_freemode_01")
		isfemale = GetEntityModel(PlayerPedId()) == GetHashKey("mp_f_freemode_01")
		if ismale or not isfemale then
			currentmodel = GetEntityModel(PlayerPedId())
			TriggerServerEvent("myMultichar:LoadModel", currentmodel)
		end
		SetEntityInvincible(player, false)
		Config.Functions.onPlay(false)
		if GetResourceState("xsound") ~= "started" and Config.JoinSound then
			print("xsound isnt started, and Config.Joinsound is true, fix one of those please.")
			return
		end
		xSound = exports.xsound
		playJoinSound()
		Wait(2000) 
	end
end
function gethealthfromconfig()
	for k, v in pairs(Config.Peds) do
		if v.hash == GetEntityModel(ped) then
			return v.health
		end
	end
end

function spawn_LoadModel(model, id)
	mdhash = GetHashKey(model)
	if IsModelValid(model) then
		while not HasModelLoaded(mdhash) do
			RequestModel(mdhash)
			Wait(0)
		end
	end
	if id and IsModelValid(model) then
		player = GetPlayerPed(id)
		SetPlayerModel(player, mdhash)
	end

	SetModelAsNoLongerNeeded(mdhash)
end

if ESX and ESX.PlayerLoaded == false then
	TriggerServerEvent("myMultichar:SetupCharacters2")
end

RegisterNetEvent("myMultichar:loadModel")
AddEventHandler("myMultichar:loadModel", function(model, id)
	spawn_LoadModel(model, id)
end)

function doesexist(thing)
	if thing == nil then
		return false
	else
		return true
	end
end
RegisterNetEvent("myMultichar:loadPedSkin")
AddEventHandler("myMultichar:loadPedSkin", function(skin, ped2, pedcomponents2)
	DebugPrint(ESX.DumpTable(pedcomponents2))
	if ped2 ~= nil and pedcomponents2 ~= nil then
		if ped2 == "none" then
			TriggerEvent("skinchanger:loadSkin", skin)
		else
			spawn_LoadModel(ped2)
			SetPlayerModel(PlayerId(), ped2)
			SetPedDefaultComponentVariation(PlayerPedId())
			for k, v in pairs(pedcomponents2) do
				SetPedComponentVariation(PlayerPedId(), tonumber(k), tonumber(v[1]), tonumber(v[2]), 0)
			end
		end
	else
		ESX.TriggerServerCallback("MyMultichar:GetPed", function(ped, pedcomponents)
			if ped == nil then
				ped = "none"
			end

			DebugPrint(ped)
			DebugPrint(pedcomponents)

			if ped ~= "none" then
				spawn_LoadModel(ped)
				SetPlayerModel(PlayerId(), ped)
				for k,v in pairs(Config.Peds) do 
					if v.hash == ped then
						SetEntityMaxHealth(PlayerPedId(), v.health)
						SetEntityHealth(PlayerPedId(), v.health)
					end
				end
				if pedcomponents == "none" or pedcomponents == nil or next(pedcomponents) == nil then
					SetPedDefaultComponentVariation(PlayerPedId())
				else
					SetPedDefaultComponentVariation(PlayerPedId())
					for k, v in pairs(pedcomponents) do
						SetPedComponentVariation(PlayerPedId(), tonumber(k), tonumber(v[1]), tonumber(v[2]), 0)
					end
				end
			else
				if skin == nil then
					ESX.TriggerServerCallback("esx_skin:getPlayerSkin", function(skin, jobSkin)
						if skin == nil then
							TriggerEvent("skinchanger:loadSkin", Config.DefaultSkin)
						else
							TriggerEvent("skinchanger:loadSkin", skin)
						end
					end)
				else
					TriggerEvent("skinchanger:loadSkin", skin)
				end
			end
		end)
	end
end)

function isNotMichael()
	return GetEntityModel(PlayerPedId()) ~= GetHashKey("player_zero")
end

function WaitingForPlayerToBeLoaded()
	duration = 0
	local start = GetGameTimer()

	ScreenFadeOut(duration)

	while not isNotMichael() and HasCollisionLoadedAroundEntity(PlayerPedId()) do
		Wait(0)
		if GetGameTimer() - start >= 5000 then
			print("Error: Player or map failed to load within 5 seconds")
			ScreenFadeOut(duration)
			return
		end
	end
	duration = 500
Wait(Config.WaitTimeOnStart)
	ScreenFadeIn(duration)
end

function ScreenFadeIn(duration)
	DoScreenFadeIn(duration)
	while not IsScreenFadedIn() do
		Wait(0)
	end
end

function ScreenFadeOut(duration)
	DoScreenFadeOut(duration)
	while not IsScreenFadedOut() do
		Wait(0)
	end
end


function playJoinSound()
	if Config.JoinSound then
		xSound = exports.xsound
		songlink = Config.JoinSoundData.sound
		DJPos = GetEntityCoords(PlayerPedId())
		distance = Config.JoinSoundData.distance
		if Config.JoinSoundData.foreveryone then
			local options = {
				onPlayStart = function(event) -- event argument returns getInfo(id)
					--print("oh yeah! PARTY!")
				end,
				onPlayEnd = function(event)
					--print("oh... already end ? :( Song name ? pls")
				end,
			}

			xSound:PlayUrlPos("mymultichar3", songlink, distance, DJPos, false, options)
			xSound:Distance("mymultichar3", 1)
			if Config.JoinSoundData.timestamp ~= 0 then
				xSound:SetTimeStamp("mymultichar3", Config.JoinSoundData.timestamp)
			end
			Wait(Config.JoinSoundData.soundlength)
			xSound:Destroy("mymultichar3")
		else
			
			if Config.JoinSoundData.timestamp ~= 0 then
				xSound:SetTimeStamp("mymultichar3", Config.JoinSoundData.timestamp)
			end
			Wait(Config.JoinSoundData.soundlength)
			xSound:Destroy("mymultichar3")
		end
	end
end
