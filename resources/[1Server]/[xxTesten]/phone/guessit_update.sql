-- Guess it ? SQL (Wordle-Spiel: Stats + Leaderboard)
-- Diese Datei erstellt die Tabelle fuer das Guess-it-Spiel.
-- Einfach einmalig in der Datenbank ausfuehren.

CREATE TABLE IF NOT EXISTS `homelands_guessit_scores` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `wins` int(11) NOT NULL DEFAULT 0,
  `losses` int(11) NOT NULL DEFAULT 0,
  `points` int(11) NOT NULL DEFAULT 0,
  `total_tries` int(11) NOT NULL DEFAULT 0,
  `best_tries` int(11) NOT NULL DEFAULT 0,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_guessit_identifier` (`identifier`),
  KEY `points` (`points`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Fertig!
--
-- Features:
-- Wordle-Klon: Errate das 5-Buchstaben-Wort in 6 Versuchen
-- Gruen = richtiger Buchstabe am richtigen Platz, Gelb = falscher Platz
-- Punkte pro Sieg: 7 minus Anzahl Versuche (1 Versuch = 6 Punkte, 6 Versuche = 1 Punkt)
-- Leaderboard mit Top 10 (Punkte, Siege, durchschnittliche Versuche) + eigener Platzierung
