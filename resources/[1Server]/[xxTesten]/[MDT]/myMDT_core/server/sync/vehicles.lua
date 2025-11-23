myMDT_core_sync = myMDT_core_sync or {}

myMDT_core_sync.vehicles = {}
myMDT_core_sync.vehicles.Debug = false 
myMDT_core_sync.vehicles.Active = false 
myMDT_core_sync.vehicles.FullSync = nil
myMDT_core_sync.vehicles.WhereStatement = nil
myMDT_core_sync.vehicles.showServerMessages = false
myMDT_core_sync.vehicles.QuestionOwnerOnPartialSync = true
myMDT_core_sync.vehicles.Systems = {}


myMDT_core_sync.vehicles.SetDebug = function(value)
    myMDT_core_sync.vehicles.Debug = value
end 
myMDT_core_sync.vehicles.SetActive = function(value)
    myMDT_core_sync.vehicles.Active = value
end 
myMDT_core_sync.vehicles.SetFullsync = function(value)
    myMDT_core_sync.vehicles.FullSync = value
end 
myMDT_core_sync.vehicles.SetWhereStatement = function(value)
    myMDT_core_sync.vehicles.WhereStatement = value
end 
myMDT_core_sync.vehicles.SetShowServerMessages = function(value)
    myMDT_core_sync.vehicles.showServerMessages = value
end 
myMDT_core_sync.vehicles.SetSystemsActive = function(myEmergency, myMechanicMDT)
    myMDT_core_sync.vehicles.Systems = {}

    if myEmergency == true and myMechanicMDT == true then 
        myMDT_core_sync.vehicles.Systems = {"police", "mechanic"}
    elseif myEmergency ~= true and myMechanicMDT == true then 
        myMDT_core_sync.vehicles.Systems = {"mechanic"}
    elseif myEmergency == true and myMechanicMDT ~= true then 
        myMDT_core_sync.vehicles.Systems = {"police"}
    end 
end 

myMDT_core_sync.vehicles.GetData = function()
    local data = {}

    if myMDT_core_sync.vehicles.Active ~= true then
        return data
    end 
    
    local gametable = Config.Framework == "ESX" and "owned_vehicles" or "player_vehicles"
    local identifier = Config.Framework == "ESX" and "owned_vehicles.owner" or "player_vehicles.citizenid"

    for key,system in pairs(myMDT_core_sync.vehicles.Systems) do 
        if myMDT_core_sync.vehicles.Debug then 
            print("myMDT_core_sync.vehicles.GetData -> get data for system: " .. system)
        end 

        local where = ""

        if myMDT_core_sync.vehicles.WhereStatement ~= nil and myMDT_core_sync.vehicles.WhereStatement ~= "" then
			where = where .. " WHERE (" .. myMDT_core_sync.vehicles.WhereStatement .. ")" 
		end 

		if myMDT_core_sync.vehicles.FullSync == false then 

            if myMDT_core_sync.vehicles.QuestionOwnerOnPartialSync then 
                where = where .. (where == "" and " WHERE " or " AND ") .. " (myemergency_reg_vehicle.id is null or myemergency_reg_vehicle.owner <> " .. identifier .. ")"
            else
                where = where .. (where == "" and " WHERE " or " AND ") .. " (myemergency_reg_vehicle.id is null)"
            end 
			
		end 

		query = " " .. 
			" SELECT " .. gametable.. ".*, ifnull(myemergency_reg_vehicle.id, -1) as id " ..
			" FROM " .. gametable .. 
			" LEFT JOIN myemergency_reg_vehicle ON myemergency_reg_vehicle.plate = " .. gametable .. ".plate" .. 
			" AND myemergency_reg_vehicle.fromsystem = @fromsystem" .. 
			where
		
		local temp = MySQL.Sync.fetchAll(query, {
            ["@fromsystem"] = system
        })

        if Config.Framework == "ESX" then 
			for rowKey,rowData in pairs(temp) do
				table.insert(data, myMDT_core_sync.vehicles.FormatData_ESX(rowData, system))
			end

		elseif Config.Framework == "QB" then 
			for rowKey,rowData in pairs(temp) do
				table.insert(data, myMDT_core_sync.vehicles.FormatData_QB(rowData, system))
			end
		end 
    end 

    return data
end 


myMDT_core_sync.vehicles.transferToMDT = function(data)

    if myMDT_core_sync.vehicles.Debug then 
        print("myMDT_core_sync.vehicles.transferToMDT -> Start transfer " .. #data .. " entries")
    end 

    for k,v in pairs(data) do 
        myMDT_Core.Data.regvehicle.save(nil, v, v.id)
    
    end

    if myMDT_core_sync.vehicles.Debug then 
        print("myMDT_core_sync.vehicles.transferToMDT -> Finished transfer " .. #data .. " entries")
    end 
end 




myMDT_core_sync.vehicles.Delete = function()
    if myMDT_core_sync.vehicles.Active ~= true then
        return 
    end 

    local gametable = Config.Framework == "ESX" and "owned_vehicles" or "player_vehicles"
    local query = ""

    for key,system in pairs(myMDT_core_sync.vehicles.Systems) do 
        if myMDT_core_sync.vehicles.Debug then 
            print("myMDT_core_sync.vehicles.Delete -> get data to delete for system: " .. system)
        end 


        local where = ""
        if myMDT_core_sync.vehicles.WhereStatement ~= nil and myMDT_core_sync.vehicles.WhereStatement ~= "" then
			where = where .. " AND (" .. myMDT_core_sync.vehicles.WhereStatement .. ")" 
		end 

		query = [[
			SELECT myemergency_reg_vehicle.*
			FROM myemergency_reg_vehicle 
		]]
			
		query = query .. " WHERE (SELECT COUNT(*) FROM " .. gametable .. " WHERE " .. gametable .. ".plate = myemergency_reg_vehicle.plate " .. where .. ") = 0 and myemergency_reg_vehicle.fromsystem = @fromsystem"
		data = MySQL.Sync.fetchAll(query, {
            ["@fromsystem"] = system
        })

        if myMDT_core_sync.vehicles.Debug then 
            print("myMDT_core_sync.vehicles.Delete -> Start delete " .. #data .. " entries and dependecies")
        end 

        for k,v in pairs(data) do
            MyMDT_Core_Data.regvehicle.delete(nil, v.id, "id")
        end 

        
        if myMDT_core_sync.vehicles.Debug then 
            print("myMDT_core_sync.vehicles.Delete -> Finished delete " .. #data .. " entries and dependecies")
        end 



    end
end 


--[[ 
    SECTION FOR DATA FORMATTING
]]
myMDT_core_sync.vehicles.FormatData_ESX = function(inputData, system)
	
	if inputData.id == -1 then 
		return {
			id = inputData.id,
			fromsystem = system,
			plate = inputData.plate,
			owner = inputData.owner,
			others = '',
		}
	else
		return {
			id = inputData.id,
			fromsystem = system,
			plate = inputData.plate,
			owner = inputData.owner,
		}
	end 

    
end 


myMDT_core_sync.vehicles.FormatData_QB = function(inputData, system)

	if inputData.id == -1 then 
		return {
			id = inputData.id,
			fromsystem = system,
			plate = inputData.plate,
			owner = inputData.citizenid,
			mot = inputData.mot,
			others = '',
		}
	else
		return {
			id = inputData.id,
			fromsystem = system,
			plate = inputData.plate,
			owner = inputData.citizenid,
			mot = inputData.mot,
		}
	end 

    
end 