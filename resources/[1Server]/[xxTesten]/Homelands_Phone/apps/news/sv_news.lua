-- News-App (Server)
-- Staatliche Fraktionen (per Config.News.editors freigegebene Jobs ab einem
-- Mindest-Dienstgrad) koennen News-Beitraege und Warnungen veroeffentlichen,
-- bearbeiten und loeschen. Alle anderen Spieler koennen die Beitraege nur lesen.
-- Beim Veroeffentlichen wird die Liste live an alle offenen Handys gepusht;
-- neue Warnungen loesen (optional) eine Benachrichtigung bei allen Spielern aus.

local CFG = Config.News or { enabled = false, editors = {}, categories = {}, warning = { levels = {} } }

-- Tabelle anlegen (idempotent) ---------------------------------------------------
CreateThread(function()
  local done = promise.new()
  MySQL.Async.execute([[
    CREATE TABLE IF NOT EXISTS `homelands_phone_news` (
      `id` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
      `kind` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'news',
      `category` varchar(32) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
      `level` varchar(16) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
      `title` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
      `body` longtext COLLATE utf8mb4_unicode_ci,
      `image` varchar(512) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
      `pinned` tinyint(1) NOT NULL DEFAULT 0,
      `author_identifier` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
      `author_name` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
      `author_job` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
      `author_label` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
      `author_color` varchar(16) COLLATE utf8mb4_unicode_ci DEFAULT 'blue',
      `created_at` bigint(20) NOT NULL DEFAULT 0,
      `updated_at` bigint(20) NOT NULL DEFAULT 0,
      `updated_by` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
      PRIMARY KEY (`id`),
      KEY `kind` (`kind`),
      KEY `created_at` (`created_at`)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  ]], {}, function() done:resolve() end)
  Citizen.Await(done)
end)

-- Helfer -------------------------------------------------------------------------

local function execSync(query, params)
  local p = promise.new()
  MySQL.Async.execute(query, params, function(affected) p:resolve(affected) end)
  return Citizen.Await(p)
end

local function fetchSync(query, params)
  local p = promise.new()
  MySQL.Async.fetchAll(query, params, function(result) p:resolve(result or {}) end)
  return Citizen.Await(p)
end

-- Anzeigename zu einem Identifier (ESX users / QB)
local function GetNameByIdentifier(identifier)
  if not identifier then return nil end

  if Config.UsingQB then
    local src = GetPlayerFromIdentifier(identifier)
    if src then
      local fn, ln = GetPlayerName(src)
      if fn then return (fn .. " " .. ln) end
    end
    return nil
  end

  local result = fetchSync("SELECT firstname, lastname FROM users WHERE identifier=@id", {
    ["@id"] = identifier
  })
  if result[1] then
    local name = ((result[1].firstname or "") .. " " .. (result[1].lastname or "")):gsub("^%s*(.-)%s*$", "%1")
    if name ~= "" then return name end
  end
  return nil
end

-- Aktueller Job + Dienstgrad eines Spielers (frameworkuebergreifend)
local function GetPlayerJob(src)
  if Config.UsingESX then
    local xPlayer = ESX and ESX.GetPlayerFromId(src)
    if xPlayer and xPlayer.job then
      return xPlayer.job.name, tonumber(xPlayer.job.grade) or 0
    end
  elseif Config.UsingQB then
    local Player = QBCore and QBCore.Functions.GetPlayer(src)
    if Player and Player.PlayerData and Player.PlayerData.job then
      local job = Player.PlayerData.job
      local grade = job.grade and (job.grade.level or job.grade) or 0
      return job.name, tonumber(grade) or 0
    end
  end
  return nil, 0
end

-- Passenden Redaktions-Eintrag fuer den Spieler finden (Job + Mindest-Range)
local function GetEditorFor(src)
  if not CFG.enabled then return nil end
  local jobName, grade = GetPlayerJob(src)
  if not jobName then return nil end
  for _, editor in ipairs(CFG.editors or {}) do
    if editor.job == jobName and grade >= (tonumber(editor.minGrade) or 0) then
      return editor
    end
  end
  return nil
end

-- Config-Bloecke, die die UI zum Rendern braucht
local function publicConfig()
  return {
    categories = CFG.categories or {},
    warningLevels = (CFG.warning and CFG.warning.levels) or {},
  }
end

local function formatArticle(row)
  return {
    id = row.id,
    kind = row.kind or "news",
    category = row.category,
    level = row.level,
    title = row.title or "",
    body = row.body or "",
    image = row.image,
    pinned = row.pinned == 1,
    authorName = row.author_name,
    authorLabel = row.author_label,
    authorColor = row.author_color or "blue",
    createdAt = row.created_at,
    updatedAt = row.updated_at,
    updatedBy = row.updated_by,
  }
end

local function fetchArticles()
  local limit = tonumber(CFG.maxArticles) or 150
  if limit <= 0 then limit = 500 end
  local rows = fetchSync(
    "SELECT * FROM homelands_phone_news ORDER BY pinned DESC, created_at DESC LIMIT " .. limit, {}
  )
  local list = {}
  for _, row in ipairs(rows) do
    list[#list + 1] = formatArticle(row)
  end
  return list
end

-- Aelteste (nicht angepinnte) Beitraege abschneiden
local function pruneArticles()
  local limit = tonumber(CFG.maxArticles) or 0
  if limit <= 0 then return end
  execSync([[
    DELETE FROM homelands_phone_news
    WHERE pinned = 0 AND id NOT IN (
      SELECT id FROM (
        SELECT id FROM homelands_phone_news ORDER BY pinned DESC, created_at DESC LIMIT @lim
      ) keep
    )
  ]], { ["@lim"] = limit })
end

-- Alle offenen Handys neu laden lassen
local function broadcastRefresh()
  for src, _ in pairs(Phones) do
    TriggerClientEvent("news:refresh", src)
  end
end

-- Benachrichtigung an alle eingeschalteten Handys (Warnungen)
local function notifyAll(title, content)
  for src, _ in pairs(Phones) do
    TriggerClientEvent("phone:notify", src, {
      app = "news",
      title = title,
      content = content,
      sound = "notify.mp3",
    })
  end
end

-- Server-Events ------------------------------------------------------------------

Phone.API.RegisterServerEvent("news:get", function(source)
  if not CFG.enabled then
    return { articles = {}, canEdit = false, config = publicConfig() }
  end

  local editor = GetEditorFor(source)
  return {
    articles = fetchArticles(),
    canEdit = editor ~= nil,
    editorLabel = editor and editor.label or nil,
    editorColor = editor and editor.color or "blue",
    config = publicConfig(),
  }
end)

Phone.API.RegisterServerEvent("news:save", function(source, data)
  if not CFG.enabled then return { ok = false, error = "disabled" } end
  if not data then return { ok = false } end

  local editor = GetEditorFor(source)
  if not editor then return { ok = false, error = "no_permission" } end

  local phone = GetPlayerPhone(source)
  local identifier = phone and phone.identifier
  local editorName = (identifier and GetNameByIdentifier(identifier)) or "Redaktion"
  local now = os.time()

  local kind = data.kind == "warning" and "warning" or "news"
  local title = tostring(data.title or ""):sub(1, 255)
  local body = tostring(data.body or "")
  local image = data.image and tostring(data.image):sub(1, 512) or nil
  local pinned = data.pinned and 1 or 0
  local category = kind == "news" and (data.category and tostring(data.category):sub(1, 32)) or nil
  local level = kind == "warning" and (data.level and tostring(data.level):sub(1, 16) or "warning") or nil

  if title == "" then return { ok = false, error = "empty_title" } end

  local existing = fetchSync("SELECT id, kind FROM homelands_phone_news WHERE id=@id", { ["@id"] = data.id })

  if not existing[1] then
    -- Neuer Beitrag
    if not data.new then return { ok = false } end
    local id = tostring(data.id or (tostring(now) .. "_" .. tostring(math.random(1000, 9999))))
    execSync([[
      INSERT INTO homelands_phone_news
        (id, kind, category, level, title, body, image, pinned,
         author_identifier, author_name, author_job, author_label, author_color,
         created_at, updated_at, updated_by)
      VALUES (@id, @kind, @cat, @lvl, @t, @b, @img, @pin,
         @ai, @an, @aj, @al, @ac, @ca, @ua, @ub)
    ]], {
      ["@id"] = id, ["@kind"] = kind, ["@cat"] = category or '', ["@lvl"] = level or '',
      ["@t"] = title, ["@b"] = body, ["@img"] = image or '', ["@pin"] = pinned,
      ["@ai"] = identifier or '', ["@an"] = editorName, ["@aj"] = editor.job or '',
      ["@al"] = editor.label or '', ["@ac"] = editor.color or 'blue',
      ["@ca"] = now, ["@ua"] = now, ["@ub"] = editorName
    })

    pruneArticles()
    broadcastRefresh()

    -- Neue Warnung -> alle Spieler benachrichtigen
    if kind == "warning" and CFG.warning and CFG.warning.notifyAll then
      notifyAll("⚠️ " .. (editor.label or "Warnung"), title)
    end

    return { ok = true }
  end

  -- Bestehenden Beitrag aktualisieren
  execSync([[
    UPDATE homelands_phone_news
    SET kind=@kind, category=@cat, level=@lvl, title=@t, body=@b, image=@img, pinned=@pin,
        updated_at=@ua, updated_by=@ub
    WHERE id=@id
  ]], {
    ["@id"] = data.id, ["@kind"] = kind, ["@cat"] = category or '', ["@lvl"] = level or '',
    ["@t"] = title, ["@b"] = body, ["@img"] = image or '', ["@pin"] = pinned,
    ["@ua"] = now, ["@ub"] = editorName
  })

  broadcastRefresh()
  return { ok = true }
end)

Phone.API.RegisterServerEvent("news:delete", function(source, data)
  if not CFG.enabled then return { ok = false } end
  if not data or not data.id then return { ok = false } end

  local editor = GetEditorFor(source)
  if not editor then return { ok = false, error = "no_permission" } end

  execSync("DELETE FROM homelands_phone_news WHERE id=@id", { ["@id"] = data.id })
  broadcastRefresh()
  return { ok = true }
end)
