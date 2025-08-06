-- ====================================================
-- ======= Items für platzierbare Workbenches ========
-- ====================================================

-- Hauptworkbench-Items (für Tgiann_Inventory)
INSERT INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `type`, `useable`, `shouldClose`, `combinable`, `description`) VALUES
('werkbank_waffen', 'Tragbare Waffenwerkbank', 5000, 0, 1, 'item_standard', 1, 1, NULL, 'Eine tragbare Werkbank zum Herstellen von Waffen und Waffenteilen. Kann überall aufgestellt werden.'),
('werkbank_chemie', 'Tragbares Chemielabor', 7500, 0, 1, 'item_standard', 1, 1, NULL, 'Ein mobiles Chemielabor für die Herstellung von chemischen Verbindungen. Vorsicht beim Transport!'),
('werkbank_elektronik', 'Tragbare Elektronik-Werkbank', 4000, 0, 1, 'item_standard', 1, 1, NULL, 'Eine kompakte Werkbank für elektronische Arbeiten. Ideal für unterwegs.');

-- Reparatur-Items
INSERT INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `type`, `useable`, `shouldClose`, `combinable`, `description`) VALUES
('reparatur_kit_basic', 'Basis Reparaturkit', 500, 0, 1, 'item_standard', 1, 1, NULL, 'Grundlegende Werkzeuge zur Reparatur von Werkbänken. Erfolgsrate: 80%'),
('reparatur_kit_advanced', 'Erweiterte Reparaturset', 750, 0, 1, 'item_standard', 1, 1, NULL, 'Hochwertige Werkzeuge für umfassende Reparaturen. Erfolgsrate: 95%'),
('reparatur_kit_professional', 'Profi Reparaturkit', 1000, 0, 1, 'item_standard', 1, 1, NULL, 'Professionelle Ausrüstung für vollständige Werkbank-Reparaturen. Erfolgsrate: 100%');

-- Upgrade-Items
INSERT INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `type`, `useable`, `shouldClose`, `combinable`, `description`) VALUES
('effizienz_upgrade', 'Effizienz-Modifikation', 200, 0, 1, 'item_standard', 1, 1, NULL, 'Verbessert die Arbeitsgeschwindigkeit der Werkbank um 25%. Erhöht jedoch den Verschleiß.'),
('haltbarkeit_upgrade', 'Haltbarkeits-Modifikation', 300, 0, 1, 'item_standard', 1, 1, NULL, 'Verstärkt die Werkbank-Struktur und erhöht die Haltbarkeit um 50%.'),
('praezision_upgrade', 'Präzisions-Modifikation', 250, 0, 1, 'item_standard', 1, 1, NULL, 'Verbessert die Präzision der Werkbank und erhöht die Erfolgsrate um 10%.'),
('upgrade_werkzeug', 'Upgrade-Werkzeug', 150, 0, 1, 'item_standard', 0, 1, NULL, 'Spezielles Werkzeug zum Installieren von Werkbank-Upgrades.');

-- Sicherheits-Items
INSERT INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `type`, `useable`, `shouldClose`, `combinable`, `description`) VALUES
('werkbank_schloss', 'Werkbank-Schloss', 100, 0, 1, 'item_standard', 1, 1, NULL, 'Sichert deine Werkbank vor unbefugtem Zugriff. Kann aufgebrochen werden.'),
('werkbank_schluessel', 'Werkbank-Schlüssel', 10, 0, 1, 'item_standard', 1, 1, NULL, 'Schlüssel für eine verschlossene Werkbank. Handle ihn mit Bedacht!');

-- Beweis-Items (für Polizei-Integration)
INSERT INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `type`, `useable`, `shouldClose`, `combinable`, `description`) VALUES
('beweis_workbench', 'Werkbank-Beweis', 50, 0, 1, 'item_standard', 0, 1, NULL, 'Beweisstück einer beschlagnahmten illegalen Werkbank.');

