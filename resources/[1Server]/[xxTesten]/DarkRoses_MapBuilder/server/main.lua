local function loadCustomPredefinedProps()
    local props = {}
    local count = 0
    
    for _, objectName in ipairs(Config.customPredefinedProps) do
        if objectName and objectName ~= "" then
            table.insert(props, {
                value = objectName,
                label = objectName
            })
            count = count + 1
        end
    end
    
    DebugPrint(string.format("^2[glitch-spawnobjects]^7 Loaded %d custom predefined objects", count))
    
    return props
end

local function removeDuplicates(propsList)
    local seen = {}
    local uniqueProps = {}
    
    for _, prop in ipairs(propsList) do
        if not seen[prop.value] then
            seen[prop.value] = true
            table.insert(uniqueProps, prop)
        end
    end
    
    return uniqueProps
end

local function fetchPredefinedProps()
    if not Config.enablePredefinedProps then
        return
    end

    local finalProps = {}
    local totalCount = 0
    
    if Config.propsSource == "custom" or Config.propsSource == "both" then
        local customProps = loadCustomPredefinedProps()
        for _, prop in ipairs(customProps) do
            table.insert(finalProps, prop)
            totalCount = totalCount + 1
        end
    end
    
    if Config.propsSource == "url" or Config.propsSource == "both" then
        if Config.predefinedPropsUrl and Config.predefinedPropsUrl ~= "" then
            PerformHttpRequest(Config.predefinedPropsUrl, function(statusCode, response, headers)
                if statusCode == 200 and response then
                    local urlProps = {}
                    local urlCount = 0
                    
                    for line in response:gmatch("[^\r\n]+") do
                        if line ~= "" and not line:match("^%s*;") and not line:match("^%s*%[") then
                            local objectName = line:match("^%s*(.-)%s*$")
                            if objectName and objectName ~= "" then
                                table.insert(urlProps, {
                                    value = objectName,
                                    label = objectName
                                })
                                urlCount = urlCount + 1
                            end
                        end
                    end
                    
                    for _, prop in ipairs(urlProps) do
                        table.insert(finalProps, prop)
                    end
                    
                    finalProps = removeDuplicates(finalProps)
                    local finalCount = #finalProps
                    
                    Config.predefinedProps = finalProps
                    
                    DebugPrint(string.format("^2[glitch-spawnobjects]^7 Successfully loaded %d objects from URL", urlCount))
                    DebugPrint(string.format("^2[glitch-spawnobjects]^7 Total loaded %d unique predefined objects (Source: %s)", finalCount, Config.propsSource))
                    if finalCount < (totalCount + urlCount) then
                        DebugPrint(string.format("^3[glitch-spawnobjects]^7 Removed %d duplicate objects", (totalCount + urlCount) - finalCount))
                    end
                else
                    DebugPrint(string.format("^1[glitch-spawnobjects]^7 Failed to fetch object list from URL (Status: %s)", statusCode))
                    Config.predefinedProps = finalProps
                    
                    DebugPrint(string.format("^2[glitch-spawnobjects]^7 Total loaded %d predefined objects (Source: custom only due to URL failure)", totalCount))
                end
            end, 'GET')
        else
            Config.predefinedProps = finalProps
            
            DebugPrint(string.format("^2[glitch-spawnobjects]^7 Total loaded %d predefined objects (Source: custom only - no URL configured)", totalCount))
        end
    else
        Config.predefinedProps = finalProps
        
        DebugPrint(string.format("^2[glitch-spawnobjects]^7 Total loaded %d predefined objects (Source: %s)", totalCount, Config.propsSource))
    end
end

CreateThread(function()
    Wait(1000)
    fetchPredefinedProps()
end)

lib.callback.register('glitch-spawnobjects:getPredefinedPropsCount', function(source)
    return #Config.predefinedProps
end)

