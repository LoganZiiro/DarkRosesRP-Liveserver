-- Krypto-Wallet SQL (geheime App, erreichbar ueber #06# im Waehlfeld)
-- Diese Datei erstellt alle Tabellen fuer die Wallet-App.
-- Einfach einmalig in der Datenbank ausfuehren.

-- 1. Wallets (pro Handy-Identifier genau eine Wallet mit einzigartiger Adresse)
CREATE TABLE IF NOT EXISTS `homelands_crypto_wallets` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `address` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `balance` decimal(20,4) NOT NULL DEFAULT 0,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_crypto_identifier` (`identifier`),
  UNIQUE KEY `unique_crypto_address` (`address`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2. Transaktionen (Kontoauszug; amount ist signiert: + erhalten, - ausgegeben)
CREATE TABLE IF NOT EXISTS `homelands_crypto_transactions` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `wallet_id` int(11) NOT NULL,
  `amount` decimal(20,4) NOT NULL,
  `label` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `crypto_tx_wallet` (`wallet_id`, `id`),
  CONSTRAINT `fk_crypto_tx_wallet` FOREIGN KEY (`wallet_id`) REFERENCES `homelands_crypto_wallets`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Fertig!
--
-- Features:
-- Geheime Wallet-App: #06# im Waehlfeld -> geheime App-Seite -> Wallet
-- Einzigartige Wallet-Adresse pro Spieler (z.B. NC-8F3K-92LQ-7MX1)
-- Geld gegen Coins tauschen und wieder auszahlen (Kurs + Gebuehren in config.wallet.lua)
-- Coins an andere Spieler senden (nur die Adresse noetig - komplett anonym)
