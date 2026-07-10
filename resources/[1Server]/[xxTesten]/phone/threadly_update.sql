-- Threadly App SQL
-- Diese Datei erstellt alle Tabellen fuer die Threadly-App.
-- Einfach einmalig in der Datenbank ausfuehren.

-- 1. Accounts
CREATE TABLE IF NOT EXISTS `homelands_threadly_accounts` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `username` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `password` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `display_name` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `avatar` text COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `banner` text COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `bio` text COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `verified` tinyint(1) DEFAULT 0,
  `creator` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_username` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2. Multi-Account System (welche Accounts sind mit welchem Spieler verknuepft)
CREATE TABLE IF NOT EXISTS `homelands_threadly_user_accounts` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `account_id` int(11) NOT NULL,
  `is_active` tinyint(1) DEFAULT 0,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_user_account` (`identifier`, `account_id`),
  KEY `identifier` (`identifier`),
  KEY `account_id` (`account_id`),
  CONSTRAINT `fk_th_user_accounts_account` FOREIGN KEY (`account_id`) REFERENCES `homelands_threadly_accounts`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 3. Posts (auch Antworten und Reposts)
--    parent_post_id gesetzt = Antwort auf einen Post
--    repost_of gesetzt      = Repost eines Posts
CREATE TABLE IF NOT EXISTS `homelands_threadly_posts` (
  `id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` int(11) NOT NULL,
  `content` text COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `images` longtext COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `parent_post_id` varchar(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `repost_of` varchar(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  KEY `parent_post_id` (`parent_post_id`),
  KEY `repost_of` (`repost_of`),
  KEY `created_at` (`created_at`),
  CONSTRAINT `fk_th_posts_user` FOREIGN KEY (`user_id`) REFERENCES `homelands_threadly_accounts`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_th_posts_parent` FOREIGN KEY (`parent_post_id`) REFERENCES `homelands_threadly_posts`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_th_posts_repost` FOREIGN KEY (`repost_of`) REFERENCES `homelands_threadly_posts`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 4. Likes (gelten fuer Posts und Antworten)
CREATE TABLE IF NOT EXISTS `homelands_threadly_likes` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `post_id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` int(11) NOT NULL,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_th_like` (`post_id`, `user_id`),
  KEY `post_id` (`post_id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `fk_th_likes_post` FOREIGN KEY (`post_id`) REFERENCES `homelands_threadly_posts`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_th_likes_user` FOREIGN KEY (`user_id`) REFERENCES `homelands_threadly_accounts`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 5. Follows
CREATE TABLE IF NOT EXISTS `homelands_threadly_follows` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `follower_id` int(11) NOT NULL,
  `following_id` int(11) NOT NULL,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_th_follow` (`follower_id`, `following_id`),
  KEY `follower_id` (`follower_id`),
  KEY `following_id` (`following_id`),
  CONSTRAINT `fk_th_follows_follower` FOREIGN KEY (`follower_id`) REFERENCES `homelands_threadly_accounts`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_th_follows_following` FOREIGN KEY (`following_id`) REFERENCES `homelands_threadly_accounts`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 6. Blockierliste
CREATE TABLE IF NOT EXISTS `homelands_threadly_blocks` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `blocker_id` int(11) NOT NULL,
  `blocked_id` int(11) NOT NULL,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_th_block` (`blocker_id`, `blocked_id`),
  KEY `blocker_id` (`blocker_id`),
  KEY `blocked_id` (`blocked_id`),
  CONSTRAINT `fk_th_blocks_blocker` FOREIGN KEY (`blocker_id`) REFERENCES `homelands_threadly_accounts`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_th_blocks_blocked` FOREIGN KEY (`blocked_id`) REFERENCES `homelands_threadly_accounts`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Fertig!
--
-- Features:
-- Posts mit Text, bis zu 4 Bildern und @Markierungen
-- Likes (auch auf Antworten), Reposts, Antworten/Kommentare
-- Follow/Unfollow System
-- Blockierliste (blockierte Nutzer sehen gegenseitig keine Inhalte)
-- Profile mit Banner, Profilbild, Bio und Anzeigename
-- Multi-Account System (Account-Wechsel ohne Abmelden, max. 5 Accounts)
