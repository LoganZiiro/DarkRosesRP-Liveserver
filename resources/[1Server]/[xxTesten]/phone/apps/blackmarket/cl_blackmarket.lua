-- Schwarzmarkt - Client (geheime App, erreichbar ueber #06#)
-- Spawnt fuer abholbereite Bestellungen eine grosse Kiste am Drop-Punkt
-- (nur fuer den Besteller sichtbar) und haengt ox_target dran.

local CFG = Config.Blackmarket

-- Kisten-Verwaltung -------------------------------------------------------------

local crates = {} -- orderId -> Entity

local function deleteCrate(orderId)
  local entity = crates[orderId]
  if not entity then return end

  exports.ox_target:removeLocalEntity(entity)
  if DoesEntityExist(entity) then
    DeleteEntity(entity)
  end
  crates[orderId] = nil
end

local function collectDrop(orderId)
  local result = Phone.API.TriggerServerEvent("blackmarket:collect", orderId)

  if result and result.ok then
    deleteCrate(orderId)
    SendNUIMessage({ type = "blackmarket:refresh" })
  elseif result and result.error then
    ESX.ShowNotification(result.error)
  end
end

local function spawnCrate(drop)
  if crates[drop.id] then return end

  local model = GetHashKey(CFG.crateModel)
  RequestModel(model)
  local tries = 0
  while not HasModelLoaded(model) and tries < 200 do
    Wait(10)
    tries = tries + 1
  end
  if not HasModelLoaded(model) then return end

  -- Nicht networked: nur der Besteller sieht seine Kiste
  local entity = CreateObjectNoOffset(model, drop.x + 0.0, drop.y + 0.0, drop.z + 0.0, false, false, false)
  SetEntityHeading(entity, (drop.heading or 0.0) + 0.0)
  PlaceObjectOnGroundProperly(entity)
  FreezeEntityPosition(entity, true)
  SetModelAsNoLongerNeeded(model)

  crates[drop.id] = entity

  exports.ox_target:addLocalEntity(entity, {
    {
      name = ("blackmarket_crate_%d"):format(drop.id),
      icon = "fa-solid fa-box-open",
      label = "Kiste öffnen",
      distance = CFG.targetDistance,
      onSelect = function()
        CreateThread(function()
          collectDrop(drop.id)
        end)
      end
    }
  })
end

-- Holt alle abholbereiten Drops vom Server und gleicht die Kisten ab
local function refreshDrops()
  if not CFG.enabled then return end

  local drops = Phone.API.TriggerServerEvent("blackmarket:getDrops")
  if type(drops) ~= "table" then return end

  local keep = {}
  for _, drop in ipairs(drops) do
    keep[drop.id] = true
    spawnCrate(drop)
  end

  for orderId in pairs(crates) do
    if not keep[orderId] then
      deleteCrate(orderId)
    end
  end
end

-- Server-Push: Bestellung wurde abholbereit
RegisterNetEvent("blackmarket:refreshDrops", function()
  CreateThread(function()
    refreshDrops()
    if Phone.Open then
      SendNUIMessage({ type = "blackmarket:refresh" })
    end
  end)
end)

-- Beim Laden des Handys (Login) die Kisten aufbauen
RegisterNetEvent("phone:loaded", function()
  CreateThread(function()
    Wait(2000)
    refreshDrops()
  end)
end)

-- Nach Resource-Restart (Spieler ist schon eingeloggt)
CreateThread(function()
  Wait(10000)
  refreshDrops()
end)

AddEventHandler("onResourceStop", function(resource)
  if resource ~= GetCurrentResourceName() then return end
  for orderId in pairs(crates) do
    deleteCrate(orderId)
  end
end)

-- NUI-Callbacks -------------------------------------------------------------------

-- App-Konfiguration direkt aus der Shared-Config
RegisterNUICallback("blackmarket:getConfig", function(data, cb)
  cb({
    enabled = CFG.enabled,
    categories = CFG.categories,
    items = CFG.items,
    coinSymbol = Config.CryptoWallet.coinSymbol,
    deliveryMinMinutes = CFG.deliveryMinMinutes,
    deliveryMaxMinutes = CFG.deliveryMaxMinutes
  })
end)

RegisterNUICallback("blackmarket:getOrders", function(data, cb)
  cb(Phone.API.TriggerServerEvent("blackmarket:getOrders"))
end)

RegisterNUICallback("blackmarket:order", function(data, cb)
  cb(Phone.API.TriggerServerEvent("blackmarket:order", data.item, data.amount))
end)

-- GPS-Marker auf den Drop-Punkt setzen
RegisterNUICallback("blackmarket:setWaypoint", function(data, cb)
  if data.x and data.y then
    SetNewWaypoint(data.x + 0.0, data.y + 0.0)
  end
  cb(true)
end)
