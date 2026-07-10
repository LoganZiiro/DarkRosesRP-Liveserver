-- Twitter Database Helper Functions
local function generateUUID()
  local template = "xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx"
  return string.gsub(template, "[xy]", function(c)
    local v = (c == "x") and math.random(0, 0xf) or math.random(8, 0xb)
    return string.format("%x", v)
  end)
end


local function getTwitterAccountByUsername(username)
  local promise = promise.new()
  MySQL.Async.fetchAll("SELECT * FROM homelands_twitter_accounts WHERE username = @username", {
    ["@username"] = username
  }, function(result)
    promise:resolve(result[1])
end)
  return Citizen.Await(promise)
end

local function getTwitterAccountById(id)
  local promise = promise.new()
  MySQL.Async.fetchAll("SELECT * FROM homelands_twitter_accounts WHERE id = @id", {
    ["@id"] = id
  }, function(result)
    promise:resolve(result[1])
end)
  return Citizen.Await(promise)
end

-- Multi-Account System
Phone.API.RegisterServerEvent("twitter:getUserAccounts", function(src)
  local phone = GetPlayerPhone(src)
  local promise = promise.new()
  
  MySQL.Async.fetchAll([[
    SELECT ta.*, tua.is_active
    FROM homelands_twitter_accounts ta
    JOIN homelands_twitter_user_accounts tua ON ta.id = tua.account_id
    WHERE tua.identifier = @identifier
    ORDER BY tua.created_at DESC
  ]], {
    ["@identifier"] = phone.identifier
  }, function(result)
    promise:resolve(result)
  end)
  
  return Citizen.Await(promise)
end)

Phone.API.RegisterServerEvent("twitter:switchAccount", function(src, accountId)
  local phone = GetPlayerPhone(src)
  
  -- Get the account details
  local account = getTwitterAccountById(accountId)
  if not account then
    return false
  end
  
  -- Update the user_accounts table to set this account as active
  MySQL.Async.execute("UPDATE homelands_twitter_user_accounts SET is_active = 0 WHERE identifier = @identifier", {
    ["@identifier"] = phone.identifier
  })
  
  MySQL.Async.execute("UPDATE homelands_twitter_user_accounts SET is_active = 1 WHERE identifier = @identifier AND account_id = @account_id", {
    ["@identifier"] = phone.identifier,
    ["@account_id"] = accountId
  })
  
  -- Set the account in the phone
  phone.setAccount("twitter", {
    username = account.username,
    avatar = account.avatar,
    banner = account.banner,
    bio = account.bio,
    verified = account.verified == 1
  })
  
  return {
    username = account.username,
    avatar = account.avatar,
    banner = account.banner,
    bio = account.bio,
    verified = account.verified == 1
  }
end)

local function getTweetsFromDatabase(limit, offset, user_id)
  local promise = promise.new()
  local query = [[
    SELECT t.*, a.username, a.avatar, a.banner, a.bio, a.verified,
           (SELECT COUNT(*) FROM homelands_twitter_likes WHERE tweet_id = t.id) as like_count,
           (SELECT COUNT(*) FROM homelands_twitter_tweets WHERE parent_tweet_id = t.id) as reply_count,
           UNIX_TIMESTAMP(t.created_at) as created_timestamp
    FROM homelands_twitter_tweets t
    JOIN homelands_twitter_accounts a ON t.user_id = a.id
    WHERE t.parent_tweet_id IS NULL
  ]]
  
  local params = {}
  if user_id then
    query = query .. " AND t.user_id = @user_id"
    params["@user_id"] = user_id
  end
  
  query = query .. " ORDER BY t.created_at DESC"
  
  if limit then
    query = query .. " LIMIT @limit"
    params["@limit"] = limit
  end
  
  if offset then
    query = query .. " OFFSET @offset"
    params["@offset"] = offset
  end
  
  MySQL.Async.fetchAll(query, params, function(result)
    promise:resolve(result)
end)
  return Citizen.Await(promise)
end

-- Basic Twitter Functions
Phone.API.RegisterServerEvent("twitter:getNotifications", function(source)
  local phone = GetPlayerPhone(source)
  local account = phone.getAccount('twitter')
  if not account then return 0 end
  return account.notifications or 0
end)

