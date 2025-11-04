CREATE TABLE IF NOT EXISTS `darkroses_storage` (
    `id` INT(11) NOT NULL AUTO_INCREMENT,
    `storage_number` VARCHAR(6) NOT NULL,
    `owner_identifier` VARCHAR(50) NOT NULL,
    `owner_name` VARCHAR(100) NOT NULL,
    `password` VARCHAR(255) NOT NULL,
    `storage_size` VARCHAR(20) NOT NULL,
    `location_id` INT(11) NOT NULL,
    `slots` INT(11) NOT NULL DEFAULT 25,
    `weight` INT(11) NOT NULL DEFAULT 50000,
    `rent_paid_until` TIMESTAMP NULL DEFAULT NULL,
    `is_anonymous` TINYINT(1) NOT NULL DEFAULT 0,
    `last_anonymize` TIMESTAMP NULL DEFAULT NULL,
    `is_locked` TINYINT(1) NOT NULL DEFAULT 0,
    `locked_by` VARCHAR(100) NULL DEFAULT NULL,
    `locked_at` TIMESTAMP NULL DEFAULT NULL,
    `lock_reason` VARCHAR(255) NULL DEFAULT NULL,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `storage_number` (`storage_number`),
    KEY `owner_identifier` (`owner_identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `darkroses_storage_access_log` (
    `id` INT(11) NOT NULL AUTO_INCREMENT,
    `storage_number` VARCHAR(6) NOT NULL,
    `player_identifier` VARCHAR(50) NOT NULL,
    `player_name` VARCHAR(100) NOT NULL,
    `action` VARCHAR(50) NOT NULL,
    `timestamp` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `storage_number` (`storage_number`),
    KEY `player_identifier` (`player_identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

