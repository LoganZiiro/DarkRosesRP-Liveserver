--[[
	find documentation here: 
	https://daburnergermany.gitbook.io/myemergency-2.0/info/sync
]]


Sync = {}
Sync.Debug = false

Sync.Licenses = myMDT_core_sync.licenses

Sync.MainData = {
	Files = myMDT_core_sync.files,
	FilesLicenses = myMDT_core_sync.files_licenses,
	Vehicles = myMDT_core_sync.vehicles,
	Settings = {
		myEmergency = false,
		myMechanicMDT = false,
		Interval= 1*60*1000,
		Active=nil,
		OnlyOnStartUp=nil
		
	}
}


--here sync the maindata
CreateThread(function()
	if SyncSettings.MainData.active then 

		local anySystemStarted = false

		Sync.MainData.Settings.Active = SyncSettings.MainData.active
		Sync.MainData.Settings.Interval = SyncSettings.MainData.Interval
		Sync.MainData.Settings.OnlyOnStartUp = SyncSettings.MainData.onlyOnStartUp

		Sync.Debug = SyncSettings.MainData.showServerMessages
		

		Sync.MainData.Vehicles.SetDebug(Sync.Debug)
		Sync.MainData.Vehicles.SetShowServerMessages(SyncSettings.MainData.showServerMessages)
		Sync.MainData.Vehicles.SetFullsync(SyncSettings.MainData.fullSync)
		Sync.MainData.Vehicles.SetWhereStatement(SyncSettings.MainData.VehiclesWhere)
		Sync.MainData.Vehicles.SetActive(SyncSettings.MainData.Types.Vehicles)

		Sync.MainData.Files.SetDebug(Sync.Debug)
		Sync.MainData.Files.SetShowServerMessages(SyncSettings.MainData.showServerMessages)
		Sync.MainData.Files.SetFullsync(SyncSettings.MainData.fullSync)
		Sync.MainData.Files.SetActive(SyncSettings.MainData.Types.Users)

		Sync.MainData.FilesLicenses.SetActive(SyncSettings.MainData.Types.Users and SyncSettings.MainData.Types.UserLicenses)
		Sync.MainData.FilesLicenses.SetLicenseSystem("ESX", SyncSettings.Licenses.system.ESX)
		Sync.MainData.FilesLicenses.SetLicenseSystem("myDocuments", SyncSettings.Licenses.system.myDocuments)
		Sync.MainData.FilesLicenses.SetLicenseSystem("bcs_licensemanager", SyncSettings.Licenses.system.bcs_licensemanager)
		Sync.MainData.FilesLicenses.SetFullsync(SyncSettings.MainData.fullSync)

		local run = true
		while run do
			while startSync == false do 
				Citizen.Wait(100)
			end
			while anySystemStarted == false do 
				if GetResourceState('myEmergency') == 'started' or GetResourceState('myMechanicMDT') == 'started' then 
					anySystemStarted = true
				end 

				if not anySystemStarted then 
					Citizen.Wait(100)
				end 
			end

			if GetResourceState('myEmergency') == 'started' then 
				Sync.MainData.Settings.myEmergency = true
				anySystemStarted = true
			end 

			if GetResourceState('myMechanicMDT') == 'started' then 
				Sync.MainData.Settings.myMechanicMDT = true
				anySystemStarted = true
			end 

			if Sync.Debug then 
				print("Framework is " .. Config.Framework)
			end 
			


			Sync.MainData.Vehicles.SetSystemsActive(Sync.MainData.Settings.myEmergency, Sync.MainData.Settings.myMechanicMDT)
			Sync.MainData.Files.SetSystemsActive(Sync.MainData.Settings.myEmergency, Sync.MainData.Settings.myMechanicMDT)
			Sync.MainData.FilesLicenses.SetSystemsActive(Sync.MainData.Settings.myEmergency, Sync.MainData.Settings.myMechanicMDT)
			Sync.Licenses.SetSystemsActive(Sync.MainData.Settings.myEmergency, Sync.MainData.Settings.myMechanicMDT)

			Sync.MainData.Files.Delete()
			Sync.MainData.Files.transferToMDT(Sync.MainData.Files.GetData())

			Sync.MainData.Vehicles.Delete()
			Sync.MainData.Vehicles.transferToMDT(Sync.MainData.Vehicles.GetData())

			
			Sync.MainData.FilesLicenses.ImportData()
			Sync.MainData.FilesLicenses.Delete()
			

			if Sync.Debug then 
				print("-----------------------------------------")
			end 


			if Sync.MainData.Settings.OnlyOnStartUp then 
				run = false
			else
				Citizen.Wait(Sync.MainData.Settings.Interval)	
			end 
		end 
	end
end)

CreateThread(function()
	Sync.Licenses.SetActive(SyncSettings.Licenses.sync)
	Sync.Licenses.SetLicenseSystem("ESX", SyncSettings.Licenses.system.ESX)
	Sync.Licenses.SetLicenseSystem("myDocuments", SyncSettings.Licenses.system.myDocuments)
	Sync.Licenses.SetLicenseSystem("bcs_licensemanager", SyncSettings.Licenses.system.bcs_licensemanager)
	Sync.Licenses.SetInterval(SyncSettings.Licenses.interval)
	Sync.Licenses.SetOnlyOnStartup(SyncSettings.Licenses.onlyOnStartUp)
	Sync.Licenses.ValidateExecution()

	if Sync.Licenses.Active and Sync.Licenses.Deactivated == false then 
		local run = true
		while run do
			while startSync == false do 
				Wait(100)
			end		

			Sync.Licenses.ImportData()
			Sync.Licenses.Delete()
			if Sync.Licenses.OnlyOnStartup and Sync.Licenses.ImportDone then 
				run = false
			else
				Wait(Sync.Licenses.Interval)	
			end 
		end
	end 
end)