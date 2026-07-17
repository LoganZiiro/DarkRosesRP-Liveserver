local weathers = {
  BLIZZARD = 669657108,
  CLEAR = 916995460,
  CLEARING = 1840358669,
  CLOUDS = 821931868,
  EXTRASUNNY = -1750463879,
  FOGGY = -1368164796,
  HALLOWEEN = -921030142,
  NEUTRAL = -1530260698,
  OVERCAST = -1148613331,
  RAIN = 1420204096,
  SMOG = 282916021,
  SNOW = -273223690,
  SNOWLIGHT = 603685163,
  THUNDER = -1233681761,
  XMAS = -1429616491,
}

-- Handy waehrend eines Anrufs weggesteckt? (steuert den Lautsprecher-Modus)
PhoneCallStowed = false

function OpenPhone()
  if not Phone.Loaded then return end
  if Phone.Locked then return end
  if PayphoneActive then return end -- kein Handy, waehrend die Telefonzelle benutzt wird

  -- Handy ausgeschaltet -> Handy faehrt trotzdem heraus, zeigt aber nur den
  -- schwarzen Power-Screen mit Einschalt-Button (apps/power/cl_power.lua +
  -- web/src/components/PowerScreen.tsx). Bei leerem Akku bleibt es ganz aus.
  local poweredOff = (IsPhonePoweredOn ~= nil) and (not IsPhonePoweredOn()) or false

  -- Akku leer -> Handy laesst sich nicht oeffnen (apps/battery/cl_battery.lua)
  if IsBatteryEmpty and IsBatteryEmpty() then
    ShowBatteryEmptyHint()
    return
  end

  if not Phone.Setup then
    BootPhone()
    return
  end

  if Phone.Open then
    return
  end

  if Phone.Timeout then
    return
  end

  if not Phone.Loaded then
    return
  end

  if IsPauseMenuActive() then
    return
  end

  if not Config.OpenPhoneWhilstDead then
    if IsEntityDead(PlayerPedId()) then
      return
    end
  end

  if Config.RequireItem then
    if Config.UsingESX or Config.UsingQB then
      local hasPhone = Phone.API.TriggerServerEvent('phone:hasPhone')
      if not hasPhone then
        return
      end
    end
  end


  if not onCall and not calling then
    PhoneAnimation(true)
  elseif onCall then
    -- Handy waehrend eines Anrufs wieder in die Hand nehmen -> Lautsprecher aus
    UnstowPhoneDuringCall()
  end

  local weather = nil
  local weatherType1, weatherType2, percentWeather2 = GetWeatherTypeTransition()
  for k, v in pairs(weathers) do
    if v == weatherType2 or v == weatherType1 then
      weather = tostring(k)
    end
  end


  SetNuiFocus(true, true)
  SetNuiFocusKeepInput(Config.WalkWhenOpen)
  SendNUIMessage({
    type = "open",
    device = "phone",
    weather = weather,
    setup = Phone.SetupNeeded,
    poweredOff = poweredOff
  })
  Phone.Open = true
  Phone.Device = "phone"

  local installedApps = Phone.API.TriggerServerEvent('phone:getInstalledApps')
  local formattedApps = {}

  -- add default apps
  for k, v in pairs(Config.Apps) do
    if v.default then
      table.insert(formattedApps, v)
    end
  end

  -- add installed apps
  for k, v in pairs(installedApps) do
    for k2, v2 in pairs(Config.Apps) do
      if v == v2.id then
        table.insert(formattedApps, v2)
      end
    end
  end

  Phone.Apps = formattedApps
  setAppData(Phone.Apps)
  
  TriggerEvent("phone:open")
  TriggerEvent('phone:checkWhitelistedApps')
  
  -- Reload settings from database when phone is opened to ensure they're up to date
  Wait(100)
  local dbSettings = LoadSettingsFromDatabase()
  if dbSettings then
    print('[^4Phone Client^7] Sending settingsUpdated to NUI')
    SendNUIMessage({
      type = 'settingsUpdated',
      settings = dbSettings,
      ringtones = Config.Ringtones
    })
  else
    print('[^1Phone Client^7] dbSettings is nil, not sending to NUI!')
  end
end

function setAppData(apps)
  SendNUIMessage({
    type = "setApps",
    apps = Phone.Apps
  })
end