Phone.API.RegisterServerEvent("twitter:markRead", function(source)
  local phone = GetPlayerPhone(source)
  local account = phone.getAccount('twitter')
  if account then
  account.notifications = 0
  end
end)

Phone.API.RegisterServerEvent("twitter:getAccount", function(src)
  local phone = GetPlayerPhone(src)
  return phone.getAccount("twitter")
end)

Phone.API.RegisterServerEvent("twitter:getTweets", function(src)
  local phone = GetPlayerPhone(src)
  local account = phone.getAccount("twitter")
  local tweets = getTweetsFromDatabase(50, 0)
  
  -- Format tweets for frontend
  local formattedTweets = {}
  for _, tweet in ipairs(tweets) do
    -- Check if current user liked this tweet
    local isLiked = false
    if account then
  local dbAccount = getTwitterAccountByUsername(account.username)
      if dbAccount then
        local likeCheck = promise.new()
  MySQL.Async.fetchScalar("SELECT COUNT(*) FROM homelands_twitter_likes WHERE tweet_id = @tweet_id AND user_id = @user_id", {
          ["@tweet_id"] = tweet.id,
    ["@user_id"] = dbAccount.id
  }, function(result)
          likeCheck:resolve(result > 0)
        end)
        isLiked = Citizen.Await(likeCheck)
      end
    end
    
    table.insert(formattedTweets, {
      id = tweet.id,
      msg = tweet.content,
      images = tweet.images and json.decode(tweet.images) or {},
      user = {
        name = tweet.username,
        avatar = tweet.avatar,
        banner = tweet.banner,
        bio = tweet.bio,
        verified = tweet.verified == 1
      },
      date = tweet.created_timestamp,
      likes = tweet.like_count or 0,
      reply_count = tweet.reply_count or 0,
      isLiked = isLiked
    })
  end
  
  return formattedTweets
end)

Phone.API.RegisterServerEvent("twitter:getMentions", function(src)
  local phone = GetPlayerPhone(src)
  local acc = phone.getAccount("twitter")
  
  if not acc then return {} end
  
  local promise = promise.new()
  MySQL.Async.fetchAll([[
    SELECT t.*, a.username, a.avatar, a.banner, a.bio, a.verified,
           (SELECT COUNT(*) FROM homelands_twitter_likes WHERE tweet_id = t.id) as like_count,
           UNIX_TIMESTAMP(t.created_at) as created_timestamp
    FROM homelands_twitter_tweets t
    JOIN homelands_twitter_accounts a ON t.user_id = a.id
    WHERE t.content LIKE @mention AND t.user_id != @user_id AND t.parent_tweet_id IS NULL
    ORDER BY t.created_at DESC
  ]], {
    ["@mention"] = "%@" .. acc.username .. "%",
    ["@user_id"] = acc.id
  }, function(result)
    promise:resolve(result)
end)
  
  local tweets = Citizen.Await(promise)
  
  -- Format tweets for frontend
  local formattedTweets = {}
  for _, tweet in ipairs(tweets) do
    table.insert(formattedTweets, {
      id = tweet.id,
      msg = tweet.content,
      images = tweet.images and json.decode(tweet.images) or {},
      user = {
        name = tweet.username,
        avatar = tweet.avatar,
        banner = tweet.banner,
        bio = tweet.bio,
        verified = tweet.verified == 1
      },
      date = tweet.created_timestamp,
      likes = tweet.like_count or 0
    })
  end
  
  return formattedTweets
end)

