local isMapperActive = false
local currentItem = nil
local currentProps = {}
local placedObjects = {}
local selectedObject = nil
local selectedPermission = 'private'
local playerJob = nil
local playerIdentifier = nil

-- Live-Mapping: Objekte werden direkt für alle Spieler synchronisiert
local liveObjects = {}

-- NativeUI basiert - keine UI Referenzen nötig

-- Event Handlers
RegisterNetEvent('mapbuilder:openMapper')
AddEventHandler('mapbuilder:openMapper', function(itemName)
    local item = Config.Items[itemName]
    if not item then
        TriggerEvent('chat:addMessage', {
            color = {255, 0, 0},
            multiline = true,
            args = {"MapBuilder", "Ungültiges Item: " .. itemName}
        })
        return
    end
    
    -- NativeUI Mapper öffnen
    exports['DarkRoses_MapBuilder']:openMapper(item)
end)

RegisterNetEvent('mapbuilder:closeMapper')
AddEventHandler('mapbuilder:closeMapper', function()
    exports['DarkRoses_MapBuilder']:closeMapper()
end)

RegisterNetEvent('mapbuilder:placeObject')
AddEventHandler('mapbuilder:placeObject', function(propName, coords, rotation, scale, permission, ownerId, ownerJob)
    placeObject(propName, coords, rotation, scale, permission, ownerId, ownerJob)
end)

-- Live-Mapping: Objekte für alle Spieler synchronisieren
RegisterNetEvent('mapbuilder:syncObject')
AddEventHandler('mapbuilder:syncObject', function(objectData)
    syncObject(objectData)
end)

RegisterNetEvent('mapbuilder:removeSyncObject')
AddEventHandler('mapbuilder:removeSyncObject', function(objectId)
    removeSyncObject(objectId)
end)

RegisterNetEvent('mapbuilder:selectPermission')
AddEventHandler('mapbuilder:selectPermission', function(permission)
    selectedPermission = permission
end)

RegisterNetEvent('mapbuilder:removeObject')
AddEventHandler('mapbuilder:removeObject', function(objectId)
    removeObject(objectId)
end)

-- Gizmo macht alles selbst - keine Objektaktualisierung nötig

-- Hauptfunktionen (jetzt über NativeUI)

function mapperThread()
    while isMapperActive do
        local playerPed = PlayerPedId()
        local coords = GetEntityCoords(playerPed)
        
        -- Raycast für Boden
        local hit, pos, entity = RayCastGamePlayCamera(Config.Mapper.maxDistance)
        
        if hit then
            -- Grid Snap
            if Config.Mapper.enableSnap then
                pos = snapToGrid(pos)
            end
            
            -- Preview anzeigen
            if currentItem and currentItem.type == 'single' then
                showPreview(currentItem.prop, pos)
            end
        end
        
        -- Controls
        if IsControlJustPressed(0, 1) then -- ESC
            closeMapper()
        elseif IsControlJustPressed(0, 24) then -- Left Click
            if hit and currentItem then
                if currentItem.type == 'single' then
                    placeObject(currentItem.prop, pos, vector3(0.0, 0.0, 0.0), vector3(1.0, 1.0, 1.0), selectedPermission, playerIdentifier, playerJob)
                elseif currentItem.type == 'group' and selectedProp then
                    placeObject(selectedProp, pos, vector3(0.0, 0.0, 0.0), vector3(1.0, 1.0, 1.0), selectedPermission, playerIdentifier, playerJob)
                end
            end
        elseif IsControlJustPressed(0, 25) then -- Right Click
            if selectedObject then
                removeObject(selectedObject)
            end
        end
        
        Wait(0)
    end
end

function placeObject(propName, coords, rotation, scale, permission, ownerId, ownerJob)
    local model = GetHashKey(propName)
    
    RequestModel(model)
    while not HasModelLoaded(model) do
        Wait(1)
    end
    
    local object = CreateObject(model, coords.x, coords.y, coords.z, true, true, true)
    SetEntityRotation(object, rotation.x, rotation.y, rotation.z, 2, true)
    SetEntityScale(object, scale.x, scale.y, scale.z, true)
    
    local objectId = #placedObjects + 1
    local objectData = {
        id = objectId,
        object = object,
        prop = propName,
        coords = coords,
        rotation = rotation,
        scale = scale,
        permission = permission or selectedPermission,
        ownerId = ownerId or playerIdentifier or 'unknown',
        ownerJob = ownerJob or playerJob or 'unemployed',
        placedBy = GetPlayerName(PlayerId())
    }
    
    placedObjects[objectId] = objectData
    
    -- Objekt für alle Spieler synchronisieren
    TriggerServerEvent('mapbuilder:syncObjectToAll', objectData)
    
    -- Object Gizmo für das neue Objekt aktivieren
    if GetResourceState('object_gizmo') == 'started' then
        -- Aktiviere Gizmo - das Gizmo macht alles selbst
        if exports['DarkRoses_MapBuilder']:activateGizmoForObject(object) then
            selectedObject = objectId
        end
    end
    
    SetModelAsNoLongerNeeded(model)
    
    local permissionText = Config.Permissions[permission or selectedPermission].name
    TriggerEvent('chat:addMessage', {
        color = {0, 255, 0},
        multiline = true,
        args = {"MapBuilder", "Objekt platziert: " .. propName .. " (" .. permissionText .. ")"}
    })
