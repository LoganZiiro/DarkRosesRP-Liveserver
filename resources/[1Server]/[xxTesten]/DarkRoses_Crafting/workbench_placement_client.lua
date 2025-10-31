-- ====================================================
-- ======= Workbench Platzierungssystem - Client =======
-- ====================================================
-- Version ohne ox_target - verwendet ESX Tastenerkennung

local ESX = nil
local isPlacing = false
local previewEntity = nil
local currentPlacementItem = nil

Citizen.CreateThread(function()
    while ESX == nil do
        TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
        Citizen.Wait(0)
    end
end)

-- Event: Workbench platzieren starten
RegisterNetEvent('workbench:client:startPlacement')
AddEventHandler('workbench:client:startPlacement', function(workbenchType, itemData)
    if isPlacing then
        ShowNotification("Du platzierst bereits eine Werkbank!", "error")
        return
    end
    
    local workbenchConfig = Config.PlaceableWorkbenches[workbenchType]
    if not workbenchConfig then
        ShowNotification("Unbekannter Werkbank-Typ!", "error")
        return
    end
    
    currentPlacementItem = {
        type = workbenchType,
        data = itemData,
        config = workbenchConfig
    }
    
    StartWorkbenchPlacement()
end)

-- Workbench-Platzierung starten
function StartWorkbenchPlacement()
    if not currentPlacementItem then return end
    
    isPlacing = true
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    local workbenchConfig = currentPlacementItem.config
    
    print("^2[WORKBENCH DEBUG] Starte Platzierung für: " .. currentPlacementItem.type .. "^7")
    
    -- Model Hash konvertieren
    local modelHash = workbenchConfig.model
    if type(modelHash) == "string" then
        modelHash = GetHashKey(modelHash)
    end
    
    -- Model anfordern
    RequestModel(modelHash)
    local attempts = 0
    while not HasModelLoaded(modelHash) and attempts < 50 do
        Citizen.Wait(100)
        attempts = attempts + 1
    end
    
    if not HasModelLoaded(modelHash) then
        print("^1[WORKBENCH ERROR] Model konnte nicht geladen werden!^7")
        ShowNotification("Fehler beim Laden des Werkbank-Models!", "error")
        CancelWorkbenchPlacement()
        return
    end
    
    -- Startposition berechnen
    local spawnCoords = vector3(playerCoords.x + 3.0, playerCoords.y + 3.0, playerCoords.z)
    
    -- Preview-Entity erstellen
    previewEntity = CreateObject(modelHash, spawnCoords.x, spawnCoords.y, spawnCoords.z, false, false, true)
    
    Citizen.Wait(100)
    
    if not DoesEntityExist(previewEntity) then
        previewEntity = CreateObject(modelHash, spawnCoords.x, spawnCoords.y, spawnCoords.z, true, true, false)
        Citizen.Wait(100)
        
        if not DoesEntityExist(previewEntity) then
            ShowNotification("Fehler beim Erstellen der Werkbank-Vorschau!", "error")
            CancelWorkbenchPlacement()
            return
        end
    end
    
    -- Entity-Eigenschaften setzen
    SetEntityAlpha(previewEntity, 200, false)
    SetEntityCollision(previewEntity, false, false)
    FreezeEntityPosition(previewEntity, true)
    SetEntityCanBeDamaged(previewEntity, false)
    SetEntityInvincible(previewEntity, true)
    
    ShowNotification("Bewege die Werkbank mit Pfeiltasten. Enter = Platzieren, X = Abbrechen", "info")
    
    -- Startposition und Variablen
    local offsetDistance = 4.0
    local rotationAngle = 0.0
    
    -- Platzierungs-Thread
    Citizen.CreateThread(function()
        while isPlacing do
            local playerPed = PlayerPedId()
            local playerCoords = GetEntityCoords(playerPed)
            local playerHeading = GetEntityHeading(playerPed)
            
            -- Position berechnen
            local forwardX = playerCoords.x + math.sin(math.rad(-playerHeading)) * offsetDistance
            local forwardY = playerCoords.y + math.cos(math.rad(-playerHeading)) * offsetDistance
            
            -- Ground-Z berechnen
            local groundZ = playerCoords.z
            local foundGround = false
            
            -- Standard GetGroundZFor_3dCoord
            local tempGroundZ = GetGroundZFor_3dCoord(forwardX, forwardY, playerCoords.z + 50.0, false)
            if tempGroundZ ~= 0.0 and tempGroundZ < playerCoords.z + 50.0 and tempGroundZ > playerCoords.z - 50.0 then
                groundZ = tempGroundZ
                foundGround = true
            end
            
            -- Raycast nach unten als Fallback
            if not foundGround then
                local rayHandle = StartShapeTestRay(forwardX, forwardY, playerCoords.z + 10.0, forwardX, forwardY, playerCoords.z - 10.0, 1, 0, 0)
                local retval, hit, endCoords, surfaceNormal, entityHit = GetShapeTestResult(rayHandle)
                if hit == 1 then
                    groundZ = endCoords.z
                    foundGround = true
                end
            end
            
            -- Sicherheitscheck
            local heightDiff = math.abs(groundZ - playerCoords.z)
            if heightDiff > 10.0 then
                groundZ = playerCoords.z
            end
            
            local targetCoords = vector3(forwardX, forwardY, groundZ)
            
            -- Steuerung
            if IsControlPressed(0, 172) then -- Pfeil nach oben
                offsetDistance = math.min(offsetDistance + 0.2, 20.0)
            end
            if IsControlPressed(0, 173) then -- Pfeil nach unten  
                offsetDistance = math.max(offsetDistance - 0.2, 2.0)
            end
            if IsControlPressed(0, 174) then -- Pfeil nach links
                rotationAngle = rotationAngle - 5.0
            end
            if IsControlPressed(0, 175) then -- Pfeil nach rechts
                rotationAngle = rotationAngle + 5.0
            end
            
            -- Position neu berechnen
            forwardX = playerCoords.x + math.sin(math.rad(-playerHeading)) * offsetDistance
            forwardY = playerCoords.y + math.cos(math.rad(-playerHeading)) * offsetDistance
            
            -- Ground-Z neu berechnen
            groundZ = playerCoords.z
            foundGround = false
            
            tempGroundZ = GetGroundZFor_3dCoord(forwardX, forwardY, playerCoords.z + 50.0, false)
            if tempGroundZ ~= 0.0 and tempGroundZ < playerCoords.z + 50.0 and tempGroundZ > playerCoords.z - 50.0 then
                groundZ = tempGroundZ
                foundGround = true
            end
            
            if not foundGround then
                local rayHandle = StartShapeTestRay(forwardX, forwardY, playerCoords.z + 10.0, forwardX, forwardY, playerCoords.z - 10.0, 1, 0, 0)
                local retval, hit, endCoords, surfaceNormal, entityHit = GetShapeTestResult(rayHandle)
                if hit == 1 then
                    groundZ = endCoords.z
                    foundGround = true
                end
            end
            
            -- Sicherheitscheck
            heightDiff = math.abs(groundZ - playerCoords.z)
            if heightDiff > 10.0 then
                groundZ = playerCoords.z
            end
            
            targetCoords = vector3(forwardX, forwardY, groundZ)
            
            -- Preview-Entity bewegen
            if DoesEntityExist(previewEntity) then
                SetEntityCoords(previewEntity, targetCoords.x, targetCoords.y, targetCoords.z, false, false, false, true)
                SetEntityHeading(previewEntity, playerHeading + rotationAngle)
                
                -- Marker zeichnen
                DrawMarker(1, targetCoords.x, targetCoords.y, targetCoords.z - 1.0, 0, 0, 0, 0, 0, 0, 2.0, 2.0, 0.5, 0, 255, 0, 150, false, true, 2, false, nil, nil, false)
            end
            
            -- UI-Text
            DrawText3D(targetCoords.x, targetCoords.y, targetCoords.z + 2.0, "~g~Werkbank platzieren")
            DrawText3D(targetCoords.x, targetCoords.y, targetCoords.z + 2.5, "Entfernung: " .. string.format("%.1f", offsetDistance) .. "m")
            DrawText3D(targetCoords.x, targetCoords.y, targetCoords.z + 3.0, "~g~Enter~w~ = Platzieren | ~r~X~w~ = Abbrechen")
            
            -- Tasten
            if IsControlJustReleased(0, 18) then -- Enter
                ConfirmWorkbenchPlacement(targetCoords, playerHeading + rotationAngle)
            end
            
            if IsControlJustReleased(0, 73) then -- X
                CancelWorkbenchPlacement()
            end
            
            Citizen.Wait(0)
        end
        
        -- Cleanup
        if DoesEntityExist(previewEntity) then
            DeleteEntity(previewEntity)
            previewEntity = nil
        end
    end)
