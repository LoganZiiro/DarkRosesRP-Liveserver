-- ══════════════════════════════════════════════════════════════════════════
-- App: Telefon — Datenbank-Schema
-- ══════════════════════════════════════════════════════════════════════════

CREATE TABLE IF NOT EXISTS `phone_players` (
    `id`     INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `owner`  VARCHAR(50)  NOT NULL,
    `number` VARCHAR(10)  NOT NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uq_owner`  (`owner`),
    UNIQUE KEY `uq_number` (`number`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `phone_recents` (
    `id`         INT UNSIGNED     NOT NULL AUTO_INCREMENT,
    `owner`      VARCHAR(50)      NOT NULL                    COMMENT 'Identifier des Besitzers',
    `name`       VARCHAR(100)     NOT NULL DEFAULT '',
    `number`     VARCHAR(20)      NOT NULL DEFAULT '',
    `call_type`  VARCHAR(10)      NOT NULL DEFAULT 'outgoing' COMMENT 'outgoing | incoming | missed',
    `duration`   INT UNSIGNED     NOT NULL DEFAULT 0          COMMENT 'Dauer in Sekunden',
    `created_at` TIMESTAMP        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    INDEX `idx_owner` (`owner`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
