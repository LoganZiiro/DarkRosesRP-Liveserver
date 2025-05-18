CREATE TABLE IF NOT EXISTS `bus_tickets` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `identifier` varchar(50) NOT NULL,
    `ticket_type` varchar(20) NOT NULL,
    `expiry` timestamp NOT NULL,
    PRIMARY KEY (`id`),
    KEY `identifier` (`identifier`)
);