function ClosePhone(nui)
  if Config.WalkWhenOpen then
    SetNuiFocusKeepInput(false)
  end

  SetNuiFocus(false, false)

  if Phone.Open then
    if Phone.Device == "tablet" then
      -- Tablet wegstecken (eigene Animation + Prop, apps/tablet/cl_tablet.lua)
      TabletAnimation(false)
    elseif not onCall and not calling then
      PhoneAnimation(false)
    elseif onCall then
      -- Handy waehrend eines Anrufs wegstecken -> Lautsprecher an,
      -- damit Umstehende mithoeren und mitreden koennen
      StowPhoneDuringCall()
    end
  end

  Phone.Timeout = true
  SetTimeout(1000, function()
    Phone.Timeout = false
  end)

  Phone.Open = false
  Phone.Device = "phone"

  if nui then
    SendNUIMessage({
      type = "close"
    })
  end

  TriggerEvent("phone:closed")
end

function Notify(notification)
  if not Phone.Loaded then return end
  if not Phone.Setup then return end
  if IsBatteryEmpty and IsBatteryEmpty() then return end -- Akku leer -> Handy ist "aus"
  if IsPhonePoweredOn and not IsPhonePoweredOn() then return end -- Handy ausgeschaltet

  SendNUIMessage({
    type = "notify",
    notification = notification
  })
  TriggerEvent("phone:onNotify", notification)
end

function SetNotifications(app, amt)
  for k, v in pairs(Phone.Apps) do
    if v.id == app then
      v.notifications = amt
    end
  end
  setAppData(Phone.Apps)
end

function ResetSettings()
  DeleteResourceKvp("background")
  DeleteResourceKvp("brightness")
  DeleteResourceKvp("animations")
  DeleteResourceKvp("darkMode")
  DeleteResourceKvp("flightMode")
  DeleteResourceKvp("hideNumber")
  DeleteResourceKvp("notifications")
  DeleteResourceKvp("volume")
  DeleteResourceKvp("ringtone")
end

function BootPhone(loadedSettings)
  -- Use loaded settings if provided, otherwise get from KVP
  local settings = loadedSettings or GetSettings()

  SendNUIMessage({
    type = "boot",
    ringtones = Config.Ringtones,
    backgrounds = Config.DefaultBackgrounds,
    id = GetPlayerServerId(PlayerId()),
    settings = settings,
    locales = Locales,
    balance = Phone.Balance,
    balanceConfig = Config.BalanceSystem,
    battery = GetBatteryData and GetBatteryData() or nil,
    batteryConfig = Config.BatterySystem
  })

  SendNUIMessage({
    type = 'setImageProvider',
    ziplineServerURL = Config.ZiplineServerURL,
    ziplineApiToken = Config.ZiplineApiToken,
    ziplineFolderId = Config.ZiplineFolderId
  })

  Phone.API.TriggerServerEvent('phone:syncSettings', settings)
end

function PhoneAnimation(pullingOut)
  if pullingOut then
    if IsPedInAnyVehicle(PlayerPedId(), true) then
      LoadAnimDict('anim@cellphone@in_car@ps', function()
        TaskPlayAnim(PlayerPedId(), 'anim@cellphone@in_car@ps', 'cellphone_text_in', 3.0, -1, -1, 50, 0, false, false, false)
        Wait(400)
        AddPhone()
      end)
    else
      LoadAnimDict('cellphone@', function()
        TaskPlayAnim(PlayerPedId(), 'cellphone@', 'cellphone_text_in', 3.0, -1, -1, 50, 0, false, false, false)
        Wait(400)
        AddPhone()
      end)
    end
  else
    if IsPedInAnyVehicle(PlayerPedId(), true) then
      StopAnimTask(PlayerPedId(), 'anim@cellphone@in_car@ps', 'cellphone_text_in', 3.0)
      LoadAnimDict('anim@cellphone@in_car@ps', function()
        TaskPlayAnim(PlayerPedId(), 'anim@cellphone@in_car@ps', 'cellphone_text_out', 3.0, 3.0, 750, 50, 0, false, false, false)
        Wait(800)
        RemovePhone()
      end)
    else
      StopAnimTask(PlayerPedId(), 'cellphone@', 'cellphone_text_in', 3.0)
      LoadAnimDict('cellphone@', function()
        TaskPlayAnim(PlayerPedId(), 'cellphone@', 'cellphone_text_out', 3.0, 3.0, 750, 50, 0, false, false, false)
        Wait(400)
        RemovePhone()
      end)
    end
  end
