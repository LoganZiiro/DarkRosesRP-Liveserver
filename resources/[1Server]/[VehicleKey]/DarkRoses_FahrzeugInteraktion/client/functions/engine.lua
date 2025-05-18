
function ToggleEngine(vehicle, isInVehicle, isDriver)
    if (NetworkHasControlOfEntity(vehicle)) then
        ToggleEngineOnVehicle(vehicle)
    else
        TriggerServerEvent("VI:toggleEngineNet", NetworkGetNetworkIdFromEntity(vehicle))
    end
    
    if (not IsPedInAnyVehicle(PlayerPedId(), false)) then
        PlayRemoteAnimation()
    end
end

function ToggleEngineOnVehicle(vehicle)
    if (IsPedInAnyVehicle(PlayerPedId(), false) or IsAnyPedInVehicle(vehicle)) then
        if (GetPedInVehicleSeat(vehicle, -1) == PlayerPedId()) then
            SetVehicleEngineOn(vehicle, not GetIsVehicleEngineRunning(vehicle), false, true)
        else
            SetVehicleEngineOn(vehicle, not GetIsVehicleEngineRunning(vehicle), true, true)
        end
    else
        UseNPCForFunction(vehicle, function()
            if (not GetIsVehicleEngineRunning(vehicle)) then
                SetVehicleEngineOn(vehicle, true, true, true)
            else
                SetVehicleEngineOn(vehicle, false, true, true)
            end
        end)
    end
end

RegisterNetEvent("VI:toggleEngineOnPlayer")
AddEventHandler("VI:toggleEngineOnPlayer", function(vehicleNetId)
    local vehicle = NetworkGetEntityFromNetworkId(vehicleNetId)
    if (DoesEntityExist(vehicle) and NetworkHasControlOfEntity(vehicle)) then
        ToggleEngineOnVehicle(vehicle)
    end
end)
