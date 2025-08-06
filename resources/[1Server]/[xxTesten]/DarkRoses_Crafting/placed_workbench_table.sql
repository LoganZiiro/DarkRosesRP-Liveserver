-- SCHNELL-FIX: Diese Tabelle manuell in die Datenbank einfügen

CREATE TABLE IF NOT EXISTS `placed_workbenches` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `unique_id` varchar(100) NOT NULL,
  `workbench_type` varchar(50) NOT NULL,
  `owner_identifier` varchar(50) NOT NULL,
  `coords` LONGTEXT NOT NULL,
  `heading` float NOT NULL,
  `durability_data` LONGTEXT NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `removed_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_id` (`unique_id`),
  KEY `idx_owner` (`owner_identifier`),
  KEY `idx_active` (`is_active`),
  KEY `idx_type` (`workbench_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;