-- ============================================================
-- Homelands Phone (V2) - KOMPLETTE Neuinstallation (eine Datei)
-- ============================================================
-- Diese eine Datei legt ALLE Tabellen des aktuellen Handys an
-- (homelands_* + needit_*, 59 Tabellen). Sie ersetzt die alte
-- sql.sql, spotlight_update.sql, news_update.sql, tablet_update.sql
-- UND weazelnews_update.sql - keine davon wird mehr gebraucht.
--
-- REIHENFOLGE fuer eine cleane Neuinstallation:
--   1) Zuerst  1_alte_handy_tabellen_loeschen.sql  ausfuehren
--   2) Danach  DIESE Datei                          ausfuehren
--
-- Sie ist idempotent (CREATE TABLE IF NOT EXISTS): mehrfaches
-- Ausfuehren ist gefahrlos, bestehende Daten werden NICHT geloescht.
-- (Hinweis: benoetigt MariaDB, wie bei FiveM/mysql-async ueblich.)
-- ============================================================

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET NAMES utf8 */;
/*!50503 SET NAMES utf8mb4 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

-- ============================================================
-- 1. Basis: Handys
-- ============================================================

CREATE TABLE IF NOT EXISTS `homelands_phones` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `phone_number` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `contacts` longtext COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `messages` longtext COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `accounts` longtext COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `mail` longtext COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `notes` longtext COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `apps` longtext COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `gallery` longtext COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `call_history` longtext COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `phone_position` longtext COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `voicemails` longtext COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Updates fuer Bestandsinstallationen (aeltere Tabellen-Versionen):
-- Handy-Position (individuell einstellbare Position/Rotation des Handy-Props)
ALTER TABLE `homelands_phones`
  ADD COLUMN IF NOT EXISTS `phone_position` longtext COLLATE utf8mb4_unicode_ci DEFAULT NULL AFTER `call_history`;

-- Voicemail-System
ALTER TABLE `homelands_phones`
  ADD COLUMN IF NOT EXISTS `voicemails` longtext COLLATE utf8mb4_unicode_ci DEFAULT NULL AFTER `phone_position`;
UPDATE `homelands_phones` SET `voicemails` = '[]' WHERE `voicemails` IS NULL;

-- Emoji-Fix: Tabelle und Text-Spalten auf UTF8MB4 umstellen
ALTER TABLE `homelands_phones` CONVERT TO CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
ALTER TABLE `homelands_phones`
  MODIFY COLUMN `contacts` LONGTEXT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  MODIFY COLUMN `messages` LONGTEXT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  MODIFY COLUMN `mail` LONGTEXT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  MODIFY COLUMN `notes` LONGTEXT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- E-Mail-Accounts
CREATE TABLE IF NOT EXISTS `homelands_phone_accounts` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `email` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `name` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `password` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `avatar` text COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 2. Einstellungen
-- ============================================================

CREATE TABLE IF NOT EXISTS `homelands_phone_settings` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `background` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT './backgrounds/default.jpg',
  `dark_mode` tinyint(1) DEFAULT 1,
  `animations` tinyint(1) DEFAULT 1,
  `brightness` int(3) DEFAULT 100,
  `notifications` tinyint(1) DEFAULT 1,
  `volume` int(3) DEFAULT 15,
  `ringtone` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT 'default',
  `hide_number` tinyint(1) DEFAULT 0,
  `flight_mode` tinyint(1) DEFAULT 0,
  `twitter_mentions` tinyint(1) DEFAULT 1,
  `created_at` timestamp DEFAULT current_timestamp(),
  `updated_at` timestamp DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `identifier` (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 3. Handy-Guthaben
-- ============================================================

CREATE TABLE IF NOT EXISTS `homelands_phone_balances` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `balance` decimal(10,2) NOT NULL DEFAULT 0.00,
  `last_updated` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `identifier` (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

ALTER TABLE `homelands_phone_balances` CONVERT TO CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- ============================================================
-- 4. Prepaid-SIM-System
-- ============================================================
-- Pro SIM: eigene Nummer, eigenes Guthaben, eigene Kontakte,
-- SMS-Chats, Anrufliste und Voicemails.
-- Der Rest (Galerie, Notizen, Mail, Apps, Accounts) bleibt am Handy.

CREATE TABLE IF NOT EXISTS `homelands_phone_sims` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `owner_identifier` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `phone_number` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `balance` decimal(10,2) NOT NULL DEFAULT 0.00,
  `contacts` longtext COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `messages` longtext COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `call_history` longtext COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `voicemails` longtext COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `active` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `owner_identifier` (`owner_identifier`),
  KEY `phone_number` (`phone_number`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Migration bestehender Spieler: Jeder Spieler mit vorhandener Nummer
-- bekommt seine bisherigen Daten als aktive "SIM 1" uebertragen.
-- Laeuft nur fuer Spieler, die noch keine SIM haben (mehrfach
-- ausfuehrbar ohne Duplikate).
INSERT INTO homelands_phone_sims (owner_identifier, phone_number, balance, contacts, messages, call_history, voicemails, active)
SELECT p.identifier, p.phone_number, COALESCE(b.balance, 0), p.contacts, p.messages, p.call_history, p.voicemails, 1
FROM homelands_phones p
LEFT JOIN homelands_phone_balances b ON b.identifier = p.identifier
WHERE p.phone_number IS NOT NULL
  AND p.phone_number != ''
  AND NOT EXISTS (
    SELECT 1 FROM homelands_phone_sims s WHERE s.owner_identifier = p.identifier
  );

-- ============================================================
-- 5. Telefonzellen (Payphones)
-- ============================================================
-- Jede benutzte Telefonzelle bekommt automatisch eine eigene Rufnummer
-- (Zuordnung ueber die Prop-Koordinaten).
-- `credit` = eingeworfenes Restguthaben, das in der Zelle steckt.

CREATE TABLE IF NOT EXISTS `homelands_payphones` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `phone_number` VARCHAR(15) NOT NULL,
  `x` DOUBLE NOT NULL,
  `y` DOUBLE NOT NULL,
  `z` DOUBLE NOT NULL,
  `credit` INT NOT NULL DEFAULT 0,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `phone_number` (`phone_number`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Fuer bestehende Installationen ohne `credit`-Spalte:
ALTER TABLE `homelands_payphones` ADD COLUMN IF NOT EXISTS `credit` INT NOT NULL DEFAULT 0 AFTER `z`;

-- ============================================================
-- 6. Kontakt-Freigabe (AirDrop-Stil): Handy-Namen pro Spieler
-- ============================================================

CREATE TABLE IF NOT EXISTS `homelands_phone_devicenames` (
  `identifier` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `device_name` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  PRIMARY KEY (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 7. Gruppenchats fuer die Nachrichten-App
-- ============================================================

CREATE TABLE IF NOT EXISTS `homelands_phone_groups` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `avatar` text COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `owner` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `members` longtext COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `settings` longtext COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `messages` longtext COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 8. Notizen-App: Freigabe & Synchronisation
-- ============================================================
-- Alte Notizen (JSON-Blob in homelands_phones.notes) werden beim ersten
-- Oeffnen der App automatisch pro Spieler in diese Tabellen migriert.

CREATE TABLE IF NOT EXISTS `homelands_phone_notes` (
  `id` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `owner_identifier` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `owner_number` varchar(32) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `owner_name` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `title` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `content` longtext COLLATE utf8mb4_unicode_ci,
  `color` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'default',
  `pinned` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` bigint(20) NOT NULL DEFAULT 0,
  `updated_at` bigint(20) NOT NULL DEFAULT 0,
  `updated_by` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `owner_identifier` (`owner_identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Freigaben (welche Notiz ist mit wem geteilt, inkl. Bearbeitungsrecht)
CREATE TABLE IF NOT EXISTS `homelands_phone_note_shares` (
  `note_id` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `identifier` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `number` varchar(32) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `name` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `can_edit` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` bigint(20) NOT NULL DEFAULT 0,
  PRIMARY KEY (`note_id`, `identifier`),
  KEY `identifier` (`identifier`),
  CONSTRAINT `fk_note_shares_note` FOREIGN KEY (`note_id`) REFERENCES `homelands_phone_notes`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 9. Homescreen-Layout (App-Reihenfolge + Ordner)
-- ============================================================

CREATE TABLE IF NOT EXISTS `homelands_phone_layouts` (
  `identifier` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `device` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'phone',
  `layout` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`identifier`, `device`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Migration fuer Bestandsinstallationen: Homescreen-Layouts wurden frueher
-- ohne `device`-Spalte gespeichert (ein gemeinsames Layout fuer Handy +
-- Tablet). Legt die Spalte nachtraeglich an und erweitert den Primary Key.
DELIMITER $$
DROP PROCEDURE IF EXISTS `tablet_migrate` $$
CREATE PROCEDURE `tablet_migrate`()
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'homelands_phone_layouts'
      AND COLUMN_NAME = 'device'
  ) THEN
    ALTER TABLE `homelands_phone_layouts`
      ADD COLUMN `device` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'phone';
    ALTER TABLE `homelands_phone_layouts`
      DROP PRIMARY KEY,
      ADD PRIMARY KEY (`identifier`, `device`);
  END IF;
END $$
CALL `tablet_migrate`() $$
DROP PROCEDURE `tablet_migrate` $$
DELIMITER ;

-- ============================================================
-- 9b. News App (staatliche News + Warnungen)
-- ============================================================

CREATE TABLE IF NOT EXISTS `homelands_phone_news` (
  `id` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `kind` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'news',
  `category` varchar(32) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `level` varchar(16) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `title` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `body` longtext COLLATE utf8mb4_unicode_ci,
  `image` varchar(512) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `pinned` tinyint(1) NOT NULL DEFAULT 0,
  `author_identifier` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `author_name` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `author_job` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `author_label` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `author_color` varchar(16) COLLATE utf8mb4_unicode_ci DEFAULT 'blue',
  `created_at` bigint(20) NOT NULL DEFAULT 0,
  `updated_at` bigint(20) NOT NULL DEFAULT 0,
  `updated_by` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `kind` (`kind`),
  KEY `created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 10. Twitter App
-- ============================================================

CREATE TABLE IF NOT EXISTS `homelands_twitter_accounts` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `creator` text COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `username` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `password` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `avatar` text COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `banner` text COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `bio` text COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `verified` tinyint(1) DEFAULT 0,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `username` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Updates fuer Bestandsinstallationen (aeltere Tabellen-Versionen):
ALTER TABLE `homelands_twitter_accounts`
  ADD COLUMN IF NOT EXISTS `verified` tinyint(1) DEFAULT 0 AFTER `avatar`,
  ADD COLUMN IF NOT EXISTS `banner` text COLLATE utf8mb4_unicode_ci DEFAULT NULL AFTER `verified`,
  ADD COLUMN IF NOT EXISTS `bio` text COLLATE utf8mb4_unicode_ci DEFAULT NULL AFTER `banner`,
  ADD COLUMN IF NOT EXISTS `created_at` timestamp DEFAULT current_timestamp() AFTER `bio`;

ALTER TABLE `homelands_twitter_accounts` CONVERT TO CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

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
  FOREIGN KEY (`user_id`) REFERENCES `homelands_twitter_accounts`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`parent_tweet_id`) REFERENCES `homelands_twitter_tweets`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `homelands_twitter_likes` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `tweet_id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` int(11) NOT NULL,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_like` (`tweet_id`, `user_id`),
  KEY `tweet_id` (`tweet_id`),
  KEY `user_id` (`user_id`),
  FOREIGN KEY (`tweet_id`) REFERENCES `homelands_twitter_tweets`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`user_id`) REFERENCES `homelands_twitter_accounts`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `homelands_twitter_follows` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `follower_id` int(11) NOT NULL,
  `following_id` int(11) NOT NULL,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_follow` (`follower_id`, `following_id`),
  KEY `follower_id` (`follower_id`),
  KEY `following_id` (`following_id`),
  FOREIGN KEY (`follower_id`) REFERENCES `homelands_twitter_accounts`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`following_id`) REFERENCES `homelands_twitter_accounts`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `homelands_twitter_blocks` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `blocker_id` int(11) NOT NULL,
  `blocked_id` int(11) NOT NULL,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_block` (`blocker_id`, `blocked_id`),
  KEY `blocker_id` (`blocker_id`),
  KEY `blocked_id` (`blocked_id`),
  FOREIGN KEY (`blocker_id`) REFERENCES `homelands_twitter_accounts`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`blocked_id`) REFERENCES `homelands_twitter_accounts`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Multi-Account System (welche Accounts sind mit welchem Spieler verknuepft)
CREATE TABLE IF NOT EXISTS `homelands_twitter_user_accounts` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `account_id` int(11) NOT NULL,
  `is_active` tinyint(1) DEFAULT 0,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `identifier` (`identifier`),
  KEY `account_id` (`account_id`),
  FOREIGN KEY (`account_id`) REFERENCES `homelands_twitter_accounts`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Migration: bestehende Twitter-Accounts in das Multi-Account-System
-- uebernehmen (mehrfach ausfuehrbar ohne Duplikate)
INSERT INTO `homelands_twitter_user_accounts` (`identifier`, `account_id`, `is_active`)
SELECT a.`creator`, a.`id`, 1
FROM `homelands_twitter_accounts` a
WHERE a.`creator` IS NOT NULL AND a.`creator` != ''
  AND NOT EXISTS (
    SELECT 1 FROM `homelands_twitter_user_accounts` ua
    WHERE ua.`identifier` = a.`creator` AND ua.`account_id` = a.`id`
  );

UPDATE `homelands_twitter_accounts` SET `created_at` = NOW() WHERE `created_at` IS NULL;

-- ============================================================
-- 11. Spotlight App (ehemals Instagram)
-- ============================================================

CREATE TABLE IF NOT EXISTS `homelands_spotlight_accounts` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `username` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `password` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `display_name` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `avatar` text COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `bio` text COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `verified` tinyint(1) DEFAULT 0,
  `notify_new_posts` tinyint(1) DEFAULT 1,
  `creator` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_username` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Multi-Account System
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

-- Stories (laufen nach 24 Stunden ab - Filterung passiert in den Queries)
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

-- Story-Views (wer hat welche Story gesehen)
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

-- ============================================================
-- 12. Threadly App
-- ============================================================

CREATE TABLE IF NOT EXISTS `homelands_threadly_accounts` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `username` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `password` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `display_name` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `avatar` text COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `banner` text COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `bio` text COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `verified` tinyint(1) DEFAULT 0,
  `notify_new_posts` tinyint(1) DEFAULT 1,
  `creator` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_username` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Multi-Account System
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

-- Posts (auch Antworten und Reposts)
--   parent_post_id gesetzt = Antwort auf einen Post
--   repost_of gesetzt      = Repost eines Posts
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

-- ============================================================
-- 13. Lovely App (Dating)
-- ============================================================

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

-- Swipes (like / nope / superlike)
--   seen = hat der Geswipte den Like schon in seinem Likes-Tab gesehen (fuer Badge)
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

-- Matches (profile_a ist immer die kleinere ID)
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

-- Chat-Nachrichten zwischen Matches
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

-- ============================================================
-- 14. Need it ? (Kleinanzeigen: Anzeigen, Direktverkauf, Auktionen)
-- ============================================================
-- type:   ad      = reine Anzeige (kein Escrow, Kontakt ueber Chat)
--         direct  = Direktverkauf (Items/Fahrzeug am Handelspunkt eingezogen)
--         auction = Auktion (Items/Fahrzeug am Handelspunkt eingezogen)
-- status: active | reserved | sold | cancelled | expired
-- escrow_state: held = Ware liegt beim Handelspunkt, delivered = vom Kaeufer
--               abgeholt, returned = vom Verkaeufer zurueckgeholt

CREATE TABLE IF NOT EXISTS `needit_listings` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `seller_identifier` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `seller_name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `type` enum('ad','direct','auction') COLLATE utf8mb4_unicode_ci NOT NULL,
  `category` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'sonstiges',
  `title` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` text COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `image` text COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `price` int(11) NOT NULL DEFAULT 0,
  `items` longtext COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `vehicle` longtext COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status` enum('active','reserved','sold','cancelled','expired') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'active',
  `escrow_state` enum('held','delivered','returned') COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `buyer_identifier` varchar(60) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `buyer_name` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `sold_price` int(11) DEFAULT NULL,
  `ends_at` int(11) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `seller_identifier` (`seller_identifier`),
  KEY `buyer_identifier` (`buyer_identifier`),
  KEY `status` (`status`),
  KEY `ends_at` (`ends_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Auktionsgebote (Geld wird beim Bieten eingezogen, bei Ueberbieten
-- als App-Guthaben zurueckerstattet -> refunded = 1)
CREATE TABLE IF NOT EXISTS `needit_bids` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `listing_id` int(11) NOT NULL,
  `bidder_identifier` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `bidder_name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `amount` int(11) NOT NULL,
  `refunded` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `listing_id` (`listing_id`),
  KEY `bidder_identifier` (`bidder_identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Unterhaltungen (pro Anzeige + Interessent eine Unterhaltung)
CREATE TABLE IF NOT EXISTS `needit_conversations` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `listing_id` int(11) NOT NULL,
  `buyer_identifier` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `buyer_name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `seller_identifier` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `seller_name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `unread_buyer` int(11) NOT NULL DEFAULT 0,
  `unread_seller` int(11) NOT NULL DEFAULT 0,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_needit_conversation` (`listing_id`, `buyer_identifier`),
  KEY `buyer_identifier` (`buyer_identifier`),
  KEY `seller_identifier` (`seller_identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Nachrichten (Text, Preisvorschlaege, Gegenangebote, Systemmeldungen)
--   sender: buyer | seller | system
--   type:   text | offer | counter | system
--   status (nur offer/counter): pending | accepted | declined | expired
CREATE TABLE IF NOT EXISTS `needit_messages` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `conversation_id` int(11) NOT NULL,
  `sender` enum('buyer','seller','system') COLLATE utf8mb4_unicode_ci NOT NULL,
  `type` enum('text','offer','counter','system') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'text',
  `content` text COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `amount` int(11) DEFAULT NULL,
  `status` enum('pending','accepted','declined','expired') COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `conversation_id` (`conversation_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- App-Guthaben (Verkaufserloese, auszahlbar aufs Bankkonto)
CREATE TABLE IF NOT EXISTS `needit_wallet` (
  `identifier` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `balance` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Guthaben-Verlauf (fuer die Guthaben-Seite in der App)
CREATE TABLE IF NOT EXISTS `needit_wallet_log` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `amount` int(11) NOT NULL,
  `label` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `identifier` (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 15. App Store (Kaeufe + Bewertungen)
-- ============================================================

-- Kaeufe (einmaliger Kauf pro Spieler/App, Reinstall bleibt kostenlos)
CREATE TABLE IF NOT EXISTS `homelands_appstore_purchases` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `app` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `price` decimal(10,2) NOT NULL DEFAULT 0,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_appstore_purchase` (`identifier`, `app`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Bewertungen (eine Bewertung pro Spieler/App, editierbar)
CREATE TABLE IF NOT EXISTS `homelands_appstore_reviews` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `app` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `author` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `rating` tinyint(1) NOT NULL,
  `review` text COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp DEFAULT current_timestamp(),
  `updated_at` timestamp DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_appstore_review` (`identifier`, `app`),
  KEY `app` (`app`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 16. Spiele (Highscores + Leaderboards)
-- ============================================================

-- Guess it ? (Wordle-Klon)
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

-- Sneaky (Snake-artig)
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

-- Stack (Kreise stapeln)
CREATE TABLE IF NOT EXISTS `homelands_stack_scores` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `best_score` int(11) NOT NULL DEFAULT 0,
  `games` int(11) NOT NULL DEFAULT 0,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_stack_identifier` (`identifier`),
  KEY `best_score` (`best_score`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 17. Geheime Apps (#06# im Waehlfeld)
-- ============================================================

-- --- Krypto-Wallet ---------------------------------------------------
-- Pro Handy-Identifier genau eine Wallet mit einzigartiger Adresse
CREATE TABLE IF NOT EXISTS `homelands_crypto_wallets` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `address` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `balance` decimal(20,4) NOT NULL DEFAULT 0,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_crypto_identifier` (`identifier`),
  UNIQUE KEY `unique_crypto_address` (`address`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Transaktionen (Kontoauszug; amount ist signiert: + erhalten, - ausgegeben)
CREATE TABLE IF NOT EXISTS `homelands_crypto_transactions` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `wallet_id` int(11) NOT NULL,
  `amount` decimal(20,4) NOT NULL,
  `label` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `crypto_tx_wallet` (`wallet_id`, `id`),
  CONSTRAINT `fk_crypto_tx_wallet` FOREIGN KEY (`wallet_id`) REFERENCES `homelands_crypto_wallets`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --- Schwarzmarkt (bezahlt wird mit Wallet-Coins) ---------------------
-- status: pending   = bezahlt, Lieferung unterwegs
--         ready     = Standort mitgeteilt, Kiste steht bereit
--         collected = abgeholt
CREATE TABLE IF NOT EXISTS `homelands_blackmarket_orders` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `item` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `label` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `amount` int(11) NOT NULL DEFAULT 1,
  `price` decimal(20,4) NOT NULL,
  `status` enum('pending','ready','collected') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending',
  `deliver_at` datetime NOT NULL,
  `x` double NOT NULL,
  `y` double NOT NULL,
  `z` double NOT NULL,
  `heading` double NOT NULL DEFAULT 0,
  `created_at` timestamp DEFAULT current_timestamp(),
  `collected_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `bm_owner` (`identifier`, `status`),
  KEY `bm_due` (`status`, `deliver_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --- Plug (Strassenverkauf an NPC-Kunden) -----------------------------
-- Dealer: Reputation + Statistiken pro Handy-Identifier
CREATE TABLE IF NOT EXISTS `homelands_plug_dealers` (
  `identifier` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `reputation` int(11) NOT NULL DEFAULT 10,
  `sales` int(11) NOT NULL DEFAULT 0,
  `failed` int(11) NOT NULL DEFAULT 0,
  `earned` decimal(12,2) NOT NULL DEFAULT 0,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Auftraege / Kunden
-- status: waiting   = Dienst gestartet, Kunde meldet sich (due_at)
--         active    = Kunde steht am Standort (expires_at)
--         sold      = verkauft
--         expired   = Kunde ist abgehauen (Zeit abgelaufen, Minuspunkte)
--         cancelled = Dienst beendet / abgebrochen
CREATE TABLE IF NOT EXISTS `homelands_plug_orders` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `phone_number` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `item` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `label` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `amount` int(11) NOT NULL DEFAULT 1,
  `price` int(11) NOT NULL DEFAULT 0,
  `status` enum('waiting','active','sold','expired','cancelled') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'waiting',
  `due_at` datetime DEFAULT NULL,
  `expires_at` datetime DEFAULT NULL,
  `x` double DEFAULT NULL,
  `y` double DEFAULT NULL,
  `z` double DEFAULT NULL,
  `heading` double DEFAULT NULL,
  `ped_model` varchar(60) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `interrogated` tinyint(1) NOT NULL DEFAULT 0,
  `sold_at` datetime DEFAULT NULL,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `plug_owner` (`identifier`, `status`),
  KEY `plug_due` (`status`, `due_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --- Null (anonymer Gruppenchat) --------------------------------------
-- Nutzer / Aliase (pro Handy-Identifier eine anonyme Identitaet)
-- Standard-Alias ist "Anonymous-<id>", kann in der App geaendert werden.
CREATE TABLE IF NOT EXISTS `homelands_null_users` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `alias` varchar(30) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_null_identifier` (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Gruppen
-- WICHTIG: `name` nutzt utf8mb4_bin -> Gross-/Kleinschreibung zaehlt!
-- "Test" und "test" sind zwei verschiedene Gruppen.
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

-- Mitgliedschaften (wer ist in welcher Gruppe, inkl. Lesestand)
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

-- Nachrichten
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

-- ============================================================
-- 18. Weazel News App (Redaktion + Kommentare)
-- ============================================================

CREATE TABLE IF NOT EXISTS `homelands_weazelnews_articles` (
  `id` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'draft',
  `category` varchar(32) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `title` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `excerpt` varchar(280) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `cover_image` varchar(512) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `blocks` longtext COLLATE utf8mb4_unicode_ci,
  `featured` tinyint(1) NOT NULL DEFAULT 0,
  `author_identifier` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `author_name` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `author_job` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `author_label` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `views` int(11) NOT NULL DEFAULT 0,
  `created_at` bigint(20) NOT NULL DEFAULT 0,
  `updated_at` bigint(20) NOT NULL DEFAULT 0,
  `updated_by` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `published_at` bigint(20) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `status` (`status`),
  KEY `category` (`category`),
  KEY `created_at` (`created_at`),
  KEY `author_identifier` (`author_identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `homelands_weazelnews_comments` (
  `id` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `article_id` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `author_identifier` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `author_name` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `content` varchar(500) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` bigint(20) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `article_id` (`article_id`),
  KEY `created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/*!40101 SET SQL_MODE=IFNULL(@OLD_SQL_MODE, '') */;
/*!40014 SET FOREIGN_KEY_CHECKS=IFNULL(@OLD_FOREIGN_KEY_CHECKS, 1) */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40111 SET SQL_NOTES=IFNULL(@OLD_SQL_NOTES, 1) */;

-- ============================================================
-- Fertig! Alle Tabellen fuer Homelands Phone sind angelegt/aktuell.
-- ============================================================
