-- Lovely App (Dating) - Server

local SUPERLIKES_PER_DAY = 3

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

-- Profil-Helper --------------------------------------------------------------

local function getProfileByIdentifier(identifier)
  local result = dbFetchAll("SELECT *, UNIX_TIMESTAMP(last_active) AS last_active_ts FROM homelands_lovely_profiles WHERE identifier = @identifier", {
    ["@identifier"] = identifier
  })
  return result[1]
end

local function getProfileById(id)
  local result = dbFetchAll("SELECT *, UNIX_TIMESTAMP(last_active) AS last_active_ts FROM homelands_lovely_profiles WHERE id = @id", {
    ["@id"] = id
  })
  return result[1]
end

-- Formatiert ein Profil fuer die UI (own = eigenes Profil, mehr Felder)
local function formatProfile(row, own)
  if not row then return nil end

  local profile = {
    id = row.id,
    name = row.name,
    age = row.age,
    gender = row.gender,
    bio = row.bio,
    job = row.job,
    photos = row.photos and json.decode(row.photos) or {},
    interests = row.interests and json.decode(row.interests) or {},
    online = row.last_active_ts and (os.time() - row.last_active_ts) < 1800 or false
  }

  if own then
    profile.interested_in = row.interested_in
    profile.min_age = row.min_age or 18
    profile.max_age = row.max_age or 99
    profile.paused = row.paused == 1
  end

  return profile
end

-- Liefert das Profil des Spielers
local function getViewerProfile(src)
  local phone = GetPlayerPhone(src)
  if not phone then return nil end

  local profile = getProfileByIdentifier(phone.identifier)
  return profile, phone
end

local function touchProfile(id)
  dbExecute("UPDATE homelands_lovely_profiles SET last_active = CURRENT_TIMESTAMP WHERE id = @id", {
    ["@id"] = id
  })
end

local function superlikesUsedToday(profileId)
  return dbFetchScalar([[
    SELECT COUNT(*) FROM homelands_lovely_swipes
    WHERE swiper_id = @id AND action = 'superlike' AND DATE(created_at) = CURDATE()
  ]], { ["@id"] = profileId }) or 0
end

-- Benachrichtigungen -----------------------------------------------------------

-- Schickt einer Person (per Identifier) eine Push-Benachrichtigung
local function notifyIdentifier(identifier, title, content)
  for _, v in pairs(Phones) do
    if v.identifier == identifier then
      TriggerClientEvent("phone:notify", v.source, {
        app = "lovely",
        title = title,
        content = content,
        sound = "notify.mp3"
      })
    end
  end
end

-- Sagt der UI einer Person, dass sie Daten neu laden soll
local function refreshIdentifier(identifier, what)
  for _, v in pairs(Phones) do
    if v.identifier == identifier then
      TriggerClientEvent("lovely:refresh", v.source, what)
    end
  end
end

-- Matches ------------------------------------------------------------------------

local function getMatchBetween(a, b)
  local low, high = math.min(a, b), math.max(a, b)
  local result = dbFetchAll("SELECT * FROM homelands_lovely_matches WHERE profile_a = @a AND profile_b = @b", {
    ["@a"] = low,
    ["@b"] = high
  })
  return result[1]
end

local function createMatch(a, b)
  local low, high = math.min(a, b), math.max(a, b)
  return dbInsert("INSERT INTO homelands_lovely_matches (profile_a, profile_b) VALUES (@a, @b)", {
    ["@a"] = low,
    ["@b"] = high
  })
end

-- Prueft ob das Match dem Spieler gehoert und liefert die Gegenseite
local function getMatchPartner(matchId, viewerId)
  local match = dbFetchAll("SELECT * FROM homelands_lovely_matches WHERE id = @id", {
    ["@id"] = matchId
  })[1]
  if not match then return nil end
  if match.profile_a ~= viewerId and match.profile_b ~= viewerId then return nil end

  local partnerId = match.profile_a == viewerId and match.profile_b or match.profile_a
  return getProfileById(partnerId), match
end

-- Profil-System -------------------------------------------------------------------

Phone.API.RegisterServerEvent("lovely:getProfile", function(src)
  local profile = getViewerProfile(src)
  if not profile then return nil end

  touchProfile(profile.id)

  local formatted = formatProfile(profile, true)
  formatted.superlikesLeft = math.max(0, SUPERLIKES_PER_DAY - superlikesUsedToday(profile.id))
  return formatted
end)

