-- --------------------------------------------------------
-- Host:                         mysql-mariadb-18-104.zap-hosting.com
-- Server Version:               10.4.17-MariaDB-1:10.4.17+maria~stretch - mariadb.org binary distribution
-- Server Betriebssystem:        debian-linux-gnu
-- HeidiSQL Version:             12.0.0.6468
-- --------------------------------------------------------

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET NAMES utf8 */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

-- Exportiere Struktur von Tabelle zap891465-1.emd_alarmcodes
CREATE TABLE IF NOT EXISTS `emd_alarmcodes` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `job` text DEFAULT NULL,
  `code` text DEFAULT NULL,
  `vehicles` text DEFAULT NULL,
  `speech` text DEFAULT NULL,
  `bluelight` int(11) DEFAULT 0,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=latin1;

-- Exportiere Struktur von Tabelle zap891465-1.emd_cooperation
CREATE TABLE IF NOT EXISTS `emd_cooperation` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `partner1` text DEFAULT NULL,
  `partner2` text DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=latin1;

-- Exportiere Daten aus Tabelle zap891465-1.emd_cooperation: ~0 rows (ungefähr)

-- Exportiere Struktur von Tabelle zap891465-1.emd_departments
CREATE TABLE IF NOT EXISTS `emd_departments` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `department` text DEFAULT NULL,
  `job` text DEFAULT NULL,
  `coords` text DEFAULT NULL,
  `radius` INT NOT NULL DEFAULT 30,
  `announcements` TEXT DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=latin1;

-- Exportiere Struktur von Tabelle zap891465-1.emd_dispatchlist
CREATE TABLE IF NOT EXISTS `emd_dispatchlist` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `number` text DEFAULT NULL,
  `dispatch` text DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- Exportiere Daten aus Tabelle zap891465-1.emd_dispatchlist: ~0 rows (ungefähr)

-- Exportiere Struktur von Tabelle zap891465-1.emd_dispatchlog
CREATE TABLE IF NOT EXISTS `emd_dispatchlog` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `number` text DEFAULT NULL,
  `date` text DEFAULT NULL,
  `time` text DEFAULT NULL,
  `sender` text DEFAULT NULL,
  `type` text DEFAULT NULL,
  `text` text DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `id` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- Exportiere Daten aus Tabelle zap891465-1.emd_dispatchlog: ~0 rows (ungefähr)

-- Exportiere Struktur von Tabelle zap891465-1.emd_jobs
CREATE TABLE IF NOT EXISTS `emd_jobs` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `job` text DEFAULT NULL,
  `value` text DEFAULT NULL,
  `grade` int(11) DEFAULT NULL,
  `statuscolor` text DEFAULT NULL,
  `statustext` text DEFAULT NULL,
  `image` text DEFAULT NULL,
  `discordstatus` text DEFAULT NULL,
  `discordemergency` text DEFAULT NULL,
  `discordalarm` text DEFAULT NULL,
  `controlname` text DEFAULT NULL,
  `cooperation` text DEFAULT NULL,
  `emergency` int(11) DEFAULT 1,
  `vpcid` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=latin1;

-- Exportiere Struktur von Tabelle zap891465-1.emd_log
CREATE TABLE IF NOT EXISTS `emd_log` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `background` text DEFAULT NULL,
  `identifier` text DEFAULT NULL,
  `name` text DEFAULT NULL,
  `nickname` text DEFAULT NULL,
  `type` text DEFAULT NULL,
  `part` text DEFAULT NULL,
  `description` text DEFAULT NULL,
  `date` text DEFAULT NULL,
  `time` text DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- Exportiere Daten aus Tabelle zap891465-1.emd_log: ~0 rows (ungefähr)

-- Exportiere Struktur von Tabelle zap891465-1.emd_pager
CREATE TABLE IF NOT EXISTS `emd_pager` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` text DEFAULT NULL,
  `config` text DEFAULT NULL,
  `standard` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=latin1;

-- Exportiere Daten aus Tabelle zap891465-1.emd_pager: ~3 rows (ungefähr)
INSERT INTO `emd_pager` (`id`, `name`, `config`, `standard`) VALUES
	(1, 'Standard DME', '{"picture":"dme","hidewidth":"121","bestaetigenheight":"42","mutewidth":"20","soundalarm":"dme2","offleft":"109","bestaetigentop":"165","textbackgroundalarm":"#ff8800","bestaetigenradius":"50","texttop":"51","textradius":"0","offheight":"20","textbackgroundnormal":"transparent","textheight":"76","soundmessage":"dme3","textleft":"37","height":"275","muteheight":"20","hidetop":"51","new":false,"hideleft":"38","bestaetigenleft":"47","mutetop":"181","hideradius":"0","width":"196","bestaetigenwidth":"42","textwidth":"123","muteradius":"50","hideheight":"76","muteleft":"126","name":"Standard DME 3","offradius":"50","offtop":"224","offwidth":"20"}', 1),
	(2, 'Standard DME 2', '{"bestaetigenradius":"0","bestaetigenheight":"31","soundalarm":"dme_alarm","height":"167","soundmessage":"dme_message","textbackgroundnormal":"transparent","mutewidth":"31","texttop":"44","textleft":"63","hidewidth":"30","bestaetigentop":"93","offtop":"105","new":false,"muteleft":"222","bestaetigenwidth":"35","name":"Standard DME 2","offleft":"223","width":"270","hideheight":"21","offradius":"30","textwidth":"145","hideradius":"30","textradius":"0","muteradius":"50","bestaetigenleft":"15","muteheight":"31","offheight":"21","mutetop":"64","hidetop":"34","offwidth":"31","picture":"dme2","textheight":"75","textbackgroundalarm":"#ff9924","hideleft":"222"}', 1);

-- Exportiere Struktur von Tabelle zap891465-1.emd_permissions
CREATE TABLE IF NOT EXISTS `emd_permissions` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` text DEFAULT NULL,
  `type` text DEFAULT NULL,
  `job` text DEFAULT NULL,
  `permissions` text DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=latin1;

