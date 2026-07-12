-- Schwarzmarkt SQL (geheime App, erreichbar ueber #06# im Waehlfeld)
-- Diese Datei erstellt alle Tabellen fuer die Schwarzmarkt-App.
-- WICHTIG: Vorher wallet_update.sql ausfuehren (bezahlt wird mit Coins)!
-- Einfach einmalig in der Datenbank ausfuehren.

-- Bestellungen
-- status: pending   = bezahlt, Lieferung unterwegs
--         ready     = Standort mitgeteilt, Kiste steht bereit
--         collected = abgeholt
CREATE TABLE IF NOT EXISTS `homelands_blackmarket_orders` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `item` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `label` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `amount` int(11) NOT NULL DEFAULT 1,
  `price` decimal(20,4) NOT NULL,
  `status` enum('pending','ready','collected') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending',
  `deliver_at` datetime NOT NULL,
  `x` double NOT NULL,
  `y` double NOT NULL,
  `z` double NOT NULL,
  `heading` double NOT NULL DEFAULT 0,
  `created_at` timestamp DEFAULT current_timestamp(),
  `collected_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `bm_owner` (`identifier`, `status`),
  KEY `bm_due` (`status`, `deliver_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Fertig!
--
-- Features:
-- Geheime Schwarzmarkt-App: #06# im Waehlfeld -> geheime App-Seite -> Markt
-- Items aus config.blackmarket.lua mit Coins bezahlen (keine Bargeld-Spur)
-- Lieferzeit zufaellig 2-4 Stunden (einstellbar), dann kommt der Standort
-- Grosse Kiste am Drop-Punkt, mit ox_target oeffnen -> Items ins Inventar
