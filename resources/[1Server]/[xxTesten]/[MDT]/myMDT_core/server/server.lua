ESX = nil 
QBCore = nil 
players = {}
startSync = false

if Config.Framework == "ESX" then 
	ESX = exports["es_extended"]:getSharedObject()
elseif Config.Framework == "QB" then
	QBCore = exports['qb-core']:GetCoreObject()
end 

myMDT_Core = {}
myMDT_Core.Config = Config
myMDT_Core.Data = MyMDT_Core_Data
myMDT_Core.FW_Wrapper = MyMDT_FW_Wrapper
myMDT_Core.Functions = MyMDT_Functions
myMDT_Core.DB = DBFunctions





exports('GetCore', function()
    return myMDT_Core
end)

MySQL.ready(function()	
	if SyncSettings.MainData.active or SyncSettings.Licenses.sync then 
		startSync = true
	end 
end)


function DebugPrint(text)
	if Config.Debug then 
		print(text)
	end 
end 


RegisterNetEvent("myMDT:openSystem")
AddEventHandler('myMDT:openSystem',function()
	local _source = source
	local xPlayer = myMDT_Core.Functions.getPlayer(_source, true, Config.Systems)

	
	local myEmergencySystems = {}
	local myMechanicMDTSystems = {}

	local currentScript = nil 

	local done = false

	if GetResourceState('myEmergency') == 'started' then 
		local systems = exports["myEmergency"]:GetSystems()

		if jobHasSystem(_source, systems) then 

			TriggerClientEvent("myEmergency:openSystem", _source)
			done = true
		end 
	end 

	if not done and GetResourceState('myMechanicMDT') == "started" then 
		local systems = exports["myMechanicMDT"]:GetSystems()

		if jobHasSystem(_source, systems) then 
			TriggerClientEvent("myMechanicMDT:openSystem", _source)
			done = true
		end 
	end 
end)

RegisterNetEvent("myMDT:openRadioStates")
AddEventHandler('myMDT:openRadioStates',function()

	local _source = source
	local done = false
	local xPlayer = nil
	local clientEvent = nil


	if GetResourceState('myEmergency') == 'started' then 
		local systems = exports["myEmergency"]:GetSystems()

		if jobHasSystem(_source, systems) then 
			xPlayer = myMDT_Core.Functions.getPlayer(_source, true, systems)
			done = true
			clientEvent = "myEmergency:openRadio"
		end 
	end 

	if not done and GetResourceState('myMechanicMDT') == "started" then 
		local systems = exports["myMechanicMDT"]:GetSystems()

		if jobHasSystem(_source, systems) then 
			xPlayer = myMDT_Core.Functions.getPlayer(_source, true, systems)
			done = true
			clientEvent = "myMechnicMDT:openRadio"
		end 
	end 

	local system = myMDT_Core.Functions.getSystemNameBySource(_source)
	local systemConfig = myMDT_Core.Functions.getSystemConfigBySource(_source)

	if system ~= nil and system ~= "" and systemConfig[system] ~= nil then
		local theme = systemConfig[system].theme or "dark"
		local curState = myMDT_Core.Functions.GetCurrentRadio(_source)

		local data = MyMDT_Core_Data.radiostate.get(_source, "", 1)

		TriggerClientEvent(clientEvent,_source, data.data, curState, theme)
	end 
end)


function jobHasSystem(_source,systemConfig)
	local xPlayer = myMDT_Core.FW_Wrapper.getPlayerBySource(_source)
	local playerjob = myMDT_Core.FW_Wrapper.getJobName(xPlayer)
	local retval = false

	for key, values in pairs(systemConfig) do
		if retval == false then 
			for mainjob, subjobs in pairs(values.MainJob) do
				if playerjob == mainjob then 
					retval = true
				end 

				if retval == "" then 
					for k, subjob in pairs(subjobs.offdutyjobs) do
						if playerjob == subjob then 
							retval = key
							retval = true
						end 
					end 
				end 
			end 
		end 
	end

	return retval
end 

exports('GetSyncState', function()
    return SyncSettings.MainData
end)
exports('GetLicenseSyncState', function()
    return SyncSettings.Licenses
end)
exports('GetMyMechanicMDT_usePoliceData', function()
    return Config.MyMechanicMDT.usePoliceData
end)

exports('SaveVehicleData', function(_source, data)
	if Config.VehiclesAreCreatedByExport then 
		MyMDT_Core_Data.regvehicle.SaveByExport(_source, data)
	end 
end)

exports('DeleteVehicleData', function(plate)
	if Config.VehiclesAreCreatedByExport then 
		MyMDT_Core_Data.regvehicle.delete(nil, plate, "plate")
	end 
end)

exports('VehicleChangePlate', function(old_plate, new_plate)
	if Config.VehiclesAreCreatedByExport then 
		MyMDT_Core_Data.regvehicle.ChangePlate(old_plate, new_plate)
	end 
end)

exports('SaveCitizenData', function(_source, data)
	if Config.FilesAreCreatedByExport then 
    	MyMDT_Core_Data.filesSaver.SaveByExport(_source, data)
	end 
end)