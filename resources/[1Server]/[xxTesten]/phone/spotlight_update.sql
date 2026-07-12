-- Spotlight App SQL (frueher "Instagram")
-- Diese Datei EINMALIG in der Datenbank ausfuehren.
--
-- Sie ist idempotent und deckt beide Faelle ab:
--   1) Bestehender Server: benennt die alten `homelands_instagram_*`-Tabellen in
--      `homelands_spotlight_*` um (Daten bleiben erhalten) und zieht die
--      App-Store-Kaeufe/-Bewertungen sowie die installierten Apps mit um.
--   2) Frischer Server: legt die `homelands_spotlight_*`-Tabellen neu an.

-- ============================================================================
-- TEIL 1: Migration bestehender Instagram-Daten -> Spotlight
-- ============================================================================
DELIMITER $$

DROP PROCEDURE IF EXISTS spotlight_migrate $$
CREATE PROCEDURE spotlight_migrate()
BEGIN
  DECLARE db VARCHAR(64);
  SET db = DATABASE();

  -- Tabellen umbenennen (nur wenn Alt-Tabelle existiert und Ziel noch nicht).
  -- InnoDB aktualisiert Fremdschluessel-Referenzen beim Umbenennen automatisch.
  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema=db AND table_name='homelands_instagram_accounts')
     AND NOT EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema=db AND table_name='homelands_spotlight_accounts') THEN
    RENAME TABLE homelands_instagram_accounts TO homelands_spotlight_accounts;
  END IF;

  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema=db AND table_name='homelands_instagram_user_accounts')
     AND NOT EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema=db AND table_name='homelands_spotlight_user_accounts') THEN
    RENAME TABLE homelands_instagram_user_accounts TO homelands_spotlight_user_accounts;
  END IF;

  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema=db AND table_name='homelands_instagram_posts')
     AND NOT EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema=db AND table_name='homelands_spotlight_posts') THEN
    RENAME TABLE homelands_instagram_posts TO homelands_spotlight_posts;
  END IF;

  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema=db AND table_name='homelands_instagram_likes')
     AND NOT EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema=db AND table_name='homelands_spotlight_likes') THEN
    RENAME TABLE homelands_instagram_likes TO homelands_spotlight_likes;
  END IF;

  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema=db AND table_name='homelands_instagram_comments')
     AND NOT EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema=db AND table_name='homelands_spotlight_comments') THEN
    RENAME TABLE homelands_instagram_comments TO homelands_spotlight_comments;
  END IF;

  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema=db AND table_name='homelands_instagram_comment_likes')
     AND NOT EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema=db AND table_name='homelands_spotlight_comment_likes') THEN
    RENAME TABLE homelands_instagram_comment_likes TO homelands_spotlight_comment_likes;
  END IF;

  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema=db AND table_name='homelands_instagram_follows')
     AND NOT EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema=db AND table_name='homelands_spotlight_follows') THEN
    RENAME TABLE homelands_instagram_follows TO homelands_spotlight_follows;
  END IF;

  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema=db AND table_name='homelands_instagram_blocks')
     AND NOT EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema=db AND table_name='homelands_spotlight_blocks') THEN
    RENAME TABLE homelands_instagram_blocks TO homelands_spotlight_blocks;
  END IF;

  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema=db AND table_name='homelands_instagram_stories')
     AND NOT EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema=db AND table_name='homelands_spotlight_stories') THEN
    RENAME TABLE homelands_instagram_stories TO homelands_spotlight_stories;
  END IF;

  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema=db AND table_name='homelands_instagram_story_views')
     AND NOT EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema=db AND table_name='homelands_spotlight_story_views') THEN
    RENAME TABLE homelands_instagram_story_views TO homelands_spotlight_story_views;
  END IF;

  -- App-Store-Kaeufe / -Bewertungen auf die neue App-ID umziehen
  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema=db AND table_name='homelands_appstore_purchases') THEN
    UPDATE homelands_appstore_purchases SET app='spotlight' WHERE app='instagram';
  END IF;

  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema=db AND table_name='homelands_appstore_reviews') THEN
    UPDATE homelands_appstore_reviews SET app='spotlight' WHERE app='instagram';
  END IF;

  -- Installierte Apps pro Handy (JSON-Array von App-IDs): "instagram" -> "spotlight"
  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema=db AND table_name='homelands_phones') THEN
    UPDATE homelands_phones
    SET apps = REPLACE(apps, '"instagram"', '"spotlight"')
    WHERE apps LIKE '%"instagram"%';
  END IF;
END $$

DELIMITER ;

CALL spotlight_migrate();
DROP PROCEDURE IF EXISTS spotlight_migrate;

-- ============================================================================
-- TEIL 2: Frischinstallation (uebersprungen, wenn Migration bereits lief)
-- ============================================================================

