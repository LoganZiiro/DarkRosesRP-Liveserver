--[[
    EXPORT BEISPIEL: Handy-Ortung fuer die Polizei

    Der Export gibt NICHT den exakten Standort zurueck, sondern einen zufaellig
    versetzten Mittelpunkt + Umkreis (Config.PoliceTracking.radius). Der Zielspieler
    ist garantiert INNERHALB des Kreises, aber nie exakt in dessen Mitte. Der
    Mittelpunkt bleibt fuer Config.PoliceTracking.refreshInterval Sekunden stabil,
    damit man ihn nicht durch schnelles Mehrfach-Abfragen "triangulieren" kann.

    Ein ausgeschaltetes Handy (oder leerer Akku) ist NICHT ortbar
    -> success = false, reason = "phoneOff".

    Alle Exports laufen SERVERSEITIG.

    ============================================================================
    exports['Homelands_Phone']:locatePhone(number)   -- per Telefonnummer (aktive SIM)
    exports['Homelands_Phone']:locatePlayer(src)      -- per Spieler-ID (source)
    exports['Homelands_Phone']:isPhoneReachable(number) -- boolean: an + Akku ok?

    Rueckgabe von locatePhone / locatePlayer:
      { success = true,  x = .., y = .., z = .., radius = 150.0, number = ".." }
      { success = false, reason = "offline" }   -- nicht online / keine SIM
      { success = false, reason = "phoneOff" }   -- Handy aus oder Akku leer
      { success = false, reason = "disabled" }   -- Ortung in der Config aus
    ============================================================================
]]

-- ---------------------------------------------------------------------------
-- Beispiel 1 (SERVER): Ortung per Nummer, Ergebnis an einen Cop-Client schicken
-- ---------------------------------------------------------------------------
RegisterServerEvent("police:trackPhone")
AddEventHandler("police:trackPhone", function(number)
    local copSrc = source

    -- TODO: hier pruefen, ob copSrc wirklich Polizist / berechtigt ist!

    local loc = exports['Homelands_Phone']:locatePhone(number)

    if loc.success then
        -- Kreis (x/y/radius) an den Cop schicken -> dort als Blip zeichnen
        TriggerClientEvent("police:showTrackBlip", copSrc, loc)
    else
        -- reason: "offline" | "phoneOff" | "disabled"
        TriggerClientEvent("police:trackFailed", copSrc, loc.reason)
    end
end)

-- ---------------------------------------------------------------------------
-- Beispiel 2 (CLIENT): Umkreis als Radius-Blip auf der Karte zeichnen
-- ---------------------------------------------------------------------------
RegisterNetEvent("police:showTrackBlip", function(loc)
    -- Alten Ortungs-Blip entfernen
    if trackBlip and DoesBlipExist(trackBlip) then
        RemoveBlip(trackBlip)
    end

    -- Radius-Blip (gefuellter Kreis) fuer den Suchbereich
    trackBlip = AddBlipForRadius(loc.x + 0.0, loc.y + 0.0, loc.z or 0.0, loc.radius + 0.0)
    SetBlipColour(trackBlip, 1)       -- rot
    SetBlipAlpha(trackBlip, 128)      -- halbtransparent

    -- Optional: zusaetzlicher Mittelpunkt-Blip mit Beschriftung
    -- local center = AddBlipForCoord(loc.x, loc.y, loc.z or 0.0)
    -- SetBlipSprite(center, 1)

    -- Nach 60s automatisch entfernen
    SetTimeout(60000, function()
        if trackBlip and DoesBlipExist(trackBlip) then
            RemoveBlip(trackBlip)
            trackBlip = nil
        end
    end)
end)

-- ---------------------------------------------------------------------------
-- Beispiel 3 (SERVER): direkter, synchroner Aufruf aus eigenem Code
-- ---------------------------------------------------------------------------
local loc = exports['Homelands_Phone']:locatePhone("555123456")
if loc.success then
    print(("Ziel ist im Umkreis von %sm um X:%.1f Y:%.1f"):format(loc.radius, loc.x, loc.y))
else
    print("Ortung fehlgeschlagen: " .. loc.reason)
end
