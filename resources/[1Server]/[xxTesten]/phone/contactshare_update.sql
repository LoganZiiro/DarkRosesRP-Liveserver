-- Kontakt-Freigabe (AirDrop-Stil): Handy-Namen pro Spieler
-- Die Tabelle wird auch beim Resource-Start automatisch angelegt (sv_contacts.lua),
-- dieser Import ist optional/idempotent.

CREATE TABLE IF NOT EXISTS `homelands_phone_devicenames` (
  `identifier` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `device_name` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  PRIMARY KEY (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
