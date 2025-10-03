-- Elegantes Interface für DarkRoses MapBuilder
-- Verwendet 3D Text und einfache Menüs ohne externe Dependencies

local isMapperOpen = false
local currentItem = nil
local selectedProp = nil
local selectedPermission = 'private'
local currentMenu = 'main'
local currentOption = 1

-- Mapper Menü erstellen
function createMapperMenu(item)
    currentItem = item
    selectedProp = nil
    selectedPermission = 'private'
    currentMenu = 'main'
    currentOption = 1
    
    isMapperOpen = true
    
    -- Menü-Thread starten
    CreateThread(menuThread)
end

-- Menü-Thread
function menuThread()
    while isMapperOpen do
        if currentMenu == 'main' then
            showMainMenu()
        elseif currentMenu == 'prop' then
            showPropMenu()
        elseif currentMenu == 'permission' then
            showPermissionMenu()
        elseif currentMenu == 'mapping' then
            startMapping()
            break
        end
        
        Wait(0)
    end
end

-- Hauptmenü anzeigen
function showMainMenu()
    local y = 0.1
    DrawText2D(0.5, y, "~b~MapBuilder - " .. currentItem.name, 0.5, 0, 255, 255, 255, 255, 1, 1, true, true)
    y = y + 0.05
    
    DrawText2D(0.5, y, "~w~Typ: " .. currentItem.type, 0.3, 0, 255, 255, 255, 255, 1, 1, true, true)
    y = y + 0.05
    
    -- Prop Auswahl (für Gruppen-Items)
    if currentItem.type == 'group' then
        local text = "~w~Prop auswählen: " .. (selectedProp or "Nicht ausgewählt")
        if currentOption == 1 then
            text = "~g~> " .. text
        else
            text = "~w~  " .. text
        end
        DrawText2D(0.5, y, text, 0.3, 0, 255, 255, 255, 255, 1, 1, true, true)
        y = y + 0.05
    else
        selectedProp = currentItem.prop
    end
    
    -- Berechtigung auswählen
    local permText = "~w~Berechtigung: " .. Config.Permissions[selectedPermission].name
    if currentOption == (currentItem.type == 'group' and 2 or 1) then
        permText = "~g~> " .. permText
    else
        permText = "~w~  " .. permText
    end
    DrawText2D(0.5, y, permText, 0.3, 0, 255, 255, 255, 255, 1, 1, true, true)
    y = y + 0.05
    
    -- Mapping starten
    local startText = "~w~Mapping starten"
    if currentOption == (currentItem.type == 'group' and 3 or 2) then
        startText = "~g~> " .. startText
    else
        startText = "~w~  " .. startText
    end
    DrawText2D(0.5, y, startText, 0.3, 0, 255, 255, 255, 255, 1, 1, true, true)
    y = y + 0.05
    
    -- Schließen
    local closeText = "~w~Schließen"
    if currentOption == (currentItem.type == 'group' and 4 or 3) then
        closeText = "~g~> " .. closeText
    else
        closeText = "~w~  " .. closeText
    end
    DrawText2D(0.5, y, closeText, 0.3, 0, 255, 255, 255, 255, 1, 1, true, true)
    
    -- Steuerung
    DrawText2D(0.5, 0.9, "~w~↑↓ Navigation | Enter Auswählen | ESC Schließen", 0.3, 0, 255, 255, 255, 255, 1, 1, true, true)
    
    -- Controls
    if IsControlJustPressed(0, 172) then -- Pfeil nach oben
        currentOption = currentOption - 1
        if currentOption < 1 then
            currentOption = currentItem.type == 'group' and 4 or 3
        end
    elseif IsControlJustPressed(0, 173) then -- Pfeil nach unten
        currentOption = currentOption + 1
        if currentOption > (currentItem.type == 'group' and 4 or 3) then
            currentOption = 1
        end
    elseif IsControlJustPressed(0, 191) then -- Enter
        handleMenuSelection()
    elseif IsControlJustPressed(0, 1) then -- ESC
        closeMapper()
    end
end

