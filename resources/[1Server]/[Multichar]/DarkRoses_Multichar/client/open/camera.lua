function camera_CreateCameraForMultichar(characters)

  ESX.TriggerServerCallback("myMultichar:Getlocation", function(location2)
    selectedposition = location2
    if #characters ~= 0 then
      charid = 1
      id = 1



      location = Config.Locations[selectedposition or Config.DefaultLocation]

      coords = location.coords[charid]

      if location.ipl ~= nil then
        CreateThread(function()
          while true do
            if controls == false then
              Wait(0)
              location.ipl()
            else
              break
            end
          end
        end)
      end
      makeplayerreadyforcam()

      if characters[1].pedmode == nil or characters[1].pedmode == "" or characters[1].pedmode == " " or characters[1].pedmode == "none" then
        if characters[1].sex == "m" then
          spawn_LoadModel("mp_m_freemode_01")
          SetModelAsNoLongerNeeded("mp_m_freemode_01")
        else
          spawn_LoadModel("mp_f_freemode_01")
          SetModelAsNoLongerNeeded("mp_f_freemode_01")
        end
        if characters[1].skin ~= nil and coords.skin == nil then
          DebugPrint("setting skin")
                 if characters[1].sex == "m" or characters[1].skin.sex == 0 then
          spawn_LoadModel("mp_m_freemode_01")
        SetPlayerModel(PlayerId(), "mp_m_freemode_01")
        else
          spawn_LoadModel("mp_f_freemode_01")
        SetPlayerModel(PlayerId(), "mp_f_freemode_01")
        end
          TriggerEvent('skinchanger:loadSkin', characters[1].skin)
        elseif coords.skin ~= nil and characters[1].skin ~= nil then
          newskin = functions_mergeTables(characters[1].skin, coords.skin)
          TriggerEvent('skinchanger:loadSkin', newskin)
        else
          TriggerEvent('skinchanger:loadSkin', Config.DefaultSkin)
        end
   
        makeplayerreadyforcam()
      else
        DebugPrint(characters[1].pedmode)
        sex = characters[1].pedmode
        RequestModel(GetHashKey(sex))
        while not HasModelLoaded(GetHashKey(sex)) do
          Wait(1)
        end

        spawn_LoadModel(characters[1].pedmode)
        SetPlayerModel(PlayerPedId(), characters[1].pedmode)
        TriggerEvent("myMultichar:loadPedSkin", Config.DefaultSkin or characters[1].skin, characters[1].pedmode, characters[1].pedcomponents)
        SetModelAsNoLongerNeeded(characters[1].pedmode)
        if istable(characters[1].pedcomponents) then
          for k, v in pairs(characters[1].pedcomponents) do
            SetPedComponentVariation(PlayerPedId(), tonumber(k), tonumber(v[1]), tonumber(v[2]), 0)
          end
        else
          DebugPrint("no components found")
        SetPedDefaultComponentVariation(PlayerPedId())
        end
      end

      cam = CreateCamWithParams("DEFAULT_SCRIPTED_CAMERA", coords.camera[1], coords.camera[2], coords.camera[3],
        coords.camera[4], coords.camera[5], coords.camera[6], coords.camera[7], false, 0)
      SetCamActive(cam, true)

      RenderScriptCams(true, false, 1, true, true)
      ped = PlayerPedId()


      if coords.camera[6] == nil then
        PointCamAtEntity(PlayerPedId())
      end
      DebugPrint(characters[1].pedmode)
      SetEntityCoords(PlayerPedId(), coords.ped[1], coords.ped[2], coords.ped[3])
       SetPedAoBlobRendering(PlayerPedId(), false)
      SetEntityHeading(PlayerPedId(), coords.ped[4])
      SetEntityVisible(PlayerPedId(), true)
      if location.coords[charid].vehicle ~= nil then
        spawnmulticharvehicle(coords, charid)
      end
      if characters[1].pedmode ~= "player_zero" then
      WaitingForPlayerToBeLoaded(characters[1].pedmode)
      end
      DebugPrint(characters[1].pedmode)
    else
      controls = false
      DebugPrint("creating cam for new player..-")



      coords = Config.FirstRegisterCamera

      

      cam = CreateCamWithParams("DEFAULT_SCRIPTED_CAMERA", coords.camera[1], coords.camera[2], coords.camera[3],
        coords.camera[4], coords.camera[5], coords.camera[6], coords.camera[7], false, 0)
      SetCamActive(cam, true)
      RenderScriptCams(cam, false, 1, true, true)


    
      
      Config.Functions.openidentity()
      if ownidentity == false or ownidentity == nil then
        openfirstidentity()
      end
    end
    location = Config.Locations[Config.DefaultLocation]
    charid = 1
    camera_PlayAnimation(location.coords[charid])
  end)

  cameraloaded = true
