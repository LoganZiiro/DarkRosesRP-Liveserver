-- Threadly App - Server
-- Datenbank-Helper -----------------------------------------------------------

local function generateUUID()
  local template = "xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx"
  return string.gsub(template, "[xy]", function(c)
    local v = (c == "x") and math.random(0, 0xf) or math.random(8, 0xb)
    return string.format("%x", v)
  end)
end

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

-- Account-Helper --------------------------------------------------------------

local function getAccountByUsername(username)
  local result = dbFetchAll("SELECT * FROM homelands_threadly_accounts WHERE username = @username", {
    ["@username"] = username
  })
  return result[1]
end

local function getAccountById(id)
  local result = dbFetchAll("SELECT * FROM homelands_threadly_accounts WHERE id = @id", {
    ["@id"] = id
  })
  return result[1]
end

local function formatAccount(dbAccount)
  return {
    id = dbAccount.id,
    username = dbAccount.username,
    display_name = dbAccount.display_name,
    avatar = dbAccount.avatar,
    banner = dbAccount.banner,
    bio = dbAccount.bio,
    verified = dbAccount.verified == 1,
    notify_new_posts = dbAccount.notify_new_posts ~= 0
  }
end

-- Liefert die Account-Daten des Spielers und aktualisiert sie aus der DB
local function getViewerAccount(src)
  local phone = GetPlayerPhone(src)
  if not phone then return nil end

  local account = phone.getAccount("threadly")
  if not account then return nil end

  local dbAccount = getAccountByUsername(account.username)
  if not dbAccount then
    phone.removeAccount("threadly")
    return nil
  end

  return dbAccount, phone
end

-- SQL-Filter: blendet Inhalte von Nutzern aus, die geblockt haben oder geblockt wurden
local BLOCK_FILTER = [[
  %s NOT IN (SELECT blocked_id FROM homelands_threadly_blocks WHERE blocker_id = @viewer)
  AND %s NOT IN (SELECT blocker_id FROM homelands_threadly_blocks WHERE blocked_id = @viewer)
]]

local function blockFilter(column)
  return string.format(BLOCK_FILTER, column, column)
end

local function isBlockedEitherWay(userA, userB)
  local count = dbFetchScalar([[
    SELECT COUNT(*) FROM homelands_threadly_blocks
    WHERE (blocker_id = @a AND blocked_id = @b) OR (blocker_id = @b AND blocked_id = @a)
  ]], { ["@a"] = userA, ["@b"] = userB })
  return count > 0
end

-- Benachrichtigungen -----------------------------------------------------------

local function notifyAccount(username, title, content, countBadge)
  for _, v in pairs(Phones) do
    local acc = v.getAccount("threadly")
    if acc and acc.username == username then
      if countBadge then
        if not acc.notifications then acc.notifications = 0 end
        acc.notifications = acc.notifications + 1
      end

      TriggerClientEvent("phone:notify", v.source, {
        app = "threadly",
        title = title,
        content = content,
        sound = "notify.mp3"
      })
    end
  end
end

-- Alle @Markierungen im Text benachrichtigen
local function notifyMentions(content, authorUsername)
  if not content then return end

  local notified = {}
  for mention in string.gmatch(content, "%f[@]@([%w_]+)") do
    mention = string.lower(mention)
    if mention ~= authorUsername and not notified[mention] then
      notified[mention] = true
      notifyAccount(mention, "@" .. authorUsername, "hat dich in einem Post markiert", true)
    end
  end
end

-- Sagt allen Clients, dass sie neu laden sollen (Filterung ist pro Nutzer)
local function broadcastRefresh(what)
  TriggerClientEvent("threadly:refresh", -1, what)
end

-- Account-System ----------------------------------------------------------------

Phone.API.RegisterServerEvent("threadly:getAccount", function(src)
  local dbAccount, phone = getViewerAccount(src)
  if not dbAccount then return nil end

  local account = formatAccount(dbAccount)
  phone.setAccount("threadly", account)
  return account
end)

