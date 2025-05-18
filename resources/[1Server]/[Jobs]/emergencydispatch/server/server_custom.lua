ESXFound = false
QBFound = false

ESX = nil
QBCore = nil

local script_path = string.gsub(GetResourcePath(GetCurrentResourceName()), "//", "/")

function getIdentity(source)
	if source ~= nil and source ~= "" then
		local PlayerData = {	
		identifier = "unknown",
		firstname = "unknown",
		lastname = "unknown",
		nickname = "unknown",
		phonenumber = "unknown"}

		if ESXFound == true then
			local xPlayer = ESX.GetPlayerFromId(source)
			
			if xPlayer ~= nil then
				local UserFound = false
			
				for k,v in pairs(UserList) do
					if v.identifier == xPlayer["identifier"] then
						UserFound = true
						if v.lastname ~= nil and v.firstname ~= nil then
							PlayerData.identifier = v.identifier
							PlayerData.name = v.firstname.. " " ..v.lastname
							PlayerData.nickname = v.name
							PlayerData.phonenumber = v.phone_number
						end
						break
					end
				end
				
				if UserFound == false then
					local result = MySQL.Sync.fetchAll("SELECT * FROM users WHERE identifier = @identifier", {['@identifier'] = xPlayer["identifier"]})
				
					if result[1] ~= nil then		
						local identity = result[1]
						
						if identity['lastname'] ~= nil and identity['firstname'] ~= nil then
							PlayerData.identifier = identity['identifier']
							PlayerData.name = identity['firstname'].. " " ..identity['lastname']
							PlayerData.nickname = identity['name']
							PlayerData.phonenumber = identity['phone_number']	
						end
						print("user in table not found. Add it")
						table.insert(UserList, {identifier = identity['identifier'], phone_number = identity['phone_number'], name = identity['name'], firstname = identity['firstname'], lastname = identity['lastname']})
					end
				end
			end
		elseif QBFound == true then
			local Target = QBCore.Functions.GetPlayer(source)
			
			if Target then
				PlayerData.identifier = QBCore.Functions.GetIdentifier(source, 'license')
				PlayerData.name = Target.PlayerData.charinfo.firstname.. " " ..Target.PlayerData.charinfo.lastname
				PlayerData.nickname = Target.PlayerData.name
				PlayerData.phonenumber = Target.PlayerData.charinfo.phone
			end
		end
		return PlayerData
	end
end

function MySQL_ReadAll(questline, arguments)
	return MySQL.Sync.fetchAll(questline, arguments)
end

function MySQL_Insert(questline, arguments)
	return MySQL.Sync.insert(questline, arguments)
end

function MySQL_Update(questline, arguments)
	return MySQL.Sync.execute(questline, arguments)
end

