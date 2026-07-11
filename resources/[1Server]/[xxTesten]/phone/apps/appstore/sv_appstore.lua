-- App Store - Server (Kaeufe vom Guthaben + Bewertungen)

local MAX_REVIEW_LENGTH = 500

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

-- Helper ---------------------------------------------------------------------

local function getAppConfig(appId)
  for _, app in pairs(Config.Apps) do
    if app.id == appId then
      return app
    end
  end
  return nil
end

local function getAppPrice(appId)
  local app = getAppConfig(appId)
  if not app then return 0 end
  return tonumber(app.price) or 0
end

local function hasPurchased(identifier, appId)
  local count = dbFetchScalar("SELECT COUNT(1) FROM homelands_appstore_purchases WHERE identifier=@identifier AND app=@app", {
    ["@identifier"] = identifier,
    ["@app"] = appId
  })
  return (tonumber(count) or 0) > 0
end

local function getPurchases(identifier)
  local rows = dbFetchAll("SELECT app FROM homelands_appstore_purchases WHERE identifier=@identifier", {
    ["@identifier"] = identifier
  })

  local purchases = {}
  for _, row in pairs(rows) do
    purchases[#purchases + 1] = row.app
  end
  return purchases
end

-- Durchschnitt + Anzahl der Bewertungen pro App
local function getRatingSummaries()
  local rows = dbFetchAll("SELECT app, COUNT(*) AS count, AVG(rating) AS average FROM homelands_appstore_reviews GROUP BY app")

  local ratings = {}
  for _, row in pairs(rows) do
    ratings[row.app] = {
      count = tonumber(row.count) or 0,
      average = tonumber(row.average) or 0
    }
  end
  return ratings
end

local function ownsApp(phone, appId)
  for _, app in pairs(phone.getApps()) do
    if app == appId then
      return true
    end
  end
  return false
end

-- Store-Daten ----------------------------------------------------------------

Phone.API.RegisterServerEvent('phone:getInstalledApps', function(src)
  local phone = GetPlayerPhone(src)
  return phone.getApps()
end)

-- Dynamische Store-Daten: Installiert, Gekauft, Guthaben, Bewertungen
Phone.API.RegisterServerEvent('appstore:getStore', function(src)
  local phone = GetPlayerPhone(src)
  if not phone then return nil end

  local balance = 0
  if Config.BalanceSystem.enabled then
    balance = tonumber(GetPlayerBalance(phone.identifier)) or 0
  end

  return {
    installed = phone.getApps(),
    purchased = getPurchases(phone.identifier),
    balance = balance,
    balanceEnabled = Config.BalanceSystem.enabled,
    ratings = getRatingSummaries()
  }
end)

-- Kauf -----------------------------------------------------------------------

Phone.API.RegisterServerEvent('appstore:buyApp', function(src, data)
  local phone = GetPlayerPhone(src)
  if not phone then return { success = false, reason = "error" } end

  local app = getAppConfig(data.app)
  if not app or app.default then
    return { success = false, reason = "error" }
  end

  local price = tonumber(app.price) or 0

  -- Kostenlose Apps (oder Guthaben-System deaktiviert) brauchen keinen Kauf
  if price <= 0 or not Config.BalanceSystem.enabled then
    return { success = true, balance = Config.BalanceSystem.enabled and GetPlayerBalance(phone.identifier) or 0 }
  end

  -- Bereits gekauft -> Neuinstallation ist kostenlos
  if hasPurchased(phone.identifier, app.id) then
    return { success = true, balance = GetPlayerBalance(phone.identifier) }
  end

  local ok, newBalance = DeductBalance(phone.identifier, price)
  if not ok then
    return { success = false, reason = "insufficient", balance = newBalance }
  end

  dbExecute("INSERT IGNORE INTO homelands_appstore_purchases (identifier, app, price) VALUES (@identifier, @app, @price)", {
    ["@identifier"] = phone.identifier,
    ["@app"] = app.id,
    ["@price"] = price
  })

  return { success = true, balance = newBalance }
end)

Phone.API.RegisterServerEvent('phone:installApp', function(src, data)
  local phone = GetPlayerPhone(src)
  if not phone then return end

  -- Kostenpflichtige Apps nur installieren, wenn sie gekauft wurden
  if Config.BalanceSystem.enabled and getAppPrice(data.app) > 0 then
    if not hasPurchased(phone.identifier, data.app) then
      return
    end
  end

  phone.addApp(data.app)
end)

Phone.API.RegisterServerEvent('phone:uninstallApp', function(src, data)
  local phone = GetPlayerPhone(src)
  phone.removeApp(data.app)
end)

-- Bewertungen ----------------------------------------------------------------

local function getReviewsForApp(identifier, appId)
  local rows = dbFetchAll([[
    SELECT id, identifier, author, rating, review, UNIX_TIMESTAMP(updated_at) AS timestamp
    FROM homelands_appstore_reviews
    WHERE app=@app
    ORDER BY updated_at DESC
    LIMIT 50
  ]], {
    ["@app"] = appId
  })

  local reviews = {}
  for _, row in pairs(rows) do
    reviews[#reviews + 1] = {
      id = row.id,
      author = row.author,
      rating = tonumber(row.rating) or 0,
      review = row.review,
      timestamp = tonumber(row.timestamp) or 0,
      own = row.identifier == identifier
    }
  end
  return reviews
end

Phone.API.RegisterServerEvent('appstore:getReviews', function(src, data)
  local phone = GetPlayerPhone(src)
  if not phone or not data or not data.app then return nil end

  return {
    reviews = getReviewsForApp(phone.identifier, data.app),
    ratings = getRatingSummaries()
  }
end)

Phone.API.RegisterServerEvent('appstore:submitReview', function(src, data)
  local phone = GetPlayerPhone(src)
  if not phone or not data or not data.app then return nil end

  local app = getAppConfig(data.app)
  if not app or app.default then return nil end

  -- Nur bewerten, wer die App installiert (oder gekauft) hat
  if not ownsApp(phone, app.id) and not hasPurchased(phone.identifier, app.id) then
    return nil
  end

  local rating = math.floor(tonumber(data.rating) or 0)
  if rating < 1 then rating = 1 end
  if rating > 5 then rating = 5 end

  local review = tostring(data.review or "")
  if #review > MAX_REVIEW_LENGTH then
    review = review:sub(1, MAX_REVIEW_LENGTH)
  end

  local account = phone.getAccount('main')
  local author = (account and account.name) or phone.getNumber()

  dbExecute([[
    INSERT INTO homelands_appstore_reviews (identifier, app, author, rating, review)
    VALUES (@identifier, @app, @author, @rating, @review)
    ON DUPLICATE KEY UPDATE author=@author, rating=@rating, review=@review
  ]], {
    ["@identifier"] = phone.identifier,
    ["@app"] = app.id,
    ["@author"] = author,
    ["@rating"] = rating,
    ["@review"] = review
  })

  return {
    reviews = getReviewsForApp(phone.identifier, app.id),
    ratings = getRatingSummaries()
  }
end)

Phone.API.RegisterServerEvent('appstore:deleteReview', function(src, data)
  local phone = GetPlayerPhone(src)
  if not phone or not data or not data.app then return nil end

  dbExecute("DELETE FROM homelands_appstore_reviews WHERE identifier=@identifier AND app=@app", {
    ["@identifier"] = phone.identifier,
    ["@app"] = data.app
  })

  return {
    reviews = getReviewsForApp(phone.identifier, data.app),
    ratings = getRatingSummaries()
  }
end)
