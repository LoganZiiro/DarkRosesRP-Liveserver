-- Kontakt-Freigabe (AirDrop-Stil) --------------------------------------------
-- Handy-Namen liegen in homelands_phone_devicenames (2_handy_komplett_install.sql),
-- die Tabelle wird hier zusaetzlich idempotent angelegt.

CreateThread(function()
  local done = promise.new()
  MySQL.Async.execute([[
    CREATE TABLE IF NOT EXISTS `homelands_phone_devicenames` (
      `identifier` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
      `device_name` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
      PRIMARY KEY (`identifier`)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  ]], {}, function() done:resolve() end)
  Citizen.Await(done)
end)

local DeviceNames = {}   -- Cache: identifier -> Handy-Name ('' = kein eigener Name gesetzt)
local PendingShares = {} -- Empfaenger-src -> { sender, name, number, avatar, expires }
local ShareCooldown = {} -- Sender-src -> os.time() des letzten Sendens

local function fetchDeviceName(identifier)
  if DeviceNames[identifier] ~= nil then
    return DeviceNames[identifier]
  end

  local p = promise.new()
  MySQL.Async.fetchScalar("SELECT device_name FROM homelands_phone_devicenames WHERE identifier=@identifier", {
    ["@identifier"] = identifier
  }, function(name)
    p:resolve(name or '')
  end)
  local name = Citizen.Await(p)
  DeviceNames[identifier] = name
  return name
end

-- Anzeigename eines Handys: eigener Name, sonst "Handy von <Account-Name>", sonst Nummer
local function GetDeviceDisplayName(phone)
  local custom = fetchDeviceName(phone.identifier)
  if custom and custom ~= '' then
    return custom
  end

  local account = phone.getAccount('main')
  if account and account.name and account.name ~= '' then
    return ("Handy von %s"):format(account.name)
  end

  return phone.number or "Unbekanntes Handy"
end

-- SIM-Status fuer die Kontakte-App: ohne aktive SIM lassen sich keine
-- Kontakte speichern (siehe addContact-Guard). Die UI zeigt dann einen Hinweis.
Phone.API.RegisterServerEvent("contacts:getSimStatus", function(source)
  local phone = GetPlayerPhone(source)
  if not phone then return { hasSim = false } end

  return {
    hasSim = phone.getActiveSimId() ~= nil,
    number = phone.getNumber()
  }
end)

Phone.API.RegisterServerEvent("contactshare:getDeviceName", function(source)
  local phone = GetPlayerPhone(source)
  if not phone then return { name = '' } end

  return {
    name = fetchDeviceName(phone.identifier),
    fallback = GetDeviceDisplayName(phone)
  }
end)

Phone.API.RegisterServerEvent("contactshare:setDeviceName", function(source, name)
  local phone = GetPlayerPhone(source)
  if not phone then return false end

  name = tostring(name or ''):gsub("^%s*(.-)%s*$", "%1"):sub(1, 50)
  DeviceNames[phone.identifier] = name

  MySQL.Async.execute([[
    INSERT INTO homelands_phone_devicenames (identifier, device_name)
    VALUES (@identifier, @name)
    ON DUPLICATE KEY UPDATE device_name=@name
  ]], {
    ["@identifier"] = phone.identifier,
    ["@name"] = name
  })

  return true
end)

-- Handys in der Naehe (nur Spieler mit aktiver SIM sind sichtbar)
Phone.API.RegisterServerEvent("contactshare:getNearby", function(source)
  local phone = GetPlayerPhone(source)
  if not phone then return { devices = {} } end
  if not phone.number then return { devices = {}, error = Locales.shareNoSim } end

  local ped = GetPlayerPed(source)
  if not ped or ped == 0 then return { devices = {} } end
  local coords = GetEntityCoords(ped)

  local devices = {}
  for target, targetPhone in pairs(Phones) do
    if target ~= source and targetPhone.number then
      local targetPed = GetPlayerPed(target)
      if targetPed and targetPed ~= 0 then
        local distance = #(coords - GetEntityCoords(targetPed))
        if distance <= Config.ContactShare.range then
          devices[#devices + 1] = {
            id = target,
            name = GetDeviceDisplayName(targetPhone),
            distance = math.floor(distance + 0.5)
          }
        end
      end
    end
  end

  table.sort(devices, function(a, b) return a.distance < b.distance end)

  return { devices = devices, deviceName = GetDeviceDisplayName(phone) }
end)

Phone.API.RegisterServerEvent("contactshare:send", function(source, targetId)
  local phone = GetPlayerPhone(source)
  if not phone then return { error = "Kein Handy" } end
  if not phone.number then return { error = Locales.shareNoSim } end

  local now = os.time()
  if ShareCooldown[source] and (now - ShareCooldown[source]) < Config.ContactShare.cooldown then
    return { error = "Bitte kurz warten..." }
  end

  targetId = tonumber(targetId)
  local targetPhone = targetId and GetPlayerPhone(targetId)
  if not targetPhone or targetId == source then
    return { error = Locales.shareTooFar }
  end

  -- Distanz serverseitig erneut pruefen
  local ped = GetPlayerPed(source)
  local targetPed = GetPlayerPed(targetId)
  if not ped or ped == 0 or not targetPed or targetPed == 0 then
    return { error = Locales.shareTooFar }
  end
  if #(GetEntityCoords(ped) - GetEntityCoords(targetPed)) > Config.ContactShare.range + 2.0 then
    return { error = Locales.shareTooFar }
  end

  ShareCooldown[source] = now

  local account = phone.getAccount('main')
  local payload = {
    name = GetDeviceDisplayName(phone),
    number = phone.number,
    avatar = account and account.avatar or nil
  }

  PendingShares[targetId] = {
    sender = source,
    name = payload.name,
    number = payload.number,
    avatar = payload.avatar,
    expires = now + Config.ContactShare.requestTimeout
  }

  TriggerClientEvent("contactshare:receive", targetId, {
    name = payload.name,
    number = payload.number,
    avatar = payload.avatar,
    timeout = Config.ContactShare.requestTimeout
  })

  return { ok = true }
end)

Phone.API.RegisterServerEvent("contactshare:respond", function(source, accepted)
  local pending = PendingShares[source]
  PendingShares[source] = nil

  if not pending or os.time() > pending.expires then
    return { error = Locales.shareExpired }
  end

  local phone = GetPlayerPhone(source)
  if not phone then return { error = "Kein Handy" } end

  local senderSrc = pending.sender
  local senderOnline = GetPlayerPhone(senderSrc) ~= nil
  local myName = GetDeviceDisplayName(phone)

  if not accepted then
    if senderOnline then
      TriggerClientEvent("phone:notify", senderSrc, {
        app = "contacts",
        title = Locales.shareIncomingTitle,
        content = (Locales.shareDeclinedNotify):format(myName),
        sound = "notify.mp3"
      })
    end
    return { ok = true, declined = true }
  end

  -- Kontakte liegen auf der SIM - ohne aktive SIM nicht speicherbar
  if not phone.getActiveSimId() then
    return { error = Locales.shareNoSim }
  end

  -- Nummer schon gespeichert?
  for _, contact in pairs(phone.getContacts()) do
    if contact.number == pending.number then
      return { error = Locales.shareAlreadyExists }
    end
  end

  phone.addContact(nil, pending.name, pending.number, pending.avatar, false)

  if senderOnline then
    TriggerClientEvent("phone:notify", senderSrc, {
      app = "contacts",
      title = Locales.shareIncomingTitle,
      content = (Locales.shareAcceptedNotify):format(myName),
      sound = "notify.mp3"
    })
  end

  return { ok = true, name = pending.name, number = pending.number }
end)

-- Aufraeumen, wenn Spieler das Spiel verlassen
AddEventHandler("playerDropped", function()
  local src = source
  PendingShares[src] = nil
  ShareCooldown[src] = nil
end)

Phone.API.RegisterServerEvent("getContacts", function(source)
  local phone = GetPlayerPhone(source)
  local contacts = phone.getContacts()

  local formattedContacts = {}
  for k, v in pairs(Config.DefaultContacts) do
    v.default = true
    v.favourite = false  -- Default contacts cannot be favorites
    table.insert(formattedContacts, v)
  end

  for k, v in pairs(contacts) do
    table.insert(formattedContacts, v)
  end

  return formattedContacts
end)

Phone.API.RegisterServerEvent("addContact", function(source, contact)
  local phone = GetPlayerPhone(source)

  -- Kontakte liegen auf der SIM - ohne aktive SIM nicht speicherbar
  if not phone.getActiveSimId() then
    TriggerClientEvent("phone:notify", source, {
      title = "Kontakte",
      description = Locales.simNoSim or "Keine aktive SIM-Karte",
      type = "error"
    })
    return
  end

  phone.addContact(contact.id, contact.name, contact.number, contact.profile, contact.favourite)
end)

Phone.API.RegisterServerEvent("removeContact", function(source, contactId)
  local phone = GetPlayerPhone(source)
  phone.removeContact(contactId)
end)

Phone.API.RegisterServerEvent("editContact", function(source, contact)
  local phone = GetPlayerPhone(source)
  phone.editContact(contact.id, contact.name, contact.number, contact.profile, contact.favourite)
end)

Phone.API.RegisterServerEvent("toggleFavorite", function(source, contactId)
  local phone = GetPlayerPhone(source)
  local isFavorite = phone.toggleFavorite(contactId)
  
  -- Save the phone data to database immediately
  SavePhone(phone, function()
    -- Phone saved successfully
  end)
  
  return isFavorite
end)
