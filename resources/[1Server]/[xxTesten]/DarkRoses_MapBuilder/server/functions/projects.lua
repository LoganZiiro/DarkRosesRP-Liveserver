-- ════════════════════════════════════════════════════════════════════════════════════
-- PROJECT MANAGEMENT FUNCTIONS
-- ════════════════════════════════════════════════════════════════════════════════════

-- Helper function to get player identifier
local function getPlayerIdentifier(src)
    for i = 0, GetNumPlayerIdentifiers(src) - 1 do
        local id = GetPlayerIdentifier(src, i)
        if string.sub(id, 1, 8) == "license:" then
            return id
        end
    end
    return "unknown"
end

-- Create a new project
lib.callback.register('glitch-spawnobjects:createProject', function(source, projectName, description)
    local identifier = getPlayerIdentifier(source)
    
    if not projectName or projectName == "" then
        return {success = false, message = "invalid_project_name"}
    end
    
    local result = MySQL.query.await('SELECT id FROM map_builder_projects WHERE name = ?', {projectName})
    
    if result and #result > 0 then
        return {success = false, message = "project_exists"}
    end
    
    local insertResult = MySQL.insert.await([[
        INSERT INTO map_builder_projects (name, description, created_by) 
        VALUES (?, ?, ?)
    ]], {projectName, description or "", identifier})
    
    if insertResult then
        if Config.Debug then
            DebugPrint(string.format("^2[DEBUG] Project created: %s by %s^0", projectName, identifier))
        end
        return {success = true, message = "project_created", projectId = insertResult}
    else
        return {success = false, message = "project_creation_failed"}
    end
end)

-- Delete a project
lib.callback.register('glitch-spawnobjects:deleteProject', function(source, projectId)
    local identifier = getPlayerIdentifier(source)
    
    if not projectId then
        return {success = false, message = "invalid_project_id"}
    end
    
    -- Check if project exists
    local project = MySQL.query.await('SELECT name FROM map_builder_projects WHERE id = ?', {projectId})
    
    if not project or #project == 0 then
        return {success = false, message = "project_not_found"}
    end
    
    -- Delete project (objects will be set to NULL due to ON DELETE SET NULL)
    local deleteResult = MySQL.query.await('DELETE FROM map_builder_projects WHERE id = ?', {projectId})
    
    if deleteResult then
        if Config.Debug then
            DebugPrint(string.format("^2[DEBUG] Project deleted: ID %s by %s^0", projectId, identifier))
        end
        
        -- Refresh all clients
        TriggerClientEvent('glitch-spawnobjects:refreshProjects', -1)
        
        return {success = true, message = "project_deleted"}
    else
        return {success = false, message = "project_deletion_failed"}
    end
end)

-- Get all projects
lib.callback.register('glitch-spawnobjects:getProjects', function(source)
    local projects = MySQL.query.await([[
        SELECT id, name, description, created_by, created_at, updated_at, render_enabled,
               (SELECT COUNT(*) FROM synced_objects WHERE project_id = map_builder_projects.id) as object_count
        FROM map_builder_projects 
        ORDER BY name ASC
    ]], {})
    
    if projects then
        return projects
    else
        return {}
    end
end)

