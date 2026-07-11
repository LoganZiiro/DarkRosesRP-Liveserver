-- Null App - Server (versteckter, anonymer Gruppenchat)
-- Datenbank-Helper -----------------------------------------------------------

local function dbFetchAll(query, params)
  local p = promise.new()
  MySQL.Async.fetchAll(query, params or {}, function(result)
    p:resolve(result)
  end)
  return Citizen.Await(p)
end

local function dbFetchScalar(query, params)
  local p = promise.new()
  MySQL.Async.fetchScalar(query, params or {}, function(result)
    p:resolve(result)
  end)
  return Citizen.Await(p)
end

local function dbExecute(query, params)
  local p = promise.new()
  MySQL.Async.execute(query, params or {}, function(affected)
    p:resolve(affected)
  end)
  return Citizen.Await(p)
end

local function dbInsert(query, params)
  local p = promise.new()
  MySQL.Async.insert(query, params or {}, function(insertId)
    p:resolve(insertId)
  end)
  return Citizen.Await(p)
end

-- Identitaet -------------------------------------------------------------------

local function trim(s)
  if not s then return "" end
  return s:gsub("^%s+", ""):gsub("%s+$", "")
end

-- Holt die anonyme Identitaet des Spielers, legt sie beim ersten Oeffnen an.
-- Standard-Alias: "Anonymous-<id>" (die Zahl steigt automatisch mit jedem neuen Nutzer)
local function getIdentity(src)
  local phone = GetPlayerPhone(src)
  if not phone then return nil end

  local rows = dbFetchAll("SELECT * FROM homelands_null_users WHERE identifier = @identifier", {
    ["@identifier"] = phone.identifier
  })
  if rows[1] then return rows[1], phone end

  local id = dbInsert("INSERT INTO homelands_null_users (identifier, alias) VALUES (@identifier, NULL)", {
    ["@identifier"] = phone.identifier
  })

  local alias = "Anonymous-" .. id
  dbExecute("UPDATE homelands_null_users SET alias = @alias WHERE id = @id", {
    ["@alias"] = alias,
    ["@id"] = id
  })

  return { id = id, identifier = phone.identifier, alias = alias }, phone
end

local function isMember(userId, groupId)
  return dbFetchScalar("SELECT COUNT(*) FROM homelands_null_members WHERE group_id = @group_id AND user_id = @user_id", {
    ["@group_id"] = groupId,
    ["@user_id"] = userId
  }) > 0
end

-- Sagt allen Online-Mitgliedern einer Gruppe: neu laden (still, ohne Benachrichtigung)
local function refreshGroupMembers(groupId)
  local members = dbFetchAll([[
    SELECT u.identifier FROM homelands_null_members m
    JOIN homelands_null_users u ON m.user_id = u.id
    WHERE m.group_id = @group_id
  ]], { ["@group_id"] = groupId })

  local lookup = {}
  for _, row in ipairs(members) do
    lookup[row.identifier] = true
  end

  for _, v in pairs(Phones) do
    if lookup[v.identifier] then
      TriggerClientEvent("nullchat:refresh", v.source, groupId)
    end
  end
end

-- Identitaet & Alias -------------------------------------------------------------

Phone.API.RegisterServerEvent("nullchat:getIdentity", function(src)
  local user = getIdentity(src)
  if not user then return nil end
  return { alias = user.alias }
end)

Phone.API.RegisterServerEvent("nullchat:setAlias", function(src, alias)
  local user = getIdentity(src)
  if not user then return { error = "Fehler beim Laden des Handys" } end

  alias = trim(alias)
  if #alias < 2 then
    return { error = "Alias muss mindestens 2 Zeichen haben" }
  end
  if #alias > 20 then
    return { error = "Alias darf maximal 20 Zeichen haben" }
  end

  dbExecute("UPDATE homelands_null_users SET alias = @alias WHERE id = @id", {
    ["@alias"] = alias,
    ["@id"] = user.id
  })

  return { alias = alias }
end)

-- Gruppen -------------------------------------------------------------------------

