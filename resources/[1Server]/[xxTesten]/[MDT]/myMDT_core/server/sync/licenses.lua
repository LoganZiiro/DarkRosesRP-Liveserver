myMDT_core_sync = myMDT_core_sync or {}

myMDT_core_sync.licenses = {}
myMDT_core_sync.licenses.Deactivated = false 
myMDT_core_sync.licenses.ImportDone = false 
myMDT_core_sync.licenses.Active = false 
myMDT_core_sync.licenses.LicenseSystem = {
    ESX = false,
    myDocuments = false,
    bcs_licensemanager = false,
}
myMDT_core_sync.licenses.Interval = nil
myMDT_core_sync.licenses.OnlyOnStartup = nil
myMDT_core_sync.licenses.Systems = {}


myMDT_core_sync.licenses.SetActive = function(value)
    myMDT_core_sync.licenses.Active = value
end 
myMDT_core_sync.licenses.SetLicenseSystem = function(systemname, value)
    myMDT_core_sync.licenses.LicenseSystem[systemname] = value
end 
myMDT_core_sync.licenses.SetInterval = function(value)
    myMDT_core_sync.licenses.Interval = value
end 
myMDT_core_sync.licenses.SetOnlyOnStartup = function(value)
    myMDT_core_sync.licenses.OnlyOnStartup = value
end 

myMDT_core_sync.licenses.SetSystemsActive = function(myEmergency, myMechanicMDT)
    myMDT_core_sync.licenses.Systems = {}

    if myEmergency == true then 
        myMDT_core_sync.licenses.Systems = {"police"}
    end 
end 

myMDT_core_sync.licenses.ValidateExecution = function()
    if myMDT_core_sync.licenses.LicenseSystem.bcs_licensemanager then 
        myMDT_core_sync.licenses.Deactivated = true
    end 
end 


myMDT_core_sync.licenses.ImportData = function()
    if #myMDT_core_sync.licenses.Systems == 0 or myMDT_core_sync.licenses.Active ~= true or myMDT_core_sync.licenses.Deactivated == true then
        return 
    end 

    local importData = {}

    if myMDT_core_sync.licenses.LicenseSystem.ESX then 
        query = "SELECT *, IFNULL((SELECT id from myemergency_licenses where string_key = licenses.type),-1) as id FROM licenses"
        local temp = MySQL.Sync.fetchAll(query)

        for k,v in pairs(temp) do
            table.insert(importData,{
                id = v.id,
                fromsystem = 'police',
                string_key = v.type,
                name = v.label
            })
        end

    elseif myMDT_core_sync.licenses.LicenseSystem.myDocuments then 
        if GetResourceState('myDocuments') == 'started' then 
            local definedDocuments = exports["myDocuments"]:GetGiveableLicenses()

            local documentsCleaned = {}
            local documentsInDatabase = {}
            local toDelete = {}
    
            for k,v in pairs(definedDocuments) do
                documentsCleaned[v.type] = v.label
            end
            
            local temp = MySQL.Sync.fetchAll("SELECT * from myemergency_licenses where fromsystem='police'")
            for k,v in pairs(temp) do
                documentsInDatabase[v.string_key] = v.id
            end
            
            for k,v in pairs(documentsCleaned) do
                table.insert(importData,{
                    id = documentsInDatabase[k],
                    fromsystem = 'police',
                    string_key = k,
                    name = v
                })
            end

        end 
    end 

    for k,v in pairs(importData) do
        exports["myEmergency"]:SaveLicense(nil, v, nil)
    end

    myMDT_core_sync.licenses.ImportDone = (#importData > 0)

end 

myMDT_core_sync.licenses.Delete = function()

    if #myMDT_core_sync.licenses.Systems == 0 or myMDT_core_sync.licenses.Active ~= true or myMDT_core_sync.licenses.Deactivated == true then
        return 
    end 

    if myMDT_core_sync.licenses.LicenseSystem.ESX then 
        query = " select id from myemergency_licenses where (SELECT COUNT(*) FROM licenses where type = myemergency_licenses.string_key) = 0 and myemergency_licenses.fromsystem='police'"
		local data = MySQL.Sync.fetchAll(query)

        for k,v in pairs(data) do 
            exports["myEmergency"]:DeleteLicense(nil, v.id, nil, "police")
        end


    elseif myMDT_core_sync.licenses.LicenseSystem.myDocuments then 
        if GetResourceState('myDocuments') == 'started' then 
            local definedDocuments = exports["myDocuments"]:GetGiveableLicenses()

            local documentsCleaned = {}
            
            local toDelete = {}
    
            for k,v in pairs(definedDocuments) do
                documentsCleaned[v.type] = v.label
            end
            
            local temp = MySQL.Sync.fetchAll("SELECT * from myemergency_licenses where fromsystem='police'")
            for k,v in pairs(temp) do
                if documentsCleaned[v.string_key] == nil then 
                    exports["myEmergency"]:DeleteLicense(nil, v.id, nil, "police")
                end 
            end
        end 
    end
end 