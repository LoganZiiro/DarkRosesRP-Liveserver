-- Need it ? - Kleinanzeigen App (Anzeigen, Direktverkauf, Auktionen)
-- Diese Datei einmalig in der Datenbank ausfuehren.

-- 1. Anzeigen / Listings
--    type:   ad      = reine Anzeige (kein Escrow, Kontakt ueber Chat)
--            direct  = Direktverkauf (Items/Fahrzeug am Handelspunkt eingezogen)
--            auction = Auktion (Items/Fahrzeug am Handelspunkt eingezogen)
--    status: active | reserved | sold | cancelled | expired
--    escrow_state: held = Ware liegt beim Handelspunkt, delivered = vom Kaeufer
--                  abgeholt, returned = vom Verkaeufer zurueckgeholt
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

-- 2. Auktionsgebote (Geld wird beim Bieten eingezogen, bei Ueberbieten
--    als App-Guthaben zurueckerstattet -> refunded = 1)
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

-- 3. Unterhaltungen (pro Anzeige + Interessent eine Unterhaltung)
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

-- 4. Nachrichten (Text, Preisvorschlaege, Gegenangebote, Systemmeldungen)
--    sender: buyer | seller | system
--    type:   text | offer | counter | system
--    status (nur offer/counter): pending | accepted | declined | expired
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

-- 5. App-Guthaben (Verkaufserloese, auszahlbar aufs Bankkonto)
CREATE TABLE IF NOT EXISTS `needit_wallet` (
  `identifier` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `balance` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 6. Guthaben-Verlauf (fuer die Guthaben-Seite in der App)
CREATE TABLE IF NOT EXISTS `needit_wallet_log` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `amount` int(11) NOT NULL,
  `label` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `identifier` (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Fertig!
--
-- Features:
-- Anzeigen, Direktverkauf und Auktionen in einer App ("Need it ?")
-- Direktverkauf/Auktion nur am Handelspunkt (Items/Fahrzeug werden eingezogen)
-- Preisvorschlaege mit Annehmen/Ablehnen/Gegenangebot ueber App-Nachrichten
-- Auktionen mit Anti-Snipe (unter 1 Minute -> Countdown zurueck auf 1 Minute)
-- Verkaufserloese als App-Guthaben, auszahlbar aufs Bankkonto