-- Exportiere Struktur von Tabelle zap891465-1.emd_settings
CREATE TABLE IF NOT EXISTS `emd_settings` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `value` text DEFAULT NULL,
  `setting` text DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=51 DEFAULT CHARSET=latin1;

-- Exportiere Daten aus Tabelle zap891465-1.emd_settings: ~31 rows (ungefähr)
INSERT INTO `emd_settings` (`id`, `value`, `setting`) VALUES
	(4, 'DiscordHookName', 'EmergencyDispatch'),
	(5, 'DiscordAvatar', 'https://cdn.discordapp.com/attachments/924551114714660904/925269525795053609/lrp-logo.png'),
	(6, 'EmergencyCommand', 'emergency'),
	(7, 'ControlCommand', 'dispatch'),
	(8, 'EmergencyKey', 'F10'),
	(9, 'ControlKey', 'F9'),
	(10, 'FocusKey', 'LMENU'),
	(11, 'FormatDate', '%d.%m.%Y'),
	(12, 'PostalData', 'ocrp-postals'),
	(13, 'StandardText', 'EmergencyDispatch'),
	(14, 'SendPosition', '30'),
	(15, 'VoiceSystem', ''),
	(20, 'MumbleRadioKey', '137'),
	(22, 'DispatchNumber', '1'),
	(23, 'ControlNewDispatch', '{"left":"15.59","radius":"50","background":"transparent","width":"40","height":"40","borderwidth":"5","top":"94.73","bordercolor":"#f20202"}'),
	(24, 'ControlNewChat', '{"left":"18.44","radius":"50","background":"#f2f2f2","width":"40","height":"40","borderwidth":"5","top":"94.63","bordercolor":"#625b5b"}'),
	(25, 'ControlNewCall', '{"borderwidth":"5","radius":"50", "height":"50","top":"70", "left":"14", "width":"50","background":"darkred","bordercolor":"yellow"}'),
	(26, 'StatusText', '{"status1":"Funk E-bereit","status2":"Wache E-bereit","status3":"Übernahme","status4":"E-Stelle an","status5":"Sprechen","status6":"nicht E-bereit","status7":"zum Zielort","status8":"am Zielort","status9":"Notarztaufnahme","status0":"prio. Sprechen","statusN":"NOTRUF", "statusC":"Melden! Einsatz","statusR":"Rückruf LST", "statusF":"Telefon","statusE":"Entlassen","statusH":"Zur Wache","statusJ":"Sprechen!","statusL":"Lage ?","statusc":"Status ?"}'),
	(27, 'StatusFarbe', '{"statusR":{"background":"#e2c869","forecolor":"#000000"},"statusF":{"background":"#ffffff","forecolor":"#000000"},"status2":{"background":"#008a10","forecolor":"#ffffff"},"status5":{"background":"#ffa200","forecolor":"#000000"},"status1":{"background":"#66ff00","forecolor":"#000000"},"status6":{"background":"#8f8f8f","forecolor":"#000000"},"status9":{"background":"#879876","forecolor":"#000000"},"statusE":{"background":"#ffffff","forecolor":"#000000"},"status8":{"background":"#7a006c","forecolor":"#ffffff"},"statusJ":{"background":"#ffffff","forecolor":"#000000"},"status0":{"background":"#ff0000","forecolor":"#ffffff"},"statusc":{"background":"#ffffff","forecolor":"#000000"},"status3":{"background":"#ffee00","forecolor":"#000000"},"statusN":{"background":"#f90101","forecolor":"#eeff00"},"statusH":{"background":"#ffffff","forecolor":"#000000"},"status4":{"background":"#8f2b00","forecolor":"#ffffff"},"statusL":{"background":"#ffffff","forecolor":"#000000"},"status7":{"background":"#00ffee","forecolor":"#000000"},"statusC":{"background":"#ffffff","forecolor":"#000000"}}'),
	(28, 'StatusFree', '1,2'),
	(29, 'StatusOutOfOrder', '6'),
	(30, 'StatusReport', 'C'),
	(31, 'StatusRelease', 'E'),
	(32, 'OverwriteCCStatus', 'false'),
	(33, 'StandardStatus', '6'),
	(34, 'StatusOnEnter', '6'),
	(35, 'StatusFinish', '8'),
	(36, 'PagerAlarmRange', '20'),
	(37, 'NeedItemForTablet', ''),
	(38, 'NeedItemForRadio', ''),
	(39, 'StandardDME', 'Standard DME'),
	(40, 'StatusVoicePrompt', 'J'),
	(41, 'StatusSpeakRequest', '5'),
	(42, 'StatusSpeakRequestPrio', '0'),
	(43, 'PhoneProp', 'prop_amb_phone'),
	(44, 'RadioProp', 'prop_cs_hand_radio'),
	(45, 'ControlTempVehicle', 'true'),
	(46, 'JobCreator', 'false'),
	(47, 'VPC', ''),
	(48, 'VPCPlayerIdentifier', 'license'),
	(49, 'TTSLanguage', 'de-DE'),
	(50, 'TTSVoice', 'Microsoft Stefan - German (Germany)');

