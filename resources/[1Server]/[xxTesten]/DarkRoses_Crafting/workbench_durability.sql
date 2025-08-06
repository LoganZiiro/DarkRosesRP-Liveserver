-- ====================================================
-- ======= Workbench-Haltbarkeitssystem Datenbank =======
-- ====================================================

-- Erstelle die Tabelle für Workbench-Haltbarkeit
CREATE TABLE IF NOT EXISTS `workbench_durability` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `entity_net_id` int(11) NOT NULL,
  `uses_count` int(11) NOT NULL DEFAULT 0,
  `is_broken` tinyint(1) NOT NULL DEFAULT 0,
  `station_type` varchar(50) DEFAULT NULL,
  `last_used_by` varchar(50) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `entity_net_id` (`entity_net_id`),
  KEY `idx_broken` (`is_broken`),
  KEY `idx_station_type` (`station_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Erweitere die bestehende player_recipes Tabelle um zusätzliche Felder (optional)
ALTER TABLE `player_recipes` 
ADD COLUMN IF NOT EXISTS `times_crafted` int(11) DEFAULT 0,
ADD COLUMN IF NOT EXISTS `last_crafted` timestamp NULL DEFAULT NULL;

-- Index für bessere Performance
CREATE INDEX IF NOT EXISTS `idx_player_recipes_identifier` ON `player_recipes` (`identifier`);
CREATE INDEX IF NOT EXISTS `idx_player_recipes_recipe` ON `player_recipes` (`recipe`);

-- Beispiel-Daten (optional für Tests)
-- INSERT INTO `workbench_durability` (`entity_net_id`, `uses_count`, `is_broken`, `station_type`) VALUES
-- (12345, 5, 0, 'waffentisch'),
-- (12346, 22, 1, 'waffentisch');