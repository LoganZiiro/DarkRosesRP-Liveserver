-- DarkRoses Gang Aim Animation System
-- Datenbank-Tabelle für die Speicherung der Aim-Animation

CREATE TABLE IF NOT EXISTS `player_aim_animation` (
    `identifier` VARCHAR(50) NOT NULL,
    `animation` INT(11) NOT NULL DEFAULT 0,
    PRIMARY KEY (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

