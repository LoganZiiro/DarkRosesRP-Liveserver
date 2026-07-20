-- Notizen-App (Server)
-- Notizen liegen in eigenen Tabellen (homelands_phone_notes / _note_shares) und
-- koennen mit Kontakten geteilt + live synchronisiert werden.
-- Freigabe ist pro Person einstellbar: nur lesen ODER bearbeiten.

-- Tabellen anlegen (idempotent) --------------------------------------------------
CreateThread(function()
  local done = promise.new()
  MySQL.Async.execute([[
    CREATE TABLE IF NOT EXISTS `homelands_phone_notes` (
      `id` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
      `owner_identifier` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
      `owner_number` varchar(32) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
      `owner_name` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
      `title` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
      `content` longtext COLLATE utf8mb4_unicode_ci,
      `color` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'default',
      `pinned` tinyint(1) NOT NULL DEFAULT 0,
      `created_at` bigint(20) NOT NULL DEFAULT 0,
      `updated_at` bigint(20) NOT NULL DEFAULT 0,
      `updated_by` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
      PRIMARY KEY (`id`),
      KEY `owner_identifier` (`owner_identifier`)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  ]], {}, function() done:resolve() end)
  Citizen.Await(done)

  local done2 = promise.new()
  MySQL.Async.execute([[
    CREATE TABLE IF NOT EXISTS `homelands_phone_note_shares` (
      `note_id` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
      `identifier` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
      `number` varchar(32) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
      `name` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
      `can_edit` tinyint(1) NOT NULL DEFAULT 0,
      `created_at` bigint(20) NOT NULL DEFAULT 0,
      PRIMARY KEY (`note_id`, `identifier`),
      KEY `identifier` (`identifier`),
      CONSTRAINT `fk_note_shares_note` FOREIGN KEY (`note_id`) REFERENCES `homelands_phone_notes`(`id`) ON DELETE CASCADE
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  ]], {}, function() done2:resolve() end)
  Citizen.Await(done2)
end)

-- Helfer -------------------------------------------------------------------------

-- SQL synchron ausfuehren (Ergebnis wird direkt zurueckgegeben)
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

-- Anzeigename zu einem Identifier (online wie offline, ESX users-Tabelle)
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

-- Nummer -> Identifier aufloesen (online via Phones, sonst ueber die SIM)
local function ResolveIdentifierByNumber(number)
  if not number then return nil end
  number = tostring(number)

  local src = GetPlayerFromPhone(number)
  if src then
    local ph = GetPlayerPhone(src)
    if ph then return ph.identifier end
  end

  local result = fetchSync("SELECT owner_identifier FROM homelands_phone_sims WHERE phone_number=@number LIMIT 1", {
    ["@number"] = number
  })
  if result[1] then return result[1].owner_identifier end
  return nil
end

local function fetchNoteRow(id)
  local result = fetchSync("SELECT * FROM homelands_phone_notes WHERE id=@id", { ["@id"] = id })
  return result[1]
end

-- Freigaben einer Notiz (fuer den Besitzer aufbereitet)
local function formatShares(noteId)
  local rows = fetchSync("SELECT * FROM homelands_phone_note_shares WHERE note_id=@id", { ["@id"] = noteId })
  local list = {}
  for _, s in ipairs(rows) do
    list[#list + 1] = {
      identifier = s.identifier,
      number = s.number,
      name = s.name,
      can_edit = s.can_edit == 1
    }
  end
  return list
end

local function canEditNote(noteRow, identifier)
  if not noteRow then return false end
  if noteRow.owner_identifier == identifier then return true end
  local result = fetchSync("SELECT can_edit FROM homelands_phone_note_shares WHERE note_id=@id AND identifier=@ident", {
    ["@id"] = noteRow.id, ["@ident"] = identifier
  })
  return result[1] and result[1].can_edit == 1
end

-- Alle Beteiligten (Besitzer + Freigaben) einer Notiz als Identifier-Liste
local function collaboratorIdentifiers(noteRow)
  local ids = { noteRow.owner_identifier }
  local shares = fetchSync("SELECT identifier FROM homelands_phone_note_shares WHERE note_id=@id", { ["@id"] = noteRow.id })
  for _, s in ipairs(shares) do
    ids[#ids + 1] = s.identifier
  end
  return ids
end

-- Offene Handys der Beteiligten neu laden lassen (Editor optional ausgenommen)
local function pushRefresh(identifiers, exceptIdentifier)
  local seen = {}
  for _, ident in ipairs(identifiers) do
    if ident and ident ~= exceptIdentifier and not seen[ident] then
      seen[ident] = true
      local src = GetPlayerFromIdentifier(ident)
      if src then
        TriggerClientEvent("notes:refresh", src)
      end
    end
  end
end

local function notifyIdentifier(identifier, title, content)
  local src = GetPlayerFromIdentifier(identifier)
  if src then
    TriggerClientEvent("phone:notify", src, {
      app = "notes",
      title = title,
      content = content,
      sound = "notify.mp3"
    })
  end
end

local function formatNote(row, isOwner, canEdit, shares)
  local shared = false
  if isOwner then
    shared = shares ~= nil and #shares > 0
  else
    shared = true
  end

  return {
    id = row.id,
    title = row.title or "",
    content = row.content or "",
    color = row.color or "default",
    pinned = row.pinned == 1,
    created_at = row.created_at,
    updated_at = row.updated_at,
    ownerName = row.owner_name,
    ownerNumber = row.owner_number,
    updatedBy = row.updated_by,
    isOwner = isOwner,
    canEdit = canEdit,
    shared = shared,
    shares = shares
  }
end

-- Einmalige Migration alter Notizen (JSON-Blob) in die neuen Tabellen
local function migrateLegacyNotes(phone)
  local legacy = phone.getNotes()
  if not legacy or #legacy == 0 then return end

  local now = os.time()
  local ownerName = GetNameByIdentifier(phone.identifier)
  local ownerNumber = phone.getNumber() and tostring(phone.getNumber()) or ''

  for _, n in ipairs(legacy) do
    local id = n.id or (tostring(now) .. "_" .. tostring(math.random(1000, 9999)))
    local content = n.content or ""
    local title = content:match("^[^\n]*") or ""
    if #title > 60 then title = title:sub(1, 60) end

    execSync([[
      INSERT IGNORE INTO homelands_phone_notes
        (id, owner_identifier, owner_number, owner_name, title, content, color, pinned, created_at, updated_at, updated_by)
      VALUES (@id, @oi, @on, @onm, @t, @c, 'default', 0, @ca, @ua, @ub)
    ]], {
      ["@id"] = id, ["@oi"] = phone.identifier, ["@on"] = ownerNumber, ["@onm"] = ownerName or '',
      ["@t"] = title, ["@c"] = content, ["@ca"] = now, ["@ua"] = now, ["@ub"] = ownerName or ''
    })
  end

  -- Blob leeren -> dient als Migrations-Guard (kein erneutes Migrieren)
  phone.notes = {}
  execSync("UPDATE homelands_phones SET notes='[]' WHERE identifier=@id", { ["@id"] = phone.identifier })
end

-- Server-Events ------------------------------------------------------------------

Phone.API.RegisterServerEvent("notes:get", function(source)
  local phone = GetPlayerPhone(source)
  if not phone then return {} end

  migrateLegacyNotes(phone)

  local identifier = phone.identifier
  local notes = {}

  -- Eigene Notizen
  local owned = fetchSync("SELECT * FROM homelands_phone_notes WHERE owner_identifier=@id", {
    ["@id"] = identifier
  })
  for _, row in ipairs(owned) do
    local shares = formatShares(row.id)
    notes[#notes + 1] = formatNote(row, true, true, shares)
  end

  -- Mit mir geteilte Notizen
  local shared = fetchSync([[
    SELECT n.*, s.can_edit AS my_can_edit
    FROM homelands_phone_note_shares s
    JOIN homelands_phone_notes n ON n.id = s.note_id
    WHERE s.identifier=@id
  ]], { ["@id"] = identifier })
  for _, row in ipairs(shared) do
    notes[#notes + 1] = formatNote(row, false, row.my_can_edit == 1, nil)
  end

  return notes
end)

Phone.API.RegisterServerEvent("notes:save", function(source, data)
  local phone = GetPlayerPhone(source)
  if not phone or not data or not data.id then return { ok = false } end

  local identifier = phone.identifier
  local now = os.time()
  local editorName = GetNameByIdentifier(identifier)
    or (phone.getNumber() and tostring(phone.getNumber()))
    or "?"

  local existing = fetchNoteRow(data.id)

  -- Neue Notiz anlegen
  if not existing then
    if not data.new then return { ok = false } end
    local ownerNumber = phone.getNumber() and tostring(phone.getNumber()) or ''
    execSync([[
      INSERT INTO homelands_phone_notes
        (id, owner_identifier, owner_number, owner_name, title, content, color, pinned, created_at, updated_at, updated_by)
      VALUES (@id, @oi, @on, @onm, @t, @c, @col, @pin, @ca, @ua, @ub)
    ]], {
      ["@id"] = data.id, ["@oi"] = identifier, ["@on"] = ownerNumber, ["@onm"] = editorName,
      ["@t"] = data.title or "", ["@c"] = data.content or "", ["@col"] = data.color or "default",
      ["@pin"] = data.pinned and 1 or 0, ["@ca"] = now, ["@ua"] = now, ["@ub"] = editorName
    })
    return { ok = true }
  end

  -- Bestehende Notiz: Rechte pruefen
  if not canEditNote(existing, identifier) then
    return { ok = false, error = "no_permission" }
  end

  execSync([[
    UPDATE homelands_phone_notes
    SET title=@t, content=@c, color=@col, pinned=@pin, updated_at=@ua, updated_by=@ub
    WHERE id=@id
  ]], {
    ["@id"] = data.id, ["@t"] = data.title or "", ["@c"] = data.content or "",
    ["@col"] = data.color or existing.color or "default", ["@pin"] = data.pinned and 1 or 0,
    ["@ua"] = now, ["@ub"] = editorName
  })

  -- Live-Sync an alle anderen Beteiligten
  pushRefresh(collaboratorIdentifiers(existing), identifier)
  return { ok = true }
end)

Phone.API.RegisterServerEvent("notes:delete", function(source, data)
  local phone = GetPlayerPhone(source)
  if not phone or not data or not data.id then return { ok = false } end

  local identifier = phone.identifier
  local existing = fetchNoteRow(data.id)
  if not existing then return { ok = true } end

  local ids = collaboratorIdentifiers(existing)

  if existing.owner_identifier == identifier then
    -- Ganze Notiz loeschen (Freigaben via FK CASCADE)
    execSync("DELETE FROM homelands_phone_notes WHERE id=@id", { ["@id"] = data.id })
  else
    -- Nicht-Besitzer: nur eigene Freigabe entfernen (Notiz verlassen)
    execSync("DELETE FROM homelands_phone_note_shares WHERE note_id=@id AND identifier=@ident", {
      ["@id"] = data.id, ["@ident"] = identifier
    })
  end

  pushRefresh(ids, identifier)
  return { ok = true }
end)

Phone.API.RegisterServerEvent("notes:share", function(source, data)
  local phone = GetPlayerPhone(source)
  if not phone or not data or not data.id then return { ok = false } end

  local identifier = phone.identifier
  local existing = fetchNoteRow(data.id)
  if not existing then return { ok = false } end
  if existing.owner_identifier ~= identifier then return { ok = false, error = "not_owner" } end

  local canEdit = data.can_edit and 1 or 0
  local now = os.time()
  local added = 0

  for _, number in ipairs(data.numbers or {}) do
    number = tostring(number)
    local targetIdent = not IsDefaultContactNumber(number) and ResolveIdentifierByNumber(number) or nil
    if targetIdent and targetIdent ~= identifier then
      local name = GetNameByIdentifier(targetIdent) or number
      execSync([[
        INSERT INTO homelands_phone_note_shares (note_id, identifier, number, name, can_edit, created_at)
        VALUES (@nid, @ident, @num, @name, @ce, @ca)
        ON DUPLICATE KEY UPDATE can_edit=@ce, number=@num, name=@name
      ]], {
        ["@nid"] = data.id, ["@ident"] = targetIdent, ["@num"] = number,
        ["@name"] = name, ["@ce"] = canEdit, ["@ca"] = now
      })
      added = added + 1

      notifyIdentifier(
        targetIdent,
        Locales.notesTitle or "Notizen",
        string.format(Locales.notesSharedNotify or "%s hat eine Notiz mit dir geteilt", existing.owner_name or "Jemand")
      )

      local tsrc = GetPlayerFromIdentifier(targetIdent)
      if tsrc then TriggerClientEvent("notes:refresh", tsrc) end
    end
  end

  return { ok = true, added = added, shares = formatShares(data.id) }
end)

Phone.API.RegisterServerEvent("notes:unshare", function(source, data)
  local phone = GetPlayerPhone(source)
  if not phone or not data or not data.id or not data.identifier then return { ok = false } end

  local existing = fetchNoteRow(data.id)
  if not existing then return { ok = false } end
  if existing.owner_identifier ~= phone.identifier then return { ok = false, error = "not_owner" } end

  execSync("DELETE FROM homelands_phone_note_shares WHERE note_id=@id AND identifier=@ident", {
    ["@id"] = data.id, ["@ident"] = data.identifier
  })

  -- Entfernte Person: Notiz verschwindet
  local rsrc = GetPlayerFromIdentifier(data.identifier)
  if rsrc then TriggerClientEvent("notes:refresh", rsrc) end

  return { ok = true, shares = formatShares(data.id) }
end)

Phone.API.RegisterServerEvent("notes:setPermission", function(source, data)
  local phone = GetPlayerPhone(source)
  if not phone or not data or not data.id or not data.identifier then return { ok = false } end

  local existing = fetchNoteRow(data.id)
  if not existing then return { ok = false } end
  if existing.owner_identifier ~= phone.identifier then return { ok = false, error = "not_owner" } end

  execSync("UPDATE homelands_phone_note_shares SET can_edit=@ce WHERE note_id=@id AND identifier=@ident", {
    ["@ce"] = data.can_edit and 1 or 0, ["@id"] = data.id, ["@ident"] = data.identifier
  })

  local rsrc = GetPlayerFromIdentifier(data.identifier)
  if rsrc then TriggerClientEvent("notes:refresh", rsrc) end

  return { ok = true, shares = formatShares(data.id) }
end)
