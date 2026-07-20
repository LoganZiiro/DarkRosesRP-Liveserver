-- Sneaky (Snake) Game - Server (Highscores + Leaderboard)

local MAX_SCORE = 5000 -- Obergrenze gegen manipulierte Scores
local LEADERBOARD_SIZE = 10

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

-- Eigener Eintrag (best_score + Anzahl Spiele)
local function getOwnEntry(identifier)
  local rows = dbFetchAll("SELECT best_score, games FROM homelands_sneaky_scores WHERE identifier = @identifier", {
    ["@identifier"] = identifier
  })
  return rows[1]
end

-- Platzierung: Anzahl Spieler mit besserem Score + 1
local function getOwnRank(identifier)
  local rank = dbFetchScalar([[
    SELECT COUNT(*) + 1 FROM homelands_sneaky_scores a
    WHERE a.best_score > (SELECT b.best_score FROM homelands_sneaky_scores b WHERE b.identifier = @identifier)
  ]], { ["@identifier"] = identifier })
  return tonumber(rank)
end

-- Komplettes Datenpaket fuer die UI
local function buildData(identifier)
  local own = getOwnEntry(identifier)

  local rows = dbFetchAll([[
    SELECT identifier, name, best_score FROM homelands_sneaky_scores
    ORDER BY best_score DESC, updated_at ASC
    LIMIT ]] .. LEADERBOARD_SIZE)

  local leaderboard = {}
  for i, row in ipairs(rows) do
    leaderboard[#leaderboard + 1] = {
      rank = i,
      name = row.name,
      score = row.best_score,
      me = row.identifier == identifier
    }
  end

  return {
    best = own and own.best_score or 0,
    games = own and own.games or 0,
    rank = own and getOwnRank(identifier) or nil,
    leaderboard = leaderboard
  }
end

-- Events ---------------------------------------------------------------------

-- Eigene Stats + Leaderboard laden
Phone.API.RegisterServerEvent("sneaky:getData", function(src)
  local phone = GetPlayerPhone(src)
  if not phone then return nil end

  return buildData(phone.identifier)
end)

-- Score eintragen (nur wenn besser als der bisherige Bestwert)
Phone.API.RegisterServerEvent("sneaky:submitScore", function(src, score)
  local phone = GetPlayerPhone(src)
  if not phone then return nil end

  score = math.floor(tonumber(score) or 0)
  if score < 0 then score = 0 end
  if score > MAX_SCORE then score = MAX_SCORE end

  local firstName, lastName = GetPlayerName(src)
  local fullName = firstName .. " " .. lastName

  dbExecute([[
    INSERT INTO homelands_sneaky_scores (identifier, name, best_score, games)
    VALUES (@identifier, @name, @score, 1)
    ON DUPLICATE KEY UPDATE
      name = @name,
      best_score = GREATEST(best_score, @score),
      games = games + 1
  ]], {
    ["@identifier"] = phone.identifier,
    ["@name"] = fullName,
    ["@score"] = score
  })

  return buildData(phone.identifier)
end)
