-- Here you can add your own code to set the deformation of a vehicle
function SetVehicleDeformation(vehicle, deformation)
    if not DoesEntityExist(vehicle) then
        return false
    end
    
    if GetResourceState('VehicleDeformation') == 'started' then
        exports['VehicleDeformation']:SetVehicleDeformation(vehicle, deformation)
        return true
    end
    
    -- Fallback
    return false
end