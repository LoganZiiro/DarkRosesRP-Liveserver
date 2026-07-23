Phone.API.RegisterServerEvent("messages:getNotifications", function(source)
  local phone = GetPlayerPhone(source)
  local messages = phone.getMessages()

  local notifications = 0
  for k, v in pairs(messages) do
    for k, v2 in pairs(v.chat) do
      if not v2.read then
        notifications = notifications + 1
      end
    end
  end

  -- Offene Zustell-Acks abarbeiten (Nachrichten, die ankamen, während man offline war)
  AckPendingDeliveries(phone)

  if CountGroupUnreadFor and phone.getNumber() then
    notifications = notifications + CountGroupUnreadFor(tostring(phone.getNumber()))
  end

  return notifications
end)

Phone.API.RegisterServerEvent("messages:getChat", function(source, number)
  local phone = GetPlayerPhone(source)
  local messages = phone.getMessages(tostring(number))
  phone.markRead(tostring(number))

  -- Lesebestätigung an den Absender (✓✓ blau)
  if phone.getNumber() then
    messages.needsDeliveryAck = nil
    AckChat(tostring(number), tostring(phone.getNumber()), true)
  end

  return { chat = messages.chat, contact = phone.findContact(tostring(number)), wallpaper = messages.wallpaper }
end)

Phone.API.RegisterServerEvent("messages:setWallpaper", function(source, data)
  local phone = GetPlayerPhone(source)
  if not phone or not data.number then return false end

  local wallpaper = data.wallpaper
  if wallpaper == "" then wallpaper = nil end
  phone.setChatWallpaper(tostring(data.number), wallpaper)
  TriggerClientEvent("phone:refreshMessages", source, tostring(data.number))
  return true
end)

Phone.API.RegisterServerEvent("messages:getMessages", function(source)
  local phone = GetPlayerPhone(source)
  local messages = FormatedMessages(phone)
  return messages
end)

Phone.API.RegisterServerEvent("messages:closeMessage", function(source, number)
  local phone = GetPlayerPhone(source)
  phone.closeChat(number)
  TriggerClientEvent("phone:refreshMessages", source, '')
end)

Phone.API.RegisterServerEvent("messages:deleteChat", function(source, number)
  local phone = GetPlayerPhone(source)
  phone.deleteChat(number)
  TriggerClientEvent("phone:refreshMessages", source, '')
end)

Phone.API.RegisterServerEvent("messages:delMessage", function(source, msg)
  local phone = GetPlayerPhone(source)
  phone.removeMessage(msg.target, msg.id)
  TriggerClientEvent("phone:refreshMessages", source, msg.target)

  local targetPhone = GetPlayerPhone(GetPlayerFromPhone(msg.target))
  if not targetPhone then
    RemoveMessageOffline(msg.target, phone.getNumber(), msg.id)
    return
  end

  targetPhone.removeMessage(tostring(phone.getNumber()), msg.id)
  TriggerClientEvent("phone:refreshMessages", targetPhone.source, phone.number)
end)

