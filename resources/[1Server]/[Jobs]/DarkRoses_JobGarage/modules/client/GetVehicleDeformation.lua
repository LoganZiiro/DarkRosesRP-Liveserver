-- Here you can add your own code to get the deformation of a vehicle
function GetVehicleDeformation(vehicle)
    if not DoesEntityExist(vehicle) then
        return nil
    end
    
    if GetResourceState('VehicleDeformation') == 'started' then
        return exports['VehicleDeformation']:GetVehicleDeformation(vehicle)
    end
    
    -- Fallback
    return {}
end