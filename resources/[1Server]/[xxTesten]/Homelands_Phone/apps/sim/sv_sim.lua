-- Prepaid-SIM-System (Server)
-- SIM-Items: benutzen -> Item weg -> neue SIM (Nummer + Startguthaben) im Handy
-- Aufladekarten: benutzen -> SIM im Handy auswaehlen -> Guthaben wird aufgeladen

if not Config.PrepaidSystem or not Config.PrepaidSystem.enabled then
  return
end

-- Offene Aufladevorgaenge: [src] = Item-Config der benutzten Aufladekarte
local PendingTopups = {}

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

-- Prueft, ob die SIM dem Spieler gehoert
local function PlayerOwnsSim(phone, simId)
  for _, sim in pairs(phone.getSims()) do
    if sim.id == simId then
      return true
    end
  end
  return false
end

-- Prueft, ob der Spieler gerade telefoniert (dann kein SIM-Wechsel)
local function IsInCall(phone)
  local myNumber = phone.getNumber()
  if not myNumber or not Calls then
    return false
  end

  for _, call in pairs(Calls) do
    if call.started == myNumber or call.to == myNumber then
      return true
    end
  end
  return false
end

-- SIM-Item benutzt: Item entfernen, SIM erstellen, ins Handy legen
local function UseSimItem(src, itemConfig)
  local phone = GetPlayerPhone(src)
  if not phone then
    return
  end

  if #phone.getSims() >= Config.PrepaidSystem.maxSims then
    TriggerClientEvent("phone:notify", src, {
      title = "SIM-Karte",
      description = Locales.simMaxReached or "Maximale Anzahl SIM-Karten erreicht",
      type = "error"
    })
    return
  end

  if not RemovePlayerItem(src, itemConfig.item, 1) then
    return
  end

  local simId, number = CreateSimForPlayer(phone.identifier, itemConfig.credit)
  phone.setSims(LoadPlayerSims(phone.identifier))

  -- Erste SIM wird automatisch aktiviert
  if not phone.getActiveSimId() then
    ActivateSim(phone, simId)
    TriggerClientEvent("phone:updateBalance", src, phone.getSimBalance())
    TriggerClientEvent("phone:setNumber", src, phone.getNumber())
  end

  TriggerClientEvent("phone:notify", src, {
    title = "SIM-Karte",
    description = string.format(Locales.simInserted or "Neue SIM-Karte (%s) wurde ins Handy gelegt", number),
    type = "success"
  })

  TriggerClientEvent("phone:simsUpdated", src)
end

-- Aufladekarte benutzt: Handy oeffnen und SIM-Auswahl anzeigen
local function UseTopupItem(src, itemConfig)
  local phone = GetPlayerPhone(src)
  if not phone then
    return
  end

  if #phone.getSims() == 0 then
    TriggerClientEvent("phone:notify", src, {
      title = "Guthaben",
      description = Locales.simNoneForTopup or "Keine SIM-Karte im Handy",
      type = "error"
    })
    return
  end

  PendingTopups[src] = itemConfig
  TriggerClientEvent("phone:openSimTopup", src, {
    label = itemConfig.label or itemConfig.item,
    credit = itemConfig.credit
  })
end

-- Usable Items registrieren
CreateThread(function()
  if Config.UsingESX then
    while ESX == nil do
      Wait(100)
    end

    for _, simItem in ipairs(Config.PrepaidSystem.simItems) do
      ESX.RegisterUsableItem(simItem.item, function(src)
        UseSimItem(src, simItem)
      end)
    end

    for _, topupItem in ipairs(Config.PrepaidSystem.topupItems) do
      ESX.RegisterUsableItem(topupItem.item, function(src)
        UseTopupItem(src, topupItem)
      end)
    end
  elseif Config.UsingQB then
    for _, simItem in ipairs(Config.PrepaidSystem.simItems) do
      QBCore.Functions.CreateUseableItem(simItem.item, function(src)
        UseSimItem(src, simItem)
      end)
    end

    for _, topupItem in ipairs(Config.PrepaidSystem.topupItems) do
      QBCore.Functions.CreateUseableItem(topupItem.item, function(src)
        UseTopupItem(src, topupItem)
      end)
    end
  end
end)

-- SIM-Liste fuer die UI
Phone.API.RegisterServerEvent("sim:getSims", function(src)
  local phone = GetPlayerPhone(src)
  if not phone then
    return { sims = {}, maxSims = Config.PrepaidSystem.maxSims }
  end

  return {
    sims = phone.getSims(),
    activeSimId = phone.getActiveSimId(),
    maxSims = Config.PrepaidSystem.maxSims
  }
end)

-- SIM aktivieren (Daten der alten SIM werden gesichert, neue geladen)
Phone.API.RegisterServerEvent("sim:activate", function(src, simId)
  local phone = GetPlayerPhone(src)
  simId = tonumber(simId)

  if not phone or not simId or not PlayerOwnsSim(phone, simId) then
    return { success = false }
  end

  if simId == phone.getActiveSimId() then
    return { success = true, sims = phone.getSims(), number = phone.getNumber() }
  end

  if IsInCall(phone) then
    TriggerClientEvent("phone:notify", src, {
      title = "SIM-Karte",
      description = Locales.simSwitchInCall or "SIM-Wechsel waehrend eines Anrufs nicht moeglich",
      type = "error"
    })
    return { success = false }
  end

  local ok = ActivateSim(phone, simId)
  if ok then
    TriggerClientEvent("phone:updateBalance", src, phone.getSimBalance())
    TriggerClientEvent("phone:setNumber", src, phone.getNumber())
    TriggerClientEvent("phone:refreshMessages", src, '')
    TriggerClientEvent("phone:simsUpdated", src)

    TriggerClientEvent("phone:notify", src, {
      title = "SIM-Karte",
      description = string.format(Locales.simActivated or "SIM-Karte %s ist jetzt aktiv", phone.getNumber()),
      type = "success"
    })
  end

  return { success = ok, sims = phone.getSims(), number = phone.getNumber() }
end)

-- Aufladung bestaetigen: Item entfernen, Guthaben auf gewaehlte SIM
Phone.API.RegisterServerEvent("sim:topup", function(src, simId)
  local phone = GetPlayerPhone(src)
  local pending = PendingTopups[src]
  simId = tonumber(simId)

  if not phone or not pending or not simId or not PlayerOwnsSim(phone, simId) then
    return { success = false }
  end

  if not RemovePlayerItem(src, pending.item, 1) then
    PendingTopups[src] = nil
    TriggerClientEvent("phone:notify", src, {
      title = "Guthaben",
      description = Locales.simTopupNoItem or "Aufladekarte nicht mehr im Inventar",
      type = "error"
    })
    return { success = false }
  end

  PendingTopups[src] = nil
  AddSimBalance(simId, pending.credit)

  TriggerClientEvent("phone:notify", src, {
    title = "Guthaben",
    description = string.format(Locales.simTopupDone or "%s$ Guthaben aufgeladen", pending.credit),
    type = "success"
  })

  TriggerClientEvent("phone:simsUpdated", src)

  return { success = true, sims = phone.getSims() }
end)

-- Aufladung abgebrochen (Item bleibt im Inventar)
Phone.API.RegisterServerEvent("sim:cancelTopup", function(src)
  PendingTopups[src] = nil
  return true
end)

AddEventHandler('playerDropped', function()
  PendingTopups[source] = nil
end)
