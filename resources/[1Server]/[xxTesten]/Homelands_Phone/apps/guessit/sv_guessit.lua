-- Guess it ? - Server (Wordle: Wortauswahl, Rateversuche, Leaderboard)

local WORD_LENGTH = 5
local MAX_TRIES = 6
local LEADERBOARD_SIZE = 10

-- Wortliste: deutsche Woerter mit genau 5 Buchstaben, ohne Umlaute/ss
local WORDS = {
  "APFEL", "TISCH", "STUHL", "LAMPE", "BLUME", "PFERD", "KATZE", "VOGEL", "FISCH", "WIESE",
  "STERN", "WOLKE", "REGEN", "SONNE", "BLITZ", "STURM", "FEUER", "LICHT", "NACHT", "ABEND",
  "WOCHE", "MONAT", "JAHRE", "UHREN", "VILLA", "BODEN", "MAUER", "OZEAN", "INSEL", "STEIN",
  "STAUB", "ASCHE", "RAUCH", "KERZE", "TORTE", "KEKSE", "HONIG", "MILCH", "SAHNE", "QUARK",
  "WURST", "SPECK", "SUPPE", "SALAT", "GURKE", "BEERE", "BIRNE", "MANGO", "NUDEL", "PIZZA",
  "PASTA", "TASSE", "KANNE", "GABEL", "REGAL", "DECKE", "FARBE", "STIFT", "BLATT", "SEITE",
  "WORTE", "TEXTE", "BRIEF", "MARKE", "KARTE", "SPIEL", "SIEGE", "KAMPF", "KRAFT", "MACHT",
  "KONTO", "LADEN", "MARKT", "PREIS", "WAREN", "KUNDE", "FIRMA", "PAUSE", "FEIER", "PARTY",
  "MUSIK", "KLANG", "TAKTE", "GEIGE", "FILME", "KINOS", "SERIE", "KRIMI", "ROMAN", "FABEL",
  "MAGIE", "HEXEN", "GEIST", "ENGEL", "TRAUM", "KRACH", "FRAGE", "LOGIK", "MENGE", "GANZE",
  "HALBE", "ECKEN", "KANTE", "KREIS", "LINIE", "PUNKT", "FLECK", "MITTE", "STADT", "PLATZ",
  "GLEIS", "AUTOS", "WAGEN", "MOTOR", "AMPEL", "KURVE", "HAFEN", "BOOTE", "SEGEL", "ANKER",
  "WELLE", "FLUSS", "TEICH", "SUMPF", "FARNE", "FORST", "BUSCH", "HECKE", "ZWEIG", "RINDE",
  "HALME", "ROSEN", "TULPE", "NELKE", "LILIE", "SAMEN", "ERNTE", "ACKER", "BAUER", "STALL",
  "ZIEGE", "SCHAF", "HENNE", "ENTEN", "TAUBE", "ADLER", "FALKE", "EULEN", "RABEN", "AMSEL",
  "MEISE", "SPATZ", "FUCHS", "LUCHS", "DACHS", "HASEN", "RATTE", "BIBER", "OTTER", "ROBBE",
  "KREBS", "ALGEN", "PERLE", "EISEN", "STAHL", "KOHLE", "GLANZ", "KETTE", "RINGE", "KRONE",
  "THRON", "LANZE", "HELME", "PFEIL", "BOGEN", "BEUTE", "FALLE", "ANGEL", "HAKEN", "FADEN",
  "NADEL", "KNOPF", "STOFF", "WOLLE", "LEDER", "SEIDE", "HOSEN", "KLEID", "JACKE", "SOCKE",
  "SCHAL", "GURTE", "KISTE", "DOSEN", "EIMER", "WANNE", "SEIFE", "HAARE", "ZUNGE", "LIPPE",
  "NASEN", "AUGEN", "OHREN", "STIRN", "WANGE", "KEHLE", "BRUST", "LUNGE", "LEBER", "NIERE",
  "MAGEN", "RIPPE", "NAGEL", "BEINE", "WADEN", "ZEHEN", "ADERN", "IDEEN", "ZIELE", "ANGST",
  "LIEBE", "STOLZ", "SCHAM", "WITZE", "FEIND", "TEAMS", "BANDE", "VATER", "ONKEL", "TANTE",
  "NEFFE", "ERBEN", "BRAUT", "PAARE", "DATEN", "HANDY", "AKKUS", "KABEL", "STROM", "FUNKE",
  "RADIO", "FOTOS", "VIDEO", "TASTE", "CODES", "VIRUS", "CHIPS", "LASER", "ERDEN", "MONDE",
  "VENUS", "KOMET", "ORBIT", "ALIEN", "START", "RUNDE", "POKAL", "REGEL", "DAMEN", "JOKER",
  "POKER", "WETTE", "ALARM", "DIEBE", "KNAST", "ZELLE", "JAGEN", "ZEUGE", "RECHT", "CHAOS",
  "KRISE", "KRIEG", "WAFFE", "BOMBE", "KUGEL", "KNALL", "AGENT", "SPION", "PIRAT", "DECKS",
  "CREWS", "LOTSE", "KURSE", "OSTEN", "OASEN", "KAMEL", "TIGER", "ZEBRA", "AFFEN", "KOBRA",
  "ECHSE", "LURCH", "BIENE", "WESPE", "RAUPE", "LARVE", "KLUFT", "BEBEN", "NEBEL", "FROST",
  "EISIG", "HAGEL", "ORKAN", "KLIMA", "HITZE", "KLEIN", "BRAUN", "BREIT", "LANGE", "LEISE",
  "SAUER", "WEICH", "GLATT", "LEERE", "STARK", "JUNGE", "ALTER", "WEISE", "FEIGE", "GEHEN",
  "SEHEN", "LESEN", "MALEN", "BAUEN", "HEBEN", "GEBEN", "LEBEN", "ESSEN", "REDEN", "SAGEN",
  "RUFEN", "RATEN", "HOLEN", "RUHEN", "ARENA", "CLOWN", "MASKE", "PROBE", "SZENE", "DRAMA",
  "OPERN", "TENOR", "NOTEN", "PAUKE", "HARFE", "ORGEL", "BANJO", "POLKA", "SAMBA", "TANGO",
  "SALSA", "DISCO", "CLUBS", "THEKE", "BIERE", "WEINE", "WODKA", "KAKAO", "MINZE", "CHILI",
  "CURRY", "LOLLI", "GUMMI", "SNACK", "KEBAB", "TACOS", "SUSHI", "GANGS",
}

