
local doorBones = {
    "door_dside_f",
    "door_pside_f",
    "door_dside_r",
    "door_pside_r"
}
local windowBones = {
	"window_lf",
	"window_lr",
	"window_rf",
	"window_rr"
}
local windowState = {
    true,
    true,
    true,
    true
}

local seatBones = {
    "seat_dside_f",
    "seat_pside_f",
    "seat_dside_r",
    "seat_pside_r",
    "seat_dside_r1",
    "seat_pside_r1",
    "seat_dside_r2",
    "seat_pside_r2",
    "seat_dside_r3",
    "seat_pside_r3",
    "seat_pside_r4",
    "seat_dside_r4",
    "seat_dside_r5",
    "seat_pside_r5",
    "seat_dside_r6",
    "seat_pside_r6",
    "seat_dside_r7",
    "seat_pside_r7"
}

enterSeat = nil
enterVehicle = nil
enterSprint = false

function EnterClosestSeat(vehicle, position)
    local forward, _, _, _ = GetEntityMatrix(vehicle)
    --local doorIndex = GetClosestDoor(vehicle, position + forward * 0.5)
    local seatIndex = GetClosestSeat(vehicle, position)
    --print(doorIndex)
    print(seatIndex)

    --if (doorIndex ~= nil) then
    if (seatIndex ~= nil) then
        enterVehicle = vehicle
        --enterSeat = doorIndex - 1
        enterSeat = seatIndex
        enterSprint = false

        TaskEnterVehicle(PlayerPedId(), vehicle, -1, enterSeat, 1.0, 1, 0)
    end
end

function GetClosestSeat(vehicle, position)
    if (GetVehicleClass(vehicle) ~= VehicleClass.Motorcycle) then
        local closestSeat = nil
        local closestPosition = nil
        local distance = 0

        for i = 1, #seatBones, 1 do
            local boneIndex = GetEntityBoneIndexByName(vehicle, seatBones[i])
            local seatPosition = GetWorldPositionOfEntityBone(vehicle, boneIndex)
            local tmpDist = Vector3DistFast(position, seatPosition)

            if (closestSeat == nil or tmpDist < distance) then
                closestSeat = i - 2
                closestPosition = seatPosition
                distance = tmpDist
            end
        end

        return closestSeat
    end
end

function GetClosestDoor(vehicle, position)
    local closestDoor = nil
    local closestPosition = nil
    local distance = 0

    for i = 0, 7, 1 do
        if (DoesVehicleHaveDoor(vehicle, i)) then
            local doorPos = GetEntryPositionOfDoor(vehicle, i)
            if (i < 4) then
                local boneIndex = GetEntityBoneIndexByName(vehicle, doorBones[i + 1])
                if (boneIndex ~= -1) then
                    doorPos = GetWorldPositionOfEntityBone(vehicle, boneIndex)
                end
            end
            local tmpDist = Vector3DistFast(position, doorPos)

            if (closestDoor == nil) then
                closestDoor = i
                closestPosition = doorPos
                distance = tmpDist
            elseif (Vector3DistFast(position, doorPos) < distance) then
                closestDoor = i
                closestPosition = doorPos
                distance = tmpDist
            end
        end
    end

    return closestDoor
end



function ToggleAllDoors(vehicle)
    if (GetVehicleDoorLockStatus(vehicle) == 2) then
        return
    end
    
    if (NetworkHasControlOfEntity(vehicle)) then
        ToggleAllDoorsOnVehicle(vehicle)
    else
        TriggerServerEvent("VI:toggleAllDoorsNet", NetworkGetNetworkIdFromEntity(vehicle))
    end
    
    if (not IsPedInAnyVehicle(PlayerPedId(), false)) then
        PlayRemoteAnimation()
    end
end

