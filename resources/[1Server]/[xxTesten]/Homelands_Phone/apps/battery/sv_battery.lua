-- Batterie-System (Server)
-- Ladeitems (z.B. Powerbank) als Usable Items registrieren:
-- benutzen -> Client prueft Akkustand -> Item wird hier per RPC entfernt ->
-- Client laedt den Akku um die konfigurierten Prozente auf.

if not Config.BatterySystem or not Config.BatterySystem.enabled then
  return
end

local chargeItems = Config.BatterySystem.chargeItems or {}

local function GetChargeItemConfig(itemName)
  for _, chargeItem in ipairs(chargeItems) do
    if chargeItem.item == itemName then
      return chargeItem
    end
  end
  return nil
end

-- Prueft, ob der Spieler das Item im Inventar hat (ESX/QB)
local function HasPlayerItem(src, item)
  if Config.UsingESX then
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then
      return false
    end

    local invItem = xPlayer.getInventoryItem(item)
    return invItem ~= nil and (invItem.count or 0) > 0
  elseif Config.UsingQB then
    local player = QBCore.Functions.GetPlayer(src)
    if not player then
      return false
    end

    local invItem = player.Functions.GetItemByName(item)
    return invItem ~= nil and (invItem.amount or 0) > 0
  end

  return false
end

-- Item aus dem Inventar entfernen (ESX/QB), true wenn erfolgreich
local function RemovePlayerItem(src, item, count)
  if Config.UsingESX then
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then
      return false
    end

    local invItem = xPlayer.getInventoryItem(item)
    if not invItem or (invItem.count or 0) < count then
      return false
    end

    xPlayer.removeInventoryItem(item, count)
    return true
  elseif Config.UsingQB then
    local player = QBCore.Functions.GetPlayer(src)
    if not player then
      return false
    end

    local invItem = player.Functions.GetItemByName(item)
    if not invItem or (invItem.amount or 0) < count then
      return false
    end

    return player.Functions.RemoveItem(item, count)
  end

  return false
end

-- Usable Items registrieren
CreateThread(function()
  if Config.UsingESX then
    while ESX == nil do
      Wait(100)
    end

    for _, chargeItem in ipairs(chargeItems) do
      ESX.RegisterUsableItem(chargeItem.item, function(src)
        TriggerClientEvent("phone:useChargeItem", src, chargeItem.item)
      end)
    end
  elseif Config.UsingQB then
    for _, chargeItem in ipairs(chargeItems) do
      QBCore.Functions.CreateUseableItem(chargeItem.item, function(src)
        TriggerClientEvent("phone:useChargeItem", src, chargeItem.item)
      end)
    end
  end
end)

-- Client bestaetigt die Nutzung: Item entfernen (remove=true) bzw. nur pruefen,
-- Rueckgabe = Prozente oder false
Phone.API.RegisterServerEvent("battery:useChargeItem", function(src, itemName)
  local itemConfig = GetChargeItemConfig(tostring(itemName))
  if not itemConfig then
    return false
  end

  if itemConfig.remove ~= false then
    if not RemovePlayerItem(src, itemConfig.item, 1) then
      return false
    end
  elseif not HasPlayerItem(src, itemConfig.item) then
    return false
  end

  return itemConfig.percent or 0
end)
