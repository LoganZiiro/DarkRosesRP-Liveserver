-- DarkRoses Shop System Datenbankschema
-- Voraussetzung: MySQL 5.7+ / MariaDB 10.3+
-- Ausführung: mysql -u USER -p DATABASE < db.sql

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

CREATE TABLE IF NOT EXISTS `darkroses_shops` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `shop_id` VARCHAR(64) NOT NULL,
    `data` LONGTEXT NOT NULL,
    `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `ux_darkroses_shops_shop_id` (`shop_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `darkroses_shop_transactions` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `shop_id` VARCHAR(64) NOT NULL,
    `buyer_identifier` VARCHAR(64) DEFAULT NULL,
    `buyer_name` VARCHAR(64) DEFAULT NULL,
    `item` VARCHAR(64) DEFAULT NULL,
    `price` INT NOT NULL,
    `quantity` INT NOT NULL DEFAULT 1,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_darkroses_shop_transactions_shop_id` (`shop_id`),
    KEY `idx_darkroses_shop_transactions_created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `darkroses_shop_logs` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `shop_id` VARCHAR(64) NOT NULL,
    `actor_identifier` VARCHAR(64) DEFAULT NULL,
    `actor_name` VARCHAR(64) DEFAULT NULL,
    `action` VARCHAR(64) NOT NULL,
    `payload` LONGTEXT DEFAULT NULL,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_darkroses_shop_logs_shop_id` (`shop_id`),
    KEY `idx_darkroses_shop_logs_created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

SET FOREIGN_KEY_CHECKS = 1;

