-- ============================================================
-- Tablet-Update
-- Homescreen-Layouts werden jetzt pro Geraet gespeichert
-- (Handy und Tablet haben getrennte Layouts).
--
-- Hinweis: Die Resource legt die device-Spalte beim Start auch
-- selbst an (apps/homelayout/sv_homelayout.lua) — dieser Import
-- ist also optional, schadet aber nicht (idempotent).
-- ============================================================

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
-- Tablet-Item (Config.Tablet.item, Standard: "tablet")
-- Nur noetig, wenn die Items in der Datenbank liegen (ESX items-
-- Tabelle). Bei ox_inventory o.ae. das Item stattdessen dort anlegen.
-- ============================================================

-- INSERT IGNORE INTO `items` (`name`, `label`, `weight`) VALUES ('tablet', 'Tablet', 2);
