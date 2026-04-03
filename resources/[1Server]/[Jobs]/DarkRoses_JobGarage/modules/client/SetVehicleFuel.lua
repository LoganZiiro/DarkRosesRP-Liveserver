-- Here you can add your own code to set the fuel of a vehicle
function SetVehicleFuel(vehicle, fuelLevel)
    if not DoesEntityExist(vehicle) then
        return false
    end
    

    if GetResourceState('Homelands_Gasstation') == 'started' then
        exports["Homelands_Gasstation"]:SetFuel(vehicle, fuelLevel)
        return true
    end
    if GetResourceState('myFuel') == 'started' then
        exports["myFuel"]:SetFuel(vehicle, fuelLevel)
        return true
    end
    
    -- Fallback
    SetVehicleFuelLevel(vehicle, fuelLevel / 100.0)
    return true
end