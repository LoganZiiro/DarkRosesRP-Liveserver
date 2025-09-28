-- Voicemail Update für bestehende Datenbank
-- Fügt die voicemails Spalte zur homelands_phones Tabelle hinzu

-- Voicemail Spalte hinzufügen
ALTER TABLE `homelands_phones` 
ADD COLUMN `voicemails` longtext COLLATE utf8mb4_unicode_ci DEFAULT NULL 
AFTER `phone_position`;

-- Bestehende Datensätze mit leerem voicemails Array initialisieren
UPDATE `homelands_phones` 
SET `voicemails` = '[]' 
WHERE `voicemails` IS NULL;
