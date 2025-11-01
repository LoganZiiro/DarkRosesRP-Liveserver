lib.locale(Config.locale or 'en')
local objectList = {}
local clientPredefinedProps = {}
local propsLoaded = false
local propsLoading = false
local projectsCache = {}

local function loadPredefinedPropsInChunks()
    if propsLoaded or propsLoading then
        return true
    end
    
    propsLoading = true
    
    local totalCount = lib.callback.await('glitch-spawnobjects:getPredefinedPropsCount', false)
    
    if not totalCount or totalCount == 0 then
        propsLoading = false
        return false
    end
    
    DebugPrint(string.format("^2[DEBUG] Loading %d predefined props in chunks...^0", totalCount))
    
    local CHUNK_SIZE = Config.propsChunkSize or 1000
    clientPredefinedProps = {}
    
    for startIndex = 1, totalCount, CHUNK_SIZE do
        local endIndex = math.min(startIndex + CHUNK_SIZE - 1, totalCount)
        local chunk = lib.callback.await('glitch-spawnobjects:getPredefinedPropsChunk', false, startIndex, endIndex)
        
        if chunk and #chunk > 0 then
            for _, prop in ipairs(chunk) do
                table.insert(clientPredefinedProps, prop)
            end
            
            DebugPrint(string.format("^2[DEBUG] Loaded chunk %d-%d (%d props, total: %d)^0", 
                    startIndex, endIndex, #chunk, #clientPredefinedProps))
        end
        
        Wait(10)
    end
    
    propsLoaded = true
    propsLoading = false
    
    DebugPrint(string.format("^2[DEBUG] Finished loading %d predefined props^0", #clientPredefinedProps))
    
    return true
end

local function isAllowedAccess()
    local hasPermission = lib.callback.await('glitch-spawnobjects:checkPermission', false)
    return hasPermission
end

if Config.enablePredefinedProps and Config.preloadProps then
    CreateThread(function()
        Wait(5000)
        
        if not propsLoaded and isAllowedAccess() then
            DebugPrint("^2[DEBUG] Starting background preload of predefined props^0")
            loadPredefinedPropsInChunks()
        end
    end)
end

-- Helper function to check if object should be rendered
local function shouldRenderObject(object)
    -- Objects without project are always rendered
    if not object.project_id or object.project_id == 0 then
        return true
    end
    
    -- Check if project exists in cache and is enabled
    local project = projectsCache[object.project_id]
    if project then
        -- Handle different types for render_enabled (could be number, boolean, or string)
        local isEnabled = false
        if type(project.render_enabled) == "number" then
            isEnabled = project.render_enabled == 1
        elseif type(project.render_enabled) == "boolean" then
            isEnabled = project.render_enabled
        elseif type(project.render_enabled) == "string" then
            isEnabled = project.render_enabled == "1" or project.render_enabled == "true"
        end
        
        if Config.Debug and object.id then
            -- Only log occasionally to avoid spam
            if math.random(1, 100) == 1 then
                DebugPrint(string.format("^3[DEBUG Client] Object %s, Project %s, render_enabled: %s, shouldRender: %s^0", 
                    object.id, object.project_id, tostring(project.render_enabled), tostring(isEnabled)))
            end
        end
        
        return isEnabled
    end
    
    -- If project not in cache, default to true
    return true
end

-- Helper function to force remove all objects from a specific project
local function forceRemoveProjectObjects(projectId)
    local removedCount = 0
    
    for index, object in pairs(objectList) do
        if object.project_id == projectId and object.isRendered then
            if DoesEntityExist(object.object) then
                local objToRemove = object.object
                object.isRendered = false
                object.object = nil
                
                CreateThread(function()
                    removeObject(objToRemove)
                end)
                
                removedCount = removedCount + 1
                
                DebugPrint(string.format("^1[DEBUG Client] Force removed object: %s (ID: %s) from project %s^0", 
                        object.model, object.id or "Unknown", projectId))
            end
        end
    end
    
    DebugPrint(string.format("^2[DEBUG Client] Force removed %d objects from project %s^0", removedCount, projectId))
    
    return removedCount
end

CreateThread(function()
    while true do
        local playerCoords = GetEntityCoords(cache.ped)
        local tasks = {}
        local nearestDistance = math.huge

        for index, object in pairs(objectList) do
            if object.posX and object.posY and object.posZ then
                local objectCoords = vector3(object.posX, object.posY, object.posZ)
                local dist = #(playerCoords - objectCoords)
                if dist < nearestDistance then
                    nearestDistance = dist
                end
                
                -- Check if object should be rendered based on project settings
                local shouldRender = shouldRenderObject(object)
                
                if dist < Config.renderDistance and shouldRender then
                    if not object.isRendered then
                        table.insert(tasks, function()
                            RequestModel(object.model)
                            while not HasModelLoaded(object.model) do Wait(0) end

                            local obj = CreateObject(object.model, object.posX, object.posY, object.posZ, false, false, false)
                            SetEntityCoords(obj, object.posX, object.posY, object.posZ, false, false, false, false)
                            SetEntityRotation(obj, object.rotX, object.rotY, object.rotZ, 2, true)
                            SetEntityAlpha(obj, 0)
                            
                            -- Kollision einstellen (1 = an, 0 = aus)
                            local hasCollision = object.hasCollision == nil and true or (object.hasCollision == 1)
                            SetEntityCollision(obj, hasCollision, true)
                            
                            -- Freeze einstellen (1 = eingefroren, 0 = dynamisch)
                            local isFrozen = object.isFrozen == nil and true or (object.isFrozen == 1)
                            FreezeEntityPosition(obj, isFrozen)
                            
                            -- Debug: Zeige Spawn-Einstellungen
                            DebugPrint(string.format("^2[DEBUG Spawn] Object %s (ID: %s)^0", object.model, object.id or "Unknown"))
                            DebugPrint(string.format("^3  → hasCollision DB: %s (type: %s) → Bool: %s → SetEntityCollision(%s)^0",
                                tostring(object.hasCollision), type(object.hasCollision), tostring(hasCollision), tostring(hasCollision)))
                            DebugPrint(string.format("^3  → isFrozen DB: %s (type: %s) → Bool: %s → FreezeEntityPosition(%s)^0",
                                tostring(object.isFrozen), type(object.isFrozen), tostring(isFrozen), tostring(isFrozen)))

                            object.isRendered = true
                            object.object = obj

                            for i = 0, 255, 51 do
                                Wait(50)
                                SetEntityAlpha(obj, i, false)
                            end

                            SetModelAsNoLongerNeeded(object.model)

                            DebugPrint(string.format("^2[DEBUG] Rendered Object: %s (ID: %s) at %.2f, %.2f, %.2f^0", 
                                    object.model, object.id or "Unknown", object.posX, object.posY, object.posZ))
                        end)
                    end
                elseif object.isRendered and (dist >= Config.renderDistance or not shouldRender) then
                    if DoesEntityExist(object.object) then
                        local objToRemove = object.object
                        object.isRendered = false
                        object.object = nil
                        CreateThread(function()
                            removeObject(objToRemove)

                            DebugPrint(string.format("^1[DEBUG] Removed Object: %s (ID: %s) from %.2f, %.2f, %.2f^0", 
                                    object.model, object.id or "Unknown", object.posX, object.posY, object.posZ))
                        end)
                    end
                end
            end
        end

        local sleepMs = (Config.scanner and Config.scanner.farIntervalMs) or 5000
        local nearDist = (Config.scanner and Config.scanner.nearDistance) or 150.0
        local midDist = (Config.scanner and Config.scanner.midDistance) or 300.0
        local nearMs = (Config.scanner and Config.scanner.nearIntervalMs) or 1000
        local midMs = (Config.scanner and Config.scanner.midIntervalMs) or 2000

        if nearestDistance <= nearDist then
            sleepMs = nearMs
        elseif nearestDistance <= midDist then
            sleepMs = midMs
        end

        -- Rate limit: only spawn up to X objects per second (scaled by sleepMs)
        local maxPerSecond = (Config.renderRate and Config.renderRate.maxPerSecond) or 10
        local allowedThisCycle = math.max(1, math.floor(maxPerSecond * (sleepMs / 1000)))
        local spawned = 0

        for _, task in ipairs(tasks) do
            if spawned >= allowedThisCycle then break end
            CreateThread(task)
            spawned = spawned + 1
        end

        Wait(sleepMs)
    end
end)

local reportedInvalidModels = {}

AddEventHandler('onClientResourceStart', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        TriggerServerEvent('glitch-spawnobjects:requestSyncedObjects')
        
        -- Load projects cache
        CreateThread(function()
            Wait(1000)
            local projects = lib.callback.await('glitch-spawnobjects:getProjects', false)
            if projects then
                for _, project in ipairs(projects) do
                    projectsCache[project.id] = project
                end
                DebugPrint(string.format("^2[DEBUG] Initial projects cache loaded (%d projects)^0", #projects))
            end
        end)
        
        Wait(3000)
        TriggerEvent("chat:addSuggestion", "/"..Config.commands.mainMenu, "Open the MapBuilder main menu.")
    end
end)

RegisterNetEvent('glitch-spawnobjects:receiveSyncedObjects')
AddEventHandler('glitch-spawnobjects:receiveSyncedObjects', function(props)
    objectList = props
    
    -- Debug: Zeige empfangene Objekte mit ihren Einstellungen
    if Config.Debug and props and #props > 0 then
        DebugPrint(string.format("^2[DEBUG Client] Received %d objects from server^0", #props))
        -- Zeige ALLE Objekte die isFrozen=0 oder hasCollision=0 haben
        for i = 1, #props do
            local obj = props[i]
            if obj.hasCollision == 0 or obj.isFrozen == 0 then
                DebugPrint(string.format("^3[DEBUG Client Receive] Object %s (%s): hasCollision=%s (type: %s), isFrozen=%s (type: %s)^0", 
                    obj.id, obj.model, tostring(obj.hasCollision), type(obj.hasCollision), 
                    tostring(obj.isFrozen), type(obj.isFrozen)))
            end
        end
    end
end)

-- Event to refresh projects cache
RegisterNetEvent('glitch-spawnobjects:refreshProjects')
AddEventHandler('glitch-spawnobjects:refreshProjects', function()
    CreateThread(function()
        local projects = lib.callback.await('glitch-spawnobjects:getProjects', false)
        if projects then
            -- Store old cache to detect changes
            local oldCache = projectsCache
            projectsCache = {}
            
            for _, project in ipairs(projects) do
                projectsCache[project.id] = project
                
                -- Check if render status changed
                if oldCache[project.id] then
                    local oldEnabled = oldCache[project.id].render_enabled
                    local newEnabled = project.render_enabled
                    
                    -- Normalize values for comparison
                    local oldIsEnabled = (type(oldEnabled) == "number" and oldEnabled == 1) or 
                                        (type(oldEnabled) == "boolean" and oldEnabled) or
                                        (type(oldEnabled) == "string" and (oldEnabled == "1" or oldEnabled == "true"))
                    
                    local newIsEnabled = (type(newEnabled) == "number" and newEnabled == 1) or 
                                        (type(newEnabled) == "boolean" and newEnabled) or
                                        (type(newEnabled) == "string" and (newEnabled == "1" or newEnabled == "true"))
                    
                    -- If status changed from enabled to disabled, remove objects
                    if oldIsEnabled and not newIsEnabled then
                        DebugPrint(string.format("^3[DEBUG Client] Project %s disabled, removing objects^0", project.id))
                        forceRemoveProjectObjects(project.id)
                    end
                end
                
                DebugPrint(string.format("^3[DEBUG Client] Cache updated - Project ID: %s, Name: %s, render_enabled: %s (type: %s)^0", 
                        project.id, project.name, tostring(project.render_enabled), type(project.render_enabled)))
            end
            
            DebugPrint(string.format("^2[DEBUG Client] Projects cache refreshed (%d projects)^0", #projects))
        end
    end)
end)

AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        for _, object in pairs(objectList) do
            if object.isRendered then
                removeObject(object.object)
            end
        end
    end
end)

RegisterNetEvent("glitch-spawnobjects:addNewSyncedObject", function(newProp)
    local updated = false

    for index, prop in ipairs(objectList) do
        if prop.id == newProp.id and prop.model == newProp.model then
            removeObject(prop.object)
            prop.posX = newProp.posX
            prop.posY = newProp.posY
            prop.posZ = newProp.posZ
            prop.rotX = newProp.rotX
            prop.rotY = newProp.rotY
            prop.rotZ = newProp.rotZ
            prop.identifier = newProp.identifier
            prop.isRendered = false
            updated = true
            break
        end
    end

    if not updated then
        table.insert(objectList, newProp)
    end
end)

RegisterNetEvent("glitch-spawnobjects:receiveDeletedSyncedObject", function(id)
    for _, object in pairs(objectList) do
        if id == object.id then
            removeObject(object.object)
            table.remove(objectList, _)
        end
    end
end)

-- Update only the project for an object (server broadcast)
RegisterNetEvent('glitch-spawnobjects:updateObjectProject', function(objectId, projectId)
	for _, object in ipairs(objectList) do
		if object.id == objectId then
			object.project_id = (projectId ~= 0) and projectId or nil
			break
		end
	end
end)

-- Update collision setting for an object
RegisterNetEvent('glitch-spawnobjects:updateObjectCollision', function(objectId, hasCollision)
	print(string.format("^3[DEBUG Client Update] Received updateObjectCollision: objectId=%s, hasCollision=%s (type: %s)^0", 
		tostring(objectId), tostring(hasCollision), type(hasCollision)))
	
	local updatedObject = nil
	for _, object in ipairs(objectList) do
		if object.id == objectId then
			print(string.format("^3[DEBUG Client Update] Old value: %s, New value: %s^0", 
				tostring(object.hasCollision), tostring(hasCollision)))
			
			object.hasCollision = hasCollision
			updatedObject = object
			
			-- Wenn das Objekt gerendert ist, Kollision sofort aktualisieren
			if object.isRendered and DoesEntityExist(object.object) then
				local hasCollisionBool = hasCollision == 1
				SetEntityCollision(object.object, hasCollisionBool, true)
				
				print(string.format("^2[DEBUG Client Update] Applied collision to rendered object: SetEntityCollision(%s)^0", 
					tostring(hasCollisionBool)))
			else
				print(string.format("^3[DEBUG Client Update] Object not rendered yet, will apply on spawn^0"))
			end
			break
		end
	end
	
	-- Menü aktualisieren falls es geöffnet ist
	if updatedObject then
		Wait(100)
		-- Versuche das Menü zu aktualisieren
		if lib.getOpenContextMenu() == 'syncedObject' then
			openSyncObject(updatedObject)
		end
	end
end)

-- Update freeze setting for an object
RegisterNetEvent('glitch-spawnobjects:updateObjectFreeze', function(objectId, isFrozen)
	print(string.format("^3[DEBUG Client Update] Received updateObjectFreeze: objectId=%s, isFrozen=%s (type: %s)^0", 
		tostring(objectId), tostring(isFrozen), type(isFrozen)))
	
	local updatedObject = nil
	for _, object in ipairs(objectList) do
		if object.id == objectId then
			print(string.format("^3[DEBUG Client Update] Old value: %s, New value: %s^0", 
				tostring(object.isFrozen), tostring(isFrozen)))
			
			object.isFrozen = isFrozen
			updatedObject = object
			
			-- Wenn das Objekt gerendert ist, Freeze sofort aktualisieren
			if object.isRendered and DoesEntityExist(object.object) then
				local isFrozenBool = isFrozen == 1
				FreezeEntityPosition(object.object, isFrozenBool)
				
				print(string.format("^2[DEBUG Client Update] Applied freeze to rendered object: FreezeEntityPosition(%s)^0", 
					tostring(isFrozenBool)))
			else
				print(string.format("^3[DEBUG Client Update] Object not rendered yet, will apply on spawn^0"))
			end
			break
		end
	end
	
	-- Menü aktualisieren falls es geöffnet ist
	if updatedObject then
		Wait(100)
		-- Versuche das Menü zu aktualisieren
		if lib.getOpenContextMenu() == 'syncedObject' then
			openSyncObject(updatedObject)
		end
	end
end)

function openSyncObject(object)
    local options = {}
    local closestObject = GetClosestObjectOfType(object.posX, object.posY, object.posZ, 3.0, object.model, false)
    local objectEntity = object.object or locale('unknown_entity')
    local sceneType = object.sceneType or locale('null')
    local hasCollisionText = (object.hasCollision == 1) and "Ja" or "Nein"
    local isFrozenText = (object.isFrozen == 1) and "Ja" or "Nein"
    
    -- Debug: Zeige Menü-Werte
    DebugPrint(string.format("^5[DEBUG Menu] Object ID %s: hasCollision=%s (type: %s) → Text: %s, isFrozen=%s (type: %s) → Text: %s^0",
        object.id, tostring(object.hasCollision), type(object.hasCollision), hasCollisionText,
        tostring(object.isFrozen), type(object.isFrozen), isFrozenText))

    if closestObject ~= 0 then
        SetEntityDrawOutline(closestObject, true)
    else
        lib.notify({title = "", description = locale('unable_locate_entity'), type = "error"})
    end

    table.insert(options, {title = locale('objectid'), description = object.id.." ("..objectEntity..")", icon = 'box', onSelect = function() copyInfomation(closestObject, object.id) end})
    table.insert(options, {title = locale('model'), description = object.model, icon = 'box', onSelect = function() copyInfomation(closestObject, object.model) end})
    table.insert(options, {title = locale('creator'), description = object.identifier, icon = 'box', onSelect = function() copyInfomation(closestObject, object.identifier) end})
    table.insert(options, {title = locale('scene_type'), description = sceneType, icon = 'box', onSelect = function() copyInfomation(closestObject, sceneType) end})
    table.insert(options, {title = locale('position'), description = object.posX..", "..object.posY..", "..object.posZ, icon = 'box', onSelect = function() copyInfomation(closestObject, object.posX..", "..object.posY..", "..object.posZ) end})
    table.insert(options, {title = locale('rotation_label'), description = object.rotX..", "..object.rotY..", "..object.rotZ, icon = 'box', onSelect = function() copyInfomation(closestObject, object.rotX..", "..object.rotY..", "..object.rotZ) end})
    table.insert(options, {title = 'Kollision', description = hasCollisionText, icon = 'circle-check', onSelect = function() copyInfomation(closestObject, hasCollisionText) end})
    table.insert(options, {title = 'Eingefroren', description = isFrozenText, icon = 'snowflake', onSelect = function() copyInfomation(closestObject, isFrozenText) end})
	table.insert(options, {title = locale('move_synced_object'), description = "", icon = 'up-down-left-right', onSelect = function() moveSyncedObject(object) end})
	
	-- Kollision umschalten
	table.insert(options, {
		title = 'Kollision umschalten',
		description = 'Kollision ' .. (object.hasCollision == 1 and 'deaktivieren' or 'aktivieren'),
		icon = object.hasCollision == 1 and 'shield-xmark' or 'shield-check',
		iconColor = object.hasCollision == 1 and 'red' or 'green',
		onSelect = function()
			SetEntityDrawOutline(closestObject, false)
			TriggerServerEvent('glitch-spawnobjects:toggleObjectCollision', object.id)
		end
	})
	
	-- Freeze umschalten
	table.insert(options, {
		title = 'Freeze umschalten',
		description = 'Objekt ' .. (object.isFrozen == 1 and 'auftauen (Physik)' or 'einfrieren (Statisch)'),
		icon = object.isFrozen == 1 and 'fire' or 'snowflake',
		iconColor = object.isFrozen == 1 and 'orange' or 'blue',
		onSelect = function()
			SetEntityDrawOutline(closestObject, false)
			TriggerServerEvent('glitch-spawnobjects:toggleObjectFreeze', object.id)
		end
	})
	-- Assign/move object to a project (disable outline immediately to avoid stuck highlight)
	table.insert(options, {title = locale('assign_to_project'), description = locale('select_project'), icon = 'folder', onSelect = function() assignSyncedObjectProject(object, closestObject) end})
    table.insert(options, {title = locale('delete_synced_object'), description = "", icon = 'fa-solid fa-times', onSelect = function() deleteSyncedObject(object.id) end})


    lib.registerContext({
        id = 'syncedObject',
        title = string.format(locale('synced_object_title'), object.model),
        menu = "syncedObjects",
        options = options,
        onExit = function()
            SetEntityDrawOutline(closestObject, false)
        end,
        onBack = function()
            SetEntityDrawOutline(closestObject, false)
        end,
    })
    lib.showContext('syncedObject')
end

function copyInfomation(closestObject, info)
    lib.notify({title = "", description = locale('copied_clipboard'), type = "success"})
    lib.setClipboard(info)
    SetEntityDrawOutline(closestObject, false)
end

function deleteSyncedObject(objectId)
    TriggerServerEvent("glitch-spawnobjects:deleteSyncedObject", objectId)
end

function assignSyncedObjectProject(object, closestObject)
	-- ensure outline is removed when opening dialog
	if closestObject and closestObject ~= 0 then
		SetEntityDrawOutline(closestObject, false)
	end
	-- Load projects
	local projects = lib.callback.await('glitch-spawnobjects:getProjects', false) or {}
	local projectOptions = {{ value = 0, label = locale('no_project') }}

	for _, project in ipairs(projects) do
		table.insert(projectOptions, { value = project.id, label = project.name })
	end

	local input = lib.inputDialog(locale('project_label'), {
		{ type = 'select', label = locale('project_label'), description = locale('select_project'), options = projectOptions, default = 0, icon = 'folder', searchable = true }
	})

	if not input then return end

	local selectedProjectId = tonumber(input[1]) or 0

	TriggerServerEvent('glitch-spawnobjects:setObjectProject', object.id, selectedProjectId)

	-- safety: ensure outline is not left enabled
	if closestObject and closestObject ~= 0 then
		SetEntityDrawOutline(closestObject, false)
	end
end

function moveSyncedObject(object)
    if object.isRendered then
        removeObject(object.object)

        local obj = CreateObject(GetHashKey(object.model), object.posX, object.posY, object.posZ, false, false, false)
        SetEntityCoords(obj, object.posX, object.posY, object.posZ, false, false, false, false)
        SetEntityRotation(obj, object.rotX, object.rotY, object.rotZ, 2, true)
        local data = useGizmo(obj)

        if data then
            removeObject(obj)
            TriggerServerEvent("glitch-spawnobjects:updateSyncedObject", object.model, data, object.id)
        end
    else
        lib.notify({title = "", description = locale('object_not_visible'), type = "error"})
    end
end

function isObjectRendered(posX, posY, posZ)
    for index, object in pairs(objectList) do
        if object.posX == posX and object.posY == posY and object.posZ == posZ then
            return object.isRendered or false
        end
    end
    return locale('unknown')
end

-- Forward declarations
local showProjectDetails

-- Function to open spawn object dialog
local function openSpawnObjectDialog()
    if not isAllowedAccess() then
        lib.notify({title = "", description = locale('invalid_permission'), type = "error", duration = 3000})
        return
    end
    
    local inputFields = {}
    
    -- Load projects
    local projects = lib.callback.await('glitch-spawnobjects:getProjects', false)
    local projectOptions = {{value = 0, label = locale('no_project')}}
    
    if projects then
        for _, project in ipairs(projects) do
            table.insert(projectOptions, {
                value = project.id,
                label = project.name .. " (" .. project.object_count .. " " .. locale('objects_count'):format(project.object_count) .. ")"
            })
        end
    end
    
    -- Project selection
    table.insert(inputFields, {
        type = 'select',
        label = locale('project_label'),
        description = locale('select_project'),
        options = projectOptions,
        default = 0,
        icon = 'folder',
        searchable = true
    })
    
    if Config.enablePredefinedProps then
        if not propsLoaded then
            lib.notify({title = "", description = "Loading predefined props, please wait...", type = "info", duration = 3000})
            
            local success = loadPredefinedPropsInChunks()
            
            if not success or #clientPredefinedProps == 0 then
                lib.notify({title = "", description = locale('props_not_loaded'), type = "warning", duration = 3000})
                return
            end
            
            lib.notify({title = "", description = string.format("Loaded %d props successfully!", #clientPredefinedProps), type = "success", duration = 2000})
        end
        
        table.insert(inputFields, {
            type = 'select',
            label = locale('predefined_model_label'),
            description = locale('predefined_model_description'),
            options = clientPredefinedProps,
            icon = 'box',
            searchable = true,
            clearable = true
        })
    end

    table.insert(inputFields, {
        type = 'input',
        label = Config.enablePredefinedProps and locale('custom_model_label') or locale('model_label'),
        description = Config.enablePredefinedProps and locale('custom_model_description') or locale('model_description'),
    })
    
    table.insert(inputFields, {
        type = 'input',
        label = locale('scene_type_label'),
        description = locale('scene_type_description'),
        required = false
    })
    
    table.insert(inputFields, {
        type = 'number',
        label = 'Duration (minutes)',
        description = 'How long the object should exist (leave empty for permanent)',
        min = 1,
        max = Config.maxDuration
    })
    
    -- Spawn-Einstellungen wenn erlaubt
    if Config.allowSpawnSettings then
        table.insert(inputFields, {
            type = 'checkbox',
            label = 'Kollision aktivieren',
            description = 'Wenn aktiviert, hat das Objekt Kollision',
            checked = Config.defaultObjectSettings.hasCollision
        })
        
        table.insert(inputFields, {
            type = 'checkbox',
            label = 'Objekt einfrieren',
            description = 'Wenn aktiviert, ist das Objekt statisch (empfohlen)',
            checked = Config.defaultObjectSettings.isFrozen
        })
    end
    
    local input = lib.inputDialog(locale('synced_object_dialog'), inputFields)

    if not input then return end

    local projectId, model, sceneType, duration, hasCollision, isFrozen
    local fieldIndex = 1
    
    projectId = input[fieldIndex]
    fieldIndex = fieldIndex + 1
    
    if Config.enablePredefinedProps then
        local predefinedModel = input[fieldIndex]
        local manualModel = input[fieldIndex + 1]
        sceneType = input[fieldIndex + 2] or ""
        duration = input[fieldIndex + 3]
        
        if Config.allowSpawnSettings then
            hasCollision = input[fieldIndex + 4]
            isFrozen = input[fieldIndex + 5]
        end
        
        if predefinedModel and predefinedModel ~= "" and manualModel and manualModel ~= "" then
            lib.notify({title = "", description = locale('both_model_fields_error'), type = "error"})
            return
        end
        
        if (not predefinedModel or predefinedModel == "") and (not manualModel or manualModel == "") then
            lib.notify({title = "", description = locale('no_model_selected_error'), type = "error"})
            return
        end
        
        model = (predefinedModel and predefinedModel ~= "") and predefinedModel or manualModel
    else
        model = input[fieldIndex]
        sceneType = input[fieldIndex + 1] or ""
        duration = input[fieldIndex + 2]
        
        if Config.allowSpawnSettings then
            hasCollision = input[fieldIndex + 3]
            isFrozen = input[fieldIndex + 4]
        end
    end
    
    -- Normalize sceneType: empty string becomes nil for database
    if sceneType == "" then
        sceneType = nil
    end

    if not model or model == "" then
        lib.notify({title = "", description = locale('no_model_selected_error'), type = "error"})
        return
    end
    
    if not IsModelValid(model) and not IsModelValid(GetHashKey(model)) then
        lib.notify({title = "", description = string.format(locale('invalid_model'), model), type = "error"})
        return
    end

    local offset = GetEntityCoords(cache.ped) + GetEntityForwardVector(cache.ped) * 3
    lib.requestModel(GetHashKey(model))
    local obj = CreateObject(GetHashKey(model), offset.x, offset.y, offset.z, false, false, false)
    SetEntityCoords(obj, offset.x, offset.y, offset.z, false, false, false, false)
    local data = useGizmo(obj)
    removeObject(obj)
    SetModelAsNoLongerNeeded(GetHashKey(model))

    if data then
        -- Standardwerte verwenden wenn keine Einstellungen erlaubt
        if not Config.allowSpawnSettings then
            hasCollision = Config.defaultObjectSettings.hasCollision
            isFrozen = Config.defaultObjectSettings.isFrozen
        end
        
        DebugPrint(string.format("^2[DEBUG] Sending object to server: Model=%s, Pos=(%.2f, %.2f, %.2f), Rot=(%.2f, %.2f, %.2f), Project=%s, Scene=%s, Collision=%s, Frozen=%s^0",
            model, data.position.x, data.position.y, data.position.z, 
            data.rotation.x, data.rotation.y, data.rotation.z, tostring(projectId), tostring(sceneType), tostring(hasCollision), tostring(isFrozen)))
        TriggerServerEvent("glitch-spawnobjects:createNewSyncedObject", model, data, sceneType, duration, projectId, hasCollision, isFrozen)
    end
end

-- Forward declaration for showObjectsList (wird später definiert)
local showObjectsList

-- Function to open synced objects list
local function openSyncedObjectsList()
    if not isAllowedAccess() then
        lib.notify({title = "", description = locale('invalid_permission'), type = "error", duration = 3000})
        return
    end
    
    -- Load projects for filter
    local projects = lib.callback.await('glitch-spawnobjects:getProjects', false)
    local options = {}
    
    -- Show all objects option
    table.insert(options, {
        title = locale('all_projects'),
        description = string.format(locale('objects_count'), #objectList),
        icon = 'list',
        onSelect = function()
            showObjectsList(nil)
        end
    })
    
    -- Show objects without project
    local objectsWithoutProject = 0
    for _, obj in pairs(objectList) do
        if obj.project_id == nil or obj.project_id == 0 then
            objectsWithoutProject = objectsWithoutProject + 1
        end
    end
    
    table.insert(options, {
        title = locale('objects_without_project'),
        description = string.format(locale('objects_count'), objectsWithoutProject),
        icon = 'box',
        onSelect = function()
            showObjectsList(0)
        end
    })
    
    -- Show item-placed objects
    local itemPlacedObjects = 0
    for _, obj in pairs(objectList) do
        if obj.permission_type ~= nil then
            itemPlacedObjects = itemPlacedObjects + 1
        end
    end
    
    table.insert(options, {
        title = locale('item_placed_objects'),
        description = string.format(locale('objects_count'), itemPlacedObjects),
        icon = 'cube',
        onSelect = function()
            showObjectsList("item_placed")
        end
    })
    
    -- List projects with object counts
    if projects and #projects > 0 then
        for _, project in ipairs(projects) do
            local projectObjectCount = 0
            for _, obj in pairs(objectList) do
                if obj.project_id == project.id then
                    projectObjectCount = projectObjectCount + 1
                end
            end
            
            table.insert(options, {
                title = project.name,
                description = string.format(locale('objects_count'), projectObjectCount),
                icon = 'folder',
                onSelect = function()
                    showObjectsList(project.id)
                end
            })
        end
    end
    
    lib.registerContext({
        id = 'objectsFilterMenu',
        title = locale('filter_by_project'),
        menu = 'mapbuilderMainMenu',
        options = options
    })
    lib.showContext('objectsFilterMenu')
end

-- Function to open project management
local function openProjectManagement()
    if not isAllowedAccess() then
        lib.notify({title = "", description = locale('invalid_permission'), type = "error", duration = 3000})
        return
    end
    
    local projects = lib.callback.await('glitch-spawnobjects:getProjects', false)
    local options = {}
    
    -- Create new project option
    table.insert(options, {
        title = locale('create_project'),
        description = '',
        icon = 'plus',
        onSelect = function()
            local input = lib.inputDialog(locale('create_project'), {
                {type = 'input', label = locale('project_name'), required = true},
                {type = 'textarea', label = locale('project_description'), required = false}
            })
            
            if input then
                local result = lib.callback.await('glitch-spawnobjects:createProject', false, input[1], input[2] or '')
                
                if result and result.success then
                    lib.notify({title = "", description = locale('project_created'), type = "success"})
                    -- Refresh the project list
                    openProjectManagement()
                else
                    lib.notify({title = "", description = result and locale(result.message) or "Unknown error", type = "error"})
                end
            end
        end
    })
    
    -- List existing projects
    if projects and #projects > 0 then
        for _, project in ipairs(projects) do
            table.insert(options, {
                title = project.name,
                description = project.description or '',
                icon = 'folder',
                metadata = {
                    {label = locale('objects_count'), value = project.object_count or 0},
                    {label = locale('created_by_label'), value = project.created_by or locale('unknown')},
                    {label = locale('created_at_label'), value = project.created_at or locale('unknown')}
                },
                onSelect = function()
                    showProjectDetails(project.id)
                end
            })
        end
    end
    
    lib.registerContext({
        id = 'projectManagement',
        title = locale('project_management'),
        menu = 'mapbuilderMainMenu',
        options = options
    })
    lib.showContext('projectManagement')
end

-- Main Menu
RegisterCommand(Config.commands.mainMenu, function()
    if not isAllowedAccess() then
        lib.notify({title = "", description = locale('invalid_permission'), type = "error", duration = 3000})
        return
    end
    
    local options = {
        {
            title = locale('spawn_object_menu'),
            description = locale('spawn_object_menu_desc'),
            icon = 'cube',
            onSelect = function()
                openSpawnObjectDialog()
            end
        },
        {
            title = locale('synced_objects_menu'),
            description = locale('synced_objects_menu_desc'),
            icon = 'list',
            onSelect = function()
                openSyncedObjectsList()
            end
        },
        {
            title = locale('project_management'),
            description = locale('project_management_desc'),
            icon = 'folder',
            onSelect = function()
                openProjectManagement()
            end
        }
    }
    
    lib.registerContext({
        id = 'mapbuilderMainMenu',
        title = locale('main_menu_title'),
        options = options
    })
    lib.showContext('mapbuilderMainMenu')
end)


-- ═══════════════════════════════════════════════════════════════════════
-- HELPER FUNCTIONS FOR OBJECT LIST
-- ═══════════════════════════════════════════════════════════════════════

local currentPage = 1
local currentProjectFilter = nil

showObjectsList = function(projectFilter)
    currentProjectFilter = projectFilter
    currentPage = 1
    
    local playerPed = PlayerPedId()
    local playerPos = GetEntityCoords(playerPed)

    local function calculateDistance(x1, y1, z1, x2, y2, z2)
        return Vdist(x1, y1, z1, x2, y2, z2)
    end

    -- Filter objects by project or item-based
    local filteredObjects = {}
    for _, object in pairs(objectList) do
        if object.posX and object.posY and object.posZ then
            if projectFilter == nil then
                table.insert(filteredObjects, object)
            elseif projectFilter == "item_placed" then
                -- Filter für Item-platzierte Objekte (haben permission_type gesetzt)
                if object.permission_type ~= nil then
                    table.insert(filteredObjects, object)
                end
            elseif projectFilter == 0 and (object.project_id == nil or object.project_id == 0) then
                table.insert(filteredObjects, object)
            elseif object.project_id == projectFilter then
                table.insert(filteredObjects, object)
            end
        end
    end

    table.sort(filteredObjects, function(a, b)
        if a.posX and a.posY and a.posZ and b.posX and b.posY and b.posZ then
            local distanceA = calculateDistance(playerPos.x, playerPos.y, playerPos.z, a.posX, a.posY, a.posZ)
            local distanceB = calculateDistance(playerPos.x, playerPos.y, playerPos.z, b.posX, b.posY, b.posZ)
            return distanceA < distanceB
        end
        return false
    end)

    local totalPages = math.ceil(#filteredObjects / Config.itemsPerPage)

    local function getPageObjects(page)
        local startIdx = (page - 1) * Config.itemsPerPage + 1
        local endIdx = math.min(page * Config.itemsPerPage, #filteredObjects)
        local pageObjects = {}

        for i = startIdx, endIdx do
            local object = filteredObjects[i]
            local isObjectRendered = isObjectRendered(object.posX, object.posY, object.posZ)
            local sceneType = object.sceneType or locale('null')

            local hasCollisionText = (object.hasCollision == 1) and "Ja" or "Nein"
            local isFrozenText = (object.isFrozen == 1) and "Ja" or "Nein"
            
            table.insert(pageObjects, {
                title = object.model,
                description = string.format(locale('creator_rendered'), object.identifier, tostring(isObjectRendered)),
                icon = 'box',
                metadata = {
                    {label = locale('objectid_metadata'), value = object.id},
                    {label = locale('model'), value = object.model},
                    {label = locale('creator'), value = object.identifier},
                    {label = locale('scene_type'), value = sceneType},
                    {label = locale('position'), value = object.posX..", "..object.posY..", "..object.posZ},
                    {label = locale('rotation_label'), value = object.rotX..", "..object.rotY..", "..object.rotZ},
                    {label = 'Kollision', value = hasCollisionText},
                    {label = 'Eingefroren', value = isFrozenText},
                },
                onSelect = function() openSyncObject(object) end
            })
        end

        if page > 1 then
            table.insert(pageObjects, {
                title = locale('previous_page'),
                icon = "arrow-left",
                onSelect = function()
                    currentPage = currentPage - 1
                    showPage(currentPage)
                end
            })
        end

        if page < totalPages then
            table.insert(pageObjects, {
                title = locale('next_page'),
                icon = "arrow-right",
                onSelect = function()
                    currentPage = currentPage + 1
                    showPage(currentPage) 
                end
            })
        end

        return pageObjects
    end

    function showPage(page) 
        local pageObjects = getPageObjects(page)
        lib.registerContext({
            id = 'syncedObjects',
            title = string.format(locale('synced_objects_title'), page, totalPages),
            menu = 'objectsFilterMenu',
            options = pageObjects
        })
        lib.showContext('syncedObjects')
    end

    showPage(currentPage)
end

function removeObject(entity)
    NetworkRequestControlOfEntity(entity)
    local timeout = 2000
    while timeout > 0 and not NetworkHasControlOfEntity(entity) do
        Wait(100)
        timeout = timeout - 100
    end
    SetEntityAsMissionEntity(entity, true, true)
    local timeout = 2000
    while timeout > 0 and not IsEntityAMissionEntity(entity) do
        Wait(100)
        timeout = timeout - 100
    end
    Citizen.InvokeNative(0xEA386986E786A54F, Citizen.PointerValueIntInitialized(entity))
    if DoesEntityExist(entity) then
        DeleteEntity(entity)
        if DoesEntityExist(entity) then
            return false
        else
            return true
        end
    else
        return true
    end
end

exports('getClosestObject', function(coords, maxDistance)
    if not coords then
        coords = GetEntityCoords(cache.ped)
    end
    
    if not maxDistance then
        maxDistance = math.huge
    end
    
    local closestObject = nil
    local closestDistance = maxDistance
    
    for _, object in pairs(objectList) do
        if object.posX and object.posY and object.posZ then
            local objectCoords = vector3(object.posX, object.posY, object.posZ)
            local distance = #(coords - objectCoords)
            
            if distance < closestDistance then
                closestDistance = distance
                closestObject = object
            end
        end
    end
    
    return closestObject, closestDistance
end)

-- ════════════════════════════════════════════════════════════════════════════════════
-- EXPORT: startBuildMode
-- Dieser Export ermöglicht es anderen Ressourcen, den MapBuilder direkt zu nutzen
-- Parameter:
--   - objectModel (string): Der Name des zu platzierenden Objekts
--   - options (table, optional): {
--       save = false,              -- Soll das Objekt gespeichert werden? (Standard: false)
--       projectId = 0,             -- Projekt-ID (0 = kein Projekt)
--       sceneType = nil,           -- Scene Type (optional)
--       duration = nil,            -- Dauer in Minuten (optional, nil = permanent)
--       hasCollision = nil,        -- Kollision aktivieren? (optional, nil = Config-Standard)
--       isFrozen = nil             -- Objekt einfrieren? (optional, nil = Config-Standard)
--     }
-- Gibt zurück: table mit position, rotation, handle und objectId oder nil wenn abgebrochen
-- ════════════════════════════════════════════════════════════════════════════════════
exports('startBuildMode', function(objectModel, options)
    -- Standardwerte für options
    options = options or {}
    local saveObject = options.save or false
    local projectId = options.projectId or 0
    local sceneType = options.sceneType or nil
    local duration = options.duration or nil
    local hasCollision = options.hasCollision
    local isFrozen = options.isFrozen
    
    -- Standardwerte aus Config wenn nicht angegeben
    if hasCollision == nil then
        hasCollision = Config.defaultObjectSettings.hasCollision
    end
    if isFrozen == nil then
        isFrozen = Config.defaultObjectSettings.isFrozen
    end
    
    -- Validierung des Objektmodells
    if not objectModel or objectModel == "" then
        lib.notify({
            title = "Fehler",
            description = "Kein Objektmodell angegeben!",
            type = "error",
            duration = 3000
        })
        return nil
    end
    
    -- Überprüfung ob das Modell gültig ist
    if not IsModelValid(objectModel) and not IsModelValid(GetHashKey(objectModel)) then
        lib.notify({
            title = "Ungültiges Modell",
            description = string.format("Das Modell '%s' ist nicht gültig!", objectModel),
            type = "error",
            duration = 3000
        })
        return nil
    end
    
    -- Berechne Spawn-Position (3 Einheiten vor dem Spieler)
    local playerPed = cache.ped
    local offset = GetEntityCoords(playerPed) + GetEntityForwardVector(playerPed) * 3.0
    
    -- Lade das Modell
    lib.requestModel(GetHashKey(objectModel))
    
    -- Erstelle das Objekt
    local obj = CreateObject(GetHashKey(objectModel), offset.x, offset.y, offset.z, false, false, false)
    SetEntityCoords(obj, offset.x, offset.y, offset.z, false, false, false, false)
    
    -- Öffne den Gizmo/Baumodus
    local data = useGizmo(obj)
    
    -- Entferne das temporäre Objekt nach dem Bearbeiten
    removeObject(obj)
    SetModelAsNoLongerNeeded(GetHashKey(objectModel))
    
    -- Gib die Daten zurück (oder nil wenn abgebrochen)
    if data then
        local result = {
            position = data.position,
            rotation = data.rotation,
            handle = data.handle,
            model = objectModel
        }
        
        -- Speichere das Objekt, wenn gewünscht
        if saveObject then
            DebugPrint(string.format("^2[DEBUG Export] Saving object: Model=%s, Pos=(%.2f, %.2f, %.2f), Project=%s, Scene=%s, Collision=%s, Frozen=%s^0",
                objectModel, data.position.x, data.position.y, data.position.z, tostring(projectId), tostring(sceneType), tostring(hasCollision), tostring(isFrozen)))
            
            TriggerServerEvent("glitch-spawnobjects:createNewSyncedObject", objectModel, data, sceneType, duration, projectId, hasCollision, isFrozen)
            
            -- Warte kurz auf Server-Response (optional)
            Wait(100)
            
            lib.notify({
                title = "Objekt gespeichert",
                description = string.format("'%s' wurde erfolgreich platziert und gespeichert!", objectModel),
                type = "success",
                duration = 3000
            })
        end
        
        return result
    end
    
    return nil
end)

-- ════════════════════════════════════════════════════════════════════════════════════
-- EXPORT: deleteObject
-- Löscht ein Objekt anhand der Objekt-ID
-- Parameter: objectId (number) - Die ID des zu löschenden Objekts
-- Gibt zurück: boolean - true bei Erfolg, false bei Fehler
-- ════════════════════════════════════════════════════════════════════════════════════
exports('deleteObject', function(objectId)
    if not objectId or type(objectId) ~= "number" then
        lib.notify({
            title = "Fehler",
            description = "Ungültige Objekt-ID!",
            type = "error",
            duration = 3000
        })
        return false
    end
    
    -- Prüfe ob das Objekt existiert
    local objectExists = false
    for _, object in pairs(objectList) do
        if object.id == objectId then
            objectExists = true
            break
        end
    end
    
    if not objectExists then
        lib.notify({
            title = "Fehler",
            description = "Objekt nicht gefunden!",
            type = "error",
            duration = 3000
        })
        return false
    end
    
    DebugPrint(string.format("^1[DEBUG Export] Deleting object ID: %s^0", objectId))
    
    TriggerServerEvent("glitch-spawnobjects:deleteSyncedObject", objectId)
    
    lib.notify({
        title = "Objekt gelöscht",
        description = string.format("Objekt #%s wurde erfolgreich gelöscht!", objectId),
        type = "success",
        duration = 3000
    })
    
    return true
end)

-- ════════════════════════════════════════════════════════════════════════════════════
-- EXPORT: deleteClosestObject
-- Löscht das nächstgelegene Objekt zum Spieler oder zu angegebenen Koordinaten
-- Parameter:
--   - coords (vector3, optional): Koordinaten (Standard: Spielerposition)
--   - maxDistance (number, optional): Maximale Entfernung (Standard: 5.0)
--   - options (table, optional): {
--       showConfirmation = false,  -- Bestätigungsdialog anzeigen?
--       filter = nil               -- Filterfunktion (optional)
--     }
-- Gibt zurück: table mit {success, objectId, distance} oder nil bei Fehler
-- ════════════════════════════════════════════════════════════════════════════════════
exports('deleteClosestObject', function(coords, maxDistance, options)
    options = options or {}
    local showConfirmation = options.showConfirmation or false
    local filterFunc = options.filter
    
    if not coords then
        coords = GetEntityCoords(cache.ped)
    end
    
    if not maxDistance then
        maxDistance = 5.0
    end
    
    local closestObject = nil
    local closestDistance = maxDistance
    
    -- Finde das nächstgelegene Objekt
    for _, object in pairs(objectList) do
        if object.posX and object.posY and object.posZ and object.id then
            -- Filter anwenden, falls vorhanden
            if not filterFunc or filterFunc(object) then
                local objectCoords = vector3(object.posX, object.posY, object.posZ)
                local distance = #(coords - objectCoords)
                
                if distance < closestDistance then
                    closestDistance = distance
                    closestObject = object
                end
            end
        end
    end
    
    if not closestObject then
        lib.notify({
            title = "Kein Objekt gefunden",
            description = string.format("Kein Objekt in %.1fm Reichweite gefunden!", maxDistance),
            type = "info",
            duration = 3000
        })
        return nil
    end
    
    -- Bestätigung anzeigen, falls gewünscht
    if showConfirmation then
        local confirm = lib.alertDialog({
            header = "Objekt löschen?",
            content = string.format('Möchtest du dieses Objekt wirklich löschen?\n\nModell: %s\nEntfernung: %.1fm', 
                closestObject.model, closestDistance),
            centered = true,
            cancel = true
        })
        
        if confirm ~= 'confirm' then
            return nil
        end
    end
    
    DebugPrint(string.format("^1[DEBUG Export] Deleting closest object ID: %s (Model: %s, Distance: %.2fm)^0", 
        closestObject.id, closestObject.model, closestDistance))
    
    TriggerServerEvent("glitch-spawnobjects:deleteSyncedObject", closestObject.id)
    
    lib.notify({
        title = "Objekt gelöscht",
        description = string.format("%s wurde gelöscht (%.1fm entfernt)", closestObject.model, closestDistance),
        type = "success",
        duration = 3000
    })
    
    return {
        success = true,
        objectId = closestObject.id,
        distance = closestDistance,
        model = closestObject.model
    }
end)

-- ════════════════════════════════════════════════════════════════════════════════════
-- EXPORT: deleteObjectsInRadius
-- Löscht alle Objekte in einem bestimmten Radius
-- Parameter:
--   - coords (vector3, optional): Zentrum (Standard: Spielerposition)
--   - radius (number): Radius in Metern
--   - options (table, optional): {
--       showConfirmation = true,   -- Bestätigungsdialog anzeigen?
--       filter = nil,              -- Filterfunktion (optional)
--       maxObjects = 50            -- Maximale Anzahl zu löschender Objekte
--     }
-- Gibt zurück: table mit {success, count, deletedObjects} oder nil bei Fehler
-- ════════════════════════════════════════════════════════════════════════════════════
exports('deleteObjectsInRadius', function(coords, radius, options)
    options = options or {}
    local showConfirmation = options.showConfirmation ~= false -- Standard: true
    local filterFunc = options.filter
    local maxObjects = options.maxObjects or 50
    
    if not coords then
        coords = GetEntityCoords(cache.ped)
    end
    
    if not radius or type(radius) ~= "number" or radius <= 0 then
        lib.notify({
            title = "Fehler",
            description = "Ungültiger Radius angegeben!",
            type = "error",
            duration = 3000
        })
        return nil
    end
    
    -- Finde alle Objekte im Radius
    local objectsToDelete = {}
    
    for _, object in pairs(objectList) do
        if object.posX and object.posY and object.posZ and object.id then
            -- Filter anwenden, falls vorhanden
            if not filterFunc or filterFunc(object) then
                local objectCoords = vector3(object.posX, object.posY, object.posZ)
                local distance = #(coords - objectCoords)
                
                if distance <= radius then
                    table.insert(objectsToDelete, {
                        id = object.id,
                        model = object.model,
                        distance = distance
                    })
                end
            end
        end
    end
    
    if #objectsToDelete == 0 then
        lib.notify({
            title = "Keine Objekte gefunden",
            description = string.format("Keine Objekte in %.1fm Radius gefunden!", radius),
            type = "info",
            duration = 3000
        })
        return nil
    end
    
    -- Begrenze auf maxObjects
    if #objectsToDelete > maxObjects then
        lib.notify({
            title = "Zu viele Objekte",
            description = string.format("Es wurden %d Objekte gefunden, aber nur maximal %d können gelöscht werden!", 
                #objectsToDelete, maxObjects),
            type = "warning",
            duration = 5000
        })
        
        -- Sortiere nach Entfernung und nimm nur die ersten maxObjects
        table.sort(objectsToDelete, function(a, b) return a.distance < b.distance end)
        local temp = {}
        for i = 1, maxObjects do
            table.insert(temp, objectsToDelete[i])
        end
        objectsToDelete = temp
    end
    
    -- Bestätigung anzeigen, falls gewünscht
    if showConfirmation then
        local confirm = lib.alertDialog({
            header = "Objekte löschen?",
            content = string.format('Möchtest du wirklich %d Objekt(e) in einem Radius von %.1fm löschen?', 
                #objectsToDelete, radius),
            centered = true,
            cancel = true
        })
        
        if confirm ~= 'confirm' then
            return nil
        end
    end
    
    DebugPrint(string.format("^1[DEBUG Export] Deleting %d objects in %.1fm radius^0", #objectsToDelete, radius))
    
    -- Lösche alle Objekte
    local deletedCount = 0
    for _, objData in ipairs(objectsToDelete) do
        TriggerServerEvent("glitch-spawnobjects:deleteSyncedObject", objData.id)
        deletedCount = deletedCount + 1
        Wait(50) -- Kleine Verzögerung um Server nicht zu überlasten
    end
    
    lib.notify({
        title = "Objekte gelöscht",
        description = string.format("%d Objekt(e) wurden erfolgreich gelöscht!", deletedCount),
        type = "success",
        duration = 3000
    })
    
    return {
        success = true,
        count = deletedCount,
        deletedObjects = objectsToDelete
    }
end)

-- ════════════════════════════════════════════════════════════════════════════════════
-- TEST-KOMMANDOS FÜR EXPORTS (kann entfernt werden in Produktion)
-- ════════════════════════════════════════════════════════════════════════════════════
if Config.Debug then
    -- Test: Objekt platzieren
    RegisterCommand('testexport', function(source, args)
        local model = args[1] or 'prop_barrier_work05'
        
        print('^3[DEBUG] Teste Export mit Modell: ' .. model .. '^0')
        
        local result = exports['DarkRoses_MapBuilder']:startBuildMode(model, {
            save = true,        -- Objekt wird gespeichert
            projectId = 0,      -- Kein Projekt
            duration = nil      -- Permanent
        })
        
        if result then
            print('^2[DEBUG] Export erfolgreich!^0')
            print('Position:', result.position)
            print('Rotation:', result.rotation)
            print('Modell:', result.model)
        else
            print('^1[DEBUG] Export abgebrochen^0')
        end
    end)
    
    -- Test: Nächstes Objekt löschen
    RegisterCommand('testdelete', function(source, args)
        local radius = tonumber(args[1]) or 5.0
        
        print('^3[DEBUG] Lösche nächstes Objekt in ' .. radius .. 'm Radius^0')
        
        local result = exports['DarkRoses_MapBuilder']:deleteClosestObject(nil, radius, {
            showConfirmation = false
        })
        
        if result then
            print('^2[DEBUG] Objekt gelöscht: ID=' .. result.objectId .. ', Model=' .. result.model .. '^0')
        else
            print('^1[DEBUG] Kein Objekt gefunden oder Fehler^0')
        end
    end)
    
    -- Test: Alle Objekte in Radius löschen
    RegisterCommand('testdeleteradius', function(source, args)
        local radius = tonumber(args[1]) or 10.0
        
        print('^3[DEBUG] Lösche alle Objekte in ' .. radius .. 'm Radius^0')
        
        local result = exports['DarkRoses_MapBuilder']:deleteObjectsInRadius(nil, radius, {
            showConfirmation = true
        })
        
        if result then
            print('^2[DEBUG] ' .. result.count .. ' Objekte gelöscht^0')
        else
            print('^1[DEBUG] Keine Objekte gefunden oder abgebrochen^0')
        end
    end)
end

-- ════════════════════════════════════════════════════════════════════════════════════
-- PROJECT MANAGEMENT
-- ════════════════════════════════════════════════════════════════════════════════════

showProjectDetails = function(projectId)
    -- Always fetch fresh project data
    local projects = lib.callback.await('glitch-spawnobjects:getProjects', false)
    local project = nil
    
    -- Find the project in the fresh data
    if projects then
        for _, p in ipairs(projects) do
            if p.id == projectId then
                project = p
                -- Update cache
                projectsCache[p.id] = p
                break
            end
        end
    end
    
    if not project then
        lib.notify({title = "Fehler", description = "Projekt nicht gefunden!", type = "error"})
        return
    end
    
    -- Determine render status (handle different types)
    local isRenderEnabled = false
    if type(project.render_enabled) == "number" then
        isRenderEnabled = project.render_enabled == 1
    elseif type(project.render_enabled) == "boolean" then
        isRenderEnabled = project.render_enabled
    elseif type(project.render_enabled) == "string" then
        isRenderEnabled = project.render_enabled == "1" or project.render_enabled == "true"
    end
    
    DebugPrint(string.format("^3[DEBUG Client] Showing project details - ID: %s, render_enabled: %s (type: %s), isEnabled: %s^0", 
            project.id, tostring(project.render_enabled), type(project.render_enabled), tostring(isRenderEnabled)))
    
    local options = {}
    
    -- Toggle rendering option
    local renderStatus = isRenderEnabled and "Aktiviert" or "Deaktiviert"
    local renderIcon = isRenderEnabled and "eye" or "eye-slash"
    local renderColor = isRenderEnabled and "green" or "red"
    
    table.insert(options, {
        title = "Rendering " .. renderStatus,
        description = isRenderEnabled and "Klicken zum Deaktivieren" or "Klicken zum Aktivieren",
        icon = renderIcon,
        iconColor = renderColor,
        onSelect = function()
            local result = lib.callback.await('glitch-spawnobjects:toggleProjectRendering', false, projectId)
            
            if result and result.success then
                -- Update cache immediately
                if projectsCache[projectId] then
                    projectsCache[projectId].render_enabled = result.render_enabled
                end
                
                local newStatus = result.render_enabled == 1 and "aktiviert" or "deaktiviert"
                
                DebugPrint(string.format("^2[DEBUG Client] Rendering toggled - ID: %s, New State: %s^0", 
                        projectId, result.render_enabled))
                
                -- If rendering was disabled, immediately remove all objects
                if result.render_enabled == 0 then
                    local removed = forceRemoveProjectObjects(projectId)
                    lib.notify({
                        title = "Rendering deaktiviert",
                        description = string.format('Projekt "%s" Rendering wurde deaktiviert (%d Objekte entfernt)', project.name, removed),
                        type = "success",
                        duration = 3000
                    })
                else
                    lib.notify({
                        title = "Rendering aktiviert",
                        description = string.format('Projekt "%s" Rendering wurde aktiviert (Objekte werden geladen)', project.name),
                        type = "success",
                        duration = 3000
                    })
                end
                
                -- Small delay to let objects be removed
                Wait(100)
                
                -- Refresh menu to show updated status
                showProjectDetails(projectId)
            else
                lib.notify({
                    title = "Fehler",
                    description = result and locale(result.message) or "Unknown error",
                    type = "error"
                })
            end
        end
    })
    
    table.insert(options, {
        title = locale('view_project'),
        description = string.format(locale('objects_count'), project.object_count),
        icon = 'eye',
        onSelect = function()
            -- Show objects in this project
            showObjectsList(project.id)
        end
    })
    
    table.insert(options, {
        title = locale('export_ymap'),
        description = "Speichert YMAP-Datei im Resource-Ordner",
        icon = 'download',
        onSelect = function()
            local result = lib.callback.await('glitch-spawnobjects:exportProjectYMAP', false, project.id)
            
            if result and result.success then
                -- Copy to clipboard as backup
                lib.setClipboard(result.ymap)
                
                local filesText = ""
                if result.savedFiles and #result.savedFiles > 0 then
                    filesText = table.concat(result.savedFiles, "\n")
                end
                
                local errorText = ""
                if result.errors and #result.errors > 0 then
                    errorText = "\n\n⚠️ Fehler:\n" .. table.concat(result.errors, "\n")
                end
                
                lib.notify({
                    title = locale('ymap_exported'),
                    description = string.format("✅ Export erfolgreich!\n\n📁 Gespeichert:\n%s\n\n📂 Ordner:\nresources/DarkRoses_MapBuilder/exports/\n\n📋 In Zwischenablage kopiert!\n\n🔢 Objekte: %d%s", 
                        filesText, result.objectCount, errorText),
                    type = "success",
                    duration = 15000
                })
                
                DebugPrint(string.format("^2[DEBUG] Export: %s (%d objects, %d files)^0", 
                        result.projectName, result.objectCount, result.savedFiles and #result.savedFiles or 0))
            else
                lib.notify({
                    title = locale('ymap_export_failed'),
                    description = result and locale(result.message) or "Unknown error",
                    type = "error",
                    duration = 3000
                })
            end
        end
    })
    
    table.insert(options, {
        title = locale('delete_project'),
        description = project.name,
        icon = 'trash',
        iconColor = 'red',
        onSelect = function()
            local confirm = lib.alertDialog({
                header = locale('delete_project'),
                content = string.format('Projekt "%s" wirklich löschen?', project.name),
                centered = true,
                cancel = true
            })
            
            if confirm == 'confirm' then
                local result = lib.callback.await('glitch-spawnobjects:deleteProject', false, project.id)
                
                if result and result.success then
                    lib.notify({title = "", description = locale('project_deleted'), type = "success"})
                    openProjectManagement()
                else
                    lib.notify({title = "", description = result and locale(result.message) or "Unknown error", type = "error"})
                end
            end
        end
    })
    
    lib.registerContext({
        id = 'projectDetails',
        title = project.name,
        menu = 'projectManagement',
        options = options
    })
    lib.showContext('projectDetails')
end
