-- Server-seitige Logik für den MapBuilder (Live-Mapping)
local liveObjects = {}
local nextObjectId = 1

-- Spieler Job abrufen (verwendet die Item-Integration)
function getPlayerJob(source)
    return exports['DarkRoses_MapBuilder']:getPlayerJob(source)
end

-- Berechtigung für Objekt-Entfernung prüfen
function canPlayerRemoveObject(source, objectData)
    if not objectData then return false end
    
    local playerId = GetPlayerIdentifier(source, 0)
    local playerJob = getPlayerJob(source)
    
    if objectData.permission == 'private' then
        -- Nur der Ersteller kann es entfernen
        return objectData.ownerId == playerId
    elseif objectData.permission == 'job' then
        -- Alle mit dem gleichen Job können es entfernen
        return objectData.ownerJob == playerJob
    elseif objectData.permission == 'public' then
        -- Alle können es entfernen
        return true
    end
    
    return false
end

-- Map speichern
RegisterNetEvent('mapbuilder:saveMap')
AddEventHandler('mapbuilder:saveMap', function(mapName, objects)
    local source = source
    local playerIdentifier = GetPlayerIdentifier(source, 0)
    
    if not playerMaps[playerIdentifier] then
        playerMaps[playerIdentifier] = {}
    end
    
    local mapData = {
        name = mapName,
        objects = objects,
        timestamp = os.time(),
        player = playerIdentifier,
        playerJob = getPlayerJob(source)
    }
    
    playerMaps[playerIdentifier][mapName] = mapData
    
    -- In Datenbank speichern (hier könntest du MySQL verwenden)
    savedMaps[mapName] = mapData
    
    TriggerClientEvent('mapbuilder:showNotification', source, 'Map "' .. mapName .. '" gespeichert!', 'success')
    
    print(string.format('[MapBuilder] Map "%s" von Spieler %s gespeichert', mapName, playerIdentifier))
end)

-- Map laden
RegisterNetEvent('mapbuilder:loadMap')
AddEventHandler('mapbuilder:loadMap', function(mapName)
    local source = source
    local playerIdentifier = GetPlayerIdentifier(source, 0)
    
    local mapData = nil
    
    -- Erst in Spieler-Maps suchen
    if playerMaps[playerIdentifier] and playerMaps[playerIdentifier][mapName] then
        mapData = playerMaps[playerIdentifier][mapName]
    -- Dann in globalen Maps
    elseif savedMaps[mapName] then
        mapData = savedMaps[mapName]
    end
    
    if mapData then
        -- Alle Objekte der Map an den Client senden
        for objectId, objectData in pairs(mapData.objects) do
            TriggerClientEvent('mapbuilder:placeObject', source, objectData.prop, objectData.coords, objectData.rotation, objectData.scale, objectData.permission, objectData.ownerId, objectData.ownerJob)
        end
        
        TriggerClientEvent('mapbuilder:showNotification', source, 'Map "' .. mapName .. '" geladen!', 'success')
        print(string.format('[MapBuilder] Map "%s" für Spieler %s geladen', mapName, playerIdentifier))
    else
        TriggerClientEvent('mapbuilder:showNotification', source, 'Map "' .. mapName .. '" nicht gefunden!', 'error')
    end
end)

-- Verfügbare Maps abrufen
RegisterNetEvent('mapbuilder:getMaps')
AddEventHandler('mapbuilder:getMaps', function()
    local source = source
    local playerIdentifier = GetPlayerIdentifier(source, 0)
    
    local playerMapList = {}
    local globalMapList = {}
    
    -- Spieler-Maps
    if playerMaps[playerIdentifier] then
        for mapName, mapData in pairs(playerMaps[playerIdentifier]) do
            table.insert(playerMapList, {
                name = mapName,
                timestamp = mapData.timestamp,
                objectCount = #mapData.objects
            })
        end
    end
    
    -- Globale Maps
    for mapName, mapData in pairs(savedMaps) do
        table.insert(globalMapList, {
            name = mapName,
            timestamp = mapData.timestamp,
            objectCount = #mapData.objects,
            player = mapData.player
        })
    end
    
    TriggerClientEvent('mapbuilder:receiveMaps', source, {
        player = playerMapList,
        global = globalMapList
    })
end)

-- Map löschen
RegisterNetEvent('mapbuilder:deleteMap')
AddEventHandler('mapbuilder:deleteMap', function(mapName)
    local source = source
    local playerIdentifier = GetPlayerIdentifier(source, 0)
    
    if playerMaps[playerIdentifier] and playerMaps[playerIdentifier][mapName] then
        playerMaps[playerIdentifier][mapName] = nil
        TriggerClientEvent('mapbuilder:showNotification', source, 'Map "' .. mapName .. '" gelöscht!', 'success')
        print(string.format('[MapBuilder] Map "%s" von Spieler %s gelöscht', mapName, playerIdentifier))
    else
        TriggerClientEvent('mapbuilder:showNotification', source, 'Map "' .. mapName .. '" nicht gefunden!', 'error')
    end
end)

