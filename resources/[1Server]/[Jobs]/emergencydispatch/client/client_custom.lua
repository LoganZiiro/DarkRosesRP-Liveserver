ESXFound = false
QBFound = false

ESX = nil
QBCore = nil

function DME_Alarm_Freiwillig()

end

function canOpenTablet()
	return true
end

BlipEinsatzort = nil
function Blip_einstellen(coords)
	ClearAllBlipRoutes()

	BlipEinsatzort = AddBlipForCoord(coords.x, coords.y, coords.z)
					
	SetBlipSprite(BlipEinsatzort, 38)
	SetBlipDisplay(BlipEinsatzort, 2)
	SetBlipScale(BlipEinsatzort, 1.0)
	SetBlipColour(BlipEinsatzort, 1)
	SetBlipAsShortRange(BlipEinsatzort, true)
	BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("Einsatzort")
    EndTextCommandSetBlipName(BlipEinsatzort)
	SetBlipRoute(BlipEinsatzort,  true)
end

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

function GetPlayerData()
	if ESXFound == true then
		PlayerData = ESX.GetPlayerData()
	elseif QBFound == true then
		PlayerData = QBCore.Functions.GetPlayerData()
	end
end

function Notification(notif)	
	if ESXFound == true then
		ESX.ShowNotification(notif)
	elseif QBFound == true then
		QBCore.Functions.Notify(notif)
	end
end

function GetPlayerJob()
	GetPlayerData()
	return PlayerData.job.name
end

function GetPlayerJobGrade()
	GetPlayerData()
	if ESXFound == true then
		return tonumber(PlayerData.job.grade)
	elseif QBFound == true then
		return tonumber(PlayerData.job.grade.level)
	end
end

RegisterNetEvent('emergencydispatch:emergencycall:processed')
AddEventHandler('emergencydispatch:emergencycall:processed', function()
	Notification("Die Einsatzkräfte wurden benachrichtigt!")
end)

function CheckItem(item)
	if ESXFound == false and QBFound == false then
		return false		
	end
	
	if item == "" or item == nil then
		return false
	end
	
	if GetResourceState("qs-inventory") == "started" then
		for a,b in pairs(exports['qs-inventory']:getUserInventory()) do
            if b.name == item and b.amount > 0 then
                return true
            end
        end
	elseif GetResourceState("ox_inventory") == "started" then
		local count = exports.ox_inventory:Search('count', item)
		if count > 0 then
			return true
		end
	elseif GetResourceState("core_inventory") == "started" then
		if ESXFound == true then
			ESX.TriggerServerCallback('core_inventory:server:getInventory', function(inventory)
				for _,v in ipairs(inventory) do
					if v.name == item then
						return true
					end
				end
			end)
		elseif QBFound == true then
			QBCore.TriggerCallback('core_inventory:server:getInventory', function(inventory)
				for _,v in ipairs(inventory) do
					if v.name == item then
						return true
					end
				end
			end)
		end
	elseif ESXFound == true then
		GetPlayerData()		
				
		for i=1, #PlayerData.inventory, 1 do
			if PlayerData.inventory[i].name == item and PlayerData.inventory[i].count > 0 then
				return true
			end
		end
	elseif QBFound == true then
		PlayerData = QBCore.Functions.GetPlayerData()
			
		for a,b in pairs(PlayerData.items) do
			if b.name == item and b.amount > 0 then
				return true
			end
		end
	end
	
	return false
end

function Get_Item_List()
	local ItemList = {}
	
	if ESXFound == false and QBFound == false then
		return ItemList		
	end
	
	if GetResourceState("qs-inventory") == "started" then
		for a,b in pairs(exports['qs-inventory']:getUserInventory()) do
            table.insert(ItemList, b.name)
        end
	elseif GetResourceState("ox_inventory") == "started" then
		for a,b in pairs(exports.ox_inventory:GetPlayerItems()) do
            table.insert(ItemList, b.name)
        end
	elseif GetResourceState("core_inventory") == "started" then
		if ESXFound == true then
			ESX.TriggerServerCallback('core_inventory:server:getInventory', function(inventory)
				for _,v in ipairs(inventory) do
					table.insert(ItemList, v.name)
				end
			end)
		elseif QBFound == true then
			QBCore.TriggerCallback('core_inventory:server:getInventory', function(inventory)
				for _,v in ipairs(inventory) do
					table.insert(ItemList, v.name)
				end
			end)
		end		
	elseif ESXFound == true then	
		GetPlayerData()
		for i=1, #PlayerData.inventory, 1 do
			table.insert(ItemList, PlayerData.inventory[i].name)
		end
	elseif QBFound == true then
		PlayerData = QBCore.Functions.GetPlayerData()		
		for a,b in pairs(PlayerData.items) do
			table.insert(ItemList, b.name)
		end
	end

	return ItemList
end

RegisterKeyMapping('status1', '(EMD) Status 1', 'keyboard', "")
RegisterKeyMapping('status2', '(EMD) Status 2', 'keyboard', "")
RegisterKeyMapping('status3', '(EMD) Status 3', 'keyboard', "")
RegisterKeyMapping('status4', '(EMD) Status 4', 'keyboard', "")
RegisterKeyMapping('status5', '(EMD) Status 5', 'keyboard', "")
RegisterKeyMapping('status6', '(EMD) Status 6', 'keyboard', "")
RegisterKeyMapping('status7', '(EMD) Status 7', 'keyboard', "")
RegisterKeyMapping('status8', '(EMD) Status 8', 'keyboard', "")
RegisterKeyMapping('status9', '(EMD) Status 9', 'keyboard', "")
RegisterKeyMapping('status0', '(EMD) Status 0', 'keyboard', "")
RegisterKeyMapping('statusn', '(EMD) Status Emerg. (Panic)', 'keyboard', "")
RegisterKeyMapping('statusER', '(EMD) Status #', 'keyboard', "")
RegisterKeyMapping('status', '(EMD) De-/Activate Status Hot Key', 'keyboard', "")
RegisterKeyMapping("emd_accept_call", '(EMD) Call Accept', 'keyboard', "Z")
RegisterKeyMapping("emd_call_stop", '(EMD) Call Stop / Deny', 'keyboard', "BACK")