-- Crafting-Materialien für Werkbänke
INSERT INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `type`, `useable`, `shouldClose`, `combinable`, `description`) VALUES
('werkbank_rahmen', 'Werkbank-Rahmen', 2000, 0, 1, 'item_standard', 0, 1, NULL, 'Stabiler Metallrahmen als Basis für eine tragbare Werkbank.'),
('werkzeug_satz', 'Werkzeug-Satz', 800, 0, 1, 'item_standard', 0, 1, NULL, 'Vollständiger Satz professioneller Werkzeuge.'),
('elektronik_komponenten', 'Elektronik-Komponenten', 300, 0, 1, 'item_standard', 0, 1, NULL, 'Verschiedene elektronische Bauteile für Werkbank-Steuerungen.'),
('verstärkungsplatte', 'Verstärkungsplatte', 500, 0, 1, 'item_standard', 0, 1, NULL, 'Metallplatte zur Verstärkung von Werkbank-Strukturen.'),
('scharniere_set', 'Scharniere-Set', 150, 0, 1, 'item_standard', 0, 1, NULL, 'Hochwertige Scharniere für klappbare Werkbank-Teile.');

-- Chemie-spezifische Items
INSERT INTO `items` (`name`, `label`, `weight`, `rare`, `can_remove`, `type`, `useable`, `shouldClose`, `combinable`, `description`) VALUES
('chemie_brenner', 'Chemie-Brenner', 400, 0, 1, 'item_standard', 0, 1, NULL, 'Tragbarer Brenner für chemische Prozesse.'),
('reagenzglas_set', 'Reagenzglas-Set', 200, 0, 1, 'item_standard', 0, 1, NULL, 'Set aus verschiedenen Reagenzgläsern und Bechern.'),
('destillier_setup', 'Destillier-Aufbau', 600, 0, 1, 'item_standard', 0, 1, NULL, 'Kompakter Destillierapparat für mobile Labore.'),
('schutzausruestung_chemie', 'Chemie-Schutzausrüstung', 300, 0, 1, 'item_standard', 0, 1, NULL, 'Schutzbrille und Handschuhe für sicheres Arbeiten.');

-- Update bestehende Datenbank-Struktur für Metadaten-Support (Tgiann_Inventory)
ALTER TABLE `items` ADD COLUMN IF NOT EXISTS `metadata` LONGTEXT NULL DEFAULT NULL;
ALTER TABLE `items` ADD COLUMN IF NOT EXISTS `stack` TINYINT(1) NOT NULL DEFAULT 1;
ALTER TABLE `items` ADD COLUMN IF NOT EXISTS `close` TINYINT(1) NOT NULL DEFAULT 1;

-- Crafting-Rezepte für Werkbänke (erweitert die bestehenden Rezepte)
-- Diese werden zur config.lua hinzugefügt, hier als Referenz:

/*
-- Beispiel-Rezepte für Werkbank-Herstellung:

["werkbank_waffen"] = {
    label = "Tragbare Waffenwerkbank",
    ingredients = {
        {item = "werkbank_rahmen", amount = 1},
        {item = "werkzeug_satz", amount = 1},
        {item = "elektronik_komponenten", amount = 2},
        {item = "verstärkungsplatte", amount = 3}
    },
    time = 120, -- 2 Minuten
    output = {item = "werkbank_waffen", amount = 1},
    requiresRecipe = true,
    showAlways = false,
    durabilityImpact = 0, -- Herstellung verursacht keinen Verschleiß
    animation = {
        dict = "anim@heists@fleeca_bank@drilling",
        anim = "drill_straight_fail",
        flag = 16
    }
},

["werkbank_chemie"] = {
    label = "Tragbares Chemielabor", 
    ingredients = {
        {item = "werkbank_rahmen", amount = 1},
        {item = "chemie_brenner", amount = 2},
        {item = "reagenzglas_set", amount = 1},
        {item = "destillier_setup", amount = 1},
        {item = "schutzausruestung_chemie", amount = 1}
    },
    time = 180, -- 3 Minuten
    output = {item = "werkbank_chemie", amount = 1},
    requiresRecipe = true,
    showAlways = false,
    durabilityImpact = 0,
    animation = {
        dict = "anim@amb@business@coc@coc_unpack_cut_left@",
        anim = "coc_unpack_cut_intro",
        flag = 16
    }
},

["werkbank_elektronik"] = {
    label = "Tragbare Elektronik-Werkbank",
    ingredients = {
        {item = "werkbank_rahmen", amount = 1},
        {item = "elektronik_komponenten", amount = 5},
        {item = "werkzeug_satz", amount = 1},
        {item = "scharniere_set", amount = 2}
    },
    time = 90, -- 1.5 Minuten
    output = {item = "werkbank_elektronik", amount = 1},
    requiresRecipe = true,
    showAlways = false,
    durabilityImpact = 0,
    animation = {
        scenario = "PROP_HUMAN_BUM_BIN"
    }
}
*/

