-- Tabelle für gespeicherte Fahrzeuge in Garagen
CREATE TABLE IF NOT EXISTS `homelands_garage_vehicles` (
    `id` INT(11) NOT NULL AUTO_INCREMENT,
    `owner` VARCHAR(60) NOT NULL,
    `plate` VARCHAR(15) NOT NULL,
    `vehicle` VARCHAR(60) NOT NULL,
    `garage` VARCHAR(60) NOT NULL,
    `state` TINYINT(1) NOT NULL DEFAULT 0 COMMENT '0 = eingeparkt, 1 = ausgeparkt',
    `stored_time` TIMESTAMP NULL DEFAULT NULL,
    `last_used` TIMESTAMP NULL DEFAULT NULL,
    `vehicle_data` LONGTEXT NULL DEFAULT NULL,
    PRIMARY KEY (`id`),
    INDEX `owner` (`owner`),
    INDEX `plate` (`plate`),
    INDEX `garage` (`garage`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Tabelle für benutzerdefinierte Garagen (über Admin-Menü erstellt)
CREATE TABLE IF NOT EXISTS `homelands_garages` (
    `id` INT(11) NOT NULL AUTO_INCREMENT,
    `name` VARCHAR(60) NOT NULL UNIQUE,
    `label` VARCHAR(100) NOT NULL,
    `coords` VARCHAR(100) NOT NULL,
    `heading` FLOAT NOT NULL DEFAULT 0.0,
    `radius` FLOAT NOT NULL DEFAULT 50.0,
    `parking_timeout` INT(11) NOT NULL DEFAULT 7200,
    `allowed_jobs` TEXT NULL DEFAULT NULL,
    `allowed_vehicles` TEXT NULL DEFAULT NULL,
    `spawn_points` TEXT NULL DEFAULT NULL,
    `npc_config` TEXT NULL DEFAULT NULL,
    `blip_config` TEXT NULL DEFAULT NULL,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Blip-Overrides nur für Garagen aus der config.lua (ohne eigene DB-Zeile)
CREATE TABLE IF NOT EXISTS `homelands_garage_blip_overrides` (
    `garage_name` VARCHAR(60) NOT NULL,
    `blip_config` TEXT NOT NULL,
    PRIMARY KEY (`garage_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Tabelle für Fahrzeug-Tracking (für 2-Stunden-Timer)
CREATE TABLE IF NOT EXISTS `homelands_garage_tracking` (
    `id` INT(11) NOT NULL AUTO_INCREMENT,
    `plate` VARCHAR(15) NOT NULL,
    `owner` VARCHAR(60) NOT NULL,
    `garage` VARCHAR(60) NOT NULL,
    `spawn_time` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `last_interaction` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `vehicle_data` LONGTEXT NULL DEFAULT NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `plate` (`plate`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

