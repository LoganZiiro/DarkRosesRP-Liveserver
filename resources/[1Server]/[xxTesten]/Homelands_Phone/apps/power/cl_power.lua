-- Handy an-/ausschalten (Client)
-- Ausgeschaltetes Handy: laesst sich nicht oeffnen, unterdrueckt Anrufe/
-- Benachrichtigungen (client/functions.lua nutzt IsPhonePoweredOn()) und ist
-- fuer die Polizei-Ortung nicht auffindbar (apps/tracking/sv_tracking.lua).
-- Einschalten: Oeffnen-Taste (Config.OpenKey) lange halten.
-- Ausschalten: Einstellungen -> System -> Ausschalten (Slide-to-Power-Off).

local cfg = Config.PowerSystem
local enabled = cfg ~= nil and cfg.enabled == true
local persistOff = enabled and cfg.persistOff ~= false

PhonePoweredOn = true

-- von client/functions.lua (OpenPhone/Notify) und apps/phone benutzt
function IsPhonePoweredOn()
  if not enabled then return true end
  return PhonePoweredOn
end

-- Erreichbarkeit = eingeschaltet UND Akku nicht leer. An den Server melden,
-- damit die Ortung (sv_tracking) den aktuellen Zustand kennt.
function PushPhoneReachability()
  local batteryEmpty = IsBatteryEmpty and IsBatteryEmpty()
  local reachable = IsPhonePoweredOn() and not batteryEmpty
  TriggerServerEvent("phone:reachability", reachable)
end

-- Erreichbarkeit beim Laden des Handys melden (auch wenn das Power-System aus
-- ist, damit die Ortung immer den aktuellen Akkuzustand kennt).
RegisterNetEvent("phone:loaded", function()
  Wait(500)
  PushPhoneReachability()
end)

if not enabled then return end

-- Persistierten Aus-Zustand laden (bleibt nach Relog/Neustart aus)
if persistOff and GetResourceKvpString("phonePowered") == "false" then
  PhonePoweredOn = false
end

-- Handy einschalten (Einschalt-Button auf dem schwarzen Power-Screen).
-- Das Handy ist an dieser Stelle bereits offen (OpenPhone hat es mit dem
-- Power-Screen herausgefahren), wir blenden nur den Power-Screen aus, spielen
-- die Boot-Animation und geben danach das normale Handy frei.
BOOT_DURATION = 2200 -- ms Boot-Animation

function PowerOnPhone()
  if IsPhonePoweredOn() then return end

  -- Leerer Akku -> Handy geht nicht an
  if IsBatteryEmpty and IsBatteryEmpty() then
    if ShowBatteryEmptyHint then ShowBatteryEmptyHint() end
    return
  end

  PhonePoweredOn = true
  if persistOff then SetResourceKvp("phonePowered", "true") end
  PushPhoneReachability()

  -- Schwarzen Power-Screen durch die Boot-Animation ersetzen
  SendNUIMessage({ type = "powerBoot", state = true })

  -- Falls das Handy (Edge-Case) nicht offen ist, herausfahren lassen
  if not Phone.Open then
    OpenPhone()
  end

  SetTimeout(BOOT_DURATION, function()
    SendNUIMessage({ type = "powerBoot", state = false })
  end)
end

-- Handy ausschalten (Slide-to-Power-Off in den Einstellungen)
function PowerOffPhone()
  if not IsPhonePoweredOn() then return end

  PhonePoweredOn = false
  if persistOff then SetResourceKvp("phonePowered", "false") end
  PushPhoneReachability()

  -- Kurz die Ausschalt-Optik im NUI stehen lassen, dann Handy wegstecken
  SetTimeout(650, function()
    ClosePhone(true)
  end)
end

-- Slide-to-Power-Off abgeschlossen (React -> hier)
RegisterNUICallback("power:off", function(_, cb)
  PowerOffPhone()
  cb({ ok = true })
end)

-- Einschalt-Button auf dem Power-Screen gedrueckt (React -> hier)
RegisterNUICallback("power:on", function(_, cb)
  PowerOnPhone()
  cb({ ok = true })
end)
