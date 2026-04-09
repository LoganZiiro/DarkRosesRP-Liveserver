-- ══════════════════════════════════════════════════════════════════════════
-- Homelands Phone — Server Kern
-- Nur: Player Lifecycle (join / drop)
-- App-spezifische Logik → apps/{app}/server.lua
-- ══════════════════════════════════════════════════════════════════════════

-- ─── Globale Hilfsfunktionen ────────────────────────────────────────────

--- Gibt den stabilen Identifier (license) eines Spielers zurück.
--- Wird von allen App-Server-Scripts genutzt als DB-Schlüssel.
---@param src number Server-ID
---@return string
function GetIdentifier(src)
    for _, id in ipairs(GetPlayerIdentifiers(src) or {}) do
        if id:find('^license:') then return id end
    end
    return ('player:%d'):format(src)
end

AddEventHandler('playerJoining', function()
    -- App-Server-Skripte initialisieren ihren State selbst via playerJoining
    -- Dieser Handler bleibt als zentraler Einstiegspunkt erhalten
    print(('[Homelands_Phone] Spieler %d verbunden'):format(source))
end)

AddEventHandler('playerDropped', function(reason)
    -- App-Server-Skripte bereinigen ihren State selbst via playerDropped
    print(('[Homelands_Phone] Spieler %d getrennt: %s'):format(source, reason))
end)
