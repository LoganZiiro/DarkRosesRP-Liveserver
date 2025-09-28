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

  return notifications
end)

Phone.API.RegisterServerEvent("messages:getChat", function(source, number)
  local phone = GetPlayerPhone(source)
  local messages = phone.getMessages(tostring(number))
  phone.markRead(tostring(number))
  return { chat = messages.chat, contact = phone.findContact(tostring(number)) }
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

  -- Check balance if balance system is enabled and number is not free
  if Config.BalanceSystem.enabled and not IsNumberFree(msg.number) then
    local success, newBalance = DeductBalance(phone.identifier, Config.BalanceSystem.smsCost)
    if not success then
      TriggerClientEvent("phone:notify", source, {
        title = "Messages",
        description = Config.BalanceSystem.insufficientBalanceMessage,
        type = "error"
      })
      return
    end
    
    -- Notify about cost
    TriggerClientEvent("phone:notify", source, {
      title = "Messages",
      description = string.format(Config.BalanceSystem.balanceDeductedMessage, Config.BalanceSystem.smsCost),
      type = "info"
    })
    
    -- Check if balance is low
    if newBalance < Config.BalanceSystem.lowBalanceWarning then
      TriggerClientEvent("phone:notify", source, {
        title = "Phone",
        description = "Low balance warning",
        type = "warning"
      })
    end
  end

  -- Handle contact sharing
  local messageContent = msg.msg
  if msg.contact then
    messageContent = "[Kontakt geteilt]"
  end

  phone.addMessage(tostring(msg.number), phone.getNumber(), msg.id, messageContent, msg.gps, msg.images, true, os.time(), msg.contact)
  TriggerClientEvent("phone:refreshMessages", source, msg.number)

  local isDispatch = false
  for k, v in pairs(Config.DefaultContacts) do
    if v.connectToDispatch then
      if v.number == msg.number then
        TriggerEvent('dispatch:add', source, msg.number, messageContent, msg.gps)
        isDispatch = true
        break
      end
    end
  end

  if isDispatch then
    return
  end

  local targetPhone = GetPlayerPhone(GetPlayerFromPhone(msg.number))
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
    messageContent = 'Image'
  end

  TriggerClientEvent("phone:notify", targetPhone.source, { app = "messages", title = targetPhone.findContact(phone.getNumber()).name, content = messageContent, sound = "notify.mp3", data = { number = phone.getNumber() } })
end)

Phone.API.RegisterServerEvent("messages:addSharedContact", function(source, contactData)
  local phone = GetPlayerPhone(source)
  
  if not contactData or not contactData.name or not contactData.number then
    TriggerClientEvent("phone:notify", source, {
      title = "Messages",
      description = "Ungültige Kontaktdaten",
      type = "error"
    })
    return
  end

  -- Check if contact already exists
  local existingContact = phone.findContact(contactData.number)
  if existingContact then
    TriggerClientEvent("phone:notify", source, {
      title = "Messages",
      description = "Kontakt existiert bereits",
      type = "warning"
    })
    return
  end

  -- Add the contact
  phone.addContact(nil, contactData.name, contactData.number, contactData.profile or nil)
  
  TriggerClientEvent("phone:notify", source, {
    title = "Messages",
    description = string.format("Kontakt '%s' wurde hinzugefügt", contactData.name),
    type = "success"
  })
end)

function FormatedMessages(phone)
  if not phone then return end

  local messages = phone.getMessages()

  local msgs = {}

  for k, v in pairs(messages) do
    if not v.hide then
      for k2, v2 in pairs(v.chat) do
        local msg = v.chat[#v.chat]
        if msg then
          table.insert(msgs, {
            id = msg.id,
            msg = msg.msg,
            contact = phone.findContact(k),
            number = k,
            hidden = v.hide,
            read = msg.read,
            date = msg.timestamp
          })
        end
        break
      end
    end
  end

  table.sort(msgs, function(a, b) return tonumber(a.date) > tonumber(b.date) end)

  local formated = {}
  for i = 1, 10 do
    table.insert(formated, msgs[i])
  end

  return formated
end

function UpdateMessagesOffline(number, from, msg)
  MySQL.Async.fetchAll("SELECT messages FROM homelands_phones WHERE phone_number=@number", {
    ["@number"] = number
  }, function(result)
    if not result[1] then
      return
    end

    local messages = json.decode(result[1].messages)

    if not messages[from] then
      messages[from] = {}
      messages[from].chat = {}
    end

    messages[from].chat[#messages[from].chat + 1] = msg

    MySQL.Async.execute("UPDATE homelands_phones SET messages=@messages WHERE phone_number=@number",
      {
        ["@number"] = number,
        ["@messages"] = json.encode(messages)
      }, function() end)
  end)
end

function RemoveMessageOffline(number, from, id)
  MySQL.Async.fetchAll("SELECT messages FROM homelands_phones WHERE phone_number=@number", {
    ["@number"] = number
  }, function(result)
    if not result[1] then
      return
    end

    local messages = json.decode(result[1].messages)

    if not messages[from] then
      messages[from] = {}
      messages[from].chat = {}
    end

    for k, v in pairs(messages[from].chat) do
      if v.id == id then
        table.remove(messages[from].chat, k)
      end
    end

    MySQL.Async.execute("UPDATE homelands_phones SET messages=@messages WHERE phone_number=@number",
      {
        ["@number"] = number,
        ["@messages"] = json.encode(messages)
      }, function() end)
  end)
end
