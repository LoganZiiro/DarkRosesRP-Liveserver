local ESX = nil
local isInVehicle = false
local currentVehicle = nil
local currentVehicleCategory = nil
local smokingVehicles = {}

CreateThread(function()
    while ESX == nil do
        TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
        Wait(10)
    end
end)

-- Function to determine weight category based on current trunk weight percentage
local function GetVehicleWeightCategory(weightPercentage)
    if weightPercentage < Config.Vehicle.Thresholds.Light then
        return "Light"
    elseif weightPercentage < Config.Vehicle.Thresholds.Medium then
        return "Medium"
    elseif weightPercentage < Config.Vehicle.Thresholds.Heavy then
        return "Heavy"
    else
        return "Overload"
    end
end

-- Function to get current vehicle trunk weight from TGIANN_Inventory
-- Since vehicle inventory is server-side, we need to use a callback approach
local function GetVehicleTrunkWeight(vehicle)
    if not vehicle or not DoesEntityExist(vehicle) then return 0, 0, 0 end
    
    local plate = GetVehicleNumberPlateText(vehicle)
    if not plate then return 0, 0, 0 end
    
    plate = string.gsub(plate, " ", "")
    
    -- Initialize with defaults
    local currentWeight = 0
    local maxWeight = 50000 -- Default max weight
    local weightPercentage = 0
    
    -- Calculate default max weight based on vehicle class
    local vehicleClass = GetVehicleClass(vehicle)
    
    -- Assign max weight based on vehicle class (same as before)
    if vehicleClass == 0 then -- Compacts
        maxWeight = 30000
    elseif vehicleClass == 1 then -- Sedans
        maxWeight = 40000
    elseif vehicleClass == 2 then -- SUVs
        maxWeight = 60000
    elseif vehicleClass == 3 then -- Coupes
        maxWeight = 35000
    elseif vehicleClass == 4 then -- Muscle
        maxWeight = 40000
    elseif vehicleClass == 5 then -- Sports Classics
        maxWeight = 30000
    elseif vehicleClass == 6 then -- Sports
        maxWeight = 25000
    elseif vehicleClass == 7 then -- Super
        maxWeight = 20000
    elseif vehicleClass == 8 then -- Motorcycles
        maxWeight = 10000
    elseif vehicleClass == 9 then -- Off-road
        maxWeight = 50000
    elseif vehicleClass == 10 then -- Industrial
        maxWeight = 100000
    elseif vehicleClass == 11 then -- Utility
        maxWeight = 80000
    elseif vehicleClass == 12 then -- Vans
        maxWeight = 70000
    elseif vehicleClass == 13 then -- Cycles
        maxWeight = 5000
    elseif vehicleClass == 14 then -- Boats
        maxWeight = 45000
    elseif vehicleClass == 15 then -- Helicopters
        maxWeight = 30000
    elseif vehicleClass == 16 then -- Planes
        maxWeight = 45000
    elseif vehicleClass == 17 then -- Service
        maxWeight = 50000
    elseif vehicleClass == 18 then -- Emergency
        maxWeight = 40000
    elseif vehicleClass == 19 then -- Military
        maxWeight = 80000
    elseif vehicleClass == 20 then -- Commercial
        maxWeight = 120000
    elseif vehicleClass == 21 then -- Trains
        maxWeight = 150000
    end
    
    -- Use a server callback to get the actual weight
    local weightsRetrieved = false
    ESX.TriggerServerCallback('DarkRoses_Gewichtsverhalten:getVehicleWeight', function(weight, maxW)
        if weight then
            currentWeight = weight
            if maxW then maxWeight = maxW end -- If server provides a max weight, use it
            
            weightPercentage = (currentWeight / maxWeight) * 100
        end
        weightsRetrieved = true
    end, plate)
    
    -- Wait for the callback to complete (optional, can cause delay)
    -- local startTime = GetGameTimer()
    -- while not weightsRetrieved and (GetGameTimer() - startTime) < 1000 do
    --     Wait(0)
    -- end
    
    -- During the first frame, we'll use the default max weight and 0 for current weight
    -- In subsequent frames, the callback will have updated these values
    return currentWeight, maxWeight, weightPercentage
end

