-- Lovely App SQL (Dating-App)
-- Diese Datei erstellt alle Tabellen fuer die Lovely-App.
-- Einfach einmalig in der Datenbank ausfuehren.

-- 1. Profile (ein Profil pro Spieler/Identifier)
CREATE TABLE IF NOT EXISTS `homelands_lovely_profiles` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL,
  `age` int(11) NOT NULL,
  `gender` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL,
  `interested_in` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'everyone',
  `bio` text COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `job` varchar(60) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `photos` longtext COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `interests` text COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `min_age` int(11) DEFAULT 18,
  `max_age` int(11) DEFAULT 99,
  `paused` tinyint(1) DEFAULT 0,
  `last_active` timestamp DEFAULT current_timestamp(),
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_lovely_identifier` (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2. Swipes (like / nope / superlike)
--    seen = hat der Geswipte den Like schon in seinem Likes-Tab gesehen (fuer Badge)
CREATE TABLE IF NOT EXISTS `homelands_lovely_swipes` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `swiper_id` int(11) NOT NULL,
  `target_id` int(11) NOT NULL,
  `action` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL,
  `seen` tinyint(1) DEFAULT 0,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_lovely_swipe` (`swiper_id`, `target_id`),
  KEY `target_id` (`target_id`),
  KEY `created_at` (`created_at`),
  CONSTRAINT `fk_lv_swipes_swiper` FOREIGN KEY (`swiper_id`) REFERENCES `homelands_lovely_profiles`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_lv_swipes_target` FOREIGN KEY (`target_id`) REFERENCES `homelands_lovely_profiles`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 3. Matches (profile_a ist immer die kleinere ID)
CREATE TABLE IF NOT EXISTS `homelands_lovely_matches` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `profile_a` int(11) NOT NULL,
  `profile_b` int(11) NOT NULL,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_lovely_match` (`profile_a`, `profile_b`),
  KEY `profile_b` (`profile_b`),
  CONSTRAINT `fk_lv_matches_a` FOREIGN KEY (`profile_a`) REFERENCES `homelands_lovely_profiles`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_lv_matches_b` FOREIGN KEY (`profile_b`) REFERENCES `homelands_lovely_profiles`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 4. Chat-Nachrichten zwischen Matches
CREATE TABLE IF NOT EXISTS `homelands_lovely_messages` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `match_id` int(11) NOT NULL,
  `sender_id` int(11) NOT NULL,
  `content` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_read` tinyint(1) DEFAULT 0,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `match_id` (`match_id`),
  KEY `sender_id` (`sender_id`),
  CONSTRAINT `fk_lv_messages_match` FOREIGN KEY (`match_id`) REFERENCES `homelands_lovely_matches`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_lv_messages_sender` FOREIGN KEY (`sender_id`) REFERENCES `homelands_lovely_profiles`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Fertig!
--
-- Features:
-- Swipe-Deck mit Like / Nope / Super-Like (3 pro Tag) und Rewind
-- Matches bei gegenseitigem Like inkl. "It's a Match!"-Screen
-- Likes-Tab: sehen, wer dich geliked hat (mit Badge)
-- Chat zwischen Matches mit Ungelesen-Status
-- Profile mit bis zu 6 Fotos, Bio, Job und Interessen
-- Suchfilter: Geschlecht + Altersspanne, Pause-Modus
