CREATE TABLE IF NOT EXISTS `tgiann_skin` (
  `model` int(11) DEFAULT NULL,
  `skin` longtext DEFAULT NULL,
  `tattoo` longtext DEFAULT NULL,
  `citizenid` varchar(50) DEFAULT NULL,
  UNIQUE KEY `citizenid` (`citizenid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;

CREATE TABLE IF NOT EXISTS `tgiann_skin_wardrobe` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `skin` longtext DEFAULT NULL,
  `label` longtext DEFAULT NULL,
  `citizenid` varchar(50) DEFAULT NULL,
  `type` varchar(50) DEFAULT 'clothe',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
