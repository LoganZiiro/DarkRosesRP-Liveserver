function ShowSeatchoice(bool, seatstable, vehicle)   
    SetNuiFocus(bool, bool)
    SendNUIMessage({
        status = bool,
        seatstable = seatstable,
        vehicle = vehicle
    })
end

CreateThread(function()
    while true do
        Wait(0) -- Minimale Schleifenzeit für sofortige Reaktionen

        -- Abfragen nur bei Betätigung der "Einsteigen"-Taste
        if IsControlJustPressed(0, 23) then
            local playerPed = PlayerPedId() -- Zwischenspeichern
            local veh = GetVehiclePedIsTryingToEnter(playerPed)

            -- Prüfen, ob der Spieler tatsächlich versucht, ein Fahrzeug zu betreten
            if veh ~= 0 then
                ClearPedTasksImmediately(playerPed)

                if not IsPedInAnyVehicle(playerPed, false) then
                    local coords = GetEntityCoords(playerPed)
                    local closestVehicle, closestVehicleDistance = GetClosestvehiclebyCoords(GetGamePool('CVehicle'), false, coords)

                    if closestVehicle and closestVehicleDistance <= 5.0 then
                        local model = GetEntityModel(closestVehicle)
                        local seats = GetVehicleModelNumberOfSeats(model)

                        if seats >= 4 then
                            local seatstable = {}

                            -- Sitzplätze zwischenspeichern
                            for i = 1, seats, 1 do
                                local seatIndex = i - 2
                                table.insert(seatstable, { seat = seatIndex, free = IsVehicleSeatFree(closestVehicle, seatIndex) })
                            end

                            ShowSeatchoice(true, seatstable, closestVehicle)
                        else
                            local closestSeat = nil

                            -- Sitzplatzprüfung optimieren
                            for i = 0, seats - 1 do
                                local seatIndex = i - 1
                                if IsVehicleSeatFree(closestVehicle, seatIndex) then
                                    closestSeat = seatIndex
                                    break
                                end
                            end

                            if closestSeat ~= nil then
                                TaskEnterVehicle(playerPed, closestVehicle, 10000, closestSeat, 2.0, 1, 0)
                            else
                                print("Kein freier Sitzplatz verfügbar")
                            end
                        end
                    end
                end
            end
        end
    end
end)


RegisterNUICallback("exit", function(data)
	ShowSeatchoice(false)
end)

RegisterNUICallback("enter_vehicle", function(data)
    ShowSeatchoice(false)
	local PlayerPed = PlayerPedId()
    TaskEnterVehicle(PlayerPed, data.vehicle, -1, data.seat, 1.5, 1, 0)
end)


function GetClosestvehiclebyCoords(entities, isPlayerEntities, coords)
    local closestEntity, closestEntityDistance = -1, -1

    for k, entity in pairs(entities) do
        local distance = #(coords - GetEntityCoords(entity))

        if closestEntityDistance == -1 or distance < closestEntityDistance then
            closestEntity, closestEntityDistance = isPlayerEntities and k or entity, distance
        end
    end

    return closestEntity, closestEntityDistance
end