end

function switchcam(charidd, characters)
  ESX.TriggerServerCallback("myMultichar:Getlocation", function(selectedposition)
    if not _G.counter then
      _G.counter = 1
    else
      _G.counter = (_G.counter % #Config.Locations[selectedposition].coords) + 1
    end

    coordss = Config.Locations[selectedposition].coords[charidd] or Config.Locations[selectedposition].coords
        [_G.counter]
    location = Config.Locations[selectedposition]

    if coordss.vehicle ~= nil then
      spawnmulticharvehicle(coordss, charidd)
    end
    cam = GetRenderingCam()

    newcam = CreateCamWithParams("DEFAULT_SCRIPTED_CAMERA", coordss.camera[1], coordss.camera[2], coordss.camera[3],
      coordss.camera[4], coordss.camera[5], coordss.camera[6], coordss.camera[7], false, 0)
     
    Config.Functions.onSwitching(cam, newcam)
    SetCamActiveWithInterp(newcam, cam, location.camTransitiontime or 900, true, true)
    RenderScriptCams(true, false, 1, true, true)
    if cam then
      DestroyCam(cam)
    end


    SetEntityCoords(PlayerPedId(), coordss.ped[1], coordss.ped[2], coordss.ped[3])
    SetEntityHeading(PlayerPedId(), coordss.ped[4])
    SetPedAoBlobRendering(PlayerPedId(), false)

    if characters[charidd].pedmode == nil or characters[charidd].pedmode == "" or characters[charidd].pedmode == " " or characters[charidd].pedmode == "none" then
      if characters[charidd].skin ~= nil and coords.skin == nil then
        DebugPrint(coords.skin)
        --print(characters[charidd].skin.sex, characters[charidd].sex)
        if characters[charidd].sex == "m" or characters[charidd].skin.sex == 0 then
          spawn_LoadModel("mp_m_freemode_01")
        SetPlayerModel(PlayerId(), "mp_m_freemode_01")
        else
          spawn_LoadModel("mp_f_freemode_01")
        SetPlayerModel(PlayerId(), "mp_f_freemode_01")
        end
        TriggerEvent('skinchanger:loadSkin', characters[charidd].skin)
      elseif coordss.skin == nil and characters[charidd].skin ~= nil then
        TriggerEvent('skinchanger:loadSkin', Config.DefaultSkin)
      elseif coords.skin and characters[charidd].skin then
        newskin = functions_mergeTables(characters[charidd].skin, coords.skin)
        TriggerEvent('skinchanger:loadSkin', newskin)
      end

  
      camera_PlayAnimation(coordss)
    else
      sex = characters[charidd].pedmode

      RequestModel(GetHashKey(sex))
      while not HasModelLoaded(GetHashKey(sex)) do
        Wait(1)
      end
      spawn_LoadModel(characters[charidd].pedmode)
      SetPlayerModel(PlayerId(), characters[charidd].pedmode)
      TriggerEvent("myMultichar:loadPedSkin", Config.DefaultSkin or characters[charidd].skin, characters[charidd].pedmode, characters[charidd].pedcomponents)
      if istable(characters[charidd].pedcomponents) then
         
          for k, v in pairs(characters[charidd].pedcomponents) do
            SetPedComponentVariation(PlayerPedId(), tonumber(k), tonumber(v[1]), tonumber(v[2]), 0)
          end
        else
          DebugPrint("no components found")
        SetPedDefaultComponentVariation(PlayerPedId())
        end
    end

    SetEntityCoords(PlayerPedId(), coordss.ped[1], coordss.ped[2], coordss.ped[3])
    SetEntityHeading(PlayerPedId(), coordss.ped[4])
    SetPedAoBlobRendering(PlayerPedId(), false)

    Wait(location.camTransitiontime or 900)
    camera_PlayAnimation(location.coords[charidd])
    newcam = CreateCamWithParams("DEFAULT_SCRIPTED_CAMERA", coordss.camera[1], coordss.camera[2], coordss.camera[3],
      coordss.camera[4], coordss.camera[5], coordss.camera[6], coordss.camera[7], false, 0)
    Config.Functions.onSwitching(cam, newcam)
    SetCamActiveWithInterp(newcam, cam, location.camTransitiontime or 900, true, true)
    Wait(location.camTransitiontime or 900)

    SetCamActive(newcam, true)
  end)

  return location.camTransitiontime or 900
end

function spawnmulticharvehicle(coords, charid)
  if camvehicle then
    DeleteEntity(camvehicle)
  end
  ESX.TriggerServerCallback('myMultichar:GetMulticharcar', function(vehicle)
    if vehicle == nil then
      DebugPrint(
        "vehicle is nil, please return to your server owner and  tell him that he setup the config wrong!")
    end
    if coords?.vehicle ~= nil then
      if vehicle ~= false then
        vehicleprops = json.decode(vehicle.vehicle)
        model2 = vehicleprops.model or coords.vehicle.model or Config.DefaultVehicleModel
        if Config.Functions.Isaboat(model2, vehicle) then
          model2 = Config.DefaultVehicleModel
        end

        local success, vehicleError = pcall(function()
          RequestModel(model2)
          while not HasModelLoaded(model2) do
            Wait(0)
          end
          oldvehicle = ESX.Game.GetVehiclesInArea(nil, 10)

          if next(oldvehicle) then
            DeleteEntity(oldvehicle[1])
          end

          camvehicle = CreateVehicle(model2, coords.vehicle.coords.x, coords.vehicle.coords.y, coords.vehicle.coords.z,
            coords.vehicle.coords.w, true, true)
          vehicleprops = json.decode(vehicle.vehicle)
          if camvehicle and vehicleprops then
            ESX.Game.SetVehicleProperties(camvehicle, vehicleprops)
          end
        end)
        if not success then
          DebugPrint('Error creating vehicle: ' .. vehicleError)
          DebugPrint('Model: ' .. model2)
          DebugPrint('Coords: ' .. json.encode(coords.vehicle.coords))
        end
      else
        model2 = coords.vehicle.model or Config.DefaultVehicleModel

        local success, vehicleError = pcall(function()
          model2 = GetHashKey(model2)
          RequestModel(model2)
          while not HasModelLoaded(model2) do
            Wait(0)
          end
          oldvehicle = ESX.Game.GetClosestVehicle(nil)

          if DoesEntityExist(oldvehicle) then
            DeleteEntity(oldvehicle)
          end
          camera_DeleteVehiclesInAreaWithModel(PlayerPedId(), model2, 10)
          camvehicle = CreateVehicle(model2, coords.vehicle.coords.x, coords.vehicle.coords.y, coords.vehicle.coords.z,
            coords.vehicle.coords.w, true, true)
        end)
        if not success then
          DebugPrint('Error creating vehicle: ' .. vehicleError)
          DebugPrint('Model: ' .. model2)
          DebugPrint('Coords: ' .. json.encode(coords.vehicle.coords))
        end
      end
    end
  end, charid)
end


function makeplayerreadyforcam()
  ped = PlayerPedId()
  --  ClearPedTasks(ped)
  
  SetPlayerInvincible(ped, true)
  FreezeEntityPosition(ped, true)
  SetPedAoBlobRendering(ped, false)
  controls = false
  if cam then
    DestroyCam(cam)
  end
  Config.Functions.onCamerastart()
end

function makeplayerunreadyforcam()
  ped = PlayerPedId()
  SetPlayerInvincible(ped, false)
  FreezeEntityPosition(ped, false)
  SetPedAoBlobRendering(ped, true)
  controls = true
  if cam then
    DestroyCam(cam)
  end
  Config.Functions.onCameraEnd()
end

CreateThread(function()
  while true do
    Wait(1)
    if controls == false then
      Config.Functions.whileincharselectthread()
    else
      Config.Functions.whilenotincharselectthread()
    end
  end
end)

function camera_CreateNewObject(handle, hash, pos)
  if DoesEntityExist(handle) then DeleteEntity(handle) end
  return CreateObject(hash, pos, false, false, false)
end

function camera_PlayAnimation(char)
  if GetEntityModel(PlayerPedId()) ~= GetHashKey("mp_m_freemode_01") or GetEntityModel(PlayerPedId()) ~= GetHashKey("mp_f_freemode_01") then
    return
  end
  if char == nil then return end
  if char.animation ~= nil then
    cam = newcam
    pid = PlayerPedId()
    RequestAnimDict(char.animation.dict)
    while (not HasAnimDictLoaded(char.animation.dict)) do Wait(0) end
    TaskPlayAnim(pid, char.animation.dict, char.animation.anim, 1.0, -1.0, 5000, 0, 1, true, true, true)
  end

  if char.scenario then
    TaskStartScenarioAtPosition(PlayerPedId(), char.scenario, char.ped.x - char.scenariooffsett.x,
      char.ped.y - char.scenariooffsett.x, char.ped.z - char.scenariooffsett.z, char.ped.w - char.scenariooffsett.h, 0,
      true, true)
  end

  if char.scenarioprop then
    club = CreateObject(GetHashKey(char.scenarioprop), char.ped.x - char.scenariooffsettp.x,
      char.ped.y - char.scenariooffsettp.x, char.ped.z - char.scenariooffsettp.z, true, true, true)
    AttachEntityToEntity(club, PlayerPedId(), GetPedBoneIndex(pid, 28422), 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, false, false,
      false, false, 2, true)
  end
end

function camera_DefaultSpawnSelectorCam(id)
  if camvehicle then
    DeleteEntity(camvehicle)
  end
  if Config.SpawnSelectorLocations[id] == nil then
    id = 1
  end
  if Config.SpawnSelectorLocations[id].camera[2] == nil then
    id = 1
  end




  if cam then
    DestroyCam(cam)
  end
  if newcams then
    oldcam = newcams
  else
    oldcam = GetRenderingCam()
  end


  newcams = CreateCamWithParams("DEFAULT_SCRIPTED_CAMERA", Config.SpawnSelectorLocations[id].camera[1],
    Config.SpawnSelectorLocations[id].camera[2], Config.SpawnSelectorLocations[id].camera[3],
    Config.SpawnSelectorLocations[id].camera[4], Config.SpawnSelectorLocations[id].camera[5],
    Config.SpawnSelectorLocations[id].camera[6], Config.SpawnSelectorLocations[id].camera[7], false, 0)
  SetCamActive(newcams, true)



  RenderScriptCams(true, false, 1, true, true)
  loadArea(Config.SpawnSelectorLocations[id].camera[1], Config.SpawnSelectorLocations[id].camera[2],
    Config.SpawnSelectorLocations[id].camera[3])
end

function camera_SpawnSelectionCamera(coords)
  if coords.x == nil or coords.y == nil or coords.z == nil then
    coords = Config.SpawnSelectorLocations[1].coords
  end
  makeplayerreadyforcam()
  ped = PlayerPedId()

  RequestCollisionAtCoord(coords.x, coords.y, coords.z)
  SetEntityCoords(ped, coords.x, coords.y, coords.z)

  SetEntityHeading(ped, coords.w or 200.0)
  newcamcam = CreateCamWithParams("DEFAULT_SCRIPTED_CAMERA", coords.x, coords.y, coords.z + 5, 0.0, 0.0, 0.0, 90.0, true,
    300.0)


  PointCamAtCoord(newcamcam, coords.x, coords.y, coords.z + 1)
  SetCamActive(newcamcam, true)
  RenderScriptCams(true, false, 1, true, true)
end

function camera_PlaySpawningCamera(pos)
  if Config.CameraType == "default" or Config.CameraType == nil then
    ped = PlayerPedId()
    ppos = GetEntityCoords(ped)
    cameracoords = GetGameplayCamCoord()
    fakecam = CreateCamWithParams(
      "DEFAULT_SCRIPTED_CAMERA",
      cameracoords.x,
      cameracoords.y,
      cameracoords.z,
      300.00,
      0.00,
      0.00,
      100.00,
      false,
      0
    )
    SetCamActive(fakecam, true)
    camaboveped = CreateCamWithParams("DEFAULT_SCRIPTED_CAMERA", ppos.x, ppos.y, pos.z + Config.CameraHeight, 0.0, 0.0,
      0.0, 90.0, false, 300.0)
    SetCamActiveWithInterp(camaboveped, fakecam, Config.CameraTransitionTimes[1] or 1000, true, true)
    PointCamAtCoord(camaboveped, pos.x, pos.y, pos.z)
    RenderScriptCams(true, false, Config.CameraTransitionTimes[1] or 1000, true, true)
    loadArea(pos.x, pos.y, pos.z)
    while not HasCollisionLoadedAroundEntity(PlayerPedId()) do
      Wait(0)
      DebugPrint("not loaded..")
    end
    SetEntityCoords(PlayerPedId(), pos.x, pos.y, functions_GetSafeZCoords(pos))
    SetEntityHeading(ped, pos.w or 200.0)
    FreezeEntityPosition(PlayerPedId(), false)
    Wait(Config.CameraTransitionTimes[1] or 1000)
    local camRight, camForward, camUp, camPosition = GetCamMatrix(camaboveped)
    distance = #(camPosition - vector3(pos.x, pos.y, pos.z + Config.CameraHeight))
    if distance > 50 then
      camabovespawn = CreateCamWithParams("DEFAULT_SCRIPTED_CAMERA", pos.x, pos.y, pos.z + Config.CameraHeight, 0.0, 0.0,
        0.0,
        90.0, true, 300.0)
      SetCamActiveWithInterp(camabovespawn, camaboveped, Config.CameraTransitionTimes[2] or 4000, true, true)
      PointCamAtCoord(camabovespawn, pos.x, pos.y, pos.z)
    else
      PointCamAtCoord(camaboveped, pos.x, pos.y, pos.z)
    end
    RenderScriptCams(true, false, Config.CameraTransitionTimes[2] or 4000, true, true)
    Wait(Config.CameraTransitionTimes[2] or 4000)
    PlaySoundFrontend(-1, "Zoom_Out", "DLC_HEIST_PLANNING_BOARD_SOUNDS", 1)
    RenderScriptCams(false, true, Config.CameraTransitionTimes[3] or 1000, true, true)
    PlaySoundFrontend(-1, "CAR_BIKE_WHOOSH", "MP_LOBBY_SOUNDS", 1)
    Wait(Config.CameraTransitionTimes[3] or 1000)
    ClearFocus()
    RenderScriptCams(false, false, 0, true, false)
    DestroyCam(cam, false)
  elseif Config.CameraType == "gtaonline" then
    if isnew == false then
      DestroyCam(cam, true)

      local ped = PlayerPedId()
      SwitchToMultiFirstpart(ped, 0, 1)
      SetEntityCoords(PlayerPedId(), pos.x, pos.y, functions_GetSafeZCoords(pos))
      SetEntityHeading(PlayerPedId(), pos.w or 200.0)
      SwitchToMultiSecondpart(ped)
      Wait(1500)
    else
      local ped = PlayerPedId()
      SwitchToMultiFirstpart(ped, 0, 1)
      Wait(1000)
      SwitchToMultiSecondpart(ped)
    end
  elseif Config.CameraType == "wakeup" then
    SetEntityCoords(PlayerPedId(), pos.x, pos.y, functions_GetSafeZCoords(pos))

    local dict = "anim@scripted@heist@ig25_beach@male@"
    RequestAnimDict(dict)
    repeat Wait(0) until HasAnimDictLoaded(dict)

    local playerPos = GetEntityCoords(PlayerPedId())
    local playerHead = GetEntityHeading(PlayerPedId())

    local scene = NetworkCreateSynchronisedScene(playerPos.x, playerPos.y, playerPos.z - 2, 0.0, 0.0, playerHead, 2,
      false,
      false, 8.0, 1000.0, 1.0)
    NetworkAddPedToSynchronisedScene(PlayerPedId(), scene, dict, "action", 1000.0, 8.0, 0, 0, 1000.0, 8192)
    NetworkAddSynchronisedSceneCamera(scene, dict, "action_camera")
    NetworkStartSynchronisedScene(scene)
    repeat
      Wait(0)
      DebugPrint(GetSynchronizedScenePhase(scene))
    until GetSynchronizedScenePhase(scene) >= 0.50
    ClearFocus()
    RenderScriptCams(false, false, 0, true, false)
    DestroyCam(cam, false)
  end
end

if Config.ExtraLoad then
  function loadArea(x, y, z)
    -- NewLoadSceneStart(x, y, z, 0, 0, 0, 50.0, 0)

    -- local sceneLoadTimer = GetGameTimer()
    -- while not IsNewLoadSceneLoaded() do
    --   if GetGameTimer() - sceneLoadTimer > 5000 then
    --     break
    --   end

    --   Wait(0)
    -- end

    -- NewLoadSceneStop()
    -- ClearFocus()
    -- if vector3(x, y, z) == GetEntityCoords(PlayerPedId()) or not IsEntityFocus(PlayerPedId()) then
    --   SetFocusEntity(PlayerPedId())
    -- else
    --   SetFocusPosAndVel(x, y, z, 0, 0, 0)
    -- end
  end
else
  function loadArea(x, y, z)
    ClearFocus()
    if vector3(x, y, z) == GetEntityCoords(PlayerPedId()) or not IsEntityFocus(PlayerPedId()) then
      SetFocusEntity(PlayerPedId())
    else
      SetFocusPosAndVel(x, y, z, 0, 0, 0)
    end
  end
end


function camera_DeleteVehiclesInAreaWithModel(ped, model2, maxDistance)
  local pedCoords = GetEntityCoords(ped, false)
  local vehicles = ESX.Game.GetVehiclesInArea(pedCoords, maxDistance)
  for _, vehicle in ipairs(vehicles) do
    ESX.Game.DeleteVehicle(vehicle)
  end
end

AddEventHandler('onResourceStop', function(resourceName)
  if (GetCurrentResourceName() == resourceName) then
    if Config.CameraType == "gtaonline" and GetPlayerSwitchState() == 5 then
      StopPlayerSwitch()
    end
  end
end)



