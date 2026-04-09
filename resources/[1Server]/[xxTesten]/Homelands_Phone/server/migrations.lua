-- ══════════════════════════════════════════════════════════════════════════
-- Homelands Phone — Migrations-Runner
-- Läuft als ERSTES Server-Skript.
--
-- Was passiert beim Start:
--   1. `phone_migrations` Tracking-Tabelle erstellen
--   2. Alle schema.sql Dateien der Apps + aktiver Module einlesen
--   3. CREATE TABLE IF NOT EXISTS ausführen (idempotent)
--   4. INFORMATION_SCHEMA prüfen → fehlende Spalten per ALTER TABLE ergänzen
--   5. Jede Migration wird geloggt (Name + Zeitstempel)
-- ══════════════════════════════════════════════════════════════════════════

local resource = GetCurrentResourceName()

-- ─── Konfiguration: Welche App-Ordner werden geprüft ────────────────────
-- Module werden automatisch aus Config.Modules ergänzt (siehe unten)

local CORE_APPS = {
    'phone',
    'contacts',
    'messages',
    'settings',
}

-- ─── Logging ─────────────────────────────────────────────────────────────

local function Log(msg)
    print(('^3[Homelands_Phone | Migrations]^7 %s'):format(msg))
end

local function LogOK(msg)
    print(('^2[Homelands_Phone | Migrations]^7 %s'):format(msg))
end

local function LogWarn(msg)
    print(('^1[Homelands_Phone | Migrations]^7 %s'):format(msg))
end

-- ─── SQL-Datei einlesen ──────────────────────────────────────────────────

---@param path string  Pfad relativ zum Resource-Root
---@return string|nil
local function ReadFile(path)
    local content = LoadResourceFile(resource, path)
    if not content or content == '' then return nil end
    return content
end

-- ─── SQL-Parser ──────────────────────────────────────────────────────────
-- Liest eine SQL-Datei und gibt zurück:
--   {
--     [tableName] = {
--       columns = { [colName] = 'volle Spaltendefinition' },
--       create  = 'vollständiger CREATE TABLE ... Statement',
--     }
--   }

