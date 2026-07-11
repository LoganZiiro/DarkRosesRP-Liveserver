-- Null App SQL (versteckte Chat-App, erreichbar ueber #06# im Waehlfeld)
-- Diese Datei erstellt alle Tabellen fuer die Null-App.
-- Einfach einmalig in der Datenbank ausfuehren.

-- 1. Nutzer / Aliase (pro Handy-Identifier eine anonyme Identitaet)
--    Standard-Alias ist "Anonymous-<id>", kann in der App geaendert werden.
CREATE TABLE IF NOT EXISTS `homelands_null_users` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `alias` varchar(30) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_null_identifier` (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2. Gruppen
--    WICHTIG: `name` nutzt utf8mb4_bin -> Gross-/Kleinschreibung zaehlt!
--    "Test" und "test" sind zwei verschiedene Gruppen.
CREATE TABLE IF NOT EXISTS `homelands_null_groups` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `password` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `owner_id` int(11) NOT NULL,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_null_group_name` (`name`),
  KEY `owner_id` (`owner_id`),
  CONSTRAINT `fk_null_groups_owner` FOREIGN KEY (`owner_id`) REFERENCES `homelands_null_users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 3. Mitgliedschaften (wer ist in welcher Gruppe, inkl. Lesestand)
CREATE TABLE IF NOT EXISTS `homelands_null_members` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `group_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `last_read` timestamp NOT NULL DEFAULT current_timestamp(),
  `joined_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_null_member` (`group_id`, `user_id`),
  KEY `group_id` (`group_id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `fk_null_members_group` FOREIGN KEY (`group_id`) REFERENCES `homelands_null_groups`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_null_members_user` FOREIGN KEY (`user_id`) REFERENCES `homelands_null_users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 4. Nachrichten
CREATE TABLE IF NOT EXISTS `homelands_null_messages` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `group_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `content` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `group_messages` (`group_id`, `id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `fk_null_messages_group` FOREIGN KEY (`group_id`) REFERENCES `homelands_null_groups`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_null_messages_user` FOREIGN KEY (`user_id`) REFERENCES `homelands_null_users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Fertig!
--
-- Features:
-- Versteckte Seite: #06# im Waehlfeld eingeben -> geheime App-Seite
-- Null: anonymer Gruppenchat (Gruppen erstellen, optional mit Passwort)
-- Beitritt nur mit exaktem Gruppennamen (Gross-/Kleinschreibung zaehlt!)
-- Anonyme Aliase (Standard: Anonymous-1, Anonymous-2, ...) aenderbar
-- Keine Push-Benachrichtigungen: die App bleibt unsichtbar
