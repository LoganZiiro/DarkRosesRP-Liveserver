local function createDatabaseTable()
    local resourceName = GetCurrentResourceName()
    
    -- Create projects table
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS `map_builder_projects` (
            `id` int(11) NOT NULL AUTO_INCREMENT,
            `name` varchar(100) NOT NULL,
            `description` text DEFAULT NULL,
            `created_by` varchar(50) NOT NULL,
            `render_enabled` tinyint(1) DEFAULT 1,
            `created_at` timestamp DEFAULT CURRENT_TIMESTAMP,
            `updated_at` timestamp DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
            PRIMARY KEY (`id`),
            UNIQUE KEY `name` (`name`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]], {}, function(projectResult)
        if projectResult then
            -- Check for render_enabled column
            MySQL.query([[
                SELECT COLUMN_NAME 
                FROM INFORMATION_SCHEMA.COLUMNS 
                WHERE TABLE_SCHEMA = DATABASE() 
                AND TABLE_NAME = 'map_builder_projects' 
                AND COLUMN_NAME = 'render_enabled'
            ]], {}, function(renderEnabledResult)
                if renderEnabledResult and #renderEnabledResult == 0 then
                    MySQL.query('ALTER TABLE map_builder_projects ADD COLUMN render_enabled TINYINT(1) DEFAULT 1', {}, function(alterResult)
                        if alterResult then
                            DebugPrint('^2['..resourceName..']^7 Added render_enabled column to projects table.')
                        else
                            DebugPrint('^1['..resourceName..']^7 Failed to add render_enabled column.')
                        end
                    end)
                end
            end)
            DebugPrint('^2['..resourceName..']^7 Projects table verified.')
        else
            DebugPrint('^1['..resourceName..']^7 Failed to create projects table.')
        end
    end)
    
    -- Create synced_objects table (without foreign key first)
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS `synced_objects` (
            `id` int(11) NOT NULL AUTO_INCREMENT,
            `model` varchar(100) NOT NULL,
            `posX` decimal(10,5) NOT NULL,
            `posY` decimal(10,5) NOT NULL,
            `posZ` decimal(10,5) NOT NULL,
            `rotX` decimal(10,5) NOT NULL,
            `rotY` decimal(10,5) NOT NULL,
            `rotZ` decimal(10,5) NOT NULL,
            `identifier` varchar(50) DEFAULT NULL,
            `sceneType` varchar(50) DEFAULT NULL,
            `expiryTime` int(11) DEFAULT NULL,
            `project_id` int(11) DEFAULT NULL,
            `permission_type` varchar(20) DEFAULT NULL,
            `permission_job` varchar(50) DEFAULT NULL,
            `created_by_job` varchar(50) DEFAULT NULL,
            `created_at` timestamp DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (`id`),
            KEY `project_id` (`project_id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]], {}, function(result)
        if result then
            -- Check for expiryTime column
            MySQL.query([[
                SELECT COLUMN_NAME 
                FROM INFORMATION_SCHEMA.COLUMNS 
                WHERE TABLE_SCHEMA = DATABASE() 
                AND TABLE_NAME = 'synced_objects' 
                AND COLUMN_NAME = 'expiryTime'
            ]], {}, function(columnResult)
                if columnResult and #columnResult == 0 then
                    MySQL.query('ALTER TABLE synced_objects ADD COLUMN expiryTime INT(11) DEFAULT NULL', {}, function(alterResult)
                        if alterResult then
                            DebugPrint('^2['..resourceName..']^7 Added expiryTime column to existing table.')
                        else
                            DebugPrint('^1['..resourceName..']^7 Failed to add expiryTime column.')
                        end
                    end)
                end
            end)
            
            -- Check for project_id column
            MySQL.query([[
                SELECT COLUMN_NAME 
                FROM INFORMATION_SCHEMA.COLUMNS 
                WHERE TABLE_SCHEMA = DATABASE() 
                AND TABLE_NAME = 'synced_objects' 
                AND COLUMN_NAME = 'project_id'
            ]], {}, function(projectIdResult)
                if projectIdResult and #projectIdResult == 0 then
                    MySQL.query('ALTER TABLE synced_objects ADD COLUMN project_id INT(11) DEFAULT NULL', {}, function(alterResult)
                        if alterResult then
                            DebugPrint('^2['..resourceName..']^7 Added project_id column to existing table.')
                        else
                            DebugPrint('^1['..resourceName..']^7 Failed to add project_id column.')
                        end
                    end)
                end
            end)
            
            -- Check for permission_type column
            MySQL.query([[
                SELECT COLUMN_NAME 
                FROM INFORMATION_SCHEMA.COLUMNS 
                WHERE TABLE_SCHEMA = DATABASE() 
                AND TABLE_NAME = 'synced_objects' 
                AND COLUMN_NAME = 'permission_type'
            ]], {}, function(permTypeResult)
                if permTypeResult and #permTypeResult == 0 then
                    MySQL.query('ALTER TABLE synced_objects ADD COLUMN permission_type VARCHAR(20) DEFAULT NULL', {}, function(alterResult)
                        if alterResult then
                            DebugPrint('^2['..resourceName..']^7 Added permission_type column to existing table.')
                        else
                            DebugPrint('^1['..resourceName..']^7 Failed to add permission_type column.')
                        end
                    end)
                end
            end)
            
            -- Check for permission_job column
            MySQL.query([[
                SELECT COLUMN_NAME 
                FROM INFORMATION_SCHEMA.COLUMNS 
                WHERE TABLE_SCHEMA = DATABASE() 
                AND TABLE_NAME = 'synced_objects' 
                AND COLUMN_NAME = 'permission_job'
            ]], {}, function(permJobResult)
                if permJobResult and #permJobResult == 0 then
                    MySQL.query('ALTER TABLE synced_objects ADD COLUMN permission_job VARCHAR(50) DEFAULT NULL', {}, function(alterResult)
                        if alterResult then
                            DebugPrint('^2['..resourceName..']^7 Added permission_job column to existing table.')
                        else
                            DebugPrint('^1['..resourceName..']^7 Failed to add permission_job column.')
                        end
                    end)
                end
            end)
            
            -- Check for created_by_job column
            MySQL.query([[
                SELECT COLUMN_NAME 
                FROM INFORMATION_SCHEMA.COLUMNS 
                WHERE TABLE_SCHEMA = DATABASE() 
                AND TABLE_NAME = 'synced_objects' 
                AND COLUMN_NAME = 'created_by_job'
            ]], {}, function(createdJobResult)
                if createdJobResult and #createdJobResult == 0 then
                    MySQL.query('ALTER TABLE synced_objects ADD COLUMN created_by_job VARCHAR(50) DEFAULT NULL', {}, function(alterResult)
                        if alterResult then
                            DebugPrint('^2['..resourceName..']^7 Added created_by_job column to existing table.')
                        else
                            DebugPrint('^1['..resourceName..']^7 Failed to add created_by_job column.')
                        end
                    end)
                end
            end)
            
            -- Check for hasCollision column
            MySQL.query([[
                SELECT COLUMN_NAME 
                FROM INFORMATION_SCHEMA.COLUMNS 
                WHERE TABLE_SCHEMA = DATABASE() 
                AND TABLE_NAME = 'synced_objects' 
                AND COLUMN_NAME = 'hasCollision'
            ]], {}, function(hasCollisionResult)
                if hasCollisionResult and #hasCollisionResult == 0 then
                    MySQL.query('ALTER TABLE synced_objects ADD COLUMN hasCollision TINYINT(1) DEFAULT 1', {}, function(alterResult)
                        if alterResult then
                            DebugPrint('^2['..resourceName..']^7 Added hasCollision column to existing table.')
                        else
                            DebugPrint('^1['..resourceName..']^7 Failed to add hasCollision column.')
                        end
                    end)
                end
            end)
            
            -- Check for isFrozen column
            MySQL.query([[
                SELECT COLUMN_NAME 
                FROM INFORMATION_SCHEMA.COLUMNS 
                WHERE TABLE_SCHEMA = DATABASE() 
                AND TABLE_NAME = 'synced_objects' 
                AND COLUMN_NAME = 'isFrozen'
            ]], {}, function(isFrozenResult)
                if isFrozenResult and #isFrozenResult == 0 then
                    MySQL.query('ALTER TABLE synced_objects ADD COLUMN isFrozen TINYINT(1) DEFAULT 1', {}, function(alterResult)
                        if alterResult then
                            DebugPrint('^2['..resourceName..']^7 Added isFrozen column to existing table.')
                        else
                            DebugPrint('^1['..resourceName..']^7 Failed to add isFrozen column.')
                        end
                    end)
                end
            end)
            
            -- Clean up any corrupt entries (objects with NULL coordinates)
            MySQL.query('DELETE FROM synced_objects WHERE posX IS NULL OR posY IS NULL OR posZ IS NULL', {}, function(cleanupResult)
                if cleanupResult and cleanupResult.affectedRows and cleanupResult.affectedRows > 0 then
                    DebugPrint(string.format('^3['..resourceName..']^7 Cleaned up %d corrupt objects from database.^0', cleanupResult.affectedRows))
                end
            end)
            
            DebugPrint('^2['..resourceName..']^7 Database verification ^2complete^7.')
        else
            DebugPrint('^2['..resourceName..']^7 Database verification ^1failed^7.')
        end
    end)
end

AddEventHandler('onResourceStart', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        createDatabaseTable()
    end
end)