Phone.API.RegisterServerEvent("threadly:create", function(src, username, password, displayName, avatar)
  local phone = GetPlayerPhone(src)
  if not phone then return { error = "Fehler beim Laden des Handys" } end

  username = username and username:lower():gsub("%s+", "") or ""
  if #username < 3 then
    return { error = "Benutzername muss mindestens 3 Zeichen haben" }
  end
  if not password or #password < 4 then
    return { error = "Passwort muss mindestens 4 Zeichen haben" }
  end

  local existing = getAccountByUsername(username)
  if existing then
    return { error = "Benutzername bereits vergeben" }
  end

  local linkedCount = dbFetchScalar("SELECT COUNT(*) FROM homelands_threadly_user_accounts WHERE identifier = @identifier", {
    ["@identifier"] = phone.identifier
  })
  if linkedCount >= 5 then
    return { error = "Maximale Anzahl an Accounts erreicht" }
  end

  local accountId = dbInsert("INSERT INTO homelands_threadly_accounts (username, password, display_name, avatar, creator) VALUES (@username, @password, @display_name, @avatar, @creator)", {
    ["@username"] = username,
    ["@password"] = password,
    ["@display_name"] = displayName or username,
    ["@avatar"] = avatar,
    ["@creator"] = phone.identifier
  })

  dbExecute("UPDATE homelands_threadly_user_accounts SET is_active = 0 WHERE identifier = @identifier", {
    ["@identifier"] = phone.identifier
  })
  dbExecute("INSERT INTO homelands_threadly_user_accounts (identifier, account_id, is_active) VALUES (@identifier, @account_id, 1)", {
    ["@identifier"] = phone.identifier,
    ["@account_id"] = accountId
  })

  local account = {
    id = accountId,
    username = username,
    display_name = displayName or username,
    avatar = avatar,
    banner = nil,
    bio = nil,
    verified = false
  }
  phone.setAccount("threadly", account)

  return { account = account }
end)

Phone.API.RegisterServerEvent("threadly:login", function(src, username, password)
  local phone = GetPlayerPhone(src)
  if not phone then return { error = "Fehler beim Laden des Handys" } end

  username = username and username:lower() or ""
  local dbAccount = getAccountByUsername(username)

  if not dbAccount or dbAccount.password ~= password then
    return { error = "Benutzername oder Passwort falsch" }
  end

  local isLinked = dbFetchScalar("SELECT COUNT(*) FROM homelands_threadly_user_accounts WHERE identifier = @identifier AND account_id = @account_id", {
    ["@identifier"] = phone.identifier,
    ["@account_id"] = dbAccount.id
  }) > 0

  if not isLinked then
    local linkedCount = dbFetchScalar("SELECT COUNT(*) FROM homelands_threadly_user_accounts WHERE identifier = @identifier", {
      ["@identifier"] = phone.identifier
    })
    if linkedCount >= 5 then
      return { error = "Maximale Anzahl an Accounts erreicht" }
    end
  end

  dbExecute("UPDATE homelands_threadly_user_accounts SET is_active = 0 WHERE identifier = @identifier", {
    ["@identifier"] = phone.identifier
  })

  if isLinked then
    dbExecute("UPDATE homelands_threadly_user_accounts SET is_active = 1 WHERE identifier = @identifier AND account_id = @account_id", {
      ["@identifier"] = phone.identifier,
      ["@account_id"] = dbAccount.id
    })
  else
    dbExecute("INSERT INTO homelands_threadly_user_accounts (identifier, account_id, is_active) VALUES (@identifier, @account_id, 1)", {
      ["@identifier"] = phone.identifier,
      ["@account_id"] = dbAccount.id
    })
  end

  local account = formatAccount(dbAccount)
  phone.setAccount("threadly", account)

  return { account = account }
end)

Phone.API.RegisterServerEvent("threadly:logout", function(src)
  local phone = GetPlayerPhone(src)
  if not phone then return end

  dbExecute("UPDATE homelands_threadly_user_accounts SET is_active = 0 WHERE identifier = @identifier", {
    ["@identifier"] = phone.identifier
  })

  phone.removeAccount("threadly")
  return true
end)