end

function removeObject(objectId)
    if placedObjects[objectId] then
        local objectData = placedObjects[objectId]
        
        -- Berechtigung prüfen
        if not canRemoveObject(objectData) then
            local permissionText = Config.Permissions[objectData.permission].name
            TriggerEvent('chat:addMessage', {
                color = {255, 0, 0},
                multiline = true,
                args = {"MapBuilder", "Du hast keine Berechtigung, dieses Objekt zu entfernen! (" .. permissionText .. ")"}
            })
            return
        end
        
        -- Objekt für alle Spieler entfernen
        TriggerServerEvent('mapbuilder:removeObjectFromAll', objectId)
        
        DeleteObject(objectData.object)
        placedObjects[objectId] = nil
        
        if selectedObject == objectId then
            selectedObject = nil
        end
        
        TriggerEvent('chat:addMessage', {
            color = {255, 255, 0},
            multiline = true,
            args = {"MapBuilder", "Objekt entfernt"}
        })
    end
end

-- Berechtigung für Objekt-Entfernung prüfen
function canRemoveObject(objectData)
    if not objectData then return false end
    
    local currentPlayerId = playerIdentifier or 'unknown'
    local currentPlayerJob = playerJob or 'unemployed'
    
    if objectData.permission == 'private' then
        -- Nur der Ersteller kann es entfernen
        return objectData.ownerId == currentPlayerId
    elseif objectData.permission == 'job' then
        -- Alle mit dem gleichen Job können es entfernen
        return objectData.ownerJob == currentPlayerJob
    elseif objectData.permission == 'public' then
        -- Alle können es entfernen
        return true
    end
    
    return false
end

-- Live-Mapping Sync-Funktionen
function syncObject(objectData)
    if not objectData then return end
    
    local model = GetHashKey(objectData.prop)
    RequestModel(model)
    while not HasModelLoaded(model) do
        Wait(1)
    end
    
    local object = CreateObject(model, objectData.coords.x, objectData.coords.y, objectData.coords.z, true, true, true)
    SetEntityRotation(object, objectData.rotation.x, objectData.rotation.y, objectData.rotation.z, 2, true)
    SetEntityScale(object, objectData.scale.x, objectData.scale.y, objectData.scale.z, true)
    
    liveObjects[objectData.id] = {
        object = object,
        data = objectData
    }
    
    SetModelAsNoLongerNeeded(model)
    print('[MapBuilder] Objekt synchronisiert: ' .. objectData.prop)
end

function removeSyncObject(objectId)
    if liveObjects[objectId] then
        DeleteObject(liveObjects[objectId].object)
        liveObjects[objectId] = nil
        print('[MapBuilder] Objekt entfernt: ' .. objectId)
    end
end

function showPreview(propName, coords)
    -- Preview Logik hier implementieren
    -- Für jetzt nur ein Marker
    DrawMarker(1, coords.x, coords.y, coords.z - 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 2.0, 2.0, 0.5, 0, 255, 0, 100, false, true, 2, false, nil, nil, false)
end

function snapToGrid(pos)
    local gridSize = Config.Mapper.gridSize
    return vector3(
        math.floor(pos.x / gridSize) * gridSize,
        math.floor(pos.y / gridSize) * gridSize,
        pos.z
    )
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

-- NativeUI basiert - keine NUI Callbacks nötig

-- Commands
RegisterCommand('mapper', function(source, args)
    if args[1] then
        TriggerEvent('mapbuilder:openMapper', args[1])
    else
        TriggerEvent('chat:addMessage', {
            color = {255, 255, 0},
            multiline = true,
            args = {"MapBuilder", "Verwendung: /mapper [itemname]"}
        })
    end
end)

