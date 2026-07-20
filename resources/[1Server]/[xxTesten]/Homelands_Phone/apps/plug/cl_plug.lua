-- Plug - Client (geheime App, erreichbar ueber #06#)
-- Spawnt die NPC-Kunden lokal (jeder Client sieht die gleichen Kunden am
-- gleichen Spot) und haengt ox_target dran:
--   - "Verkaufen"  -> nur fuer den Dealer, dem der Auftrag gehoert
--   - "Befragen"   -> nur fuer Polizisten (Memory-Minispiel, web/src/components/PlugInterrogation.tsx)

local CFG = Config.Plug

if not CFG or not CFG.enabled then
  return
end

local worldPeds = {} -- orderId -> Sync-Daten vom Server { id, status, x, y, z, heading, model, owner }
local peds = {}      -- orderId -> gespawnte Entity
local wandering = {} -- orderId -> true (Kunde laeuft schon weg)
local interrogationActive = false

-- Helper ------------------------------------------------------------------------

local function isPolice()
  if not GetData then return false end
  local data = GetData()
  local job = data and data.job and data.job.name
  if not job then return false end
  for _, allowed in ipairs(CFG.police.jobs) do
    if allowed == job then return true end
  end
  return false
end

local function isMine(data)
  return data and data.owner == GetPlayerServerId(PlayerId())
end

-- Kunde laeuft weg und wird kurz danach entfernt
local function sendPedAway(orderId)
  local entity = peds[orderId]
  if not entity or wandering[orderId] then return end
  wandering[orderId] = true

  exports.ox_target:removeLocalEntity(entity)
  if DoesEntityExist(entity) then
    ClearPedTasks(entity)
    FreezeEntityPosition(entity, false)
    TaskWanderStandard(entity, 10.0, 10)
  end

  SetTimeout(20000, function()
    if peds[orderId] == entity then
      peds[orderId] = nil
      wandering[orderId] = nil
    end
    if DoesEntityExist(entity) then
      DeleteEntity(entity)
    end
  end)
end

local function deletePed(orderId)
  local entity = peds[orderId]
  if not entity then return end

  exports.ox_target:removeLocalEntity(entity)
  if DoesEntityExist(entity) then
    DeleteEntity(entity)
  end
  peds[orderId] = nil
  wandering[orderId] = nil
end

-- Verkauf ------------------------------------------------------------------------

local function sellToCustomer(orderId)
  local result = Phone.API.TriggerServerEvent("plug:sell", orderId)

  if result and result.ok then
    -- Uebergabe-Animation beim Spieler
    local ped = PlayerPedId()
    RequestAnimDict("mp_common")
    local tries = 0
    while not HasAnimDictLoaded("mp_common") and tries < 100 do
      Wait(10)
      tries = tries + 1
    end
    if HasAnimDictLoaded("mp_common") then
      TaskPlayAnim(ped, "mp_common", "givetake1_a", 8.0, -8.0, 1500, 48, 0, false, false, false)
    end

    SendNUIMessage({ type = "plug:refresh" })
  elseif result and result.error then
    ESX.ShowNotification(result.error)
  end
end

-- Polizei-Befragung ----------------------------------------------------------------

local function closeInterrogation()
  if not interrogationActive then return end
  interrogationActive = false
  SetNuiFocus(false, false)
  SetNuiFocusKeepInput(false)
end

local function startInterrogation(orderId)
  if interrogationActive then return end

  local result = Phone.API.TriggerServerEvent("plug:startInterrogation", orderId)
  if not result then return end
  if result.error then
    ESX.ShowNotification(result.error)
    return
  end

  local entity = peds[orderId]
  if entity and DoesEntityExist(entity) then
    TaskTurnPedToFaceEntity(entity, PlayerPedId(), 1500)
  end

  interrogationActive = true

  -- ox_target raeumt nach onSelect seinen eigenen NUI-Fokus auf,
  -- deshalb kurz warten und den Fokus danach selbst setzen
  Wait(150)
  SetNuiFocus(true, true)

  SendNUIMessage({
    type = "plug:interrogate",
    data = {
      orderId = orderId,
      pairs = result.pairs,
      timeSeconds = result.timeSeconds
    }
  })

  -- Game-Input blockieren, solange das Minispiel laeuft
  CreateThread(function()
    while interrogationActive do
      DisableAllControlActions(0)
      DisableAllControlActions(2)
      Wait(0)
    end
  end)
end

-- NPC-Spawning ---------------------------------------------------------------------

local function spawnPed(data)
  if peds[data.id] then return end

  local model = GetHashKey(data.model or CFG.ped.models[1])
  RequestModel(model)
  local tries = 0
  while not HasModelLoaded(model) and tries < 200 do
    Wait(10)
    tries = tries + 1
  end
  if not HasModelLoaded(model) then return end

  -- Nicht networked: jeder Client spawnt seinen eigenen, identischen Kunden
  local entity = CreatePed(4, model, data.x + 0.0, data.y + 0.0, data.z + 0.0, (data.heading or 0.0) + 0.0, false, false)
  SetModelAsNoLongerNeeded(model)
  if not DoesEntityExist(entity) then return end

  SetEntityHeading(entity, (data.heading or 0.0) + 0.0)
  SetEntityInvincible(entity, true)
  SetBlockingOfNonTemporaryEvents(entity, true)
  SetPedFleeAttributes(entity, 0, false)
  SetPedDiesWhenInjured(entity, false)
  FreezeEntityPosition(entity, true)
  TaskStartScenarioInPlace(entity, CFG.ped.scenario, 0, true)

  peds[data.id] = entity

  exports.ox_target:addLocalEntity(entity, {
    {
      name = ("plug_sell_%d"):format(data.id),
      icon = "fa-solid fa-hand-holding-dollar",
      label = "Verkaufen",
      distance = CFG.targetDistance,
      canInteract = function()
        local current = worldPeds[data.id]
        return current ~= nil and current.status == "active" and isMine(current)
      end,
      onSelect = function()
        CreateThread(function()
          sellToCustomer(data.id)
        end)
      end
    },
    {
      name = ("plug_interrogate_%d"):format(data.id),
      icon = "fa-solid fa-magnifying-glass",
      label = "Befragen",
      distance = CFG.targetDistance,
      canInteract = function()
        return worldPeds[data.id] ~= nil and not interrogationActive and isPolice()
      end,
      onSelect = function()
        CreateThread(function()
          startInterrogation(data.id)
        end)
      end
    }
  })
end

-- Server-Sync uebernehmen und Peds abgleichen
local function applySync(list)
  local incoming = {}
  for _, data in ipairs(list or {}) do
    incoming[data.id] = data
  end

  -- Verschwundene Kunden: verkauft -> weglaufen lassen, sonst sofort entfernen
  for orderId in pairs(worldPeds) do
    if not incoming[orderId] then
      local old = worldPeds[orderId]
      if old and old.status == "sold" then
        sendPedAway(orderId)
      else
        deletePed(orderId)
      end
    end
  end

  -- Frisch verkaufte Kunden laufen weg (bleiben aber noch befragbar,
  -- solange der Server sie in der Liste behaelt)
  for orderId, data in pairs(incoming) do
    local old = worldPeds[orderId]
    if old and old.status ~= "sold" and data.status == "sold" then
      local entity = peds[orderId]
      if entity and DoesEntityExist(entity) and not wandering[orderId] then
        ClearPedTasks(entity)
        FreezeEntityPosition(entity, false)
        TaskWanderStandard(entity, 10.0, 10)
      end
    end
  end

  worldPeds = incoming
end

RegisterNetEvent("plug:syncPeds", function(list)
  applySync(list)
end)

-- App aktualisieren, wenn sich am eigenen Auftrag etwas tut
RegisterNetEvent("plug:refresh", function()
  if Phone.Open then
    SendNUIMessage({ type = "plug:refresh" })
  end
end)

-- Spawn-Loop: Kunden nur in der Naehe in die Welt setzen
CreateThread(function()
  while true do
    local coords = GetEntityCoords(PlayerPedId())

    for orderId, data in pairs(worldPeds) do
      local dist = #(coords - vector3(data.x + 0.0, data.y + 0.0, data.z + 0.0))
      if dist < CFG.ped.spawnDistance then
        if not peds[orderId] then
          spawnPed(data)
        end
      elseif peds[orderId] and dist > CFG.ped.spawnDistance + 50.0 and not wandering[orderId] then
        deletePed(orderId)
      end
    end

    Wait(2000)
  end
end)

-- Beim Laden des Handys (Login) die Kunden abholen
RegisterNetEvent("phone:loaded", function()
  CreateThread(function()
    Wait(2000)
    local list = Phone.API.TriggerServerEvent("plug:getPeds")
    if type(list) == "table" then
      applySync(list)
    end
  end)
end)

-- Nach Resource-Restart (Spieler ist schon eingeloggt)
CreateThread(function()
  Wait(10000)
  local list = Phone.API.TriggerServerEvent("plug:getPeds")
  if type(list) == "table" then
    applySync(list)
  end
end)

AddEventHandler("onResourceStop", function(resource)
  if resource ~= GetCurrentResourceName() then return end
  for orderId in pairs(peds) do
    deletePed(orderId)
  end
end)

-- NUI-Callbacks ----------------------------------------------------------------------

-- App-Konfiguration direkt aus der Shared-Config
RegisterNUICallback("plug:getConfig", function(data, cb)
  local items = {}
  for _, item in ipairs(CFG.items) do
    items[#items + 1] = {
      label = item.label,
      price = item.price,
      minAmount = item.minAmount or 1,
      maxAmount = item.maxAmount or 1
    }
  end

  local levels = {}
  for _, level in ipairs(CFG.reputation.levels) do
    levels[#levels + 1] = { minRep = level.minRep, label = level.label }
  end

  cb({
    enabled = CFG.enabled,
    currency = CFG.currency,
    waitMinMinutes = CFG.waitMinMinutes,
    waitMaxMinutes = CFG.waitMaxMinutes,
    expireMinutes = CFG.expireMinutes,
    items = items,
    levels = levels
  })
end)

RegisterNUICallback("plug:getState", function(data, cb)
  cb(Phone.API.TriggerServerEvent("plug:getState"))
end)

RegisterNUICallback("plug:start", function(data, cb)
  cb(Phone.API.TriggerServerEvent("plug:start"))
end)

RegisterNUICallback("plug:stop", function(data, cb)
  cb(Phone.API.TriggerServerEvent("plug:stop"))
end)

-- GPS-Marker auf den Kunden-Standort setzen
RegisterNUICallback("plug:setWaypoint", function(data, cb)
  if data.x and data.y then
    SetNewWaypoint(data.x + 0.0, data.y + 0.0)
  end
  cb(true)
end)

-- Minispiel-Ergebnis der Befragung (Erfolg/Misserfolg) an den Server melden
RegisterNUICallback("plug:interrogationResult", function(data, cb)
  cb(Phone.API.TriggerServerEvent("plug:finishInterrogation", data.success == true))
end)

-- Befragungs-UI geschlossen -> Fokus freigeben
RegisterNUICallback("plug:interrogationClose", function(data, cb)
  closeInterrogation()
  cb("OK")
end)