end

-- Lautsprecher (Speaker) waehrend eines Anrufs an-/ausschalten und die
-- Call-UI synchron halten. Nutzt denselben Weg wie der Speaker-Button.
function SetCallSpeaker(on)
  if not onCall then return end

  Phone.API.TriggerServerEvent("phone:toggleSpeaker", onCall, on)

  -- Call-Fenster ueber den neuen Zustand informieren (Button-Optik)
  SendNUIMessage({
    type = "setSpeakerState",
    speaker = on
  })
end

-- Handy waehrend eines Anrufs wegstecken: Wegsteck-Animation abspielen,
-- Handy-Prop entfernen und den Lautsprecher aktivieren.
function StowPhoneDuringCall()
  if PhoneCallStowed then return end
  PhoneCallStowed = true

  if IsPedInAnyVehicle(PlayerPedId(), true) then
    StopAnimTask(PlayerPedId(), 'anim@cellphone@in_car@ps', 'cellphone_text_to_call', 3.0)
    LoadAnimDict('anim@cellphone@in_car@ps', function()
      TaskPlayAnim(PlayerPedId(), 'anim@cellphone@in_car@ps', 'cellphone_text_out', 3.0, 3.0, 750, 50, 0, false, false, false)
      Wait(800)
      RemovePhone()
    end)
  else
    StopAnimTask(PlayerPedId(), 'cellphone@', 'cellphone_text_to_call', 3.0)
    LoadAnimDict('cellphone@', function()
      TaskPlayAnim(PlayerPedId(), 'cellphone@', 'cellphone_text_out', 3.0, 3.0, 750, 50, 0, false, false, false)
      Wait(400)
      RemovePhone()
    end)
  end

  SetCallSpeaker(true)
end

-- Handy waehrend eines Anrufs wieder in die Hand nehmen: Handy-Prop
-- zurueckholen, Anruf-Animation abspielen und den Lautsprecher deaktivieren.
function UnstowPhoneDuringCall()
  if not PhoneCallStowed then return end
  PhoneCallStowed = false

  if not Phone.Model then
    AddPhone()
  end

  if IsPedInAnyVehicle(PlayerPedId(), true) then
    LoadAnimDict('anim@cellphone@in_car@ps', function()
      TaskPlayAnim(PlayerPedId(), 'anim@cellphone@in_car@ps', 'cellphone_text_to_call', 3.0, 1.0, -1, 50, 0, false, false, false)
    end)
  else
    LoadAnimDict('cellphone@', function()
      TaskPlayAnim(PlayerPedId(), 'cellphone@', 'cellphone_text_to_call', 3.0, 1.0, -1, 50, 0, false, false, false)
    end)
  end

  SetCallSpeaker(false)
end

function AddPhone()
  RemovePhone()

  local ped = PlayerPedId()

  RequestModel(Config.PhoneModel)
  while not HasModelLoaded(Config.PhoneModel) do
    Citizen.Wait(1)
  end

  Phone.Model = CreateObject(Config.PhoneModel, 1.0, 1.0, 1.0, 1, 1, 0)

  local bone = GetPedBoneIndex(ped, 28422)
  local isUnarmed = GetCurrentPedWeapon(ped, "WEAPON_UNARMED")

  if not isUnarmed then
    AttachEntityToEntity(Phone.Model, ped, bone, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1, 1, 0, 0, 2, 1)
  else
    SetCurrentPedWeapon(ped, "WEAPON_UNARMED", true)
    AttachEntityToEntity(Phone.Model, ped, bone, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1, 1, 0, 0, 2, 1)
  end
end

function RemovePhone()
  local x, y, z = table.unpack(GetEntityCoords(PlayerPedId()))
  local closeObj = GetClosestObjectOfType(x, y, z, 1.0, GetHashKey(Config.PhoneModel), false)
  SetEntityAsMissionEntity(closeObj)
  DeleteObject(closeObj)

  if Phone.Model ~= nil then
    DeleteObject(Phone.Model)
    Phone.Model = nil
  end
end

function LoadAnimDict(dict, cb)
  RequestAnimDict(dict)
  while not HasAnimDictLoaded(dict) do
    Wait(1)
  end
  cb()
end

