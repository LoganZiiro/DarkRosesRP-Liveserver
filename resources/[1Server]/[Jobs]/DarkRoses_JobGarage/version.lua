Version = {
    current = '1.0.0',
    date = '2024-11-02',
    changelog = {
        ['1.0.0'] = {
            'Initiales Release',
            'OX_Target Integration',
            'OX_Lib Menüs',
            'Automatisches Einparken nach 2 Stunden Inaktivität',
            'Mehrere Spawn-Punkte pro Garage',
            'Admin-Menü für Garagen-Verwaltung',
            'Job-basierte Zugriffskontrolle',
            'Fahrzeug-Whitelist System',
            'Anpassbarer Erkennungsradius',
            'Blip-System für Garagen',
            'Datenbank-Persistenz'
        }
    }
}

-- Debug-Funktion
local function DebugPrint(...)
    if Config and Config.Debug then
        print(...)
    end
end

-- Version-Check beim Start
DebugPrint('^2===========================================^0')
DebugPrint('^3Homelands Job Garage System^0')
DebugPrint('^2Version: ^0' .. Version.current)
DebugPrint('^2Datum: ^0' .. Version.date)
DebugPrint('^2===========================================^0')