local function ParseSchema(sql)
    local tables = {}
    local current = nil   -- aktueller Tabellenname
    local createLines = {}

    -- Zeilenweise verarbeiten
    for rawLine in (sql .. '\n'):gmatch('([^\n]*)\n') do
        -- Inline-Kommentare und Leerzeichen entfernen
        local line = rawLine:gsub('%-%-[^\n]*', ''):match('^%s*(.-)%s*$')
        if line == '' then goto continue end

        -- ── CREATE TABLE erkennen ────────────────────────────────────────
        local tblName = line:match('CREATE%s+TABLE%s+IF%s+NOT%s+EXISTS%s+`([^`]+)`')
                     or line:match('CREATE%s+TABLE%s+`([^`]+)`')

        if tblName then
            current = tblName
            tables[tblName] = { columns = {}, create = '' }
            createLines = { rawLine }
            goto continue
        end

        -- ── Innerhalb eines CREATE TABLE Blocks ──────────────────────────
        if current then
            createLines[#createLines + 1] = rawLine

            -- Spaltendefinition: Zeile beginnt mit Backtick-Identifier
            local colName = line:match('^`([^`]+)`')
            if colName then
                -- Trailing Komma entfernen für saubere ALTER TABLE Nutzung
                local colDef = line:match('^(.-),?%s*$')
                tables[current].columns[colName] = colDef
            end

            -- Ende des Blocks: Zeile beginnt mit ')' (abschluss-klammer)
            -- oder enthält ENGINE= (letzter Teil des Statements)
            if line:match('^%)') or line:match('ENGINE%s*=') then
                tables[current].create = table.concat(createLines, '\n')
                -- Ende erst beim Semikolon
                if line:match(';%s*$') then
                    current = nil
                    createLines = {}
                end
            end

            -- Semikolon auf eigenständiger Zeile schließt ebenfalls ab
            if line == ';' then
                current = nil
                createLines = {}
            end
        end

        ::continue::
    end

    return tables
end

-- ─── Einzelne SQL-Statements aus Datei ausführen ────────────────────────

---@param sql string
---@param cb fun()
local function ExecuteStatements(sql, cb)
    -- Kommentare entfernen und in Statements aufteilen
    local cleaned = sql:gsub('%-%-[^\n]*', '')

    local stmts = {}
    for stmt in cleaned:gmatch('([^;]+);') do
        local s = stmt:match('^%s*(.-)%s*$')
        if s ~= '' then
            stmts[#stmts + 1] = s .. ';'
        end
    end

    if #stmts == 0 then return cb() end

    local i = 0
    local function next()
        i = i + 1
        if i > #stmts then return cb() end
        exports.oxmysql:execute(stmts[i], {}, function(ok)
            if not ok then
                LogWarn(('Statement fehlgeschlagen:\n%s'):format(stmts[i]:sub(1, 200)))
            end
            next()
        end)
    end
    next()
end

-- ─── Fehlende Spalten prüfen und ergänzen ────────────────────────────────

---@param tableName string
---@param expectedCols table   { [colName] = colDef }
---@param cb fun(added: number)
local function DiffColumns(tableName, expectedCols, cb)
    exports.oxmysql:fetch(
        'SELECT COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = ?',
        { tableName },
        function(rows)
            if not rows then cb(0) return end

            -- Vorhandene Spalten sammeln
            local existing = {}
            for _, row in ipairs(rows) do
                existing[row.COLUMN_NAME] = true
            end

            -- Fehlende Spalten ermitteln
            -- AUTO_INCREMENT-Spalten werden übersprungen: Sie sind PRIMARY KEY und
            -- können nicht per einfachem ALTER TABLE ADD COLUMN ergänzt werden.
            local missing = {}
            for colName, colDef in pairs(expectedCols) do
                if colDef:upper():find('AUTO_INCREMENT') then goto skipCol end
                if not existing[colName] then
                    missing[#missing + 1] = { name = colName, def = colDef }
                end
                ::skipCol::
            end

            if #missing == 0 then cb(0) return end

            -- Fehlende Spalten hinzufügen
            local done = 0
            for _, col in ipairs(missing) do
                local alterSQL = ('ALTER TABLE `%s` ADD COLUMN %s'):format(tableName, col.def)
                Log(('  ↳ Spalte fehlt in `%s`: %s — wird hinzugefügt'):format(tableName, col.name))
                exports.oxmysql:execute(alterSQL, {}, function(ok)
                    if ok then
                        LogOK(('  ✓ Spalte `%s`.`%s` hinzugefügt'):format(tableName, col.name))
                    else
                        LogWarn(('  ✗ Fehler beim Hinzufügen von `%s`.`%s`'):format(tableName, col.name))
                    end
                    done = done + 1
                    if done >= #missing then cb(#missing) end
                end)
            end
        end
    )
end

-- ─── Eine App/Modul migrieren ────────────────────────────────────────────

---@param name string   z.B. 'contacts' oder Modul-Name
---@param sqlPath string  Pfad zur schema.sql
---@param applied table   { [migrationName] = true }
---@param cb fun()
local function MigrateSource(name, sqlPath, applied, cb)
    local sql = ReadFile(sqlPath)
    if not sql then
        -- Keine schema.sql vorhanden — kein Fehler, einfach überspringen
        cb()
        return
    end

    local schema   = ParseSchema(sql)
    local tables   = {}
    for t in pairs(schema) do tables[#tables + 1] = t end

    if #tables == 0 then cb() return end

    Log(('Verarbeite [%s] — %d Tabelle(n)'):format(name, #tables))

    local migKey   = 'schema_' .. name
    local isNew    = not applied[migKey]

    -- ── Phase 1: CREATE TABLE IF NOT EXISTS (immer — idempotent) ─────────
    -- Dadurch werden neu hinzugefügte Tabellen auch bei bestehenden Installs erstellt.
    ExecuteStatements(sql, function()

        -- ── Phase 2: Migration als bekannt markieren ──────────────────────
        exports.oxmysql:execute(
            'INSERT IGNORE INTO `phone_migrations` (`name`) VALUES (?)',
            { migKey },
            function()
                if isNew then
                    -- Frisch erstellt — alle Spalten vorhanden, kein Diff nötig
                    LogOK(('  ✓ [%s] Tabellen angelegt'):format(name))
                    cb()
                else
                    -- Bereits bekannt — fehlende Spalten ergänzen
                    local t = 0
                    local function nextTable()
                        t = t + 1
                        if t > #tables then cb() return end
                        local tbl = tables[t]
                        DiffColumns(tbl, schema[tbl].columns, function(added)
                            if added > 0 then
                                LogOK(('  ✓ %d fehlende Spalte(n) in `%s` ergänzt'):format(added, tbl))
                            end
                            nextTable()
                        end)
                    end
                    nextTable()
                end
            end
        )
    end)
end

-- ─── Haupt-Einstiegspunkt ────────────────────────────────────────────────

local function RunMigrations()
    Log('Starte Migrations-Check…')

    -- 1. Tracking-Tabelle sicherstellen
    exports.oxmysql:execute([[
        CREATE TABLE IF NOT EXISTS `phone_migrations` (
            `id`         INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `name`       VARCHAR(150) NOT NULL,
            `applied_at` TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY  (`id`),
            UNIQUE KEY   `uq_name` (`name`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
    ]], {}, function()

        -- 2. Bereits angewendete Migrationen laden
        exports.oxmysql:fetch('SELECT `name` FROM `phone_migrations`', {}, function(rows)
            local applied = {}
            for _, row in ipairs(rows or {}) do
                applied[row.name] = true
            end

            -- 3. Alle Quellen zusammenstellen (Core-Apps + aktive Module)
            local sources = {}

            for _, app in ipairs(CORE_APPS) do
                sources[#sources + 1] = {
                    name = app,
                    path = ('apps/%s/schema.sql'):format(app),
                }
            end

            for _, mod in ipairs(Config.Modules or {}) do
                sources[#sources + 1] = {
                    name = 'module_' .. mod,
                    path = ('modules/%s/schema.sql'):format(mod),
                }
            end

            -- 4. Sequenziell migrieren
            local i = 0
            local function nextSource()
                i = i + 1
                if i > #sources then
                    LogOK(('Migrations-Check abgeschlossen — %d Quelle(n) geprüft'):format(#sources))
                    return
                end
                local src = sources[i]
                MigrateSource(src.name, src.path, applied, nextSource)
            end
            nextSource()
        end)
    end)
end

-- ─── Start (nach DB-Bereitschaft) ───────────────────────────────────────

-- oxmysql queued automatisch, aber wir geben der DB 500ms Puffer
AddEventHandler('onResourceStart', function(res)
    if res ~= resource then return end
    SetTimeout(500, RunMigrations)
end)