-- Letzte Nachricht + Ungelesen-Zaehler direkt mitladen
local GROUPS_SELECT = [[
  SELECT
    g.id, g.name, g.owner_id,
    (g.password IS NOT NULL AND g.password != '') AS has_password,
    (SELECT COUNT(*) FROM homelands_null_members m2 WHERE m2.group_id = g.id) AS member_count,
    (SELECT COUNT(*) FROM homelands_null_messages ms
      WHERE ms.group_id = g.id AND ms.created_at > m.last_read AND ms.user_id != @user_id) AS unread,
    (SELECT ms.content FROM homelands_null_messages ms
      WHERE ms.group_id = g.id ORDER BY ms.id DESC LIMIT 1) AS last_content,
    (SELECT u2.alias FROM homelands_null_messages ms
      JOIN homelands_null_users u2 ON ms.user_id = u2.id
      WHERE ms.group_id = g.id ORDER BY ms.id DESC LIMIT 1) AS last_alias,
    (SELECT UNIX_TIMESTAMP(ms.created_at) FROM homelands_null_messages ms
      WHERE ms.group_id = g.id ORDER BY ms.id DESC LIMIT 1) AS last_timestamp
  FROM homelands_null_members m
  JOIN homelands_null_groups g ON m.group_id = g.id
  WHERE m.user_id = @user_id
]]

local function formatGroup(row, userId)
  return {
    id = row.id,
    name = row.name,
    hasPassword = (row.has_password or 0) == 1,
    isOwner = row.owner_id == userId,
    members = row.member_count or 1,
    unread = row.unread or 0,
    lastMessage = row.last_content and {
      content = row.last_content,
      alias = row.last_alias,
      timestamp = row.last_timestamp
    } or nil
  }
end

Phone.API.RegisterServerEvent("nullchat:getGroups", function(src)
  local user = getIdentity(src)
  if not user then return {} end

  local rows = dbFetchAll(GROUPS_SELECT .. [[
    ORDER BY COALESCE(
      (SELECT MAX(ms3.created_at) FROM homelands_null_messages ms3 WHERE ms3.group_id = g.id),
      m.joined_at
    ) DESC
  ]], {
    ["@user_id"] = user.id
  })

  local groups = {}
  for _, row in ipairs(rows) do
    table.insert(groups, formatGroup(row, user.id))
  end

  return groups
end)

Phone.API.RegisterServerEvent("nullchat:createGroup", function(src, name, password)
  local user = getIdentity(src)
  if not user then return { error = "Fehler beim Laden des Handys" } end

  name = trim(name)
  if #name < 2 then
    return { error = "Gruppenname muss mindestens 2 Zeichen haben" }
  end
  if #name > 24 then
    return { error = "Gruppenname darf maximal 24 Zeichen haben" }
  end

  password = trim(password)
  if password ~= "" and #password < 3 then
    return { error = "Passwort muss mindestens 3 Zeichen haben" }
  end

  -- BINARY-Vergleich: Gross-/Kleinschreibung zaehlt ("Test" != "test")
  local exists = dbFetchScalar("SELECT COUNT(*) FROM homelands_null_groups WHERE BINARY name = @name", {
    ["@name"] = name
  }) > 0
  if exists then
    return { error = "Diese Gruppe existiert bereits" }
  end

  -- Leeres Passwort wird als '' gespeichert und ueberall als "kein Passwort" behandelt
  local groupId = dbInsert("INSERT INTO homelands_null_groups (name, password, owner_id) VALUES (@name, @password, @owner_id)", {
    ["@name"] = name,
    ["@password"] = password,
    ["@owner_id"] = user.id
  })

  dbExecute("INSERT INTO homelands_null_members (group_id, user_id) VALUES (@group_id, @user_id)", {
    ["@group_id"] = groupId,
    ["@user_id"] = user.id
  })

  return {
    group = {
      id = groupId,
      name = name,
      hasPassword = password ~= "",
      isOwner = true,
      members = 1,
      unread = 0
    }
  }
end)

Phone.API.RegisterServerEvent("nullchat:joinGroup", function(src, name, password)
  local user = getIdentity(src)
  if not user then return { error = "Fehler beim Laden des Handys" } end

  name = trim(name)
  if #name < 1 then
    return { error = "Gib einen Gruppennamen ein" }
  end

  -- Exakter Treffer noetig - Gross-/Kleinschreibung zaehlt!
  local rows = dbFetchAll("SELECT * FROM homelands_null_groups WHERE BINARY name = @name", {
    ["@name"] = name
  })
  local group = rows[1]
  if not group then
    return { error = "Keine Gruppe mit diesem Namen gefunden" }
  end

  if isMember(user.id, group.id) then
    return { error = "Du bist bereits Mitglied dieser Gruppe" }
  end

  if group.password and group.password ~= "" and group.password ~= password then
    return { error = "Falsches Passwort" }
  end

  dbExecute("INSERT INTO homelands_null_members (group_id, user_id) VALUES (@group_id, @user_id)", {
    ["@group_id"] = group.id,
    ["@user_id"] = user.id
  })

  local memberCount = dbFetchScalar("SELECT COUNT(*) FROM homelands_null_members WHERE group_id = @group_id", {
    ["@group_id"] = group.id
  })

  refreshGroupMembers(group.id)

  return {
    group = {
      id = group.id,
      name = group.name,
      hasPassword = group.password ~= nil and group.password ~= "",
      isOwner = group.owner_id == user.id,
      members = memberCount,
      unread = 0
    }
  }
end)

