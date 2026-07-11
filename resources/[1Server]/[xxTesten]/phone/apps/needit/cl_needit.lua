-- Need it ? - Kleinanzeigen App - Client
-- Handelspunkte (Blip + Marker), Fahrzeug-Erkennung, NUI-Bruecke zur App

local CFG = Config.NeedIt

-- Handelspunkte ---------------------------------------------------------------

-- Index des Handelspunkts, an dem der Spieler steht (oder nil)
local function getNearPointIndex()
  local coords = GetEntityCoords(PlayerPedId())
  for index, point in ipairs(CFG.points) do
    if #(coords - point.coords) <= CFG.radius then
      return index
    end
  end
  return nil
end

-- Blips
CreateThread(function()
  if not CFG.enabled or not CFG.blip.enabled then return end

  for _, point in ipairs(CFG.points) do
    local blip = AddBlipForCoord(point.coords.x, point.coords.y, point.coords.z)
    SetBlipSprite(blip, CFG.blip.sprite)
    SetBlipColour(blip, CFG.blip.color)
    SetBlipScale(blip, CFG.blip.scale)
    SetBlipAsShortRange(blip, true)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString(CFG.blip.label)
    EndTextCommandSetBlipName(blip)
  end
end)

-- Marker
CreateThread(function()
  if not CFG.enabled or not CFG.marker.enabled then return end

  while true do
    local sleep = 1000
    local coords = GetEntityCoords(PlayerPedId())

    for _, point in ipairs(CFG.points) do
      local distance = #(coords - point.coords)
      if distance <= CFG.marker.drawDistance then
        sleep = 0
        DrawMarker(CFG.marker.type,
          point.coords.x, point.coords.y, point.coords.z - 0.98,
          0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
          CFG.marker.size.x, CFG.marker.size.y, CFG.marker.size.z,
          CFG.marker.color.r, CFG.marker.color.g, CFG.marker.color.b, CFG.marker.color.a,
          false, true, 2, false, nil, nil, false)
      end
    end

    Wait(sleep)
  end
end)

-- Fahrzeug-Erkennung ----------------------------------------------------------

-- Fahrzeug, in dem der Spieler sitzt oder das direkt daneben steht
local function getNearbyVehicle()
  local ped = PlayerPedId()
  local vehicle = GetVehiclePedIsIn(ped, false)

  if vehicle == 0 then
    local coords = GetEntityCoords(ped)
    vehicle = ESX.Game.GetClosestVehicle(coords)
    if vehicle == 0 or not DoesEntityExist(vehicle) then return nil end
    if #(coords - GetEntityCoords(vehicle)) > 8.0 then return nil end
  end

  return vehicle
end

local function getVehicleInfo(vehicle)
  local model = GetEntityModel(vehicle)
  local displayName = GetDisplayNameFromVehicleModel(model)
  local label = GetLabelText(displayName)
  if label == "NULL" or label == nil then label = displayName end

  return {
    plate = GetVehicleNumberPlateText(vehicle),
    model = model,
    label = label
  }
end

-- Fahrzeug entfernen (AdvancedParking-sicher, damit es nicht respawnt)
local function removeVehicle(vehicle)
  if not vehicle or not DoesEntityExist(vehicle) then return end

  local ok = pcall(function()
    exports["AdvancedParking"]:DeleteVehicle(vehicle)
  end)

  if not ok then
    SetEntityAsMissionEntity(vehicle, true, true)
    DeleteVehicle(vehicle)
  end
end

-- Fahrzeug bei Abholung spawnen
local function spawnVehicle(vehicleData, spawn)
  local props = vehicleData.props
  local model = (props and props.model) or vehicleData.model
  if not model then return end

  local spawnCoords = vector3(spawn.x, spawn.y, spawn.z)

  ESX.Game.SpawnVehicle(model, spawnCoords, spawn.w, function(vehicle)
    if props then
      ESX.Game.SetVehicleProperties(vehicle, props)
    end
    if vehicleData.plate then
      SetVehicleNumberPlateText(vehicle, vehicleData.plate)
    end
    SetVehicleOnGroundProperly(vehicle)
  end)
end

-- NUI-Callbacks ---------------------------------------------------------------

-- Status fuer die App: am Punkt? Fahrzeug in der Naehe?
RegisterNUICallback("needit:getStatus", function(data, cb)
  local pointIndex = getNearPointIndex()
  local vehicleInfo = nil

  if pointIndex then
    local vehicle = getNearbyVehicle()
    if vehicle then
      vehicleInfo = getVehicleInfo(vehicle)
    end
  end

  cb({
    nearPoint = pointIndex ~= nil,
    pointLabel = pointIndex and CFG.points[pointIndex].label or nil,
    vehicle = vehicleInfo
  })
end)