function ToggleAllDoorsOnVehicle(vehicle)
    local isOpen = nil

    for door = 0, 7, 1 do
        if (DoesVehicleHaveDoor(vehicle, door)) then
            if (isOpen == nil) then
                isOpen = GetVehicleDoorAngleRatio(vehicle, door) > 0.1
            end

            if (isOpen) then
		        SetVehicleDoorShut(vehicle, door, false)
            else
		        SetVehicleDoorOpen(vehicle, door, false, false)
            end
        end
    end
end



function ToggleDoor(vehicle, door)
    if (GetVehicleDoorLockStatus(vehicle) == 2) then
        return
    end
    
    if (NetworkHasControlOfEntity(vehicle)) then
        ToggleDoorOnVehicle(vehicle, door)
    else
        TriggerServerEvent("VI:toggleDoorNet", NetworkGetNetworkIdFromEntity(vehicle), door)
    end
    
    if (not IsPedInAnyVehicle(PlayerPedId(), false)) then
        PlayRemoteAnimation()
    end
end

function ToggleDoorOnVehicle(vehicle, door)
	if (GetVehicleDoorAngleRatio(vehicle, door) < 0.1) then
        --TaskOpenVehicleDoor(PlayerPedId(), vehicle, -1, door, 1.0)
		SetVehicleDoorOpen(vehicle, door, false, false)
	else
		SetVehicleDoorShut(vehicle, door, false)
	end
end



function ToggleWindow(vehicle, window)
    if (GetVehicleDoorLockStatus(vehicle) == 2) then
        return
    end
    
    local state = window + 1
    if (windowState[state]) then
        if (NetworkHasControlOfEntity(vehicle)) then
            ToggleWindowOnVehicle(vehicle, window, true)
        else
            TriggerServerEvent("VI:toggleWindowNet", NetworkGetNetworkIdFromEntity(vehicle), window, true)
        end
    else
        TriggerServerEvent("VI:toggleWindowNet", NetworkGetNetworkIdFromEntity(vehicle), window, false)
    end
    windowState[state] = not windowState[state]
    
    if (not IsPedInAnyVehicle(PlayerPedId(), false)) then
        PlayRemoteAnimation()
    end
end

function ToggleWindowOnVehicle(vehicle, window, down)
    if (down) then
        RollDownWindow(vehicle, window)
    else
        RollUpWindow(vehicle, window)
    end
end



-- breaks when inside vehicle
-- somehow can even break when outside...
--function ToggleConvertibleRoof(vehicle, state)
--    local state = GetConvertibleRoofState(vehicle)
--    if (state == 0 or state == 3) then
--        LowerConvertibleRoof(vehicle, false)
--    else
--        RaiseConvertibleRoof(vehicle, false)
--    end
--end



RegisterNetEvent("VI:toggleAllDoorsOnPlayer")
AddEventHandler("VI:toggleAllDoorsOnPlayer", function(vehicleNetId)
    local vehicle = NetworkGetEntityFromNetworkId(vehicleNetId)
    if (DoesEntityExist(vehicle) and NetworkHasControlOfEntity(vehicle)) then
        ToggleAllDoorsOnVehicle(vehicle)
    end
end)

RegisterNetEvent("VI:toggleDoorOnPlayer")
AddEventHandler("VI:toggleDoorOnPlayer", function(vehicleNetId, door)
    local vehicle = NetworkGetEntityFromNetworkId(vehicleNetId)
    if (DoesEntityExist(vehicle) and NetworkHasControlOfEntity(vehicle)) then
        ToggleDoorOnVehicle(vehicle, door)
    end
end)

RegisterNetEvent("VI:toggleWindowOnPlayer")
AddEventHandler("VI:toggleWindowOnPlayer", function(vehicleNetId, window, down)
    local vehicle = NetworkGetEntityFromNetworkId(vehicleNetId)
    if (DoesEntityExist(vehicle) and NetworkHasControlOfEntity(vehicle)) then
        ToggleWindowOnVehicle(vehicle, window, down)
    end
end)