Phone.API.RegisterServerEvent("twitter:login", function(src, username, password)
  local phone = GetPlayerPhone(src)
  local correct = promise.new()

  MySQL.Async.fetchAll("SELECT * FROM homelands_twitter_accounts WHERE username=@username",
    {
      ["@username"] = username,
    }, function(result)
      if result[1] then
        if result[1].password == password then
          correct:resolve(result[1])
        else
          correct:resolve(false)
        end
      else
        correct:resolve(false)
      end
end)

  local account = Citizen.Await(correct)

  if account then
    -- Check if this account is already linked to the user
    local linkCheck = promise.new()
    MySQL.Async.fetchScalar("SELECT COUNT(*) FROM homelands_twitter_user_accounts WHERE identifier = @identifier AND account_id = @account_id", {
      ["@identifier"] = phone.identifier,
      ["@account_id"] = account.id
    }, function(result)
      linkCheck:resolve(result > 0)
    end)
    
    local isLinked = Citizen.Await(linkCheck)
    
    -- If not linked, add it to user_accounts
    if not isLinked then
      MySQL.Async.execute("INSERT INTO homelands_twitter_user_accounts (identifier, account_id, is_active) VALUES (@identifier, @account_id, 1)", {
        ["@identifier"] = phone.identifier,
        ["@account_id"] = account.id
      })
    else
      -- If already linked, set it as active
      MySQL.Async.execute("UPDATE homelands_twitter_user_accounts SET is_active = 0 WHERE identifier = @identifier", {
        ["@identifier"] = phone.identifier
      })
      MySQL.Async.execute("UPDATE homelands_twitter_user_accounts SET is_active = 1 WHERE identifier = @identifier AND account_id = @account_id", {
        ["@identifier"] = phone.identifier,
        ["@account_id"] = account.id
      })
    end
    
    phone.setAccount("twitter", account)
  end

  return account
end)

Phone.API.RegisterServerEvent("twitter:create", function(src, username, password, avatar)
  local phone = GetPlayerPhone(src)
  local p = promise.new()

  MySQL.Async.fetchAll("SELECT * FROM homelands_twitter_accounts WHERE username=@username",
    {
      ["@username"] = username,
    }, function(result)
      if result[1] then
        p:resolve(true)
      else
        p:resolve(false)
      end
end)

  local accountFound = Citizen.Await(p)
  if accountFound then
    return "Benutzername bereits vergeben"
  end

  local accountCreated = promise.new()
  local accountId = nil

  MySQL.Async.execute("INSERT INTO homelands_twitter_accounts (username, password, avatar, creator) VALUES (@username, @password, @avatar, @creator)",
    {
      ["@username"] = username,
      ["@password"] = password,
      ["@avatar"] = avatar,
      ["@creator"] = phone.identifier
    }, function(insertId)
      accountId = insertId
      accountCreated:resolve()
end)

  Citizen.Await(accountCreated)

  -- Add account to user_accounts table
  MySQL.Async.execute("INSERT INTO homelands_twitter_user_accounts (identifier, account_id, is_active) VALUES (@identifier, @account_id, 1)", {
    ["@identifier"] = phone.identifier,
    ["@account_id"] = accountId
  })

  local account = { id = accountId, username = username, password = password, avatar = avatar, verified = false }
  phone.setAccount("twitter", account)

  return account
end)

Phone.API.RegisterServerEvent("twitter:delete", function(src)
  local phone = GetPlayerPhone(src)
  local account = phone.getAccount("twitter")

  local p = promise.new()
  MySQL.Async.execute("DELETE FROM homelands_twitter_accounts WHERE username=@username",
    {
      ["@username"] = account.username,
    }, function()
      p:resolve()
end)

  return Citizen.Await(p)
end)

Phone.API.RegisterServerEvent("twitter:logout", function(src)
  local phone = GetPlayerPhone(src)
  phone.removeAccount("twitter")
end)

Phone.API.RegisterServerEvent("twitter:changeAvatar", function(src, avatar)
  local phone = GetPlayerPhone(src)
  local account = phone.getAccount("twitter")
  if account then
  account.avatar = avatar
  phone.setAccount("twitter", account)

  MySQL.Sync.execute("UPDATE homelands_twitter_accounts SET avatar=@avatar WHERE username=@username", {
    ["@username"] = account.username,
    ["@avatar"] = avatar
  })
  end
end)

