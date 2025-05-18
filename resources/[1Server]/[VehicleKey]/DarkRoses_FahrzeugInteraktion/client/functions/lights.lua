
function ToggleAlarm(vehicle)
    if (NetworkHasControlOfEntity(vehicle)) then
        ToggleAlarmOnVehicle(vehicle, not IsVehicleAlarmActivated(vehicle))
    else
        TriggerServerEvent("VI:toggleAlarmNet", NetworkGetNetworkIdFromEntity(vehicle), not IsVehicleAlarmActivated(vehicle))
    end
    
    if (not IsPedInAnyVehicle(PlayerPedId(), false)) then
        PlayRemoteAnimation()
    end
end

function ToggleAlarmOnVehicle(vehicle, alarm)
    if (alarm) then
        SetVehicleAlarm(vehicle, true)
        StartVehicleAlarm(vehicle)
        SetVehicleAlarmTimeLeft(vehicle, 10000000)
    else
        SetVehicleAlarmTimeLeft(vehicle, 0)
    end
end

RegisterNetEvent("VI:toggleAlarmOnPlayer")
AddEventHandler("VI:toggleAlarmOnPlayer", function(vehicleNetId, alarm)
    local vehicle = NetworkGetEntityFromNetworkId(vehicleNetId)
    if (DoesEntityExist(vehicle) and NetworkHasControlOfEntity(vehicle)) then
        ToggleAlarmOnVehicle(vehicle, alarm)
    end
end)



function ToggleIndicator(vehicle, indicator)
    local on = false
    
    local state = GetVehicleIndicatorLights(vehicle)
    if (indicator == 0) then
        on = state == 0 or state == 2
    elseif (indicator == 1) then
        on = state == 0 or state == 1
    end
    
    TriggerServerEvent("VI:toggleIndicatorNet", NetworkGetNetworkIdFromEntity(vehicle), indicator, on)
end

function ToggleIndicatorOnVehicle(vehicle, indicator, on)
    SetVehicleIndicatorLights(vehicle, indicator == 0 and 1 or 0, on)
end

RegisterNetEvent("VI:toggleIndicatorOnPlayer")
AddEventHandler("VI:toggleIndicatorOnPlayer", function(vehicleNetId, indicator, on)
    local vehicle = NetworkGetEntityFromNetworkId(vehicleNetId)
    if (DoesEntityExist(vehicle)) then
        ToggleIndicatorOnVehicle(vehicle, indicator, on)
    end
end)


local headlightsToggle = true
function ToggleHeadlights(vehicle)
    if (DoesEntityExist(GetPedInVehicleSeat(vehicle, -1))) then
        return
    end

    headlightsToggle = not headlightsToggle
    
    TriggerServerEvent("VI:toggleHeadlightsNet", NetworkGetNetworkIdFromEntity(vehicle), headlightsToggle)
    
    if (not IsPedInAnyVehicle(PlayerPedId(), false)) then
        PlayRemoteAnimation()
    end
end

function ToggleHeadlightsOnVehicle(vehicle, headlightsToggle)
    SetVehicleLights(vehicle, headlightsToggle and 1 or 2)
end

RegisterNetEvent("VI:toggleHeadlightsOnPlayer")
AddEventHandler("VI:toggleHeadlightsOnPlayer", function(vehicleNetId, headlightsToggle)
    local vehicle = NetworkGetEntityFromNetworkId(vehicleNetId)
    if (DoesEntityExist(vehicle)) then
        ToggleHeadlightsOnVehicle(vehicle, headlightsToggle)
    end
end)



function ToggleNeonLights(vehicle)
    if (NetworkHasControlOfEntity(vehicle)) then
        ToggleNeonLightsOnVehicle(vehicle, not neonOn)
    else
        TriggerServerEvent("VI:toggleNeonLightsNet", NetworkGetNetworkIdFromEntity(vehicle), not neonOn)
    end
    
    if (not IsPedInAnyVehicle(PlayerPedId(), false)) then
        PlayRemoteAnimation()
    end
end

function ToggleNeonLightsOnVehicle(vehicle)
    local neonOn = IsVehicleNeonLightEnabled(vehicle, 0)
    for i = 0, 3, 1 do
        SetVehicleNeonLightEnabled(vehicle, i, not neonOn)
    end
end

RegisterNetEvent("VI:toggleNeonLightsOnPlayer")
AddEventHandler("VI:toggleNeonLightsOnPlayer", function(vehicleNetId, on)
    local vehicle = NetworkGetEntityFromNetworkId(vehicleNetId)
    if (DoesEntityExist(vehicle) and NetworkHasControlOfEntity(vehicle)) then
        ToggleNeonLightsOnVehicle(vehicle, on)
    end
end)
