myMDT_core_sync = myMDT_core_sync or {}
myMDT_core_sync.files = {}
myMDT_core_sync.files.Debug = false 
myMDT_core_sync.files.Active = false 
myMDT_core_sync.files.FullSync = nil
myMDT_core_sync.files.showServerMessages = false
myMDT_core_sync.files.Systems = {}


myMDT_core_sync.files.SetDebug = function(value)
    myMDT_core_sync.files.Debug = value
end 
myMDT_core_sync.files.SetActive = function(value)
    myMDT_core_sync.files.Active = value
end 
myMDT_core_sync.files.SetFullsync = function(value)
    myMDT_core_sync.files.FullSync = value
end 
myMDT_core_sync.files.SetWhereStatement = function(value)
    myMDT_core_sync.files.WhereStatement = value
end 
myMDT_core_sync.files.SetShowServerMessages = function(value)
    myMDT_core_sync.files.showServerMessages = value
end 


myMDT_core_sync.files.SetSystemsActive = function(myEmergency, myMechanicMDT)
    myMDT_core_sync.files.Systems = {}

    if myEmergency == true and myMechanicMDT == true then 
        myMDT_core_sync.files.Systems = {"police", "medic", "mechanic"}
    elseif myEmergency ~= true and myMechanicMDT == true then 
        myMDT_core_sync.files.Systems = {"mechanic"}
    elseif myEmergency == true and myMechanicMDT ~= true then 
        myMDT_core_sync.files.Systems = {"police", "medic"}
    end 
end 