-- Multi-Account System
Phone.API.RegisterServerEvent("threadly:getUserAccounts", function(src)
  local phone = GetPlayerPhone(src)
  if not phone then return {} end

  local result = dbFetchAll([[
    SELECT a.id, a.username, a.display_name, a.avatar, a.verified, ua.is_active
    FROM homelands_threadly_accounts a
    JOIN homelands_threadly_user_accounts ua ON a.id = ua.account_id
    WHERE ua.identifier = @identifier
    ORDER BY ua.created_at ASC
  ]], {
    ["@identifier"] = phone.identifier
  })

  local accounts = {}
  for _, acc in ipairs(result) do
    table.insert(accounts, {
      id = acc.id,
      username = acc.username,
      display_name = acc.display_name,
      avatar = acc.avatar,
      verified = acc.verified == 1,
      is_active = acc.is_active == 1
    })
  end

  return accounts
end)

Phone.API.RegisterServerEvent("threadly:switchAccount", function(src, accountId)
  local phone = GetPlayerPhone(src)
  if not phone then return nil end

  -- Sicherstellen, dass der Account wirklich mit diesem Spieler verknuepft ist
  local isLinked = dbFetchScalar("SELECT COUNT(*) FROM homelands_threadly_user_accounts WHERE identifier = @identifier AND account_id = @account_id", {
    ["@identifier"] = phone.identifier,
    ["@account_id"] = accountId
  }) > 0
  if not isLinked then return nil end

  local dbAccount = getAccountById(accountId)
  if not dbAccount then return nil end

  dbExecute("UPDATE homelands_threadly_user_accounts SET is_active = 0 WHERE identifier = @identifier", {
    ["@identifier"] = phone.identifier
  })
  dbExecute("UPDATE homelands_threadly_user_accounts SET is_active = 1 WHERE identifier = @identifier AND account_id = @account_id", {
    ["@identifier"] = phone.identifier,
    ["@account_id"] = accountId
  })

  local account = formatAccount(dbAccount)
  phone.setAccount("threadly", account)

  return account
end)

Phone.API.RegisterServerEvent("threadly:removeLinkedAccount", function(src, accountId)
  local phone = GetPlayerPhone(src)
  if not phone then return false end

  local current = phone.getAccount("threadly")

  dbExecute("DELETE FROM homelands_threadly_user_accounts WHERE identifier = @identifier AND account_id = @account_id", {
    ["@identifier"] = phone.identifier,
    ["@account_id"] = accountId
  })

  -- Wenn der aktive Account entfernt wurde, ausloggen
  if current and current.id == accountId then
    phone.removeAccount("threadly")
    return "logout"
  end

  return true
end)

Phone.API.RegisterServerEvent("threadly:updateProfile", function(src, data)
  local dbAccount, phone = getViewerAccount(src)
  if not dbAccount then return nil end

  local displayName = data.display_name or dbAccount.display_name
  local avatar = data.avatar
  if avatar == "" then avatar = nil end
  local banner = data.banner
  if banner == "" then banner = nil end
  local bio = data.bio

  -- Nur aendern, wenn explizit mitgeschickt (verhindert versehentliches
  -- Zuruecksetzen beim normalen Profil-Speichern, das dieses Feld nicht kennt)
  local notifyPosts = dbAccount.notify_new_posts
  if data.notify_new_posts ~= nil then
    notifyPosts = (data.notify_new_posts == true or data.notify_new_posts == 1) and 1 or 0
  end

  dbExecute("UPDATE homelands_threadly_accounts SET display_name = @display_name, avatar = @avatar, banner = @banner, bio = @bio, notify_new_posts = @notify_new_posts WHERE id = @id", {
    ["@display_name"] = displayName,
    ["@avatar"] = avatar,
    ["@banner"] = banner,
    ["@bio"] = bio,
    ["@notify_new_posts"] = notifyPosts,
    ["@id"] = dbAccount.id
  })

  local account = formatAccount(dbAccount)
  account.display_name = displayName
  account.avatar = avatar
  account.banner = banner
  account.bio = bio
  account.notify_new_posts = notifyPosts ~= 0
  phone.setAccount("threadly", account)

  broadcastRefresh("feed")
  return account
end)

-- Badge / Benachrichtigungen -----------------------------------------------------