-- 1. Accounts
CREATE TABLE IF NOT EXISTS `homelands_spotlight_accounts` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `username` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `password` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `display_name` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `avatar` text COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `bio` text COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `verified` tinyint(1) DEFAULT 0,
  `creator` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_username` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2. Multi-Account System (welche Accounts sind mit welchem Spieler verknuepft)
CREATE TABLE IF NOT EXISTS `homelands_spotlight_user_accounts` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `account_id` int(11) NOT NULL,
  `is_active` tinyint(1) DEFAULT 0,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_user_account` (`identifier`, `account_id`),
  KEY `identifier` (`identifier`),
  KEY `account_id` (`account_id`),
  CONSTRAINT `fk_spot_user_accounts_account` FOREIGN KEY (`account_id`) REFERENCES `homelands_spotlight_accounts`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 3. Posts
CREATE TABLE IF NOT EXISTS `homelands_spotlight_posts` (
  `id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` int(11) NOT NULL,
  `caption` text COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `images` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  KEY `created_at` (`created_at`),
  CONSTRAINT `fk_spot_posts_user` FOREIGN KEY (`user_id`) REFERENCES `homelands_spotlight_accounts`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 4. Post-Likes
CREATE TABLE IF NOT EXISTS `homelands_spotlight_likes` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `post_id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` int(11) NOT NULL,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_spot_like` (`post_id`, `user_id`),
  KEY `post_id` (`post_id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `fk_spot_likes_post` FOREIGN KEY (`post_id`) REFERENCES `homelands_spotlight_posts`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_spot_likes_user` FOREIGN KEY (`user_id`) REFERENCES `homelands_spotlight_accounts`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 5. Kommentare
CREATE TABLE IF NOT EXISTS `homelands_spotlight_comments` (
  `id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `post_id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` int(11) NOT NULL,
  `content` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `post_id` (`post_id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `fk_spot_comments_post` FOREIGN KEY (`post_id`) REFERENCES `homelands_spotlight_posts`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_spot_comments_user` FOREIGN KEY (`user_id`) REFERENCES `homelands_spotlight_accounts`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 6. Kommentar-Likes
CREATE TABLE IF NOT EXISTS `homelands_spotlight_comment_likes` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `comment_id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` int(11) NOT NULL,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_spot_comment_like` (`comment_id`, `user_id`),
  KEY `comment_id` (`comment_id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `fk_spot_comment_likes_comment` FOREIGN KEY (`comment_id`) REFERENCES `homelands_spotlight_comments`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_spot_comment_likes_user` FOREIGN KEY (`user_id`) REFERENCES `homelands_spotlight_accounts`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 7. Follows
CREATE TABLE IF NOT EXISTS `homelands_spotlight_follows` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `follower_id` int(11) NOT NULL,
  `following_id` int(11) NOT NULL,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_spot_follow` (`follower_id`, `following_id`),
  KEY `follower_id` (`follower_id`),
  KEY `following_id` (`following_id`),
  CONSTRAINT `fk_spot_follows_follower` FOREIGN KEY (`follower_id`) REFERENCES `homelands_spotlight_accounts`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_spot_follows_following` FOREIGN KEY (`following_id`) REFERENCES `homelands_spotlight_accounts`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 8. Blockierliste
CREATE TABLE IF NOT EXISTS `homelands_spotlight_blocks` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `blocker_id` int(11) NOT NULL,
  `blocked_id` int(11) NOT NULL,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_spot_block` (`blocker_id`, `blocked_id`),
  KEY `blocker_id` (`blocker_id`),
  KEY `blocked_id` (`blocked_id`),
  CONSTRAINT `fk_spot_blocks_blocker` FOREIGN KEY (`blocker_id`) REFERENCES `homelands_spotlight_accounts`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_spot_blocks_blocked` FOREIGN KEY (`blocked_id`) REFERENCES `homelands_spotlight_accounts`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 9. Stories (laufen nach 24 Stunden ab - Filterung passiert in den Queries)
CREATE TABLE IF NOT EXISTS `homelands_spotlight_stories` (
  `id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` int(11) NOT NULL,
  `image` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `caption` text COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  KEY `created_at` (`created_at`),
  CONSTRAINT `fk_spot_stories_user` FOREIGN KEY (`user_id`) REFERENCES `homelands_spotlight_accounts`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 10. Story-Views (wer hat welche Story gesehen)
CREATE TABLE IF NOT EXISTS `homelands_spotlight_story_views` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `story_id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` int(11) NOT NULL,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_spot_story_view` (`story_id`, `user_id`),
  KEY `story_id` (`story_id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `fk_spot_story_views_story` FOREIGN KEY (`story_id`) REFERENCES `homelands_spotlight_stories`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_spot_story_views_user` FOREIGN KEY (`user_id`) REFERENCES `homelands_spotlight_accounts`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Fertig!
--
-- Features:
-- Posts mit mehreren Bildern, Likes und Kommentaren (inkl. Kommentar-Likes)
-- Stories mit 24h-Ablauf und Gesehen-Liste
-- Follow/Unfollow System
-- Blockierliste (blockierte Nutzer sehen gegenseitig keine Inhalte)
-- Multi-Account System (Account-Wechsel ohne Abmelden)