Phone.API.RegisterServerEvent("lovely:createProfile", function(src, data)
  local phone = GetPlayerPhone(src)
  if not phone then return { error = "Fehler beim Laden des Handys" } end

  if getProfileByIdentifier(phone.identifier) then
    return { error = "Du hast bereits ein Profil" }
  end

  local name = data.name and data.name:sub(1, 40) or ""
  if #name < 2 then return { error = "Name muss mindestens 2 Zeichen haben" } end

  local age = tonumber(data.age) or 0
  if age < 18 or age > 99 then return { error = "Alter muss zwischen 18 und 99 liegen" } end

  local gender = data.gender
  if gender ~= "male" and gender ~= "female" and gender ~= "other" then
    return { error = "Ungültiges Geschlecht" }
  end

  local interestedIn = data.interested_in
  if interestedIn ~= "male" and interestedIn ~= "female" and interestedIn ~= "everyone" then
    interestedIn = "everyone"
  end

  local photos = data.photos or {}
  while #photos > 6 do table.remove(photos) end

  local interests = data.interests or {}
  while #interests > 6 do table.remove(interests) end

  dbInsert([[
    INSERT INTO homelands_lovely_profiles (identifier, name, age, gender, interested_in, bio, job, photos, interests)
    VALUES (@identifier, @name, @age, @gender, @interested_in, @bio, @job, @photos, @interests)
  ]], {
    ["@identifier"] = phone.identifier,
    ["@name"] = name,
    ["@age"] = age,
    ["@gender"] = gender,
    ["@interested_in"] = interestedIn,
    ["@bio"] = data.bio and data.bio:sub(1, 300) or nil,
    ["@job"] = data.job and data.job:sub(1, 60) or nil,
    ["@photos"] = json.encode(photos),
    ["@interests"] = json.encode(interests)
  })

  local profile = getProfileByIdentifier(phone.identifier)
  local formatted = formatProfile(profile, true)
  formatted.superlikesLeft = SUPERLIKES_PER_DAY
  return { profile = formatted }
end)

Phone.API.RegisterServerEvent("lovely:updateProfile", function(src, data)
  local profile = getViewerProfile(src)
  if not profile then return nil end

  local name = data.name and data.name:sub(1, 40) or profile.name
  if #name < 2 then name = profile.name end

  local age = tonumber(data.age) or profile.age
  if age < 18 or age > 99 then age = profile.age end

  local gender = data.gender
  if gender ~= "male" and gender ~= "female" and gender ~= "other" then
    gender = profile.gender
  end

  local interestedIn = data.interested_in
  if interestedIn ~= "male" and interestedIn ~= "female" and interestedIn ~= "everyone" then
    interestedIn = profile.interested_in
  end

  local minAge = math.max(18, math.min(99, tonumber(data.min_age) or profile.min_age or 18))
  local maxAge = math.max(minAge, math.min(99, tonumber(data.max_age) or profile.max_age or 99))

  local photos = data.photos or (profile.photos and json.decode(profile.photos)) or {}
  while #photos > 6 do table.remove(photos) end

  local interests = data.interests or (profile.interests and json.decode(profile.interests)) or {}
  while #interests > 6 do table.remove(interests) end

  local paused = 0
  if data.paused == true or data.paused == 1 then paused = 1 end

  dbExecute([[
    UPDATE homelands_lovely_profiles
    SET name = @name, age = @age, gender = @gender, interested_in = @interested_in,
        bio = @bio, job = @job, photos = @photos, interests = @interests,
        min_age = @min_age, max_age = @max_age, paused = @paused
    WHERE id = @id
  ]], {
    ["@name"] = name,
    ["@age"] = age,
    ["@gender"] = gender,
    ["@interested_in"] = interestedIn,
    ["@bio"] = data.bio and data.bio:sub(1, 300) or nil,
    ["@job"] = data.job and data.job:sub(1, 60) or nil,
    ["@photos"] = json.encode(photos),
    ["@interests"] = json.encode(interests),
    ["@min_age"] = minAge,
    ["@max_age"] = maxAge,
    ["@paused"] = paused,
    ["@id"] = profile.id
  })

  local updated = getProfileById(profile.id)
  local formatted = formatProfile(updated, true)
  formatted.superlikesLeft = math.max(0, SUPERLIKES_PER_DAY - superlikesUsedToday(profile.id))
  return formatted
end)

Phone.API.RegisterServerEvent("lovely:deleteProfile", function(src)
  local profile = getViewerProfile(src)
  if not profile then return false end

  -- Foreign Keys mit ON DELETE CASCADE raeumen Swipes, Matches und Nachrichten ab
  dbExecute("DELETE FROM homelands_lovely_profiles WHERE id = @id", {
    ["@id"] = profile.id
  })

  return true
end)