Phone.API.RegisterServerEvent("threadly:getNotifications", function(src)
  local phone = GetPlayerPhone(src)
  if not phone then return 0 end
  local account = phone.getAccount("threadly")
  if not account then return 0 end
  return account.notifications or 0
end)

Phone.API.RegisterServerEvent("threadly:markRead", function(src)
  local phone = GetPlayerPhone(src)
  if not phone then return end
  local account = phone.getAccount("threadly")
  if account then
    account.notifications = 0
  end
end)

-- Posts & Feed --------------------------------------------------------------------

-- Feed-Eintraege: fp = Feed-Zeile (Post oder Repost), p = eigentlicher Post-Inhalt
local FEED_SELECT = [[
  SELECT
    fp.id AS feed_id,
    fp.repost_of,
    UNIX_TIMESTAMP(fp.created_at) AS feed_timestamp,
    fa.username AS feed_username,
    fa.display_name AS feed_display_name,
    p.id, p.content, p.images, p.parent_post_id,
    UNIX_TIMESTAMP(p.created_at) AS created_timestamp,
    a.username, a.display_name, a.avatar, a.banner, a.verified,
    (SELECT COUNT(*) FROM homelands_threadly_likes l WHERE l.post_id = p.id) AS like_count,
    (SELECT COUNT(*) FROM homelands_threadly_posts r WHERE r.parent_post_id = p.id) AS reply_count,
    (SELECT COUNT(*) FROM homelands_threadly_posts r WHERE r.repost_of = p.id) AS repost_count,
    (SELECT COUNT(*) FROM homelands_threadly_likes l WHERE l.post_id = p.id AND l.user_id = @viewer) AS is_liked,
    (SELECT COUNT(*) FROM homelands_threadly_posts r WHERE r.repost_of = p.id AND r.user_id = @viewer) AS is_reposted
  FROM homelands_threadly_posts fp
  JOIN homelands_threadly_accounts fa ON fp.user_id = fa.id
  JOIN homelands_threadly_posts p ON p.id = COALESCE(fp.repost_of, fp.id)
  JOIN homelands_threadly_accounts a ON p.user_id = a.id
]]

local function formatPost(row)
  local repostedBy = nil
  if row.repost_of then
    repostedBy = {
      username = row.feed_username,
      display_name = row.feed_display_name
    }
  end

  return {
    feedId = row.feed_id,
    id = row.id,
    content = row.content or "",
    images = row.images and json.decode(row.images) or {},
    user = {
      username = row.username,
      display_name = row.display_name,
      avatar = row.avatar,
      banner = row.banner,
      verified = row.verified == 1
    },
    date = row.created_timestamp,
    likes = row.like_count or 0,
    replies = row.reply_count or 0,
    reposts = row.repost_count or 0,
    isLiked = (row.is_liked or 0) > 0,
    isReposted = (row.is_reposted or 0) > 0,
    repostedBy = repostedBy
  }
end

local function formatPosts(rows)
  local formatted = {}
  for _, row in ipairs(rows) do
    table.insert(formatted, formatPost(row))
  end
  return formatted
end

Phone.API.RegisterServerEvent("threadly:getFeed", function(src, offset)
  local dbAccount = getViewerAccount(src)
  if not dbAccount then return {} end

  local rows = dbFetchAll(FEED_SELECT .. [[
    WHERE fp.parent_post_id IS NULL
      AND ]] .. blockFilter("fp.user_id") .. [[
      AND ]] .. blockFilter("p.user_id") .. [[
    ORDER BY fp.created_at DESC
    LIMIT 50 OFFSET @offset
  ]], {
    ["@viewer"] = dbAccount.id,
    ["@offset"] = offset or 0
  })

  return formatPosts(rows)
end)

Phone.API.RegisterServerEvent("threadly:getFollowingFeed", function(src)
  local dbAccount = getViewerAccount(src)
  if not dbAccount then return {} end

  local rows = dbFetchAll(FEED_SELECT .. [[
    WHERE fp.parent_post_id IS NULL
      AND fp.user_id IN (SELECT following_id FROM homelands_threadly_follows WHERE follower_id = @viewer)
      AND ]] .. blockFilter("p.user_id") .. [[
    ORDER BY fp.created_at DESC
    LIMIT 50
  ]], {
    ["@viewer"] = dbAccount.id
  })

  return formatPosts(rows)
end)

