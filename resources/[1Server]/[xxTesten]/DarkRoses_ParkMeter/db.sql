CREATE TABLE IF NOT EXISTS `user_parkmeter` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` varchar(60) NOT NULL,
  `coords` longtext NOT NULL,
  `plate` varchar(12) NOT NULL,
  `vehcoords` longtext NOT NULL,
  `vehicle` longtext NOT NULL,
  `heading` float NOT NULL,
  PRIMARY KEY (`id`),
  KEY `plate` (`plate`),
  KEY `identifier` (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;