Phone.API.RegisterServerEvent("twitter:tweet", function(src, tweet)
  local phone = GetPlayerPhone(src)
  local account = phone.getAccount("twitter")

  if not account then
    print("ERROR: No Twitter account found for user")
    return
  end

  -- Get the full account data from database to ensure we have the ID
  local dbAccount = getTwitterAccountByUsername(account.username)
  if not dbAccount then
    print("ERROR: Could not find account in database for username:", account.username)
    return
  end

  local content = tweet.msg
  if #content < 1 and #tweet.images > 0 then
    content = 'Image'
  end
  
  -- Generate unique ID if needed
  local tweetId = tweet.id
  local idCheck = promise.new()
  MySQL.Async.fetchScalar("SELECT COUNT(*) FROM homelands_twitter_tweets WHERE id = @id", {
    ["@id"] = tweetId
  }, function(result)
    idCheck:resolve(result > 0)
end)
  
  local idExists = Citizen.Await(idCheck)
  if idExists then
    -- Generate new ID if collision detected
    tweetId = generateUUID()
    print("WARNING: Tweet ID collision detected, generated new ID:", tweetId)
  end

  -- Insert tweet into database
  local promise = promise.new()
  MySQL.Async.execute("INSERT INTO homelands_twitter_tweets (id, user_id, content, images) VALUES (@id, @user_id, @content, @images)", {
    ["@id"] = tweetId,
    ["@user_id"] = dbAccount.id,
    ["@content"] = content,
    ["@images"] = json.encode(tweet.images)
  }, function()
    promise:resolve()
end)
  
  Citizen.Await(promise)

  -- Send notifications
  for k, v in pairs(Phones) do
    local acc = v.getAccount('twitter')
    if acc then
      if v.settings.twitterMentions then
        if string.find(content, "%f[@]@" .. acc.username .. "%f[%A]") then
          if account.username ~= acc.username then
            if not acc.notifications then
              acc.notifications = 0
            end

            acc.notifications = acc.notifications + 1
          end

          TriggerClientEvent("phone:notify", v.source, { app = "twitter", title = '@' .. account.username, content = content, sound = "notify.mp3" })
        end
      else
        TriggerClientEvent("phone:notify", v.source, { app = "twitter", title = '@' .. account.username, content = content, sound = "tweet.mp3" })
      end
    end
  end

  -- Refresh tweets for all clients
  local tweets = getTweetsFromDatabase(50, 0)
  local formattedTweets = {}
  for _, dbTweet in ipairs(tweets) do
    table.insert(formattedTweets, {
      id = dbTweet.id,
      msg = dbTweet.content,
      images = dbTweet.images and json.decode(dbTweet.images) or {},
      user = {
        name = dbTweet.username,
        avatar = dbTweet.avatar,
        banner = dbTweet.banner,
        bio = dbTweet.bio,
        verified = dbTweet.verified == 1
      },
      date = dbTweet.created_timestamp,
      likes = dbTweet.like_count or 0,
      reply_count = dbTweet.reply_count or 0
    })
  end
  
  TriggerClientEvent("twitter:refreshTweets", -1, formattedTweets)
end)

Phone.API.RegisterServerEvent("twitter:delTweet", function(src, tweet)
  local phone = GetPlayerPhone(src)
  local account = phone.getAccount("twitter")

  if not account then
    return
  end

  -- Get the full account data from database to ensure we have the ID
  local dbAccount = getTwitterAccountByUsername(account.username)
  if not dbAccount then
    return
  end

  -- Delete tweet from database (only if user owns it)
  MySQL.Async.execute("DELETE FROM homelands_twitter_tweets WHERE id = @id AND user_id = @user_id", {
    ["@id"] = tweet.id,
    ["@user_id"] = dbAccount.id
  })

  -- Refresh tweets for all clients
  local tweets = getTweetsFromDatabase(50, 0)
  local formattedTweets = {}
  for _, dbTweet in ipairs(tweets) do
    table.insert(formattedTweets, {
      id = dbTweet.id,
      msg = dbTweet.content,
      images = dbTweet.images and json.decode(dbTweet.images) or {},
      user = {
        name = dbTweet.username,
        avatar = dbTweet.avatar,
        banner = dbTweet.banner,
        bio = dbTweet.bio,
        verified = dbTweet.verified == 1
      },
      date = dbTweet.created_timestamp,
      likes = dbTweet.like_count or 0,
      reply_count = dbTweet.reply_count or 0
    })
  end
  
  TriggerClientEvent("twitter:refreshTweets", -1, formattedTweets)
end)

