-- ====================================================
-- ============= Datenbank-Initialisierung =============
-- ====================================================
-- Diese Datei erstellt automatisch alle benötigten
-- Tabellen beim Server-Start.
-- Kein manuelles SQL-Import mehr nötig!
-- ====================================================

Database = {}

-- Hauptfunktion: Initialisiert alle Tabellen
function Database.Initialize()
    if Config.Debug then
        print("^3[CRAFTING DB] Starte Datenbank-Initialisierung...^7")
    end
    
    -- Erstelle Tabellen in der richtigen Reihenfolge
    Database.CreatePlayerRecipesTable()
    Database.CreatePlacedWorkbenchesTable()
end

-- Tabelle: player_recipes
function Database.CreatePlayerRecipesTable()
    MySQL.Async.execute([[
        CREATE TABLE IF NOT EXISTS `player_recipes` (
            `id` INT AUTO_INCREMENT PRIMARY KEY,
            `identifier` VARCHAR(50) NOT NULL,
            `recipe` VARCHAR(50) NOT NULL,
            `learned_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            `has_crafted` TINYINT(1) NOT NULL DEFAULT 0,
            UNIQUE KEY `unique_recipe` (`identifier`, `recipe`),
            KEY `idx_identifier` (`identifier`),
            KEY `idx_recipe` (`recipe`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
    ]], {}, function(success)
        if Config.Debug then
            print("^2[CRAFTING DB] ✓ Tabelle 'player_recipes' erstellt/geprüft^7")
        end
    end)
end

-- Tabelle: placed_workbenches (mit integrierter Haltbarkeit)
function Database.CreatePlacedWorkbenchesTable()
    MySQL.Async.execute([[
            CREATE TABLE IF NOT EXISTS `placed_workbenches` (
                `id` INT AUTO_INCREMENT PRIMARY KEY,
                `unique_id` VARCHAR(100) NOT NULL,
                `workbench_type` VARCHAR(50) NOT NULL,
                `owner_identifier` VARCHAR(50) NOT NULL,
                `coords` LONGTEXT NOT NULL,
                `heading` FLOAT NOT NULL,
                `object_id` INT DEFAULT NULL COMMENT 'MapBuilder ObjectId (workbench_id)',
                `uses_count` INT DEFAULT 0 COMMENT 'Anzahl der Nutzungen',
                `is_broken` TINYINT(1) DEFAULT 0 COMMENT 'Werkbank kaputt?',
                `level` INT DEFAULT 1 COMMENT 'Upgrade-Level (1-3)',
                `is_active` TINYINT(1) NOT NULL DEFAULT 1,
                `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
                `removed_at` TIMESTAMP NULL DEFAULT NULL,
                UNIQUE KEY `unique_id` (`unique_id`),
                KEY `idx_owner` (`owner_identifier`),
                KEY `idx_active` (`is_active`),
                KEY `idx_type` (`workbench_type`),
                KEY `idx_object_id` (`object_id`),
                KEY `idx_broken` (`is_broken`),
                KEY `idx_level` (`level`)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
    ]], {}, function(success)
        if Config.Debug then
            print("^2[CRAFTING DB] ✓ Tabelle 'placed_workbenches' erstellt/geprüft^7")
        end
        
        -- Update für bestehende Installationen
        Database.UpdatePlacedWorkbenchesTable()
    end)
end

-- Update: placed_workbenches (für bestehende Installationen)
function Database.UpdatePlacedWorkbenchesTable()
    -- Entferne alte durability_data Spalte (falls vorhanden)
    MySQL.Async.fetchScalar('SHOW COLUMNS FROM placed_workbenches LIKE "durability_data"', {}, function(result)
        if result then
            MySQL.Async.execute('ALTER TABLE placed_workbenches DROP COLUMN durability_data', {}, function()
                if Config.Debug then
                    print("^3[CRAFTING DB] ⚡ Alte durability_data-Spalte entfernt^7")
                end
            end)
        end
    end)
    
    -- Entferne alte entity_net_id Spalte (falls vorhanden)
    MySQL.Async.fetchScalar('SHOW COLUMNS FROM placed_workbenches LIKE "entity_net_id"', {}, function(result)
        if result then
            MySQL.Async.execute('ALTER TABLE placed_workbenches DROP COLUMN entity_net_id', {}, function()
                if Config.Debug then
                    print("^3[CRAFTING DB] ⚡ Alte entity_net_id-Spalte entfernt^7")
                end
            end)
        end
    end)
    
    -- Füge uses_count Spalte hinzu (falls nicht vorhanden)
    MySQL.Async.fetchScalar('SHOW COLUMNS FROM placed_workbenches LIKE "uses_count"', {}, function(result)
        if not result then
            MySQL.Async.execute([[
                ALTER TABLE placed_workbenches 
                ADD COLUMN uses_count INT DEFAULT 0 COMMENT 'Anzahl der Nutzungen' AFTER object_id
            ]], {}, function()
                if Config.Debug then
                    print("^3[CRAFTING DB] ⚡ uses_count-Spalte zu 'placed_workbenches' hinzugefügt^7")
                end
            end)
        end
    end)
    
    -- Füge is_broken Spalte hinzu (falls nicht vorhanden)
    MySQL.Async.fetchScalar('SHOW COLUMNS FROM placed_workbenches LIKE "is_broken"', {}, function(result)
        if not result then
            MySQL.Async.execute([[
                ALTER TABLE placed_workbenches 
                ADD COLUMN is_broken TINYINT(1) DEFAULT 0 COMMENT 'Werkbank kaputt?' AFTER uses_count
            ]], {}, function()
                if Config.Debug then
                    print("^3[CRAFTING DB] ⚡ is_broken-Spalte zu 'placed_workbenches' hinzugefügt^7")
                end
            end)
        end
    end)
    
    -- Füge level Spalte hinzu (falls nicht vorhanden)
    MySQL.Async.fetchScalar('SHOW COLUMNS FROM placed_workbenches LIKE "level"', {}, function(result)
        if not result then
            MySQL.Async.execute([[
                ALTER TABLE placed_workbenches 
                ADD COLUMN level INT DEFAULT 1 COMMENT 'Upgrade-Level (1-3)' AFTER is_broken
            ]], {}, function()
                if Config.Debug then
                    print("^3[CRAFTING DB] ⚡ level-Spalte zu 'placed_workbenches' hinzugefügt^7")
                end
            end)
        end
    end)
    
    -- Prüfe und erstelle Indizes (falls nicht vorhanden)
    Citizen.Wait(500) -- Kurze Verzögerung damit Spalten zuerst erstellt werden
    
    -- Index für is_broken
    MySQL.Async.fetchScalar('SHOW INDEX FROM placed_workbenches WHERE Key_name = "idx_broken"', {}, function(result)
        if not result then
            MySQL.Async.execute('ALTER TABLE placed_workbenches ADD INDEX idx_broken (is_broken)', {}, function()
                if Config.Debug then
                    print("^3[CRAFTING DB] ⚡ Index 'idx_broken' zu 'placed_workbenches' hinzugefügt^7")
                end
            end)
        end
    end)
    
    -- Index für level
    MySQL.Async.fetchScalar('SHOW INDEX FROM placed_workbenches WHERE Key_name = "idx_level"', {}, function(result)
        if not result then
            MySQL.Async.execute('ALTER TABLE placed_workbenches ADD INDEX idx_level (level)', {}, function()
                if Config.Debug then
                    print("^3[CRAFTING DB] ⚡ Index 'idx_level' zu 'placed_workbenches' hinzugefügt^7")
                end
            end)
        end
    end)
end

-- Datenbank-Statistiken anzeigen (Optional, für Debug)
function Database.ShowStatistics()
    if not Config.Debug then return end
    
    -- Anzahl Rezepte
    MySQL.Async.fetchScalar('SELECT COUNT(*) FROM player_recipes', {}, function(count)
        print("^3[CRAFTING DB] 📊 Gespeicherte Rezepte: " .. (count or 0) .. "^7")
    end)
    
    -- Anzahl platzierte Werkbänke
    MySQL.Async.fetchScalar('SELECT COUNT(*) FROM placed_workbenches WHERE is_active = 1', {}, function(count)
        print("^3[CRAFTING DB] 📊 Aktive platzierte Werkbänke: " .. (count or 0) .. "^7")
    end)
    
    -- Anzahl kaputte Werkbänke
    MySQL.Async.fetchScalar('SELECT COUNT(*) FROM placed_workbenches WHERE is_broken = 1 AND is_active = 1', {}, function(count)
        print("^3[CRAFTING DB] 📊 Kaputte Werkbänke: " .. (count or 0) .. "^7")
    end)
end

-- Datenbank-Wartung (Optional)
function Database.Maintenance()
    if not Config.Debug then return end
    
    print("^3[CRAFTING DB] 🔧 Starte Datenbank-Wartung...^7")
    
    -- Lösche inaktive Werkbänke älter als 30 Tage
    MySQL.Async.execute([[
        DELETE FROM placed_workbenches 
        WHERE is_active = 0 
        AND removed_at < DATE_SUB(NOW(), INTERVAL 30 DAY)
    ]], {}, function(affectedRows)
        if affectedRows > 0 then
            print("^3[CRAFTING DB] 🗑️ " .. affectedRows .. " alte Werkbänke gelöscht^7")
        end
    end)
    
    -- Optimiere Tabellen
    MySQL.Async.execute('OPTIMIZE TABLE player_recipes, placed_workbenches', {}, function()
        print("^2[CRAFTING DB] ✓ Tabellen optimiert^7")
    end)
end

-- Export für andere Resources
return Database

