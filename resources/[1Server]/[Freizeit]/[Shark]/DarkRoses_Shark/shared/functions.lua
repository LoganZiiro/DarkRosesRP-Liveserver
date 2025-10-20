function Config_Framework_Notify_Client(msg, notifyType)
    -- DarkRoses_Notify System
    local title = "Hai-Warnung"
    local type = notifyType or "error" -- Standard: error (rot)
    local length = 5000 -- 5 Sekunden
    local icon = "fa-solid fa-fish" -- Hai/Fisch Icon
    local sound = "warning.ogg"
    
    -- Je nach Nachrichtentyp andere Einstellungen
    if msg:find("verloren") or msg:find("despawned") then
        type = "success" -- Grün für Entwarnung
        sound = "chime.ogg"
    end
    
    exports['DarkRoses_Notify']:Notify(title, msg, type, length, icon, sound)
end

function Config_Framework_SetDead_Client()
    -- Spieler wird nach Hai-Angriff an die nächste Küste gespült
    local playerPed = PlayerPedId()
    
    -- Blackscreen
    DoScreenFadeOut(2000)
    Citizen.Wait(2000)
    
    -- Finde die nächste Küste
    local playerPos = GetEntityCoords(playerPed)
    local foundGround, groundZ = GetGroundZFor_3dCoord(playerPos.x, playerPos.y, 1000.0, false)
    local beachCoord = nil
    
    -- Suche in verschiedenen Richtungen nach Land
    local directions = {
        vector2(1, 0), vector2(-1, 0), vector2(0, 1), vector2(0, -1),
        vector2(1, 1), vector2(-1, -1), vector2(1, -1), vector2(-1, 1)
    }
    
    local minDistance = 999999
    for _, dir in ipairs(directions) do
        for distance = 50, 1000, 50 do -- Suchradius auf 1000 Meter erhöht
            local checkX = playerPos.x + (dir.x * distance)
            local checkY = playerPos.y + (dir.y * distance)
            local found, zCoord = GetGroundZFor_3dCoord(checkX, checkY, 1000.0, false)
            
            if found and zCoord > 0.0 then -- Über Meeresspiegel
                local testCoord = vector3(checkX, checkY, zCoord)
                local waterHeight = GetWaterHeight(checkX, checkY, zCoord)
                
                -- Prüfe ob es wirklich Land ist (nicht im Wasser)
                if waterHeight == -1 or zCoord > waterHeight then
                    local dist = #(playerPos - testCoord)
                    if dist < minDistance then
                        minDistance = dist
                        beachCoord = testCoord
                    end
                    break
                end
            end
        end
    end
    
    -- Fallback: Wenn keine Küste gefunden wurde, nutze eine Standard-Strand-Position
    if not beachCoord then
        beachCoord = vector3(-1686.0, -1072.0, 13.0) -- Vespucci Beach
    end
    
    -- Teleportiere an die Küste
    SetEntityCoords(playerPed, beachCoord.x, beachCoord.y, beachCoord.z, false, false, false, true)
    SetEntityHeading(playerPed, math.random(0, 360))
    
    -- Warte kurz
    Citizen.Wait(1000)
    
    -- Fade In
    DoScreenFadeIn(2000)
    Citizen.Wait(500)
    
    -- Jetzt stirbt der Spieler an der Küste
    SetEntityHealth(playerPed, 0)
    TriggerServerEvent('esx_ambulancejob:setDeathStatus', true)
end
