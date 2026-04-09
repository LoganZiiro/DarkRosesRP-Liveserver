-- ══════════════════════════════════════════════════════════════════════════
-- App: Nachrichten — Datenbank-Schema
-- ══════════════════════════════════════════════════════════════════════════

CREATE TABLE IF NOT EXISTS `phone_messages` (
    `id`          INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `sender`      VARCHAR(50)  NOT NULL                  COMMENT 'Identifier des Absenders',
    `receiver`    VARCHAR(50)  NOT NULL                  COMMENT 'Identifier des Empfängers',
    `sender_name` VARCHAR(100) NOT NULL DEFAULT '',
    `text`        TEXT         NOT NULL,
    `is_read`     TINYINT(1)   NOT NULL DEFAULT 0,
    `created_at`  TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    INDEX `idx_receiver` (`receiver`),
    INDEX `idx_sender`   (`sender`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
