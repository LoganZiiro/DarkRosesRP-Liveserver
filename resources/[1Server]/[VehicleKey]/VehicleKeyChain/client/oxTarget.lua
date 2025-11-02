
if (not useOxTarget) then
	return
end

if (GetResourceState("ox_target") ~= "started") then
	LogError("ox_target needs to be started before this resource starts! Make sure to either \n"
		.. "start ox_target first or add it as a dependency in the fxmanifest, or set useOxTarget to false in config.lua!")
	return
end

-- Wait for keymaker peds to be created
CreateThread(function()
	-- Wait until keymakerPeds table is populated
	local attempts = 0
	while #keymakerPeds == 0 and attempts < 100 do
		Wait(100)
		attempts = attempts + 1
	end
	
	if #keymakerPeds == 0 then
		return
	end
	
	Wait(500) -- Additional safety wait

	for i = 1, #keymakerPeds do
		local ped = keymakerPeds[i]
		
		if (DoesEntityExist(ped)) then
			exports.ox_target:addLocalEntity(ped, {
				{
					name = 'keymaker_menu',
					icon = 'fas fa-key',
					label = Localization[Lang].keymaker,
					onSelect = function()
						if (useNativeUI and OpenKeymakerMenu) then
							OpenKeymakerMenu()
						end
					end,
					distance = 2.5
				}
			})
		end
	end
end)

