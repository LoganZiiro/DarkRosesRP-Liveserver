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

-- Version-Check beim Start
print('^2===========================================^0')
print('^3DarkRoses Job Garage System^0')
print('^2Version: ^0' .. Version.current)
print('^2Datum: ^0' .. Version.date)
print('^2===========================================^0')