-- Toggle project rendering
lib.callback.register('glitch-spawnobjects:toggleProjectRendering', function(source, projectId)
    local identifier = getPlayerIdentifier(source)
    
    if not projectId then
        return {success = false, message = "invalid_project_id"}
    end
    
    -- Get current state
    local project = MySQL.query.await('SELECT render_enabled FROM map_builder_projects WHERE id = ?', {projectId})
    
    if not project or #project == 0 then
        return {success = false, message = "project_not_found"}
    end
    
    local currentState = project[1].render_enabled
    
    -- Normalize current state to boolean
    local isCurrentlyEnabled = false
    if type(currentState) == "boolean" then
        isCurrentlyEnabled = currentState
    elseif type(currentState) == "number" then
        isCurrentlyEnabled = currentState == 1
    elseif type(currentState) == "string" then
        isCurrentlyEnabled = currentState == "1" or currentState == "true"
    end
    
    -- Toggle state
    local newState = not isCurrentlyEnabled
    local newStateInt = newState and 1 or 0
    
    if Config.Debug then
        DebugPrint(string.format("^3[DEBUG] Toggling project rendering: ID %s, Current: %s (type: %s), isEnabled: %s, New: %s (int: %s)^0", 
            projectId, tostring(currentState), type(currentState), tostring(isCurrentlyEnabled), tostring(newState), newStateInt))
    end
    
    -- Update render state using query (oxmysql compatible)
    local success = MySQL.query.await('UPDATE map_builder_projects SET render_enabled = ? WHERE id = ?', {newStateInt, projectId})
    
    if Config.Debug then
        DebugPrint(string.format("^3[DEBUG] Update result: %s (type: %s)^0", tostring(success), type(success)))
        if type(success) == "table" then
            DebugPrint(string.format("^3[DEBUG] Update affectedRows: %s^0", tostring(success.affectedRows)))
        end
    end
    
    -- Verify the update by reading it back
    local verification = MySQL.query.await('SELECT render_enabled FROM map_builder_projects WHERE id = ?', {projectId})
    
    if verification and #verification > 0 then
        local actualNewState = verification[1].render_enabled
        
        -- Normalize verification result
        local actualIsEnabled = false
        if type(actualNewState) == "boolean" then
            actualIsEnabled = actualNewState
        elseif type(actualNewState) == "number" then
            actualIsEnabled = actualNewState == 1
        elseif type(actualNewState) == "string" then
            actualIsEnabled = actualNewState == "1" or actualNewState == "true"
        end
        
        if Config.Debug then
            DebugPrint(string.format("^3[DEBUG] Verification - DB now has: %s (type: %s), isEnabled: %s^0", 
                tostring(actualNewState), type(actualNewState), tostring(actualIsEnabled)))
        end
        
        if actualIsEnabled == newState then
            if Config.Debug then
                DebugPrint(string.format("^2[DEBUG] Project rendering toggled successfully: ID %s, New State: %s by %s^0", 
                    projectId, newState and "enabled" or "disabled", identifier))
            end
            
            -- Refresh all clients
            TriggerClientEvent('glitch-spawnobjects:refreshProjects', -1)
            
            return {success = true, message = "project_render_toggled", render_enabled = newStateInt}
        else
            if Config.Debug then
                DebugPrint(string.format("^1[DEBUG] Update failed - Expected: %s, Got: %s^0", tostring(newState), tostring(actualIsEnabled)))
            end
            return {success = false, message = "project_update_failed"}
        end
    else
        if Config.Debug then
            DebugPrint(string.format("^1[DEBUG] Failed to verify update for project: ID %s^0", projectId))
        end
        return {success = false, message = "project_update_failed"}
    end
end)

-- Get objects by project
lib.callback.register('glitch-spawnobjects:getObjectsByProject', function(source, projectId)
    local query
    local params = {}
    
    if projectId and projectId > 0 then
        query = [[
            SELECT * FROM synced_objects 
            WHERE project_id = ? 
            ORDER BY created_at DESC
        ]]
        params = {projectId}
    else
        -- Get objects without project (NULL)
        query = [[
            SELECT * FROM synced_objects 
            WHERE project_id IS NULL 
            ORDER BY created_at DESC
        ]]
    end
    
    local objects = MySQL.query.await(query, params)
    
    if objects then
        return objects
    else
        return {}
    end
end)

