CREATE TABLE IF NOT EXISTS `player_recipes` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` varchar(50) NOT NULL,
  `recipe` varchar(50) NOT NULL,
  `learned_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `has_crafted` tinyint(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `identifier_recipe` (`identifier`,`recipe`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;