myMDT_core_sync.files.GetData = function()
    local data = {}

    if myMDT_core_sync.files.Active ~= true then
        return data
    end 

    for key,system in pairs(myMDT_core_sync.files.Systems) do 
        if myMDT_core_sync.files.Debug then 
            print("myMDT_core_sync.files.GetData -> get data for system: " .. system)
        end 

        if Config.Framework == "ESX" then 
            local params = {}

            if myMDT_core_sync.files.FullSync then
                query = "SELECT * FROM users"
            else
                query = "SELECT * FROM users where identifier not in (select player_id from myemergency_files where myemergency_files.fromsystem = @fromsystem)"
                params = {
                    ["@fromsystem"] = system
                }
            end 


            local temp = MySQL.Sync.fetchAll(query, params)

            if myMDT_core_sync.files.Debug then 
                print("myMDT_core_sync.files.GetData -> found " .. #temp .. " entries for sync")
            end 

            for rowIndex, rowData in pairs(temp) do

                if myMDT_core_sync.files.Debug then
                    print("lastname = " .. tostring(rowData.lastname))
                    print("firstname = " .. tostring(rowData.firstname))
                end 


                if rowData.firstname ~= nil or rowData.lastname ~= nil then 
                    table.insert(data, myMDT_core_sync.files.FormatData_ESX(rowData, system))
                end 
            end


        elseif Config.Framework == "QB" then 

            local params = {}

            if myMDT_core_sync.files.FullSync then
                query = "SELECT * FROM players"
            else
                query = "SELECT * FROM players where citizenid not in (select player_id from myemergency_files where myemergency_files.fromsystem = @fromsystem)"
                params = {
                    ["@fromsystem"] = system
                }
            end 

            local temp = MySQL.Sync.fetchAll(query, params)

            if myMDT_core_sync.files.Debug then 
                print("myMDT_core_sync.files.GetData -> found " .. #temp .. " entries for sync")
            end 


            for rowIndex, rowData in pairs(temp) do
                table.insert(data, myMDT_core_sync.files.FormatData_QB(rowData, system))
            end
        end 
    end 

    return data
end 

myMDT_core_sync.files.transferToMDT = function(data)

    if myMDT_core_sync.files.Debug then 
        print("myMDT_core_sync.files.transferToMDT -> Start transfer " .. #data .. " entries")
    end 

    for k,v in pairs(data) do 
        myMDT_Core.Data.filesSaver.save(nil, v, v.id)
    
    end

    if myMDT_core_sync.files.Debug then 
        print("myMDT_core_sync.files.transferToMDT -> Finished transfer " .. #data .. " entries")
    end 
end 


myMDT_core_sync.files.Delete = function()
    if myMDT_core_sync.files.Active ~= true then
        return 
    end 

    local query = ""

    for key,system in pairs(myMDT_core_sync.files.Systems) do 
        if myMDT_core_sync.files.Debug then 
            print("myMDT_core_sync.files.Delete -> get data to delete for system: " .. system)
        end 


        if Config.Framework == "ESX" then 
            query = [[
                SELECT myemergency_files.* FROM myemergency_files
                LEFT JOIN users on users.identifier = myemergency_files.player_id
                WHERE users.identifier is null
                    and myemergency_files.fromsystem = @fromsystem
            ]]
        elseif Config.Framework == "QB" then 
            query = [[
                SELECT myemergency_files.* FROM myemergency_files
                LEFT JOIN players on players.citizenid = myemergency_files.player_id
                WHERE players.citizenid is null
                    and myemergency_files.fromsystem = @fromsystem
            ]]
        end 

        if query ~= "" then 
            local files = MySQL.Sync.fetchAll(query, {
                ["@fromsystem"] = system
            })

            if myMDT_core_sync.files.Debug then 
                print("myMDT_core_sync.files.Delete -> Start delete " .. #files .. " entries")
            end 

            for k,v in pairs(files) do

                if system == 'police' or system == 'medic' then 
                    exports["myEmergency"]:DeleteFile(nil, v.id, "id", system)
                else 
                    exports["myMechanicMDT"]:DeleteFile(nil, v.id, "id", system)
                end
            end 
    
            
            if myMDT_core_sync.files.Debug then 
                print("myMDT_core_sync.files.Delete -> Finished delete " .. #files .. " entries")
            end 
        end 
    end
end 


--[[ 
    SECTION FOR DATA FORMATTING
]]
myMDT_core_sync.files.FormatData_ESX = function(inputData, system)

    local playername = inputData.firstname or ""
                    
    if playername ~= "" then 
        playername = playername .. (inputData.lastname and " " .. inputData.lastname or "")
    else
        playername = playername .. (inputData.lastname and inputData.lastname or "")
    end 

    return {
        id = inputData.identifier,
        player_id = inputData.identifier,
        fromsystem = system,
        name = playername,
        sex = inputData.sex == "m" and 1 or 2,
        size = inputData.height,
    }
end 


myMDT_core_sync.files.FormatData_QB = function(inputData, system)
    local charinfo = json.decode(inputData.charinfo)

    return {
        id = inputData.citizenid,
        player_id = inputData.citizenid,
        fromsystem = system,
        name = charinfo.firstname .. " " .. charinfo.lastname ,
        phone = inputData.phone,
        birth = inputData.birthdate,
    }
end 



--example usage myMDT_core_sync.files.convertDateForMDT(<here date>, ".", "dd.mm.yyyy")
--example usage myMDT_core_sync.files.convertDateForMDT(<here date>, "-", "yyyy-mm-dd")
--example usage myMDT_core_sync.files.convertDateForMDT(<here date>, "/", "mm/dd/yyyy")
myMDT_core_sync.files.convertDateForMDT = function(inputstr, separator, source_format)
	if separator == nil then
			return inputstr
	end
	local t={}
	
	if separator == "." then 
		separator = "%."
	end 
	
	for str in string.gmatch(inputstr, "([^"..separator.."]+)") do
        table.insert(t, str)
	end
		
	local questionFormat = string.lower(source_format:gsub(separator, ""))
	
	if questionFormat == "ddmmyyyy" then 
		return t[3] .. "-" .. t[2] .. "-" .. t[1]
	elseif questionFormat == "mmddyyyy" then 
		return t[3] .. "-" .. t[1] .. "-" .. t[2]
	elseif questionFormat == "yyyymmdd" then 
		return inputstr
	else 
		print("no convert found for format : " .. tostring(source_format))
		return inputstr
	end 
end