-- ============================================================
-- Prepaid-SIM-System Update
-- Einmalig in die Datenbank importieren (wie die anderen *_update.sql)
-- ============================================================

-- SIM-Karten Tabelle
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

-- ============================================================
-- Migration bestehender Spieler:
-- Jeder Spieler mit vorhandener Nummer bekommt seine bisherigen
-- Daten (Nummer, Kontakte, SMS, Anrufliste, Voicemails) als
-- aktive "SIM 1" uebertragen. Das bisherige Guthaben aus
-- homelands_phone_balances wird als SIM-Guthaben uebernommen.
-- Laeuft nur fuer Spieler, die noch keine SIM haben (mehrfach
-- ausfuehrbar ohne Duplikate).
-- ============================================================
INSERT INTO homelands_phone_sims (owner_identifier, phone_number, balance, contacts, messages, call_history, voicemails, active)
SELECT p.identifier, p.phone_number, COALESCE(b.balance, 0), p.contacts, p.messages, p.call_history, p.voicemails, 1
FROM homelands_phones p
LEFT JOIN homelands_phone_balances b ON b.identifier = p.identifier
WHERE p.phone_number IS NOT NULL
  AND p.phone_number != ''
  AND NOT EXISTS (
    SELECT 1 FROM homelands_phone_sims s WHERE s.owner_identifier = p.identifier
  );