-- Loescht die eigenen Swipes (Like/Nope/Superlike), damit die Profile wieder im
-- Deck auftauchen. Swipes zu bestehenden Matches bleiben erhalten, damit
-- Match-Partner nicht erneut im Stapel auftauchen und keine falsche
-- "wurdest geliked"-Benachrichtigung bei ihnen ausgeloest wird.
Phone.API.RegisterServerEvent("lovely:resetSwipes", function(src)
  local profile = getViewerProfile(src)
  if not profile then return false end

  dbExecute([[
    DELETE s FROM homelands_lovely_swipes s
    WHERE s.swiper_id = @me
      AND NOT EXISTS (
        SELECT 1 FROM homelands_lovely_matches m
        WHERE (m.profile_a = @me AND m.profile_b = s.target_id)
           OR (m.profile_a = s.target_id AND m.profile_b = @me)
      )
  ]], { ["@me"] = profile.id })

  return true
end)

-- Swipe-Deck ------------------------------------------------------------------------

Phone.API.RegisterServerEvent("lovely:getDeck", function(src)
  local profile = getViewerProfile(src)
  if not profile then return {} end

  touchProfile(profile.id)

  local rows = dbFetchAll([[
    SELECT p.*, UNIX_TIMESTAMP(p.last_active) AS last_active_ts,
      (SELECT COUNT(*) FROM homelands_lovely_swipes s
        WHERE s.swiper_id = p.id AND s.target_id = @me AND s.action = 'superlike') AS superliked_me
    FROM homelands_lovely_profiles p
    WHERE p.id != @me
      AND p.paused = 0
      AND (@interest = 'everyone' OR p.gender = @interest)
      AND (p.interested_in = 'everyone' OR p.interested_in = @myGender)
      AND p.age BETWEEN @minAge AND @maxAge
      AND @myAge BETWEEN p.min_age AND p.max_age
      AND p.id NOT IN (SELECT target_id FROM homelands_lovely_swipes WHERE swiper_id = @me)
    ORDER BY superliked_me DESC, RAND()
    LIMIT 25
  ]], {
    ["@me"] = profile.id,
    ["@interest"] = profile.interested_in,
    ["@myGender"] = profile.gender,
    ["@minAge"] = profile.min_age or 18,
    ["@maxAge"] = profile.max_age or 99,
    ["@myAge"] = profile.age
  })

  local deck = {}
  for _, row in ipairs(rows) do
    local formatted = formatProfile(row)
    formatted.superliked_me = (row.superliked_me or 0) > 0
    table.insert(deck, formatted)
  end

  return deck
end)

Phone.API.RegisterServerEvent("lovely:swipe", function(src, targetId, action)
  local profile = getViewerProfile(src)
  if not profile then return nil end

  if action ~= "like" and action ~= "nope" and action ~= "superlike" then return nil end

  local target = getProfileById(targetId)
  if not target or target.id == profile.id then return nil end

  local superlikesLeft = math.max(0, SUPERLIKES_PER_DAY - superlikesUsedToday(profile.id))

  if action == "superlike" then
    if superlikesLeft <= 0 then
      return { error = "Keine Super-Likes mehr für heute", superlikesLeft = 0 }
    end
    superlikesLeft = superlikesLeft - 1
  end

  local existing = dbFetchAll("SELECT * FROM homelands_lovely_swipes WHERE swiper_id = @me AND target_id = @target", {
    ["@me"] = profile.id,
    ["@target"] = target.id
  })[1]

  if existing then
    dbExecute("UPDATE homelands_lovely_swipes SET action = @action, seen = 0, created_at = CURRENT_TIMESTAMP WHERE id = @id", {
      ["@action"] = action,
      ["@id"] = existing.id
    })
  else
    dbInsert("INSERT INTO homelands_lovely_swipes (swiper_id, target_id, action) VALUES (@me, @target, @action)", {
      ["@me"] = profile.id,
      ["@target"] = target.id,
      ["@action"] = action
    })
  end

  if action == "nope" then
    return { superlikesLeft = superlikesLeft }
  end

  -- Gegenseite hat mich auch geliked? -> Match!
  local reciprocal = dbFetchScalar([[
    SELECT COUNT(*) FROM homelands_lovely_swipes
    WHERE swiper_id = @target AND target_id = @me AND action IN ('like', 'superlike')
  ]], {
    ["@me"] = profile.id,
    ["@target"] = target.id
  }) > 0

  if reciprocal and not getMatchBetween(profile.id, target.id) then
    local matchId = createMatch(profile.id, target.id)

    notifyIdentifier(target.identifier, "Neues Match! 💕", "Du und " .. profile.name .. " habt euch geliked!")
    refreshIdentifier(target.identifier, "matches")

    return {
      superlikesLeft = superlikesLeft,
      match = {
        matchId = matchId,
        profile = formatProfile(target)
      }
    }
  end

  -- Kein Match: Gegenseite dezent informieren
  if not existing then
    if action == "superlike" then
      notifyIdentifier(target.identifier, "Lovely", "Jemand hat dir ein Super-Like geschickt ⭐")
    else
      notifyIdentifier(target.identifier, "Lovely", "Jemand hat dich geliked 💕")
    end
    refreshIdentifier(target.identifier, "likes")
  end

  return { superlikesLeft = superlikesLeft }
end)