Phone.API.RegisterServerEvent("threadly:getMentions", function(src)
  local dbAccount = getViewerAccount(src)
  if not dbAccount then return {} end

  local rows = dbFetchAll(FEED_SELECT .. [[
    WHERE fp.repost_of IS NULL
      AND p.content LIKE @mention
      AND p.user_id != @viewer
      AND ]] .. blockFilter("p.user_id") .. [[
    ORDER BY fp.created_at DESC
    LIMIT 50
  ]], {
    ["@viewer"] = dbAccount.id,
    ["@mention"] = "%@" .. dbAccount.username .. "%"
  })

  return formatPosts(rows)
end)

Phone.API.RegisterServerEvent("threadly:getUserPosts", function(src, username)
  local dbAccount = getViewerAccount(src)
  if not dbAccount then return {} end

  local target = getAccountByUsername(username)
  if not target then return {} end

  if isBlockedEitherWay(dbAccount.id, target.id) then return {} end

  local rows = dbFetchAll(FEED_SELECT .. [[
    WHERE fp.parent_post_id IS NULL
      AND fp.user_id = @user_id
      AND ]] .. blockFilter("p.user_id") .. [[
    ORDER BY fp.created_at DESC
    LIMIT 60
  ]], {
    ["@viewer"] = dbAccount.id,
    ["@user_id"] = target.id
  })

  return formatPosts(rows)
end)

Phone.API.RegisterServerEvent("threadly:createPost", function(src, data)
  local dbAccount = getViewerAccount(src)
  if not dbAccount then return false end

  local content = data.content or ""
  local images = data.images or {}
  if #content < 1 and #images < 1 then return false end
  if #content > 280 then content = string.sub(content, 1, 280) end

  local postId = data.id or generateUUID()
  local idExists = dbFetchScalar("SELECT COUNT(*) FROM homelands_threadly_posts WHERE id = @id", {
    ["@id"] = postId
  }) > 0
  if idExists then
    postId = generateUUID()
  end

  dbExecute("INSERT INTO homelands_threadly_posts (id, user_id, content, images) VALUES (@id, @user_id, @content, @images)", {
    ["@id"] = postId,
    ["@user_id"] = dbAccount.id,
    ["@content"] = content,
    ["@images"] = json.encode(images)
  })

  -- Follower benachrichtigen (nur die, die neue Beitraege nicht deaktiviert haben)
  local followers = dbFetchAll([[
    SELECT a.username FROM homelands_threadly_follows f
    JOIN homelands_threadly_accounts a ON f.follower_id = a.id
    WHERE f.following_id = @user_id AND a.notify_new_posts = 1
  ]], { ["@user_id"] = dbAccount.id })

  for _, follower in ipairs(followers) do
    notifyAccount(follower.username, "@" .. dbAccount.username, "hat einen neuen Beitrag veröffentlicht", true)
  end

  notifyMentions(content, dbAccount.username)
  broadcastRefresh("feed")
  return true
end)

Phone.API.RegisterServerEvent("threadly:deletePost", function(src, postId)
  local dbAccount = getViewerAccount(src)
  if not dbAccount then return false end

  -- Loescht auch Antworten und Reposts (Foreign Keys mit ON DELETE CASCADE)
  dbExecute("DELETE FROM homelands_threadly_posts WHERE id = @id AND user_id = @user_id", {
    ["@id"] = postId,
    ["@user_id"] = dbAccount.id
  })

  broadcastRefresh("feed")
  return true
end)