AddEventHandler('onResourceStart', function(resourceName)
	if resourceName == GetCurrentResourceName() then
		if GetResourceState("es_extended") == "started" then
			ESXFound = true
			
			ESX = exports["es_extended"]:getSharedObject()
			--TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
			
			print("ESX gefunden!")
		end
		if GetResourceState("qb-core") == "started" then
			QBFound = true
			QBCore = exports['qb-core']:GetCoreObject()
			print("QB gefunden!")
		end
		
		if ESXFound == true then
			UserList = MySQL.Sync.fetchAll("SELECT * FROM users", {})
			print(#UserList.. " players loaded")
		end
		
		CheckDatabase()
	end
end)

function CheckDatabase()
	if GetResourceState("mysql-async") == "started" or GetResourceState("oxmysql") == "started" then
		MySQL_Update("ALTER TABLE `emd_jobs` ADD COLUMN IF NOT EXISTS `emc_number` varchar(255) NULL DEFAULT '';", {})
		MySQL_Update("ALTER TABLE `emd_jobs` ADD COLUMN IF NOT EXISTS `emc_background` varchar(255) NULL DEFAULT '';", {})
		MySQL_Update("ALTER TABLE `emd_jobs` ADD COLUMN IF NOT EXISTS `emc_color` varchar(255) NULL DEFAULT '';", {})
		MySQL_Update("ALTER TABLE `emd_vehicles` ADD COLUMN IF NOT EXISTS `ivena_anmeldung` INT NOT NULL DEFAULT 0;", {})
		MySQL_Update("ALTER TABLE `emd_vehicles` ADD COLUMN IF NOT EXISTS `ivena_monitor` INT NOT NULL DEFAULT 0;", {})
		MySQL_Update("ALTER TABLE `emd_volunteering` ADD COLUMN IF NOT EXISTS `discord_webhook` varchar(255) NULL DEFAULT '';", {})
		MySQL_Update("ALTER TABLE `emd_volunteering` ADD COLUMN IF NOT EXISTS `discord_ping` varchar(255) NULL DEFAULT '';", {})
		MySQL_Update("CREATE TABLE IF NOT EXISTS `emd_poi` ( `id` INT NOT NULL AUTO_INCREMENT, `poi` varchar(255) NULL DEFAULT '', `postal` varchar(255) NULL DEFAULT '[]', `city` varchar(255) NULL DEFAULT '',PRIMARY KEY (`id`)) COLLATE='utf8mb3_general_ci';", {})
		MySQL_Update("CREATE TABLE IF NOT EXISTS `emd_hospital` ( `id` INT NOT NULL AUTO_INCREMENT, `hospital` varchar(255) NULL DEFAULT '', `fachbereiche` varchar(255) NULL DEFAULT '[]', `coords` varchar(255) NULL DEFAULT '', `webhook` varchar(255) NULL DEFAULT '',PRIMARY KEY (`id`)) COLLATE='utf8mb3_general_ci';", {})
		
		MySQL_Update("ALTER TABLE `emd_alarmcodes` ADD COLUMN IF NOT EXISTS `custom_gong` varchar(255) DEFAULT 'wachengong';", {})
				
		MySQL_Insert("INSERT IGNORE INTO `emd_settings` SET `id` = 51, `value` = 'AlarmgongEmergency', `setting` = '3200';")
		MySQL_Insert("INSERT IGNORE INTO `emd_settings` SET `id` = 52, `value` = 'AlarmgongManual', `setting` = '2000';")
		MySQL_Insert("INSERT IGNORE INTO `emd_settings` SET `id` = 53, `value` = 'APIKey', `setting` = '';")
		MySQL_Insert("INSERT IGNORE INTO `emd_settings` SET `id` = 54, `value` = 'RangePanicButton', `setting` = '0';")
		
		MySQL_Update("ALTER TABLE `emd_jobs` ADD COLUMN IF NOT EXISTS `ctl_pos` varchar(255) NULL DEFAULT 'ELP,Call Taker,Lagedienst';", {})
		
		ReadDispatchList()
	else
		print("Fehler beim Auslesen der Datenbank!!")
		print("Die Ressource muss NACH der MySQL Ressource starten!")
		print("Name der Ressourcen: mysql-async oder oxmysql")	
		
		if GetResourceState('oxmysql') ~= "unknown" and GetResourceState('oxmysql') ~= "missing" then
			while GetResourceState('oxmysql') ~= 'started' do
				Wait(500)
				ReadMySQL()
			end
		elseif GetResourceState('mysql-async') ~= "unknown" and GetResourceState('mysql-async') ~= "missing" then
			while GetResourceState('mysql-async') ~= 'started' do
				Wait(500)
				ReadMySQL()
			end
		end
	end
end

function GetItems()
	local Items = { }
	local ItemsList = {}
			
	if GetResourceState("ox_inventory") == "started" then 
		ItemsList = exports.ox_inventory:Items()
			
		for k,v in pairs(ItemsList) do
			table.insert(Items, {name = k, label = v.label})
		end	
	elseif GetResourceState("qs-inventory") == "started" then 
		ItemsList = exports['qs-inventory']:GetItemList()
			
		for k,v in pairs(ItemsList) do
			table.insert(Items, {name = k, label = v.label})
		end	
	elseif ESXFound == true then
		ItemsList = MySQL_ReadAll("SELECT * FROM items",{})		
			
		for k,v in pairs(ItemsList) do
			table.insert(Items, {name = v.name, label = v.label})
		end	
	elseif QBFound == true then
		for k,v in pairs(QBCore.Shared.Items) do
			if(QBCore.Shared.Items[k].type == "item") then
				table.insert(Items, {name = QBCore.Shared.Items[k].name, label = QBCore.Shared.Items[k].label})
			end
		end
	end
	
	return Items
end

function VPC_New_Dispatch(vpcid, location_x, location_y, e_message, titel, einsatznummer, creator)
	local VPCItem = {key = Settings.VPC, cid = vpcid, func = "addMission", array = json.encode({color = "red", title = titel,lat = tonumber(location_y), lng = tonumber(location_x) , text = e_message, creator = "System"})}
		
	PerformHttpRequest('https://api.ucp.li/', function (errorCode, resultData, resultHeaders)
		if tostring(errorCode) == "200" then
			local result = json.decode(resultData)
			if tostring(result) == "ERROR 105" then
				print("FEHLER beim Erstellen des Einsatzes auf der VPC LiveMap:")
				print("--> VPC API Key: " ..Settings.VPC)
				print("--> VPC PC ID: " ..vpcid)
				print("--> Fehler: API Key oder PC ID falsch!")			
			elseif tostring(result) == "ERROR 103" then
				print("FEHLER beim Erstellen des Einsatzes auf der VPC LiveMap:")
				print("--> Fehler: Benutzer nicht gefunden!")				
			else	
				for k,v in ipairs(DispatchList) do
					if tonumber(v.number) == tonumber(einsatznummer) then
						v.vpc = result.MissionID
						
						local MySQLItem = {['number'] = einsatznummer, ['dispatch'] = json.encode(v)}
						MySQL_Update("UPDATE emd_dispatchlist SET dispatch = @dispatch WHERE number = @number", MySQLItem)
						
						break
					end
				end
			end
		else
			print("FEHLER beim Erstellen des Einsatzes auf der VPC LiveMap:")
			print("--> unbekannter Fehler!")	
			print("--> Error Code: " ..tostring(errorCode))
		end
	end, "POST", json.encode(VPCItem), {['Content-Type'] = 'application/json'})
end

function VPC_Dispatch_Archiv(missionID)	
	PerformHttpRequest('https://api.ucp.li/' ..Settings.VPC.. '/removeMission/' ..missionID, function (errorCode, resultData, resultHeaders)
		local result = json.decode(resultData)

		if tostring(errorCode) == "200" then
			if tostring(result) == "removed" then
			
			elseif tostring(result) == "ERROR 105" then
				print("FEHLER beim Löschen des Einsatzes auf der VPC LiveMap:")
				print("--> VPC API Key: " ..Settings.VPC)
				print("--> Fehler: API Key falsch!")			
			elseif tostring(result) == "ERROR 103" then
				print("FEHLER beim Löschen des Einsatzes auf der VPC LiveMap:")
				print("--> VPC API Key: " ..Settings.VPC)
				print("--> Fehler: API Key falsch!")	
			end
		else
			print(tostring(result))
			print("FEHLER beim Löschen des Einsatzes auf der VPC LiveMap")
			print("unbekannter Fehler!")		
		end
	end)
end

function VPC_Dispatch_Update(einsatznummer, iconColor)	
	for k,v in ipairs(DispatchList) do
		if tonumber(v.number) == tonumber(einsatznummer) then
			if v.vpc then
				local place = "PLZ: " ..v.postal.. " (" ..v.dispatch_local .. ")"
				local title = "#" ..einsatznummer.. " - "
				
				if v.bluelight == "no" then
					title = title.. "ohne SoSi - "
				end
				
				title = title.. v.dispatch_code
								
				local message = "Meldung des Anrufers: " ..v.issue.. "<br /><br />Einsatzmeldung: " ..v.dispatch_issue
				
				
				
				local VPCItem = {key = Settings.VPC, public_id = v.vpc, func = "editMission", array = json.encode({color = iconColor, title = title,place = place, text = message})}
	
				PerformHttpRequest("https://api.ucp.li/", function (errorCode, resultData, resultHeaders)
				
				end, "POST", json.encode(VPCItem), {['Content-Type'] = 'application/json'})
			end
			break
		end
	end
end

function VPC_Delete_Vehicle(callsign, vpcid)
	local VPCItem = {callsign = callsign, key = Settings.VPC, cid = vpcid, func = "deleteVehicle"}
	
	PerformHttpRequest('https://api.ucp.li/', function (errorCode, resultData, resultHeaders)
						
	end, "POST", json.encode(VPCItem), {['Content-Type'] = 'application/json'})
end

function Vehicle_Alarm(VehID, VehValue, VehType, VehDepartment, VehDispatch)

end

function GetFiles(dir, fileend)
	local directory = script_path.. "/" ..dir

    local i, files, popen = 0, {}, io.popen
    
	if pcall(io.popen('ls -pa "'..directory.. '" | grep -v /'):lines()) then
		for filename in popen('ls -pa "'..directory.. '" | grep -v /'):lines() do
			local fill_in = string.gsub(filename, fileend, "")
            
			if fill_in ~= "." and fill_in ~= ".." then
				i = i + 1
				files[i] = fill_in
			end
		end
	else
		for filename in popen('dir "'..directory..'" /b'):lines() do
			local fill_in = string.gsub(filename, fileend, "")
			
			if fill_in ~= "." and fill_in ~= ".." then
				i = i + 1
				files[i] = fill_in
			end
		end
	end
	
	return(files)
end

RegisterServerEvent("emergencydispatch:caller:check")
AddEventHandler("emergencydispatch:caller:check", function(phonenumber, LSTName, job)
	local src = source
	local target = 0
    local PlayerName = getIdentity(src)
	
	
	if GetResourceState("gksphone") == "started" then
		target = exports["gksphone"]:GetSourceByPhone(phonenumber)	
	elseif GetResourceState("lb-phone") == "started" then
		target = exports["lb-phone"]:GetSourceFromNumber(phonenumber)
	elseif GetResourceState("roadphone") == "started" then
		local player = exports['roadphone']:getPlayerFromPhone(phonenumber)		
		if player then
			target = player.source
		end
	elseif ESXFound == true then
		for k,v in pairs(UserList) do
			if tonumber(v.phone_number) == tonumber(phonenumber) then
				local xPlayer = ESX.GetPlayerFromIdentifier(v.identifier)
				if xPlayer then
					target = xPlayer.source
				end
				break				
			end
		end
	elseif QBFound == true then
		local player = QBCore.Functions.GetPlayerByPhone(phonenumber)
		
		if player then
			target =  player.PlayerData.source
		end
	end
	
	if target == src or target == nil then
		target = 0
	end
    local PlayerName2 = getIdentity(target)
	
	TriggerClientEvent("emergencydispatch:caller:check", src, target, phonenumber, "")
	if target > 0 then
		EinzelrufID = EinzelrufID + 1
		TriggerClientEvent("emergencydispatch:emergencycall:id", src, EinzelrufID)	
		TriggerClientEvent('emergencydispatch:caller:start', target, EinzelrufID, src, LSTName)
        
		table.insert(CallList, {id = EinzelrufID, source = target, background = "white", color = "black", time = os.date("%H:%M"), targetid = src, target = PlayerName, dispatch = 0, coords = GetEntityCoords(GetPlayerPed(target)), postal = "", unit = job, type = "Amtsanruf", vehicle = "", player = PlayerName2})
		TriggerClientEvent("emergencydispatch:emergencycall:list", -1, CallList)
	end	
end)

RegisterServerEvent("emergencydispatch:caller:check:id")
AddEventHandler("emergencydispatch:caller:check:id", function(target, LSTName, job, veh)
	local src = source
	local enummer = 0
	local veh_name = ""
    local PlayerName = getIdentity(src)
    local PlayerName2 = getIdentity(target)
	local target2 = 0
	
	if target == src or target == nil then
		target = 0
	end
	
	for k,v in ipairs(MannedVehicles) do
		if tonumber(v.source) == tonumber(target) then
			veh_name = v.value
            enummer = v.dispatch
			target2 = target
			break
		end
	end
	
	TriggerClientEvent("emergencydispatch:caller:check", src, target2, PlayerName2.name, veh)
	if target2 > 0 then
		EinzelrufID = EinzelrufID + 1
		TriggerClientEvent("emergencydispatch:emergencycall:id", src, EinzelrufID)	
		TriggerClientEvent('emergencydispatch:caller:start', target, EinzelrufID, src, LSTName)
        
		table.insert(CallList, {id = EinzelrufID, source = target, background = "white", color = "black", time = os.date("%H:%M"), targetid = src, target = PlayerName, dispatch = enummer, coords = GetEntityCoords(GetPlayerPed(target)), postal = "", unit = job, type = "Amtsanruf", vehicle = veh_name, player = PlayerName2})
		TriggerClientEvent("emergencydispatch:emergencycall:list", -1, CallList)
	end	
end)