Phone.API.RegisterServerEvent("lovely:rewind", function(src, targetId)
  local profile = getViewerProfile(src)
  if not profile then return false end

  -- Bei bestehendem Match kann nicht zurueckgespult werden
  if getMatchBetween(profile.id, targetId) then return false end

  dbExecute("DELETE FROM homelands_lovely_swipes WHERE swiper_id = @me AND target_id = @target", {
    ["@me"] = profile.id,
    ["@target"] = targetId
  })

  return true
end)

-- Likes-Tab (wer hat mich geliked) ----------------------------------------------------

Phone.API.RegisterServerEvent("lovely:getLikes", function(src)
  local profile = getViewerProfile(src)
  if not profile then return {} end

  local rows = dbFetchAll([[
    SELECT p.*, UNIX_TIMESTAMP(p.last_active) AS last_active_ts, s.action AS swipe_action
    FROM homelands_lovely_swipes s
    JOIN homelands_lovely_profiles p ON p.id = s.swiper_id
    WHERE s.target_id = @me
      AND s.action IN ('like', 'superlike')
      AND s.swiper_id NOT IN (SELECT target_id FROM homelands_lovely_swipes WHERE swiper_id = @me)
    ORDER BY (s.action = 'superlike') DESC, s.created_at DESC
    LIMIT 50
  ]], { ["@me"] = profile.id })

  local likes = {}
  for _, row in ipairs(rows) do
    local formatted = formatProfile(row)
    formatted.action = row.swipe_action
    table.insert(likes, formatted)
  end

  return likes
end)

Phone.API.RegisterServerEvent("lovely:markLikesSeen", function(src)
  local profile = getViewerProfile(src)
  if not profile then return false end

  dbExecute("UPDATE homelands_lovely_swipes SET seen = 1 WHERE target_id = @me", {
    ["@me"] = profile.id
  })

  return true
end)

-- Matches & Chat ----------------------------------------------------------------------

Phone.API.RegisterServerEvent("lovely:getMatches", function(src)
  local profile = getViewerProfile(src)
  if not profile then return {} end

  local rows = dbFetchAll([[
    SELECT m.id AS match_id, UNIX_TIMESTAMP(m.created_at) AS matched_at,
      p.*, UNIX_TIMESTAMP(p.last_active) AS last_active_ts,
      (SELECT content FROM homelands_lovely_messages msg WHERE msg.match_id = m.id ORDER BY msg.id DESC LIMIT 1) AS last_message,
      (SELECT UNIX_TIMESTAMP(created_at) FROM homelands_lovely_messages msg WHERE msg.match_id = m.id ORDER BY msg.id DESC LIMIT 1) AS last_date,
      (SELECT sender_id FROM homelands_lovely_messages msg WHERE msg.match_id = m.id ORDER BY msg.id DESC LIMIT 1) AS last_sender,
      (SELECT COUNT(*) FROM homelands_lovely_messages msg WHERE msg.match_id = m.id AND msg.sender_id != @me AND msg.is_read = 0) AS unread
    FROM homelands_lovely_matches m
    JOIN homelands_lovely_profiles p ON p.id = IF(m.profile_a = @me, m.profile_b, m.profile_a)
    WHERE m.profile_a = @me OR m.profile_b = @me
    ORDER BY GREATEST(
      COALESCE((SELECT UNIX_TIMESTAMP(created_at) FROM homelands_lovely_messages msg WHERE msg.match_id = m.id ORDER BY msg.id DESC LIMIT 1), 0),
      UNIX_TIMESTAMP(m.created_at)
    ) DESC
  ]], { ["@me"] = profile.id })

  local matches = {}
  for _, row in ipairs(rows) do
    table.insert(matches, {
      matchId = row.match_id,
      matchedAt = row.matched_at,
      profile = formatProfile(row),
      lastMessage = row.last_message,
      lastDate = row.last_date,
      lastMine = row.last_sender == profile.id,
      unread = row.unread or 0
    })
  end

  return matches
end)

