-- ══════════════════════════════════════════════════════════════════════════
-- Homelands Phone — Server Kern
-- Nur: Player Lifecycle (join / drop)
-- App-spezifische Logik → apps/{app}/server.lua
-- ══════════════════════════════════════════════════════════════════════════

AddEventHandler('playerJoining', function()
    -- App-Server-Skripte initialisieren ihren State selbst via playerJoining
    -- Dieser Handler bleibt als zentraler Einstiegspunkt erhalten
    print(('[Homelands_Phone] Spieler %d verbunden'):format(source))
end)

AddEventHandler('playerDropped', function(reason)
    -- App-Server-Skripte bereinigen ihren State selbst via playerDropped
    print(('[Homelands_Phone] Spieler %d getrennt: %s'):format(source, reason))
end)
