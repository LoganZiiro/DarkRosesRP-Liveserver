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
                            FreezeEntityPosition(obj, true)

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

function openSyncObject(object)
    local options = {}
    local closestObject = GetClosestObjectOfType(object.posX, object.posY, object.posZ, 3.0, object.model, false)
    local objectEntity = object.object or locale('unknown_entity')
    local sceneType = object.sceneType or locale('null')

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
	table.insert(options, {title = locale('move_synced_object'), description = "", icon = 'up-down-left-right', onSelect = function() moveSyncedObject(object) end})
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
    
    local input = lib.inputDialog(locale('synced_object_dialog'), inputFields)

    if not input then return end

    local projectId, model, sceneType, duration
    local fieldIndex = 1
    
    projectId = input[fieldIndex]
    fieldIndex = fieldIndex + 1
    
    if Config.enablePredefinedProps then
        local predefinedModel = input[fieldIndex]
        local manualModel = input[fieldIndex + 1]
        sceneType = input[fieldIndex + 2] or ""
        duration = input[fieldIndex + 3]
        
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
        DebugPrint(string.format("^2[DEBUG] Sending object to server: Model=%s, Pos=(%.2f, %.2f, %.2f), Rot=(%.2f, %.2f, %.2f), Project=%s, Scene=%s^0",
            model, data.position.x, data.position.y, data.position.z, 
            data.rotation.x, data.rotation.y, data.rotation.z, tostring(projectId), tostring(sceneType)))
        TriggerServerEvent("glitch-spawnobjects:createNewSyncedObject", model, data, sceneType, duration, projectId)
    end
end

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
                TriggerServerEvent('glitch-spawnobjects:createProject', input[1], input[2] or '')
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

local function showObjectsList(projectFilter)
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
                if projectsCache[projectId] then
                    projectsCache[projectId].render_enabled = result.render_enabled
                end
                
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
                
                Wait(100)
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

local currentPage = 1
local currentProjectFilter = nil

local function showObjectsList(projectFilter)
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