Phone.API.RegisterServerEvent("threadly:likePost", function(src, postId)
  local dbAccount = getViewerAccount(src)
  if not dbAccount then return nil end

  local isLiked = dbFetchScalar("SELECT COUNT(*) FROM homelands_threadly_likes WHERE post_id = @post_id AND user_id = @user_id", {
    ["@post_id"] = postId,
    ["@user_id"] = dbAccount.id
  }) > 0

  if isLiked then
    dbExecute("DELETE FROM homelands_threadly_likes WHERE post_id = @post_id AND user_id = @user_id", {
      ["@post_id"] = postId,
      ["@user_id"] = dbAccount.id
    })
  else
    dbExecute("INSERT IGNORE INTO homelands_threadly_likes (post_id, user_id) VALUES (@post_id, @user_id)", {
      ["@post_id"] = postId,
      ["@user_id"] = dbAccount.id
    })

    -- Post-Besitzer benachrichtigen
    local owner = dbFetchAll([[
      SELECT a.username FROM homelands_threadly_posts p
      JOIN homelands_threadly_accounts a ON p.user_id = a.id
      WHERE p.id = @post_id
    ]], { ["@post_id"] = postId })

    if owner[1] and owner[1].username ~= dbAccount.username then
      notifyAccount(owner[1].username, "@" .. dbAccount.username, "gefällt dein Post", false)
    end
  end

  local likes = dbFetchScalar("SELECT COUNT(*) FROM homelands_threadly_likes WHERE post_id = @post_id", {
    ["@post_id"] = postId
  })

  return { liked = not isLiked, likes = likes }
end)

Phone.API.RegisterServerEvent("threadly:repost", function(src, postId)
  local dbAccount = getViewerAccount(src)
  if not dbAccount then return nil end

  -- Nur Original-Posts koennen repostet werden
  local original = dbFetchAll("SELECT * FROM homelands_threadly_posts WHERE id = @id AND repost_of IS NULL", {
    ["@id"] = postId
  })
  if not original[1] then return nil end

  if original[1].user_id ~= dbAccount.id and isBlockedEitherWay(dbAccount.id, original[1].user_id) then
    return nil
  end

  local existing = dbFetchAll("SELECT id FROM homelands_threadly_posts WHERE repost_of = @post_id AND user_id = @user_id", {
    ["@post_id"] = postId,
    ["@user_id"] = dbAccount.id
  })

  local reposted
  if existing[1] then
    -- Repost entfernen
    dbExecute("DELETE FROM homelands_threadly_posts WHERE id = @id", {
      ["@id"] = existing[1].id
    })
    reposted = false
  else
    dbExecute("INSERT INTO homelands_threadly_posts (id, user_id, repost_of) VALUES (@id, @user_id, @repost_of)", {
      ["@id"] = generateUUID(),
      ["@user_id"] = dbAccount.id,
      ["@repost_of"] = postId
    })
    reposted = true

    -- Post-Besitzer benachrichtigen
    local owner = getAccountById(original[1].user_id)
    if owner and owner.username ~= dbAccount.username then
      notifyAccount(owner.username, "@" .. dbAccount.username, "hat deinen Post repostet", false)
    end
  end

  local reposts = dbFetchScalar("SELECT COUNT(*) FROM homelands_threadly_posts WHERE repost_of = @post_id", {
    ["@post_id"] = postId
  })

  broadcastRefresh("feed")
  return { reposted = reposted, reposts = reposts }
end)

-- Antworten / Kommentare -------------------------------------------------------------

Phone.API.RegisterServerEvent("threadly:getReplies", function(src, postId)
  local dbAccount = getViewerAccount(src)
  if not dbAccount then return {} end

  local rows = dbFetchAll(FEED_SELECT .. [[
    WHERE fp.parent_post_id = @post_id
      AND fp.repost_of IS NULL
      AND ]] .. blockFilter("fp.user_id") .. [[
    ORDER BY fp.created_at ASC
  ]], {
    ["@viewer"] = dbAccount.id,
    ["@post_id"] = postId
  })

  return formatPosts(rows)
end)