-- Map teilen (für andere Spieler verfügbar machen)
RegisterNetEvent('mapbuilder:shareMap')
AddEventHandler('mapbuilder:shareMap', function(mapName)
    local source = source
    local playerIdentifier = GetPlayerIdentifier(source, 0)
    
    if playerMaps[playerIdentifier] and playerMaps[playerIdentifier][mapName] then
        local mapData = playerMaps[playerIdentifier][mapName]
        savedMaps[mapName] = mapData
        
        TriggerClientEvent('mapbuilder:showNotification', source, 'Map "' .. mapName .. '" geteilt!', 'success')
        print(string.format('[MapBuilder] Map "%s" von Spieler %s geteilt', mapName, playerIdentifier))
    else
        TriggerClientEvent('mapbuilder:showNotification', source, 'Map "' .. mapName .. '" nicht gefunden!', 'error')
    end
end)

-- Item-Verbrauch beim Platzieren
RegisterNetEvent('mapbuilder:useItem')
AddEventHandler('mapbuilder:useItem', function(itemName)
    local source = source
    
    -- Hier könntest du dein Item-System integrieren
    -- z.B. ox_inventory, esx_inventory, qb-inventory, etc.
    
    -- Beispiel für ox_inventory:
    -- if exports.ox_inventory:RemoveItem(source, itemName, 1) then
    --     TriggerClientEvent('mapbuilder:itemUsed', source, itemName)
    -- else
    --     TriggerClientEvent('mapbuilder:showNotification', source, 'Du hast dieses Item nicht!', 'error')
    -- end
    
    -- Für jetzt einfach erlauben
    TriggerClientEvent('mapbuilder:itemUsed', source, itemName)
end)

-- Admin Commands
RegisterCommand('mapbuilder_admin', function(source, args)
    if source == 0 or IsPlayerAceAllowed(source, 'mapbuilder.admin') then
        if args[1] == 'list' then
            print('=== Gespeicherte Maps ===')
            for mapName, mapData in pairs(savedMaps) do
                print(string.format('%s - %d Objekte - Spieler: %s', mapName, #mapData.objects, mapData.player))
            end
        elseif args[1] == 'delete' and args[2] then
            savedMaps[args[2]] = nil
            print('Map "' .. args[2] .. '" gelöscht')
        end
    end
end, true)

-- Player Data an Client senden
RegisterNetEvent('mapbuilder:getPlayerData')
AddEventHandler('mapbuilder:getPlayerData', function()
    local source = source
    local playerIdentifier = GetPlayerIdentifier(source, 0)
    TriggerClientEvent('mapbuilder:receivePlayerData', source, playerIdentifier)
end)

-- Live-Mapping Events
RegisterNetEvent('mapbuilder:syncObjectToAll')
AddEventHandler('mapbuilder:syncObjectToAll', function(objectData)
    local source = source
    local objectId = objectData.id
    
    -- Objekt für alle Spieler synchronisieren
    TriggerClientEvent('mapbuilder:placeObject', -1, objectData.prop, objectData.coords, objectData.rotation, objectData.scale, objectData.permission, objectData.ownerId, objectData.ownerJob)
    
    print('[MapBuilder] Objekt ' .. objectId .. ' für alle Spieler synchronisiert')
end)

RegisterNetEvent('mapbuilder:removeObjectFromAll')
AddEventHandler('mapbuilder:removeObjectFromAll', function(objectId)
    local source = source
    
    -- Objekt für alle Spieler entfernen
    TriggerClientEvent('mapbuilder:removeObject', -1, objectId)
    
    print('[MapBuilder] Objekt ' .. objectId .. ' für alle Spieler entfernt')
end)

-- Event für Objektaktualisierung (vereinfacht - Gizmo macht alles selbst)
RegisterNetEvent('mapbuilder:updateObjectData')
AddEventHandler('mapbuilder:updateObjectData', function(objectId, objectData)
    local source = source
    print('[MapBuilder] Objekt ' .. objectId .. ' wurde vom Gizmo bearbeitet')
end)

-- Spieler verlässt Server - Maps bereinigen
AddEventHandler('playerDropped', function()
    local source = source
    local playerIdentifier = GetPlayerIdentifier(source, 0)
    
    if playerMaps[playerIdentifier] then
        playerMaps[playerIdentifier] = nil
    end
end)
