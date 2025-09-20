-- Fix für Emoji-Support in der Datenbank
-- Diese Befehle müssen in Ihrer MySQL-Datenbank ausgeführt werden

-- 1. Tabelle auf UTF8MB4 umstellen
ALTER TABLE `homelands_phones` CONVERT TO CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- 2. Spezifisch die Spalten für Text-Inhalte auf UTF8MB4 setzen
ALTER TABLE `homelands_phones` 
MODIFY COLUMN `contacts` LONGTEXT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
MODIFY COLUMN `messages` LONGTEXT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
MODIFY COLUMN `mail` LONGTEXT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
MODIFY COLUMN `notes` LONGTEXT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- 3. Auch die anderen Tabellen auf UTF8MB4 umstellen (falls noch nicht geschehen)
ALTER TABLE `homelands_tor_accounts` CONVERT TO CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
ALTER TABLE `homelands_twitter_accounts` CONVERT TO CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
ALTER TABLE `homelands_phone_balances` CONVERT TO CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- 4. Überprüfung der Änderungen
-- SHOW CREATE TABLE homelands_phones;
