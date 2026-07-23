-- Gruppenchats: zentral in homelands_phone_groups gespeichert (eine Zeile pro Gruppe).
-- Mitglieder werden über ihre SIM-Nummer referenziert, Rollen: owner / admin / member.

local Groups = {}          -- [id] = group
local MAX_MEMBERS = 25
local MAX_MESSAGES = 150   -- älteste Nachrichten werden abgeschnitten
local MAX_NAME_LENGTH = 40

-- Tabelle anlegen + alle Gruppen in den Cache laden
CreateThread(function()
  local created = promise.new()
  MySQL.Async.execute([[
    CREATE TABLE IF NOT EXISTS `homelands_phone_groups` (
      `id` int(11) NOT NULL AUTO_INCREMENT,
      `name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
      `avatar` text COLLATE utf8mb4_unicode_ci DEFAULT NULL,
      `owner` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
      `members` longtext COLLATE utf8mb4_unicode_ci DEFAULT NULL,
      `settings` longtext COLLATE utf8mb4_unicode_ci DEFAULT NULL,
      `messages` longtext COLLATE utf8mb4_unicode_ci DEFAULT NULL,
      `created_at` int(11) NOT NULL DEFAULT 0,
      PRIMARY KEY (`id`)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  ]], {}, function()
    created:resolve()
  end)
  Citizen.Await(created)

  MySQL.Async.fetchAll("SELECT * FROM homelands_phone_groups", {}, function(result)
    for _, row in ipairs(result) do
      Groups[row.id] = {
        id = row.id,
        name = row.name,
        avatar = row.avatar,
        owner = tostring(row.owner),
        members = row.members and json.decode(row.members) or {},
        settings = row.settings and json.decode(row.settings) or { writeMode = "all", addMode = "all" },
        messages = row.messages and json.decode(row.messages) or {},
        created_at = row.created_at
      }
    end
    print(("[^4Phone^7] %s Gruppenchats geladen"):format(#result))
  end)
end)

local function SaveGroup(group)
  MySQL.Async.execute("UPDATE homelands_phone_groups SET name=@name, avatar=@avatar, owner=@owner, members=@members, settings=@settings, messages=@messages WHERE id=@id", {
    ["@id"] = group.id,
    ["@name"] = group.name,
    ["@avatar"] = group.avatar,
    ["@owner"] = group.owner,
    ["@members"] = json.encode(group.members),
    ["@settings"] = json.encode(group.settings),
    ["@messages"] = json.encode(group.messages)
  }, function() end)
end

local function DeleteGroup(group)
  Groups[group.id] = nil
  MySQL.Async.execute("DELETE FROM homelands_phone_groups WHERE id=@id", {
    ["@id"] = group.id
  }, function() end)
end

local function GetMember(group, number)
  number = tostring(number)
  for _, m in pairs(group.members) do
    if tostring(m.number) == number then
      return m
    end
  end
  return nil
end

local function IsAdmin(member)
  return member and (member.role == "owner" or member.role == "admin")
end

local function CanWrite(group, member)
  if not member then return false end
  if group.settings.writeMode == "admins" then
    return IsAdmin(member)
  end
  return true
end

local function CanAddMembers(group, member)
  if not member then return false end
  if group.settings.addMode == "admins" then
    return IsAdmin(member)
  end
  return true
end

-- UI-Refresh bei allen Online-Mitgliedern (nutzt den bestehenden refreshChat-Kanal)
local function BroadcastRefresh(group)
  for _, m in pairs(group.members) do
    local src = GetPlayerFromPhone(tostring(m.number))
    if src then
      TriggerClientEvent("phone:refreshMessages", src, "group:" .. group.id)
    end
  end
end

local function NotifyMember(number, group, content)
  local src = GetPlayerFromPhone(tostring(number))
  if not src then return end

  TriggerClientEvent("phone:notify", src, {
    app = "messages",
    title = group.name,
    content = content,
    sound = "notify.mp3",
    data = { group = group.id }
  })
end

-- Sind alle aktuellen Mitglieder (außer dem Absender) in readBy? (✓✓ blau)
local function SeenByAll(group, msg)
  if not msg.readBy then return false end
  for _, m in pairs(group.members) do
    local n = tostring(m.number)
    if n ~= tostring(msg.from) and not msg.readBy[n] then
      return false
    end
  end
  return true
end

local function CountUnread(group, number)
  number = tostring(number)
  local unread = 0
  for _, msg in pairs(group.messages) do
    if tostring(msg.from) ~= number and (not msg.readBy or not msg.readBy[number]) then
      unread = unread + 1
    end
  end
  return unread
end

-- Globale Helper für sv_messages.lua ------------------------------------

-- Gruppen als Einträge für die Chat-Übersicht des Spielers
function GetGroupConversationsFor(phone)
  local items = {}
  local myNumber = phone.getNumber() and tostring(phone.getNumber()) or nil
  if not myNumber then return items end

  for _, group in pairs(Groups) do
    local member = GetMember(group, myNumber)
    if member then
      local last = group.messages[#group.messages]
      local preview = nil
      local lastSender = nil
      local fromMe = false
      local seenByAll = false

      if last then
        preview = last.msg
        if (not preview or preview == "") and last.images and #last.images > 0 then
          preview = "📷 Bild"
        end
        fromMe = tostring(last.from) == myNumber
        lastSender = fromMe and "Du" or phone.findContact(tostring(last.from)).name
        seenByAll = fromMe and SeenByAll(group, last) or false
      end

      table.insert(items, {
        type = "group",
        id = "group:" .. group.id,
        group = group.id,
        name = group.name,
        avatar = group.avatar,
        msg = preview,
        lastSender = lastSender,
        fromMe = fromMe,
        seen = seenByAll,
        delivered = true,
        unread = CountUnread(group, myNumber),
        memberCount = #group.members,
        date = last and last.timestamp or group.created_at
      })
    end
  end

  return items
end

function CountGroupUnreadFor(number)
  local total = 0
  for _, group in pairs(Groups) do
    if GetMember(group, number) then
      total = total + CountUnread(group, number)
    end
  end
  return total
end

-- Events ------------------------------------------------------------------

Phone.API.RegisterServerEvent("groups:create", function(source, data)
  local phone = GetPlayerPhone(source)
  if not phone or not phone.getNumber() then
    return { error = "Keine aktive SIM-Karte" }
  end

  local myNumber = tostring(phone.getNumber())
  local name = data.name and data.name:sub(1, MAX_NAME_LENGTH) or nil
  if not name or name == "" then
    return { error = "Gruppenname fehlt" }
  end

  local members = {
    { number = myNumber, role = "owner", joinedAt = os.time(), lastRead = os.time() }
  }

  for _, number in pairs(data.members or {}) do
    number = tostring(number)
    local alreadyIn = false
    for _, m in pairs(members) do
      if m.number == number then alreadyIn = true end
    end

    if not alreadyIn and #members < MAX_MEMBERS and not IsDefaultContactNumber(number) and DoesNumberExist(number) then
      table.insert(members, { number = number, role = "member", joinedAt = os.time(), lastRead = 0 })
    end
  end

  local group = {
    name = name,
    avatar = data.avatar,
    owner = myNumber,
    members = members,
    settings = { writeMode = "all", addMode = "all" },
    messages = {},
    created_at = os.time()
  }

  local p = promise.new()
  MySQL.Async.insert("INSERT INTO homelands_phone_groups (name, avatar, owner, members, settings, messages, created_at) VALUES (@name, @avatar, @owner, @members, @settings, @messages, @created_at)", {
    ["@name"] = group.name,
    ["@avatar"] = group.avatar,
    ["@owner"] = group.owner,
    ["@members"] = json.encode(group.members),
    ["@settings"] = json.encode(group.settings),
    ["@messages"] = json.encode(group.messages),
    ["@created_at"] = group.created_at
  }, function(insertId)
    p:resolve(insertId)
  end)

  group.id = Citizen.Await(p)
  Groups[group.id] = group

  for _, m in pairs(group.members) do
    if m.number ~= myNumber then
      NotifyMember(m.number, group, "Du wurdest zur Gruppe hinzugefügt")
    end
  end
  BroadcastRefresh(group)

  return { id = group.id }
end)

Phone.API.RegisterServerEvent("groups:get", function(source, groupId)
  local phone = GetPlayerPhone(source)
  local group = Groups[tonumber(groupId)]
  if not phone or not group then
    return { error = "notFound" }
  end

  local myNumber = phone.getNumber() and tostring(phone.getNumber()) or nil
  local member = myNumber and GetMember(group, myNumber) or nil
  if not member then
    return { error = "notMember" }
  end

  -- Alles als gelesen markieren + Absendern ihre blauen Haken geben
  local changed = false
  for _, msg in pairs(group.messages) do
    if tostring(msg.from) ~= myNumber then
      if not msg.readBy then msg.readBy = {} end
      if not msg.readBy[myNumber] then
        msg.readBy[myNumber] = true
        changed = true
      end
    end
  end
  member.lastRead = os.time()

  if changed then
    SaveGroup(group)
    BroadcastRefresh(group)
  end

  local members = {}
  for _, m in pairs(group.members) do
    table.insert(members, {
      number = tostring(m.number),
      name = tostring(m.number) == myNumber and "Du" or phone.findContact(tostring(m.number)).name,
      avatar = phone.findContact(tostring(m.number)).avatar,
      role = m.role
    })
  end

  local chat = {}
  for _, msg in pairs(group.messages) do
    local fromMe = tostring(msg.from) == myNumber
    table.insert(chat, {
      id = msg.id,
      from = msg.from,
      senderName = fromMe and "Du" or phone.findContact(tostring(msg.from)).name,
      msg = msg.msg,
      images = msg.images,
      gps = msg.gps,
      contact = msg.contact,
      timestamp = msg.timestamp,
      sent = fromMe,
      delivered = true,
      seen = fromMe and SeenByAll(group, msg) or false
    })
  end

  return {
    group = {
      id = group.id,
      name = group.name,
      avatar = group.avatar,
      owner = group.owner,
      settings = group.settings,
      members = members,
      memberCount = #group.members,
      myNumber = myNumber,
      myRole = member.role,
      canWrite = CanWrite(group, member),
      canAddMembers = CanAddMembers(group, member),
      wallpaper = member.wallpaper
    },
    chat = chat
  }
end)

Phone.API.RegisterServerEvent("groups:sendMessage", function(source, data)
  local phone = GetPlayerPhone(source)
  local group = Groups[tonumber(data.group)]
  if not phone or not group or not phone.getNumber() then return false end

  local myNumber = tostring(phone.getNumber())
  local member = GetMember(group, myNumber)
  if not member then return false end

  if not CanWrite(group, member) then
    TriggerClientEvent("phone:notify", source, {
      title = group.name,
      description = "Nur Admins können in dieser Gruppe schreiben",
      type = "error"
    })
    return false
  end

  local content = data.msg or ""
  if data.contact then
    content = "[Kontakt geteilt]"
  end
  if content == "" and (not data.images or #data.images == 0) and not data.gps then
    return false
  end

  -- Gruppen-Nachrichten kosten wie normale SMS
  if Config.BalanceSystem.enabled then
    local success = DeductSimBalance(phone.getActiveSimId(), Config.BalanceSystem.smsCost)
    if not success then
      TriggerClientEvent("phone:notify", source, {
        title = "Nachrichten",
        description = Config.BalanceSystem.insufficientBalanceMessage,
        type = "error"
      })
      return false
    end
  end

  table.insert(group.messages, {
    id = data.id,
    from = myNumber,
    msg = content:sub(1, 500),
    images = data.images or {},
    gps = data.gps,
    contact = data.contact,
    timestamp = os.time(),
    readBy = { [myNumber] = true }
  })

  while #group.messages > MAX_MESSAGES do
    table.remove(group.messages, 1)
  end

  member.lastRead = os.time()
  SaveGroup(group)
  BroadcastRefresh(group)

  -- Benachrichtigung an alle anderen Online-Mitglieder
  local preview = content
  if preview == "" and data.images and #data.images > 0 then
    preview = "📷 Bild"
  end

  for _, m in pairs(group.members) do
    if tostring(m.number) ~= myNumber then
      local src = GetPlayerFromPhone(tostring(m.number))
      if src then
        local targetPhone = GetPlayerPhone(src)
        local senderName = targetPhone and targetPhone.findContact(myNumber).name or myNumber
        TriggerClientEvent("phone:notify", src, {
          app = "messages",
          title = group.name,
          content = senderName .. ": " .. preview,
          sound = "notify.mp3",
          data = { group = group.id }
        })
      end
    end
  end

  return true
end)

Phone.API.RegisterServerEvent("groups:deleteMessage", function(source, data)
  local phone = GetPlayerPhone(source)
  local group = Groups[tonumber(data.group)]
  if not phone or not group or not phone.getNumber() then return false end

  local myNumber = tostring(phone.getNumber())
  local member = GetMember(group, myNumber)
  if not member then return false end

  for k, msg in pairs(group.messages) do
    if msg.id == data.id then
      -- Eigene Nachrichten immer, fremde nur als Admin
      if tostring(msg.from) == myNumber or IsAdmin(member) then
        table.remove(group.messages, k)
        SaveGroup(group)
        BroadcastRefresh(group)
        return true
      end
      return false
    end
  end

  return false
end)

Phone.API.RegisterServerEvent("groups:addMember", function(source, data)
  local phone = GetPlayerPhone(source)
  local group = Groups[tonumber(data.group)]
  if not phone or not group or not phone.getNumber() then
    return { error = "Fehler" }
  end

  local myNumber = tostring(phone.getNumber())
  local member = GetMember(group, myNumber)
  if not CanAddMembers(group, member) then
    return { error = "Nur Admins können Mitglieder hinzufügen" }
  end

  local number = tostring(data.number)
  if IsDefaultContactNumber(number) then
    return { error = "Diese Nummer kann nicht zu Gruppen hinzugefügt werden" }
  end

  if GetMember(group, number) then
    return { error = "Ist bereits in der Gruppe" }
  end

  if #group.members >= MAX_MEMBERS then
    return { error = "Gruppe ist voll" }
  end

  if not DoesNumberExist(number) then
    return { error = "Nummer existiert nicht" }
  end

  table.insert(group.members, { number = number, role = "member", joinedAt = os.time(), lastRead = 0, addedBy = myNumber })
  SaveGroup(group)
  BroadcastRefresh(group)
  NotifyMember(number, group, "Du wurdest zur Gruppe hinzugefügt")

  return { ok = true }
end)

Phone.API.RegisterServerEvent("groups:kickMember", function(source, data)
  local phone = GetPlayerPhone(source)
  local group = Groups[tonumber(data.group)]
  if not phone or not group or not phone.getNumber() then
    return { error = "Fehler" }
  end

  local myNumber = tostring(phone.getNumber())
  local member = GetMember(group, myNumber)
  local target = GetMember(group, data.number)

  if not IsAdmin(member) or not target then
    return { error = "Keine Berechtigung" }
  end
  if target.role == "owner" then
    return { error = "Der Gründer kann nicht entfernt werden" }
  end
  if target.role == "admin" and member.role ~= "owner" then
    return { error = "Admins kann nur der Gründer entfernen" }
  end

  for k, m in pairs(group.members) do
    if tostring(m.number) == tostring(data.number) then
      table.remove(group.members, k)
      break
    end
  end

  SaveGroup(group)
  BroadcastRefresh(group)

  local src = GetPlayerFromPhone(tostring(data.number))
  if src then
    TriggerClientEvent("phone:refreshMessages", src, "group:" .. group.id)
    TriggerClientEvent("phone:notify", src, {
      app = "messages",
      title = group.name,
      content = "Du wurdest aus der Gruppe entfernt",
      sound = "notify.mp3"
    })
  end

  return { ok = true }
end)

Phone.API.RegisterServerEvent("groups:setRole", function(source, data)
  local phone = GetPlayerPhone(source)
  local group = Groups[tonumber(data.group)]
  if not phone or not group or not phone.getNumber() then
    return { error = "Fehler" }
  end

  local member = GetMember(group, tostring(phone.getNumber()))
  local target = GetMember(group, data.number)
  local role = data.role

  if not target or (role ~= "admin" and role ~= "member") then
    return { error = "Fehler" }
  end
  if target.role == "owner" then
    return { error = "Die Rolle des Gründers kann nicht geändert werden" }
  end

  -- Befördern: Owner + Admins / Degradieren: nur Owner
  if role == "admin" and not IsAdmin(member) then
    return { error = "Keine Berechtigung" }
  end
  if role == "member" and member.role ~= "owner" then
    return { error = "Admins kann nur der Gründer degradieren" }
  end

  target.role = role
  SaveGroup(group)
  BroadcastRefresh(group)

  return { ok = true }
end)

Phone.API.RegisterServerEvent("groups:leave", function(source, data)
  local phone = GetPlayerPhone(source)
  local group = Groups[tonumber(data.group)]
  if not phone or not group or not phone.getNumber() then return false end

  local myNumber = tostring(phone.getNumber())
  local member = GetMember(group, myNumber)
  if not member then return false end

  for k, m in pairs(group.members) do
    if tostring(m.number) == myNumber then
      table.remove(group.members, k)
      break
    end
  end

  if #group.members == 0 then
    DeleteGroup(group)
    TriggerClientEvent("phone:refreshMessages", source, "group:" .. group.id)
    return true
  end

  -- Gründer verlässt die Gruppe: ältester Admin, sonst ältestes Mitglied übernimmt
  if member.role == "owner" then
    local successor = nil
    for _, m in pairs(group.members) do
      if m.role == "admin" and (not successor or (m.joinedAt or 0) < (successor.joinedAt or 0)) then
        successor = m
      end
    end
    if not successor then
      for _, m in pairs(group.members) do
        if not successor or (m.joinedAt or 0) < (successor.joinedAt or 0) then
          successor = m
        end
      end
    end
    if successor then
      successor.role = "owner"
      group.owner = tostring(successor.number)
    end
  end

  SaveGroup(group)
  BroadcastRefresh(group)
  TriggerClientEvent("phone:refreshMessages", source, "group:" .. group.id)

  return true
end)

Phone.API.RegisterServerEvent("groups:setSettings", function(source, data)
  local phone = GetPlayerPhone(source)
  local group = Groups[tonumber(data.group)]
  if not phone or not group or not phone.getNumber() then
    return { error = "Fehler" }
  end

  local member = GetMember(group, tostring(phone.getNumber()))
  if not IsAdmin(member) then
    return { error = "Keine Berechtigung" }
  end

  if data.writeMode == "all" or data.writeMode == "admins" then
    group.settings.writeMode = data.writeMode
  end
  if data.addMode == "all" or data.addMode == "admins" then
    group.settings.addMode = data.addMode
  end

  SaveGroup(group)
  BroadcastRefresh(group)

  return { ok = true }
end)

Phone.API.RegisterServerEvent("groups:updateInfo", function(source, data)
  local phone = GetPlayerPhone(source)
  local group = Groups[tonumber(data.group)]
  if not phone or not group or not phone.getNumber() then
    return { error = "Fehler" }
  end

  local member = GetMember(group, tostring(phone.getNumber()))
  if not IsAdmin(member) then
    return { error = "Keine Berechtigung" }
  end

  if data.name and data.name ~= "" then
    group.name = data.name:sub(1, MAX_NAME_LENGTH)
  end
  if data.avatar ~= nil then
    group.avatar = data.avatar ~= "" and data.avatar or nil
  end

  SaveGroup(group)
  BroadcastRefresh(group)

  return { ok = true }
end)

-- Chat-Hintergrund in der Gruppe (pro Mitglied, jeder sieht seinen eigenen)
Phone.API.RegisterServerEvent("groups:setWallpaper", function(source, data)
  local phone = GetPlayerPhone(source)
  local group = Groups[tonumber(data.group)]
  if not phone or not group or not phone.getNumber() then return false end

  local member = GetMember(group, tostring(phone.getNumber()))
  if not member then return false end

  member.wallpaper = data.wallpaper ~= "" and data.wallpaper or nil
  SaveGroup(group)
  TriggerClientEvent("phone:refreshMessages", source, "group:" .. group.id)

  return true
end)