math.randomseed(os.time())

-- Laufende Spiele pro Identifier (nur im Speicher, resettet beim Restart)
local games = {}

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

-- Wordle-Bewertung: hit = richtiger Platz, near = falscher Platz, miss = nicht im Wort
-- Doppelte Buchstaben werden wie im Original nur so oft markiert wie vorhanden.
local function evaluateGuess(solution, guess)
  local marks = {}
  local remaining = {}

  for i = 1, WORD_LENGTH do
    local s = solution:sub(i, i)
    if guess:sub(i, i) == s then
      marks[i] = "hit"
    else
      marks[i] = "miss"
      remaining[s] = (remaining[s] or 0) + 1
    end
  end

  for i = 1, WORD_LENGTH do
    if marks[i] ~= "hit" then
      local g = guess:sub(i, i)
      if (remaining[g] or 0) > 0 then
        marks[i] = "near"
        remaining[g] = remaining[g] - 1
      end
    end
  end

  return marks
end

local function round1(value)
  return math.floor(value * 10 + 0.5) / 10
end

-- Eigener Eintrag
local function getOwnEntry(identifier)
  local rows = dbFetchAll("SELECT wins, losses, points, total_tries, best_tries FROM homelands_guessit_scores WHERE identifier = @identifier", {
    ["@identifier"] = identifier
  })
  return rows[1]
end

-- Platzierung: Anzahl Spieler mit mehr Punkten + 1
local function getOwnRank(identifier)
  local rank = dbFetchScalar([[
    SELECT COUNT(*) + 1 FROM homelands_guessit_scores a
    WHERE a.points > (SELECT b.points FROM homelands_guessit_scores b WHERE b.identifier = @identifier)
  ]], { ["@identifier"] = identifier })
  return tonumber(rank)