-- Command um Gizmo für bereits platzierte Objekte zu aktivieren
RegisterCommand('gizmo', function(source, args)
    if args[1] then
        local objectId = tonumber(args[1])
        if objectId then
            exports['DarkRoses_MapBuilder']:activateGizmoForPlacedObject(objectId)
        else
            TriggerEvent('chat:addMessage', {
                color = {255, 0, 0},
                multiline = true,
                args = {"MapBuilder", "Ungültige Objekt-ID! Verwende: /gizmo [ID]"}
            })
        end
    else
        -- Zeige alle platzierte Objekte
        local objectList = {}
        for id, data in pairs(placedObjects) do
            table.insert(objectList, id .. "=" .. data.prop)
        end
        
        if #objectList > 0 then
            TriggerEvent('chat:addMessage', {
                color = {0, 255, 255},
                multiline = true,
                args = {"MapBuilder", "Platzierte Objekte: " .. table.concat(objectList, ", ")}
            })
        else
            TriggerEvent('chat:addMessage', {
                color = {255, 255, 0},
                multiline = true,
                args = {"MapBuilder", "Keine Objekte platziert! Verwende /mapper [item]"}
            })
        end
    end
end)

-- Item Use Commands (für manuelle Tests)
RegisterCommand('useitem', function(source, args)
    if args[1] then
        print('[MapBuilder] Manueller Item-Use: ' .. args[1])
        TriggerEvent('mapbuilder:openMapper', args[1])
    else
        TriggerEvent('chat:addMessage', {
            color = {255, 255, 0},
            multiline = true,
            args = {"MapBuilder", "Verwendung: /useitem [itemname]"}
        })
    end
end)

-- Test Command für alle verfügbaren Items
RegisterCommand('testitems', function()
    TriggerEvent('chat:addMessage', {
        color = {0, 255, 255},
        multiline = true,
        args = {"MapBuilder", "Verfügbare Items:"}
    })
    
    for itemName, itemData in pairs(Config.Items) do
        TriggerEvent('chat:addMessage', {
            color = {255, 255, 255},
            multiline = true,
            args = {"MapBuilder", "- " .. itemName .. " (" .. itemData.name .. ")"}
        })
    end
end)

-- Test Command für Item-Use
RegisterCommand('testitem', function(source, args)
    if args[1] then
        print('[MapBuilder] Test Item Use: ' .. args[1])
        TriggerEvent('mapbuilder:openMapper', args[1])
    else
        TriggerEvent('chat:addMessage', {
            color = {255, 255, 0},
            multiline = true,
            args = {"MapBuilder", "Verwendung: /testitem [itemname]"}
        })
    end
end)

-- Debug Command für Item-Use Events
RegisterCommand('debugitems', function()
    TriggerEvent('chat:addMessage', {
        color = {255, 255, 0},
        multiline = true,
        args = {"MapBuilder", "Debug-Modus aktiviert. Verwende ein Item im Inventar..."}
    })
    
    -- Temporärer Debug-Hook für alle Events
    local debugHook = function(eventName, ...)
        print('[MapBuilder DEBUG] Event: ' .. eventName .. ' Args: ' .. json.encode({...}))
    end
    
    -- Alle möglichen Events abfangen
    local events = {
        'esx:useItem',
        'esx_inventory:useItem', 
        'QBCore:Client:UseItem',
        'qb-inventory:client:useItem',
        'ox_inventory:useItem',
        'inventory:useItem',
        'inventory:client:useItem'
    }
    
    for _, eventName in ipairs(events) do
        AddEventHandler(eventName, function(...)
            debugHook(eventName, ...)
        end)
    end
end)

-- Item Use Events
RegisterNetEvent('mapbuilder:itemUsed')
AddEventHandler('mapbuilder:itemUsed', function(itemName)
    -- Mapper mit dem verwendeten Item öffnen
    print('[MapBuilder] Item Used Event: ' .. tostring(itemName))
    TriggerEvent('mapbuilder:openMapper', itemName)
end)

-- Item-Use System: Items werden direkt in ESX/QBCore als nutzbar konfiguriert
-- Keine Event-Abfangung nötig - die Items haben ihre eigenen use-Funktionen

-- Keybind
RegisterKeyMapping('mapper', 'Mapper öffnen', 'keyboard', Config.Mapper.key)

-- Spielerdaten initialisieren
CreateThread(function()
    -- Player Identifier vom Server abrufen
    TriggerServerEvent('mapbuilder:getPlayerData')
    
    -- Job-Daten über Item-Integration abrufen
    playerJob = exports['DarkRoses_MapBuilder']:getPlayerJob() or 'unemployed'
    
    -- Job-Update Events
    RegisterNetEvent('esx:setJob')
    AddEventHandler('esx:setJob', function(job)
        playerJob = job.name
    end)
    
    RegisterNetEvent('QBCore:Client:OnJobUpdate')
    AddEventHandler('QBCore:Client:OnJobUpdate', function(JobInfo)
        playerJob = JobInfo.name
    end)
end)

-- Player Data vom Server empfangen
RegisterNetEvent('mapbuilder:receivePlayerData')
AddEventHandler('mapbuilder:receivePlayerData', function(identifier)
    playerIdentifier = identifier
end)