lib.callback.register('glitch-spawnobjects:getPredefinedPropsChunk', function(source, startIndex, endIndex)
    if not Config.predefinedProps or #Config.predefinedProps == 0 then
        return {}
    end
    
    local chunk = {}
    local actualEnd = math.min(endIndex, #Config.predefinedProps)
    
    for i = startIndex, actualEnd do
        if Config.predefinedProps[i] then
            table.insert(chunk, Config.predefinedProps[i])
        end
    end
    
    DebugPrint(string.format("^2[glitch-spawnobjects]^7 Sending chunk %d-%d (%d props) to player %s", startIndex, actualEnd, #chunk, source))
    
    return chunk
end)

local function isAllowedAccess(src)
    if Config.permissionSystem == "everyone" then
        return true
    elseif Config.permissionSystem == "ace" then
        return IsPlayerAceAllowed(src, Config.acePermission)
    elseif Config.permissionSystem == "discord" then
        local ids = GetPlayerIdentifiers(src)
        for _, id in ipairs(ids) do
            if string.match(id, "discord:") then
                local discordId = string.gsub(id, "discord:", "")
                for _, role in ipairs(Config.allowedDiscordAccess) do
                    return true
                end
            end
        end
        return false
    elseif Config.permissionSystem == "steam" then
        for i = 0, GetNumPlayerIdentifiers(src) - 1 do
            local id = GetPlayerIdentifier(src, i)
            if string.sub(id, 1, 6) == "steam:" then
                for _, allowedId in ipairs(Config.allowedSteamIDs) do
                    if id == allowedId then
                        return true
                    end
                end
            end
        end
        return false
    elseif Config.permissionSystem == "license" then
        local identifiers = GetPlayerIdentifiers(src)
        for _, id in pairs(identifiers) do
            if string.match(id, "license:") then
                for _, allowedLicense in ipairs(Config.allowedLicenses) do
                    if id == allowedLicense then
                        return true
                    end
                end
            end
        end
        return false
    end
    
    return false
end

lib.callback.register('glitch-spawnobjects:checkPermission', function(source)
    local src = source
    return isAllowedAccess(src)
end)

lib.callback.register('glitch-spawnobjects:getPlayerIdentifier', function(source)
    local src = source
    for i = 0, GetNumPlayerIdentifiers(src) - 1 do
        local id = GetPlayerIdentifier(src, i)
        if string.sub(id, 1, 8) == "license:" then
            return id
        end
    end
    return "unknown"
end)

local function normalizeObjectData(objects)
    if not objects then return {} end
    
    local normalized = {}
    for _, obj in ipairs(objects) do
        -- Convert string numbers to actual numbers
        local normalizedObj = {
            id = obj.id,
            model = obj.model,
            posX = tonumber(obj.posX) or 0,
            posY = tonumber(obj.posY) or 0,
            posZ = tonumber(obj.posZ) or 0,
            rotX = tonumber(obj.rotX) or 0,
            rotY = tonumber(obj.rotY) or 0,
            rotZ = tonumber(obj.rotZ) or 0,
            identifier = obj.identifier,
            sceneType = obj.sceneType,
            expiryTime = obj.expiryTime and tonumber(obj.expiryTime) or nil,
            project_id = obj.project_id and tonumber(obj.project_id) or nil,
            created_at = obj.created_at,
            permission_type = obj.permission_type,
            permission_job = obj.permission_job,
            created_by_job = obj.created_by_job
        }
        
        -- Only add objects with valid coordinates
        if normalizedObj.posX ~= 0 or normalizedObj.posY ~= 0 or normalizedObj.posZ ~= 0 then
            table.insert(normalized, normalizedObj)
        else
            DebugPrint(string.format("^1[DEBUG Server] Skipping object with zero coordinates: ID=%s, Model=%s^0", obj.id, obj.model))
        end
    end
    
    return normalized
end

RegisterNetEvent('glitch-spawnobjects:requestSyncedObjects')
AddEventHandler('glitch-spawnobjects:requestSyncedObjects', function()
    local src = source
    local ignoreSceneTypes = Config.ignoreSceneType or {}
    local currentTime = os.time()

    if #ignoreSceneTypes > 0 then
        local placeholders = string.rep("?,", #ignoreSceneTypes):sub(1, -2)
        local queryParams = {}
        
        for i, sceneType in ipairs(ignoreSceneTypes) do
            queryParams[i] = sceneType
        end
        queryParams[#queryParams + 1] = currentTime

        MySQL.query('SELECT * FROM synced_objects WHERE (sceneType NOT IN (' .. placeholders .. ') OR sceneType IS NULL) AND (expiryTime IS NULL OR expiryTime > ?)', 
            queryParams, function(result)
            local normalizedResult = normalizeObjectData(result)
            DebugPrint(string.format("^2[DEBUG Server] Sending %d objects to client %s^0", #normalizedResult, src))
            TriggerClientEvent('glitch-spawnobjects:receiveSyncedObjects', src, normalizedResult)
        end)
    else
        MySQL.query('SELECT * FROM synced_objects WHERE (expiryTime IS NULL OR expiryTime > ?)', {currentTime}, function(result)
            local normalizedResult = normalizeObjectData(result)
            DebugPrint(string.format("^2[DEBUG Server] Sending %d objects to client %s^0", #normalizedResult, src))
            TriggerClientEvent('glitch-spawnobjects:receiveSyncedObjects', src, normalizedResult)
        end)
    end
end)

-- Callback to get all objects for ox_target registration
lib.callback.register('glitch-spawnobjects:getAllObjects', function(source)
    local currentTime = os.time()
    local ignoreSceneTypes = Config.ignoreSceneType or {}
    
    if #ignoreSceneTypes > 0 then
        local placeholders = string.rep("?,", #ignoreSceneTypes):sub(1, -2)
        local queryParams = {}
        
        for i, sceneType in ipairs(ignoreSceneTypes) do
            queryParams[i] = sceneType
        end
        queryParams[#queryParams + 1] = currentTime

        local result = MySQL.query.await('SELECT * FROM synced_objects WHERE (sceneType NOT IN (' .. placeholders .. ') OR sceneType IS NULL) AND (expiryTime IS NULL OR expiryTime > ?)', queryParams)
        return normalizeObjectData(result)
    else
        local result = MySQL.query.await('SELECT * FROM synced_objects WHERE (expiryTime IS NULL OR expiryTime > ?)', {currentTime})
        return normalizeObjectData(result)
    end
end)

local function createSyncedObject(src, model, data, sceneType, duration, projectId)
    DebugPrint(string.format("^3[DEBUG Server] createSyncedObject called: Model=%s, Data=%s, Scene=%s, Duration=%s, Project=%s^0",
        tostring(model), data and "exists" or "nil", tostring(sceneType), tostring(duration), tostring(projectId)))
    
    local licenseIdentifier = nil

    for i = 0, GetNumPlayerIdentifiers(src) - 1 do
        local id = GetPlayerIdentifier(src, i)
        if string.sub(id, 1, 8) == "license:" then
            licenseIdentifier = id
            break
        end
    end

    if isAllowedAccess(src) then
        if model and data and data.position and data.rotation then
            local posX, posY, posZ = data.position.x, data.position.y, data.position.z
            local rotX, rotY, rotZ = data.rotation.x, data.rotation.y, data.rotation.z
            local identifier = licenseIdentifier
            local sceneType = (sceneType and sceneType ~= "") and sceneType or nil
            local expiryTime = nil
            local project_id = (projectId and projectId > 0) and projectId or nil
            
            if duration and duration > 0 then
                expiryTime = os.time() + (duration * 60)
            end

            if sceneType then
                sceneType = string.lower(sceneType)
            end
            
            DebugPrint(string.format("^3[DEBUG Server] Inserting to DB: Model=%s, Pos=(%.2f, %.2f, %.2f), ProjectID=%s, SceneType=%s^0",
                model, posX, posY, posZ, tostring(project_id), tostring(sceneType)))

            MySQL.insert('INSERT INTO synced_objects (model, posX, posY, posZ, rotX, rotY, rotZ, identifier, sceneType, expiryTime, project_id) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)', {
                model, posX, posY, posZ, rotX, rotY, rotZ, identifier, sceneType, expiryTime, project_id
            }, function(insertId)
                if insertId then
                    DebugPrint(string.format("^2[DEBUG Server] Object inserted successfully! ID=%s^0", insertId))
                    
                    local newProp = {
                        id = insertId,
                        model = model,
                        sceneType = sceneType,
                        posX = posX,
                        posY = posY,
                        posZ = posZ,
                        rotX = rotX,
                        rotY = rotY,
                        rotZ = rotZ,
                        identifier = identifier,
                        expiryTime = expiryTime,
                        project_id = project_id
                    }
                    TriggerClientEvent("glitch-spawnobjects:addNewSyncedObject", -1, newProp)
                    
                    DebugPrint(string.format("^2[DEBUG Server] Sent object to all clients^0"))

                    local durationInfo = ""
                    if expiryTime then
                        local remainingTime = math.ceil((expiryTime - os.time()) / 60)
                        durationInfo = " | Duration: " .. (duration or 0) .. " minutes | Expires at: " .. os.date("%Y-%m-%d %H:%M:%S", expiryTime) .. " | Remaining: " .. remainingTime .. " minutes"
                    else
                        durationInfo = " | Duration: Permanent"
                    end
                    
                    local sceneInfo = sceneType and (" | Scene Type: " .. sceneType) or " | Scene Type: None"
                    
                    sendDiscordLog(src, "Synced Objects", "**OBJECT PLACED**\n" ..
                        "Player: " .. GetPlayerName(src) .. " [" .. licenseIdentifier .. "] (" .. src .. ")\n" ..
                        "Model: " .. model .. "\n" ..
                        "Position: (" .. posX .. ", " .. posY .. ", " .. posZ .. ")\n" ..
                        "Rotation: (" .. rotX .. ", " .. rotY .. ", " .. rotZ .. ")\n" ..
                        "Object ID: " .. insertId .. sceneInfo .. durationInfo)
                else
                    DebugPrint(string.format("^1[DEBUG Server] Failed to insert object into database!^0"))
                    TriggerClientEvent('ox_lib:notify', src, {title = '', description = "An error occurred while creating a synced object!", type = "error", duration = 5000})
                end
            end)
        else
            DebugPrint(string.format("^1[DEBUG Server] Invalid data received! Model=%s, Data=%s^0", 
                tostring(model), data and (data.position and "has pos" or "no pos") or "nil"))
            TriggerClientEvent('ox_lib:notify', src, {title = '', description = "Invalid data received.", type = "error", duration = 5000})
        end
    else
        DebugPrint(string.format("^1[DEBUG Server] Player %s has no access!^0", src))
    end
end

RegisterNetEvent("glitch-spawnobjects:createNewSyncedObject", function(model, data, sceneType, duration, projectId)
    local src = source
    createSyncedObject(src, model, data, sceneType, duration, projectId)
end)

-- Event for creating item-based objects with permissions
RegisterNetEvent("glitch-spawnobjects:createItemObject", function(model, data, sceneType, duration, projectId, permissionType, permissionJob, createdByJob, itemName)
    local src = source
    
    DebugPrint(string.format("^3[DEBUG Server] createItemObject called: Model=%s, Permission=%s, Job=%s^0",
        tostring(model), tostring(permissionType), tostring(permissionJob)))
    
    local licenseIdentifier = nil
    for i = 0, GetNumPlayerIdentifiers(src) - 1 do
        local id = GetPlayerIdentifier(src, i)
        if string.sub(id, 1, 8) == "license:" then
            licenseIdentifier = id
            break
        end
    end

    if model and data and data.position and data.rotation then
        local posX, posY, posZ = data.position.x, data.position.y, data.position.z
        local rotX, rotY, rotZ = data.rotation.x, data.rotation.y, data.rotation.z
        local identifier = licenseIdentifier
        local sceneType = (sceneType and sceneType ~= "") and sceneType or nil
        local expiryTime = nil
        local project_id = (projectId and projectId > 0) and projectId or nil
        
        if duration and duration > 0 then
            expiryTime = os.time() + (duration * 60)
        end

        if sceneType then
            sceneType = string.lower(sceneType)
        end
        
        DebugPrint(string.format("^3[DEBUG Server] Inserting item object to DB: Model=%s, PermType=%s, PermJob=%s^0",
            model, tostring(permissionType), tostring(permissionJob)))

        MySQL.insert('INSERT INTO synced_objects (model, posX, posY, posZ, rotX, rotY, rotZ, identifier, sceneType, expiryTime, project_id, permission_type, permission_job, created_by_job) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)', {
            model, posX, posY, posZ, rotX, rotY, rotZ, identifier, sceneType, expiryTime, project_id, permissionType, permissionJob, createdByJob
        }, function(insertId)
            if insertId then
                DebugPrint(string.format("^2[DEBUG Server] Item object inserted successfully! ID=%s^0", insertId))
                
                local newProp = {
                    id = insertId,
                    model = model,
                    sceneType = sceneType,
                    posX = posX,
                    posY = posY,
                    posZ = posZ,
                    rotX = rotX,
                    rotY = rotY,
                    rotZ = rotZ,
                    identifier = identifier,
                    expiryTime = expiryTime,
                    project_id = project_id,
                    permission_type = permissionType,
                    permission_job = permissionJob,
                    created_by_job = createdByJob
                }
                TriggerClientEvent("glitch-spawnobjects:addNewSyncedObject", -1, newProp)
                
                local permissionInfo = " | Permission: " .. (permissionType or "none")
                if permissionType == "job" then
                    permissionInfo = permissionInfo .. " (" .. (permissionJob or "unknown") .. ")"
                end
                
                sendDiscordLog(src, "Synced Objects", "**ITEM OBJECT PLACED**\n" ..
                    "Player: " .. GetPlayerName(src) .. " [" .. licenseIdentifier .. "] (" .. src .. ")\n" ..
                    "Item: " .. (itemName or "unknown") .. "\n" ..
                    "Model: " .. model .. "\n" ..
                    "Position: (" .. posX .. ", " .. posY .. ", " .. posZ .. ")\n" ..
                    "Rotation: (" .. rotX .. ", " .. rotY .. ", " .. rotZ .. ")\n" ..
                    "Object ID: " .. insertId .. permissionInfo)
            else
                DebugPrint(string.format("^1[DEBUG Server] Failed to insert item object into database!^0"))
                TriggerClientEvent('ox_lib:notify', src, {title = '', description = "An error occurred while creating the object!", type = "error", duration = 5000})
            end
        end)
    else
        DebugPrint(string.format("^1[DEBUG Server] Invalid data received! Model=%s, Data=%s^0", 
            tostring(model), data and (data.position and "has pos" or "no pos") or "nil"))
        TriggerClientEvent('ox_lib:notify', src, {title = '', description = "Invalid data received.", type = "error", duration = 5000})
    end
end)

-- Helper function to check if player can edit object
local function canEditObject(src, object)
    -- Admin override
    if isAllowedAccess(src) then
        return true
    end
    
    if not object.permission_type then
        return true -- Legacy objects
    end
    
    local playerIdentifier = nil
    for i = 0, GetNumPlayerIdentifiers(src) - 1 do
        local id = GetPlayerIdentifier(src, i)
        if string.sub(id, 1, 8) == "license:" then
            playerIdentifier = id
            break
        end
    end
    
    if object.permission_type == 'everyone' then
        return true
    end
    
    if object.permission_type == 'none' then
        -- Nur Ersteller darf bearbeiten
        return playerIdentifier == object.identifier
    end
    
    if object.permission_type == 'job' then
        -- Prüfe Job (würde Framework-spezifische Logik benötigen)
        -- Für jetzt: Admin oder Ersteller
        return playerIdentifier == object.identifier
    end
    
    return false
end

-- Event for updating object permissions
RegisterNetEvent('glitch-spawnobjects:updateObjectPermission', function(objectId, permissionType, permissionJob)
    local src = source
    
    if not objectId then return end
    
    -- Zuerst Objekt laden um Berechtigung zu prüfen
    MySQL.query('SELECT * FROM synced_objects WHERE id = ?', {objectId}, function(result)
        if not result or #result == 0 then
            TriggerClientEvent('ox_lib:notify', src, {
                title = '', 
                description = 'Objekt nicht gefunden!', 
                type = 'error', 
                duration = 3000
            })
            return
        end
        
        local object = result[1]
        
        -- Berechtigung prüfen
        if not canEditObject(src, object) then
            TriggerClientEvent('ox_lib:notify', src, {
                title = '', 
                description = 'Du hast keine Berechtigung, dieses Objekt zu bearbeiten!', 
                type = 'error', 
                duration = 3000
            })
            return
        end
        
        -- Berechtigung aktualisieren
        MySQL.update('UPDATE synced_objects SET permission_type = ?, permission_job = ? WHERE id = ?', 
            {permissionType, permissionJob, objectId}, 
            function(rows)
                if rows and rows > 0 then
                    TriggerClientEvent('ox_lib:notify', src, {
                        title = '', 
                        description = 'Berechtigung aktualisiert!', 
                        type = 'success', 
                        duration = 3000
                    })
                    
                    -- Broadcast update to all clients
                    TriggerClientEvent('glitch-spawnobjects:updateObjectPermissionClient', -1, objectId, permissionType, permissionJob)
                else
                    TriggerClientEvent('ox_lib:notify', src, {
                        title = '', 
                        description = 'Fehler beim Aktualisieren der Berechtigung!', 
                        type = 'error', 
                        duration = 4000
                    })
                end
            end
        )
    end)
end)

local function updateSyncedObject(src, model, data, objectID)
    local licenseIdentifier = nil

    for i = 0, GetNumPlayerIdentifiers(src) - 1 do
        local id = GetPlayerIdentifier(src, i)
        if string.sub(id, 1, 8) == "license:" then
            licenseIdentifier = id
            break
        end
    end

    -- Zuerst Objekt laden für Berechtigungsprüfung
    MySQL.query('SELECT * FROM synced_objects WHERE id = ? AND model = ?', {objectID, model}, function(result)
        if not result or #result == 0 then
            TriggerClientEvent('ox_lib:notify', src, {title = '', description = "Objekt nicht gefunden!", type = "error", duration = 3000})
            return
        end
        
        local object = result[1]
        
        -- Berechtigung prüfen (Admin oder Berechtigungsprüfung)
        if not isAllowedAccess(src) and not canEditObject(src, object) then
            TriggerClientEvent('ox_lib:notify', src, {
                title = '', 
                description = 'Du hast keine Berechtigung, dieses Objekt zu verschieben!', 
                type = 'error', 
                duration = 3000
            })
            return
        end

        if model and data and data.position and data.rotation then
            local posX, posY, posZ = data.position.x, data.position.y, data.position.z
            local rotX, rotY, rotZ = data.rotation.x, data.rotation.y, data.rotation.z
            local identifier = licenseIdentifier

            MySQL.update('UPDATE synced_objects SET posX = ?, posY = ?, posZ = ?, rotX = ?, rotY = ?, rotZ = ?, identifier = ? WHERE id = ? AND model = ?', {
                posX, posY, posZ, rotX, rotY, rotZ, identifier, objectID, model
            }, function(rowsAffected)
                if rowsAffected > 0 then
                    local updatedProp = {
                        id = objectID,
                        model = model,
                        posX = posX,
                        posY = posY,
                        posZ = posZ,
                        rotX = rotX,
                        rotY = rotY,
                        rotZ = rotZ,
                        identifier = identifier
                    }
                    TriggerClientEvent("glitch-spawnobjects:addNewSyncedObject", -1, updatedProp)

                    sendDiscordLog(src, "Synced Objects", "**OBJECT UPDATED**\n" ..
                        "Player: " .. GetPlayerName(src) .. " [" .. licenseIdentifier .. "] (" .. src .. ")\n" ..
                        "Model: " .. model .. "\n" ..
                        "New Position: (" .. posX .. ", " .. posY .. ", " .. posZ .. ")\n" ..
                        "New Rotation: (" .. rotX .. ", " .. rotY .. ", " .. rotZ .. ")\n" ..
                        "Object ID: " .. objectID)
                else
                    TriggerClientEvent('ox_lib:notify', src, {title = '', description = "An error occurred while updating the synced object!", type = "error", duration = 5000})
                end
            end)
        else
            TriggerClientEvent('ox_lib:notify', src, {title = '', description = "Invalid data received.", type = "error", duration = 5000})
        end
    end)
end

RegisterNetEvent("glitch-spawnobjects:updateSyncedObject", function(model, data, objectID)
    local src = source
    updateSyncedObject(src, model, data, objectID)
end)

local function deleteSyncedObject(src, id)
    local licenseIdentifier = nil

    for i = 0, GetNumPlayerIdentifiers(src) - 1 do
        local identifier = GetPlayerIdentifier(src, i)
        if string.sub(identifier, 1, 8) == "license:" then
            licenseIdentifier = identifier
            break
        end
    end

    if id then
        MySQL.query("SELECT * FROM synced_objects WHERE `id` = ?", {id}, function(result)
            if result[1] then
                local object = result[1]
                
                -- Berechtigung prüfen (Admin oder Berechtigungsprüfung)
                if not isAllowedAccess(src) and not canEditObject(src, object) then
                    TriggerClientEvent('ox_lib:notify', src, {
                        title = '', 
                        description = 'Du hast keine Berechtigung, dieses Objekt zu löschen!', 
                        type = 'error', 
                        duration = 3000
                    })
                    return
                end
                    local model = object.model
                    local posX, posY, posZ = object.posX, object.posY, object.posZ

                    MySQL.query("DELETE FROM synced_objects WHERE `id` = ?", {id}, function(deleteResult)
                        if deleteResult then
                            TriggerClientEvent("glitch-spawnobjects:receiveDeletedSyncedObject", -1, id)
                            TriggerClientEvent('ox_lib:notify', src, {title = '', description = "The synced object ("..model..") was successfully removed.", type = "success", duration = 5000})

                            local expiryInfo = ""
                            if object.expiryTime then
                                expiryInfo = "\nExpiry Time: " .. os.date("%Y-%m-%d %H:%M:%S", object.expiryTime)
                            else
                                expiryInfo = "\nDuration: Permanent"
                            end
                            
                            local sceneInfo = object.sceneType and ("\nScene Type: " .. object.sceneType) or "\nScene Type: None"
                            
                            sendDiscordLog(src, "Synced Objects", "**OBJECT DELETED**\n" ..
                                "Player: " .. GetPlayerName(src) .. " [" .. licenseIdentifier .. "] (" .. src .. ")\n" ..
                                "Model: " .. model .. "\n" ..
                                "Position: (" .. posX .. ", " .. posY .. ", " .. posZ .. ")\n" ..
                                "Object ID: " .. id .. sceneInfo .. expiryInfo)
                        else
                            TriggerClientEvent('ox_lib:notify', src, {title = '', description = "Error occured while deleting the synced object ("..model..")", type = "error", duration = 5000})
                        end
                    end)
            else
                TriggerClientEvent('ox_lib:notify', src, {title = '', description = "Error occured while deleting the synced object.", type = "error", duration = 5000})
            end
        end)
    end
end

RegisterServerEvent("glitch-spawnobjects:deleteSyncedObject")
AddEventHandler("glitch-spawnobjects:deleteSyncedObject", function(id)
    local src = source
    deleteSyncedObject(src, id)
end)

CreateThread(function()
    while true do
        Wait(60000)
        
        local currentTime = os.time()
        
        MySQL.query('SELECT id, model, posX, posY, posZ, identifier, sceneType, expiryTime FROM synced_objects WHERE expiryTime IS NOT NULL AND expiryTime <= ?', {currentTime}, function(expiredObjects)
            if expiredObjects and #expiredObjects > 0 then
                local expiredIds = {}
                local logDetails = {}
                
                for _, obj in ipairs(expiredObjects) do
                    table.insert(expiredIds, obj.id)
                    table.insert(logDetails, string.format("ID: %s | Model: %s | Pos: (%.2f, %.2f, %.2f) | Creator: %s | Scene: %s | Expired: %s", 
                        obj.id, obj.model, obj.posX, obj.posY, obj.posZ, 
                        obj.identifier or "Unknown", obj.sceneType or "None", 
                        os.date("%Y-%m-%d %H:%M:%S", obj.expiryTime)))
                end
                
                local placeholders = string.rep("?,", #expiredIds):sub(1, -2)
                MySQL.query('DELETE FROM synced_objects WHERE id IN (' .. placeholders .. ')', expiredIds, function(deleteResult)
                    if deleteResult then
                        for _, objId in ipairs(expiredIds) do
                            TriggerClientEvent("glitch-spawnobjects:receiveDeletedSyncedObject", -1, objId)
                        end
                        
                        DebugPrint(string.format("^3[Glitch Spawn Objects] Cleaned up %d expired objects:^0", #expiredIds))
                        for _, detail in ipairs(logDetails) do
                            DebugPrint("^3  " .. detail .. "^0")
                        end
                        
                        if #expiredIds > 0 then
                            local discordMessage = "**AUTOMATIC CLEANUP**\n" ..
                                "Removed " .. #expiredIds .. " expired objects:\n```\n"
                            for _, detail in ipairs(logDetails) do
                                discordMessage = discordMessage .. detail .. "\n"
                            end
                            discordMessage = discordMessage .. "```"
                            sendDiscordLog(nil, "Synced Objects", discordMessage)
                        end
                    end
                end)
            end
        end)
    end
end)

exports('createObject', function(src, model, data, sceneType, duration, projectId)
    return createSyncedObject(src, model, data, sceneType, duration, projectId)
end)

exports('updateObject', function(src, model, data, objectID)
    return updateSyncedObject(src, model, data, objectID)
end)

exports('deleteObject', function(src, id)
    return deleteSyncedObject(src, id)
end)

-- Assign or move an existing object to a project
RegisterNetEvent('glitch-spawnobjects:setObjectProject', function(objectId, projectId)
	local src = source
	if not isAllowedAccess(src) then return end

	if not objectId then return end

	-- Normalize projectId: 0 => NULL
	local newProjectId = tonumber(projectId)
	if newProjectId == 0 then
		MySQL.update('UPDATE synced_objects SET project_id = NULL WHERE id = ?', { objectId }, function(rows)
			if rows and rows > 0 then
				TriggerClientEvent('glitch-spawnobjects:updateObjectProject', -1, objectId, 0)
			else
				TriggerClientEvent('ox_lib:notify', src, { title = '', description = 'Projektzuweisung fehlgeschlagen.', type = 'error', duration = 4000 })
			end
		end)
	else
		MySQL.update('UPDATE synced_objects SET project_id = ? WHERE id = ?', { newProjectId, objectId }, function(rows)
			if rows and rows > 0 then
				TriggerClientEvent('glitch-spawnobjects:updateObjectProject', -1, objectId, newProjectId)
			else
				TriggerClientEvent('ox_lib:notify', src, { title = '', description = 'Projektzuweisung fehlgeschlagen.', type = 'error', duration = 4000 })
			end
		end)
	end
end)