end

-- Workbench-Platzierung bestätigen
function ConfirmWorkbenchPlacement(coords, heading)
    if not currentPlacementItem then return end
    
    -- Finale Ground-Z Berechnung
    local finalGroundZ = coords.z
    local foundGround = false
    
    local tempZ = GetGroundZFor_3dCoord(coords.x, coords.y, coords.z + 100.0, false)
    if tempZ ~= 0.0 and tempZ ~= coords.z + 100.0 then
        local heightDiff = math.abs(tempZ - coords.z)
        if heightDiff < 20.0 then
            finalGroundZ = tempZ
            foundGround = true
        end
    end
    
    if not foundGround then
        local rayHandle = StartShapeTestRay(coords.x, coords.y, coords.z + 20.0, coords.x, coords.y, coords.z - 20.0, 1, 0, 0)
        local retval, hit, endCoords, surfaceNormal, entityHit = GetShapeTestResult(rayHandle)
        if hit == 1 then
            finalGroundZ = endCoords.z
            foundGround = true
        end
    end
    
    if not foundGround then
        local playerCoords = GetEntityCoords(PlayerPedId())
        finalGroundZ = playerCoords.z
    end
    
    -- Sicherheitscheck
    local playerZ = GetEntityCoords(PlayerPedId()).z
    if math.abs(finalGroundZ - playerZ) > 15.0 then
        finalGroundZ = playerZ
    end
    
    local finalCoords = vector3(coords.x, coords.y, finalGroundZ)
    
    -- Animation spielen
    local playerPed = PlayerPedId()
    RequestAnimDict("anim@heists@box_carry@")
    while not HasAnimDictLoaded("anim@heists@box_carry@") do
        Citizen.Wait(1)
    end
    
    TaskPlayAnim(playerPed, "anim@heists@box_carry@", "idle", 8.0, -8.0, 3000, 50, 0, false, false, false)
    
    -- Fortschrittsbalken
    exports['DarkRoses_Progressbar']:startUI(3000, "Platziere " .. currentPlacementItem.config.label .. "...")
    
    Citizen.Wait(3000)
    ClearPedTasks(playerPed)
    
    -- Server benachrichtigen
    TriggerServerEvent('workbench:server:placeWorkbench', {
        type = currentPlacementItem.type,
        coords = finalCoords,
        heading = heading,
        itemData = currentPlacementItem.data
    })
    
    CancelWorkbenchPlacement()
