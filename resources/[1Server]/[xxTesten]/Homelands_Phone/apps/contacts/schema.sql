-- ══════════════════════════════════════════════════════════════════════════
-- App: Kontakte — Datenbank-Schema
-- ══════════════════════════════════════════════════════════════════════════

CREATE TABLE IF NOT EXISTS `phone_contacts` (
    `id`         INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `owner`      VARCHAR(50)  NOT NULL                 COMMENT 'Server-ID oder Identifier des Besitzers',
    `name`       VARCHAR(100) NOT NULL,
    `number`     VARCHAR(20)  NOT NULL DEFAULT '',
    `avatar`     VARCHAR(7)   NOT NULL DEFAULT ''      COMMENT 'Hex-Farbe für Avatar z.B. #C9A84C',
    `created_at` TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    INDEX `idx_owner` (`owner`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
