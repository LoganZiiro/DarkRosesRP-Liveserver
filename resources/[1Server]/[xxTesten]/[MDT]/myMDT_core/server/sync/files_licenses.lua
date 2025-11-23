myMDT_core_sync = myMDT_core_sync or {}

myMDT_core_sync.files_licenses = {}
myMDT_core_sync.files_licenses.Debug = false 
myMDT_core_sync.files_licenses.Active = false 
myMDT_core_sync.files_licenses.FullSync = nil
myMDT_core_sync.files_licenses.showServerMessages = false
myMDT_core_sync.files_licenses.Systems = {}

myMDT_core_sync.files_licenses.LicenseSystem = {
    ESX = false,
    myDocuments = false,
    bcs_licensemanager = false,
}



myMDT_core_sync.files_licenses.SetDebug = function(value)
    myMDT_core_sync.files.Debug = value
end 
myMDT_core_sync.files_licenses.SetActive = function(value)
    myMDT_core_sync.files_licenses.Active = value
end 
myMDT_core_sync.files_licenses.SetLicenseSystem = function(systemname, value)
    myMDT_core_sync.files_licenses.LicenseSystem[systemname] = value
end 
myMDT_core_sync.files_licenses.SetFullsync = function(value)
    myMDT_core_sync.files.FullSync = value
end 
myMDT_core_sync.files_licenses.SetShowServerMessages = function(value)
    myMDT_core_sync.files.showServerMessages = value
end 

myMDT_core_sync.files_licenses.SetSystemsActive = function(myEmergency, myMechanicMDT)
    myMDT_core_sync.files_licenses.Systems = {}

    if myEmergency == true then 
        myMDT_core_sync.files_licenses.Systems = {"police"}
    end 
end 

myMDT_core_sync.files_licenses.ImportData = function()
    if #myMDT_core_sync.files_licenses.Systems == 0 or myMDT_core_sync.files_licenses.Active ~= true then
        return 
    end 

    local data = {}
    local query = {}

    if myMDT_core_sync.files_licenses.LicenseSystem.ESX then

        query = "SELECT *,(select id from myemergency_licenses where string_key = user_licenses.type) as license_id FROM user_licenses having license_id is not null"

        if not myMDT_core_sync.files_licenses.FullSync then 
            query = query .. " AND (SELECT file_id from myemergency_files_licences where license_id = (select id from myemergency_licenses where string_key = user_licenses.type) and myemergency_files_licences.file_id = user_licenses.`owner`) is null"
        end 

        local temp = MySQL.Sync.fetchAll(query)

        for k,v in pairs(temp) do
            table.insert(data,{
                fromsystem = 'police',
                file_id = v.owner,
                license_id = v.license_id
            })
        end

    elseif myMDT_core_sync.files_licenses.LicenseSystem.myDocuments then 
        query = "SELECT *,(select id from myemergency_licenses where string_key = user_licenses.type) as license_id FROM user_licenses having license_id is not null"

        if not myMDT_core_sync.files_licenses.FullSync then 
            query = query .. " AND (SELECT file_id from myemergency_files_licences where license_id = (select id from myemergency_licenses where string_key = user_licenses.type) and myemergency_files_licences.file_id = user_licenses.`owner`) is null"
        end 

        local temp = MySQL.Sync.fetchAll(query)
        
        for k,v in pairs(temp) do
            table.insert(data,{
                fromsystem = 'police',
                file_id = v.owner,
                license_id = v.license_id
            })
        end
    elseif myMDT_core_sync.files_licenses.LicenseSystem.bcs_licensemanager then 
        query = "SELECT *,(select id from myemergency_licenses where string_key = licenses.license) as license_id FROM licenses having license_id is not null"
			
        local temp = MySQL.Sync.fetchAll(query)
        
        for k,v in pairs(temp) do
            table.insert(data,{
                fromsystem = 'police',
                file_id = v.owner,
                license_id = v.license_id
            })
        end
    end

    for k,v in pairs(data) do
        exports["myEmergency"]:SaveFileLicense(nil, v, nil)
    end 
end 






myMDT_core_sync.files_licenses.Delete = function()
    if #myMDT_core_sync.files_licenses.Systems == 0 or myMDT_core_sync.files_licenses.Active ~= true then
        return 
    end 

    local data = {}
    local query = ""
    if myMDT_core_sync.files_licenses.LicenseSystem.ESX then
        query = " "..
			" select myemergency_files_licences.id, myemergency_files_licences.fromsystem from myemergency_files_licences"..
			" left join myemergency_licenses on myemergency_licenses.id = myemergency_files_licences.license_id"..
			" left join user_licenses on user_licenses.type = myemergency_licenses.string_key"..
				" AND user_licenses.`owner` = myemergency_files_licences.file_id"..
			" where user_licenses.id is null and myemergency_files_licences.fromsystem = 'police'"
        
        data = MySQL.Sync.fetchAll(query)

    elseif myMDT_core_sync.files_licenses.LicenseSystem.myDocuments then 
        query = " "..
            " select myemergency_files_licences.id, myemergency_files_licences.fromsystem from myemergency_files_licences"..
            " left join myemergency_licenses on myemergency_licenses.id = myemergency_files_licences.license_id"..
            " left join user_licenses on user_licenses.type = myemergency_licenses.string_key"..
                " AND user_licenses.`owner` = myemergency_files_licences.file_id"..
            " where user_licenses.id is null and myemergency_files_licences.fromsystem = 'police'"
        data = MySQL.Sync.fetchAll(query)

    elseif myMDT_core_sync.files_licenses.LicenseSystem.bcs_licensemanager then 
        query = " "..
            " select myemergency_files_licences.id, myemergency_files_licences.fromsystem from myemergency_files_licences"..
            " left join myemergency_licenses on myemergency_licenses.id = myemergency_files_licences.license_id"..
            " left join licenses on licenses.license = myemergency_licenses.string_key"..
                " AND licenses.`owner` = myemergency_files_licences.file_id"..
            " where licenses.cardid is null and myemergency_files_licences.fromsystem = 'police'"
        data =  MySQL.Sync.fetchAll(query)
    end

    for k,v in pairs(data) do 
        exports["myEmergency"]:DeleteFileLicense(nil, v.id, nil, 'police')
    end 
end 