end

-- Komplettes Datenpaket fuer die UI
local function buildData(identifier)
  local own = getOwnEntry(identifier)

  local rows = dbFetchAll([[
    SELECT identifier, name, wins, points, total_tries FROM homelands_guessit_scores
    ORDER BY points DESC, updated_at ASC
    LIMIT ]] .. LEADERBOARD_SIZE)

  local leaderboard = {}
  for i, row in ipairs(rows) do
    leaderboard[#leaderboard + 1] = {
      rank = i,
      name = row.name,
      points = row.points,
      wins = row.wins,
      avg = row.wins > 0 and round1(row.total_tries / row.wins) or nil,
      me = row.identifier == identifier
    }
  end

  return {
    points = own and own.points or 0,
    wins = own and own.wins or 0,
    losses = own and own.losses or 0,
    best = own and own.best_tries or 0,
    avg = (own and own.wins > 0) and round1(own.total_tries / own.wins) or nil,
    rank = own and getOwnRank(identifier) or nil,
    leaderboard = leaderboard
  }
end

-- Events ---------------------------------------------------------------------

-- Eigene Stats + Leaderboard laden
Phone.API.RegisterServerEvent("guessit:getData", function(src)
  local phone = GetPlayerPhone(src)
  if not phone then return nil end

  return buildData(phone.identifier)
end)

-- Spiel starten (laufendes Spiel wird fortgesetzt, sonst neues Wort)
Phone.API.RegisterServerEvent("guessit:start", function(src)
  local phone = GetPlayerPhone(src)
  if not phone then return nil end

  local game = games[phone.identifier]
  if not game then
    game = { word = WORDS[math.random(#WORDS)], guesses = {} }
    games[phone.identifier] = game
  end

  local rows = {}
  for _, g in ipairs(game.guesses) do
    rows[#rows + 1] = { word = g.word, marks = g.marks }
  end

  return { length = WORD_LENGTH, maxTries = MAX_TRIES, guesses = rows }
end)

-- Rateversuch pruefen
Phone.API.RegisterServerEvent("guessit:guess", function(src, word)
  local phone = GetPlayerPhone(src)
  if not phone then return nil end

  local game = games[phone.identifier]
  if not game then return { ok = false } end

  word = tostring(word or ""):upper()
  if #word ~= WORD_LENGTH or word:match("[^A-Z]") then return { ok = false } end
  if #game.guesses >= MAX_TRIES then return { ok = false } end

  local marks = evaluateGuess(game.word, word)
  game.guesses[#game.guesses + 1] = { word = word, marks = marks }

  local tries = #game.guesses
  local won = word == game.word
  local lost = not won and tries >= MAX_TRIES

  local result = { ok = true, marks = marks, tries = tries, won = won, lost = lost }

  if won or lost then
    games[phone.identifier] = nil
    result.solution = game.word

    local firstName, lastName = GetPlayerName(src)
    local fullName = firstName .. " " .. lastName

    -- Punkte: je weniger Versuche, desto mehr (6 Punkte bei 1 Versuch, 1 Punkt bei 6)
    local points = won and (MAX_TRIES + 1 - tries) or 0

    dbExecute([[
      INSERT INTO homelands_guessit_scores (identifier, name, wins, losses, points, total_tries, best_tries)
      VALUES (@identifier, @name, @win, @loss, @points, @triesWon, @triesWon)
      ON DUPLICATE KEY UPDATE
        name = @name,
        wins = wins + @win,
        losses = losses + @loss,
        points = points + @points,
        total_tries = total_tries + @triesWon,
        best_tries = CASE
          WHEN @win = 0 THEN best_tries
          WHEN best_tries = 0 THEN @triesWon
          ELSE LEAST(best_tries, @triesWon)
        END
    ]], {
      ["@identifier"] = phone.identifier,
      ["@name"] = fullName,
      ["@win"] = won and 1 or 0,
      ["@loss"] = lost and 1 or 0,
      ["@points"] = points,
      ["@triesWon"] = won and tries or 0
    })

    result.points = points
    result.data = buildData(phone.identifier)
  end

  return result
end)
