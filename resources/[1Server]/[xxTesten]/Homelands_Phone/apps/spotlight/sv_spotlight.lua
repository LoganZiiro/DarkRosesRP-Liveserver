-- Spotlight App - Server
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
  local result = dbFetchAll("SELECT * FROM homelands_spotlight_accounts WHERE username = @username", {
    ["@username"] = username
  })
  return result[1]
end

local function getAccountById(id)
  local result = dbFetchAll("SELECT * FROM homelands_spotlight_accounts WHERE id = @id", {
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
    bio = dbAccount.bio,
    verified = dbAccount.verified == 1,
    notify_new_posts = dbAccount.notify_new_posts ~= 0
  }
end

-- Liefert die Account-Daten des Spielers und aktualisiert sie aus der DB
local function getViewerAccount(src)
  local phone = GetPlayerPhone(src)
  if not phone then return nil end

  local account = phone.getAccount("spotlight")
  if not account then return nil end

  local dbAccount = getAccountByUsername(account.username)
  if not dbAccount then
    phone.removeAccount("spotlight")
    return nil
  end

  return dbAccount, phone
end

-- SQL-Filter: blendet Inhalte von Nutzern aus, die geblockt haben oder geblockt wurden
local BLOCK_FILTER = [[
  %s NOT IN (SELECT blocked_id FROM homelands_spotlight_blocks WHERE blocker_id = @viewer)
  AND %s NOT IN (SELECT blocker_id FROM homelands_spotlight_blocks WHERE blocked_id = @viewer)
]]

local function blockFilter(column)
  return string.format(BLOCK_FILTER, column, column)
end

local function isBlockedEitherWay(userA, userB)
  local count = dbFetchScalar([[
    SELECT COUNT(*) FROM homelands_spotlight_blocks
    WHERE (blocker_id = @a AND blocked_id = @b) OR (blocker_id = @b AND blocked_id = @a)
  ]], { ["@a"] = userA, ["@b"] = userB })
  return count > 0
end

-- Benachrichtigungen -----------------------------------------------------------

local function notifyAccount(username, title, content)
  for _, v in pairs(Phones) do
    local acc = v.getAccount("spotlight")
    if acc and acc.username == username then
      if not acc.notifications then acc.notifications = 0 end
      acc.notifications = acc.notifications + 1

      TriggerClientEvent("phone:notify", v.source, {
        app = "spotlight",
        title = title,
        content = content,
        sound = "notify.mp3"
      })
    end
  end
end

-- Sagt allen Clients, dass sie ihren Feed neu laden sollen (Filterung ist pro Nutzer)
local function broadcastRefresh(what)
  TriggerClientEvent("spotlight:refresh", -1, what)
end

-- Account-System ----------------------------------------------------------------

Phone.API.RegisterServerEvent("spotlight:getAccount", function(src)
  local dbAccount, phone = getViewerAccount(src)
  if not dbAccount then return nil end

  local account = formatAccount(dbAccount)
  phone.setAccount("spotlight", account)
  return account
end)

Phone.API.RegisterServerEvent("spotlight:create", function(src, username, password, displayName, avatar)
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

  local linkedCount = dbFetchScalar("SELECT COUNT(*) FROM homelands_spotlight_user_accounts WHERE identifier = @identifier", {
    ["@identifier"] = phone.identifier
  })
  if linkedCount >= 5 then
    return { error = "Maximale Anzahl an Accounts erreicht" }
  end

  local accountId = dbInsert("INSERT INTO homelands_spotlight_accounts (username, password, display_name, avatar, creator) VALUES (@username, @password, @display_name, @avatar, @creator)", {
    ["@username"] = username,
    ["@password"] = password,
    ["@display_name"] = displayName or username,
    ["@avatar"] = avatar,
    ["@creator"] = phone.identifier
  })

  dbExecute("UPDATE homelands_spotlight_user_accounts SET is_active = 0 WHERE identifier = @identifier", {
    ["@identifier"] = phone.identifier
  })
  dbExecute("INSERT INTO homelands_spotlight_user_accounts (identifier, account_id, is_active) VALUES (@identifier, @account_id, 1)", {
    ["@identifier"] = phone.identifier,
    ["@account_id"] = accountId
  })

  local account = {
    id = accountId,
    username = username,
    display_name = displayName or username,
    avatar = avatar,
    bio = nil,
    verified = false
  }
  phone.setAccount("spotlight", account)

  return { account = account }
end)

Phone.API.RegisterServerEvent("spotlight:login", function(src, username, password)
  local phone = GetPlayerPhone(src)
  if not phone then return { error = "Fehler beim Laden des Handys" } end

  username = username and username:lower() or ""
  local dbAccount = getAccountByUsername(username)

  if not dbAccount or dbAccount.password ~= password then
    return { error = "Benutzername oder Passwort falsch" }
  end

  local isLinked = dbFetchScalar("SELECT COUNT(*) FROM homelands_spotlight_user_accounts WHERE identifier = @identifier AND account_id = @account_id", {
    ["@identifier"] = phone.identifier,
    ["@account_id"] = dbAccount.id
  }) > 0

  if not isLinked then
    local linkedCount = dbFetchScalar("SELECT COUNT(*) FROM homelands_spotlight_user_accounts WHERE identifier = @identifier", {
      ["@identifier"] = phone.identifier
    })
    if linkedCount >= 5 then
      return { error = "Maximale Anzahl an Accounts erreicht" }
    end
  end

  dbExecute("UPDATE homelands_spotlight_user_accounts SET is_active = 0 WHERE identifier = @identifier", {
    ["@identifier"] = phone.identifier
  })

  if isLinked then
    dbExecute("UPDATE homelands_spotlight_user_accounts SET is_active = 1 WHERE identifier = @identifier AND account_id = @account_id", {
      ["@identifier"] = phone.identifier,
      ["@account_id"] = dbAccount.id
    })
  else
    dbExecute("INSERT INTO homelands_spotlight_user_accounts (identifier, account_id, is_active) VALUES (@identifier, @account_id, 1)", {
      ["@identifier"] = phone.identifier,
      ["@account_id"] = dbAccount.id
    })
  end

  local account = formatAccount(dbAccount)
  phone.setAccount("spotlight", account)

  return { account = account }
end)

Phone.API.RegisterServerEvent("spotlight:logout", function(src)
  local phone = GetPlayerPhone(src)
  if not phone then return end

  dbExecute("UPDATE homelands_spotlight_user_accounts SET is_active = 0 WHERE identifier = @identifier", {
    ["@identifier"] = phone.identifier
  })

  phone.removeAccount("spotlight")
  return true
end)

-- Multi-Account System
Phone.API.RegisterServerEvent("spotlight:getUserAccounts", function(src)
  local phone = GetPlayerPhone(src)
  if not phone then return {} end

  local result = dbFetchAll([[
    SELECT a.id, a.username, a.display_name, a.avatar, a.verified, ua.is_active
    FROM homelands_spotlight_accounts a
    JOIN homelands_spotlight_user_accounts ua ON a.id = ua.account_id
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

Phone.API.RegisterServerEvent("spotlight:switchAccount", function(src, accountId)
  local phone = GetPlayerPhone(src)
  if not phone then return nil end

  -- Sicherstellen, dass der Account wirklich mit diesem Spieler verknuepft ist
  local isLinked = dbFetchScalar("SELECT COUNT(*) FROM homelands_spotlight_user_accounts WHERE identifier = @identifier AND account_id = @account_id", {
    ["@identifier"] = phone.identifier,
    ["@account_id"] = accountId
  }) > 0
  if not isLinked then return nil end

  local dbAccount = getAccountById(accountId)
  if not dbAccount then return nil end

  dbExecute("UPDATE homelands_spotlight_user_accounts SET is_active = 0 WHERE identifier = @identifier", {
    ["@identifier"] = phone.identifier
  })
  dbExecute("UPDATE homelands_spotlight_user_accounts SET is_active = 1 WHERE identifier = @identifier AND account_id = @account_id", {
    ["@identifier"] = phone.identifier,
    ["@account_id"] = accountId
  })

  local account = formatAccount(dbAccount)
  phone.setAccount("spotlight", account)

  return account
end)

Phone.API.RegisterServerEvent("spotlight:removeLinkedAccount", function(src, accountId)
  local phone = GetPlayerPhone(src)
  if not phone then return false end

  local current = phone.getAccount("spotlight")

  dbExecute("DELETE FROM homelands_spotlight_user_accounts WHERE identifier = @identifier AND account_id = @account_id", {
    ["@identifier"] = phone.identifier,
    ["@account_id"] = accountId
  })

  -- Wenn der aktive Account entfernt wurde, ausloggen
  if current and current.id == accountId then
    phone.removeAccount("spotlight")
    return "logout"
  end

  return true
end)

Phone.API.RegisterServerEvent("spotlight:updateProfile", function(src, data)
  local dbAccount, phone = getViewerAccount(src)
  if not dbAccount then return nil end

  local displayName = data.display_name or dbAccount.display_name
  local avatar = data.avatar
  if avatar == "" then avatar = nil end
  local bio = data.bio

  -- Nur aendern, wenn explizit mitgeschickt (verhindert versehentliches
  -- Zuruecksetzen beim normalen Profil-Speichern, das dieses Feld nicht kennt)
  local notifyPosts = dbAccount.notify_new_posts
  if data.notify_new_posts ~= nil then
    notifyPosts = (data.notify_new_posts == true or data.notify_new_posts == 1) and 1 or 0
  end

  dbExecute("UPDATE homelands_spotlight_accounts SET display_name = @display_name, avatar = @avatar, bio = @bio, notify_new_posts = @notify_new_posts WHERE id = @id", {
    ["@display_name"] = displayName,
    ["@avatar"] = avatar,
    ["@bio"] = bio,
    ["@notify_new_posts"] = notifyPosts,
    ["@id"] = dbAccount.id
  })

  local account = formatAccount(dbAccount)
  account.display_name = displayName
  account.avatar = avatar
  account.bio = bio
  account.notify_new_posts = notifyPosts ~= 0
  phone.setAccount("spotlight", account)

  return account
end)

-- Badge / Benachrichtigungen -----------------------------------------------------

Phone.API.RegisterServerEvent("spotlight:getNotifications", function(src)
  local phone = GetPlayerPhone(src)
  if not phone then return 0 end
  local account = phone.getAccount("spotlight")
  if not account then return 0 end
  return account.notifications or 0
end)

Phone.API.RegisterServerEvent("spotlight:markRead", function(src)
  local phone = GetPlayerPhone(src)
  if not phone then return end
  local account = phone.getAccount("spotlight")
  if account then
    account.notifications = 0
  end
end)

-- Posts & Feed --------------------------------------------------------------------

local function formatPost(post)
  return {
    id = post.id,
    caption = post.caption,
    images = post.images and json.decode(post.images) or {},
    user = {
      id = post.user_id,
      username = post.username,
      display_name = post.display_name,
      avatar = post.avatar,
      verified = post.verified == 1
    },
    date = post.created_timestamp,
    likes = post.like_count or 0,
    comments = post.comment_count or 0,
    isLiked = (post.is_liked or 0) > 0
  }
end

local POST_SELECT = [[
  SELECT p.*, a.username, a.display_name, a.avatar, a.verified,
    (SELECT COUNT(*) FROM homelands_spotlight_likes l WHERE l.post_id = p.id) AS like_count,
    (SELECT COUNT(*) FROM homelands_spotlight_comments c WHERE c.post_id = p.id) AS comment_count,
    (SELECT COUNT(*) FROM homelands_spotlight_likes l WHERE l.post_id = p.id AND l.user_id = @viewer) AS is_liked,
    UNIX_TIMESTAMP(p.created_at) AS created_timestamp
  FROM homelands_spotlight_posts p
  JOIN homelands_spotlight_accounts a ON p.user_id = a.id
]]

Phone.API.RegisterServerEvent("spotlight:getFeed", function(src, offset)
  local dbAccount = getViewerAccount(src)
  if not dbAccount then return {} end

  local posts = dbFetchAll(POST_SELECT .. [[
    WHERE ]] .. blockFilter("p.user_id") .. [[
    ORDER BY p.created_at DESC
    LIMIT 50 OFFSET @offset
  ]], {
    ["@viewer"] = dbAccount.id,
    ["@offset"] = offset or 0
  })

  local formatted = {}
  for _, post in ipairs(posts) do
    table.insert(formatted, formatPost(post))
  end

  return formatted
end)

Phone.API.RegisterServerEvent("spotlight:getUserPosts", function(src, username)
  local dbAccount = getViewerAccount(src)
  if not dbAccount then return {} end

  local target = getAccountByUsername(username)
  if not target then return {} end

  if isBlockedEitherWay(dbAccount.id, target.id) then return {} end

  local posts = dbFetchAll(POST_SELECT .. [[
    WHERE p.user_id = @user_id
    ORDER BY p.created_at DESC
    LIMIT 60
  ]], {
    ["@viewer"] = dbAccount.id,
    ["@user_id"] = target.id
  })

  local formatted = {}
  for _, post in ipairs(posts) do
    table.insert(formatted, formatPost(post))
  end

  return formatted
end)

Phone.API.RegisterServerEvent("spotlight:createPost", function(src, data)
  local dbAccount = getViewerAccount(src)
  if not dbAccount then return false end

  if not data.images or #data.images < 1 then return false end

  local postId = data.id or generateUUID()
  local idExists = dbFetchScalar("SELECT COUNT(*) FROM homelands_spotlight_posts WHERE id = @id", {
    ["@id"] = postId
  }) > 0
  if idExists then
    postId = generateUUID()
  end

  dbExecute("INSERT INTO homelands_spotlight_posts (id, user_id, caption, images) VALUES (@id, @user_id, @caption, @images)", {
    ["@id"] = postId,
    ["@user_id"] = dbAccount.id,
    ["@caption"] = data.caption or "",
    ["@images"] = json.encode(data.images)
  })

  -- Follower benachrichtigen (nur die, die neue Beitraege nicht deaktiviert haben)
  local followers = dbFetchAll([[
    SELECT a.username FROM homelands_spotlight_follows f
    JOIN homelands_spotlight_accounts a ON f.follower_id = a.id
    WHERE f.following_id = @user_id AND a.notify_new_posts = 1
  ]], { ["@user_id"] = dbAccount.id })

  for _, follower in ipairs(followers) do
    notifyAccount(follower.username, dbAccount.username, "hat einen neuen Beitrag gepostet")
  end

  broadcastRefresh("feed")
  return true
end)

Phone.API.RegisterServerEvent("spotlight:deletePost", function(src, postId)
  local dbAccount = getViewerAccount(src)
  if not dbAccount then return false end

  dbExecute("DELETE FROM homelands_spotlight_posts WHERE id = @id AND user_id = @user_id", {
    ["@id"] = postId,
    ["@user_id"] = dbAccount.id
  })

  broadcastRefresh("feed")
  return true
end)

Phone.API.RegisterServerEvent("spotlight:likePost", function(src, postId)
  local dbAccount = getViewerAccount(src)
  if not dbAccount then return nil end

  local isLiked = dbFetchScalar("SELECT COUNT(*) FROM homelands_spotlight_likes WHERE post_id = @post_id AND user_id = @user_id", {
    ["@post_id"] = postId,
    ["@user_id"] = dbAccount.id
  }) > 0

  if isLiked then
    dbExecute("DELETE FROM homelands_spotlight_likes WHERE post_id = @post_id AND user_id = @user_id", {
      ["@post_id"] = postId,
      ["@user_id"] = dbAccount.id
    })
  else
    dbExecute("INSERT IGNORE INTO homelands_spotlight_likes (post_id, user_id) VALUES (@post_id, @user_id)", {
      ["@post_id"] = postId,
      ["@user_id"] = dbAccount.id
    })

    -- Post-Besitzer benachrichtigen
    local owner = dbFetchAll([[
      SELECT a.username FROM homelands_spotlight_posts p
      JOIN homelands_spotlight_accounts a ON p.user_id = a.id
      WHERE p.id = @post_id
    ]], { ["@post_id"] = postId })

    if owner[1] and owner[1].username ~= dbAccount.username then
      notifyAccount(owner[1].username, dbAccount.username, "gefällt dein Beitrag")
    end
  end

  local likes = dbFetchScalar("SELECT COUNT(*) FROM homelands_spotlight_likes WHERE post_id = @post_id", {
    ["@post_id"] = postId
  })

  return { liked = not isLiked, likes = likes }
end)

-- Kommentare -----------------------------------------------------------------------

Phone.API.RegisterServerEvent("spotlight:getComments", function(src, postId)
  local dbAccount = getViewerAccount(src)
  if not dbAccount then return {} end

  local comments = dbFetchAll([[
    SELECT c.*, a.username, a.display_name, a.avatar, a.verified,
      (SELECT COUNT(*) FROM homelands_spotlight_comment_likes cl WHERE cl.comment_id = c.id) AS like_count,
      (SELECT COUNT(*) FROM homelands_spotlight_comment_likes cl WHERE cl.comment_id = c.id AND cl.user_id = @viewer) AS is_liked,
      UNIX_TIMESTAMP(c.created_at) AS created_timestamp
    FROM homelands_spotlight_comments c
    JOIN homelands_spotlight_accounts a ON c.user_id = a.id
    WHERE c.post_id = @post_id
      AND ]] .. blockFilter("c.user_id") .. [[
    ORDER BY c.created_at ASC
  ]], {
    ["@post_id"] = postId,
    ["@viewer"] = dbAccount.id
  })

  local formatted = {}
  for _, comment in ipairs(comments) do
    table.insert(formatted, {
      id = comment.id,
      content = comment.content,
      user = {
        id = comment.user_id,
        username = comment.username,
        display_name = comment.display_name,
        avatar = comment.avatar,
        verified = comment.verified == 1
      },
      date = comment.created_timestamp,
      likes = comment.like_count or 0,
      isLiked = (comment.is_liked or 0) > 0
    })
  end

  return formatted
end)

Phone.API.RegisterServerEvent("spotlight:addComment", function(src, postId, content)
  local dbAccount = getViewerAccount(src)
  if not dbAccount then return false end

  if not content or #content < 1 then return false end

  dbExecute("INSERT INTO homelands_spotlight_comments (id, post_id, user_id, content) VALUES (@id, @post_id, @user_id, @content)", {
    ["@id"] = generateUUID(),
    ["@post_id"] = postId,
    ["@user_id"] = dbAccount.id,
    ["@content"] = content
  })

  -- Post-Besitzer benachrichtigen
  local owner = dbFetchAll([[
    SELECT a.username FROM homelands_spotlight_posts p
    JOIN homelands_spotlight_accounts a ON p.user_id = a.id
    WHERE p.id = @post_id
  ]], { ["@post_id"] = postId })

  if owner[1] and owner[1].username ~= dbAccount.username then
    notifyAccount(owner[1].username, dbAccount.username, "hat deinen Beitrag kommentiert: " .. content)
  end

  broadcastRefresh("comments")
  return true
end)

Phone.API.RegisterServerEvent("spotlight:deleteComment", function(src, commentId)
  local dbAccount = getViewerAccount(src)
  if not dbAccount then return false end

  -- Eigene Kommentare oder Kommentare unter eigenen Posts duerfen geloescht werden
  dbExecute([[
    DELETE c FROM homelands_spotlight_comments c
    LEFT JOIN homelands_spotlight_posts p ON c.post_id = p.id
    WHERE c.id = @id AND (c.user_id = @user_id OR p.user_id = @user_id)
  ]], {
    ["@id"] = commentId,
    ["@user_id"] = dbAccount.id
  })

  broadcastRefresh("comments")
  return true
end)

Phone.API.RegisterServerEvent("spotlight:likeComment", function(src, commentId)
  local dbAccount = getViewerAccount(src)
  if not dbAccount then return nil end

  local isLiked = dbFetchScalar("SELECT COUNT(*) FROM homelands_spotlight_comment_likes WHERE comment_id = @comment_id AND user_id = @user_id", {
    ["@comment_id"] = commentId,
    ["@user_id"] = dbAccount.id
  }) > 0

  if isLiked then
    dbExecute("DELETE FROM homelands_spotlight_comment_likes WHERE comment_id = @comment_id AND user_id = @user_id", {
      ["@comment_id"] = commentId,
      ["@user_id"] = dbAccount.id
    })
  else
    dbExecute("INSERT IGNORE INTO homelands_spotlight_comment_likes (comment_id, user_id) VALUES (@comment_id, @user_id)", {
      ["@comment_id"] = commentId,
      ["@user_id"] = dbAccount.id
    })
  end

  local likes = dbFetchScalar("SELECT COUNT(*) FROM homelands_spotlight_comment_likes WHERE comment_id = @comment_id", {
    ["@comment_id"] = commentId
  })

  return { liked = not isLiked, likes = likes }
end)

-- Stories -----------------------------------------------------------------------------

Phone.API.RegisterServerEvent("spotlight:getStories", function(src)
  local dbAccount = getViewerAccount(src)
  if not dbAccount then return {} end

  local stories = dbFetchAll([[
    SELECT s.*, a.username, a.display_name, a.avatar, a.verified,
      UNIX_TIMESTAMP(s.created_at) AS created_timestamp,
      (SELECT COUNT(*) FROM homelands_spotlight_story_views v WHERE v.story_id = s.id AND v.user_id = @viewer) AS seen,
      (SELECT COUNT(*) FROM homelands_spotlight_story_views v WHERE v.story_id = s.id) AS view_count
    FROM homelands_spotlight_stories s
    JOIN homelands_spotlight_accounts a ON s.user_id = a.id
    WHERE s.created_at > DATE_SUB(NOW(), INTERVAL 24 HOUR)
      AND ]] .. blockFilter("s.user_id") .. [[
    ORDER BY s.created_at ASC
  ]], {
    ["@viewer"] = dbAccount.id
  })

  -- Nach Nutzer gruppieren
  local grouped = {}
  local order = {}

  for _, story in ipairs(stories) do
    if not grouped[story.user_id] then
      grouped[story.user_id] = {
        user = {
          id = story.user_id,
          username = story.username,
          display_name = story.display_name,
          avatar = story.avatar,
          verified = story.verified == 1
        },
        isOwn = story.user_id == dbAccount.id,
        allSeen = true,
        stories = {}
      }
      table.insert(order, story.user_id)
    end

    local seen = (story.seen or 0) > 0
    if not seen then
      grouped[story.user_id].allSeen = false
    end

    table.insert(grouped[story.user_id].stories, {
      id = story.id,
      image = story.image,
      caption = story.caption,
      date = story.created_timestamp,
      seen = seen,
      views = story.view_count or 0
    })
  end

  -- Sortierung: eigene Story zuerst, dann ungesehene, dann gesehene
  local result = {}
  for _, userId in ipairs(order) do
    table.insert(result, grouped[userId])
  end

  table.sort(result, function(a, b)
    if a.isOwn ~= b.isOwn then return a.isOwn end
    if a.allSeen ~= b.allSeen then return not a.allSeen end
    return false
  end)

  return result
end)

Phone.API.RegisterServerEvent("spotlight:createStory", function(src, data)
  local dbAccount = getViewerAccount(src)
  if not dbAccount then return false end

  if not data.image or #data.image < 1 then return false end

  dbExecute("INSERT INTO homelands_spotlight_stories (id, user_id, image, caption) VALUES (@id, @user_id, @image, @caption)", {
    ["@id"] = generateUUID(),
    ["@user_id"] = dbAccount.id,
    ["@image"] = data.image,
    ["@caption"] = data.caption
  })

  broadcastRefresh("stories")
  return true
end)

Phone.API.RegisterServerEvent("spotlight:deleteStory", function(src, storyId)
  local dbAccount = getViewerAccount(src)
  if not dbAccount then return false end

  dbExecute("DELETE FROM homelands_spotlight_stories WHERE id = @id AND user_id = @user_id", {
    ["@id"] = storyId,
    ["@user_id"] = dbAccount.id
  })

  broadcastRefresh("stories")
  return true
end)

Phone.API.RegisterServerEvent("spotlight:viewStory", function(src, storyId)
  local dbAccount = getViewerAccount(src)
  if not dbAccount then return end

  dbExecute("INSERT IGNORE INTO homelands_spotlight_story_views (story_id, user_id) VALUES (@story_id, @user_id)", {
    ["@story_id"] = storyId,
    ["@user_id"] = dbAccount.id
  })
end)

Phone.API.RegisterServerEvent("spotlight:getStoryViewers", function(src, storyId)
  local dbAccount = getViewerAccount(src)
  if not dbAccount then return {} end

  -- Nur der Besitzer darf die Gesehen-Liste abrufen
  local isOwner = dbFetchScalar("SELECT COUNT(*) FROM homelands_spotlight_stories WHERE id = @id AND user_id = @user_id", {
    ["@id"] = storyId,
    ["@user_id"] = dbAccount.id
  }) > 0
  if not isOwner then return {} end

  local viewers = dbFetchAll([[
    SELECT a.id, a.username, a.display_name, a.avatar, a.verified
    FROM homelands_spotlight_story_views v
    JOIN homelands_spotlight_accounts a ON v.user_id = a.id
    WHERE v.story_id = @story_id
    ORDER BY v.created_at DESC
  ]], { ["@story_id"] = storyId })

  local formatted = {}
  for _, viewer in ipairs(viewers) do
    table.insert(formatted, {
      id = viewer.id,
      username = viewer.username,
      display_name = viewer.display_name,
      avatar = viewer.avatar,
      verified = viewer.verified == 1
    })
  end

  return formatted
end)

-- Profile, Follows, Suche ---------------------------------------------------------------

Phone.API.RegisterServerEvent("spotlight:getProfile", function(src, username)
  local dbAccount = getViewerAccount(src)
  if not dbAccount then return nil end

  local target = getAccountByUsername(username)
  if not target then return nil end

  -- Wurde ich vom Ziel geblockt? Dann Profil nicht verfuegbar
  local blockedMe = dbFetchScalar("SELECT COUNT(*) FROM homelands_spotlight_blocks WHERE blocker_id = @target AND blocked_id = @viewer", {
    ["@target"] = target.id,
    ["@viewer"] = dbAccount.id
  }) > 0
  if blockedMe then
    return { username = target.username, blockedMe = true }
  end

  local isBlocked = dbFetchScalar("SELECT COUNT(*) FROM homelands_spotlight_blocks WHERE blocker_id = @viewer AND blocked_id = @target", {
    ["@viewer"] = dbAccount.id,
    ["@target"] = target.id
  }) > 0

  local followers = dbFetchScalar("SELECT COUNT(*) FROM homelands_spotlight_follows WHERE following_id = @id", { ["@id"] = target.id })
  local following = dbFetchScalar("SELECT COUNT(*) FROM homelands_spotlight_follows WHERE follower_id = @id", { ["@id"] = target.id })
  local postCount = dbFetchScalar("SELECT COUNT(*) FROM homelands_spotlight_posts WHERE user_id = @id", { ["@id"] = target.id })

  local isFollowing = dbFetchScalar("SELECT COUNT(*) FROM homelands_spotlight_follows WHERE follower_id = @viewer AND following_id = @target", {
    ["@viewer"] = dbAccount.id,
    ["@target"] = target.id
  }) > 0

  return {
    id = target.id,
    username = target.username,
    display_name = target.display_name,
    avatar = target.avatar,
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

Phone.API.RegisterServerEvent("spotlight:follow", function(src, username)
  local dbAccount = getViewerAccount(src)
  if not dbAccount then return nil end

  local target = getAccountByUsername(username)
  if not target or target.id == dbAccount.id then return nil end

  if isBlockedEitherWay(dbAccount.id, target.id) then return nil end

  local isFollowing = dbFetchScalar("SELECT COUNT(*) FROM homelands_spotlight_follows WHERE follower_id = @viewer AND following_id = @target", {
    ["@viewer"] = dbAccount.id,
    ["@target"] = target.id
  }) > 0

  if isFollowing then
    dbExecute("DELETE FROM homelands_spotlight_follows WHERE follower_id = @viewer AND following_id = @target", {
      ["@viewer"] = dbAccount.id,
      ["@target"] = target.id
    })
    return { isFollowing = false }
  else
    dbExecute("INSERT IGNORE INTO homelands_spotlight_follows (follower_id, following_id) VALUES (@viewer, @target)", {
      ["@viewer"] = dbAccount.id,
      ["@target"] = target.id
    })
    notifyAccount(target.username, dbAccount.username, "folgt dir jetzt")
    return { isFollowing = true }
  end
end)

Phone.API.RegisterServerEvent("spotlight:block", function(src, username)
  local dbAccount = getViewerAccount(src)
  if not dbAccount then return nil end

  local target = getAccountByUsername(username)
  if not target or target.id == dbAccount.id then return nil end

  local isBlocked = dbFetchScalar("SELECT COUNT(*) FROM homelands_spotlight_blocks WHERE blocker_id = @viewer AND blocked_id = @target", {
    ["@viewer"] = dbAccount.id,
    ["@target"] = target.id
  }) > 0

  if isBlocked then
    dbExecute("DELETE FROM homelands_spotlight_blocks WHERE blocker_id = @viewer AND blocked_id = @target", {
      ["@viewer"] = dbAccount.id,
      ["@target"] = target.id
    })
    return { isBlocked = false }
  else
    dbExecute("INSERT IGNORE INTO homelands_spotlight_blocks (blocker_id, blocked_id) VALUES (@viewer, @target)", {
      ["@viewer"] = dbAccount.id,
      ["@target"] = target.id
    })

    -- Beim Blockieren entfolgen sich beide automatisch
    dbExecute([[
      DELETE FROM homelands_spotlight_follows
      WHERE (follower_id = @viewer AND following_id = @target)
         OR (follower_id = @target AND following_id = @viewer)
    ]], {
      ["@viewer"] = dbAccount.id,
      ["@target"] = target.id
    })

    return { isBlocked = true }
  end
end)

Phone.API.RegisterServerEvent("spotlight:getBlockedUsers", function(src)
  local dbAccount = getViewerAccount(src)
  if not dbAccount then return {} end

  local blocked = dbFetchAll([[
    SELECT a.id, a.username, a.display_name, a.avatar, a.verified
    FROM homelands_spotlight_blocks b
    JOIN homelands_spotlight_accounts a ON b.blocked_id = a.id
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

Phone.API.RegisterServerEvent("spotlight:search", function(src, query)
  local dbAccount = getViewerAccount(src)
  if not dbAccount then return {} end

  if not query or #query < 1 then return {} end

  local users = dbFetchAll([[
    SELECT a.id, a.username, a.display_name, a.avatar, a.verified,
      (SELECT COUNT(*) FROM homelands_spotlight_follows f WHERE f.following_id = a.id) AS followers
    FROM homelands_spotlight_accounts a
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
