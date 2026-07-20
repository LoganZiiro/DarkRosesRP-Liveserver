-- Weazel News App (Server)
-- Jobgebundene Redaktion (per Config.WeazelNews.editors freigegebene Jobs ab
-- einem Mindest-Dienstgrad) kann Artikel im Baukasten-Editor verfassen, als
-- Entwurf speichern, veroeffentlichen, bearbeiten und loeschen. Alle Spieler
-- mit installierter App koennen veroeffentlichte Artikel lesen (Aufrufe
-- zaehlen automatisch mit) und kommentieren. Kommentare kann der Verfasser
-- selbst oder jedes aktuelle Redaktionsmitglied loeschen.

local CFG = Config.WeazelNews or { enabled = false, editors = {}, categories = {} }

-- Tabellen anlegen (idempotent) ---------------------------------------------------
CreateThread(function()
  local done = promise.new()
  MySQL.Async.execute([[
    CREATE TABLE IF NOT EXISTS `homelands_weazelnews_articles` (
      `id` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
      `status` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'draft',
      `category` varchar(32) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
      `title` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
      `excerpt` varchar(280) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
      `cover_image` varchar(512) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
      `blocks` longtext COLLATE utf8mb4_unicode_ci,
      `featured` tinyint(1) NOT NULL DEFAULT 0,
      `author_identifier` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
      `author_name` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
      `author_job` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
      `author_label` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
      `views` int(11) NOT NULL DEFAULT 0,
      `created_at` bigint(20) NOT NULL DEFAULT 0,
      `updated_at` bigint(20) NOT NULL DEFAULT 0,
      `updated_by` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
      `published_at` bigint(20) NOT NULL DEFAULT 0,
      PRIMARY KEY (`id`),
      KEY `status` (`status`),
      KEY `category` (`category`),
      KEY `created_at` (`created_at`),
      KEY `author_identifier` (`author_identifier`)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  ]], {}, function() done:resolve() end)
  Citizen.Await(done)

  local done2 = promise.new()
  MySQL.Async.execute([[
    CREATE TABLE IF NOT EXISTS `homelands_weazelnews_comments` (
      `id` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
      `article_id` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
      `author_identifier` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
      `author_name` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
      `content` varchar(500) COLLATE utf8mb4_unicode_ci NOT NULL,
      `created_at` bigint(20) NOT NULL DEFAULT 0,
      PRIMARY KEY (`id`),
      KEY `article_id` (`article_id`),
      KEY `created_at` (`created_at`)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  ]], {}, function() done2:resolve() end)
  Citizen.Await(done2)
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

local function generateUUID()
  local template = "xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx"
  return string.gsub(template, "[xy]", function(c)
    local v = (c == "x") and math.random(0, 0xf) or math.random(8, 0xb)
    return string.format("%x", v)
  end)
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

local function publicConfig()
  return {
    categories = CFG.categories or {},
  }
end

local function formatSummary(row)
  return {
    id = row.id,
    status = row.status or "draft",
    category = row.category,
    title = row.title or "",
    excerpt = row.excerpt or "",
    coverImage = row.cover_image,
    featured = row.featured == 1,
    authorName = row.author_name,
    authorLabel = row.author_label,
    views = tonumber(row.views) or 0,
    createdAt = row.created_at,
    updatedAt = row.updated_at,
    publishedAt = row.published_at,
  }
end

local function formatArticle(row)
  local ok, blocks = pcall(json.decode, row.blocks or "[]")
  return {
    id = row.id,
    status = row.status or "draft",
    category = row.category,
    title = row.title or "",
    excerpt = row.excerpt or "",
    coverImage = row.cover_image,
    blocks = (ok and blocks) or {},
    featured = row.featured == 1,
    authorName = row.author_name,
    authorJob = row.author_job,
    authorLabel = row.author_label,
    views = tonumber(row.views) or 0,
    createdAt = row.created_at,
    updatedAt = row.updated_at,
    updatedBy = row.updated_by,
    publishedAt = row.published_at,
  }
end

-- Aelteste veroeffentlichte Artikel abschneiden (Entwuerfe bleiben unangetastet)
local function pruneArticles()
  local limit = tonumber(CFG.maxArticles) or 0
  if limit <= 0 then return end
  execSync([[
    DELETE FROM homelands_weazelnews_articles
    WHERE status = 'published' AND id NOT IN (
      SELECT id FROM (
        SELECT id FROM homelands_weazelnews_articles WHERE status = 'published'
        ORDER BY featured DESC, published_at DESC LIMIT @lim
      ) keep
    )
  ]], { ["@lim"] = limit })
end

-- Alle offenen Handys ueber eine Aenderung informieren
local function broadcastRefresh(what, extra)
  local payload = extra or {}
  payload.what = what
  for src, _ in pairs(Phones) do
    TriggerClientEvent("weazelnews:refresh", src, payload)
  end
end

-- Server-Events: Artikel -----------------------------------------------------------

Phone.API.RegisterServerEvent("weazelnews:getFeed", function(source)
  if not CFG.enabled then
    return { articles = {}, canEdit = false, config = publicConfig() }
  end

  local editor = GetEditorFor(source)
  local limit = tonumber(CFG.maxArticles) or 200
  if limit <= 0 then limit = 500 end

  local rows = fetchSync(
    "SELECT * FROM homelands_weazelnews_articles WHERE status='published' ORDER BY featured DESC, published_at DESC LIMIT " .. limit,
    {}
  )
  local list = {}
  for _, row in ipairs(rows) do
    list[#list + 1] = formatSummary(row)
  end

  return {
    articles = list,
    canEdit = editor ~= nil,
    editorLabel = editor and editor.label or nil,
    editorColor = editor and editor.color or "red",
    config = publicConfig(),
  }
end)

Phone.API.RegisterServerEvent("weazelnews:getArticle", function(source, data)
  local articleId = data and data.id
  if not CFG.enabled or not articleId then return nil end

  local rows = fetchSync("SELECT * FROM homelands_weazelnews_articles WHERE id=@id", { ["@id"] = articleId })
  local row = rows[1]
  if not row then return nil end

  local editor = GetEditorFor(source)
  local phone = GetPlayerPhone(source)
  local identifier = phone and phone.identifier

  if row.status ~= "published" then
    -- Entwuerfe nur fuer den Autor oder die aktuelle Redaktion sichtbar
    if not editor and row.author_identifier ~= identifier then
      return nil
    end
  else
    execSync("UPDATE homelands_weazelnews_articles SET views = views + 1 WHERE id=@id", { ["@id"] = articleId })
    row.views = (tonumber(row.views) or 0) + 1
  end

  local article = formatArticle(row)
  article.canEdit = editor ~= nil
  return article
end)

Phone.API.RegisterServerEvent("weazelnews:getMyDrafts", function(source)
  local editor = GetEditorFor(source)
  if not editor then return {} end

  local phone = GetPlayerPhone(source)
  local identifier = phone and phone.identifier
  if not identifier then return {} end

  local rows = fetchSync(
    "SELECT * FROM homelands_weazelnews_articles WHERE status='draft' AND author_identifier=@id ORDER BY updated_at DESC",
    { ["@id"] = identifier }
  )
  local list = {}
  for _, row in ipairs(rows) do
    list[#list + 1] = formatSummary(row)
  end
  return list
end)

Phone.API.RegisterServerEvent("weazelnews:saveArticle", function(source, data)
  if not CFG.enabled then return { ok = false, error = "disabled" } end
  if not data then return { ok = false } end

  local editor = GetEditorFor(source)
  if not editor then return { ok = false, error = "no_permission" } end

  local phone = GetPlayerPhone(source)
  local identifier = phone and phone.identifier
  local authorName = (identifier and GetNameByIdentifier(identifier)) or "Redaktion"
  local now = os.time()

  local title = tostring(data.title or ""):sub(1, 255)
  if title == "" then return { ok = false, error = "empty_title" } end

  local status = data.status == "published" and "published" or "draft"
  local excerpt = data.excerpt and tostring(data.excerpt):sub(1, 280) or ''
  local category = data.category and tostring(data.category):sub(1, 32) or ''
  local coverImage = data.coverImage and tostring(data.coverImage):sub(1, 512) or ''
  local featured = data.featured and 1 or 0
  local blocks = json.encode(type(data.blocks) == "table" and data.blocks or {})

  local existing = fetchSync(
    "SELECT id, status, published_at FROM homelands_weazelnews_articles WHERE id=@id",
    { ["@id"] = data.id }
  )

  if not existing[1] then
    if not data.new then return { ok = false } end
    local id = tostring(data.id or generateUUID())
    execSync([[
      INSERT INTO homelands_weazelnews_articles
        (id, status, category, title, excerpt, cover_image, blocks, featured,
         author_identifier, author_name, author_job, author_label,
         created_at, updated_at, updated_by, published_at)
      VALUES (@id, @status, @cat, @t, @ex, @cov, @blocks, @feat,
         @ai, @an, @aj, @al, @ca, @ua, @ub, @pa)
    ]], {
      ["@id"] = id, ["@status"] = status, ["@cat"] = category, ["@t"] = title,
      ["@ex"] = excerpt, ["@cov"] = coverImage, ["@blocks"] = blocks, ["@feat"] = featured,
      ["@ai"] = identifier or '', ["@an"] = authorName, ["@aj"] = editor.job or '',
      ["@al"] = editor.label or '',
      ["@ca"] = now, ["@ua"] = now, ["@ub"] = authorName,
      ["@pa"] = status == "published" and now or 0,
    })

    pruneArticles()
    if status == "published" then
      broadcastRefresh("articles")
    end

    return { ok = true, id = id }
  end

  -- Bestehenden Artikel aktualisieren (jedes aktuelle Redaktionsmitglied darf)
  local publishedAt = tonumber(existing[1].published_at) or 0
  if status == "published" and publishedAt == 0 then
    publishedAt = now
  end

  execSync([[
    UPDATE homelands_weazelnews_articles
    SET status=@status, category=@cat, title=@t, excerpt=@ex, cover_image=@cov, blocks=@blocks,
        featured=@feat, updated_at=@ua, updated_by=@ub, published_at=@pa
    WHERE id=@id
  ]], {
    ["@id"] = data.id, ["@status"] = status, ["@cat"] = category, ["@t"] = title,
    ["@ex"] = excerpt, ["@cov"] = coverImage, ["@blocks"] = blocks, ["@feat"] = featured,
    ["@ua"] = now, ["@ub"] = authorName, ["@pa"] = publishedAt,
  })

  pruneArticles()
  if status == "published" then
    broadcastRefresh("articles")
  end

  return { ok = true, id = data.id }
end)

Phone.API.RegisterServerEvent("weazelnews:deleteArticle", function(source, data)
  if not CFG.enabled then return { ok = false } end
  if not data or not data.id then return { ok = false } end

  local editor = GetEditorFor(source)
  if not editor then return { ok = false, error = "no_permission" } end

  execSync("DELETE FROM homelands_weazelnews_articles WHERE id=@id", { ["@id"] = data.id })
  execSync("DELETE FROM homelands_weazelnews_comments WHERE article_id=@id", { ["@id"] = data.id })
  broadcastRefresh("articles")
  return { ok = true }
end)

-- Server-Events: Kommentare ---------------------------------------------------------

Phone.API.RegisterServerEvent("weazelnews:getComments", function(source, data)
  local articleId = data and data.articleId
  if not articleId then return {} end

  local phone = GetPlayerPhone(source)
  local identifier = phone and phone.identifier

  local rows = fetchSync(
    "SELECT * FROM homelands_weazelnews_comments WHERE article_id=@id ORDER BY created_at ASC",
    { ["@id"] = articleId }
  )
  local list = {}
  for _, row in ipairs(rows) do
    list[#list + 1] = {
      id = row.id,
      articleId = row.article_id,
      authorName = row.author_name or "Unbekannt",
      content = row.content,
      createdAt = row.created_at,
      isOwn = identifier ~= nil and row.author_identifier == identifier,
    }
  end
  return list
end)

Phone.API.RegisterServerEvent("weazelnews:addComment", function(source, data)
  if not data or not data.articleId then return { ok = false } end

  local phone = GetPlayerPhone(source)
  local identifier = phone and phone.identifier
  if not identifier then return { ok = false } end

  local content = tostring(data.content or ""):gsub("^%s*(.-)%s*$", "%1"):sub(1, 500)
  if content == "" then return { ok = false, error = "empty" } end

  local authorName = GetNameByIdentifier(identifier) or "Unbekannt"
  local id = generateUUID()
  local now = os.time()

  execSync([[
    INSERT INTO homelands_weazelnews_comments (id, article_id, author_identifier, author_name, content, created_at)
    VALUES (@id, @article_id, @ai, @an, @content, @ca)
  ]], {
    ["@id"] = id, ["@article_id"] = data.articleId, ["@ai"] = identifier,
    ["@an"] = authorName, ["@content"] = content, ["@ca"] = now,
  })

  broadcastRefresh("comments", { articleId = data.articleId })

  return {
    ok = true,
    comment = {
      id = id, articleId = data.articleId, authorName = authorName,
      content = content, createdAt = now, isOwn = true,
    },
  }
end)

Phone.API.RegisterServerEvent("weazelnews:deleteComment", function(source, data)
  if not data or not data.id then return { ok = false } end

  local phone = GetPlayerPhone(source)
  local identifier = phone and phone.identifier
  local editor = GetEditorFor(source)

  local rows = fetchSync(
    "SELECT article_id, author_identifier FROM homelands_weazelnews_comments WHERE id=@id",
    { ["@id"] = data.id }
  )
  local row = rows[1]
  if not row then return { ok = false } end

  if row.author_identifier ~= identifier and not editor then
    return { ok = false, error = "no_permission" }
  end

  execSync("DELETE FROM homelands_weazelnews_comments WHERE id=@id", { ["@id"] = data.id })
  broadcastRefresh("comments", { articleId = row.article_id })
  return { ok = true }
end)