Phone.API.RegisterServerEvent("threadly:reply", function(src, postId, content, images)
  local dbAccount = getViewerAccount(src)
  if not dbAccount then return false end

  content = content or ""
  images = images or {}
  if #content < 1 and #images < 1 then return false end
  if #content > 280 then content = string.sub(content, 1, 280) end

  -- Antworten nur auf existierende Original-Posts
  local parent = dbFetchAll("SELECT * FROM homelands_threadly_posts WHERE id = @id", {
    ["@id"] = postId
  })
  if not parent[1] then return false end

  if parent[1].user_id ~= dbAccount.id and isBlockedEitherWay(dbAccount.id, parent[1].user_id) then
    return false
  end

  dbExecute("INSERT INTO homelands_threadly_posts (id, user_id, content, images, parent_post_id) VALUES (@id, @user_id, @content, @images, @parent_post_id)", {
    ["@id"] = generateUUID(),
    ["@user_id"] = dbAccount.id,
    ["@content"] = content,
    ["@images"] = json.encode(images),
    ["@parent_post_id"] = postId
  })

  -- Post-Besitzer benachrichtigen
  local owner = getAccountById(parent[1].user_id)
  if owner and owner.username ~= dbAccount.username then
    notifyAccount(owner.username, "@" .. dbAccount.username, "hat auf deinen Post geantwortet: " .. content, true)
  end

  notifyMentions(content, dbAccount.username)
  broadcastRefresh("comments")
  return true
end)

Phone.API.RegisterServerEvent("threadly:deleteReply", function(src, replyId)
  local dbAccount = getViewerAccount(src)
  if not dbAccount then return false end

  -- Eigene Antworten oder Antworten unter eigenen Posts duerfen geloescht werden
  dbExecute([[
    DELETE c FROM homelands_threadly_posts c
    LEFT JOIN homelands_threadly_posts p ON c.parent_post_id = p.id
    WHERE c.id = @id AND c.parent_post_id IS NOT NULL AND (c.user_id = @user_id OR p.user_id = @user_id)
  ]], {
    ["@id"] = replyId,
    ["@user_id"] = dbAccount.id
  })

  broadcastRefresh("comments")
  return true
end)

-- Profile, Follows, Blockieren, Suche ---------------------------------------------------

Phone.API.RegisterServerEvent("threadly:getProfile", function(src, username)
  local dbAccount = getViewerAccount(src)
  if not dbAccount then return nil end

  local target = getAccountByUsername(username)
  if not target then return nil end

  -- Wurde ich vom Ziel geblockt? Dann Profil nicht verfuegbar
  local blockedMe = dbFetchScalar("SELECT COUNT(*) FROM homelands_threadly_blocks WHERE blocker_id = @target AND blocked_id = @viewer", {
    ["@target"] = target.id,
    ["@viewer"] = dbAccount.id
  }) > 0
  if blockedMe then
    return { username = target.username, blockedMe = true }
  end

  local isBlocked = dbFetchScalar("SELECT COUNT(*) FROM homelands_threadly_blocks WHERE blocker_id = @viewer AND blocked_id = @target", {
    ["@viewer"] = dbAccount.id,
    ["@target"] = target.id
  }) > 0

  local followers = dbFetchScalar("SELECT COUNT(*) FROM homelands_threadly_follows WHERE following_id = @id", { ["@id"] = target.id })
  local following = dbFetchScalar("SELECT COUNT(*) FROM homelands_threadly_follows WHERE follower_id = @id", { ["@id"] = target.id })
  local postCount = dbFetchScalar("SELECT COUNT(*) FROM homelands_threadly_posts WHERE user_id = @id AND parent_post_id IS NULL AND repost_of IS NULL", { ["@id"] = target.id })

  local isFollowing = dbFetchScalar("SELECT COUNT(*) FROM homelands_threadly_follows WHERE follower_id = @viewer AND following_id = @target", {
    ["@viewer"] = dbAccount.id,
    ["@target"] = target.id
  }) > 0

  return {
    id = target.id,
    username = target.username,
    display_name = target.display_name,
    avatar = target.avatar,
    banner = target.banner,
    bio = target.bio,
    verified = target.verified == 1,
    followers = followers,
    following = following,
    posts = postCount,
    isFollowing = isFollowing,
    isBlocked = isBlocked,
    isOwn = target.id == dbAccount.id
  }
end)