-- Exportiere Struktur von Tabelle zap891465-1.emd_status
CREATE TABLE IF NOT EXISTS `emd_status` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `vehicle` text DEFAULT NULL,
  `job` text DEFAULT NULL,
  `name` text DEFAULT NULL,
  `date` text DEFAULT NULL,
  `time` text DEFAULT NULL,
  `status` text DEFAULT NULL,
  `dispatch` text DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=latin1;

-- Exportiere Struktur von Tabelle zap891465-1.emd_translation
CREATE TABLE IF NOT EXISTS `emd_translation` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `translation` text DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

-- Exportiere Daten aus Tabelle zap891465-1.emd_translation: ~0 rows (ungefähr)

-- Exportiere Struktur von Tabelle zap891465-1.emd_user_settings
CREATE TABLE IF NOT EXISTS `emd_user_settings` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` text DEFAULT NULL,
  `dme` text DEFAULT NULL,
  `volume` text DEFAULT NULL,
  `sepurax` text DEFAULT NULL,
  `sepuray` text DEFAULT NULL,
  `melderx` text DEFAULT NULL,
  `meldery` text DEFAULT NULL,
  `dmex` text DEFAULT NULL,
  `dmey` text DEFAULT NULL,
  `lstx` text DEFAULT NULL,
  `lsty` text DEFAULT NULL,
  `lstsepurax` text DEFAULT NULL,
  `lstsepuray` text DEFAULT NULL,
  `bgtablet` text DEFAULT NULL,
  `zoom` INT NOT NULL DEFAULT 100,
  `sepura` text NOT NULL DEFAULT 'Standard',
  PRIMARY KEY (`id`),
  KEY `identifier` (`identifier`(3072))
) ENGINE=InnoDB AUTO_INCREMENT=28 DEFAULT CHARSET=latin1;

-- Exportiere Struktur von Tabelle zap891465-1.emd_vehicles
CREATE TABLE IF NOT EXISTS `emd_vehicles` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `department` text DEFAULT NULL,
  `value` text DEFAULT NULL,
  `valuelong` text DEFAULT NULL,
  `job` text DEFAULT NULL,
  `grade` int(11) DEFAULT NULL,
  `image` text DEFAULT NULL,
  `type` text DEFAULT NULL,
  `locked` text DEFAULT NULL,
  `funkkanal` text NOT NULL DEFAULT 'Standard',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=latin1;

-- Exportiere Struktur von Tabelle zap891465-1.emd_vehicletypes
CREATE TABLE IF NOT EXISTS `emd_vehicletypes` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `job` text DEFAULT NULL,
  `vehtype` text DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=latin1;

-- Exportiere Struktur von Tabelle zap891465-1.emd_voicechannel
CREATE TABLE IF NOT EXISTS `emd_voicechannel` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `voiceid` int(11) DEFAULT NULL,
  `voicename` text DEFAULT NULL,
  `job` text DEFAULT NULL,
  `onlyforjob` text DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=17 DEFAULT CHARSET=latin1;

-- Exportiere Struktur von Tabelle zap891465-1.emd_volunteering
CREATE TABLE IF NOT EXISTS `emd_volunteering` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `job` text DEFAULT NULL,
  `value` text DEFAULT NULL,
  `item` text DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=latin1;

/*!40103 SET TIME_ZONE=IFNULL(@OLD_TIME_ZONE, 'system') */;
/*!40101 SET SQL_MODE=IFNULL(@OLD_SQL_MODE, '') */;
/*!40014 SET FOREIGN_KEY_CHECKS=IFNULL(@OLD_FOREIGN_KEY_CHECKS, 1) */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40111 SET SQL_NOTES=IFNULL(@OLD_SQL_NOTES, 1) */;
