ESX = nil
QBCore = nil

CreateThread(function()
	while ESX == nil and QBCore == nil do
		if Config.Framework == "ESX" then 
			ESX = exports["es_extended"]:getSharedObject()
		elseif Config.Framework == "QB" then 
			QBCore = exports['qb-core']:GetCoreObject()
		end 
		
		Wait(1)
	end
end)

Citizen.CreateThread(function()
	if Config.HotkeyOpen ~= nil then 
		while true do
			if IsControlJustPressed(0, Config.HotkeyOpen) then
				TriggerServerEvent('myMDT:openSystem')
			end 
			Citizen.Wait(0)
		end
	end
end)
Citizen.CreateThread(function()
	if Config.HotkeyOpenRadioState ~= nil then 
		while true do
			if IsControlJustPressed(0, Config.HotkeyOpenRadioState) then
				TriggerServerEvent('myMDT:openRadioStates')
			end 
			Citizen.Wait(0)
		end
	end
end)

--register command
if Config.RegisterCommand then 
	RegisterCommand(Config.CommandName, function(source, args, raw)
		TriggerServerEvent('myMDT:openSystem')
	end)
end 

function isTabletOpen()
	local retval = false 
	if GetResourceState('myEmergency') == 'started' then 
		retval = exports["myEmergency"]:isTabletOpen()
	end 

	if not retval and GetResourceState('myMechanicMDT') == 'started' then 
		retval = exports["myMechanicMDT"]:isTabletOpen()
	end 

	return retval	
end 

function GetRadioStateControlKey()
	return Config.RadiostateControlKey
end 

