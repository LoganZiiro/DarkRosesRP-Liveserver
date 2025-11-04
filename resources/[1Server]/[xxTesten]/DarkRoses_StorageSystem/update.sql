-- Update Script für bestehende Datenbanken
-- Fügt die neuen Spalten für temporäre Sperrung hinzu

ALTER TABLE `darkroses_storage` 
ADD COLUMN `is_locked` TINYINT(1) NOT NULL DEFAULT 0 AFTER `last_anonymize`,
ADD COLUMN `locked_by` VARCHAR(100) NULL DEFAULT NULL AFTER `is_locked`,
ADD COLUMN `locked_at` TIMESTAMP NULL DEFAULT NULL AFTER `locked_by`,
ADD COLUMN `lock_reason` VARCHAR(255) NULL DEFAULT NULL AFTER `locked_at`;
