ESX = nil

Citizen.CreateThread(function()
    while ESX == nil do
        TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
        Citizen.Wait(0)
    end
end)

local isCharging = false
local chargeStartTime = 0
local chargeDuration = 0
local chargeStation = nil
local lastChargeUpdate = 0

function IsElectricVehicle(vehicle)
    for _, model in ipairs(Config.VehicleModels) do
        if GetEntityModel(vehicle) == GetHashKey(model) then
            return true
        end
    end
    return false
end

function StartCharging(vehicle, speed, propCoords)
    isCharging = true
    chargeStartTime = GetGameTimer()
    chargeDuration = (100 - exports['DarkRoses_Tankstelle']:GetFuel(vehicle)) / Config.ChargeRates[speed] * 60
    lastChargeUpdate = GetGameTimer()
    chargeStation = {
        vehicle = vehicle,
        x = propCoords.x,
        y = propCoords.y,
        z = propCoords.z,
        speed = speed
    }
    FreezeEntityPosition(vehicle, true)
    ESX.ShowNotification("Ladevorgang gestartet...")
end

function CancelCharging()
    if isCharging then
        isCharging = false
        FreezeEntityPosition(chargeStation.vehicle, false)
        ESX.ShowNotification("Ladevorgang abgebrochen.")
    end
end

function DrawText3Ds(x, y, z, text)
    local onScreen, _x, _y = World3dToScreen2d(x, y, z)
    local px, py, pz = table.unpack(GetGameplayCamCoords())
    local scale = 0.35
    if onScreen then
        SetTextScale(scale, scale)
        SetTextFont(4)
        SetTextProportional(1)
        SetTextColour(255, 255, 255, 215)
        SetTextEntry("STRING")
        SetTextCentre(1)
        AddTextComponentString(text)
        DrawText(_x, _y)
        local factor = (string.len(text)) / 370
        DrawRect(_x, _y + 0.0125, 0.015 + factor, 0.03, 0, 0, 0, 150)
    end
end

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        local playerPed = PlayerPedId()
        local coords = GetEntityCoords(playerPed)

        for _, v in pairs(Config.ChargingProps) do
            local prop = GetClosestObjectOfType(coords, 3.0, GetHashKey(v.prop), false, false, false)
            if prop ~= 0 then
                local propCoords = GetEntityCoords(prop)
                DrawMarker(1, propCoords.x, propCoords.y, propCoords.z - 1.0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 0.5, 0, 255, 0, 100, false, true, 2, false, false, false, false)
                if GetDistanceBetweenCoords(coords, propCoords, true) < 1.5 then
                    ESX.ShowHelpNotification("Drücke ~INPUT_CONTEXT~um den Ladevorgang zu starten. Drücke ~INPUT_VEH_DUCK~ um in abzubrechen.")
                    if IsControlJustReleased(0, 38) then
                        local vehicle = GetVehiclePedIsIn(playerPed, false)
                        if vehicle and IsElectricVehicle(vehicle) then
                            StartCharging(vehicle, v.speed, propCoords)
                        else
                            ESX.ShowNotification("Du musst in einem E-Auto sitzen.")
                        end
                    elseif IsControlJustReleased(0, 73) then -- Change to "X" key
                        CancelCharging()
                    end
                end
            end
        end

        if isCharging then
            local currentTime = GetGameTimer()
            local elapsedTime = (currentTime - chargeStartTime) / 1000
            local remainingTime = chargeDuration - elapsedTime

            if remainingTime <= 0 then
                isCharging = false
                FreezeEntityPosition(chargeStation.vehicle, false)
                exports['DarkRoses_Tankstelle']:SetFuel(chargeStation.vehicle, 100)
                ESX.ShowNotification("Ladevorgang abgeschlossen!")
            else
                DrawText3Ds(chargeStation.x, chargeStation.y, chargeStation.z + 0.5, string.format("Ladevorgang: %.2f Minuten verbleibend", remainingTime / 60))
                if currentTime - lastChargeUpdate >= 60000 then -- Update every minute
                    local currentFuel = exports['DarkRoses_Tankstelle']:GetFuel(chargeStation.vehicle)
                    local newFuel = currentFuel + Config.ChargeRates[chargeStation.speed]
                    if newFuel > 100 then newFuel = 100 end
                    exports['DarkRoses_Tankstelle']:SetFuel(chargeStation.vehicle, newFuel)
                    lastChargeUpdate = currentTime
                end
            end
        end
    end
end)