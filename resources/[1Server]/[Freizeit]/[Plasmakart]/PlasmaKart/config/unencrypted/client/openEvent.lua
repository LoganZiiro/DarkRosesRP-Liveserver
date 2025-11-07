local isCostumed = false

RegisterNetEvent("PlasmaKart:SpawnedKartFunction")
AddEventHandler("PlasmaKart:SpawnedKartFunction", function(kart,kartPlate)
	exports['DarkRoses_Gasstation']:SetFuel(vehicle, 100.0)
end)


RegisterNetEvent("PlasmaKart:ExtCpPassed")
AddEventHandler("PlasmaKart:ExtCpPassed", function(currentShop,curCP,curLap,kart)
	exports['DarkRoses_Gasstation']:SetFuel(vehicle, 100.0)
end)


RegisterNetEvent("PlasmaKart:switchTenu")
AddEventHandler("PlasmaKart:switchTenu", function(put)
	switchTenu(put)
end)


local playerTenu = {
[3] = {model = 0, color = 2},
[4] = {model = 0, color = 2},
[6] = {model = 0, color = 3},
						   
[7] = {model = 0, color = 2},
[8] = {model = 0, color = 2},
[11] = {model = 0, color = 2}
}

local playerMask = {model = 0, color = 2}

function switchTenu(put)
end


RegisterNetEvent("PlasmaKart:EXTSendTheEnd")
AddEventHandler("PlasmaKart:EXTSendTheEnd", function()
	aff("ExtCpPassed")
	-- This is called when the race is finished
end)