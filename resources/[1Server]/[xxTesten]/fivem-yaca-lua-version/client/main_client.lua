-- client/main_client.lua

-- Globale Variable für den Namespace, um Code sauber zu halten
YACA = {}
YACA.Keybinds = {}
YACA.Core = {}
YACA.NUI = {} -- Namespace für NUI hinzufügen
-- Hier werden später weitere Modul-Namespaces hinzugefügt (YACA.Radio etc.)

-- Funktion, um beim Start des Skripts aufzurufen
Citizen.CreateThread(function()
    if Config.Debug then
        print('^[YACA-LUA]^: Client-Skript gestartet.')
        print('^[YACA-LUA]^: Lade Module...')
    end

    -- Initialisierungsfunktionen der Module aufrufen
    YACA.Core.Init()
    YACA.Keybinds.Init()
    YACA.NUI.Init() -- NUI Initialisierung hinzufügen
    -- Später:
    -- YACA.Radio.Init()
    -- ...etc.

    if Config.Debug then
        print('^[YACA-LUA]^: Alle Client-Module initialisiert.')
    end
end)