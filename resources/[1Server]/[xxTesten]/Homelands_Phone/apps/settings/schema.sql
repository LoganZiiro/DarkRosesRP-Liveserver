-- ══════════════════════════════════════════════════════════════════════════
-- App: Einstellungen — Datenbank-Schema
-- ══════════════════════════════════════════════════════════════════════════

CREATE TABLE IF NOT EXISTS `phone_settings` (
    `id`            INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `owner`         VARCHAR(50)  NOT NULL                    COMMENT 'Identifier des Besitzers',
    `notifications` TINYINT(1)   NOT NULL DEFAULT 1,
    `in_vehicle`    TINYINT(1)   NOT NULL DEFAULT 1,
    `updated_at`    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uq_owner` (`owner`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
