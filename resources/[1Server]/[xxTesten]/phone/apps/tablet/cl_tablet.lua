-- Tablet: zweites Geraet auf Basis der Handy-UI. Nutzt dieselbe NUI, aber
-- mit groesserem Rahmen, eigenem Homescreen-Layout und ohne Telefonie-Apps
-- (Config.Tablet.excludedApps). Teilt sich Phone.Open mit dem Handy — es
-- kann immer nur ein Geraet gleichzeitig offen sein; ClosePhone() erkennt
-- ueber Phone.Device, welche Animation/Prop wieder weggeraeumt werden muss.

local TABLET_ANIM_DICT = 'amb@code_human_in_bus_passenger_idles@female@tablet@base'
local TABLET_ANIM = 'base'

local TabletModel = nil

-- Gleiche Tabelle wie in client/functions.lua (dort local) — fuer die
-- Wetter-Anzeige der UI beim Oeffnen
local tabletWeathers = {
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

local function IsTabletExcluded(appId)
  for _, id in ipairs((Config.Tablet and Config.Tablet.excludedApps) or {}) do
    if id == appId then return true end
  end
  return false
end

function AddTablet()
  RemoveTablet()

  local ped = PlayerPedId()
  local model = (Config.Tablet and Config.Tablet.model) or "prop_cs_tablet"

  RequestModel(model)
  while not HasModelLoaded(model) do
    Citizen.Wait(1)
  end

  TabletModel = CreateObject(model, 1.0, 1.0, 1.0, true, true, false)

  local bone = GetPedBoneIndex(ped, 60309)
  AttachEntityToEntity(TabletModel, ped, bone, 0.03, 0.002, -0.05, 10.0, 160.0, 0.0, true, false, false, false, 2, true)
end

function RemoveTablet()
  if TabletModel ~= nil then
    DeleteObject(TabletModel)
    TabletModel = nil
  end

  -- Reste aufraeumen (z.B. nach Resource-Restart), gleiches Muster wie RemovePhone
  local model = (Config.Tablet and Config.Tablet.model) or "prop_cs_tablet"
  local x, y, z = table.unpack(GetEntityCoords(PlayerPedId()))
  local closeObj = GetClosestObjectOfType(x, y, z, 1.0, GetHashKey(model), false)
  if closeObj ~= nil and closeObj ~= 0 then
    SetEntityAsMissionEntity(closeObj)
    DeleteObject(closeObj)
  end
end

function TabletAnimation(pullingOut)
  if pullingOut then
    LoadAnimDict(TABLET_ANIM_DICT, function()
      TaskPlayAnim(PlayerPedId(), TABLET_ANIM_DICT, TABLET_ANIM, 3.0, 3.0, -1, 49, 0, false, false, false)
      Wait(300)
      AddTablet()
    end)
  else
    StopAnimTask(PlayerPedId(), TABLET_ANIM_DICT, TABLET_ANIM, 1.0)
    RemoveTablet()
  end
end

function OpenTablet()
  if not Config.Tablet or not Config.Tablet.enabled then return end
  if not Phone.Loaded then return end
  if Phone.Locked then return end
  if PayphoneActive then return end
  if Phone.Open then return end
  if Phone.Timeout then return end
  if IsPauseMenuActive() then return end

  -- Account wird auf dem Handy eingerichtet — ohne Setup kein Tablet
  if not Phone.Setup or Phone.SetupNeeded then return end

  -- Waehrend eines Anrufs bleibt das Handy in der Hand
  if onCall or calling then return end

  if not Config.OpenPhoneWhilstDead then
    if IsEntityDead(PlayerPedId()) then
      return
    end
  end

  if Config.Tablet.requireItem then
    if Config.UsingESX or Config.UsingQB then
      local hasTablet = Phone.API.TriggerServerEvent('tablet:hasTablet')
      if not hasTablet then
        return
      end
    end
  end

  TabletAnimation(true)

  local weather = nil
  local weatherType1, weatherType2 = GetWeatherTypeTransition()
  for k, v in pairs(tabletWeathers) do
    if v == weatherType2 or v == weatherType1 then
      weather = tostring(k)
    end
  end

  SetNuiFocus(true, true)
  SetNuiFocusKeepInput(Config.WalkWhenOpen)

  -- Eigene Position/Groesse pro Geraet (KVP, siehe Einstellungen -> Position)
  local tabletPos = json.decode(GetResourceKvpString('tabletUiPosition') or '{"x":0,"y":0}')
  local tabletScale = tonumber(GetResourceKvpString('tabletUiScale')) or (Config.Tablet.defaultScale or 1.2)

  SendNUIMessage({
    type = "open",
    device = "tablet",
    weather = weather,
    setup = false,
    poweredOff = false,
    tabletUi = { position = tabletPos, scale = tabletScale },
    excludedApps = Config.Tablet.excludedApps
  })

  Phone.Open = true
  Phone.Device = "tablet"

  local installedApps = Phone.API.TriggerServerEvent('phone:getInstalledApps')
  local formattedApps = {}

  for k, v in pairs(Config.Apps) do
    if v.default and not IsTabletExcluded(v.id) then
      table.insert(formattedApps, v)
    end
  end

  for k, v in pairs(installedApps) do
    for k2, v2 in pairs(Config.Apps) do
      if v == v2.id and not IsTabletExcluded(v2.id) then
        table.insert(formattedApps, v2)
      end
    end
  end

  Phone.Apps = formattedApps
  setAppData(Phone.Apps)

  -- Gleiche Hooks wie beim Handy (Badges/Battery-Push/Job-Whitelist)
  TriggerEvent("phone:open")
  TriggerEvent("tablet:open")
  TriggerEvent('phone:checkWhitelistedApps')

  Wait(100)
  local dbSettings = LoadSettingsFromDatabase()
  if dbSettings then
    SendNUIMessage({
      type = 'settingsUpdated',
      settings = dbSettings,
      ringtones = Config.Ringtones
    })
  end
end

if Config.Tablet and Config.Tablet.enabled then
  RegisterCommand(Config.Tablet.command or "tablet", function()
    OpenTablet()
  end)

  RegisterKeyMapping(Config.Tablet.command or "tablet", "Tablet", "keyboard", Config.Tablet.openKey or "")
end

-- Tablet-Item benutzt (Server -> Client)
RegisterNetEvent("tablet:use", function()
  OpenTablet()
end)
