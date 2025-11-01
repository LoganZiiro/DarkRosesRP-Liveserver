Config = {}

-- Intervall in Millisekunden für das Speichern der Fahrzeugposition (5000ms = 5 Sekunden)
Config.SaveInterval = 5000

-- Radius in Metern, in dem nach dem Fahrzeug gesucht wird
Config.SearchRadius = 1000.0

-- Debug-Modus (zeigt Nachrichten in der Konsole)
Config.Debug = true

-- Zeit in Millisekunden, nach der der Spieler nach dem Join zur Fahrzeugsuche bereit ist
Config.RejoinDelay = 5000

-- Zeit in Millisekunden, die nach dem Teleport zur Fahrzeugposition gewartet wird (damit Entities laden)
Config.LoadWaitTime = 2000

-- Maximale Zeit in Minuten, nach der alte Einträge gelöscht werden
Config.CleanupTime = 30

-- AdvancedParking Integration aktivieren (true/false)
-- Falls true, wird das Fahrzeug auch in AdvancedParking gespeichert
Config.UseAdvancedParking = true

-- Crash Recovery Schutz
-- Während der Recovery ist der Spieler unsichtbar und unverwundbar
-- Dies verhindert dass der Spieler während des Teleports stirbt oder angegriffen wird
Config.RecoveryProtection = true

