-- Twitter App Update SQL
-- Diese Datei aktualisiert die bestehende Datenbank für die neuen Twitter-Features

-- 1. Erweitere die bestehende homelands_twitter_accounts Tabelle
ALTER TABLE `homelands_twitter_accounts` 
ADD COLUMN `verified` tinyint(1) DEFAULT 0 AFTER `avatar`,
ADD COLUMN `banner` text COLLATE utf8mb4_unicode_ci DEFAULT NULL AFTER `verified`,
ADD COLUMN `bio` text COLLATE utf8mb4_unicode_ci DEFAULT NULL AFTER `banner`,
ADD COLUMN `created_at` timestamp DEFAULT current_timestamp() AFTER `bio`;

-- Füge UNIQUE constraint für username hinzu (falls noch nicht vorhanden)
ALTER TABLE `homelands_twitter_accounts` 
ADD CONSTRAINT `unique_username` UNIQUE (`username`);

-- 2. Erstelle neue Tabelle für Tweets
CREATE TABLE IF NOT EXISTS `homelands_twitter_tweets` (
  `id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` int(11) NOT NULL,
  `content` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `images` longtext COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `parent_tweet_id` varchar(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp DEFAULT current_timestamp(),
  `updated_at` timestamp DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  KEY `parent_tweet_id` (`parent_tweet_id`),
  KEY `created_at` (`created_at`),
  CONSTRAINT `fk_tweets_user` FOREIGN KEY (`user_id`) REFERENCES `homelands_twitter_accounts`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_tweets_parent` FOREIGN KEY (`parent_tweet_id`) REFERENCES `homelands_twitter_tweets`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 3. Erstelle Tabelle für Likes
CREATE TABLE IF NOT EXISTS `homelands_twitter_likes` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `tweet_id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` int(11) NOT NULL,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_like` (`tweet_id`, `user_id`),
  KEY `tweet_id` (`tweet_id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `fk_likes_tweet` FOREIGN KEY (`tweet_id`) REFERENCES `homelands_twitter_tweets`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_likes_user` FOREIGN KEY (`user_id`) REFERENCES `homelands_twitter_accounts`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 4. Erstelle Tabelle für Follows
CREATE TABLE IF NOT EXISTS `homelands_twitter_follows` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `follower_id` int(11) NOT NULL,
  `following_id` int(11) NOT NULL,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_follow` (`follower_id`, `following_id`),
  KEY `follower_id` (`follower_id`),
  KEY `following_id` (`following_id`),
  CONSTRAINT `fk_follows_follower` FOREIGN KEY (`follower_id`) REFERENCES `homelands_twitter_accounts`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_follows_following` FOREIGN KEY (`following_id`) REFERENCES `homelands_twitter_accounts`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 5. Erstelle Tabelle für Blocks
CREATE TABLE IF NOT EXISTS `homelands_twitter_blocks` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `blocker_id` int(11) NOT NULL,
  `blocked_id` int(11) NOT NULL,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_block` (`blocker_id`, `blocked_id`),
  KEY `blocker_id` (`blocker_id`),
  KEY `blocked_id` (`blocked_id`),
  CONSTRAINT `fk_blocks_blocker` FOREIGN KEY (`blocker_id`) REFERENCES `homelands_twitter_accounts`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_blocks_blocked` FOREIGN KEY (`blocked_id`) REFERENCES `homelands_twitter_accounts`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 6. Erstelle Tabelle für Multi-Account System
CREATE TABLE IF NOT EXISTS `homelands_twitter_user_accounts` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `account_id` int(11) NOT NULL,
  `is_active` tinyint(1) DEFAULT 0,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `identifier` (`identifier`),
  KEY `account_id` (`account_id`),
  CONSTRAINT `fk_user_accounts_account` FOREIGN KEY (`account_id`) REFERENCES `homelands_twitter_accounts`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 7. Optional: Migriere bestehende Twitter-Accounts in das neue System
-- (Füge bestehende Accounts in die user_accounts Tabelle ein)
INSERT IGNORE INTO `homelands_twitter_user_accounts` (`identifier`, `account_id`, `is_active`)
SELECT `creator`, `id`, 1
FROM `homelands_twitter_accounts` 
WHERE `creator` IS NOT NULL AND `creator` != '';

-- 8. Optional: Setze created_at für bestehende Accounts
UPDATE `homelands_twitter_accounts` 
SET `created_at` = NOW() 
WHERE `created_at` IS NULL;

-- Fertig! Die Datenbank ist jetzt bereit für die neuen Twitter-Features.
-- 
-- Neue Features:
-- ✅ Tweets werden dauerhaft in der Datenbank gespeichert
-- ✅ Follow/Unfollow System
-- ✅ Block/Unblock System  
-- ✅ Kommentar-System (Replies)
-- ✅ Multi-Account System (bis zu 4 Accounts pro Benutzer)
-- ✅ Verifiziert-Haken System
-- ✅ Like-System mit Datenbank-Persistierung
-- ✅ 50-Tweet Limit im Hauptfeed
-- ✅ Following-Feed für personalisierte Timeline
