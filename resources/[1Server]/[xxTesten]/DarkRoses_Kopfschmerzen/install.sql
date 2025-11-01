-- DarkRoses_Kopfschmerzen SQL Schema
-- Tabelle für Fahrzeugpositionen (wird von allen Spielern im Fahrzeug geteilt)

CREATE TABLE IF NOT EXISTS `crash_recovery_vehicles` (
  `vehicle_plate` varchar(20) NOT NULL,
  `vehicle_model` varchar(50) NOT NULL,
  `vehicle_coords` text NOT NULL,
  `vehicle_heading` float NOT NULL,
  `last_update` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`vehicle_plate`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Tabelle für Spieler-Sitz-Zuordnung (jeder Spieler hat seinen eigenen Eintrag)

CREATE TABLE IF NOT EXISTS `crash_recovery_players` (
  `identifier` varchar(50) NOT NULL,
  `vehicle_plate` varchar(20) NOT NULL,
  `seat_index` int(11) NOT NULL DEFAULT -1,
  `is_in_vehicle` tinyint(1) NOT NULL DEFAULT 0,
  `last_update` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`identifier`),
  KEY `vehicle_plate` (`vehicle_plate`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