Phone.API.RegisterServerEvent("threadly:follow", function(src, username)
  local dbAccount = getViewerAccount(src)
  if not dbAccount then return nil end

  local target = getAccountByUsername(username)
  if not target or target.id == dbAccount.id then return nil end

  if isBlockedEitherWay(dbAccount.id, target.id) then return nil end

  local isFollowing = dbFetchScalar("SELECT COUNT(*) FROM homelands_threadly_follows WHERE follower_id = @viewer AND following_id = @target", {
    ["@viewer"] = dbAccount.id,
    ["@target"] = target.id
  }) > 0

  if isFollowing then
    dbExecute("DELETE FROM homelands_threadly_follows WHERE follower_id = @viewer AND following_id = @target", {
      ["@viewer"] = dbAccount.id,
      ["@target"] = target.id
    })
    return { isFollowing = false }
  else
    dbExecute("INSERT IGNORE INTO homelands_threadly_follows (follower_id, following_id) VALUES (@viewer, @target)", {
      ["@viewer"] = dbAccount.id,
      ["@target"] = target.id
    })
    notifyAccount(target.username, "@" .. dbAccount.username, "folgt dir jetzt", false)
    return { isFollowing = true }
  end
end)

Phone.API.RegisterServerEvent("threadly:block", function(src, username)
  local dbAccount = getViewerAccount(src)
  if not dbAccount then return nil end

  local target = getAccountByUsername(username)
  if not target or target.id == dbAccount.id then return nil end

  local isBlocked = dbFetchScalar("SELECT COUNT(*) FROM homelands_threadly_blocks WHERE blocker_id = @viewer AND blocked_id = @target", {
    ["@viewer"] = dbAccount.id,
    ["@target"] = target.id
  }) > 0

  if isBlocked then
    dbExecute("DELETE FROM homelands_threadly_blocks WHERE blocker_id = @viewer AND blocked_id = @target", {
      ["@viewer"] = dbAccount.id,
      ["@target"] = target.id
    })
    broadcastRefresh("feed")
    return { isBlocked = false }
  else
    dbExecute("INSERT IGNORE INTO homelands_threadly_blocks (blocker_id, blocked_id) VALUES (@viewer, @target)", {
      ["@viewer"] = dbAccount.id,
      ["@target"] = target.id
    })

    -- Beim Blockieren entfolgen sich beide automatisch
    dbExecute([[
      DELETE FROM homelands_threadly_follows
      WHERE (follower_id = @viewer AND following_id = @target)
         OR (follower_id = @target AND following_id = @viewer)
    ]], {
      ["@viewer"] = dbAccount.id,
      ["@target"] = target.id
    })

    broadcastRefresh("feed")
    return { isBlocked = true }
  end
end)

Phone.API.RegisterServerEvent("threadly:getBlockedUsers", function(src)
  local dbAccount = getViewerAccount(src)
  if not dbAccount then return {} end

  local blocked = dbFetchAll([[
    SELECT a.id, a.username, a.display_name, a.avatar, a.verified
    FROM homelands_threadly_blocks b
    JOIN homelands_threadly_accounts a ON b.blocked_id = a.id
    WHERE b.blocker_id = @viewer
    ORDER BY b.created_at DESC
  ]], { ["@viewer"] = dbAccount.id })

  local formatted = {}
  for _, user in ipairs(blocked) do
    table.insert(formatted, {
      id = user.id,
      username = user.username,
      display_name = user.display_name,
      avatar = user.avatar,
      verified = user.verified == 1
    })
  end

  return formatted
end)

Phone.API.RegisterServerEvent("threadly:search", function(src, query)
  local dbAccount = getViewerAccount(src)
  if not dbAccount then return {} end

  if not query or #query < 1 then return {} end

  local users = dbFetchAll([[
    SELECT a.id, a.username, a.display_name, a.avatar, a.verified,
      (SELECT COUNT(*) FROM homelands_threadly_follows f WHERE f.following_id = a.id) AS followers
    FROM homelands_threadly_accounts a
    WHERE (a.username LIKE @query OR a.display_name LIKE @query)
      AND ]] .. blockFilter("a.id") .. [[
    ORDER BY followers DESC
    LIMIT 20
  ]], {
    ["@query"] = "%" .. query .. "%",
    ["@viewer"] = dbAccount.id
  })

  local formatted = {}
  for _, user in ipairs(users) do
    table.insert(formatted, {
      id = user.id,
      username = user.username,
      display_name = user.display_name,
      avatar = user.avatar,
      verified = user.verified == 1,
      followers = user.followers or 0
    })
  end

  return formatted
end)
