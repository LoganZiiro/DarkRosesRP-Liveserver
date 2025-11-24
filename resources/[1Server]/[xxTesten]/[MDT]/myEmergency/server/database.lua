-- Liste aller Tabellen, die zum Script gehören
local databaseTables = {
	-- Tabellen aus myEmergency
	"myemergency_files_entries",
	"myemergency_reg_weapons",
	"myemergency_criminal_complaint",
	"myemergency_investigations",
	"myemergency_investigations_entries",
	"myemergency_law_books",
	"myemergency_law_book_laws",
	"myemergency_files_entries_laws_relation",
	"myemergency_licenses",
	"myemergency_files_licences",
	"myemergency_files_shared",
	"myemergency_possible_rights",
	"myemergency_rights",
	-- Tabellen aus myMDT_core (werden auch von myEmergency verwendet)
	"myemergency_files",
	"myemergency_reg_vehicle",
	"myemergency_emergency_vehicle",
	"myemergency_trainings",
	"myemergency_mission_reports",
	"myemergency_employees",
	"myemergency_trainings_employees",
	"myemergency_employees_entries",
	-- Weitere Tabellen
	"mymdt_evidencerooms",
	"mymdt_evidenceroom_articles"
}

-- Funktion zum Clearen der Datenbank
function clearDatabase()
	if not Config.Database.ClearDatabase then
		return false
	end
	
	print("^3[myEmergency] WARNUNG: Datenbank wird gecleart! Alle Daten gehen verloren!^0")
	print("^3[myEmergency] Warte 5 Sekunden... (Strg+C zum Abbrechen)^0")
	
	-- Warte 5 Sekunden als Sicherheitsabstand
	Citizen.Wait(5000)
	
	local droppedCount = 0
	local errorCount = 0
	
	for _, tableName in ipairs(databaseTables) do
		local query = "DROP TABLE IF EXISTS `" .. tableName .. "`"
		local success, error = pcall(function()
			MySQL.Sync.execute(query)
		end)
		
		if success then
			droppedCount = droppedCount + 1
			print("^2[myEmergency] Tabelle gelöscht: " .. tableName .. "^0")
		else
			errorCount = errorCount + 1
			print("^1[myEmergency] Fehler beim Löschen der Tabelle " .. tableName .. ": " .. tostring(error) .. "^0")
		end
	end
	
	if errorCount == 0 then
		print("^2[myEmergency] Datenbank erfolgreich gecleart! (" .. droppedCount .. " Tabellen gelöscht)^0")
	else
		print("^3[myEmergency] Datenbank-Clear abgeschlossen mit " .. errorCount .. " Fehlern^0")
	end
	
	-- Setze ClearDatabase automatisch auf false, damit es nicht bei jedem Start passiert
	Config.Database.ClearDatabase = false
	print("^2[myEmergency] Config.Database.ClearDatabase wurde automatisch auf false gesetzt^0")
	
	return true
end

-- Funktion zum Ausführen von SQL-Dateien
function executeSQLFile(filePath)
	local resourceName = GetCurrentResourceName()
	local sqlContent = LoadResourceFile(resourceName, filePath)
	
	if not sqlContent then
		print("^1[myEmergency] Fehler: SQL-Datei nicht gefunden: " .. filePath .. "^0")
		return false
	end
	
	-- Teile SQL in einzelne Statements auf (getrennt durch Semikolons außerhalb von Strings)
	local statements = {}
	local currentStatement = ""
	local inString = false
	local stringChar = nil
	local i = 1
	
	while i <= #sqlContent do
		local char = sqlContent:sub(i, i)
		local prevChar = i > 1 and sqlContent:sub(i - 1, i - 1) or ""
		
		-- String-Erkennung (einfache und doppelte Anführungszeichen)
		if not inString and (char == "'" or char == '"') then
			inString = true
			stringChar = char
			currentStatement = currentStatement .. char
		elseif inString and char == stringChar and prevChar ~= "\\" then
			inString = false
			stringChar = nil
			currentStatement = currentStatement .. char
		elseif not inString and char == ";" then
			-- Statement-Ende gefunden
			currentStatement = currentStatement .. char
			local trimmed = currentStatement:gsub("^%s+", ""):gsub("%s+$", "")
			-- Ignoriere leere Statements und Kommentare
			if trimmed and #trimmed > 0 and not trimmed:match("^%-%-") and not trimmed:match("^%s*$") then
				table.insert(statements, trimmed)
			end
			currentStatement = ""
		else
			currentStatement = currentStatement .. char
		end
		i = i + 1
	end
	
	-- Letztes Statement hinzufügen, falls vorhanden
	if currentStatement and #currentStatement > 0 then
		local trimmed = currentStatement:gsub("^%s+", ""):gsub("%s+$", "")
		if trimmed and #trimmed > 0 and not trimmed:match("^%-%-") then
			table.insert(statements, trimmed)
		end
	end
	
	-- Führe alle Statements aus
	local successCount = 0
	local errorCount = 0
	for i, statement in ipairs(statements) do
		if statement and #statement > 0 then
			local success, error = pcall(function()
				MySQL.Sync.execute(statement)
			end)
			
			if success then
				successCount = successCount + 1
			else
				errorCount = errorCount + 1
				-- Zeige nur die ersten Fehler, um die Konsole nicht zu überfluten
				if errorCount <= 3 then
					print("^3[myEmergency] Warnung beim Ausführen von Statement " .. i .. ": " .. tostring(error) .. "^0")
				end
			end
		end
	end
	
	if errorCount == 0 then
		print("^2[myEmergency] SQL-Datei erfolgreich ausgeführt: " .. filePath .. " (" .. successCount .. " Statements)^0")
	else
		print("^3[myEmergency] SQL-Datei ausgeführt: " .. filePath .. " (" .. successCount .. " erfolgreich, " .. errorCount .. " Fehler)^0")
	end
	return true
end

MySQL.ready(function()
	-- Prüfe ob Datenbank gecleart werden soll
	if Config.Database.ClearDatabase then
		clearDatabase()
	end
	
	-- Prüfe ob SQL automatisch ausgeführt werden soll
	if Config.Database.AutoExecuteSQL then
		-- Führe fresh_install.sql automatisch aus
		executeSQLFile("sql/fresh_install.sql")
		
		-- Führe updates.sql automatisch aus (für Updates und Rechte-Anpassungen)
		executeSQLFile("sql/updates.sql")
	else
		print("^3[myEmergency] AutoExecuteSQL ist deaktiviert. SQL-Dateien werden nicht automatisch ausgeführt.^0")
	end
end)

