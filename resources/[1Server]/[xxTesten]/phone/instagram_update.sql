-- Instagram App SQL
-- Diese Datei erstellt alle Tabellen fuer die Instagram-App.
-- Einfach einmalig in der Datenbank ausfuehren.

-- 1. Accounts
CREATE TABLE IF NOT EXISTS `homelands_instagram_accounts` (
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
CREATE TABLE IF NOT EXISTS `homelands_instagram_user_accounts` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `account_id` int(11) NOT NULL,
  `is_active` tinyint(1) DEFAULT 0,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_user_account` (`identifier`, `account_id`),
  KEY `identifier` (`identifier`),
  KEY `account_id` (`account_id`),
  CONSTRAINT `fk_ig_user_accounts_account` FOREIGN KEY (`account_id`) REFERENCES `homelands_instagram_accounts`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 3. Posts
CREATE TABLE IF NOT EXISTS `homelands_instagram_posts` (
  `id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` int(11) NOT NULL,
  `caption` text COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `images` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  KEY `created_at` (`created_at`),
  CONSTRAINT `fk_ig_posts_user` FOREIGN KEY (`user_id`) REFERENCES `homelands_instagram_accounts`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 4. Post-Likes
CREATE TABLE IF NOT EXISTS `homelands_instagram_likes` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `post_id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` int(11) NOT NULL,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_ig_like` (`post_id`, `user_id`),
  KEY `post_id` (`post_id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `fk_ig_likes_post` FOREIGN KEY (`post_id`) REFERENCES `homelands_instagram_posts`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_ig_likes_user` FOREIGN KEY (`user_id`) REFERENCES `homelands_instagram_accounts`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 5. Kommentare
CREATE TABLE IF NOT EXISTS `homelands_instagram_comments` (
  `id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `post_id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` int(11) NOT NULL,
  `content` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `post_id` (`post_id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `fk_ig_comments_post` FOREIGN KEY (`post_id`) REFERENCES `homelands_instagram_posts`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_ig_comments_user` FOREIGN KEY (`user_id`) REFERENCES `homelands_instagram_accounts`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 6. Kommentar-Likes
CREATE TABLE IF NOT EXISTS `homelands_instagram_comment_likes` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `comment_id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` int(11) NOT NULL,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_ig_comment_like` (`comment_id`, `user_id`),
  KEY `comment_id` (`comment_id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `fk_ig_comment_likes_comment` FOREIGN KEY (`comment_id`) REFERENCES `homelands_instagram_comments`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_ig_comment_likes_user` FOREIGN KEY (`user_id`) REFERENCES `homelands_instagram_accounts`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 7. Follows
CREATE TABLE IF NOT EXISTS `homelands_instagram_follows` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `follower_id` int(11) NOT NULL,
  `following_id` int(11) NOT NULL,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_ig_follow` (`follower_id`, `following_id`),
  KEY `follower_id` (`follower_id`),
  KEY `following_id` (`following_id`),
  CONSTRAINT `fk_ig_follows_follower` FOREIGN KEY (`follower_id`) REFERENCES `homelands_instagram_accounts`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_ig_follows_following` FOREIGN KEY (`following_id`) REFERENCES `homelands_instagram_accounts`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 8. Blockierliste
CREATE TABLE IF NOT EXISTS `homelands_instagram_blocks` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `blocker_id` int(11) NOT NULL,
  `blocked_id` int(11) NOT NULL,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_ig_block` (`blocker_id`, `blocked_id`),
  KEY `blocker_id` (`blocker_id`),
  KEY `blocked_id` (`blocked_id`),
  CONSTRAINT `fk_ig_blocks_blocker` FOREIGN KEY (`blocker_id`) REFERENCES `homelands_instagram_accounts`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_ig_blocks_blocked` FOREIGN KEY (`blocked_id`) REFERENCES `homelands_instagram_accounts`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 9. Stories (laufen nach 24 Stunden ab - Filterung passiert in den Queries)
CREATE TABLE IF NOT EXISTS `homelands_instagram_stories` (
  `id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` int(11) NOT NULL,
  `image` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `caption` text COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  KEY `created_at` (`created_at`),
  CONSTRAINT `fk_ig_stories_user` FOREIGN KEY (`user_id`) REFERENCES `homelands_instagram_accounts`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 10. Story-Views (wer hat welche Story gesehen)
CREATE TABLE IF NOT EXISTS `homelands_instagram_story_views` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `story_id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` int(11) NOT NULL,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_ig_story_view` (`story_id`, `user_id`),
  KEY `story_id` (`story_id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `fk_ig_story_views_story` FOREIGN KEY (`story_id`) REFERENCES `homelands_instagram_stories`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_ig_story_views_user` FOREIGN KEY (`user_id`) REFERENCES `homelands_instagram_accounts`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Fertig!
--
-- Features:
-- Posts mit mehreren Bildern, Likes und Kommentaren (inkl. Kommentar-Likes)
-- Stories mit 24h-Ablauf und Gesehen-Liste
-- Follow/Unfollow System
-- Blockierliste (blockierte Nutzer sehen gegenseitig keine Inhalte)
-- Multi-Account System (Account-Wechsel ohne Abmelden)