-- Prop-Menü anzeigen
function showPropMenu()
    local y = 0.1
    DrawText2D(0.5, y, "~b~Prop Auswahl", 0.5, 0, 255, 255, 255, 255, 1, 1, true, true)
    y = y + 0.05
    
    for i, prop in ipairs(currentItem.props) do
        local text = "~w~" .. prop
        if currentOption == i then
            text = "~g~> " .. text
        else
            text = "~w~  " .. text
        end
        DrawText2D(0.5, y, text, 0.3, 0, 255, 255, 255, 255, 1, 1, true, true)
        y = y + 0.05
    end
    
    -- Steuerung
    DrawText2D(0.5, 0.9, "~w~↑↓ Navigation | Enter Auswählen | ESC Zurück", 0.3, 0, 255, 255, 255, 255, 1, 1, true, true)
    
    -- Controls
    if IsControlJustPressed(0, 172) then -- Pfeil nach oben
        currentOption = currentOption - 1
        if currentOption < 1 then
            currentOption = #currentItem.props
        end
    elseif IsControlJustPressed(0, 173) then -- Pfeil nach unten
        currentOption = currentOption + 1
        if currentOption > #currentItem.props then
            currentOption = 1
        end
    elseif IsControlJustPressed(0, 191) then -- Enter
        selectedProp = currentItem.props[currentOption]
        currentMenu = 'main'
        currentOption = 1
    elseif IsControlJustPressed(0, 1) then -- ESC
        currentMenu = 'main'
        currentOption = 1
    end
end

-- Berechtigungs-Menü anzeigen
function showPermissionMenu()
    local y = 0.1
    DrawText2D(0.5, y, "~b~Berechtigung auswählen", 0.5, 0, 255, 255, 255, 255, 1, 1, true, true)
    y = y + 0.05
    
    local permissions = {}
    for key, _ in pairs(Config.Permissions) do
        table.insert(permissions, key)
    end
    
    for i, permKey in ipairs(permissions) do
        local perm = Config.Permissions[permKey]
        local text = "~w~" .. perm.name .. " - " .. perm.description
        if currentOption == i then
            text = "~g~> " .. text
        else
            text = "~w~  " .. text
        end
        DrawText2D(0.5, y, text, 0.3, 0, 255, 255, 255, 255, 1, 1, true, true)
        y = y + 0.05
    end
    
    -- Steuerung
    DrawText2D(0.5, 0.9, "~w~↑↓ Navigation | Enter Auswählen | ESC Zurück", 0.3, 0, 255, 255, 255, 255, 1, 1, true, true)
    
    -- Controls
    if IsControlJustPressed(0, 172) then -- Pfeil nach oben
        currentOption = currentOption - 1
        if currentOption < 1 then
            currentOption = #permissions
        end
    elseif IsControlJustPressed(0, 173) then -- Pfeil nach unten
        currentOption = currentOption + 1
        if currentOption > #permissions then
            currentOption = 1
        end
    elseif IsControlJustPressed(0, 191) then -- Enter
        selectedPermission = permissions[currentOption]
        currentMenu = 'main'
        currentOption = 1
    elseif IsControlJustPressed(0, 1) then -- ESC
        currentMenu = 'main'
        currentOption = 1
    end
end

-- Menü-Auswahl verarbeiten
function handleMenuSelection()
    if currentMenu == 'main' then
        if currentItem.type == 'group' then
            if currentOption == 1 then
                currentMenu = 'prop'
                currentOption = 1
            elseif currentOption == 2 then
                currentMenu = 'permission'
                currentOption = 1
            elseif currentOption == 3 then
                currentMenu = 'mapping'
            elseif currentOption == 4 then
                closeMapper()
            end
        else
            if currentOption == 1 then
                currentMenu = 'permission'
                currentOption = 1
            elseif currentOption == 2 then
                currentMenu = 'mapping'
            elseif currentOption == 3 then
                closeMapper()
            end
        end
    end
end

-- 2D Text zeichnen
function DrawText2D(x, y, text, scale, font, r, g, b, a, outline, shadow, center, wrap)
    SetTextFont(font or 4)
    SetTextProportional(1)
    SetTextScale(scale, scale)
    SetTextColour(r, g, b, a)
    SetTextDropshadow(shadow and 1 or 0, 0, 0, 0, 255)
    SetTextEdge(1, 0, 0, 0, 255)
    SetTextDropShadow()
    SetTextOutline()
    SetTextEntry("STRING")
    AddTextComponentString(text)
    if center then
        SetTextCentre(true)
    end
    if wrap then
        SetTextWrap(0.0, 1.0)
    end
    DrawText(x, y)
end

