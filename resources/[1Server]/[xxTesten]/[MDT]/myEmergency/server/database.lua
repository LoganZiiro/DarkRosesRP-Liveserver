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
	-- Führe fresh_install.sql automatisch aus
	executeSQLFile("sql/fresh_install.sql")
	
	-- Führe updates.sql automatisch aus (für Updates und Rechte-Anpassungen)
	executeSQLFile("sql/updates.sql")
end)

