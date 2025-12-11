

CREATE TABLE IF NOT EXISTS `vending_items` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `vendingID` int(11) DEFAULT NULL,
  `itemname` varchar(120) DEFAULT NULL,
  `itemlabel` varchar(120) NOT NULL,
  `amount` int(11) NOT NULL,
  `price` int(11) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=19 DEFAULT CHARSET=utf8mb4;



CREATE TABLE IF NOT EXISTS `vending_log` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `vendingID` int(11) NOT NULL,
  `timestamp` varchar(50) DEFAULT NULL,
  `itemlabel` varchar(50) NOT NULL,
  `amount` varchar(50) NOT NULL,
  `revenue` int(11) NOT NULL,
  `buyer` varchar(60) NOT NULL,
  `logCreatedAt` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4;


CREATE TABLE IF NOT EXISTS `vending_owned` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `vendingProp` varchar(50) DEFAULT NULL,
  `vendingCoordsX` double DEFAULT NULL,
  `vendingCoordsY` double DEFAULT NULL,
  `vendingCoordsZ` double DEFAULT NULL,
  `totalProfit` int(11) DEFAULT 0,
  `currentProfit` int(11) DEFAULT 0,
  `licenses` text NOT NULL,
  `owner` varchar(80) NOT NULL,
  `emptySince` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4;

-- Migration for existing tables: Add emptySince column if it doesn't exist
-- ALTER TABLE `vending_owned` ADD COLUMN IF NOT EXISTS `emptySince` INT(11) NULL DEFAULT NULL;

