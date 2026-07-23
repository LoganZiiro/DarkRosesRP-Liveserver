-- Business App (Server)
-- Gewerbe & Fraktionen: Firmenprofile, Leitstellen-Status, Mitarbeiter-Liste,
-- News/Blog, Oeffnungszeiten und Bewertungen. Mitarbeiter werden ueber den
-- ESX/QB-Job erkannt. Zusaetzlich: Anruf-Umleitung fuer Standard-Kontakte
-- (besetzte Leitstelle oder EmergencyDispatch, siehe config.business.lua).

local CFG = Config.Business or { enabled = false, businesses = {}, categories = {} }

-- Tabellen anlegen (idempotent) ---------------------------------------------------
CreateThread(function()
  local done = promise.new()
  MySQL.Async.execute([[
    CREATE TABLE IF NOT EXISTS `homelands_business_posts` (
      `id` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
      `business` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
      `title` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
      `content` text COLLATE utf8mb4_unicode_ci,
      `image` varchar(512) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
      `author_identifier` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
      `author_name` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
      `created_at` bigint(20) NOT NULL DEFAULT 0,
      `updated_at` bigint(20) NOT NULL DEFAULT 0,
      PRIMARY KEY (`id`),
      KEY `business` (`business`),
      KEY `created_at` (`created_at`)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  ]], {}, function() done:resolve() end)
  Citizen.Await(done)

  local done2 = promise.new()
  MySQL.Async.execute([[
    CREATE TABLE IF NOT EXISTS `homelands_business_reviews` (
      `id` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
      `business` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
      `author_identifier` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
      `author_name` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
      `rating` tinyint(4) NOT NULL DEFAULT 5,
      `content` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
      `created_at` bigint(20) NOT NULL DEFAULT 0,
      `updated_at` bigint(20) NOT NULL DEFAULT 0,
      PRIMARY KEY (`id`),
      UNIQUE KEY `business_author` (`business`, `author_identifier`),
      KEY `business` (`business`)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  ]], {}, function() done2:resolve() end)
  Citizen.Await(done2)

  local done3 = promise.new()
  MySQL.Async.execute([[
    CREATE TABLE IF NOT EXISTS `homelands_business_settings` (
      `business` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
      `hours` longtext COLLATE utf8mb4_unicode_ci,
      `updated_at` bigint(20) NOT NULL DEFAULT 0,
      `updated_by` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
      PRIMARY KEY (`business`)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  ]], {}, function() done3:resolve() end)
  Citizen.Await(done3)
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

local function findBusiness(id)
  for _, biz in ipairs(CFG.businesses or {}) do
    if biz.id == id then
      return biz
    end
  end
  return nil
end

local function findBusinessByNumber(number)
  if not number then return nil end
  for _, biz in ipairs(CFG.businesses or {}) do
    if biz.number and tostring(biz.number) == tostring(number) then
      return biz
    end
  end
  return nil
end

-- Ist der Spieler Mitarbeiter der Firma? Gibt (isEmployee, grade) zurueck
local function GetMembership(src, biz)
  local jobName, grade = GetPlayerJob(src)
  if not jobName or jobName ~= biz.job then
    return false, 0
  end
  return true, grade
end

local function CanDuty(src, biz)
  local isEmployee, grade = GetMembership(src, biz)
  return isEmployee and grade >= (tonumber(biz.minGradeDuty) or 0)
end

local function CanManage(src, biz)
  local isEmployee, grade = GetMembership(src, biz)
  return isEmployee and grade >= (tonumber(biz.minGradeManage) or 0)
end

-- Alle offenen Handys ueber eine Aenderung informieren
local function broadcastRefresh(what, extra)
  local payload = extra or {}
  payload.what = what
  for src, _ in pairs(Phones) do
    TriggerClientEvent("business:refresh", src, payload)
  end
end

-- Leitstellen-Status (in-memory, Session-gebunden) ---------------------------------
-- Duty[businessId] = { [identifier] = { name, since, source } }

local Duty = {}

local function GetDutyList(bizId)
  local list = {}
  for identifier, member in pairs(Duty[bizId] or {}) do
    list[#list + 1] = {
      identifier = identifier,
      name = member.name,
      since = member.since,
    }
  end
  table.sort(list, function(a, b) return a.since < b.since end)
  return list
end

local function DutyCount(bizId)
  local count = 0
  for _ in pairs(Duty[bizId] or {}) do
    count = count + 1
  end
  return count
end

AddEventHandler("playerDropped", function()
  local src = source
  local changed = false
  for bizId, members in pairs(Duty) do
    for identifier, member in pairs(members) do
      if member.source == src then
        members[identifier] = nil
        changed = true
      end
    end
  end
  if changed then
    broadcastRefresh("duty")
  end
end)

-- Mitarbeiter-Liste (automatisch aus der Datenbank) --------------------------------

-- Grade-Labels des Jobs (ESX job_grades); Fehler (Tabelle fehlt) sind ok
local function GetGradeLabels(jobName)
  local labels = {}
  local ok, rows = pcall(fetchSync, "SELECT grade, label FROM job_grades WHERE job_name=@job", {
    ["@job"] = jobName
  })
  if ok and rows then
    for _, row in ipairs(rows) do
      labels[tonumber(row.grade) or -1] = row.label
    end
  end
  return labels
end

local function DecodeMainEmail(accountsJson)
  if not accountsJson then return nil end
  local ok, accounts = pcall(json.decode, accountsJson)
  if ok and type(accounts) == "table" and accounts.main then
    return accounts.main.email
  end
  return nil
end

-- Alle Mitarbeiter eines Jobs mit Name, Dienstgrad, Handynummer + E-Mail
local function GetEmployees(biz)
  local employees = {}

  if Config.UsingESX then
    local gradeLabels = GetGradeLabels(biz.job)
    local rows = fetchSync([[
      SELECT u.identifier, u.firstname, u.lastname, u.job_grade,
             p.phone_number, p.accounts
      FROM users u
      LEFT JOIN homelands_phones p ON p.identifier = u.identifier
      WHERE u.job = @job
      ORDER BY u.job_grade DESC, u.firstname ASC
    ]], { ["@job"] = biz.job })

    for _, row in ipairs(rows) do
      local name = ((row.firstname or "") .. " " .. (row.lastname or "")):gsub("^%s*(.-)%s*$", "%1")
      employees[#employees + 1] = {
        identifier = row.identifier,
        name = name ~= "" and name or "Unbekannt",
        grade = tonumber(row.job_grade) or 0,
        gradeLabel = gradeLabels[tonumber(row.job_grade) or -1],
        number = row.phone_number and row.phone_number ~= "" and row.phone_number or nil,
        email = DecodeMainEmail(row.accounts),
      }
    end
  elseif Config.UsingQB then
    local ok, rows = pcall(fetchSync, [[
      SELECT pl.citizenid, pl.charinfo, pl.job,
             p.phone_number, p.accounts
      FROM players pl
      LEFT JOIN homelands_phones p ON p.identifier = pl.citizenid
      WHERE JSON_UNQUOTE(JSON_EXTRACT(pl.job, '$.name')) = @job
    ]], { ["@job"] = biz.job })

    if ok and rows then
      for _, row in ipairs(rows) do
        local charOk, charinfo = pcall(json.decode, row.charinfo or "{}")
        local jobOk, jobData = pcall(json.decode, row.job or "{}")
        local name = "Unbekannt"
        if charOk and type(charinfo) == "table" then
          name = ((charinfo.firstname or "") .. " " .. (charinfo.lastname or "")):gsub("^%s*(.-)%s*$", "%1")
          if name == "" then name = "Unbekannt" end
        end
        local grade = 0
        local gradeLabel = nil
        if jobOk and type(jobData) == "table" and jobData.grade then
          grade = tonumber(jobData.grade.level or jobData.grade) or 0
          gradeLabel = jobData.grade.name
        end
        employees[#employees + 1] = {
          identifier = row.citizenid,
          name = name,
          grade = grade,
          gradeLabel = gradeLabel,
          number = row.phone_number and row.phone_number ~= "" and row.phone_number or nil,
          email = DecodeMainEmail(row.accounts),
        }
      end
      table.sort(employees, function(a, b)
        if a.grade ~= b.grade then return a.grade > b.grade end
        return a.name < b.name
      end)
    end
  end

  return employees
end

-- Oeffnungszeiten + Bewertungs-Zusammenfassungen -----------------------------------

local function GetHours(bizId)
  local rows = fetchSync("SELECT hours FROM homelands_business_settings WHERE business=@b", {
    ["@b"] = bizId
  })
  if rows[1] and rows[1].hours then
    local ok, hours = pcall(json.decode, rows[1].hours)
    if ok and type(hours) == "table" then
      return hours
    end
  end
  return nil
end

local function GetRatingSummaries()
  local rows = fetchSync("SELECT business, COUNT(*) AS count, AVG(rating) AS average FROM homelands_business_reviews GROUP BY business", {})
  local ratings = {}
  for _, row in ipairs(rows) do
    ratings[row.business] = {
      count = tonumber(row.count) or 0,
      average = tonumber(row.average) or 0,
    }
  end
  return ratings
end

local function formatPost(row)
  return {
    id = row.id,
    business = row.business,
    title = row.title or "",
    content = row.content or "",
    image = row.image,
    authorName = row.author_name,
    createdAt = row.created_at,
    updatedAt = row.updated_at,
  }
end

-- Aelteste Beitraege abschneiden
local function prunePosts(bizId)
  local limit = tonumber(CFG.maxPostsPerBusiness) or 0
  if limit <= 0 then return end
  execSync([[
    DELETE FROM homelands_business_posts
    WHERE business = @b AND id NOT IN (
      SELECT id FROM (
        SELECT id FROM homelands_business_posts WHERE business = @b
        ORDER BY created_at DESC LIMIT @lim
      ) keep
    )
  ]], { ["@b"] = bizId, ["@lim"] = limit })
end

-- Server-Events: Uebersicht + Detail ------------------------------------------------

Phone.API.RegisterServerEvent("business:getOverview", function(source)
  if not CFG.enabled then
    return { businesses = {}, categories = {} }
  end

  local ratings = GetRatingSummaries()
  local myJob = GetPlayerJob(source)

  local list = {}
  for _, biz in ipairs(CFG.businesses or {}) do
    list[#list + 1] = {
      id = biz.id,
      label = biz.label,
      category = biz.category,
      color = biz.color or "blue",
      description = biz.description,
      logo = biz.logo,
      number = biz.number,
      dispatchLabel = biz.dispatchLabel or "Leitstelle",
      dutyCount = DutyCount(biz.id),
      rating = ratings[biz.id],
      hours = GetHours(biz.id),
      isEmployee = myJob == biz.job,
    }
  end

  return {
    businesses = list,
    categories = CFG.categories or {},
  }
end)

Phone.API.RegisterServerEvent("business:getBusiness", function(source, data)
  local biz = data and findBusiness(data.id)
  if not CFG.enabled or not biz then return nil end

  local phone = GetPlayerPhone(source)
  local identifier = phone and phone.identifier
  local ratings = GetRatingSummaries()

  local isEmployee, grade = GetMembership(source, biz)

  local postRows = fetchSync(
    "SELECT * FROM homelands_business_posts WHERE business=@b ORDER BY created_at DESC LIMIT 100",
    { ["@b"] = biz.id }
  )
  local posts = {}
  for _, row in ipairs(postRows) do
    posts[#posts + 1] = formatPost(row)
  end

  return {
    id = biz.id,
    label = biz.label,
    category = biz.category,
    color = biz.color or "blue",
    description = biz.description,
    logo = biz.logo,
    number = biz.number,
    email = biz.email,
    address = biz.address,
    dispatchLabel = biz.dispatchLabel or "Leitstelle",
    duty = GetDutyList(biz.id),
    onDuty = identifier ~= nil and Duty[biz.id] ~= nil and Duty[biz.id][identifier] ~= nil,
    employees = biz.listEmployees and GetEmployees(biz) or nil,
    hours = GetHours(biz.id),
    posts = posts,
    rating = ratings[biz.id],
    isEmployee = isEmployee,
    canDuty = isEmployee and grade >= (tonumber(biz.minGradeDuty) or 0),
    canManage = isEmployee and grade >= (tonumber(biz.minGradeManage) or 0),
    reviewsEnabled = CFG.reviews == nil or CFG.reviews.enabled ~= false,
    canReview = (CFG.reviews == nil or CFG.reviews.enabled ~= false)
      and (not isEmployee or (CFG.reviews and CFG.reviews.employeesCanReview == true)),
  }
end)

-- Server-Events: Leitstelle ---------------------------------------------------------

Phone.API.RegisterServerEvent("business:toggleDuty", function(source, data)
  local biz = data and findBusiness(data.id)
  if not CFG.enabled or not biz then return { ok = false } end

  local phone = GetPlayerPhone(source)
  local identifier = phone and phone.identifier
  if not identifier then return { ok = false } end

  if not CanDuty(source, biz) then
    return { ok = false, error = "no_permission" }
  end

  Duty[biz.id] = Duty[biz.id] or {}

  if Duty[biz.id][identifier] then
    Duty[biz.id][identifier] = nil
    broadcastRefresh("duty", { business = biz.id })
    return { ok = true, onDuty = false, duty = GetDutyList(biz.id) }
  end

  Duty[biz.id][identifier] = {
    name = GetNameByIdentifier(identifier) or "Unbekannt",
    since = os.time(),
    source = source,
  }
  broadcastRefresh("duty", { business = biz.id })
  return { ok = true, onDuty = true, duty = GetDutyList(biz.id) }
end)

-- Server-Events: News/Blog ----------------------------------------------------------

Phone.API.RegisterServerEvent("business:savePost", function(source, data)
  local biz = data and findBusiness(data.business)
  if not CFG.enabled or not biz then return { ok = false } end

  if not CanManage(source, biz) then
    return { ok = false, error = "no_permission" }
  end

  local phone = GetPlayerPhone(source)
  local identifier = phone and phone.identifier
  local authorName = (identifier and GetNameByIdentifier(identifier)) or biz.label
  local now = os.time()

  local title = tostring(data.title or ""):gsub("^%s*(.-)%s*$", "%1"):sub(1, 255)
  if title == "" then return { ok = false, error = "empty_title" } end

  local content = tostring(data.content or ""):sub(1, 5000)
  local image = data.image and tostring(data.image):sub(1, 512) or nil

  if data.id then
    local existing = fetchSync("SELECT id FROM homelands_business_posts WHERE id=@id AND business=@b", {
      ["@id"] = data.id, ["@b"] = biz.id
    })
    if existing[1] then
      execSync([[
        UPDATE homelands_business_posts
        SET title=@t, content=@c, image=@img, updated_at=@ua
        WHERE id=@id
      ]], {
        ["@id"] = data.id, ["@t"] = title, ["@c"] = content,
        ["@img"] = image, ["@ua"] = now,
      })
      broadcastRefresh("posts", { business = biz.id })
      return { ok = true, id = data.id }
    end
  end

  local id = generateUUID()
  execSync([[
    INSERT INTO homelands_business_posts
      (id, business, title, content, image, author_identifier, author_name, created_at, updated_at)
    VALUES (@id, @b, @t, @c, @img, @ai, @an, @ca, @ua)
  ]], {
    ["@id"] = id, ["@b"] = biz.id, ["@t"] = title, ["@c"] = content,
    ["@img"] = image, ["@ai"] = identifier or '', ["@an"] = authorName,
    ["@ca"] = now, ["@ua"] = now,
  })

  prunePosts(biz.id)
  broadcastRefresh("posts", { business = biz.id })
  return { ok = true, id = id }
end)

Phone.API.RegisterServerEvent("business:deletePost", function(source, data)
  local biz = data and findBusiness(data.business)
  if not CFG.enabled or not biz or not data.id then return { ok = false } end

  if not CanManage(source, biz) then
    return { ok = false, error = "no_permission" }
  end

  execSync("DELETE FROM homelands_business_posts WHERE id=@id AND business=@b", {
    ["@id"] = data.id, ["@b"] = biz.id
  })
  broadcastRefresh("posts", { business = biz.id })
  return { ok = true }
end)

-- Server-Events: Oeffnungszeiten ----------------------------------------------------

Phone.API.RegisterServerEvent("business:saveHours", function(source, data)
  local biz = data and findBusiness(data.business)
  if not CFG.enabled or not biz then return { ok = false } end

  if not CanManage(source, biz) then
    return { ok = false, error = "no_permission" }
  end

  local phone = GetPlayerPhone(source)
  local identifier = phone and phone.identifier

  local hours = type(data.hours) == "table" and data.hours or {}
  execSync([[
    INSERT INTO homelands_business_settings (business, hours, updated_at, updated_by)
    VALUES (@b, @h, @ua, @ub)
    ON DUPLICATE KEY UPDATE hours=@h, updated_at=@ua, updated_by=@ub
  ]], {
    ["@b"] = biz.id,
    ["@h"] = json.encode(hours),
    ["@ua"] = os.time(),
    ["@ub"] = identifier or '',
  })

  broadcastRefresh("hours", { business = biz.id })
  return { ok = true }
end)

-- Server-Events: Bewertungen --------------------------------------------------------

local function GetReviews(bizId, identifier)
  local rows = fetchSync(
    "SELECT * FROM homelands_business_reviews WHERE business=@b ORDER BY updated_at DESC LIMIT 100",
    { ["@b"] = bizId }
  )
  local list = {}
  for _, row in ipairs(rows) do
    list[#list + 1] = {
      id = row.id,
      business = row.business,
      authorName = row.author_name or "Unbekannt",
      rating = tonumber(row.rating) or 0,
      content = row.content,
      createdAt = row.created_at,
      updatedAt = row.updated_at,
      isOwn = identifier ~= nil and row.author_identifier == identifier,
    }
  end
  return list
end

Phone.API.RegisterServerEvent("business:getReviews", function(source, data)
  local biz = data and findBusiness(data.business)
  if not CFG.enabled or not biz then return { reviews = {} } end

  local phone = GetPlayerPhone(source)
  local identifier = phone and phone.identifier

  local ratings = GetRatingSummaries()
  return {
    reviews = GetReviews(biz.id, identifier),
    rating = ratings[biz.id],
  }
end)

Phone.API.RegisterServerEvent("business:saveReview", function(source, data)
  local biz = data and findBusiness(data.business)
  if not CFG.enabled or not biz then return { ok = false } end
  if CFG.reviews and CFG.reviews.enabled == false then return { ok = false } end

  local phone = GetPlayerPhone(source)
  local identifier = phone and phone.identifier
  if not identifier then return { ok = false } end

  -- Mitarbeiter duerfen die eigene Firma nur bewerten, wenn erlaubt
  local isEmployee = GetMembership(source, biz)
  if isEmployee and not (CFG.reviews and CFG.reviews.employeesCanReview == true) then
    return { ok = false, error = "own_business" }
  end

  local rating = math.floor(tonumber(data.rating) or 0)
  if rating < 1 then rating = 1 end
  if rating > 5 then rating = 5 end

  local maxLength = (CFG.reviews and tonumber(CFG.reviews.maxLength)) or 500
  local content = tostring(data.content or ""):gsub("^%s*(.-)%s*$", "%1"):sub(1, maxLength)

  local authorName = GetNameByIdentifier(identifier) or "Unbekannt"
  local now = os.time()

  execSync([[
    INSERT INTO homelands_business_reviews
      (id, business, author_identifier, author_name, rating, content, created_at, updated_at)
    VALUES (@id, @b, @ai, @an, @r, @c, @ca, @ua)
    ON DUPLICATE KEY UPDATE author_name=@an, rating=@r, content=@c, updated_at=@ua
  ]], {
    ["@id"] = generateUUID(), ["@b"] = biz.id, ["@ai"] = identifier,
    ["@an"] = authorName, ["@r"] = rating, ["@c"] = content,
    ["@ca"] = now, ["@ua"] = now,
  })

  broadcastRefresh("reviews", { business = biz.id })

  local ratings = GetRatingSummaries()
  return {
    ok = true,
    reviews = GetReviews(biz.id, identifier),
    rating = ratings[biz.id],
  }
end)

Phone.API.RegisterServerEvent("business:deleteReview", function(source, data)
  local biz = data and findBusiness(data.business)
  if not CFG.enabled or not biz then return { ok = false } end

  local phone = GetPlayerPhone(source)
  local identifier = phone and phone.identifier
  if not identifier then return { ok = false } end

  execSync("DELETE FROM homelands_business_reviews WHERE business=@b AND author_identifier=@ai", {
    ["@b"] = biz.id, ["@ai"] = identifier
  })

  broadcastRefresh("reviews", { business = biz.id })

  local ratings = GetRatingSummaries()
  return {
    ok = true,
    reviews = GetReviews(biz.id, identifier),
    rating = ratings[biz.id],
  }
end)

-- Anruf-Umleitung (wird von apps/phone/sv_phone.lua aufgerufen) ---------------------
-- Rueckgabe:
--   false  -> Anruf wurde uebernommen (z.B. EmergencyDispatch), kein normaler Anruf
--   table  -> { number, label } Anruf auf diese Nummer umleiten (besetzte Leitstelle)
--   nil    -> normales Verhalten

-- Ist die Nummer gerade in einem aktiven Gespraech?
local function IsNumberInCall(number)
  for _, call in pairs(Calls or {}) do
    if call.started == number or call.to == number then
      return true
    end
  end
  return false
end

-- Ersten freien Leitstellen-Mitarbeiter finden (online, SIM aktiv, nicht im Gespraech)
local function PickFreeDutyMember(bizId, callerSource)
  for _, member in ipairs(GetDutyList(bizId)) do
    local dutyEntry = Duty[bizId] and Duty[bizId][member.identifier]
    local src = dutyEntry and dutyEntry.source
    if src and src ~= callerSource then
      local memberPhone = GetPlayerPhone(src)
      -- Quereinstieg abfangen: gleicher Slot, anderer Charakter
      if memberPhone and memberPhone.identifier == member.identifier then
        local memberNumber = memberPhone.getNumber()
        if memberNumber and not IsNumberInCall(memberNumber) then
          return memberNumber
        end
      end
    end
  end
  return nil
end

-- Anruf an das EmergencyDispatch-Script uebergeben (Tablet oeffnen / Notruf absetzen)
local function DispatchToEmergency(source, callerPhone, dispatchJob)
  local ED = CFG.emergencyDispatch or {}
  local callerNumber = callerPhone.getNumber() or "Unbekannt"

  if ED.createCall and dispatchJob then
    local ped = GetPlayerPed(source)
    local coords = ped and GetEntityCoords(ped) or nil
    local message = string.format(ED.message or "Telefonischer Notruf von %s", callerNumber)
    TriggerEvent('emergencydispatch:emergencycall:new', dispatchJob, message, coords, true)
  end

  if ED.openTablet then
    TriggerClientEvent("business:openDispatchTablet", source)
  else
    TriggerClientEvent("phone:notify", source, {
      title = "Notruf",
      description = "Dein Notruf wurde an die Leitstelle übermittelt.",
      type = "success"
    })
  end
end

function BusinessRouteCall(source, callerPhone, number)
  if not CFG.enabled then return nil end

  local ED = CFG.emergencyDispatch
  local edEnabled = ED and ED.enabled

  -- Nummer gehoert zu einem Business: PRO BUSINESS entscheiden
  local biz = findBusinessByNumber(number)
  if biz then
    -- a) Dieses Business nutzt EmergencyDispatch (useEmergencyDispatch = true)
    if edEnabled and biz.useEmergencyDispatch then
      local dispatchJob = biz.dispatchJob or (ED.contacts and ED.contacts[tostring(number)]) or biz.job
      DispatchToEmergency(source, callerPhone, dispatchJob)
      return false
    end

    -- b) Standard: besetzte Leitstelle klingelt in der Business-App
    if CFG.callRouting and CFG.callRouting.enabled then
      local targetNumber = PickFreeDutyMember(biz.id, source)
      if targetNumber then
        return { number = targetNumber, label = biz.label }
      end
    end

    return nil
  end

  -- Standard-Kontakt ohne Business-Profil: optional an EmergencyDispatch
  if edEnabled and ED.contacts and ED.contacts[tostring(number)] then
    DispatchToEmergency(source, callerPhone, ED.contacts[tostring(number)])
    return false
  end

  return nil
end