-- App-Konfiguration (Kategorien etc.) direkt aus der Shared-Config
RegisterNUICallback("needit:getConfig", function(data, cb)
  cb({
    categories = CFG.categories,
    saleFeePercent = CFG.saleFeePercent,
    minPrice = CFG.minPrice,
    maxPrice = CFG.maxPrice,
    maxItemsPerListing = CFG.maxItemsPerListing,
    auctionDurations = CFG.auction.durations,
    minRaise = CFG.auction.minRaise,
    points = (function()
      local labels = {}
      for _, point in ipairs(CFG.points) do
        labels[#labels + 1] = point.label
      end
      return labels
    end)()
  })
end)

RegisterNUICallback("needit:getListings", function(data, cb)
  cb(Phone.API.TriggerServerEvent("needit:getListings", data))
end)

RegisterNUICallback("needit:getListing", function(data, cb)
  cb(Phone.API.TriggerServerEvent("needit:getListing", data.id))
end)

RegisterNUICallback("needit:getInventory", function(data, cb)
  cb(Phone.API.TriggerServerEvent("needit:getInventory"))
end)

RegisterNUICallback("needit:createListing", function(data, cb)
  -- Fahrzeugverkauf: Fahrzeugdaten + Props clientseitig einsammeln
  local vehicleEntity = nil
  if data.sellVehicle then
    if not getNearPointIndex() then
      cb({ error = "Du musst an einem Need it ? Handelspunkt stehen." })
      return
    end

    vehicleEntity = getNearbyVehicle()
    if not vehicleEntity then
      cb({ error = "Kein Fahrzeug in der Nähe gefunden." })
      return
    end

    local info = getVehicleInfo(vehicleEntity)
    local props = ESX.Game.GetVehicleProperties(vehicleEntity)
    data.vehicle = {
      plate = info.plate,
      model = info.model,
      label = info.label,
      props = props
    }
  end

  local result = Phone.API.TriggerServerEvent("needit:createListing", data)

  -- Server hat das Fahrzeug uebernommen -> Entity aus der Welt entfernen
  if result and result.ok and result.deleteVehicle and vehicleEntity then
    removeVehicle(vehicleEntity)
  end

  cb(result)
end)

RegisterNUICallback("needit:cancelListing", function(data, cb)
  cb(Phone.API.TriggerServerEvent("needit:cancelListing", data.id))
end)

RegisterNUICallback("needit:buyNow", function(data, cb)
  cb(Phone.API.TriggerServerEvent("needit:buyNow", data.id))
end)

RegisterNUICallback("needit:makeOffer", function(data, cb)
  cb(Phone.API.TriggerServerEvent("needit:makeOffer", data.id, data.amount, data.text))
end)

RegisterNUICallback("needit:respondOffer", function(data, cb)
  cb(Phone.API.TriggerServerEvent("needit:respondOffer", data.messageId, data.action, data.amount))
end)

RegisterNUICallback("needit:completePurchase", function(data, cb)
  cb(Phone.API.TriggerServerEvent("needit:completePurchase", data.id))
end)

RegisterNUICallback("needit:unreserve", function(data, cb)
  cb(Phone.API.TriggerServerEvent("needit:unreserve", data.id))
end)

RegisterNUICallback("needit:placeBid", function(data, cb)
  cb(Phone.API.TriggerServerEvent("needit:placeBid", data.id, data.amount))
end)

RegisterNUICallback("needit:getConversations", function(data, cb)
  cb(Phone.API.TriggerServerEvent("needit:getConversations"))
end)

RegisterNUICallback("needit:getMessages", function(data, cb)
  local result = Phone.API.TriggerServerEvent("needit:getMessages", data.id)
  RefreshNeedItNotifications()
  cb(result)
end)

RegisterNUICallback("needit:sendMessage", function(data, cb)
  cb(Phone.API.TriggerServerEvent("needit:sendMessage", data))
end)

RegisterNUICallback("needit:getMy", function(data, cb)
  cb(Phone.API.TriggerServerEvent("needit:getMy"))
end)

RegisterNUICallback("needit:getWallet", function(data, cb)
  cb(Phone.API.TriggerServerEvent("needit:getWallet"))
end)

RegisterNUICallback("needit:withdraw", function(data, cb)
  cb(Phone.API.TriggerServerEvent("needit:withdraw", data.amount))
end)

-- Abholung / Rueckholung (spawnt ggf. das Fahrzeug)
RegisterNUICallback("needit:pickup", function(data, cb)
  local result = Phone.API.TriggerServerEvent("needit:pickup", data.id)
  if result and result.ok and result.vehicle and result.spawn then
    spawnVehicle(result.vehicle, result.spawn)
  end
  cb(result)
end)

RegisterNUICallback("needit:reclaim", function(data, cb)
  local result = Phone.API.TriggerServerEvent("needit:reclaim", data.id)
  if result and result.ok and result.vehicle and result.spawn then
    spawnVehicle(result.vehicle, result.spawn)
  end
  cb(result)
end)

-- Benachrichtigungen ----------------------------------------------------------

function RefreshNeedItNotifications()
  local notifications = Phone.API.TriggerServerEvent("needit:getNotifications")
  SetNotifications("needit", notifications)
end

AddEventHandler("phone:open", function()
  RefreshNeedItNotifications()
end)

AddEventHandler("phone:onNotify", function(notification)
  if notification.app == "needit" then
    RefreshNeedItNotifications()
    if Phone.Open then
      SendNUIMessage({ type = "needit:refresh" })
    end
  end
end)

-- Server-Push: Feed/Detail neu laden (z.B. neues Gebot, Verkauf)
RegisterNetEvent("needit:refresh", function()
  if Phone.Open then
    SendNUIMessage({ type = "needit:refresh" })
  end
end)