-- Mapping starten
function startMapping()
    if not currentItem then return end
    
    local propName = selectedProp or currentItem.prop
    if not propName then return end
    
    -- Gizmo-Controls anzeigen
    TriggerEvent('chat:addMessage', {
        color = {0, 255, 255},
        multiline = true,
        args = {"MapBuilder", "Mapping gestartet! Controls: E=Platzieren, ESC=Abbrechen, W=Translate, R=Rotate, S=Scale"}
    })
    
    -- 3D Text anzeigen
    CreateThread(function()
        while isMapperOpen do
            local playerPed = PlayerPedId()
            local coords = GetEntityCoords(playerPed)
            
            -- Raycast für Boden
            local hit, pos, entity = RayCastGamePlayCamera(Config.Mapper.maxDistance)
            
            if hit then
                -- Grid Snap
                if Config.Mapper.enableSnap then
                    pos = snapToGrid(pos)
                end
                
                -- 3D Text anzeigen
                DrawText3D(pos.x, pos.y, pos.z + 1.0, "~g~[E]~w~ Objekt platzieren\n~r~[ESC]~w~ Abbrechen")
                
                -- Preview Marker
                DrawMarker(1, pos.x, pos.y, pos.z - 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 2.0, 2.0, 0.5, 0, 255, 0, 100, false, true, 2, false, nil, nil, false)
            end
            
            -- Controls
            if IsControlJustPressed(0, 1) then -- ESC
                closeMapper()
                break
            elseif IsControlJustPressed(0, 38) then -- E
                if hit then
                    placeObject(propName, pos, vector3(0.0, 0.0, 0.0), vector3(1.0, 1.0, 1.0), selectedPermission, playerIdentifier, playerJob)
                end
            end
            
            Wait(0)
        end
    end)
end

-- 3D Text zeichnen
function DrawText3D(x, y, z, text)
    local onScreen, _x, _y = World3dToScreen2d(x, y, z)
    local px, py, pz = table.unpack(GetGameplayCamCoords())
    
    if onScreen then
        SetTextScale(0.35, 0.35)
        SetTextFont(4)
        SetTextProportional(1)
        SetTextColour(255, 255, 255, 215)
        SetTextEntry("STRING")
        SetTextCentre(1)
        AddTextComponentString(text)
        DrawText(_x, _y)
    end
end

-- Mapper schließen
function closeMapper()
    isMapperOpen = false
    currentItem = nil
    selectedProp = nil
    selectedPermission = 'private'
    
    if mapperMenu then
        mapperMenu:Visible(false)
    end
end

-- Gizmo für ein Objekt aktivieren (für bereits platzierte Objekte)
function activateGizmoForPlacedObject(objectId)
    if not objectId then return end
    
    -- Hole das Objekt aus den placedObjects
    local objectData = placedObjects[objectId]
    if not objectData or not DoesEntityExist(objectData.object) then
        TriggerEvent('chat:addMessage', {
            color = {255, 0, 0},
            multiline = true,
            args = {"MapBuilder", "Objekt nicht gefunden!"}
        })
        return
    end
    
    -- Aktiviere das Gizmo
    if GetResourceState('object_gizmo') == 'started' then
        if exports['DarkRoses_MapBuilder']:activateGizmoForObject(objectData.object) then
            selectedObject = objectId
            TriggerEvent('chat:addMessage', {
                color = {0, 255, 0},
                multiline = true,
                args = {"MapBuilder", "Gizmo für Objekt " .. objectId .. " aktiviert!"}
            })
        end
    else
        TriggerEvent('chat:addMessage', {
            color = {255, 0, 0},
            multiline = true,
            args = {"MapBuilder", "Object Gizmo Resource nicht gefunden!"}
        })
    end
end

-- Raycast Funktion
function RayCastGamePlayCamera(distance)
    local cameraRotation = GetGameplayCamRot()
    local cameraCoord = GetGameplayCamCoord()
    local direction = RotationToDirection(cameraRotation)
    local destination = {
        x = cameraCoord.x + direction.x * distance,
        y = cameraCoord.y + direction.y * distance,
        z = cameraCoord.z + direction.z * distance
    }
    local a, b, c, d, e = GetShapeTestResult(StartShapeTestRay(cameraCoord.x, cameraCoord.y, cameraCoord.z, destination.x, destination.y, destination.z, -1, PlayerPedId(), 0))
    return b, c, e
end

function RotationToDirection(rotation)
    local adjustedRotation = {
        x = (math.pi / 180) * rotation.x,
        y = (math.pi / 180) * rotation.y,
        z = (math.pi / 180) * rotation.z
    }
    local direction = {
        x = -math.sin(adjustedRotation.z) * math.abs(math.cos(adjustedRotation.x)),
        y = math.cos(adjustedRotation.z) * math.abs(math.cos(adjustedRotation.x)),
        z = math.sin(adjustedRotation.x)
    }
    return direction
end

function snapToGrid(pos)
    local gridSize = Config.Mapper.gridSize
    return vector3(
        math.floor(pos.x / gridSize) * gridSize,
        math.floor(pos.y / gridSize) * gridSize,
        pos.z
    )
end

-- Export für andere Scripts
exports('openMapper', createMapperMenu)
exports('closeMapper', closeMapper)
exports('isMapperOpen', function() return isMapperOpen end)
exports('activateGizmoForPlacedObject', activateGizmoForPlacedObject)