-- Statistik-Tabelle für Workbench-Tracking
CREATE TABLE IF NOT EXISTS `workbench_statistics` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `workbench_id` varchar(100) NOT NULL,
  `workbench_type` varchar(50) NOT NULL,
  `owner_identifier` varchar(50) NOT NULL,
  `action_type` enum('placed','picked_up','used','repaired','upgraded','broken') NOT NULL,
  `location_x` float DEFAULT NULL,
  `location_y` float DEFAULT NULL,
  `location_z` float DEFAULT NULL,
  `recipe_name` varchar(50) DEFAULT NULL,
  `item_crafted` varchar(50) DEFAULT NULL,
  `durability_before` int(11) DEFAULT NULL,
  `durability_after` int(11) DEFAULT NULL,
  `metadata` LONGTEXT DEFAULT NULL,
  `timestamp` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_workbench_id` (`workbench_id`),
  KEY `idx_owner` (`owner_identifier`),
  KEY `idx_action_type` (`action_type`),
  KEY `idx_timestamp` (`timestamp`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Workbench-Ownership Tabelle
CREATE TABLE IF NOT EXISTS `workbench_ownership` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `workbench_id` varchar(100) NOT NULL,
  `owner_identifier` varchar(50) NOT NULL,
  `shared_users` LONGTEXT DEFAULT NULL, -- JSON Array der geteilten Nutzer
  `permissions` LONGTEXT DEFAULT NULL, -- JSON Object der Berechtigungen
  `is_locked` tinyint(1) DEFAULT 0,
  `lock_code` varchar(10) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `workbench_id` (`workbench_id`),
  KEY `idx_owner` (`owner_identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Upgrade-Tracking Tabelle  
CREATE TABLE IF NOT EXISTS `workbench_upgrades` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `workbench_id` varchar(100) NOT NULL,
  `upgrade_type` varchar(50) NOT NULL,
  `upgrade_data` LONGTEXT DEFAULT NULL, -- JSON mit Upgrade-Details
  `installed_by` varchar(50) NOT NULL,
  `installed_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_workbench_id` (`workbench_id`),
  KEY `idx_upgrade_type` (`upgrade_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Views für bessere Performance bei Abfragen
CREATE OR REPLACE VIEW `workbench_summary` AS
SELECT 
    wo.workbench_id,
    wo.owner_identifier,
    wd.uses_count,
    wd.is_broken,
    COUNT(wu.id) as upgrade_count,
    wo.is_locked,
    MAX(ws.timestamp) as last_activity
FROM workbench_ownership wo
LEFT JOIN workbench_durability wd ON wo.workbench_id = wd.entity_net_id
LEFT JOIN workbench_upgrades wu ON wo.workbench_id = wu.workbench_id  
LEFT JOIN workbench_statistics ws ON wo.workbench_id = ws.workbench_id
GROUP BY wo.workbench_id;

-- Index-Optimierungen
CREATE INDEX IF NOT EXISTS `idx_workbench_statistics_composite` ON `workbench_statistics` (`workbench_id`, `action_type`, `timestamp`);
CREATE INDEX IF NOT EXISTS `idx_workbench_durability_composite` ON `workbench_durability` (`entity_net_id`, `is_broken`, `uses_count`);