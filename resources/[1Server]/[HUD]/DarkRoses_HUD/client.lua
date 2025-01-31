ESX = nil
ESX = exports['es_extended']:getSharedObject()

local hud = true
local rangepercent = 0
local hunger = 0
local thirst = 0
local drunk = 0
local hungermassagesended = false
local thirstmassagesended = false

if Config.usecommand then 
	RegisterCommand("togglehud", function(source, args)
		TriggerEvent('Lux_hudv2:ToggelHud')
	end, args)
end

if Config.VoicePlugin == 'SaltyChat' then
    Citizen.CreateThread(function ()
        while true do 
            range = exports.saltychat:GetVoiceRange(true)
            if range == Config.Saltyvoicerange1 then 
                rangepercent = 25
            elseif range == Config.Saltyvoicerange2 then 
                rangepercent = 50
            elseif range == Config.Saltyvoicerange3 then
                rangepercent = 75
            elseif range == Config.Saltyvoicerange4 then 
                rangepercent = 100
            end
            Citizen.Wait(250)
        end
    end)
elseif Config.VoicePlugin == 'PMA' then
    Citizen.CreateThread(function()
        while true do 
            local plyState = LocalPlayer.state
            local proximity = plyState.proximity
            range = proximity.distance
            
            if range == Config.PMAvoicerange1 then 
                rangepercent = 33
            elseif range == Config.PMAvoicerange2 then
                rangepercent = 66
            elseif range == Config.PMAvoicerange3 then
                rangepercent = 100
            end
            Citizen.Wait(250)
        end
    end)	
end

RegisterNetEvent('Lux_hudv2:ToggelHud')
AddEventHandler('Lux_hudv2:Toggelhud', function()
    if hud == true then 
        hud = false
        ESX.ShowNotification(Translation[Config.Locale]['Togglehudoff'])
    else
        hud = true
        ESX.ShowNotification(Translation[Config.Locale]['Togglehudon'])
    end
end)

RegisterNetEvent('Lux_hudv2:updateStatus')
AddEventHandler('Lux_hudv2:updateStatus', function(status)
	for i=1, #status, 1 do
		if status[i].name == 'hunger' then 
			hunger = status[i].percent
		elseif status[i].name == 'thirst' then
			thirst = status[i].percent 
		elseif status[i].name == 'drunk' then
			drunk = status[i].percent 
		end
	end
end)


Citizen.CreateThread(function()
    while true do
        if hud then 
            local map = IsPauseMenuActive()
            if map ~= 1 then
                ESX.TriggerServerCallback('Lux_hudv2:Getmoney', function(money)
                    ESX.TriggerServerCallback('Lux_hudv2:IsPlayerMuted', function(isMuted) 
                        local heart = GetEntityHealth(GetPlayerPed(-1)) - 100
                        if heart == -100 then 
                            heart = 0
                        end
                        if IsPedInAnyVehicle(GetPlayerPed(-1), false) then
                            if Config.useMilage then
                                local veh = GetVehiclePedIsIn(GetPlayerPed(-1))
                                local plate = GetVehicleNumberPlateText(veh)
                                ESX.TriggerServerCallback('Lux_hudv2:GetKM', function(milage)
                                --	local maxtank = GetVehicleHandlingFloat(GetVehiclePedIsIn(GetPlayerPed(-1), false), 'CHandlingData', 'fPetrolTankVolume')
                                    local maxtank = 100
                                    local fuel = GetVehicleFuelLevel(GetVehiclePedIsIn(GetPlayerPed(-1), false))
                                    local fuelpercent = fuel * 100 / maxtank                    
                                    
                                    SendNUIMessage({
                                        show = true,
                                        range = rangepercent,
                                        isMuted = isMuted,
                                        money = ESX.Math.GroupDigits(money),
                                        hunger = hunger,
                                        thirst = thirst,
                                        drunk = drunk,
                                        useheartbar = Config.useheartbar,
                                        heart = heart,
                                        car = true,
                                        fuel = fuelpercent,
                                        speed = ESX.Math.Round((GetEntitySpeed(GetPlayerPed(-1)) * 3.6), 0),
                                        usemilage = true,
                                        milage = ESX.Math.Round(milage, 2),
                                    })
                                end, plate)
                            else
                                --	local maxtank = GetVehicleHandlingFloat(GetVehiclePedIsIn(GetPlayerPed(-1), false), 'CHandlingData', 'fPetrolTankVolume')
                                local maxtank = 100
                                local fuel = GetVehicleFuelLevel(GetVehiclePedIsIn(GetPlayerPed(-1), false))
                                local fuelpercent = fuel * 100 / maxtank                    
                                
                                SendNUIMessage({
                                    show = true,
                                    range = rangepercent,
                                    isMuted = isMuted,
                                    money = ESX.Math.GroupDigits(money),
                                    hunger = hunger,
                                    thirst = thirst,
                                    drunk = drunk,
                                    useheartbar = Config.useheartbar,
                                    heart = heart,
                                    car = true,
                                    fuel = fuelpercent,
                                    speed = ESX.Math.Round((GetEntitySpeed(GetPlayerPed(-1)) * 3.6), 0),
                                    usemileage = false,
                                })
                            end
                        else
                            SendNUIMessage({
                                show = true,
                                range = rangepercent,
                                isMuted = isMuted,
                                money = ESX.Math.GroupDigits(money),
                                hunger = hunger,
                                thirst = thirst,
                                drunk = drunk,
                                useheartbar = Config.useheartbar,
                                heart = heart,
                                car = false,
                            })
                        end
                    end, args)
                end, args)
            else
                SendNUIMessage({
                    show = false
                })
            end
        else
            SendNUIMessage({
                show = false
            })
        end
    
    Citizen.Wait(500)
    end
end)


Citizen.CreateThread(function()
	while true do 
		if hungermassagesended == false then 
			if hunger <= 20 then 
				hungermassagesended = true
				ESX.ShowNotification((Translation[Config.Locale]['LowHunger']))	
			end
		end
		
		if thirstmassagesended == false then
			if thirst <= 20 then
				thirstmassagesended = true
				ESX.ShowNotification((Translation[Config.Locale]['LowThirst']))
			end
		end

		if hunger >= 20 then 
			hungermassagesended = false
		end

		if thirst >= 20 then
			thirstmassagesended = false
		end

		Citizen.Wait(10000)
	end
end)