local function asBoolean(value, default)
  if value == nil then return default end

  local valueType = type(value)

  if valueType == "boolean" then
    return value
  elseif valueType == "number" then
    return value ~= 0
  elseif valueType == "string" then
    local lowered = value:lower()
    if lowered == "true" or lowered == "1" then
      return true
    elseif lowered == "false" or lowered == "0" then
      return false
    end
  end

  return default
end

function GetSettings()
  local settings = {
    background = GetResourceKvpString('background') or './backgrounds/default.jpg',
    hideNumber = asBoolean(GetResourceKvpString('hideNumber'), false),
    flightMode = asBoolean(GetResourceKvpString('flightMode'), false),
    darkMode = asBoolean(GetResourceKvpString('darkMode'), true),
    animations = asBoolean(GetResourceKvpString('animations'), true),
    brightness = tonumber(GetResourceKvpString('brightness')) or 100,
    notifications = asBoolean(GetResourceKvpString('notifications'), true),
    volume = tonumber(GetResourceKvpString('volume')) or 15,
    ringtone = GetResourceKvpString('ringtone') or "default",
    twitterMentions = asBoolean(GetResourceKvpString('twitterMentions'), true),
    uiPosition = json.decode(GetResourceKvpString('uiPosition') or '{"x":0,"y":0}'),
    uiScale = tonumber(GetResourceKvpString('uiScale')) or 1.0
  }

  return settings
end

function LoadSettingsFromDatabase()
  local dbSettings = Phone.API.TriggerServerEvent("settings:getSettings")
  if dbSettings then
    print('[^4Phone Client^7] Received settings from server:')
    print('  Dark Mode: ' .. tostring(dbSettings.darkMode) .. ' (type: ' .. type(dbSettings.darkMode) .. ')')
    print('  Animations: ' .. tostring(dbSettings.animations) .. ' (type: ' .. type(dbSettings.animations) .. ')')
    print('  Brightness: ' .. tostring(dbSettings.brightness))
    print('  Notifications: ' .. tostring(dbSettings.notifications) .. ' (type: ' .. type(dbSettings.notifications) .. ')')
    print('  Volume: ' .. tostring(dbSettings.volume))
    print('  Hide Number: ' .. tostring(dbSettings.hideNumber) .. ' (type: ' .. type(dbSettings.hideNumber) .. ')')
    print('  Flight Mode: ' .. tostring(dbSettings.flightMode) .. ' (type: ' .. type(dbSettings.flightMode) .. ')')
    
    -- Update KVP with database values
    SetResourceKvp('background', dbSettings.background or './backgrounds/default.jpg')
    SetResourceKvp('darkMode', tostring(asBoolean(dbSettings.darkMode, true)))
    SetResourceKvp('animations', tostring(asBoolean(dbSettings.animations, true)))
    SetResourceKvp('brightness', tostring(dbSettings.brightness or 100))
    SetResourceKvp('notifications', tostring(asBoolean(dbSettings.notifications, true)))
    SetResourceKvp('volume', tostring(dbSettings.volume or 15))
    SetResourceKvp('ringtone', dbSettings.ringtone or 'default')
    SetResourceKvp('hideNumber', tostring(asBoolean(dbSettings.hideNumber, false)))
    SetResourceKvp('flightMode', tostring(asBoolean(dbSettings.flightMode, false)))
    SetResourceKvp('twitterMentions', tostring(asBoolean(dbSettings.twitterMentions, true)))
    SetResourceKvp('uiPosition', json.encode(dbSettings.uiPosition or {x = 0, y = 0}))
    SetResourceKvp('uiScale', tostring(tonumber(dbSettings.uiScale) or 1.0))
    
    return dbSettings
  end
  print('[^1Phone Client^7] Failed to load settings from database!')
  return nil
end

function Reset()
  Phone.Open = false
  Phone.Device = "phone"
  Phone.Loaded = false
  Phone.Setup = false
  Phone.SetupNeeded = true
  Phone.Model = nil
  Phone.Timeout = false
  Phone.Apps = {}
  Phone.Data = {}

  SendNUIMessage({
    type = 'lock'
  })
end

function SpamLock()
  Phone.SpamLock = true
  SetTimeout(1000, function()
    Phone.SpamLock = false
  end)
end

function LockPhone(toggle)
  Phone.Locked = toggle
  ClosePhone(true)
end

exports("lockPhone", LockPhone);

function SendReactMessage(type, data)
  SendNUIMessage({
    type = type,
    data = data
  })
end

