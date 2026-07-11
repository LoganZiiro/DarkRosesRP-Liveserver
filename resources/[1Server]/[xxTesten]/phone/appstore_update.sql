-- App Store Update SQL (Käufe + Bewertungen)
-- Diese Datei erstellt alle Tabellen fuer den neuen App Store.
-- Einfach einmalig in der Datenbank ausfuehren.

-- 1. Kaeufe (einmaliger Kauf pro Spieler/App, Reinstall bleibt kostenlos)
CREATE TABLE IF NOT EXISTS `homelands_appstore_purchases` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `app` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `price` decimal(10,2) NOT NULL DEFAULT 0,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_appstore_purchase` (`identifier`, `app`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2. Bewertungen (eine Bewertung pro Spieler/App, editierbar)
CREATE TABLE IF NOT EXISTS `homelands_appstore_reviews` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `app` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `author` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `rating` tinyint(1) NOT NULL,
  `review` text COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp DEFAULT current_timestamp(),
  `updated_at` timestamp DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_appstore_review` (`identifier`, `app`),
  KEY `app` (`app`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Fertig!
--
-- Features:
-- App Store im neuen Design mit Detailseiten pro App
-- Kategorien: Apps und Spiele (config.apps.lua -> category = "app"/"game")
-- Kostenpflichtige Apps: Kauf vom Handy-Guthaben (config.apps.lua -> price)
-- Einmal gekauft = fuer immer gekauft (Neuinstallation kostenlos)
-- Bewertungen: 1-5 Sterne + Rezension, editierbar/loeschbar
-- Bewertungs-Uebersicht mit Durchschnitt und Verteilungs-Balken