Phone.API.RegisterServerEvent("nullchat:leaveGroup", function(src, groupId)
  local user = getIdentity(src)
  if not user then return false end

  dbExecute("DELETE FROM homelands_null_members WHERE group_id = @group_id AND user_id = @user_id", {
    ["@group_id"] = groupId,
    ["@user_id"] = user.id
  })

  -- Leere Gruppen loeschen sich selbst (Nachrichten fallen per Foreign Key mit)
  local remaining = dbFetchScalar("SELECT COUNT(*) FROM homelands_null_members WHERE group_id = @group_id", {
    ["@group_id"] = groupId
  })
  if remaining == 0 then
    dbExecute("DELETE FROM homelands_null_groups WHERE id = @id", { ["@id"] = groupId })
  else
    refreshGroupMembers(groupId)
  end

  return true
end)

-- Nur der Ersteller darf die Gruppe komplett vernichten (fuer alle Mitglieder)
Phone.API.RegisterServerEvent("nullchat:deleteGroup", function(src, groupId)
  local user = getIdentity(src)
  if not user then return false end

  local ownerId = dbFetchScalar("SELECT owner_id FROM homelands_null_groups WHERE id = @id", {
    ["@id"] = groupId
  })
  if ownerId ~= user.id then return false end

  refreshGroupMembers(groupId)
  dbExecute("DELETE FROM homelands_null_groups WHERE id = @id", { ["@id"] = groupId })

  return true
end)

-- Nachrichten ------------------------------------------------------------------------

Phone.API.RegisterServerEvent("nullchat:getMessages", function(src, groupId)
  local user = getIdentity(src)
  if not user then return nil end
  if not isMember(user.id, groupId) then return nil end

  local rows = dbFetchAll([[
    SELECT * FROM (
      SELECT ms.id, ms.content, ms.user_id, u.alias, UNIX_TIMESTAMP(ms.created_at) AS timestamp
      FROM homelands_null_messages ms
      JOIN homelands_null_users u ON ms.user_id = u.id
      WHERE ms.group_id = @group_id
      ORDER BY ms.id DESC
      LIMIT 100
    ) sub ORDER BY sub.id ASC
  ]], { ["@group_id"] = groupId })

  local messages = {}
  for _, row in ipairs(rows) do
    table.insert(messages, {
      id = row.id,
      content = row.content,
      alias = row.alias,
      mine = row.user_id == user.id,
      timestamp = row.timestamp
    })
  end

  dbExecute("UPDATE homelands_null_members SET last_read = NOW() WHERE group_id = @group_id AND user_id = @user_id", {
    ["@group_id"] = groupId,
    ["@user_id"] = user.id
  })

  return messages
end)

Phone.API.RegisterServerEvent("nullchat:sendMessage", function(src, groupId, content)
  local user = getIdentity(src)
  if not user then return false end
  if not isMember(user.id, groupId) then return false end

  content = trim(content)
  if #content < 1 then return false end
  if #content > 500 then content = string.sub(content, 1, 500) end

  dbInsert("INSERT INTO homelands_null_messages (group_id, user_id, content) VALUES (@group_id, @user_id, @content)", {
    ["@group_id"] = groupId,
    ["@user_id"] = user.id,
    ["@content"] = content
  })

  dbExecute("UPDATE homelands_null_members SET last_read = NOW() WHERE group_id = @group_id AND user_id = @user_id", {
    ["@group_id"] = groupId,
    ["@user_id"] = user.id
  })

  -- Still & leise: nur ein Refresh fuer Online-Mitglieder, keine Push-Benachrichtigung
  refreshGroupMembers(groupId)

  return true
end)

Phone.API.RegisterServerEvent("nullchat:markRead", function(src, groupId)
  local user = getIdentity(src)
  if not user then return false end

  dbExecute("UPDATE homelands_null_members SET last_read = NOW() WHERE group_id = @group_id AND user_id = @user_id", {
    ["@group_id"] = groupId,
    ["@user_id"] = user.id
  })

  return true
end)