-- Apply effects to vehicle based on weight
local function ApplyVehicleWeightEffects(vehicle, category)
    if not vehicle or not DoesEntityExist(vehicle) then return end
    
    -- Ensure category is valid
    if not category or not Config.Vehicle.HandlingMultipliers[category] then
        category = "Light" -- Default to Light if category is invalid
    end
    
    local handlingMultiplier = Config.Vehicle.HandlingMultipliers[category]
    local accelerationMultiplier = Config.Vehicle.AccelerationMultipliers[category]
    local brakeMultiplier = Config.Vehicle.BrakeMultipliers[category]
    
    -- Apply handling modifications
    local vehicleHandling = {
        -- Traction
        SetVehicleHandlingFloat(vehicle, "CHandlingData", "fTractionCurveMax", GetVehicleHandlingFloat(vehicle, "CHandlingData", "fTractionCurveMax") * handlingMultiplier),
        SetVehicleHandlingFloat(vehicle, "CHandlingData", "fTractionCurveLateral", GetVehicleHandlingFloat(vehicle, "CHandlingData", "fTractionCurveLateral") * handlingMultiplier),
        
        -- Acceleration
        SetVehicleHandlingFloat(vehicle, "CHandlingData", "fInitialDriveForce", GetVehicleHandlingFloat(vehicle, "CHandlingData", "fInitialDriveForce") * accelerationMultiplier),
        
        -- Braking
        SetVehicleHandlingFloat(vehicle, "CHandlingData", "fBrakeForce", GetVehicleHandlingFloat(vehicle, "CHandlingData", "fBrakeForce") * brakeMultiplier),
        
        -- Mass adjustment for heavier feel
        SetVehicleHandlingFloat(vehicle, "CHandlingData", "fMass", GetVehicleHandlingFloat(vehicle, "CHandlingData", "fMass") * (2 - handlingMultiplier)),
    }
    
    -- Update handling immediately
    ModifyVehicleTopSpeed(vehicle, accelerationMultiplier)
    
    -- Vehicle smoke effect for overloaded vehicles
    if category == "Overload" and Config.Vehicle.Effects.VehicleSmokeAtOverload then
        if not smokingVehicles[vehicle] then
            smokingVehicles[vehicle] = true
            
            -- Engine smoke particles to simulate stress
            CreateThread(function()
                while DoesEntityExist(vehicle) and smokingVehicles[vehicle] do
                    local enginePos = GetWorldPositionOfEntityBone(vehicle, GetEntityBoneIndexByName(vehicle, "engine"))
                    if enginePos ~= vector3(0, 0, 0) then
                        UseParticleFxAssetNextCall("core")
                        StartParticleFxLoopedAtCoord("ent_amb_smoke_factory_white", 
                            enginePos.x, enginePos.y, enginePos.z + 0.5, 
                            0.0, 0.0, 0.0, 0.5, false, false, false, false)
                    end
                    Wait(500)
                end
            end)
        end
    else
        smokingVehicles[vehicle] = false
    end
    
    -- Notify driver of weight category change
    if Config.Vehicle.Effects.NotifyEnabled and currentVehicleCategory ~= category then
        local notifyConfig = Config.Notifications.Vehicle[category] or {}
        local title = notifyConfig.Title or "Fahrzeug Beladung"
        local message = notifyConfig.Message or "Gewicht beeinflusst das Fahrverhalten"
        local type = notifyConfig.Type or "primary"
        local duration = Config.Vehicle.Effects.NotifyDuration or 3000
        
        exports["DarkRoses_Notify"]:Notify(
            title, 
            message, 
            type, 
            duration
        )
        currentVehicleCategory = category
    end
end

-- Check if player entered a vehicle
CreateThread(function()
    while true do
        local ped = PlayerPedId()
        
        if IsPedInAnyVehicle(ped, false) then
            local vehicle = GetVehiclePedIsIn(ped, false)
            
            if not isInVehicle or vehicle ~= currentVehicle then
                isInVehicle = true
                currentVehicle = vehicle
                currentVehicleCategory = nil
                
                -- Apply initial vehicle effects
                local currentWeight, maxWeight, weightPercentage = GetVehicleTrunkWeight(vehicle)
                
                -- Ensure we have valid percentages
                if type(weightPercentage) ~= "number" then weightPercentage = 0 end
                
                local category = GetVehicleWeightCategory(weightPercentage)
                ApplyVehicleWeightEffects(vehicle, category)
            end
        else
            if isInVehicle then
                isInVehicle = false
                currentVehicle = nil
                currentVehicleCategory = nil
            end
        end
        
        Wait(1000)
    end
end)

-- Main vehicle weight effects loop
CreateThread(function()
    while true do
        if isInVehicle and currentVehicle and DoesEntityExist(currentVehicle) then
            if GetPedInVehicleSeat(currentVehicle, -1) == PlayerPedId() then
                local currentWeight, maxWeight, weightPercentage = GetVehicleTrunkWeight(currentVehicle)
                
                -- Ensure we have valid percentages
                if type(weightPercentage) ~= "number" then weightPercentage = 0 end
                
                local category = GetVehicleWeightCategory(weightPercentage)
                
                ApplyVehicleWeightEffects(currentVehicle, category)
            end
        end
        
        Wait(Config.UpdateInterval.Vehicle)
    end
end)

-- Reset vehicle handling when exiting vehicle or resource stops
local function ResetVehicleHandling(vehicle)
    if vehicle and DoesEntityExist(vehicle) then
        -- Reset to default values
        ModifyVehicleTopSpeed(vehicle, 1.0)
        
        -- Reset handling
        SetVehicleHandlingField(vehicle, "CHandlingData", "fTractionCurveMax", GetVehicleHandlingFloat(vehicle, "CHandlingData", "fTractionCurveMax"))
        SetVehicleHandlingField(vehicle, "CHandlingData", "fTractionCurveLateral", GetVehicleHandlingFloat(vehicle, "CHandlingData", "fTractionCurveLateral"))
        SetVehicleHandlingField(vehicle, "CHandlingData", "fInitialDriveForce", GetVehicleHandlingFloat(vehicle, "CHandlingData", "fInitialDriveForce"))
        SetVehicleHandlingField(vehicle, "CHandlingData", "fBrakeForce", GetVehicleHandlingFloat(vehicle, "CHandlingData", "fBrakeForce"))
        SetVehicleHandlingField(vehicle, "CHandlingData", "fMass", GetVehicleHandlingFloat(vehicle, "CHandlingData", "fMass"))
        
        -- Stop smoke effect
        smokingVehicles[vehicle] = false
    end
end

-- Event handler for vehicle exit
AddEventHandler('esx:onPlayerVehicleExit', function(vehicle)
    currentVehicleCategory = nil
    ResetVehicleHandling(vehicle)
end)

-- Reset when resource stops
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    
    -- Reset current vehicle handling if in one
    if currentVehicle and DoesEntityExist(currentVehicle) then
        ResetVehicleHandling(currentVehicle)
    end
    
    -- Clear all smoking vehicles
    for vehicle, _ in pairs(smokingVehicles) do
        smokingVehicles[vehicle] = false
    end
end)