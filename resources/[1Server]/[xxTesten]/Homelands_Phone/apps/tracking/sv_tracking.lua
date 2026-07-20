-- Polizei-Ortungssystem (Server-Export)
-- Stellt exports['Homelands_Phone']:locatePhone(number) / :locatePlayer(src) bereit.
-- Gibt einen zufaellig versetzten Umkreis statt des exakten Standorts zurueck.
-- Ausgeschaltete Handys (oder leerer Akku) sind nicht auffindbar.
--
-- Verwendung siehe TRACKING_EXPORT_EXAMPLE.lua im Resource-Root.

if not Config.PoliceTracking or not Config.PoliceTracking.enabled then
  return
end

-- Erreichbarkeit pro Spieler (eingeschaltet UND Akku nicht leer). Wird vom
-- Client (apps/power/cl_power.lua) gepusht; der Export liest nur diesen Cache.
PhoneReachable = PhoneReachable or {}

-- Gecachte Zufalls-Offsets, damit schnelles Mehrfach-Abfragen nicht
-- trianguliert werden kann (der Mittelpunkt bleibt fuer refreshInterval stabil).
local TrackOffsets = {}

RegisterNetEvent("phone:reachability", function(reachable)
  PhoneReachable[source] = reachable and true or false
end)

AddEventHandler("playerDropped", function()
  PhoneReachable[source] = nil
  TrackOffsets[source] = nil
end)

-- Realkoordinaten des Spielers holen und um einen (zwischengespeicherten)
-- Zufalls-Offset versetzen, damit der Kreismittelpunkt nicht der echte Standort ist.
local function getObfuscatedPosition(src)
  local ped = GetPlayerPed(src)
  if not ped or ped == 0 then
    return nil
  end

  local coords = GetEntityCoords(ped)
  if not coords then
    return nil
  end

  local radius = Config.PoliceTracking.radius or 150.0
  local now = GetGameTimer()
  local cache = TrackOffsets[src]

  if not cache or now >= cache.expires then
    -- Offset gleichmaessig in einer Scheibe mit max. 0.55*radius -> Spieler ist
    -- immer deutlich innerhalb des angezeigten Kreises, aber nie im Zentrum.
    local angle = math.random() * math.pi * 2.0
    local dist = math.sqrt(math.random()) * radius * 0.55
    cache = {
      ox = math.cos(angle) * dist,
      oy = math.sin(angle) * dist,
      expires = now + ((Config.PoliceTracking.refreshInterval or 20) * 1000)
    }
    TrackOffsets[src] = cache
  end

  return {
    x = coords.x + cache.ox,
    y = coords.y + cache.oy,
    z = coords.z,
    radius = radius
  }
end

-- Gemeinsame Ergebnis-Erzeugung fuer beide Exports
local function buildResult(src, number)
  if not src then
    return { success = false, reason = "offline" }
  end

  -- Handy ausgeschaltet oder Akku leer -> nicht ortbar
  if not PhoneReachable[src] then
    return { success = false, reason = "phoneOff" }
  end

  local pos = getObfuscatedPosition(src)
  if not pos then
    return { success = false, reason = "offline" }
  end

  return {
    success = true,
    x = pos.x,
    y = pos.y,
    z = pos.z,
    radius = pos.radius,
    number = number
  }
end

-- Handy per Telefonnummer (aktive SIM) orten.
-- @param number  Telefonnummer des Zielhandys
-- @return table  { success=true, x, y, z, radius, number }
--                oder { success=false, reason="disabled"|"offline"|"phoneOff" }
exports('locatePhone', function(number)
  if not Config.PoliceTracking.enabled then
    return { success = false, reason = "disabled" }
  end
  if not number then
    return { success = false, reason = "offline" }
  end

  number = tostring(number)
  local src = GetPlayerFromPhone(number)
  return buildResult(src, number)
end)

-- Handy per Spieler-ID (source) orten.
-- @param src  Spieler-ID (source)
-- @return table  wie locatePhone
exports('locatePlayer', function(src)
  if not Config.PoliceTracking.enabled then
    return { success = false, reason = "disabled" }
  end

  src = tonumber(src)
  local phone = src and GetPlayerPhone(src) or nil
  return buildResult(src, phone and phone.number or nil)
end)

-- Schnellabfrage, ob ein Handy gerade ortbar (eingeschaltet + Akku) ist.
-- @param number  Telefonnummer
-- @return boolean
exports('isPhoneReachable', function(number)
  if not number then return false end
  local src = GetPlayerFromPhone(tostring(number))
  return src ~= nil and PhoneReachable[src] == true
end)
