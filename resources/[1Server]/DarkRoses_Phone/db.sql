-- Datenbanktabellen erstellen

CREATE TABLE IF NOT EXISTS `phone_calls` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `owner` varchar(50) NOT NULL,
  `num` varchar(10) NOT NULL,
  `time` int(11) NOT NULL,
  `type` varchar(10) NOT NULL,
  `duration` int(11) DEFAULT 0,
  PRIMARY KEY (`id`)
);

CREATE TABLE IF NOT EXISTS `phone_contacts` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `owner` varchar(50) NOT NULL,
  `name` varchar(50) NOT NULL,
  `number` varchar(10) NOT NULL,
  `favorite` tinyint(1) DEFAULT 0,
  `avatar` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`)
);

CREATE TABLE IF NOT EXISTS `phone_balance` (
  `identifier` varchar(50) NOT NULL,
  `amount` float NOT NULL DEFAULT 0,
  PRIMARY KEY (`identifier`)
);

CREATE TABLE IF NOT EXISTS `phone_blocked_numbers` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `owner` varchar(50) NOT NULL,
  `number` varchar(10) NOT NULL,
  PRIMARY KEY (`id`)
);

CREATE TABLE IF NOT EXISTS `phone_settings` (
  `identifier` varchar(50) NOT NULL,
  `wallpaper` varchar(255) DEFAULT NULL,
  `ringtone` varchar(255) DEFAULT NULL,
  `volume` float DEFAULT 0.8,
  `theme_mode` varchar(10) DEFAULT 'dark',
  `position_x` INT DEFAULT 50,
  `position_y` INT DEFAULT 50,
  PRIMARY KEY (`identifier`)
);

-- Beispieldaten für Kontakte mit Avataren
INSERT INTO `phone_contacts` (`owner`, `name`, `number`, `favorite`, `avatar`) VALUES
('license:test', 'John Doe', '5551234567', 1, 'https://i.pravatar.cc/150?img=1'),
('license:test', 'Jane Smith', '5552345678', 0, 'https://i.pravatar.cc/150?img=5'),
('license:test', 'Bob Johnson', '5553456789', 1, 'https://i.pravatar.cc/150?img=3'),
('license:test', 'Alice Williams', '5554567890', 0, 'https://i.pravatar.cc/150?img=9');

-- Indexe für verbesserte Leistung
CREATE INDEX IF NOT EXISTS `phone_contacts_owner` ON `phone_contacts` (`owner`);
CREATE INDEX IF NOT EXISTS `phone_calls_owner` ON `phone_calls` (`owner`);
CREATE INDEX IF NOT EXISTS `phone_blocked_numbers_owner` ON `phone_blocked_numbers` (`owner`);

-- Aktualisiere vorhandene Einstellungen mit Standardwerten für die Position
UPDATE `phone_settings` SET `position_x` = 50, `position_y` = 50 WHERE `position_x` IS NULL OR `position_y` IS NULL;