-- Export project to YMAP format
lib.callback.register('glitch-spawnobjects:exportProjectYMAP', function(source, projectId)
    if not projectId then
        return {success = false, message = "invalid_project_id"}
    end
    
    local project = MySQL.query.await('SELECT name FROM map_builder_projects WHERE id = ?', {projectId})
    
    if not project or #project == 0 then
        return {success = false, message = "project_not_found"}
    end
    
    local objects = MySQL.query.await('SELECT * FROM synced_objects WHERE project_id = ?', {projectId})
    
    if not objects or #objects == 0 then
        return {success = false, message = "no_objects_in_project"}
    end
    
    -- Calculate actual extents from objects
    local minX, minY, minZ = 9999999, 9999999, 9999999
    local maxX, maxY, maxZ = -9999999, -9999999, -9999999
    
    for _, obj in ipairs(objects) do
        local x, y, z = tonumber(obj.posX), tonumber(obj.posY), tonumber(obj.posZ)
        minX = math.min(minX, x)
        minY = math.min(minY, y)
        minZ = math.min(minZ, z)
        maxX = math.max(maxX, x)
        maxY = math.max(maxY, y)
        maxZ = math.max(maxZ, z)
    end
    
    -- Add some padding
    minX, minY, minZ = minX - 100, minY - 100, minZ - 100
    maxX, maxY, maxZ = maxX + 100, maxY + 100, maxZ + 100
    
    -- Generate YMAP XML (ohne BOM, mit korrektem Encoding)
    local ymap = '<?xml version="1.0" encoding="UTF-8"?>' .. '\n'
    ymap = ymap .. '<CMapData>' .. '\n'
    ymap = ymap .. '  <name>' .. project[1].name .. '</name>\n'
    ymap = ymap .. '  <parent />\n'
    ymap = ymap .. '  <flags value="0" />\n'
    ymap = ymap .. '  <contentFlags value="1" />\n'
    ymap = ymap .. string.format('  <streamingExtentsMin x="%.4f" y="%.4f" z="%.4f" />\n', minX, minY, minZ)
    ymap = ymap .. string.format('  <streamingExtentsMax x="%.4f" y="%.4f" z="%.4f" />\n', maxX, maxY, maxZ)
    ymap = ymap .. string.format('  <entitiesExtentsMin x="%.4f" y="%.4f" z="%.4f" />\n', minX, minY, minZ)
    ymap = ymap .. string.format('  <entitiesExtentsMax x="%.4f" y="%.4f" z="%.4f" />\n', maxX, maxY, maxZ)
    ymap = ymap .. '  <entities>\n'
    
    for _, obj in ipairs(objects) do
        -- GTA V uses radians directly, not degrees
        -- FiveM GetEntityRotation returns degrees, so we need to convert
        local rotX = tonumber(obj.rotX) or 0
        local rotY = tonumber(obj.rotY) or 0  
        local rotZ = tonumber(obj.rotZ) or 0
        
        -- Convert degrees to radians
        local pitch = math.rad(rotX)
        local roll = math.rad(rotY)
        local yaw = math.rad(rotZ)
        
        -- Convert Euler to Quaternion (ZYX order for GTA V)
        local cy = math.cos(yaw * 0.5)
        local sy = math.sin(yaw * 0.5)
        local cp = math.cos(pitch * 0.5)
        local sp = math.sin(pitch * 0.5)
        local cr = math.cos(roll * 0.5)
        local sr = math.sin(roll * 0.5)
        
        local qw = cy * cp * cr + sy * sp * sr
        local qx = cy * cp * sr - sy * sp * cr
        local qy = sy * cp * sr + cy * sp * cr
        local qz = sy * cp * cr - cy * sp * sr
        
        ymap = ymap .. '    <Item type="CEntityDef">\n'
        ymap = ymap .. '      <archetypeName>' .. obj.model .. '</archetypeName>\n'
        ymap = ymap .. '      <flags value="32" />\n'
        ymap = ymap .. '      <guid value="0" />\n'
        ymap = ymap .. string.format('      <position x="%.6f" y="%.6f" z="%.6f" />\n', 
            tonumber(obj.posX), tonumber(obj.posY), tonumber(obj.posZ))
        ymap = ymap .. string.format('      <rotation x="%.6f" y="%.6f" z="%.6f" w="%.6f" />\n', 
            qx, qy, qz, qw)
        ymap = ymap .. '      <scaleXY value="1.00000000" />\n'
        ymap = ymap .. '      <scaleZ value="1.00000000" />\n'
        ymap = ymap .. '      <parentIndex value="-1" />\n'
        ymap = ymap .. '      <lodDist value="200" />\n'
        ymap = ymap .. '      <childLodDist value="0" />\n'
        ymap = ymap .. '      <lodLevel>LODTYPES_DEPTH_ORPHANHD</lodLevel>\n'
        ymap = ymap .. '      <numChildren value="0" />\n'
        ymap = ymap .. '      <priorityLevel>PRI_REQUIRED</priorityLevel>\n'
        ymap = ymap .. '      <extensions />\n'
        ymap = ymap .. '      <ambientOcclusionMultiplier value="255" />\n'
        ymap = ymap .. '      <artificialAmbientOcclusion value="255" />\n'
        ymap = ymap .. '      <tintValue value="0" />\n'
        ymap = ymap .. '    </Item>\n'
    end
    
    ymap = ymap .. '  </entities>\n'
    ymap = ymap .. '  <containerLods itemType="rage__fwContainerLodDef" />\n'
    ymap = ymap .. '  <boxOccluders itemType="BoxOccluder" />\n'
    ymap = ymap .. '  <occludeModels itemType="OccludeModel" />\n'
    ymap = ymap .. '  <physicsDictionaries />\n'
    ymap = ymap .. '  <instancedData>\n'
    ymap = ymap .. '    <ImapLink />\n'
    ymap = ymap .. '    <PropInstanceList itemType="rage__fwPropInstanceListDef" />\n'
    ymap = ymap .. '    <GrassInstanceList itemType="rage__fwGrassInstanceListDef" />\n'
    ymap = ymap .. '  </instancedData>\n'
    ymap = ymap .. '  <timeCycleModifiers itemType="CTimeCycleModifier" />\n'
    ymap = ymap .. '  <carGenerators itemType="CCarGen" />\n'
    ymap = ymap .. '  <LODLightsSOA>\n'
    ymap = ymap .. '    <direction itemType="FloatXYZ" />\n'
    ymap = ymap .. '    <falloff />\n'
    ymap = ymap .. '    <falloffExponent />\n'
    ymap = ymap .. '    <timeAndStateFlags />\n'
    ymap = ymap .. '    <hash />\n'
    ymap = ymap .. '    <coneInnerAngle />\n'
    ymap = ymap .. '    <coneOuterAngleOrCapExt />\n'
    ymap = ymap .. '    <coronaIntensity />\n'
    ymap = ymap .. '  </LODLightsSOA>\n'
    ymap = ymap .. '  <DistantLODLightsSOA>\n'
    ymap = ymap .. '    <position itemType="FloatXYZ" />\n'
    ymap = ymap .. '    <RGBI />\n'
    ymap = ymap .. '    <numStreetLights value="0" />\n'
    ymap = ymap .. '    <category value="0" />\n'
    ymap = ymap .. '  </DistantLODLightsSOA>\n'
    ymap = ymap .. '  <block>\n'
    ymap = ymap .. '    <version value="0" />\n'
    ymap = ymap .. '    <flags value="0" />\n'
    ymap = ymap .. '    <name>' .. project[1].name .. '</name>\n'
    ymap = ymap .. '    <exportedBy>DarkRoses MapBuilder</exportedBy>\n'
    ymap = ymap .. '    <owner></owner>\n'
    ymap = ymap .. '    <time>' .. os.date("%d %B %Y %H:%M") .. '</time>\n'
    ymap = ymap .. '  </block>\n'
    ymap = ymap .. '</CMapData>'
    
    -- Save to file - both .ymap and .xml
    local resourceName = GetCurrentResourceName()
    local exportPath = GetResourcePath(resourceName) .. '/exports/'
    
    -- Sanitize filename: remove special characters and spaces
    local fileName = project[1].name:gsub("[^%w_%-]", "_")
    fileName = fileName:gsub("^_+", ""):gsub("_+$", "") -- Remove leading/trailing underscores
    if fileName == "" then fileName = "export" end
    
    local ymapPath = exportPath .. fileName .. '.ymap'
    local xmlPath = exportPath .. fileName .. '.xml'
    
    -- Create exports directory if it doesn't exist
    os.execute('mkdir "' .. exportPath:gsub("/", "\\") .. '" 2>nul')
    
    local savedFiles = {}
    local errors = {}
    
    -- Save .ymap file (for FiveM streaming)
    local ymapFile, ymapErr = io.open(ymapPath, 'w')
    if ymapFile then
        ymapFile:write(ymap)
        ymapFile:close()
        table.insert(savedFiles, fileName .. '.ymap')
        if Config.Debug then
            DebugPrint(string.format("^2[DEBUG] YMAP saved: %s^0", ymapPath))
        end
    else
        table.insert(errors, 'YMAP: ' .. tostring(ymapErr))
        if Config.Debug then
            DebugPrint(string.format("^1[DEBUG] Failed to save YMAP: %s^0", tostring(ymapErr)))
        end
    end
    
    -- Save .xml file (for CodeWalker)
    local xmlFile, xmlErr = io.open(xmlPath, 'w')
    if xmlFile then
        xmlFile:write(ymap) -- Same content, different extension
        xmlFile:close()
        table.insert(savedFiles, fileName .. '.xml')
        if Config.Debug then
            DebugPrint(string.format("^2[DEBUG] XML saved: %s^0", xmlPath))
        end
    else
        table.insert(errors, 'XML: ' .. tostring(xmlErr))
        if Config.Debug then
            DebugPrint(string.format("^1[DEBUG] Failed to save XML: %s^0", tostring(xmlErr)))
        end
    end
    
    -- Return result
    local success = #savedFiles > 0
    return {
        success = success,
        ymap = ymap,
        projectName = project[1].name,
        objectCount = #objects,
        savedFiles = savedFiles,
        errors = errors
    }
end)