Phone.API.RegisterServerEvent("twitter:like", function(src, id)
  local phone = GetPlayerPhone(src)
  local account = phone.getAccount("twitter")

  if not account then
    return
  end

  -- Get the full account data from database to ensure we have the ID
  local dbAccount = getTwitterAccountByUsername(account.username)
  if not dbAccount then
    return
  end

  -- Check if already liked
  local alreadyLiked = promise.new()
  MySQL.Async.fetchScalar("SELECT COUNT(*) FROM homelands_twitter_likes WHERE tweet_id = @tweet_id AND user_id = @user_id", {
    ["@tweet_id"] = id,
    ["@user_id"] = dbAccount.id
  }, function(result)
    alreadyLiked:resolve(result > 0)
end)
  
  local isLiked = Citizen.Await(alreadyLiked)
  
  if isLiked then
    -- Unlike
    MySQL.Async.execute("DELETE FROM homelands_twitter_likes WHERE tweet_id = @tweet_id AND user_id = @user_id", {
      ["@tweet_id"] = id,
      ["@user_id"] = dbAccount.id
    })
  else
    -- Like
    MySQL.Async.execute("INSERT INTO homelands_twitter_likes (tweet_id, user_id) VALUES (@tweet_id, @user_id)", {
      ["@tweet_id"] = id,
      ["@user_id"] = dbAccount.id
    })
  end

  -- Refresh tweets for all clients
  local tweets = getTweetsFromDatabase(50, 0)
  local formattedTweets = {}
  for _, dbTweet in ipairs(tweets) do
    table.insert(formattedTweets, {
      id = dbTweet.id,
      msg = dbTweet.content,
      images = dbTweet.images and json.decode(dbTweet.images) or {},
      user = {
        name = dbTweet.username,
        avatar = dbTweet.avatar,
        banner = dbTweet.banner,
        bio = dbTweet.bio,
        verified = dbTweet.verified == 1
      },
      date = dbTweet.created_timestamp,
      likes = dbTweet.like_count or 0,
      reply_count = dbTweet.reply_count or 0
    })
  end
  
  TriggerClientEvent("twitter:refreshTweets", -1, formattedTweets)
end)

-- Profile System
Phone.API.RegisterServerEvent("twitter:getUserProfile", function(src, username)
  local account = getTwitterAccountByUsername(username)
  if not account then return nil end
  
  -- Get the full account data from database to ensure we have the ID
  local dbAccount = getTwitterAccountByUsername(account.username)
  if not dbAccount then
    return nil
  end
  
  -- Get follower/following counts
  local followerCount = promise.new()
  MySQL.Async.fetchScalar("SELECT COUNT(*) FROM homelands_twitter_follows WHERE following_id = @user_id", {
    ["@user_id"] = dbAccount.id
  }, function(result)
    followerCount:resolve(result)
end)
  
  local followingCount = promise.new()
  MySQL.Async.fetchScalar("SELECT COUNT(*) FROM homelands_twitter_follows WHERE follower_id = @user_id", {
    ["@user_id"] = dbAccount.id
  }, function(result)
    followingCount:resolve(result)
end)
  
  local tweetCount = promise.new()
  MySQL.Async.fetchScalar("SELECT COUNT(*) FROM homelands_twitter_tweets WHERE user_id = @user_id AND parent_tweet_id IS NULL", {
    ["@user_id"] = dbAccount.id
  }, function(result)
    tweetCount:resolve(result)
end)
  
  -- Check if current user follows this account
  local phone = GetPlayerPhone(src)
  local currentAccount = phone.getAccount("twitter")
  local isFollowing = false
  
  if currentAccount then
    local currentDbAccount = getTwitterAccountByUsername(currentAccount.username)
    if currentDbAccount then
      local followCheck = promise.new()
      MySQL.Async.fetchScalar("SELECT COUNT(*) FROM homelands_twitter_follows WHERE follower_id = @follower_id AND following_id = @following_id", {
        ["@follower_id"] = currentDbAccount.id,
        ["@following_id"] = dbAccount.id
      }, function(result)
        followCheck:resolve(result > 0)
end)
      isFollowing = Citizen.Await(followCheck)
    end
  end
  
  return {
    id = dbAccount.id,
    username = dbAccount.username,
    avatar = dbAccount.avatar,
    banner = dbAccount.banner,
    bio = dbAccount.bio,
    verified = dbAccount.verified == 1,
    created_at = dbAccount.created_at,
    followers = Citizen.Await(followerCount),
    following = Citizen.Await(followingCount),
    tweets = Citizen.Await(tweetCount),
    isFollowing = isFollowing
  }
end)

