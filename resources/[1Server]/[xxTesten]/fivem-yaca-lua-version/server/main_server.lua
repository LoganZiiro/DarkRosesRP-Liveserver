-- server/main_server.lua

-- Globaler Namespace für den Server
YACA_SERVER = {}

-- Beim Start des Skripts
if Config.Debug then
    print('^[YACA-LUA]^: Server-Skript gestartet.')
    print('^[YACA-LUA]^: Lade Server-Module...')
end

-- Hier werden wir später die Server-Logik initialisieren