end

-- Workbench-Platzierung abbrechen
function CancelWorkbenchPlacement()
    isPlacing = false
    currentPlacementItem = nil
    
    if DoesEntityExist(previewEntity) then
        DeleteEntity(previewEntity)
        previewEntity = nil
    end
    
    ShowNotification("Platzierung abgebrochen", "info")
end

-- 3D Text zeichnen
function DrawText3D(x, y, z, text)
    local onScreen, _x, _y = World3dToScreen2d(x, y, z)
    local px, py, pz = table.unpack(GetGameplayCamCoords())
    
    SetTextScale(0.35, 0.35)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextColour(255, 255, 255, 215)
    SetTextEntry("STRING")
    SetTextCentre(1)
    AddTextComponentString(text)
    DrawText(_x, _y)
    
    local factor = (string.len(text)) / 370
    DrawRect(_x, _y + 0.0125, 0.015 + factor, 0.03, 41, 11, 41, 68)
end

-- Benachrichtigung anzeigen
function ShowNotification(message, type)
    if not type then type = "info" end
    
    -- DarkRoses_Notify verwenden, wenn verfügbar
    if GetResourceState('DarkRoses_Notify') == 'started' then
        exports['DarkRoses_Notify']:Notify("Workbench", message, type, 5000)
    else
        -- ox_lib Notification verwenden
        lib.notify({
            title = 'Workbench',
            description = message,
            type = type,
            duration = 5000
        })
    end
end

-- Aufräumen beim Resource Stop
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    
    -- Preview-Entity aufräumen
    if DoesEntityExist(previewEntity) then
        DeleteEntity(previewEntity)
    end
end)