-- Bestehende Installationen: Blip-Spalte und Override-Tabelle
-- Hinweis: Falls die Spalte schon existiert, diesen Befehl überspringen oder Fehler ignorieren.
ALTER TABLE `homelands_garages`
    ADD COLUMN `blip_config` TEXT NULL DEFAULT NULL AFTER `npc_config`;

CREATE TABLE IF NOT EXISTS `homelands_garage_blip_overrides` (
    `garage_name` VARCHAR(60) NOT NULL,
    `blip_config` TEXT NOT NULL,
    PRIMARY KEY (`garage_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