Phone.API.RegisterServerEvent("messages:sendMessage", function(source, msg)
  local phone = GetPlayerPhone(source)

  -- Ohne aktive SIM keine SMS
  if not phone.getNumber() then
    TriggerClientEvent("phone:notify", source, {
      title = "Nachrichten",
      description = Locales.simNoSim or "Keine aktive SIM-Karte",
      type = "error"
    })
    return
  end

  -- Check balance if balance system is enabled and number is not free
  if Config.BalanceSystem.enabled and not IsNumberFree(msg.number) then
    local success, newBalance = DeductSimBalance(phone.getActiveSimId(), Config.BalanceSystem.smsCost)
    if not success then
      TriggerClientEvent("phone:notify", source, {
        title = "Nachrichten",
        description = Config.BalanceSystem.insufficientBalanceMessage,
        type = "error"
      })
      return
    end
    
    -- Notify about cost
    TriggerClientEvent("phone:notify", source, {
      title = "Nachrichten",
      description = string.format(Config.BalanceSystem.balanceDeductedMessage, Config.BalanceSystem.smsCost),
      type = "info"
    })
    
    -- Check if balance is low
    if newBalance < Config.BalanceSystem.lowBalanceWarning then
      TriggerClientEvent("phone:notify", source, {
        title = "Handy",
        description = "Guthaben ist bald aufgebraucht",
        type = "warning"
      })
    end
  end

  -- Handle contact sharing
  local messageContent = msg.msg
  if msg.contact then
    messageContent = "[Kontakt geteilt]"
  end

  local targetPhone = GetPlayerPhone(GetPlayerFromPhone(msg.number))

  -- delivered = Empfänger ist online (✓✓), sonst erst beim nächsten Laden seiner SIM
  phone.addMessage(tostring(msg.number), phone.getNumber(), msg.id, messageContent, msg.gps, msg.images, true, os.time(), msg.contact, targetPhone ~= nil)
  TriggerClientEvent("phone:refreshMessages", source, msg.number)

  if not targetPhone then
    UpdateMessagesOffline(
      msg.number,
      phone.getNumber(),
      {
      from = phone.getNumber(),
      id = msg.id,
      msg = messageContent,
      images = msg.images,
      contact = msg.contact,
      read = false,
      timestamp = os.time()
    }
    )
    return
  end

  targetPhone.addMessage(tostring(phone.getNumber()), phone.getNumber(), msg.id, messageContent, msg.gps, msg.images, false, os.time(), msg.contact)
  TriggerClientEvent("phone:refreshMessages", targetPhone.source, phone.number)

  if #messageContent < 1 and #msg.images > 0 then
    messageContent = 'Bild'
  end

  TriggerClientEvent("phone:notify", targetPhone.source, { app = "messages", title = targetPhone.findContact(phone.getNumber()).name, content = messageContent, sound = "notify.mp3", data = { number = phone.getNumber() } })
end)

Phone.API.RegisterServerEvent("messages:addSharedContact", function(source, contactData)
  local phone = GetPlayerPhone(source)
  
  if not contactData or not contactData.name or not contactData.number then
    TriggerClientEvent("phone:notify", source, {
      title = "Nachrichten",
      description = "Ungültige Kontaktdaten",
      type = "error"
    })
    return
  end

  -- Check if contact already exists
  local existingContact = phone.findContact(contactData.number)
  if existingContact then
    TriggerClientEvent("phone:notify", source, {
      title = "Nachrichten",
      description = "Kontakt existiert bereits",
      type = "warning"
    })
    return
  end

  -- Add the contact
  phone.addContact(nil, contactData.name, contactData.number, contactData.profile or nil)
  
  TriggerClientEvent("phone:notify", source, {
    title = "Nachrichten",
    description = string.format("Kontakt '%s' wurde hinzugefügt", contactData.name),
    type = "success"
  })
end)