Phone.API.RegisterServerEvent("lovely:getMessages", function(src, matchId)
  local profile = getViewerProfile(src)
  if not profile then return nil end

  local partner, match = getMatchPartner(matchId, profile.id)
  if not partner then return nil end

  -- Nachrichten der Gegenseite als gelesen markieren
  dbExecute("UPDATE homelands_lovely_messages SET is_read = 1 WHERE match_id = @match AND sender_id != @me", {
    ["@match"] = matchId,
    ["@me"] = profile.id
  })

  local rows = dbFetchAll([[
    SELECT id, sender_id, content, UNIX_TIMESTAMP(created_at) AS date
    FROM homelands_lovely_messages
    WHERE match_id = @match
    ORDER BY id ASC
    LIMIT 200
  ]], { ["@match"] = matchId })

  local messages = {}
  for _, row in ipairs(rows) do
    table.insert(messages, {
      id = row.id,
      content = row.content,
      mine = row.sender_id == profile.id,
      date = row.date
    })
  end

  return {
    profile = formatProfile(partner),
    messages = messages
  }
end)

Phone.API.RegisterServerEvent("lovely:sendMessage", function(src, matchId, content)
  local profile = getViewerProfile(src)
  if not profile then return nil end

  content = content and content:gsub("^%s+", ""):gsub("%s+$", "") or ""
  if #content < 1 then return nil end
  if #content > 500 then content = content:sub(1, 500) end

  local partner = getMatchPartner(matchId, profile.id)
  if not partner then return nil end

  local msgId = dbInsert("INSERT INTO homelands_lovely_messages (match_id, sender_id, content) VALUES (@match, @me, @content)", {
    ["@match"] = matchId,
    ["@me"] = profile.id,
    ["@content"] = content
  })

  local preview = content
  if #preview > 60 then preview = preview:sub(1, 60) .. "..." end
  notifyIdentifier(partner.identifier, profile.name .. " 💕", preview)
  refreshIdentifier(partner.identifier, "chat")

  return { id = msgId, content = content, mine = true, date = os.time() }
end)

Phone.API.RegisterServerEvent("lovely:unmatch", function(src, matchId)
  local profile = getViewerProfile(src)
  if not profile then return false end

  local partner = getMatchPartner(matchId, profile.id)
  if not partner then return false end

  -- Match + Nachrichten loeschen (Cascade) und beide Swipes entfernen,
  -- damit sich beide spaeter wieder begegnen koennen
  dbExecute("DELETE FROM homelands_lovely_matches WHERE id = @id", {
    ["@id"] = matchId
  })
  dbExecute([[
    DELETE FROM homelands_lovely_swipes
    WHERE (swiper_id = @a AND target_id = @b) OR (swiper_id = @b AND target_id = @a)
  ]], {
    ["@a"] = profile.id,
    ["@b"] = partner.id
  })

  refreshIdentifier(partner.identifier, "matches")
  return true
end)

-- Badge (App-Icon Zaehler) ---------------------------------------------------------------

Phone.API.RegisterServerEvent("lovely:getBadge", function(src)
  local profile = getViewerProfile(src)
  if not profile then return { total = 0, messages = 0, likes = 0 } end

  local unreadMessages = dbFetchScalar([[
    SELECT COUNT(*) FROM homelands_lovely_messages msg
    JOIN homelands_lovely_matches m ON msg.match_id = m.id
    WHERE (m.profile_a = @me OR m.profile_b = @me)
      AND msg.sender_id != @me AND msg.is_read = 0
  ]], { ["@me"] = profile.id }) or 0

  local newLikes = dbFetchScalar([[
    SELECT COUNT(*) FROM homelands_lovely_swipes s
    WHERE s.target_id = @me
      AND s.action IN ('like', 'superlike')
      AND s.seen = 0
      AND s.swiper_id NOT IN (SELECT target_id FROM homelands_lovely_swipes WHERE swiper_id = @me)
  ]], { ["@me"] = profile.id }) or 0

  return {
    total = unreadMessages + newLikes,
    messages = unreadMessages,
    likes = newLikes
  }
end)
