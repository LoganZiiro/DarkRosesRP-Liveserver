-- Messenger Update Script
-- Führt die notwendigen Änderungen für das SMS-Messenger-System durch

START TRANSACTION;

-- Threads-Tabelle für Konversationen
CREATE TABLE IF NOT EXISTS `phone_message_threads` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `owner` varchar(50) NOT NULL,
    `number` varchar(12) NOT NULL,
    `name` varchar(64) DEFAULT NULL,
    `avatar` varchar(255) DEFAULT NULL,
    `last_message` text,
    `last_timestamp` int(11) NOT NULL,
    `unread` int(11) DEFAULT 0,
    PRIMARY KEY (`id`),
    KEY `owner_idx` (`owner`),
    KEY `owner_number_idx` (`owner`, `number`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Einzelne Nachrichten innerhalb eines Threads
CREATE TABLE IF NOT EXISTS `phone_messages` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `thread_id` int(11) NOT NULL,
    `owner` varchar(50) NOT NULL,
    `number` varchar(12) NOT NULL,
    `direction` varchar(16) NOT NULL,
    `message` text NOT NULL,
    `timestamp` int(11) NOT NULL,
    PRIMARY KEY (`id`),
    KEY `thread_idx` (`thread_id`),
    KEY `owner_idx` (`owner`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Zusätzliche Indizes für Performance (werden nur einmal angelegt)
CREATE INDEX IF NOT EXISTS `phone_message_threads_owner` ON `phone_message_threads` (`owner`);
CREATE INDEX IF NOT EXISTS `phone_messages_thread` ON `phone_messages` (`thread_id`);

COMMIT;
