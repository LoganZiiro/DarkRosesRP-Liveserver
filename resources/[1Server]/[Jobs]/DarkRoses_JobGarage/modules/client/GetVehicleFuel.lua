-- Here you can add your own code to get the fuel of a vehicle

function GetVehicleFuel(vehicle)
    if not DoesEntityExist(vehicle) then
        return nil
    end
    
    if GetResourceState('Homelands_Gasstation') == 'started' then
        return exports["Homelands_Gasstation"]:GetFuel(vehicle)
    end
    if GetResourceState('myFuel') == 'started' then
        return exports["myFuel"]:GetFuel(vehicle)
    end
    -- Fallback
    return GetVehicleFuelLevel(vehicle) * 100.0
end