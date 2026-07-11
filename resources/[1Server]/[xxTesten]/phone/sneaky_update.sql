-- Sneaky (Snake) Game SQL (Highscores + Leaderboard)
-- Diese Datei erstellt die Tabelle fuer das Sneaky-Spiel.
-- Einfach einmalig in der Datenbank ausfuehren.

CREATE TABLE IF NOT EXISTS `homelands_sneaky_scores` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `best_score` int(11) NOT NULL DEFAULT 0,
  `games` int(11) NOT NULL DEFAULT 0,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_sneaky_identifier` (`identifier`),
  KEY `best_score` (`best_score`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Fertig!
--
-- Features:
-- Sneaky-Spiel (Snake-artig): Schlange wird per Swipe gesteuert
-- Ab und zu spawnt ein Kreissaegeblatt -> beruehren = sofort Game Over
-- Leaderboard mit Top 10 + eigener Platzierung
