
function isPed()
 for k,v in pairs(Config.VehicleAnimations) do
     if GetEntityModel(PlayerPedId()) == GetHashKey(k) then
         return true
     end
 end
end

function isEnteringCar()
    return GetVehiclePedIsTryingToEnter(PlayerPedId()) ~= 0
end

-- RegisterCommand("testped", function(source, args, rawcommand)
--     -- Spawn a Rottweiler
--     spawn_LoadModel("a_c_rottweiler")
--     dog = CreatePed(28, GetHashKey("a_c_rottweiler"), GetEntityCoords(PlayerPedId()).x + 2, GetEntityCoords(PlayerPedId()).y, GetEntityCoords(PlayerPedId()).z, GetEntityHeading(PlayerPedId()), false, false)
    
--     -- Request animation dictionary
--     dict, anim = "creatures@rottweiler@in_vehicle@std_car", "get_in"
--     RequestAnimDict(dict)
--     while not HasAnimDictLoaded(dict) do
--         Wait(0)
--     end


--     -- Get the player's vehicle
--     local car = GetVehiclePedIsIn(PlayerPedId(), false)

--     -- Create and start the synchronized scene
--     -- open all car doors
--     for i = 0, 7 do
--         if DoesVehicleHaveDoor(car, i) then
--             SetVehicleDoorOpen(car, i, false, false)
--         end
--     end
--     Wait(1000)
--     ClearPedTasksImmediately(dog)
       
--     scene = CreateSynchronizedScene(0, 0, 2)

--     if scene ~= 0 then
       
--         -- Attach synchronized scene to the vehicle's passenger seat
--         AttachSynchronizedSceneToEntity(scene, car, GetEntityBoneIndexByName(car, "seat_pside_f"))

  
        
--         -- Task the Rottweiler to perform the synchronized scene
--         TaskSynchronizedScene(dog, scene, dict, anim, 1000, -8.0, 4, 0, 1000, 0)   
--         -- Start the synchronized scene
--         print(dict, anim)
--        TaskSynchronizedScene(dog, scene, dict, anim,  1000.0, -8.0, 4, 1, 1000.0, 0)
--         print("Synchronized scene created")
--     else
--         print("Failed to create synchronized scene")
--     end
   
-- end)

function inVehicleThread()
    CreateThread(function()
        while IsPedInAnyVehicle(PlayerPedId()) do
            Wait(0)
            if IsControlJustPressed(0, 49) then
                vehicle = GetVehiclePedIsIn(PlayerPedId(), true)
                ExitVehicle(PlayerPedId(), vehicle)
            end
        end
    end)
end

function getAnim(type)
    for k,v in pairs(Config.VehicleAnimations) do
        if GetEntityModel(PlayerPedId()) == GetHashKey(k) then
            return v[type].dict, v[type].anim
        end
    end
end

function ExitVehicle(ped, vehicle)
    -- same dict and anim but its get_out
    ClearPedTasksImmediately(ped)
    seat = 1

    SetVehicleDoorOpen(vehicle, seat, false, false)
    dict, anim = getAnim("out")
    RequestAnimDict(dict)
    while not HasAnimDictLoaded(dict) do
        Wait(0)
    end
  
 


    scene = CreateSynchronizedScene(0, 0, 2)
    if scene ~= 0 then
       
        AttachSynchronizedSceneToEntity(scene, vehicle, GetEntityBoneIndexByName(vehicle, bone))
 
        TaskSynchronizedScene(ped, scene, dict, anim, 1000, -8.0, 4, 0, 1000, 0)
       
        TaskSynchronizedScene(ped, scene, dict, anim, 1000.0, -8.0, 4, 1, 1000.0, 0)
    end

    SetVehicleDoorShut(vehicle, seat, true)
    Wait(2000)
    ClearPedTasks(ped)
end
function EnterVehicle(ped, vehicle)
    
inVehicleThread()

    seat = 1
    bone = "seat_pside_f"
ClearPedTasksImmediately(ped)


    
dict, anim = getAnim("in")
    RequestAnimDict(dict)
    while not HasAnimDictLoaded(dict) do
        Wait(0)
    end
    SetVehicleDoorOpen(vehicle, seat, false, false)

    bonecoods = GetWorldPositionOfEntityBone(vehicle, GetEntityBoneIndexByName(vehicle, bone))
    repeat Wait(0) until #(GetEntityCoords(ped) - bonecoods) < 1.5
    ClearPedTasksImmediately(ped)


    scene = CreateSynchronizedScene(0, 0, 2)
    if scene ~= 0 then
       
        AttachSynchronizedSceneToEntity(scene, vehicle, GetEntityBoneIndexByName(vehicle, bone))
 
        TaskSynchronizedScene(ped, scene, dict, anim, 1000, -8.0, 4, 0, 1000, 0)
       
        TaskSynchronizedScene(ped, scene, dict, anim, 1000.0, -8.0, 4, 1, 1000.0, 0)
    end
Wait(1500)
    TaskWarpPedIntoVehicle(ped, vehicle, 0)
    Wait(0)
    TaskPlayAnim(ped, dict, "sit", 8.0, 0, -1, 1, 0, 0, 0, 0)
    SetVehicleDoorShut(vehicle, seat, true)
    inVehicleThread()  
end



CreateThread(function()
    while true do
        Wait(time)
        
        if isPed()  then
            time = 0

            if isEnteringCar() then
                ClearPedTasks(PlayerPedId())
                vehicle = GetVehiclePedIsTryingToEnter(PlayerPedId())
                EnterVehicle(PlayerPedId(), vehicle)
            end
        else
            time = 1000
        end
    end
end)