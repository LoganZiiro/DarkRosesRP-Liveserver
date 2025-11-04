-- Migration: Füge npc_config Spalte zur darkroses_garages Tabelle hinzu
-- Führe diese Datei aus, wenn die Tabelle bereits existiert

ALTER TABLE `darkroses_garages` 
ADD COLUMN IF NOT EXISTS `npc_config` TEXT NULL DEFAULT NULL AFTER `spawn_points`;

