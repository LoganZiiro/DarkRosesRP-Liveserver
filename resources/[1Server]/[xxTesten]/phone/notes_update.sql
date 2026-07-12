-- Notizen-App: Freigabe & Synchronisation
-- Diese Datei legt die Tabellen fuer geteilte/synchronisierte Notizen an.
-- (Werden beim Resource-Start auch automatisch angelegt - diese Datei ist optional.)
-- Einfach einmalig in der Datenbank ausfuehren.
--
-- Alte Notizen (JSON-Blob in homelands_phones.notes) werden beim ersten Oeffnen
-- der App automatisch pro Spieler in diese Tabellen migriert.

-- 1. Notizen (Quelle der Wahrheit fuer jede Notiz)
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

-- 2. Freigaben (welche Notiz ist mit wem geteilt, inkl. Bearbeitungsrecht)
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

-- Fertig!
--
-- Features:
-- Notizen mit Titel, Farbe und Anpinnen
-- Freigabe an mehrere Kontakte gleichzeitig (per Kontakt oder Nummer)
-- Pro Freigabe einstellbar: nur lesen ODER bearbeiten
-- Live-Synchronisation zwischen allen Kollaboratoren (offline-faehig)