Phone.API.RegisterServerEvent("twitter:getUserTweets", function(src, username, offset)
  local account = getTwitterAccountByUsername(username)
  if not account then return {} end
  
  local tweets = getTweetsFromDatabase(20, offset or 0, account.id)
  
  -- Format tweets for frontend
  local formattedTweets = {}
  for _, tweet in ipairs(tweets) do
    table.insert(formattedTweets, {
      id = tweet.id,
      msg = tweet.content,
      images = tweet.images and json.decode(tweet.images) or {},
      user = {
        name = tweet.username,
        avatar = tweet.avatar,
        banner = tweet.banner,
        bio = tweet.bio,
        verified = tweet.verified == 1
      },
      date = tweet.created_timestamp,
      likes = tweet.like_count or 0,
      reply_count = tweet.reply_count or 0
    })
  end
  
  return formattedTweets
end)

-- Follow/Unfollow System
Phone.API.RegisterServerEvent("twitter:followUser", function(src, targetUsername)
  local phone = GetPlayerPhone(src)
  local account = phone.getAccount("twitter")
  
  if not account then return false end
  
  -- Get the full account data from database to ensure we have the ID
  local dbAccount = getTwitterAccountByUsername(account.username)
  if not dbAccount then
    return false
  end
  
  local targetAccount = getTwitterAccountByUsername(targetUsername)
  if not targetAccount or targetAccount.id == dbAccount.id then
    return false
  end
  
  -- Check if already following
  local alreadyFollowing = promise.new()
  MySQL.Async.fetchScalar("SELECT COUNT(*) FROM homelands_twitter_follows WHERE follower_id = @follower_id AND following_id = @following_id", {
    ["@follower_id"] = dbAccount.id,
    ["@following_id"] = targetAccount.id
  }, function(result)
    alreadyFollowing:resolve(result > 0)
  end)
  
  local isFollowing = Citizen.Await(alreadyFollowing)
  
  if isFollowing then
    -- Unfollow
    MySQL.Async.execute("DELETE FROM homelands_twitter_follows WHERE follower_id = @follower_id AND following_id = @following_id", {
      ["@follower_id"] = dbAccount.id,
      ["@following_id"] = targetAccount.id
    })
    return false
  else
    -- Follow
    MySQL.Async.execute("INSERT INTO homelands_twitter_follows (follower_id, following_id) VALUES (@follower_id, @following_id)", {
      ["@follower_id"] = dbAccount.id,
      ["@following_id"] = targetAccount.id
    })
    return true
  end
end)

Phone.API.RegisterServerEvent("twitter:searchUsers", function(src, query)
  if not query or query == "" then return {} end

  local phone = GetPlayerPhone(src)
  local account = phone.getAccount("twitter")

  local searchPromise = promise.new()
  MySQL.Async.fetchAll("SELECT username, avatar, verified FROM homelands_twitter_accounts WHERE username LIKE @query AND username != @self ORDER BY username ASC LIMIT 5", {
    ["@query"] = query .. "%",
    ["@self"] = account and account.username or ""
  }, function(result)
    searchPromise:resolve(result)
  end)

  local accounts = Citizen.Await(searchPromise)

  local formatted = {}
  for _, acc in ipairs(accounts) do
    table.insert(formatted, {
      username = acc.username,
      avatar = acc.avatar,
      verified = acc.verified == 1
    })
  end

  return formatted
end)

