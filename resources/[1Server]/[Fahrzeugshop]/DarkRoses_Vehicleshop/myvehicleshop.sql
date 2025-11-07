
CREATE TABLE IF NOT EXISTS `owned_vehicles` (
	`owner` varchar(60) NOT NULL,
	`plate` varchar(12) NOT NULL,
	`vehicle` longtext NOT NULL,
	PRIMARY KEY (`plate`)
);


CREATE TABLE IF NOT EXISTS `mycardealer` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `category` varchar(50) DEFAULT NULL,
  `manufacturer` varchar(50) DEFAULT NULL,
  `vehicle` varchar(50) DEFAULT NULL,
  `model` varchar(50) DEFAULT NULL,
  `price` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=298 DEFAULT CHARSET=utf8mb4;

ALTER TABLE `mycardealer` ADD COLUMN IF NOT EXISTS `grade` int(11) NULL DEFAULT '0';
ALTER TABLE `mycardealer` ADD COLUMN IF NOT EXISTS `livery` int(11) NULL DEFAULT NULL;

DELETE FROM `mycardealer`;

INSERT INTO `mycardealer` (`id`, `category`, `manufacturer`, `vehicle`, `model`, `price`) VALUES
	(9, 'LSPD Unmarked', 'LSPD', 'Vapid', 'police4', 30000),
	(10, 'LSPD Marked', 'LSPD', 'Charger', 'police3', 25000),
	

CREATE TABLE IF NOT EXISTS `mycardealer_marked` (
  `identifier` varchar(60) NOT NULL,
  `markedVehicles` longtext NOT NULL,
  PRIMARY KEY (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- Add the new columns to the existing mycardealer table
ALTER TABLE `mycardealer` ADD COLUMN IF NOT EXISTS `fuel_type` VARCHAR(50) NULL DEFAULT 'Benzin';
ALTER TABLE `mycardealer` ADD COLUMN IF NOT EXISTS `trunk_size` INT(11) NULL DEFAULT 50;
ALTER TABLE `mycardealer` ADD COLUMN IF NOT EXISTS `trunk_max_weight` INT(11) NULL DEFAULT 100;
ALTER TABLE `mycardealer` ADD COLUMN IF NOT EXISTS `tank_volume` VARCHAR(50) NULL DEFAULT 'Nicht gesetzt';
ALTER TABLE `mycardealer` ADD COLUMN IF NOT EXISTS `fuel_consumption` VARCHAR(50) NULL DEFAULT 'Nicht gesetzt';