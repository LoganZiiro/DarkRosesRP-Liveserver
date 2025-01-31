-- Angepasster Pfad für die Map-Dateien
local mapDirectory = "C:\\Users\\Administrator\\Desktop\\Serverdaten\\resources\\[1Server]\\[xMaps]"

local function scanMapsInDirectory(directoryPath)
    local maps = {}
    -- Plattformabhängiger Befehl, um Dateien im Verzeichnis zu finden
    local findCommand = ""
    if os.getenv("OS") == "Windows_NT" then
        findCommand = string.format('dir "%s" /b /s | findstr /r "\\.ymap$ \\.ytyp$ \\.meta$"', directoryPath)
    else
        findCommand = string.format('find "%s" -type f \\( -iname "*.ymap" -o -iname "*.ytyp" -o -iname "*.meta" \\)', directoryPath)
    end

    -- Führe den Befehl aus und lese die Ergebnisse
    local handle = io.popen(findCommand)
    if handle then
        for filePath in handle:lines() do
            -- Nur Dateinamen mit den erlaubten Endungen hinzufügen
            if filePath:match("%.ymap$") or filePath:match("%.ytyp$") or filePath:match("%.meta$") then
                local cleanName = filePath:match("([^/\\]+)$") -- Nur den Dateinamen extrahieren
                if cleanName then
                    if maps[cleanName] then
                        maps[cleanName].count = maps[cleanName].count + 1
                        table.insert(maps[cleanName].paths, filePath)
                    else
                        maps[cleanName] = { count = 1, paths = { filePath } }
                    end
                end
            end
        end
        handle:close()
    end

    return maps
end

-- Serverstart-Event
AddEventHandler("onResourceStart", function(resourceName)
    if resourceName ~= "DarkRoses_KollissionFinder" then return end

    print("Map Collision Finder wird ausgeführt...")

    local allMaps = scanMapsInDirectory(mapDirectory)
    for mapName, data in pairs(allMaps) do
        if data.count > 1 then
            print("^1WARNUNG: Kollision gefunden!^0")
            print(string.format("Map '%s' existiert mehrfach:", mapName))
            for _, path in ipairs(data.paths) do
                print(string.format(" - %s", path))
            end
        end
    end

    print("^2Map Collision Finder abgeschlossen!^0")
end)

-- Debug-Kommando (optional)
RegisterCommand("checkmaps", function(source, args, rawCommand)
    print("Starte manuelle Map-Kollisionsprüfung...")
    TriggerEvent("onResourceStart", "DarkRoses_KollissionFinder")
end, true)