Phone.API.RegisterServerEvent("twitter:getFollowingTweets", function(src)
  local phone = GetPlayerPhone(src)
  local account = phone.getAccount("twitter")
  if not account then return {} end

  local dbAccount = getTwitterAccountByUsername(account.username)
  if not dbAccount then return {} end

  local tweetsPromise = promise.new()
  MySQL.Async.fetchAll([[
    SELECT t.*, a.username, a.avatar, a.banner, a.bio, a.verified,
           (SELECT COUNT(*) FROM homelands_twitter_likes WHERE tweet_id = t.id) as like_count,
           (SELECT COUNT(*) FROM homelands_twitter_tweets WHERE parent_tweet_id = t.id) as reply_count,
           UNIX_TIMESTAMP(t.created_at) as created_timestamp
    FROM homelands_twitter_tweets t
    JOIN homelands_twitter_accounts a ON t.user_id = a.id
    WHERE t.parent_tweet_id IS NULL
      AND t.user_id IN (SELECT following_id FROM homelands_twitter_follows WHERE follower_id = @follower_id)
    ORDER BY t.created_at DESC
    LIMIT 50
  ]], {
    ["@follower_id"] = dbAccount.id
  }, function(result)
    tweetsPromise:resolve(result)
  end)

  local tweets = Citizen.Await(tweetsPromise)

  local formattedTweets = {}
  for _, tweet in ipairs(tweets) do
    local likeCheck = promise.new()
    MySQL.Async.fetchScalar("SELECT COUNT(*) FROM homelands_twitter_likes WHERE tweet_id = @tweet_id AND user_id = @user_id", {
      ["@tweet_id"] = tweet.id,
      ["@user_id"] = dbAccount.id
    }, function(result)
      likeCheck:resolve(result > 0)
    end)

    table.insert(formattedTweets, {
      id = tweet.id,
      msg = tweet.content,
      images = tweet.images and json.decode(tweet.images) or {},
      user = {
        name = tweet.username,
        avatar = tweet.avatar,
        banner = tweet.banner,
        bio = tweet.bio,
        verified = tweet.verified == 1
      },
      date = tweet.created_timestamp,
      likes = tweet.like_count or 0,
      reply_count = tweet.reply_count or 0,
      isLiked = Citizen.Await(likeCheck)
    })
  end

  return formattedTweets
end)

-- Comment System
Phone.API.RegisterServerEvent("twitter:getTweetReplies", function(src, tweetId)
  local promise = promise.new()
  MySQL.Async.fetchAll([[
    SELECT t.*, a.username, a.avatar, a.banner, a.bio, a.verified,
           (SELECT COUNT(*) FROM homelands_twitter_likes WHERE tweet_id = t.id) as like_count,
           UNIX_TIMESTAMP(t.created_at) as created_timestamp
    FROM homelands_twitter_tweets t
    JOIN homelands_twitter_accounts a ON t.user_id = a.id
    WHERE t.parent_tweet_id = @parent_tweet_id
    ORDER BY t.created_at DESC
  ]], {
    ["@parent_tweet_id"] = tweetId
  }, function(result)
    promise:resolve(result)
  end)
  
  local replies = Citizen.Await(promise)
  
  -- Format replies for frontend
  local formattedReplies = {}
  for _, reply in ipairs(replies) do
    table.insert(formattedReplies, {
      id = reply.id,
      msg = reply.content,
      images = reply.images and json.decode(reply.images) or {},
      user = {
        name = reply.username,
        avatar = reply.avatar,
        banner = reply.banner,
        bio = reply.bio,
        verified = reply.verified == 1
      },
      date = reply.created_timestamp,
      likes = reply.like_count or 0
    })
  end
  
  return formattedReplies
end)

-- Profile Management
Phone.API.RegisterServerEvent("twitter:changeTwitterAvatar", function(src, avatar)
  local phone = GetPlayerPhone(src)
  local account = phone.getAccount("twitter")

  if not account then 
    print("ERROR: No account found for avatar update")
    return 
  end

  print("DEBUG: Updating avatar for user " .. account.username .. " to: " .. tostring(avatar))

  MySQL.Async.execute("UPDATE homelands_twitter_accounts SET avatar = @avatar WHERE username = @username", {
    ["@avatar"] = avatar,
    ["@username"] = account.username
  }, function(affectedRows)
    print("DEBUG: Avatar update affected " .. affectedRows .. " rows")
  end)

  account.avatar = avatar
  phone.setAccount("twitter", account)
end)

