-- Tablet: Item-Pruefung + benutzbares Item (oeffnet das Tablet)

Phone.API.RegisterServerEvent('tablet:hasTablet', function(src)
  local itemName = (Config.Tablet and Config.Tablet.item) or "tablet"

  if Config.UsingESX then
    local player = ESX.GetPlayerFromId(src)
    if player then
      local item = player.getInventoryItem(itemName)
      if item and (item.count or 0) > 0 then
        return true
      end
    end
  elseif Config.UsingQB then
    local player = QBCore.Functions.GetPlayer(src)
    if player and player.Functions.GetItemByName(itemName) then
      return true
    end
  end

  return false
end)

-- Item benutzen -> Tablet oeffnen (gleiches Muster wie SIM-/Ladeitems)
CreateThread(function()
  if not Config.Tablet or not Config.Tablet.enabled then return end
  local itemName = Config.Tablet.item or "tablet"

  if Config.UsingESX then
    while ESX == nil do
      Wait(100)
    end

    ESX.RegisterUsableItem(itemName, function(src)
      TriggerClientEvent("tablet:use", src)
    end)
  elseif Config.UsingQB then
    QBCore.Functions.CreateUseableItem(itemName, function(src)
      TriggerClientEvent("tablet:use", src)
    end)
  end
end)