function FormatedMessages(phone)
  if not phone then return end

  local messages = phone.getMessages()
  local myNumber = phone.getNumber() and tostring(phone.getNumber()) or nil

  local msgs = {}

  for k, v in pairs(messages) do
    if not v.hide and v.chat and #v.chat > 0 then
      local msg = v.chat[#v.chat]

      local unread = 0
      for _, m in pairs(v.chat) do
        if not m.read then
          unread = unread + 1
        end
      end

      local fromMe = myNumber ~= nil and tostring(msg.from) == myNumber

      table.insert(msgs, {
        type = "chat",
        id = msg.id,
        msg = msg.msg,
        hasImages = msg.images and #msg.images > 0 or false,
        contact = phone.findContact(k),
        number = k,
        hidden = v.hide,
        read = msg.read,
        unread = unread,
        fromMe = fromMe,
        delivered = msg.delivered or false,
        seen = msg.seen or false,
        date = msg.timestamp
      })
    end
  end

  -- Gruppenchats mit in die Liste mischen
  if GetGroupConversationsFor and myNumber then
    for _, g in pairs(GetGroupConversationsFor(phone)) do
      table.insert(msgs, g)
    end
  end

  table.sort(msgs, function(a, b) return tonumber(a.date) > tonumber(b.date) end)

  local formated = {}
  for i = 1, 30 do
    table.insert(formated, msgs[i])
  end

  return formated
end

-- Zustell-/Lesebestätigung an den Absender schicken.
-- senderNumber = Nummer, deren Nachrichten bestätigt werden
-- receiverNumber = Nummer, die die Nachrichten erhalten/gelesen hat
function AckChat(senderNumber, receiverNumber, seen)
  if not senderNumber or not receiverNumber then return end
  senderNumber = tostring(senderNumber)
  receiverNumber = tostring(receiverNumber)

  local senderSrc = GetPlayerFromPhone(senderNumber)
  if senderSrc then
    local senderPhone = GetPlayerPhone(senderSrc)
    if senderPhone then
      if seen then
        senderPhone.markChatSeen(receiverNumber)
      else
        senderPhone.markChatDelivered(receiverNumber)
      end
      TriggerClientEvent("phone:refreshMessages", senderSrc, receiverNumber)
      return
    end
  end

  -- Absender offline (oder SIM nicht aktiv): direkt in der DB markieren
  MySQL.Async.fetchAll("SELECT id, messages FROM homelands_phone_sims WHERE phone_number=@number", {
    ["@number"] = senderNumber
  }, function(result)
    if not result[1] then return end

    local messages = result[1].messages and json.decode(result[1].messages) or {}
    local chatData = messages[receiverNumber]
    if not chatData or not chatData.chat then return end

    local changed = false
    for _, m in pairs(chatData.chat) do
      if tostring(m.from) == senderNumber then
        if not m.delivered then
          m.delivered = true
          changed = true
        end
        if seen and not m.seen then
          m.seen = true
          changed = true
        end
      end
    end

    if changed then
      MySQL.Async.execute("UPDATE homelands_phone_sims SET messages=@messages WHERE id=@id", {
        ["@id"] = result[1].id,
        ["@messages"] = json.encode(messages)
      }, function() end)
    end
  end)
end

-- Chats, in die offline Nachrichten reingekommen sind, beim Absender als
-- zugestellt markieren (wird beim SIM-Laden / Handy-Öffnen aufgerufen)
function AckPendingDeliveries(phone)
  if not phone or not phone.getNumber() then return end

  for partnerNumber, chatData in pairs(phone.messages) do
    if chatData.needsDeliveryAck then
      chatData.needsDeliveryAck = nil
      AckChat(tostring(partnerNumber), tostring(phone.getNumber()), false)
    end
  end
end

-- Nachrichten landen auf der SIM mit dieser Nummer
-- (Besitzer offline oder SIM gerade nicht aktiv)
function UpdateMessagesOffline(number, from, msg)
  MySQL.Async.fetchAll("SELECT id, messages FROM homelands_phone_sims WHERE phone_number=@number", {
    ["@number"] = number
  }, function(result)
    if not result[1] then
      return
    end

    local messages = result[1].messages and json.decode(result[1].messages) or {}

    if not messages[from] then
      messages[from] = {}
      messages[from].chat = {}
    end

    messages[from].chat[#messages[from].chat + 1] = msg
    -- Beim nächsten Laden dieser SIM bekommt der Absender sein ✓✓
    messages[from].needsDeliveryAck = true

    MySQL.Async.execute("UPDATE homelands_phone_sims SET messages=@messages WHERE id=@id",
      {
        ["@id"] = result[1].id,
        ["@messages"] = json.encode(messages)
      }, function() end)
  end)
end

function RemoveMessageOffline(number, from, id)
  MySQL.Async.fetchAll("SELECT id, messages FROM homelands_phone_sims WHERE phone_number=@number", {
    ["@number"] = number
  }, function(result)
    if not result[1] then
      return
    end

    local messages = result[1].messages and json.decode(result[1].messages) or {}

    if not messages[from] then
      messages[from] = {}
      messages[from].chat = {}
    end

    for k, v in pairs(messages[from].chat) do
      if v.id == id then
        table.remove(messages[from].chat, k)
      end
    end

    MySQL.Async.execute("UPDATE homelands_phone_sims SET messages=@messages WHERE id=@id",
      {
        ["@id"] = result[1].id,
        ["@messages"] = json.encode(messages)
      }, function() end)
  end)
end

-- Export für andere Resources: SMS an einen Spieler senden
-- @param target - Spieler-ID (source) oder Telefonnummer (string)
-- @param fromNumber - Absendernummer (optional, Standard: "System")
-- @param message - Nachrichtentext
-- @param gps - GPS-Koordinaten (optional, Format: {x, y, z})
-- @param images - Bilder-Array (optional)
-- @return boolean - true bei Erfolg, false bei Fehler
exports('sendSMS', function(target, fromNumber, message, gps, images)
  if not target or not message then
    print("[^1Phone Export^7] Fehler: target und message sind erforderlich")
    return false
  end

  -- Standard-Absendernummer wenn nicht angegeben
  fromNumber = fromNumber or "System"
  
  -- Generiere eine eindeutige Nachrichten-ID
  local messageId = "export_" .. os.time() .. "_" .. math.random(1000, 9999)
  
  -- Prüfe ob target eine source (Zahl) oder Telefonnummer (String) ist
  local targetPhone = nil
  local targetSource = nil
  
  if type(target) == "number" then
    -- target ist eine Spieler-ID
    targetSource = target
    targetPhone = GetPlayerPhone(target)
  else
    -- target ist eine Telefonnummer
    targetSource = GetPlayerFromPhone(tostring(target))
    if targetSource then
      targetPhone = GetPlayerPhone(targetSource)
    end
  end
  
  -- Wenn Spieler online ist
  if targetPhone and targetSource then
    local messageContent = message
    local timestamp = os.time()
    
    -- Füge Nachricht hinzu
    targetPhone.addMessage(
      tostring(fromNumber),
      tostring(fromNumber),
      messageId,
      messageContent,
      gps or nil,
      images or {},
      false, -- nicht als gesendet markiert (empfangen)
      timestamp,
      nil -- kein Kontakt
    )
    
    -- Aktualisiere UI
    TriggerClientEvent("phone:refreshMessages", targetSource, fromNumber)
    
    -- Sende Benachrichtigung
    local contactName = targetPhone.findContact(fromNumber).name
    TriggerClientEvent("phone:notify", targetSource, {
      app = "messages",
      title = contactName,
      content = messageContent,
      sound = "notify.mp3",
      data = { number = fromNumber }
    })
    
    return true
  else
    -- Spieler ist offline, speichere in Datenbank
    local targetNumber = nil
    
    if type(target) == "number" then
      -- Wenn target eine source ist, versuche identifier zu holen
      -- Wenn Spieler offline ist, funktioniert das nur mit Framework
      local identifier = nil
      
      if Config.MultiCharacterSupport then
        if Config.UsingESX then
          local xPlayer = ESX.GetPlayerFromId(target)
          if xPlayer then
            identifier = xPlayer.getIdentifier()
          end
        elseif Config.UsingQB then
          local player = QBCore.Functions.GetPlayer(target)
          if player then
            identifier = player.PlayerData.citizenid
          end
        end
      end
      
      -- Fallback: Versuche GetUserLicense wenn Framework nicht funktioniert
      if not identifier then
        local identifiers = GetPlayerIdentifiers(target)
        if identifiers then
          for _, v in pairs(identifiers) do
            if v:match('license:') then
              identifier = v:gsub('license:', '')
              break
            end
          end
        end
      end
      
      if identifier then
        local p = promise.new()
        MySQL.Async.fetchScalar("SELECT phone_number FROM homelands_phone_sims WHERE owner_identifier=@identifier AND active=1", {
          ["@identifier"] = identifier
        }, function(number)
          p:resolve(number)
        end)
        targetNumber = Citizen.Await(p)
      else
        print("[^1Phone Export^7] Warnung: Spieler ist offline und identifier konnte nicht ermittelt werden. Verwende Telefonnummer direkt als target.")
        return false
      end
    else
      -- target ist bereits eine Telefonnummer
      targetNumber = tostring(target)
    end
    
    if targetNumber then
      UpdateMessagesOffline(
        targetNumber,
        fromNumber,
        {
          from = fromNumber,
          id = messageId,
          msg = message,
          images = images or {},
          contact = nil,
          read = false,
          timestamp = os.time(),
          gps = gps
        }
      )
      return true
    else
      print("[^1Phone Export^7] Fehler: Konnte Telefonnummer nicht finden")
      return false
    end
  end
end)