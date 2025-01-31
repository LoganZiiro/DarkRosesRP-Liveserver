ESX = nil

Citizen.CreateThread(function()
    while ESX == nil do
        TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
        Citizen.Wait(0)
    end
end)

local charging = false
local startTime = 0
local currentCharge = 0
local totalChargeTime = 0
local remainingChargeTime = 0
local plate = nil


Citizen.CreateThread(function()
    while true do
        local playerPed = PlayerPedId()
        local coords = GetEntityCoords(playerPed)
        local stations = findChargingStations()

        for _, station in ipairs(stations) do
            local distance = #(coords - vector3(station.x, station.y, station.z))
            if distance < 10.0 then
                -- Marker zeichnen
                DrawMarker(1, station.x, station.y, station.z - 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0, 255, 0, 100, false, true, 2, nil, nil, false)

                if distance < 1.5 then
                    local speed = Config.ChargeSpeed[station.prop] or 5 -- Fallback auf langsame Ladestation
                    if charging then
                        -- 3D Text mit Abbruchmöglichkeit
                        local vehicle = GetVehiclePedIsIn(playerPed, false)
                        local fuelLevel = vehicle ~= 0 and exports['myFuel']:GetFuel(vehicle) or 0

                        Draw3DText(station.x, station.y, station.z + 1.5, 
                            string.format("Tankstand: %.1f%%\nDrücke X, um abzubrechen", fuelLevel)
                        )

                        -- Abbrechen mit X
                        if IsControlJustReleased(0, 73) then -- Taste X
                            charging = false
                            ESX.ShowNotification('Ladevorgang abgebrochen.')
                            TriggerServerEvent('esx_charging_station:cancelCharge', plate, exports['myFuel']:GetFuel(vehicle))

                            -- Spieler automatisch ins Fahrzeug einsteigen lassen
                            if vehicle ~= 0 then
                                TaskEnterVehicle(playerPed, vehicle, -1, -1, 2.0, 1, 0)
                            end
                        end
                    else
                        -- Aufforderung zum Starten des Ladevorgangs
                        ShowHelpNotification('Drücke ~INPUT_CONTEXT~, um dein Auto aufzuladen.')
                        if IsControlJustReleased(0, 38) then -- Taste E
                            local vehicle = GetVehiclePedIsIn(playerPed, false)
                            if vehicle ~= 0 then
                                plate = GetVehicleNumberPlateText(vehicle)
                                local fuelLevel = exports['myFuel']:GetFuel(vehicle)
                                TriggerServerEvent('esx_charging_station:startCharge', plate, speed, fuelLevel)
                                charging = true

                                -- Spieler automatisch aussteigen lassen
                                TaskLeaveVehicle(playerPed, vehicle, 0)
                            else
                                ESX.ShowNotification('Du bist nicht in einem Fahrzeug!')
                            end
                        end
                    end
                end
            end
        end

        Citizen.Wait(0)
    end
end)



Citizen.CreateThread(function()
    while true do
        local playerPed = PlayerPedId()
        if IsPedInAnyVehicle(playerPed, false) then
            local vehicle = GetVehiclePedIsIn(playerPed, false)
            local plate = GetVehicleNumberPlateText(vehicle)
            TriggerServerEvent('esx_charging_station:checkCharge', plate)
        end
        Citizen.Wait(5000) -- Überprüfe alle 5 Sekunden
    end
end)






RegisterNetEvent('esx_charging_station:updateCharge')
AddEventHandler('esx_charging_station:updateCharge', function(newCharge)
    if charging then
        local playerPed = PlayerPedId()
        local vehicle = GetVehiclePedIsIn(playerPed, false)
        if vehicle ~= 0 then
            -- Erhöhe den Tankstand basierend auf der hinzugefügten Ladung
            local currentFuel = exports['myFuel']:GetFuel(vehicle)
            local newFuelLevel = math.min(currentFuel + (newCharge - currentCharge), 100)
            exports['myFuel']:SetFuel(vehicle, newFuelLevel)

            -- Ladezustand aktualisieren
            currentCharge = newCharge
        end
    end
end)


RegisterNetEvent('esx_charging_station:notify')
AddEventHandler('esx_charging_station:notify', function(message)
    ESX.ShowNotification(message)
end)

RegisterNetEvent('esx_charging_station:updateFuel')
AddEventHandler('esx_charging_station:updateFuel', function(charge)
    local playerPed = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(playerPed, false)

    if vehicle ~= 0 then
        -- Setze den Tankstand basierend auf dem Ladezustand
        local fuelLevel = math.min(charge, 100) -- Tankstand maximal 100%
        exports['myFuel']:SetFuel(vehicle, fuelLevel)
    end
end)

RegisterNetEvent('esx_charging_station:setFuel')
AddEventHandler('esx_charging_station:setFuel', function(charge)
    local playerPed = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(playerPed, false)
    if vehicle ~= 0 then
        exports['myFuel']:SetFuel(vehicle, charge)
    end
end)


RegisterNetEvent('esx_charging_station:unlockVehicleControls')
AddEventHandler('esx_charging_station:unlockVehicleControls', function()
    Citizen.CreateThread(function()
        local playerPed = PlayerPedId()
        local vehicle = GetVehiclePedIsIn(playerPed, false)
        if vehicle ~= 0 then
            SetVehicleEngineOn(vehicle, true, false, false) -- Motor wieder an
            EnableControlAction(0, 71, true) -- Gaspedal wieder aktivieren
            EnableControlAction(0, 72, true) -- Bremsen wieder aktivieren
        end
    end)
end)


function ShowHelpNotification(text)
    BeginTextCommandDisplayHelp("STRING")
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayHelp(0, false, true, -1)
end

function Draw3DText(x, y, z, text)
    local onScreen, _x, _y = World3dToScreen2d(x, y, z)
    local px, py, pz = table.unpack(GetGameplayCamCoords())

    if onScreen then
        SetTextScale(0.35, 0.35)
        SetTextFont(4)
        SetTextProportional(1)
        SetTextColour(255, 255, 255, 215)
        SetTextEntry("STRING")
        SetTextCentre(1)
        AddTextComponentString(text)
        DrawText(_x, _y)

        local factor = #text / 370
        DrawRect(_x, _y + 0.0150, 0.015 + factor, 0.03, 41, 11, 41, 68)
    end
end

local function findChargingStations()
    local playerPed = PlayerPedId()
    local coords = GetEntityCoords(playerPed)
    local foundStations = {}

    for _, propName in ipairs(Config.StationProps) do
        local object = GetClosestObjectOfType(coords.x, coords.y, coords.z, Config.SearchRadius, GetHashKey(propName), false, false, false)
        if object and DoesEntityExist(object) then
            local stationCoords = GetEntityCoords(object)
            table.insert(foundStations, {
                x = stationCoords.x,
                y = stationCoords.y,
                z = stationCoords.z,
                prop = propName
            })
        end
    end

    return foundStations
end
