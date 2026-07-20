-- Batterie-System (Client)
-- Der Akku entlaedt sich ueber Spielzeit (Stand wird per KVP gespeichert).
-- Bei 0% laesst sich das Handy nicht mehr oeffnen und Benachrichtigungen/Anrufe
-- werden unterdrueckt (client/functions.lua nutzt IsBatteryEmpty()).
-- Aufladen: Ladeitem benutzen (sv_battery.lua) oder im Fahrzeug ueber das
-- Ladesymbol in der Statusleiste.

local cfg = Config.BatterySystem
local enabled = cfg ~= nil and cfg.enabled == true

BatteryLevel = 100.0
BatteryCharging = false
local canCharge = false
local lowWarned = false

-- wird von client/functions.lua benutzt (OpenPhone/Notify)
function IsBatteryEmpty()
  return enabled and BatteryLevel <= 0
end

-- Batterie-Daten fuer die NUI (Boot + Updates)
function GetBatteryData()
  if not enabled then return nil end
  return {
    level = math.floor(BatteryLevel + 0.5),
    charging = BatteryCharging,
    canCharge = canCharge
  }
end

-- GTA-Benachrichtigung (ueber der Minimap) - unabhaengig vom Handy-UI sichtbar
local function gtaNotify(text)
  BeginTextCommandThefeedPost("STRING")
  AddTextComponentSubstringPlayerName(text)
  EndTextCommandThefeedPostTicker(false, false)
end

-- Hinweis, wenn das Handy wegen leerem Akku nicht geoeffnet werden kann
function ShowBatteryEmptyHint()
  gtaNotify(Locales.batteryEmpty or "Der Handy-Akku ist leer")
end

if not enabled then return end

-- Gespeicherten Akkustand laden
local stored = tonumber(GetResourceKvpString("batteryLevel") or "")
if stored then
  BatteryLevel = math.min(100.0, math.max(0.0, stored))
end
lowWarned = BatteryLevel <= (cfg.lowBatteryNotifyAt or 0)

local function pushBattery()
  SendReactMessage("updateBattery", GetBatteryData())
end

local function setLevel(level)
  local old = BatteryLevel
  BatteryLevel = math.min(100.0, math.max(0.0, level))

  if math.floor(BatteryLevel) ~= math.floor(old) then
    SetResourceKvp("batteryLevel", tostring(BatteryLevel))
  end

  -- Akku voll -> Laden beenden
  if BatteryCharging and BatteryLevel >= 100.0 then
    BatteryCharging = false
  end

  -- einmalige Warnung bei niedrigem Akkustand
  local warnAt = cfg.lowBatteryNotifyAt or 0
  if warnAt > 0 then
    if BatteryLevel > warnAt then
      lowWarned = false
    elseif not lowWarned and old > warnAt then
      lowWarned = true
      Notify({
        app = "settings",
        title = Locales.batteryTitle or "Akku",
        content = string.format(Locales.batteryLow or "Der Handy-Akku ist fast leer (%s%%)", math.floor(BatteryLevel + 0.5)),
        sound = "notify.mp3"
      })
    end
  end

  -- Akku leer -> Handy zwangsweise schliessen
  if BatteryLevel <= 0 and old > 0 then
    gtaNotify(Locales.batteryEmpty or "Der Handy-Akku ist leer")
    if Phone.Open then
      ClosePhone(true)
    end
  end

  -- Erreichbarkeit (Ortung) aktualisieren, wenn sich der Leer-Zustand aendert
  if (old <= 0) ~= (BatteryLevel <= 0) and PushPhoneReachability then
    PushPhoneReachability()
  end

  if math.floor(BatteryLevel + 0.5) ~= math.floor(old + 0.5) then
    pushBattery()
  end
end

-- Haupt-Thread: entlaedt bzw. laedt den Akku (1 Tick = 1 Sekunde)
CreateThread(function()
  local TICK = 1000

  while true do
    Wait(TICK)

    local minutes = TICK / 60000
    local vehicleCfg = cfg.vehicleCharging or {}
    local inVehicle = IsPedInAnyVehicle(PlayerPedId(), false)
    local newCanCharge = vehicleCfg.enabled == true and inVehicle

    -- Fahrzeug verlassen -> Laden stoppt
    if BatteryCharging and not inVehicle then
      BatteryCharging = false
      pushBattery()
    end

    if newCanCharge ~= canCharge then
      canCharge = newCanCharge
      pushBattery()
    end

    if BatteryCharging then
      setLevel(BatteryLevel + (vehicleCfg.percentPerMinute or 20.0) * minutes)
    elseif BatteryLevel > 0 then
      local perMinute = 100.0 / math.max(1, cfg.fullBatteryMinutes or 600)
      -- Offenes Tablet zieht nicht am Handy-Akku
      local mult = (Phone.Open and Phone.Device ~= "tablet") and (cfg.openDrainMultiplier or 1.0) or 1.0
      setLevel(BatteryLevel - perMinute * minutes * mult)
    end
  end
end)

-- Beim Oeffnen des Handys sofort den aktuellen Stand an die UI schicken
AddEventHandler("phone:open", function()
  local vehicleCfg = cfg.vehicleCharging or {}
  canCharge = vehicleCfg.enabled == true and IsPedInAnyVehicle(PlayerPedId(), false)
  pushBattery()
end)

-- Ladesymbol in der Statusleiste angeklickt (nur im Fahrzeug moeglich)
RegisterNUICallback("battery:toggleCharging", function(data, cb)
  if not canCharge then
    cb({ charging = false })
    return
  end

  BatteryCharging = not BatteryCharging and BatteryLevel < 100.0
  pushBattery()
  cb({ charging = BatteryCharging })
end)

-- Ladeitem benutzt (Server): erst Akkustand pruefen, dann Item serverseitig
-- entfernen lassen und aufladen
RegisterNetEvent("phone:useChargeItem", function(itemName)
  if BatteryLevel >= 100.0 then
    gtaNotify(Locales.batteryAlreadyFull or "Der Akku ist bereits voll")
    return
  end

  local percent = Phone.API.TriggerServerEvent("battery:useChargeItem", itemName)
  if not percent then
    gtaNotify(Locales.batteryChargeItemGone or "Ladeitem nicht mehr im Inventar")
    return
  end

  setLevel(BatteryLevel + percent)
  gtaNotify(string.format(Locales.batteryCharged or "Akku um %s%% aufgeladen", percent))
end)
