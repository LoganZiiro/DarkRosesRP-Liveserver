Vehicle = {}

--Model multipliers. only fill the models if you want sth different from classes
Vehicle.Models = {
	["t20"] = {FuelCapacityLiters = 150, FuelUsage = 0.1, FuelType = "benzin"}
	,["airtug"] = {FuelCapacityLiters = 100, FuelUsage = 1.0, FuelType = "electricity"}	
}

for k,v in pairs(Vehicle.Models) do 
    Vehicle.Models[GetHashKey(k)] = v
end   
for k,v in pairs(Vehicle.ModelsSociety) do 
    Vehicle.ModelsSociety[GetHashKey(k)] = v
end    