Phone.API.RegisterServerEvent("twitter:changeTwitterBanner", function(src, banner)
  local phone = GetPlayerPhone(src)
  local account = phone.getAccount("twitter")

  if not account then 
    print("ERROR: No account found for banner update")
    return 
  end

  print("DEBUG: Updating banner for user " .. account.username .. " to: " .. tostring(banner))

  MySQL.Async.execute("UPDATE homelands_twitter_accounts SET banner = @banner WHERE username = @username", {
    ["@banner"] = banner,
    ["@username"] = account.username
  }, function(affectedRows)
    print("DEBUG: Banner update affected " .. affectedRows .. " rows")
  end)

  account.banner = banner
  phone.setAccount("twitter", account)
end)

Phone.API.RegisterServerEvent("twitter:changeTwitterBio", function(src, bio)
  local phone = GetPlayerPhone(src)
  local account = phone.getAccount("twitter")

  if not account then 
    print("ERROR: No account found for bio update")
    return 
  end

  print("DEBUG: Updating bio for user " .. account.username .. " to: " .. tostring(bio))

  MySQL.Async.execute("UPDATE homelands_twitter_accounts SET bio = @bio WHERE username = @username", {
    ["@bio"] = bio,
    ["@username"] = account.username
  }, function(affectedRows)
    print("DEBUG: Bio update affected " .. affectedRows .. " rows")
  end)

  account.bio = bio
  phone.setAccount("twitter", account)
end)

Phone.API.RegisterServerEvent("twitter:replyToTweet", function(src, tweetId, content, images)
  local phone = GetPlayerPhone(src)
  local account = phone.getAccount("twitter")

  if not account then
    return
  end

  -- Get the full account data from database to ensure we have the ID
  local dbAccount = getTwitterAccountByUsername(account.username)
  if not dbAccount then
    return
  end

  local replyId = generateUUID()
  
  -- Insert reply into database
  local promise = promise.new()
  MySQL.Async.execute("INSERT INTO homelands_twitter_tweets (id, user_id, content, images, parent_tweet_id) VALUES (@id, @user_id, @content, @images, @parent_tweet_id)", {
    ["@id"] = replyId,
    ["@user_id"] = dbAccount.id,
    ["@content"] = content,
    ["@images"] = json.encode(images or {}),
    ["@parent_tweet_id"] = tweetId
  }, function()
    promise:resolve()
  end)
  
  Citizen.Await(promise)
  
  -- Send notifications to the original tweet author (simplified approach)
  MySQL.Async.fetchAll("SELECT user_id FROM homelands_twitter_tweets WHERE id = @tweet_id", {
    ["@tweet_id"] = tweetId
  }, function(result)
    if result[1] then
      local originalUserId = result[1].user_id
      MySQL.Async.fetchAll("SELECT username FROM homelands_twitter_accounts WHERE id = @user_id", {
        ["@user_id"] = originalUserId
      }, function(authorResult)
        if authorResult[1] then
          local originalAuthor = authorResult[1].username
          -- Send notification to original author
          for k, v in pairs(Phones) do
            local acc = v.getAccount('twitter')
            if acc and acc.username == originalAuthor then
              TriggerClientEvent("phone:notify", v.source, { 
                app = "twitter", 
                title = '@' .. account.username .. ' antwortete', 
                content = content, 
                sound = "notify.mp3" 
              })
            end
          end
        end
      end)
    end
  end)
end)

-- Verification System
Phone.API.RegisterServerEvent("twitter:setVerification", function(src, username, verified)
  local phone = GetPlayerPhone(src)
  local account = phone.getAccount("twitter")
  
  if not account then return false end
  
  -- Check if user has permission to set verification (admin check)
  -- You can add admin permission checks here
  
  MySQL.Async.execute("UPDATE homelands_twitter_accounts SET verified = @verified WHERE username = @username", {
    ["@verified"] = verified and 1 or 0,
    ["@username"] = username
  })
  
  return true
end)
