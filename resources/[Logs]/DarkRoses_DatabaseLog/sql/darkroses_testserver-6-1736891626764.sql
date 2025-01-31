/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: addon_account
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `addon_account` (
  `name` varchar(60) NOT NULL,
  `label` varchar(100) NOT NULL,
  `shared` int(11) NOT NULL
) ENGINE = InnoDB DEFAULT CHARSET = armscii8 COLLATE = armscii8_bin;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: addon_account_data
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `addon_account_data` (
  `id` int(11) NOT NULL,
  `account_name` varchar(100) DEFAULT NULL,
  `money` int(11) NOT NULL,
  `owner` varchar(60) DEFAULT NULL
) ENGINE = InnoDB DEFAULT CHARSET = armscii8 COLLATE = armscii8_bin;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: addon_inventory
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `addon_inventory` (
  `name` varchar(60) NOT NULL,
  `label` varchar(100) NOT NULL,
  `shared` int(11) NOT NULL
) ENGINE = InnoDB DEFAULT CHARSET = armscii8 COLLATE = armscii8_bin;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: addon_inventory_items
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `addon_inventory_items` (
  `id` int(11) NOT NULL,
  `inventory_name` varchar(100) NOT NULL,
  `name` varchar(100) NOT NULL,
  `count` int(11) NOT NULL,
  `owner` varchar(60) DEFAULT NULL
) ENGINE = InnoDB DEFAULT CHARSET = armscii8 COLLATE = armscii8_bin;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: billing
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `billing` (
  `id` int(11) NOT NULL,
  `identifier` varchar(60) NOT NULL,
  `sender` varchar(60) NOT NULL,
  `target_type` varchar(50) NOT NULL,
  `target` varchar(40) NOT NULL,
  `label` varchar(255) NOT NULL,
  `amount` int(11) NOT NULL
) ENGINE = InnoDB DEFAULT CHARSET = armscii8 COLLATE = armscii8_bin;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: datastore
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `datastore` (
  `name` varchar(60) NOT NULL,
  `label` varchar(100) NOT NULL,
  `shared` int(11) NOT NULL
) ENGINE = InnoDB DEFAULT CHARSET = armscii8 COLLATE = armscii8_bin;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: datastore_data
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `datastore_data` (
  `id` int(11) NOT NULL,
  `name` varchar(60) NOT NULL,
  `owner` varchar(60) DEFAULT NULL,
  `data` longtext DEFAULT NULL
) ENGINE = InnoDB DEFAULT CHARSET = armscii8 COLLATE = armscii8_bin;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: fahrzeuge
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `fahrzeuge` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `kennzeichen` varchar(20) NOT NULL,
  `modell` varchar(50) NOT NULL,
  `hat_tempomat` tinyint(1) DEFAULT 0,
  `besitzer` varchar(50) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `kennzeichen` (`kennzeichen`)
) ENGINE = InnoDB AUTO_INCREMENT = 4 DEFAULT CHARSET = armscii8 COLLATE = armscii8_bin;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: inventory_clothes
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `inventory_clothes` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` varchar(50) NOT NULL DEFAULT '',
  `items` text DEFAULT NULL,
  PRIMARY KEY (`identifier`) USING BTREE,
  KEY `id` (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 91 DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_general_ci;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: inventory_glovebox
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `inventory_glovebox` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `plate` varchar(255) NOT NULL,
  `items` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL,
  PRIMARY KEY (`plate`),
  KEY `id` (`id`)
) ENGINE = InnoDB AUTO_INCREMENT = 4 DEFAULT CHARSET = latin1 COLLATE = latin1_swedish_ci;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: inventory_metadata
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `inventory_metadata` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` varchar(50) DEFAULT NULL,
  `data` text DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: inventory_stash
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `inventory_stash` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `stash` varchar(255) NOT NULL,
  `items` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL,
  PRIMARY KEY (`stash`),
  KEY `id` (`id`)
) ENGINE = InnoDB AUTO_INCREMENT = 4 DEFAULT CHARSET = latin1 COLLATE = latin1_swedish_ci;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: inventory_trunk
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `inventory_trunk` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `plate` varchar(255) NOT NULL,
  `items` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL,
  PRIMARY KEY (`plate`),
  KEY `id` (`id`)
) ENGINE = InnoDB AUTO_INCREMENT = 2 DEFAULT CHARSET = latin1 COLLATE = latin1_swedish_ci;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: items
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `items` (
  `name` varchar(50) NOT NULL,
  `label` varchar(50) NOT NULL,
  `weight` int(11) NOT NULL DEFAULT 1,
  `rare` tinyint(4) NOT NULL DEFAULT 0,
  `can_remove` tinyint(4) NOT NULL DEFAULT 1
) ENGINE = InnoDB DEFAULT CHARSET = armscii8 COLLATE = armscii8_bin;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: job_grades
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `job_grades` (
  `id` int(11) NOT NULL,
  `job_name` varchar(50) DEFAULT NULL,
  `grade` int(11) NOT NULL,
  `name` varchar(50) NOT NULL,
  `label` varchar(50) NOT NULL,
  `salary` int(11) NOT NULL,
  `skin_male` longtext NOT NULL,
  `skin_female` longtext NOT NULL
) ENGINE = InnoDB DEFAULT CHARSET = armscii8 COLLATE = armscii8_bin;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: jobs
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `jobs` (
  `name` varchar(50) NOT NULL,
  `label` varchar(50) DEFAULT NULL,
  `whitelisted` tinyint(1) NOT NULL DEFAULT 0
) ENGINE = InnoDB DEFAULT CHARSET = armscii8 COLLATE = armscii8_bin;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: licenses
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `licenses` (
  `type` varchar(60) NOT NULL,
  `label` varchar(60) NOT NULL
) ENGINE = InnoDB DEFAULT CHARSET = armscii8 COLLATE = armscii8_bin;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: msk_banking
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `msk_banking` (
  `identifier` varchar(80) NOT NULL,
  `accounts` longtext DEFAULT NULL,
  `pincode` varchar(50) DEFAULT NULL,
  `invest` varchar(255) NOT NULL DEFAULT '0',
  PRIMARY KEY (`identifier`)
) ENGINE = InnoDB DEFAULT CHARSET = armscii8 COLLATE = armscii8_bin;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: msk_banking_transactions
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `msk_banking_transactions` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `receiver_iban` varchar(255) NOT NULL,
  `receiver_name` varchar(255) NOT NULL,
  `sender_iban` varchar(255) NOT NULL,
  `sender_name` varchar(255) NOT NULL,
  `reason` varchar(255) DEFAULT NULL,
  `date` varchar(255) NOT NULL,
  `amount` int(50) NOT NULL,
  `type` varchar(255) NOT NULL,
  `account` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE = InnoDB DEFAULT CHARSET = armscii8 COLLATE = armscii8_bin;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: multicharacter_slots
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `multicharacter_slots` (
  `identifier` varchar(60) NOT NULL,
  `slots` int(11) NOT NULL,
  `multicharlocation` varchar(60) DEFAULT NULL,
  PRIMARY KEY (`identifier`) USING BTREE,
  KEY `slots` (`slots`) USING BTREE
) ENGINE = InnoDB DEFAULT CHARSET = armscii8 COLLATE = armscii8_bin;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: my247_employees
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `my247_employees` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `shopID` int(11) DEFAULT NULL,
  `identifier` varchar(46) DEFAULT NULL,
  `playername` varchar(100) DEFAULT NULL,
  `rank` varchar(50) DEFAULT NULL,
  `rankOrder` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE = InnoDB AUTO_INCREMENT = 15 DEFAULT CHARSET = utf8mb3 COLLATE = utf8mb3_general_ci;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: my247_log
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `my247_log` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `shopID` int(11) DEFAULT NULL,
  `itemsPurchased` longtext DEFAULT NULL,
  `revenue` double DEFAULT NULL,
  `identifier` varchar(46) DEFAULT NULL,
  `timeStamp` varchar(50) DEFAULT NULL,
  `itemsPurchasedAmount` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE = InnoDB AUTO_INCREMENT = 44 DEFAULT CHARSET = utf8mb3 COLLATE = utf8mb3_general_ci;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: my247_shopitems
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `my247_shopitems` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `shopID` int(11) DEFAULT NULL,
  `Item` varchar(50) DEFAULT NULL,
  `label` varchar(50) DEFAULT NULL,
  `description` varchar(50) DEFAULT NULL,
  `amount` int(11) DEFAULT NULL,
  `price` int(11) DEFAULT NULL,
  `category` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE = InnoDB AUTO_INCREMENT = 14 DEFAULT CHARSET = utf8mb3 COLLATE = utf8mb3_general_ci;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: my247_stores
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `my247_stores` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `posX` double DEFAULT NULL,
  `posY` double DEFAULT NULL,
  `posZ` double DEFAULT NULL,
  `admin_posX` double DEFAULT NULL,
  `admin_posY` double DEFAULT NULL,
  `admin_posZ` double DEFAULT NULL,
  `currentRevenue` int(11) DEFAULT 0,
  `totalRevenue` int(11) DEFAULT 0,
  `owner` varchar(46) DEFAULT NULL,
  `ownerName` varchar(50) DEFAULT NULL,
  `is_buyable` tinyint(4) DEFAULT 1,
  `default_shop_type` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE = InnoDB AUTO_INCREMENT = 27 DEFAULT CHARSET = utf8mb3 COLLATE = utf8mb3_general_ci;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: myfuel_balance
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `myfuel_balance` (
  `uid` int(11) NOT NULL AUTO_INCREMENT,
  `gas_station_id` int(11) NOT NULL,
  `costtype` varchar(45) NOT NULL,
  `fuel_type` varchar(45) NOT NULL,
  `fuel_amount` int(11) NOT NULL,
  `fuel_singleprice` double NOT NULL,
  `totalprice` double NOT NULL,
  `createddate` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`uid`),
  KEY `idx_crateddate` (`createddate`)
) ENGINE = InnoDB AUTO_INCREMENT = 2 DEFAULT CHARSET = armscii8 COLLATE = armscii8_bin;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: myfuel_classes
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `myfuel_classes` (
  `uid` int(11) NOT NULL AUTO_INCREMENT,
  `classname` varchar(90) NOT NULL DEFAULT '',
  `fueltype` varchar(90) NOT NULL DEFAULT '',
  PRIMARY KEY (`classname`, `fueltype`),
  UNIQUE KEY `ui_UNIQUE` (`uid`)
) ENGINE = InnoDB AUTO_INCREMENT = 7 DEFAULT CHARSET = armscii8 COLLATE = armscii8_bin;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: myfuel_gas_stations
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `myfuel_gas_stations` (
  `uid` int(11) NOT NULL AUTO_INCREMENT,
  `posX` double NOT NULL DEFAULT 0,
  `posY` double NOT NULL DEFAULT 0,
  `posZ` double NOT NULL DEFAULT 0,
  `vehicleClass` varchar(10) NOT NULL DEFAULT 'car',
  `admin_posX` double NOT NULL DEFAULT 0,
  `admin_posY` double NOT NULL DEFAULT 0,
  `admin_posZ` double NOT NULL DEFAULT 0,
  `npc_heading` decimal(19, 1) NOT NULL DEFAULT 100.0,
  `mission_spawn_poxX` double NOT NULL DEFAULT 0,
  `mission_spawn_poxY` double NOT NULL DEFAULT 0,
  `mission_spawn_poxZ` double NOT NULL DEFAULT 0,
  `mission_spawn_heading` decimal(19, 1) NOT NULL DEFAULT 0.0,
  `price` decimal(19, 0) NOT NULL DEFAULT 0,
  `warehouse_level` int(11) NOT NULL DEFAULT 0,
  `owner` varchar(46) DEFAULT NULL,
  `logo_name` varchar(45) NOT NULL DEFAULT 'xero',
  `is_buyable` int(11) NOT NULL DEFAULT 1,
  PRIMARY KEY (`posX`, `posY`, `posZ`),
  UNIQUE KEY `uid_UNIQUE` (`uid`)
) ENGINE = InnoDB AUTO_INCREMENT = 32 DEFAULT CHARSET = armscii8 COLLATE = armscii8_bin;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: myfuel_income_expenses
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `myfuel_income_expenses` (
  `gas_station_id` int(11) NOT NULL,
  `total_income` double DEFAULT NULL,
  `total_expenses` double DEFAULT NULL,
  `last_update` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`gas_station_id`)
) ENGINE = InnoDB DEFAULT CHARSET = armscii8 COLLATE = armscii8_bin;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: myfuel_stocks
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `myfuel_stocks` (
  `gas_station_id` int(11) NOT NULL,
  `fuel_type` varchar(45) NOT NULL,
  `price_per_liter` double NOT NULL,
  `stock` int(11) NOT NULL,
  `updated` tinyint(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`gas_station_id`, `fuel_type`)
) ENGINE = InnoDB DEFAULT CHARSET = armscii8 COLLATE = armscii8_bin;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: owned_vehicles
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `owned_vehicles` (
  `owner` varchar(60) DEFAULT NULL,
  `plate` varchar(12) NOT NULL,
  `vehicle` longtext DEFAULT NULL,
  `type` varchar(20) NOT NULL DEFAULT 'car',
  `milage` double NOT NULL DEFAULT 0,
  `hat_tempomat` tinyint(1) DEFAULT 0
) ENGINE = InnoDB DEFAULT CHARSET = armscii8 COLLATE = armscii8_bin;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: pefcl_accounts
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `pefcl_accounts` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `number` varchar(255) DEFAULT NULL,
  `accountName` varchar(255) DEFAULT NULL,
  `isDefault` tinyint(1) DEFAULT 0,
  `ownerIdentifier` varchar(255) DEFAULT NULL,
  `role` varchar(255) DEFAULT 'owner',
  `balance` int(11) DEFAULT 25000,
  `type` varchar(255) DEFAULT 'personal',
  `createdAt` datetime NOT NULL,
  `updatedAt` datetime NOT NULL,
  `deletedAt` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `number` (`number`),
  UNIQUE KEY `number_2` (`number`)
) ENGINE = InnoDB AUTO_INCREMENT = 7 DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_uca1400_ai_ci;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: pefcl_cash
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `pefcl_cash` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `amount` int(11) DEFAULT 2000,
  `ownerIdentifier` varchar(255) DEFAULT NULL,
  `createdAt` datetime NOT NULL,
  `updatedAt` datetime NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `ownerIdentifier` (`ownerIdentifier`),
  UNIQUE KEY `ownerIdentifier_2` (`ownerIdentifier`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_uca1400_ai_ci;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: pefcl_external_accounts
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `pefcl_external_accounts` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `number` varchar(255) DEFAULT NULL,
  `name` varchar(255) DEFAULT NULL,
  `userId` varchar(255) DEFAULT NULL,
  `createdAt` datetime NOT NULL,
  `updatedAt` datetime NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `pefcl_external_accounts_user_id_number` (`userId`, `number`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_uca1400_ai_ci;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: pefcl_invoices
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `pefcl_invoices` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `message` varchar(255) NOT NULL,
  `from` varchar(255) NOT NULL,
  `to` varchar(255) NOT NULL,
  `fromIdentifier` varchar(255) NOT NULL,
  `toIdentifier` varchar(255) NOT NULL,
  `receiverAccountIdentifier` varchar(255) DEFAULT NULL,
  `amount` int(11) DEFAULT 0,
  `status` varchar(255) DEFAULT 'PENDING',
  `expiresAt` datetime NOT NULL,
  `createdAt` datetime NOT NULL,
  `updatedAt` datetime NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_uca1400_ai_ci;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: pefcl_shared_accounts
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `pefcl_shared_accounts` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `userIdentifier` varchar(255) DEFAULT NULL,
  `name` varchar(255) DEFAULT NULL,
  `role` varchar(255) DEFAULT 'contributor',
  `createdAt` datetime NOT NULL,
  `updatedAt` datetime NOT NULL,
  `deletedAt` datetime DEFAULT NULL,
  `accountId` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `accountId` (`accountId`),
  CONSTRAINT `pefcl_shared_accounts_ibfk_1` FOREIGN KEY (`accountId`) REFERENCES `pefcl_accounts` (`id`) ON DELETE
  SET
  NULL ON UPDATE CASCADE
) ENGINE = InnoDB AUTO_INCREMENT = 2 DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_uca1400_ai_ci;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: pefcl_transactions
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `pefcl_transactions` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `message` varchar(255) DEFAULT NULL,
  `amount` int(11) DEFAULT 0,
  `type` varchar(255) DEFAULT 'Outgoing',
  `createdAt` datetime NOT NULL,
  `updatedAt` datetime NOT NULL,
  `toAccountId` int(11) DEFAULT NULL,
  `fromAccountId` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `toAccountId` (`toAccountId`),
  KEY `fromAccountId` (`fromAccountId`),
  CONSTRAINT `pefcl_transactions_ibfk_1` FOREIGN KEY (`toAccountId`) REFERENCES `pefcl_accounts` (`id`) ON DELETE
  SET
  NULL ON UPDATE CASCADE,
  CONSTRAINT `pefcl_transactions_ibfk_2` FOREIGN KEY (`fromAccountId`) REFERENCES `pefcl_accounts` (`id`) ON DELETE
  SET
  NULL ON UPDATE CASCADE
) ENGINE = InnoDB AUTO_INCREMENT = 30 DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_uca1400_ai_ci;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: phone_accounts
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `phone_accounts` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `email` varchar(50) DEFAULT NULL,
  `name` varchar(50) DEFAULT NULL,
  `password` varchar(50) DEFAULT NULL,
  `avatar` text DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE = InnoDB AUTO_INCREMENT = 4 DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: phones
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `phones` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `identifier` varchar(50) NOT NULL,
  `phone_number` varchar(50) DEFAULT NULL,
  `contacts` longtext DEFAULT NULL,
  `messages` longtext DEFAULT NULL,
  `accounts` longtext DEFAULT NULL,
  `mail` longtext DEFAULT NULL,
  `notes` longtext DEFAULT NULL,
  `apps` longtext DEFAULT NULL,
  `gallery` longtext DEFAULT NULL,
  `call_history` longtext DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE = InnoDB AUTO_INCREMENT = 6 DEFAULT CHARSET = latin1 COLLATE = latin1_swedish_ci;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: society_moneywash
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `society_moneywash` (
  `id` int(11) NOT NULL,
  `identifier` varchar(60) NOT NULL,
  `society` varchar(60) NOT NULL,
  `amount` int(11) NOT NULL
) ENGINE = InnoDB DEFAULT CHARSET = armscii8 COLLATE = armscii8_bin;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: tor_accounts
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `tor_accounts` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `creator` varchar(50) DEFAULT NULL,
  `username` varchar(50) DEFAULT NULL,
  `password` varchar(50) DEFAULT NULL,
  `avatar` longtext DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE = InnoDB DEFAULT CHARSET = latin1 COLLATE = latin1_swedish_ci;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: twitter_accounts
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `twitter_accounts` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `username` varchar(50) CHARACTER SET utf8mb3 COLLATE utf8mb3_uca1400_ai_ci NOT NULL DEFAULT '0',
  `password` varchar(64) NOT NULL DEFAULT '0',
  `avatar_url` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `username` (`username`)
) ENGINE = InnoDB AUTO_INCREMENT = 38 DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_bin;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: twitter_likes
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `twitter_likes` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `authorId` int(11) DEFAULT NULL,
  `tweetId` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `FK_twitter_likes_twitter_accounts` (`authorId`),
  KEY `FK_twitter_likes_twitter_tweets` (`tweetId`),
  CONSTRAINT `FK_twitter_likes_twitter_accounts` FOREIGN KEY (`authorId`) REFERENCES `twitter_accounts` (`id`),
  CONSTRAINT `FK_twitter_likes_twitter_tweets` FOREIGN KEY (`tweetId`) REFERENCES `twitter_tweets` (`id`) ON DELETE CASCADE
) ENGINE = InnoDB AUTO_INCREMENT = 137 DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_bin;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: twitter_tweets
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `twitter_tweets` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `authorId` int(11) NOT NULL,
  `realUser` varchar(50) DEFAULT NULL,
  `message` varchar(256) NOT NULL,
  `time` timestamp NOT NULL DEFAULT current_timestamp(),
  `likes` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `FK_twitter_tweets_twitter_accounts` (`authorId`),
  CONSTRAINT `FK_twitter_tweets_twitter_accounts` FOREIGN KEY (`authorId`) REFERENCES `twitter_accounts` (`id`)
) ENGINE = InnoDB AUTO_INCREMENT = 170 DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: user_licenses
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `user_licenses` (
  `id` int(11) NOT NULL,
  `type` varchar(60) NOT NULL,
  `owner` varchar(60) NOT NULL
) ENGINE = InnoDB DEFAULT CHARSET = armscii8 COLLATE = armscii8_bin;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: users
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `users` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `deathcounter` int(11) DEFAULT 0,
  `identifier` varchar(60) NOT NULL,
  `accounts` longtext DEFAULT NULL,
  `group` varchar(50) DEFAULT 'user',
  `inventory` longtext DEFAULT NULL,
  `job` varchar(20) DEFAULT 'unemployed',
  `job_grade` int(11) DEFAULT 0,
  `loadout` longtext DEFAULT NULL,
  `metadata` longtext DEFAULT NULL,
  `position` longtext DEFAULT NULL,
  `firstname` varchar(16) DEFAULT NULL,
  `lastname` varchar(16) DEFAULT NULL,
  `dateofbirth` varchar(10) DEFAULT NULL,
  `sex` varchar(1) DEFAULT NULL,
  `height` int(11) DEFAULT NULL,
  `skin` longtext DEFAULT NULL,
  `status` longtext DEFAULT NULL,
  `is_dead` tinyint(1) DEFAULT 0,
  `disabled` tinyint(1) DEFAULT 0,
  `last_property` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `last_seen` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp(),
  `phone_number` varchar(20) DEFAULT NULL,
  `pedmode` varchar(60) DEFAULT 'none',
  `pedallowed` tinyint(1) DEFAULT 0,
  `pedcomponents` varchar(99) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE = InnoDB AUTO_INCREMENT = 9 DEFAULT CHARSET = armscii8 COLLATE = armscii8_bin;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: vehicle_categories
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `vehicle_categories` (
  `name` varchar(60) NOT NULL,
  `label` varchar(60) NOT NULL,
  PRIMARY KEY (`name`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: vehicle_charges
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `vehicle_charges` (
  `plate` varchar(20) NOT NULL,
  `charge` int(3) NOT NULL DEFAULT 0,
  PRIMARY KEY (`plate`)
) ENGINE = InnoDB DEFAULT CHARSET = armscii8 COLLATE = armscii8_bin;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: vehicle_parking
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `vehicle_parking` (
  `id` varchar(16) NOT NULL,
  `model` int(11) NOT NULL,
  `type` varchar(16) DEFAULT NULL,
  `status` text NOT NULL,
  `tuning` text NOT NULL,
  `stateBags` text NOT NULL,
  `posX` float NOT NULL,
  `posY` float NOT NULL,
  `posZ` float NOT NULL,
  `rotX` float NOT NULL,
  `rotY` float NOT NULL,
  `rotZ` float NOT NULL,
  `lastUpdate` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`)
) ENGINE = InnoDB DEFAULT CHARSET = armscii8 COLLATE = armscii8_bin;

# ------------------------------------------------------------
# SCHEMA DUMP FOR TABLE: vehicles
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `vehicles` (
  `name` varchar(60) NOT NULL,
  `model` varchar(60) NOT NULL,
  `price` int(11) NOT NULL,
  `category` varchar(60) DEFAULT NULL
) ENGINE = InnoDB DEFAULT CHARSET = armscii8 COLLATE = armscii8_bin;

# ------------------------------------------------------------
# DATA DUMP FOR TABLE: addon_account
# ------------------------------------------------------------

INSERT INTO
  `addon_account` (`name`, `label`, `shared`)
VALUES
  ('caution', 'caution', 0);
INSERT INTO
  `addon_account` (`name`, `label`, `shared`)
VALUES
  ('society_ambulance', 'EMS', 1);
INSERT INTO
  `addon_account` (`name`, `label`, `shared`)
VALUES
  ('society_cardealer', 'Cardealer', 1);
INSERT INTO
  `addon_account` (`name`, `label`, `shared`)
VALUES
  ('society_mechanic', 'Mechanic', 1);
INSERT INTO
  `addon_account` (`name`, `label`, `shared`)
VALUES
  ('society_police', 'Police', 1);
INSERT INTO
  `addon_account` (`name`, `label`, `shared`)
VALUES
  ('society_taxi', 'Taxi', 1);

# ------------------------------------------------------------
# DATA DUMP FOR TABLE: addon_account_data
# ------------------------------------------------------------

INSERT INTO
  `addon_account_data` (`id`, `account_name`, `money`, `owner`)
VALUES
  (1, 'society_cardealer', 0, NULL);
INSERT INTO
  `addon_account_data` (`id`, `account_name`, `money`, `owner`)
VALUES
  (2, 'society_police', 0, NULL);
INSERT INTO
  `addon_account_data` (`id`, `account_name`, `money`, `owner`)
VALUES
  (3, 'society_ambulance', 0, NULL);
INSERT INTO
  `addon_account_data` (`id`, `account_name`, `money`, `owner`)
VALUES
  (4, 'society_mechanic', 0, NULL);
INSERT INTO
  `addon_account_data` (`id`, `account_name`, `money`, `owner`)
VALUES
  (5, 'society_taxi', 0, NULL);

# ------------------------------------------------------------
# DATA DUMP FOR TABLE: addon_inventory
# ------------------------------------------------------------

INSERT INTO
  `addon_inventory` (`name`, `label`, `shared`)
VALUES
  ('society_ambulance', 'EMS', 1);
INSERT INTO
  `addon_inventory` (`name`, `label`, `shared`)
VALUES
  ('society_cardealer', 'Cardealer', 1);
INSERT INTO
  `addon_inventory` (`name`, `label`, `shared`)
VALUES
  ('society_mechanic', 'Mechanic', 1);
INSERT INTO
  `addon_inventory` (`name`, `label`, `shared`)
VALUES
  ('society_police', 'Police', 1);
INSERT INTO
  `addon_inventory` (`name`, `label`, `shared`)
VALUES
  ('society_taxi', 'Taxi', 1);

# ------------------------------------------------------------
# DATA DUMP FOR TABLE: addon_inventory_items
# ------------------------------------------------------------


# ------------------------------------------------------------
# DATA DUMP FOR TABLE: billing
# ------------------------------------------------------------


# ------------------------------------------------------------
# DATA DUMP FOR TABLE: datastore
# ------------------------------------------------------------

INSERT INTO
  `datastore` (`name`, `label`, `shared`)
VALUES
  ('property', 'Property', 0);
INSERT INTO
  `datastore` (`name`, `label`, `shared`)
VALUES
  ('society_ambulance', 'EMS', 1);
INSERT INTO
  `datastore` (`name`, `label`, `shared`)
VALUES
  ('society_mechanic', 'Mechanic', 1);
INSERT INTO
  `datastore` (`name`, `label`, `shared`)
VALUES
  ('society_police', 'Police', 1);
INSERT INTO
  `datastore` (`name`, `label`, `shared`)
VALUES
  ('society_taxi', 'Taxi', 1);
INSERT INTO
  `datastore` (`name`, `label`, `shared`)
VALUES
  ('user_ears', 'Ears', 0);
INSERT INTO
  `datastore` (`name`, `label`, `shared`)
VALUES
  ('user_glasses', 'Glasses', 0);
INSERT INTO
  `datastore` (`name`, `label`, `shared`)
VALUES
  ('user_helmet', 'Helmet', 0);
INSERT INTO
  `datastore` (`name`, `label`, `shared`)
VALUES
  ('user_mask', 'Mask', 0);

# ------------------------------------------------------------
# DATA DUMP FOR TABLE: datastore_data
# ------------------------------------------------------------

INSERT INTO
  `datastore_data` (`id`, `name`, `owner`, `data`)
VALUES
  (1, 'society_police', NULL, '{}');
INSERT INTO
  `datastore_data` (`id`, `name`, `owner`, `data`)
VALUES
  (2, 'society_ambulance', NULL, '{}');
INSERT INTO
  `datastore_data` (`id`, `name`, `owner`, `data`)
VALUES
  (3, 'society_mechanic', NULL, '{}');
INSERT INTO
  `datastore_data` (`id`, `name`, `owner`, `data`)
VALUES
  (4, 'society_taxi', NULL, '{}');
INSERT INTO
  `datastore_data` (`id`, `name`, `owner`, `data`)
VALUES
  (5, 'property', NULL, '{}');

# ------------------------------------------------------------
# DATA DUMP FOR TABLE: fahrzeuge
# ------------------------------------------------------------

INSERT INTO
  `fahrzeuge` (
    `id`,
    `kennzeichen`,
    `modell`,
    `hat_tempomat`,
    `besitzer`
  )
VALUES
  (1, 'AB123CD', 'Audi A4', 1, 'Max Mustermann');
INSERT INTO
  `fahrzeuge` (
    `id`,
    `kennzeichen`,
    `modell`,
    `hat_tempomat`,
    `besitzer`
  )
VALUES
  (2, 'EF456GH', 'BMW M3', 0, 'Lisa M?ller');
INSERT INTO
  `fahrzeuge` (
    `id`,
    `kennzeichen`,
    `modell`,
    `hat_tempomat`,
    `besitzer`
  )
VALUES
  (3, 'IJ789KL', 'VW Golf', 1, 'Thomas Schmidt');

# ------------------------------------------------------------
# DATA DUMP FOR TABLE: inventory_clothes
# ------------------------------------------------------------

INSERT INTO
  `inventory_clothes` (`id`, `identifier`, `items`)
VALUES
  (
    35,
    'char1:0a3f7f5d1f18eb89819ddb594eade19d87a97b5d',
    '[{\"name\":\"helmet\",\"slot\":1,\"type\":\"item\",\"unique\":true,\"created\":1733604663,\"label\":\"Helmet\",\"useable\":true,\"description\":\"A nice piece of clothing\",\"amount\":1,\"weight\":0,\"count\":1,\"image\":\"helmet.png\",\"info\":{\"accessories2\":0,\"accessories\":141},\"shouldClose\":true},null,{\"name\":\"torso\",\"slot\":3,\"type\":\"item\",\"unique\":true,\"created\":1733604663,\"label\":\"Torso\",\"useable\":true,\"description\":\"A nice piece of clothing\",\"amount\":1,\"weight\":0,\"count\":1,\"image\":\"torso.png\",\"info\":{\"accessories2\":4,\"accessories\":1},\"shouldClose\":true},{\"name\":\"arms\",\"slot\":4,\"type\":\"item\",\"unique\":true,\"created\":1733604663,\"label\":\"Arms\",\"useable\":true,\"description\":\"A nice piece of clothing\",\"amount\":1,\"weight\":0,\"count\":1,\"image\":\"arms.png\",\"info\":{\"accessories2\":0,\"accessories\":1},\"shouldClose\":true},{\"name\":\"tshirt\",\"slot\":5,\"type\":\"item\",\"unique\":true,\"created\":1733604663,\"label\":\"T-shirt\",\"useable\":true,\"description\":\"A nice piece of clothing\",\"amount\":1,\"weight\":0,\"count\":1,\"image\":\"tshirt.png\",\"info\":{\"accessories2\":8,\"accessories\":13},\"shouldClose\":true},{\"name\":\"jeans\",\"slot\":6,\"type\":\"item\",\"unique\":true,\"created\":1733604663,\"label\":\"Jeans\",\"useable\":true,\"description\":\"A nice piece of clothing\",\"amount\":1,\"weight\":0,\"count\":1,\"image\":\"jeans.png\",\"info\":{\"accessories2\":2,\"accessories\":112},\"shouldClose\":true},{\"name\":\"shoes\",\"slot\":7,\"type\":\"item\",\"unique\":true,\"created\":1733604663,\"label\":\"Shoes\",\"useable\":true,\"description\":\"A nice piece of clothing\",\"amount\":1,\"weight\":0,\"count\":1,\"image\":\"shoes.png\",\"info\":{\"accessories2\":13,\"accessories\":1},\"shouldClose\":true},{\"name\":\"ears\",\"slot\":8,\"type\":\"item\",\"unique\":true,\"created\":1733604663,\"label\":\"Ears\",\"useable\":true,\"description\":\"A nice piece of clothing\",\"amount\":1,\"weight\":0,\"count\":1,\"image\":\"ears.png\",\"info\":{\"accessories2\":0,\"accessories\":12},\"shouldClose\":true},{\"name\":\"glasses\",\"slot\":9,\"type\":\"item\",\"unique\":true,\"created\":1733604663,\"label\":\"Glasses\",\"useable\":true,\"description\":\"A nice piece of clothing\",\"amount\":1,\"weight\":0,\"count\":1,\"image\":\"glasses.png\",\"info\":{\"accessories2\":0,\"accessories\":5},\"shouldClose\":true},null,null,{\"name\":\"chain\",\"slot\":12,\"type\":\"item\",\"unique\":true,\"created\":1733604663,\"label\":\"Chain\",\"useable\":true,\"description\":\"It is very fragile, watch out\",\"amount\":1,\"weight\":100,\"count\":1,\"image\":\"goldchain.png\",\"info\":{\"accessories2\":0,\"accessories\":141},\"shouldClose\":false}]'
  );
INSERT INTO
  `inventory_clothes` (`id`, `identifier`, `items`)
VALUES
  (
    64,
    'char1:14a6b6d73875b7897c5eff90cb87bd9ace807041',
    '[null,null,{\"weight\":0,\"info\":{\"accessories2\":0,\"accessories\":0},\"amount\":1,\"slot\":3,\"unique\":true,\"created\":1736630198,\"useable\":true,\"image\":\"torso.png\",\"name\":\"torso\",\"label\":\"Torso\",\"shouldClose\":true,\"type\":\"item\",\"description\":\"A nice piece of clothing\",\"count\":1},{\"weight\":0,\"info\":{\"accessories2\":0,\"accessories\":0},\"amount\":1,\"slot\":4,\"unique\":true,\"created\":1736630198,\"useable\":true,\"image\":\"arms.png\",\"name\":\"arms\",\"label\":\"Arms\",\"shouldClose\":true,\"type\":\"item\",\"description\":\"A nice piece of clothing\",\"count\":1},{\"weight\":0,\"info\":{\"accessories2\":0,\"accessories\":0},\"amount\":1,\"slot\":5,\"unique\":true,\"created\":1736630198,\"useable\":true,\"image\":\"tshirt.png\",\"name\":\"tshirt\",\"label\":\"T-shirt\",\"shouldClose\":true,\"type\":\"item\",\"description\":\"A nice piece of clothing\",\"count\":1},{\"weight\":0,\"info\":{\"accessories2\":0,\"accessories\":0},\"amount\":1,\"slot\":6,\"unique\":true,\"created\":1736630198,\"useable\":true,\"image\":\"jeans.png\",\"name\":\"jeans\",\"label\":\"Jeans\",\"shouldClose\":true,\"type\":\"item\",\"description\":\"A nice piece of clothing\",\"count\":1},{\"weight\":0,\"info\":{\"accessories2\":0,\"accessories\":0},\"amount\":1,\"slot\":7,\"unique\":true,\"created\":1736630198,\"useable\":true,\"image\":\"shoes.png\",\"name\":\"shoes\",\"label\":\"Shoes\",\"shouldClose\":true,\"type\":\"item\",\"description\":\"A nice piece of clothing\",\"count\":1},null,{\"weight\":0,\"info\":{\"accessories2\":0,\"accessories\":0},\"amount\":1,\"slot\":9,\"unique\":true,\"created\":1736630198,\"useable\":true,\"image\":\"glasses.png\",\"name\":\"glasses\",\"label\":\"Glasses\",\"shouldClose\":true,\"type\":\"item\",\"description\":\"A nice piece of clothing\",\"count\":1},null,null,{\"weight\":100,\"info\":{\"accessories2\":0,\"accessories\":0},\"amount\":1,\"slot\":12,\"unique\":true,\"created\":1736630198,\"useable\":true,\"image\":\"goldchain.png\",\"name\":\"chain\",\"label\":\"Chain\",\"shouldClose\":false,\"type\":\"item\",\"description\":\"It is very fragile, watch out\",\"count\":1}]'
  );
INSERT INTO
  `inventory_clothes` (`id`, `identifier`, `items`)
VALUES
  (
    6,
    'char1:5caae640338f53e1cc01192fe1de8a3a18335e93',
    '[{\"description\":\"A nice piece of clothing\",\"type\":\"item\",\"unique\":true,\"name\":\"helmet\",\"useable\":true,\"amount\":1,\"image\":\"helmet.png\",\"label\":\"Helmet\",\"info\":{\"accessories2\":0,\"accessories\":19},\"weight\":0,\"count\":1,\"slot\":1,\"shouldClose\":true,\"created\":1735092934},null,{\"description\":\"A nice piece of clothing\",\"type\":\"item\",\"unique\":true,\"name\":\"torso\",\"useable\":true,\"amount\":1,\"image\":\"torso.png\",\"label\":\"Torso\",\"info\":{\"accessories2\":9,\"accessories\":14},\"weight\":0,\"count\":1,\"slot\":3,\"shouldClose\":true,\"created\":1733442596},{\"description\":\"A nice piece of clothing\",\"type\":\"item\",\"unique\":true,\"name\":\"arms\",\"useable\":true,\"amount\":1,\"image\":\"arms.png\",\"label\":\"Arms\",\"info\":{\"accessories2\":0,\"accessories\":1},\"weight\":0,\"count\":1,\"slot\":4,\"shouldClose\":true,\"created\":1733442916},null,{\"description\":\"A nice piece of clothing\",\"type\":\"item\",\"unique\":true,\"name\":\"jeans\",\"useable\":true,\"amount\":1,\"image\":\"jeans.png\",\"label\":\"Jeans\",\"info\":{\"accessories2\":0,\"accessories\":33},\"weight\":0,\"count\":1,\"slot\":6,\"shouldClose\":true,\"created\":1733442596},{\"description\":\"A nice piece of clothing\",\"type\":\"item\",\"unique\":true,\"name\":\"shoes\",\"useable\":true,\"amount\":1,\"image\":\"shoes.png\",\"label\":\"Shoes\",\"info\":{\"accessories2\":0,\"accessories\":6},\"weight\":0,\"count\":1,\"slot\":7,\"shouldClose\":true,\"created\":1733442916},null,{\"description\":\"A nice piece of clothing\",\"type\":\"item\",\"unique\":true,\"name\":\"glasses\",\"useable\":true,\"amount\":1,\"image\":\"glasses.png\",\"label\":\"Glasses\",\"info\":{\"accessories2\":0,\"accessories\":5},\"weight\":0,\"count\":1,\"slot\":9,\"shouldClose\":true,\"created\":1733442916},null,null,{\"description\":\"It is very fragile, watch out\",\"type\":\"item\",\"unique\":true,\"name\":\"chain\",\"useable\":true,\"amount\":1,\"image\":\"goldchain.png\",\"label\":\"Chain\",\"info\":{\"accessories2\":0,\"accessories\":0},\"weight\":100,\"count\":1,\"slot\":12,\"shouldClose\":false,\"created\":1733442916}]'
  );

# ------------------------------------------------------------
# DATA DUMP FOR TABLE: inventory_glovebox
# ------------------------------------------------------------

INSERT INTO
  `inventory_glovebox` (`id`, `plate`, `items`)
VALUES
  (3, 'AZN 273', '[]');
INSERT INTO
  `inventory_glovebox` (`id`, `plate`, `items`)
VALUES
  (1, 'MBY 507', '[]');

# ------------------------------------------------------------
# DATA DUMP FOR TABLE: inventory_metadata
# ------------------------------------------------------------


# ------------------------------------------------------------
# DATA DUMP FOR TABLE: inventory_stash
# ------------------------------------------------------------

INSERT INTO
  `inventory_stash` (`id`, `stash`, `items`)
VALUES
  (1, 'muellverbrennungsanlage', '[]');

# ------------------------------------------------------------
# DATA DUMP FOR TABLE: inventory_trunk
# ------------------------------------------------------------

INSERT INTO
  `inventory_trunk` (`id`, `plate`, `items`)
VALUES
  (1, 'MBY 507', '[]');

# ------------------------------------------------------------
# DATA DUMP FOR TABLE: items
# ------------------------------------------------------------

INSERT INTO
  `items` (`name`, `label`, `weight`, `rare`, `can_remove`)
VALUES
  ('alive_chicken', 'Living chicken', 1, 0, 1);
INSERT INTO
  `items` (`name`, `label`, `weight`, `rare`, `can_remove`)
VALUES
  ('bandage', 'Bandage', 2, 0, 1);
INSERT INTO
  `items` (`name`, `label`, `weight`, `rare`, `can_remove`)
VALUES
  ('blowpipe', 'Blowtorch', 2, 0, 1);
INSERT INTO
  `items` (`name`, `label`, `weight`, `rare`, `can_remove`)
VALUES
  ('bread', 'Bread', 1, 0, 1);
INSERT INTO
  `items` (`name`, `label`, `weight`, `rare`, `can_remove`)
VALUES
  ('cannabis', 'Cannabis', 3, 0, 1);
INSERT INTO
  `items` (`name`, `label`, `weight`, `rare`, `can_remove`)
VALUES
  ('carokit', 'Body Kit', 3, 0, 1);
INSERT INTO
  `items` (`name`, `label`, `weight`, `rare`, `can_remove`)
VALUES
  ('carotool', 'Tools', 2, 0, 1);
INSERT INTO
  `items` (`name`, `label`, `weight`, `rare`, `can_remove`)
VALUES
  ('clothe', 'Cloth', 1, 0, 1);
INSERT INTO
  `items` (`name`, `label`, `weight`, `rare`, `can_remove`)
VALUES
  ('copper', 'Copper', 1, 0, 1);
INSERT INTO
  `items` (`name`, `label`, `weight`, `rare`, `can_remove`)
VALUES
  ('cutted_wood', 'Cut wood', 1, 0, 1);
INSERT INTO
  `items` (`name`, `label`, `weight`, `rare`, `can_remove`)
VALUES
  ('diamond', 'Diamond', 1, 0, 1);
INSERT INTO
  `items` (`name`, `label`, `weight`, `rare`, `can_remove`)
VALUES
  ('essence', 'Gas', 1, 0, 1);
INSERT INTO
  `items` (`name`, `label`, `weight`, `rare`, `can_remove`)
VALUES
  ('fabric', 'Fabric', 1, 0, 1);
INSERT INTO
  `items` (`name`, `label`, `weight`, `rare`, `can_remove`)
VALUES
  ('fish', 'Fish', 1, 0, 1);
INSERT INTO
  `items` (`name`, `label`, `weight`, `rare`, `can_remove`)
VALUES
  ('radio', 'Radio', 1, 0, 1);
INSERT INTO
  `items` (`name`, `label`, `weight`, `rare`, `can_remove`)
VALUES
  ('fixkit', 'Repair Kit', 3, 0, 1);
INSERT INTO
  `items` (`name`, `label`, `weight`, `rare`, `can_remove`)
VALUES
  ('fixtool', 'Repair Tools', 2, 0, 1);
INSERT INTO
  `items` (`name`, `label`, `weight`, `rare`, `can_remove`)
VALUES
  ('gazbottle', 'Gas Bottle', 2, 0, 1);
INSERT INTO
  `items` (`name`, `label`, `weight`, `rare`, `can_remove`)
VALUES
  ('gold', 'Gold', 1, 0, 1);
INSERT INTO
  `items` (`name`, `label`, `weight`, `rare`, `can_remove`)
VALUES
  ('iron', 'Iron', 1, 0, 1);
INSERT INTO
  `items` (`name`, `label`, `weight`, `rare`, `can_remove`)
VALUES
  ('marijuana', 'Marijuana', 2, 0, 1);
INSERT INTO
  `items` (`name`, `label`, `weight`, `rare`, `can_remove`)
VALUES
  ('medikit', 'Medikit', 2, 0, 1);
INSERT INTO
  `items` (`name`, `label`, `weight`, `rare`, `can_remove`)
VALUES
  ('packaged_chicken', 'Chicken fillet', 1, 0, 1);
INSERT INTO
  `items` (`name`, `label`, `weight`, `rare`, `can_remove`)
VALUES
  ('packaged_plank', 'Packaged wood', 1, 0, 1);
INSERT INTO
  `items` (`name`, `label`, `weight`, `rare`, `can_remove`)
VALUES
  ('petrol', 'Oil', 1, 0, 1);
INSERT INTO
  `items` (`name`, `label`, `weight`, `rare`, `can_remove`)
VALUES
  ('petrol_raffin', 'Processed oil', 1, 0, 1);
INSERT INTO
  `items` (`name`, `label`, `weight`, `rare`, `can_remove`)
VALUES
  ('phone', 'Phone', 1, 0, 1);
INSERT INTO
  `items` (`name`, `label`, `weight`, `rare`, `can_remove`)
VALUES
  (
    'slaughtered_chicken',
    'Slaughtered chicken',
    1,
    0,
    1
  );
INSERT INTO
  `items` (`name`, `label`, `weight`, `rare`, `can_remove`)
VALUES
  ('stone', 'Stone', 1, 0, 1);
INSERT INTO
  `items` (`name`, `label`, `weight`, `rare`, `can_remove`)
VALUES
  ('washed_stone', 'Washed stone', 1, 0, 1);
INSERT INTO
  `items` (`name`, `label`, `weight`, `rare`, `can_remove`)
VALUES
  ('water', 'Water', 1, 0, 1);
INSERT INTO
  `items` (`name`, `label`, `weight`, `rare`, `can_remove`)
VALUES
  ('wood', 'Wood', 1, 0, 1);
INSERT INTO
  `items` (`name`, `label`, `weight`, `rare`, `can_remove`)
VALUES
  ('wool', 'Wool', 1, 0, 1);
INSERT INTO
  `items` (`name`, `label`, `weight`, `rare`, `can_remove`)
VALUES
  ('bankcard', 'Bankcard', 1, 0, 1);

# ------------------------------------------------------------
# DATA DUMP FOR TABLE: job_grades
# ------------------------------------------------------------

INSERT INTO
  `job_grades` (
    `id`,
    `job_name`,
    `grade`,
    `name`,
    `label`,
    `salary`,
    `skin_male`,
    `skin_female`
  )
VALUES
  (
    1,
    'unemployed',
    0,
    'unemployed',
    'Unemployed',
    0,
    '{}',
    '{}'
  );

# ------------------------------------------------------------
# DATA DUMP FOR TABLE: jobs
# ------------------------------------------------------------

INSERT INTO
  `jobs` (`name`, `label`, `whitelisted`)
VALUES
  ('unemployed', 'Unemployed', 0);

# ------------------------------------------------------------
# DATA DUMP FOR TABLE: licenses
# ------------------------------------------------------------

INSERT INTO
  `licenses` (`type`, `label`)
VALUES
  ('dmv', 'Driving Permit');
INSERT INTO
  `licenses` (`type`, `label`)
VALUES
  ('drive', 'Drivers License');
INSERT INTO
  `licenses` (`type`, `label`)
VALUES
  ('drive_bike', 'Motorcycle License');
INSERT INTO
  `licenses` (`type`, `label`)
VALUES
  ('drive_truck', 'Commercial Drivers License');
INSERT INTO
  `licenses` (`type`, `label`)
VALUES
  ('weed_processing', 'Weed Processing License');
INSERT INTO
  `licenses` (`type`, `label`)
VALUES
  ('boat', 'Boat License');

# ------------------------------------------------------------
# DATA DUMP FOR TABLE: msk_banking
# ------------------------------------------------------------

INSERT INTO
  `msk_banking` (`identifier`, `accounts`, `pincode`, `invest`)
VALUES
  (
    'char1:5caae640338f53e1cc01192fe1de8a3a18335e93',
    '{\"main\":{\"iban\":\"LS593241\"}}',
    NULL,
    '0'
  );

# ------------------------------------------------------------
# DATA DUMP FOR TABLE: msk_banking_transactions
# ------------------------------------------------------------


# ------------------------------------------------------------
# DATA DUMP FOR TABLE: multicharacter_slots
# ------------------------------------------------------------


# ------------------------------------------------------------
# DATA DUMP FOR TABLE: my247_employees
# ------------------------------------------------------------

INSERT INTO
  `my247_employees` (
    `id`,
    `shopID`,
    `identifier`,
    `playername`,
    `rank`,
    `rankOrder`
  )
VALUES
  (
    14,
    8,
    'char1:5caae640338f53e1cc01192fe1de8a3a18335e93',
    'Logan Line',
    'Owner',
    1
  );

# ------------------------------------------------------------
# DATA DUMP FOR TABLE: my247_log
# ------------------------------------------------------------

INSERT INTO
  `my247_log` (
    `id`,
    `shopID`,
    `itemsPurchased`,
    `revenue`,
    `identifier`,
    `timeStamp`,
    `itemsPurchasedAmount`
  )
VALUES
  (
    41,
    8,
    '[{\"quantity\":1,\"name\":\"Classic Phone\",\"id\":11}]',
    122,
    'char1:5caae640338f53e1cc01192fe1de8a3a18335e93',
    '22.12.2024 | 15:56',
    1
  );
INSERT INTO
  `my247_log` (
    `id`,
    `shopID`,
    `itemsPurchased`,
    `revenue`,
    `identifier`,
    `timeStamp`,
    `itemsPurchasedAmount`
  )
VALUES
  (
    42,
    8,
    '[{\"quantity\":1,\"name\":\"Grilled Cheese Sandwich\",\"id\":12}]',
    10,
    'char1:5caae640338f53e1cc01192fe1de8a3a18335e93',
    '22.12.2024 | 15:57',
    1
  );
INSERT INTO
  `my247_log` (
    `id`,
    `shopID`,
    `itemsPurchased`,
    `revenue`,
    `identifier`,
    `timeStamp`,
    `itemsPurchasedAmount`
  )
VALUES
  (
    43,
    8,
    '[{\"quantity\":1,\"name\":\"Grilled Cheese Sandwich\",\"id\":12}]',
    10,
    'char1:5caae640338f53e1cc01192fe1de8a3a18335e93',
    '22.12.2024 | 15:57',
    1
  );

# ------------------------------------------------------------
# DATA DUMP FOR TABLE: my247_shopitems
# ------------------------------------------------------------

INSERT INTO
  `my247_shopitems` (
    `id`,
    `shopID`,
    `Item`,
    `label`,
    `description`,
    `amount`,
    `price`,
    `category`
  )
VALUES
  (
    11,
    8,
    'phone',
    'Classic Phone',
    'Halt ein Handy',
    10,
    122,
    'All'
  );
INSERT INTO
  `my247_shopitems` (
    `id`,
    `shopID`,
    `Item`,
    `label`,
    `description`,
    `amount`,
    `price`,
    `category`
  )
VALUES
  (
    12,
    8,
    'tosti',
    'Grilled Cheese Sandwich',
    'Geiles Sandwich ',
    98,
    10,
    'All'
  );
INSERT INTO
  `my247_shopitems` (
    `id`,
    `shopID`,
    `Item`,
    `label`,
    `description`,
    `amount`,
    `price`,
    `category`
  )
VALUES
  (
    13,
    8,
    'helmet',
    'Helmet',
    'Helm Slot: 123',
    1,
    1,
    'All'
  );

# ------------------------------------------------------------
# DATA DUMP FOR TABLE: my247_stores
# ------------------------------------------------------------

INSERT INTO
  `my247_stores` (
    `id`,
    `posX`,
    `posY`,
    `posZ`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `currentRevenue`,
    `totalRevenue`,
    `owner`,
    `ownerName`,
    `is_buyable`,
    `default_shop_type`
  )
VALUES
  (
    1,
    2557.56201171875,
    382.49432373046875,
    108.6229248046875,
    2549.4345703125,
    384.90863037109375,
    108.6229248046875,
    0,
    0,
    NULL,
    NULL,
    1,
    NULL
  );
INSERT INTO
  `my247_stores` (
    `id`,
    `posX`,
    `posY`,
    `posZ`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `currentRevenue`,
    `totalRevenue`,
    `owner`,
    `ownerName`,
    `is_buyable`,
    `default_shop_type`
  )
VALUES
  (
    8,
    374.33258056640625,
    326.4101257324219,
    103.56637573242188,
    378.3109130859375,
    333.22430419921875,
    103.56637573242188,
    142,
    142,
    'char1:5caae640338f53e1cc01192fe1de8a3a18335e93',
    'Logan Line',
    1,
    NULL
  );
INSERT INTO
  `my247_stores` (
    `id`,
    `posX`,
    `posY`,
    `posZ`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `currentRevenue`,
    `totalRevenue`,
    `owner`,
    `ownerName`,
    `is_buyable`,
    `default_shop_type`
  )
VALUES
  (
    9,
    -48.52273941040039,
    -1757.272216796875,
    29.420995712280273,
    -43.56715774536133,
    -1749.7384033203125,
    29.4210205078125,
    0,
    0,
    NULL,
    NULL,
    1,
    NULL
  );
INSERT INTO
  `my247_stores` (
    `id`,
    `posX`,
    `posY`,
    `posZ`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `currentRevenue`,
    `totalRevenue`,
    `owner`,
    `ownerName`,
    `is_buyable`,
    `default_shop_type`
  )
VALUES
  (
    10,
    1698.6517333984375,
    4924.77734375,
    42.063629150390625,
    1706.810791015625,
    4920.44873046875,
    42.063636779785156,
    0,
    0,
    NULL,
    NULL,
    1,
    NULL
  );
INSERT INTO
  `my247_stores` (
    `id`,
    `posX`,
    `posY`,
    `posZ`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `currentRevenue`,
    `totalRevenue`,
    `owner`,
    `ownerName`,
    `is_buyable`,
    `default_shop_type`
  )
VALUES
  (
    11,
    1729.4609375,
    6414.390625,
    35.0372314453125,
    1735.1934814453125,
    6420.22802734375,
    35.0372314453125,
    0,
    0,
    NULL,
    NULL,
    1,
    NULL
  );
INSERT INTO
  `my247_stores` (
    `id`,
    `posX`,
    `posY`,
    `posZ`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `currentRevenue`,
    `totalRevenue`,
    `owner`,
    `ownerName`,
    `is_buyable`,
    `default_shop_type`
  )
VALUES
  (
    12,
    1961.69580078125,
    3740.6259765625,
    32.343719482421875,
    1959.9630126953125,
    3748.744873046875,
    32.343719482421875,
    0,
    0,
    NULL,
    NULL,
    1,
    NULL
  );
INSERT INTO
  `my247_stores` (
    `id`,
    `posX`,
    `posY`,
    `posZ`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `currentRevenue`,
    `totalRevenue`,
    `owner`,
    `ownerName`,
    `is_buyable`,
    `default_shop_type`
  )
VALUES
  (
    13,
    -3039.202880859375,
    586.247314453125,
    7.908927917480469,
    -3047.544921875,
    586.107177734375,
    7.908927917480469,
    0,
    0,
    NULL,
    NULL,
    1,
    NULL
  );
INSERT INTO
  `my247_stores` (
    `id`,
    `posX`,
    `posY`,
    `posZ`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `currentRevenue`,
    `totalRevenue`,
    `owner`,
    `ownerName`,
    `is_buyable`,
    `default_shop_type`
  )
VALUES
  (
    14,
    -3241.89990234375,
    1001.4089965820312,
    12.823664665222168,
    -3249.5283203125,
    1004.9093017578125,
    12.83070182800293,
    0,
    0,
    NULL,
    NULL,
    1,
    NULL
  );
INSERT INTO
  `my247_stores` (
    `id`,
    `posX`,
    `posY`,
    `posZ`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `currentRevenue`,
    `totalRevenue`,
    `owner`,
    `ownerName`,
    `is_buyable`,
    `default_shop_type`
  )
VALUES
  (
    15,
    547.2683715820312,
    2671.299072265625,
    42.156494140625,
    545.894287109375,
    2663.14501953125,
    42.15650177001953,
    0,
    0,
    NULL,
    NULL,
    1,
    NULL
  );
INSERT INTO
  `my247_stores` (
    `id`,
    `posX`,
    `posY`,
    `posZ`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `currentRevenue`,
    `totalRevenue`,
    `owner`,
    `ownerName`,
    `is_buyable`,
    `default_shop_type`
  )
VALUES
  (
    16,
    2678.89111328125,
    3280.934326171875,
    55.24108123779297,
    2673.349853515625,
    3286.64794921875,
    55.2410888671875,
    0,
    0,
    NULL,
    NULL,
    1,
    NULL
  );
INSERT INTO
  `my247_stores` (
    `id`,
    `posX`,
    `posY`,
    `posZ`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `currentRevenue`,
    `totalRevenue`,
    `owner`,
    `ownerName`,
    `is_buyable`,
    `default_shop_type`
  )
VALUES
  (
    17,
    2678.972900390625,
    3280.966796875,
    55.24110412597656,
    2673.3720703125,
    3286.8896484375,
    55.24110794067383,
    0,
    0,
    NULL,
    NULL,
    1,
    NULL
  );
INSERT INTO
  `my247_stores` (
    `id`,
    `posX`,
    `posY`,
    `posZ`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `currentRevenue`,
    `totalRevenue`,
    `owner`,
    `ownerName`,
    `is_buyable`,
    `default_shop_type`
  )
VALUES
  (
    18,
    -1487.703857421875,
    -379.18572998046875,
    40.16337585449219,
    -1483.1771240234375,
    -376.1223449707031,
    40.16337585449219,
    0,
    0,
    NULL,
    NULL,
    1,
    NULL
  );
INSERT INTO
  `my247_stores` (
    `id`,
    `posX`,
    `posY`,
    `posZ`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `currentRevenue`,
    `totalRevenue`,
    `owner`,
    `ownerName`,
    `is_buyable`,
    `default_shop_type`
  )
VALUES
  (
    19,
    1136.167236328125,
    -982.0380859375,
    46.41579055786133,
    1130.8958740234375,
    -982.78271484375,
    46.41579055786133,
    0,
    0,
    NULL,
    NULL,
    1,
    NULL
  );
INSERT INTO
  `my247_stores` (
    `id`,
    `posX`,
    `posY`,
    `posZ`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `currentRevenue`,
    `totalRevenue`,
    `owner`,
    `ownerName`,
    `is_buyable`,
    `default_shop_type`
  )
VALUES
  (
    20,
    -1223.041259765625,
    -906.7164916992188,
    12.326359748840332,
    -1220.0985107421875,
    -911.274169921875,
    12.326360702514648,
    0,
    0,
    NULL,
    NULL,
    1,
    NULL
  );
INSERT INTO
  `my247_stores` (
    `id`,
    `posX`,
    `posY`,
    `posZ`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `currentRevenue`,
    `totalRevenue`,
    `owner`,
    `ownerName`,
    `is_buyable`,
    `default_shop_type`
  )
VALUES
  (
    21,
    -2968.375732421875,
    391.0101013183594,
    15.043318748474121,
    -2962.8447265625,
    390.4678039550781,
    15.043318748474121,
    0,
    0,
    NULL,
    NULL,
    1,
    NULL
  );
INSERT INTO
  `my247_stores` (
    `id`,
    `posX`,
    `posY`,
    `posZ`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `currentRevenue`,
    `totalRevenue`,
    `owner`,
    `ownerName`,
    `is_buyable`,
    `default_shop_type`
  )
VALUES
  (
    22,
    1166.208984375,
    2708.690673828125,
    38.1577262878418,
    1166.314453125,
    2714.3583984375,
    38.15773010253906,
    0,
    0,
    NULL,
    NULL,
    1,
    NULL
  );
INSERT INTO
  `my247_stores` (
    `id`,
    `posX`,
    `posY`,
    `posZ`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `currentRevenue`,
    `totalRevenue`,
    `owner`,
    `ownerName`,
    `is_buyable`,
    `default_shop_type`
  )
VALUES
  (
    23,
    1392.27734375,
    3604.24755859375,
    34.98093795776367,
    1390.345458984375,
    3607.8701171875,
    34.98093795776367,
    0,
    0,
    NULL,
    NULL,
    1,
    NULL
  );
INSERT INTO
  `my247_stores` (
    `id`,
    `posX`,
    `posY`,
    `posZ`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `currentRevenue`,
    `totalRevenue`,
    `owner`,
    `ownerName`,
    `is_buyable`,
    `default_shop_type`
  )
VALUES
  (
    24,
    26.109663009643555,
    -1347.3282470703125,
    29.497020721435547,
    28.37981605529785,
    -1339.4012451171875,
    29.497020721435547,
    0,
    0,
    NULL,
    NULL,
    1,
    NULL
  );
INSERT INTO
  `my247_stores` (
    `id`,
    `posX`,
    `posY`,
    `posZ`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `currentRevenue`,
    `totalRevenue`,
    `owner`,
    `ownerName`,
    `is_buyable`,
    `default_shop_type`
  )
VALUES
  (
    25,
    1163.16,
    -322.89,
    69.21,
    1160.23,
    -315.05,
    69.21,
    0,
    0,
    NULL,
    NULL,
    1,
    NULL
  );

# ------------------------------------------------------------
# DATA DUMP FOR TABLE: myfuel_balance
# ------------------------------------------------------------

INSERT INTO
  `myfuel_balance` (
    `uid`,
    `gas_station_id`,
    `costtype`,
    `fuel_type`,
    `fuel_amount`,
    `fuel_singleprice`,
    `totalprice`,
    `createddate`
  )
VALUES
  (
    1,
    18,
    'income',
    'benzin',
    6,
    5,
    30,
    '2024-12-22 15:45:50'
  );

# ------------------------------------------------------------
# DATA DUMP FOR TABLE: myfuel_classes
# ------------------------------------------------------------

INSERT INTO
  `myfuel_classes` (`uid`, `classname`, `fueltype`)
VALUES
  (1, 'boat', 'diesel');
INSERT INTO
  `myfuel_classes` (`uid`, `classname`, `fueltype`)
VALUES
  (3, 'planes', 'kerosin');
INSERT INTO
  `myfuel_classes` (`uid`, `classname`, `fueltype`)
VALUES
  (4, 'car', 'benzin');
INSERT INTO
  `myfuel_classes` (`uid`, `classname`, `fueltype`)
VALUES
  (5, 'car', 'diesel');

# ------------------------------------------------------------
# DATA DUMP FOR TABLE: myfuel_gas_stations
# ------------------------------------------------------------

INSERT INTO
  `myfuel_gas_stations` (
    `uid`,
    `posX`,
    `posY`,
    `posZ`,
    `vehicleClass`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `npc_heading`,
    `mission_spawn_poxX`,
    `mission_spawn_poxY`,
    `mission_spawn_poxZ`,
    `mission_spawn_heading`,
    `price`,
    `warehouse_level`,
    `owner`,
    `logo_name`,
    `is_buyable`
  )
VALUES
  (
    1,
    -2555.12,
    2334.27,
    33.07,
    'car',
    -2543.83,
    2316.04,
    33.21,
    212.0,
    -2525.2292,
    2339.4019,
    33.1464,
    212.0,
    50000,
    0,
    NULL,
    'ron',
    1
  );
INSERT INTO
  `myfuel_gas_stations` (
    `uid`,
    `posX`,
    `posY`,
    `posZ`,
    `vehicleClass`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `npc_heading`,
    `mission_spawn_poxX`,
    `mission_spawn_poxY`,
    `mission_spawn_poxZ`,
    `mission_spawn_heading`,
    `price`,
    `warehouse_level`,
    `owner`,
    `logo_name`,
    `is_buyable`
  )
VALUES
  (
    2,
    -2096.59,
    -321.48,
    13.16,
    'car',
    -2073.5,
    -327.35,
    13.31,
    83.0,
    -2068.8228,
    -307.457,
    13.2338,
    83.0,
    50000,
    0,
    NULL,
    'xero',
    1
  );
INSERT INTO
  `myfuel_gas_stations` (
    `uid`,
    `posX`,
    `posY`,
    `posZ`,
    `vehicleClass`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `npc_heading`,
    `mission_spawn_poxX`,
    `mission_spawn_poxY`,
    `mission_spawn_poxZ`,
    `mission_spawn_heading`,
    `price`,
    `warehouse_level`,
    `owner`,
    `logo_name`,
    `is_buyable`
  )
VALUES
  (
    3,
    -1799.41,
    802.81,
    138.65,
    'car',
    -1816.75,
    795.57,
    138.1,
    313.0,
    -1829.1769,
    807.726,
    139.2781,
    313.0,
    50000,
    0,
    NULL,
    'ltd',
    1
  );
INSERT INTO
  `myfuel_gas_stations` (
    `uid`,
    `posX`,
    `posY`,
    `posZ`,
    `vehicleClass`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `npc_heading`,
    `mission_spawn_poxX`,
    `mission_spawn_poxY`,
    `mission_spawn_poxZ`,
    `mission_spawn_heading`,
    `price`,
    `warehouse_level`,
    `owner`,
    `logo_name`,
    `is_buyable`
  )
VALUES
  (
    4,
    -1604.22,
    5256.73,
    2.07,
    'boat',
    -1606.07,
    5255.84,
    3.97,
    194.0,
    -1578.4677,
    5158.8159,
    19.8572,
    194.0,
    50000,
    0,
    NULL,
    'exxon',
    1
  );
INSERT INTO
  `myfuel_gas_stations` (
    `uid`,
    `posX`,
    `posY`,
    `posZ`,
    `vehicleClass`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `npc_heading`,
    `mission_spawn_poxX`,
    `mission_spawn_poxY`,
    `mission_spawn_poxZ`,
    `mission_spawn_heading`,
    `price`,
    `warehouse_level`,
    `owner`,
    `logo_name`,
    `is_buyable`
  )
VALUES
  (
    5,
    -1436.97,
    -276.55,
    46.2,
    'car',
    -1436.37,
    -260.38,
    46.26,
    134.0,
    -1437.4679,
    -253.7085,
    46.3661,
    134.0,
    50000,
    0,
    NULL,
    'ron',
    1
  );
INSERT INTO
  `myfuel_gas_stations` (
    `uid`,
    `posX`,
    `posY`,
    `posZ`,
    `vehicleClass`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `npc_heading`,
    `mission_spawn_poxX`,
    `mission_spawn_poxY`,
    `mission_spawn_poxZ`,
    `mission_spawn_heading`,
    `price`,
    `warehouse_level`,
    `owner`,
    `logo_name`,
    `is_buyable`
  )
VALUES
  (
    6,
    -913.6,
    -3047.77,
    13.94,
    'planes',
    -914.53,
    -3043.31,
    13.94,
    150.0,
    -894.2976,
    -3057.1165,
    13.9444,
    150.0,
    50000,
    0,
    NULL,
    'exxon',
    1
  );
INSERT INTO
  `myfuel_gas_stations` (
    `uid`,
    `posX`,
    `posY`,
    `posZ`,
    `vehicleClass`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `npc_heading`,
    `mission_spawn_poxX`,
    `mission_spawn_poxY`,
    `mission_spawn_poxZ`,
    `mission_spawn_heading`,
    `price`,
    `warehouse_level`,
    `owner`,
    `logo_name`,
    `is_buyable`
  )
VALUES
  (
    7,
    -804.78,
    -1505.68,
    0.5,
    'boat',
    -753.95,
    -1511.07,
    5.01,
    295.0,
    -745.2076,
    -1502.429,
    5.0005,
    295.0,
    50000,
    0,
    NULL,
    'exxon',
    1
  );
INSERT INTO
  `myfuel_gas_stations` (
    `uid`,
    `posX`,
    `posY`,
    `posZ`,
    `vehicleClass`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `npc_heading`,
    `mission_spawn_poxX`,
    `mission_spawn_poxY`,
    `mission_spawn_poxZ`,
    `mission_spawn_heading`,
    `price`,
    `warehouse_level`,
    `owner`,
    `logo_name`,
    `is_buyable`
  )
VALUES
  (
    8,
    -723.29,
    -935.55,
    19.21,
    'car',
    -702.56,
    -917.38,
    19.21,
    160.0,
    -729.6887,
    -913.9202,
    19.1256,
    160.0,
    50000,
    0,
    NULL,
    'ltd',
    1
  );
INSERT INTO
  `myfuel_gas_stations` (
    `uid`,
    `posX`,
    `posY`,
    `posZ`,
    `vehicleClass`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `npc_heading`,
    `mission_spawn_poxX`,
    `mission_spawn_poxY`,
    `mission_spawn_poxZ`,
    `mission_spawn_heading`,
    `price`,
    `warehouse_level`,
    `owner`,
    `logo_name`,
    `is_buyable`
  )
VALUES
  (
    9,
    -525.35,
    -1211.32,
    18.18,
    'car',
    -508.99,
    -1212.62,
    18.55,
    309.0,
    -509.2644,
    -1200.0907,
    19.7077,
    309.0,
    50000,
    0,
    NULL,
    'xero',
    1
  );
INSERT INTO
  `myfuel_gas_stations` (
    `uid`,
    `posX`,
    `posY`,
    `posZ`,
    `vehicleClass`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `npc_heading`,
    `mission_spawn_poxX`,
    `mission_spawn_poxY`,
    `mission_spawn_poxZ`,
    `mission_spawn_heading`,
    `price`,
    `warehouse_level`,
    `owner`,
    `logo_name`,
    `is_buyable`
  )
VALUES
  (
    10,
    -319.42,
    -1471.81,
    30.54,
    'car',
    -341.78,
    -1475.02,
    30.75,
    271.0,
    -318.9482,
    -1495.8295,
    30.6272,
    271.0,
    50000,
    0,
    NULL,
    'globe_oil',
    1
  );
INSERT INTO
  `myfuel_gas_stations` (
    `uid`,
    `posX`,
    `posY`,
    `posZ`,
    `vehicleClass`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `npc_heading`,
    `mission_spawn_poxX`,
    `mission_spawn_poxY`,
    `mission_spawn_poxZ`,
    `mission_spawn_heading`,
    `price`,
    `warehouse_level`,
    `owner`,
    `logo_name`,
    `is_buyable`
  )
VALUES
  (
    11,
    -215.65,
    6199.4,
    31.49,
    'car',
    -236.51,
    6201.91,
    31.93,
    226.0,
    -243.2813,
    6193.0444,
    31.575,
    226.0,
    50000,
    0,
    NULL,
    'xero',
    1
  );
INSERT INTO
  `myfuel_gas_stations` (
    `uid`,
    `posX`,
    `posY`,
    `posZ`,
    `vehicleClass`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `npc_heading`,
    `mission_spawn_poxX`,
    `mission_spawn_poxY`,
    `mission_spawn_poxZ`,
    `mission_spawn_heading`,
    `price`,
    `warehouse_level`,
    `owner`,
    `logo_name`,
    `is_buyable`
  )
VALUES
  (
    12,
    -94.2,
    6419.49,
    31.48,
    'car',
    -79.8,
    6416.03,
    31.63,
    45.0,
    -76.8395,
    6430.1455,
    31.5377,
    45.0,
    50000,
    0,
    NULL,
    'xero',
    1
  );
INSERT INTO
  `myfuel_gas_stations` (
    `uid`,
    `posX`,
    `posY`,
    `posZ`,
    `vehicleClass`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `npc_heading`,
    `mission_spawn_poxX`,
    `mission_spawn_poxY`,
    `mission_spawn_poxZ`,
    `mission_spawn_heading`,
    `price`,
    `warehouse_level`,
    `owner`,
    `logo_name`,
    `is_buyable`
  )
VALUES
  (
    13,
    -70.51,
    -1761.25,
    29.65,
    'car',
    -47.85,
    -1762.04,
    29.43,
    46.0,
    -64.7017,
    -1743.745,
    29.4062,
    46.0,
    50000,
    0,
    NULL,
    'ltd',
    1
  );
INSERT INTO
  `myfuel_gas_stations` (
    `uid`,
    `posX`,
    `posY`,
    `posZ`,
    `vehicleClass`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `npc_heading`,
    `mission_spawn_poxX`,
    `mission_spawn_poxY`,
    `mission_spawn_poxZ`,
    `mission_spawn_heading`,
    `price`,
    `warehouse_level`,
    `owner`,
    `logo_name`,
    `is_buyable`
  )
VALUES
  (
    14,
    49.8,
    2779.31,
    58.04,
    'car',
    50.7,
    2787.28,
    57.87,
    139.0,
    67.0266,
    2784.0793,
    57.8782,
    139.0,
    50000,
    0,
    NULL,
    'xero',
    1
  );
INSERT INTO
  `myfuel_gas_stations` (
    `uid`,
    `posX`,
    `posY`,
    `posZ`,
    `vehicleClass`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `npc_heading`,
    `mission_spawn_poxX`,
    `mission_spawn_poxY`,
    `mission_spawn_poxZ`,
    `mission_spawn_heading`,
    `price`,
    `warehouse_level`,
    `owner`,
    `logo_name`,
    `is_buyable`
  )
VALUES
  (
    15,
    175.55,
    -1562.21,
    29.26,
    'car',
    159.29,
    -1561.61,
    29.26,
    216.0,
    181.4231,
    -1548.0464,
    29.2603,
    216.0,
    50000,
    0,
    NULL,
    'ron',
    1
  );
INSERT INTO
  `myfuel_gas_stations` (
    `uid`,
    `posX`,
    `posY`,
    `posZ`,
    `vehicleClass`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `npc_heading`,
    `mission_spawn_poxX`,
    `mission_spawn_poxY`,
    `mission_spawn_poxZ`,
    `mission_spawn_heading`,
    `price`,
    `warehouse_level`,
    `owner`,
    `logo_name`,
    `is_buyable`
  )
VALUES
  (
    16,
    179.82,
    6602.84,
    31.86,
    'car',
    205.23,
    6615.18,
    31.65,
    182.0,
    196.6132,
    6626.2354,
    31.6718,
    182.0,
    50000,
    0,
    NULL,
    'ron',
    1
  );
INSERT INTO
  `myfuel_gas_stations` (
    `uid`,
    `posX`,
    `posY`,
    `posZ`,
    `vehicleClass`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `npc_heading`,
    `mission_spawn_poxX`,
    `mission_spawn_poxY`,
    `mission_spawn_poxZ`,
    `mission_spawn_heading`,
    `price`,
    `warehouse_level`,
    `owner`,
    `logo_name`,
    `is_buyable`
  )
VALUES
  (
    17,
    263.92,
    2607.41,
    44.98,
    'car',
    252.41,
    2596.48,
    44.84,
    19.0,
    232.4394,
    2597.9338,
    45.4596,
    19.0,
    50000,
    0,
    NULL,
    'globe_oil',
    1
  );
INSERT INTO
  `myfuel_gas_stations` (
    `uid`,
    `posX`,
    `posY`,
    `posZ`,
    `vehicleClass`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `npc_heading`,
    `mission_spawn_poxX`,
    `mission_spawn_poxY`,
    `mission_spawn_poxZ`,
    `mission_spawn_heading`,
    `price`,
    `warehouse_level`,
    `owner`,
    `logo_name`,
    `is_buyable`
  )
VALUES
  (
    18,
    264.95,
    -1259.45,
    26.4,
    'car',
    289.07,
    -1253.31,
    29.44,
    92.0,
    293.4498,
    -1246.2234,
    29.3677,
    92.0,
    50000,
    0,
    NULL,
    'xero',
    1
  );
INSERT INTO
  `myfuel_gas_stations` (
    `uid`,
    `posX`,
    `posY`,
    `posZ`,
    `vehicleClass`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `npc_heading`,
    `mission_spawn_poxX`,
    `mission_spawn_poxY`,
    `mission_spawn_poxZ`,
    `mission_spawn_heading`,
    `price`,
    `warehouse_level`,
    `owner`,
    `logo_name`,
    `is_buyable`
  )
VALUES
  (
    19,
    620.8,
    268.73,
    103.08,
    'car',
    642.22,
    260.59,
    103.29,
    84.0,
    631.0021,
    251.9641,
    103.1777,
    84.0,
    50000,
    0,
    NULL,
    'globe_oil',
    1
  );
INSERT INTO
  `myfuel_gas_stations` (
    `uid`,
    `posX`,
    `posY`,
    `posZ`,
    `vehicleClass`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `npc_heading`,
    `mission_spawn_poxX`,
    `mission_spawn_poxY`,
    `mission_spawn_poxZ`,
    `mission_spawn_heading`,
    `price`,
    `warehouse_level`,
    `owner`,
    `logo_name`,
    `is_buyable`
  )
VALUES
  (
    20,
    819.61,
    -1028.2,
    26.4,
    'car',
    817.96,
    -1039.97,
    26.75,
    17.0,
    827.0495,
    -1040.9393,
    26.9996,
    17.0,
    50000,
    0,
    NULL,
    'ron',
    1
  );
INSERT INTO
  `myfuel_gas_stations` (
    `uid`,
    `posX`,
    `posY`,
    `posZ`,
    `vehicleClass`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `npc_heading`,
    `mission_spawn_poxX`,
    `mission_spawn_poxY`,
    `mission_spawn_poxZ`,
    `mission_spawn_heading`,
    `price`,
    `warehouse_level`,
    `owner`,
    `logo_name`,
    `is_buyable`
  )
VALUES
  (
    21,
    1039.12,
    2671.3,
    39.55,
    'car',
    1033.27,
    2662.66,
    39.55,
    1.0,
    1026.6689,
    2661.1965,
    39.6368,
    1.0,
    50000,
    0,
    NULL,
    'globe_oil',
    1
  );
INSERT INTO
  `myfuel_gas_stations` (
    `uid`,
    `posX`,
    `posY`,
    `posZ`,
    `vehicleClass`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `npc_heading`,
    `mission_spawn_poxX`,
    `mission_spawn_poxY`,
    `mission_spawn_poxZ`,
    `mission_spawn_heading`,
    `price`,
    `warehouse_level`,
    `owner`,
    `logo_name`,
    `is_buyable`
  )
VALUES
  (
    22,
    1180.95,
    -329.84,
    69.31,
    'car',
    1168.61,
    -323.93,
    69.3,
    188.0,
    1164.658,
    -334.321,
    68.841,
    188.0,
    50000,
    0,
    NULL,
    'ltd',
    1
  );
INSERT INTO
  `myfuel_gas_stations` (
    `uid`,
    `posX`,
    `posY`,
    `posZ`,
    `vehicleClass`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `npc_heading`,
    `mission_spawn_poxX`,
    `mission_spawn_poxY`,
    `mission_spawn_poxZ`,
    `mission_spawn_heading`,
    `price`,
    `warehouse_level`,
    `owner`,
    `logo_name`,
    `is_buyable`
  )
VALUES
  (
    23,
    1208.03,
    2660.48,
    37.89,
    'car',
    1202.73,
    2654.38,
    37.85,
    325.0,
    1207.972,
    2643.3528,
    37.9142,
    325.0,
    50000,
    0,
    NULL,
    'globe_oil',
    1
  );
INSERT INTO
  `myfuel_gas_stations` (
    `uid`,
    `posX`,
    `posY`,
    `posZ`,
    `vehicleClass`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `npc_heading`,
    `mission_spawn_poxX`,
    `mission_spawn_poxY`,
    `mission_spawn_poxZ`,
    `mission_spawn_heading`,
    `price`,
    `warehouse_level`,
    `owner`,
    `logo_name`,
    `is_buyable`
  )
VALUES
  (
    24,
    1208.6,
    -1402.28,
    35.22,
    'car',
    1211.49,
    -1389.61,
    35.37,
    181.0,
    1199.8217,
    -1387.2134,
    35.3127,
    181.0,
    50000,
    0,
    NULL,
    'ron',
    1
  );
INSERT INTO
  `myfuel_gas_stations` (
    `uid`,
    `posX`,
    `posY`,
    `posZ`,
    `vehicleClass`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `npc_heading`,
    `mission_spawn_poxX`,
    `mission_spawn_poxY`,
    `mission_spawn_poxZ`,
    `mission_spawn_heading`,
    `price`,
    `warehouse_level`,
    `owner`,
    `logo_name`,
    `is_buyable`
  )
VALUES
  (
    25,
    1687.26,
    4929.63,
    42.07,
    'car',
    1693.44,
    4920.89,
    42.07,
    57.0,
    1700.8508,
    4946.3682,
    42.5559,
    57.0,
    50000,
    0,
    NULL,
    'ltd',
    1
  );
INSERT INTO
  `myfuel_gas_stations` (
    `uid`,
    `posX`,
    `posY`,
    `posZ`,
    `vehicleClass`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `npc_heading`,
    `mission_spawn_poxX`,
    `mission_spawn_poxY`,
    `mission_spawn_poxZ`,
    `mission_spawn_heading`,
    `price`,
    `warehouse_level`,
    `owner`,
    `logo_name`,
    `is_buyable`
  )
VALUES
  (
    26,
    1702,
    6416.99,
    32.76,
    'car',
    1705.71,
    6425.06,
    32.76,
    182.0,
    1686.797,
    6429.8267,
    32.4836,
    182.0,
    50000,
    0,
    NULL,
    'globe_oil',
    1
  );
INSERT INTO
  `myfuel_gas_stations` (
    `uid`,
    `posX`,
    `posY`,
    `posZ`,
    `vehicleClass`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `npc_heading`,
    `mission_spawn_poxX`,
    `mission_spawn_poxY`,
    `mission_spawn_poxZ`,
    `mission_spawn_heading`,
    `price`,
    `warehouse_level`,
    `owner`,
    `logo_name`,
    `is_buyable`
  )
VALUES
  (
    27,
    2005,
    3774.2,
    32.4,
    'car',
    2004.92,
    3780.52,
    32.18,
    208.0,
    1982.6167,
    3777.9482,
    32.267,
    208.0,
    50000,
    0,
    NULL,
    'xero',
    1
  );
INSERT INTO
  `myfuel_gas_stations` (
    `uid`,
    `posX`,
    `posY`,
    `posZ`,
    `vehicleClass`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `npc_heading`,
    `mission_spawn_poxX`,
    `mission_spawn_poxY`,
    `mission_spawn_poxZ`,
    `mission_spawn_heading`,
    `price`,
    `warehouse_level`,
    `owner`,
    `logo_name`,
    `is_buyable`
  )
VALUES
  (
    28,
    2539.33,
    2594.61,
    37.94,
    'car',
    2544.05,
    2591.54,
    37.94,
    21.0,
    2536.7539,
    2579.0234,
    38.0314,
    21.0,
    50000,
    0,
    NULL,
    'globe_oil',
    1
  );
INSERT INTO
  `myfuel_gas_stations` (
    `uid`,
    `posX`,
    `posY`,
    `posZ`,
    `vehicleClass`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `npc_heading`,
    `mission_spawn_poxX`,
    `mission_spawn_poxY`,
    `mission_spawn_poxZ`,
    `mission_spawn_heading`,
    `price`,
    `warehouse_level`,
    `owner`,
    `logo_name`,
    `is_buyable`
  )
VALUES
  (
    29,
    2581.17,
    362.01,
    108.46,
    'car',
    2559.89,
    358.9,
    108.62,
    174.0,
    2585.1331,
    412.3998,
    108.5436,
    174.0,
    50000,
    0,
    NULL,
    'ron',
    1
  );
INSERT INTO
  `myfuel_gas_stations` (
    `uid`,
    `posX`,
    `posY`,
    `posZ`,
    `vehicleClass`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `npc_heading`,
    `mission_spawn_poxX`,
    `mission_spawn_poxY`,
    `mission_spawn_poxZ`,
    `mission_spawn_heading`,
    `price`,
    `warehouse_level`,
    `owner`,
    `logo_name`,
    `is_buyable`
  )
VALUES
  (
    30,
    2679.93,
    3264.09,
    55.24,
    'car',
    2674.57,
    3267.01,
    55.24,
    154.0,
    2649.0627,
    3272.5957,
    55.327,
    154.0,
    50000,
    0,
    NULL,
    'xero',
    1
  );
INSERT INTO
  `myfuel_gas_stations` (
    `uid`,
    `posX`,
    `posY`,
    `posZ`,
    `vehicleClass`,
    `admin_posX`,
    `admin_posY`,
    `admin_posZ`,
    `npc_heading`,
    `mission_spawn_poxX`,
    `mission_spawn_poxY`,
    `mission_spawn_poxZ`,
    `mission_spawn_heading`,
    `price`,
    `warehouse_level`,
    `owner`,
    `logo_name`,
    `is_buyable`
  )
VALUES
  (
    31,
    3852.02,
    4459.73,
    1.85,
    'boat',
    3858.36,
    4460.12,
    1.82,
    84.0,
    3810.6631,
    4461.1675,
    4.2896,
    84.0,
    50000,
    0,
    NULL,
    'exxon',
    1
  );

# ------------------------------------------------------------
# DATA DUMP FOR TABLE: myfuel_income_expenses
# ------------------------------------------------------------

INSERT INTO
  `myfuel_income_expenses` (
    `gas_station_id`,
    `total_income`,
    `total_expenses`,
    `last_update`
  )
VALUES
  (1, 0, 0, '2024-12-08 01:32:22');
INSERT INTO
  `myfuel_income_expenses` (
    `gas_station_id`,
    `total_income`,
    `total_expenses`,
    `last_update`
  )
VALUES
  (2, 0, 0, '2024-12-08 01:32:22');
INSERT INTO
  `myfuel_income_expenses` (
    `gas_station_id`,
    `total_income`,
    `total_expenses`,
    `last_update`
  )
VALUES
  (3, 0, 0, '2024-12-08 01:32:22');
INSERT INTO
  `myfuel_income_expenses` (
    `gas_station_id`,
    `total_income`,
    `total_expenses`,
    `last_update`
  )
VALUES
  (4, 0, 0, '2024-12-08 01:32:22');
INSERT INTO
  `myfuel_income_expenses` (
    `gas_station_id`,
    `total_income`,
    `total_expenses`,
    `last_update`
  )
VALUES
  (5, 0, 0, '2024-12-08 01:32:22');
INSERT INTO
  `myfuel_income_expenses` (
    `gas_station_id`,
    `total_income`,
    `total_expenses`,
    `last_update`
  )
VALUES
  (6, 0, 0, '2024-12-08 01:32:22');
INSERT INTO
  `myfuel_income_expenses` (
    `gas_station_id`,
    `total_income`,
    `total_expenses`,
    `last_update`
  )
VALUES
  (7, 0, 0, '2024-12-08 01:32:22');
INSERT INTO
  `myfuel_income_expenses` (
    `gas_station_id`,
    `total_income`,
    `total_expenses`,
    `last_update`
  )
VALUES
  (8, 0, 0, '2024-12-08 01:32:22');
INSERT INTO
  `myfuel_income_expenses` (
    `gas_station_id`,
    `total_income`,
    `total_expenses`,
    `last_update`
  )
VALUES
  (9, 0, 0, '2024-12-08 01:32:22');
INSERT INTO
  `myfuel_income_expenses` (
    `gas_station_id`,
    `total_income`,
    `total_expenses`,
    `last_update`
  )
VALUES
  (10, 0, 0, '2024-12-08 01:32:22');
INSERT INTO
  `myfuel_income_expenses` (
    `gas_station_id`,
    `total_income`,
    `total_expenses`,
    `last_update`
  )
VALUES
  (11, 0, 0, '2024-12-08 01:32:22');
INSERT INTO
  `myfuel_income_expenses` (
    `gas_station_id`,
    `total_income`,
    `total_expenses`,
    `last_update`
  )
VALUES
  (12, 0, 0, '2024-12-08 01:32:22');
INSERT INTO
  `myfuel_income_expenses` (
    `gas_station_id`,
    `total_income`,
    `total_expenses`,
    `last_update`
  )
VALUES
  (13, 0, 0, '2024-12-08 01:32:22');
INSERT INTO
  `myfuel_income_expenses` (
    `gas_station_id`,
    `total_income`,
    `total_expenses`,
    `last_update`
  )
VALUES
  (14, 0, 0, '2024-12-08 01:32:22');
INSERT INTO
  `myfuel_income_expenses` (
    `gas_station_id`,
    `total_income`,
    `total_expenses`,
    `last_update`
  )
VALUES
  (15, 0, 0, '2024-12-08 01:32:22');
INSERT INTO
  `myfuel_income_expenses` (
    `gas_station_id`,
    `total_income`,
    `total_expenses`,
    `last_update`
  )
VALUES
  (16, 0, 0, '2024-12-08 01:32:22');
INSERT INTO
  `myfuel_income_expenses` (
    `gas_station_id`,
    `total_income`,
    `total_expenses`,
    `last_update`
  )
VALUES
  (17, 0, 0, '2024-12-08 01:32:22');
INSERT INTO
  `myfuel_income_expenses` (
    `gas_station_id`,
    `total_income`,
    `total_expenses`,
    `last_update`
  )
VALUES
  (18, 30, 0, '2024-12-22 15:45:50');
INSERT INTO
  `myfuel_income_expenses` (
    `gas_station_id`,
    `total_income`,
    `total_expenses`,
    `last_update`
  )
VALUES
  (19, 0, 0, '2024-12-08 01:32:22');
INSERT INTO
  `myfuel_income_expenses` (
    `gas_station_id`,
    `total_income`,
    `total_expenses`,
    `last_update`
  )
VALUES
  (20, 0, 0, '2024-12-08 01:32:22');
INSERT INTO
  `myfuel_income_expenses` (
    `gas_station_id`,
    `total_income`,
    `total_expenses`,
    `last_update`
  )
VALUES
  (21, 0, 0, '2024-12-08 01:32:22');
INSERT INTO
  `myfuel_income_expenses` (
    `gas_station_id`,
    `total_income`,
    `total_expenses`,
    `last_update`
  )
VALUES
  (22, 0, 0, '2024-12-08 01:32:22');
INSERT INTO
  `myfuel_income_expenses` (
    `gas_station_id`,
    `total_income`,
    `total_expenses`,
    `last_update`
  )
VALUES
  (23, 0, 0, '2024-12-08 01:32:22');
INSERT INTO
  `myfuel_income_expenses` (
    `gas_station_id`,
    `total_income`,
    `total_expenses`,
    `last_update`
  )
VALUES
  (24, 0, 0, '2024-12-08 01:32:22');
INSERT INTO
  `myfuel_income_expenses` (
    `gas_station_id`,
    `total_income`,
    `total_expenses`,
    `last_update`
  )
VALUES
  (25, 0, 0, '2024-12-08 01:32:22');
INSERT INTO
  `myfuel_income_expenses` (
    `gas_station_id`,
    `total_income`,
    `total_expenses`,
    `last_update`
  )
VALUES
  (26, 0, 0, '2024-12-08 01:32:22');
INSERT INTO
  `myfuel_income_expenses` (
    `gas_station_id`,
    `total_income`,
    `total_expenses`,
    `last_update`
  )
VALUES
  (27, 0, 0, '2024-12-08 01:32:22');
INSERT INTO
  `myfuel_income_expenses` (
    `gas_station_id`,
    `total_income`,
    `total_expenses`,
    `last_update`
  )
VALUES
  (28, 0, 0, '2024-12-08 01:32:22');
INSERT INTO
  `myfuel_income_expenses` (
    `gas_station_id`,
    `total_income`,
    `total_expenses`,
    `last_update`
  )
VALUES
  (29, 0, 0, '2024-12-08 01:32:22');
INSERT INTO
  `myfuel_income_expenses` (
    `gas_station_id`,
    `total_income`,
    `total_expenses`,
    `last_update`
  )
VALUES
  (30, 0, 0, '2024-12-08 01:32:22');
INSERT INTO
  `myfuel_income_expenses` (
    `gas_station_id`,
    `total_income`,
    `total_expenses`,
    `last_update`
  )
VALUES
  (31, 0, 0, '2024-12-08 01:32:22');

# ------------------------------------------------------------
# DATA DUMP FOR TABLE: myfuel_stocks
# ------------------------------------------------------------

INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (1, 'benzin', 3.75, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (1, 'diesel', 2.48, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (2, 'benzin', 3.31, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (2, 'diesel', 3.74, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (3, 'benzin', 3.01, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (3, 'diesel', 2.5, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (4, 'diesel', 3.59, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (5, 'benzin', 3.7, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (5, 'diesel', 3.57, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (6, 'kerosin', 3.19, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (7, 'diesel', 2.84, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (8, 'benzin', 3.61, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (8, 'diesel', 2.78, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (9, 'benzin', 3.37, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (9, 'diesel', 2.54, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (10, 'benzin', 3.97, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (10, 'diesel', 2.46, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (11, 'benzin', 4.53, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (11, 'diesel', 3.06, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (12, 'benzin', 3.87, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (12, 'diesel', 2.35, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (13, 'benzin', 4.37, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (13, 'diesel', 3.62, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (14, 'benzin', 3.39, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (14, 'diesel', 2.94, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (15, 'benzin', 4.07, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (15, 'diesel', 2.31, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (16, 'benzin', 4.19, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (16, 'diesel', 3.71, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (17, 'benzin', 4.92, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (17, 'diesel', 2.7, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (18, 'benzin', 4.45, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (18, 'diesel', 2.88, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (19, 'benzin', 4.26, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (19, 'diesel', 2.79, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (20, 'benzin', 3.7, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (20, 'diesel', 2.57, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (21, 'benzin', 3.46, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (21, 'diesel', 2.6, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (22, 'benzin', 4.37, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (22, 'diesel', 3.65, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (23, 'benzin', 3.83, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (23, 'diesel', 2.88, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (24, 'benzin', 4.04, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (24, 'diesel', 3.48, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (25, 'benzin', 3.72, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (25, 'diesel', 3.76, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (26, 'benzin', 3.14, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (26, 'diesel', 2.78, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (27, 'benzin', 3, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (27, 'diesel', 3.12, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (28, 'benzin', 4.3, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (28, 'diesel', 3.77, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (29, 'benzin', 3.23, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (29, 'diesel', 2.88, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (30, 'benzin', 3.67, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (30, 'diesel', 2.29, 1500, 1);
INSERT INTO
  `myfuel_stocks` (
    `gas_station_id`,
    `fuel_type`,
    `price_per_liter`,
    `stock`,
    `updated`
  )
VALUES
  (31, 'diesel', 3.59, 1500, 1);

# ------------------------------------------------------------
# DATA DUMP FOR TABLE: owned_vehicles
# ------------------------------------------------------------

INSERT INTO
  `owned_vehicles` (
    `owner`,
    `plate`,
    `vehicle`,
    `type`,
    `milage`,
    `hat_tempomat`
  )
VALUES
  (
    'char1:5caae640338f53e1cc01192fe1de8a3a18335e93',
    'TTI 902',
    '{\"model\":1663218586,\"plate\":\"TTI 902\"}',
    'car',
    2.0080508113958637,
    1
  );
INSERT INTO
  `owned_vehicles` (
    `owner`,
    `plate`,
    `vehicle`,
    `type`,
    `milage`,
    `hat_tempomat`
  )
VALUES
  (
    'char1:5caae640338f53e1cc01192fe1de8a3a18335e93',
    'MVF 102',
    '{\"plate\":\"MVF 102\",\"model\":1663218586}',
    'car',
    3.043893913514913,
    0
  );
INSERT INTO
  `owned_vehicles` (
    `owner`,
    `plate`,
    `vehicle`,
    `type`,
    `milage`,
    `hat_tempomat`
  )
VALUES
  (
    'char1:5caae640338f53e1cc01192fe1de8a3a18335e93',
    'FPQ 561',
    '{\"plate\":\"FPQ 561\",\"model\":1663218586}',
    'car',
    23.566764440366413,
    0
  );
INSERT INTO
  `owned_vehicles` (
    `owner`,
    `plate`,
    `vehicle`,
    `type`,
    `milage`,
    `hat_tempomat`
  )
VALUES
  (
    'char1:5caae640338f53e1cc01192fe1de8a3a18335e93',
    'MBY 507',
    '{\"model\":1663218586,\"plate\":\"MBY 507\"}',
    'car',
    22.689424212890057,
    0
  );
INSERT INTO
  `owned_vehicles` (
    `owner`,
    `plate`,
    `vehicle`,
    `type`,
    `milage`,
    `hat_tempomat`
  )
VALUES
  (
    'char1:5caae640338f53e1cc01192fe1de8a3a18335e93',
    'EGL 516',
    '{\"plate\":\"EGL 516\",\"model\":1663218586}',
    'car',
    0.8224820748567581,
    0
  );
INSERT INTO
  `owned_vehicles` (
    `owner`,
    `plate`,
    `vehicle`,
    `type`,
    `milage`,
    `hat_tempomat`
  )
VALUES
  (
    'char1:5caae640338f53e1cc01192fe1de8a3a18335e93',
    'UHH 015',
    '{\"plate\":\"UHH 015\",\"model\":1663218586}',
    'car',
    6.177041736602783,
    0
  );
INSERT INTO
  `owned_vehicles` (
    `owner`,
    `plate`,
    `vehicle`,
    `type`,
    `milage`,
    `hat_tempomat`
  )
VALUES
  (
    'char1:5caae640338f53e1cc01192fe1de8a3a18335e93',
    'AZN 273',
    '{\"plate\":\"AZN 273\",\"model\":1663218586}',
    'car',
    6.422590057817987,
    0
  );

# ------------------------------------------------------------
# DATA DUMP FOR TABLE: pefcl_accounts
# ------------------------------------------------------------

INSERT INTO
  `pefcl_accounts` (
    `id`,
    `number`,
    `accountName`,
    `isDefault`,
    `ownerIdentifier`,
    `role`,
    `balance`,
    `type`,
    `createdAt`,
    `updatedAt`,
    `deletedAt`
  )
VALUES
  (
    1,
    '920,7870-0580-0873',
    'Personal account',
    1,
    'char1:5caae640338f53e1cc01192fe1de8a3a18335e93',
    'owner',
    1827000,
    'personal',
    '2024-12-12 12:34:39',
    '2024-12-25 02:37:24',
    NULL
  );
INSERT INTO
  `pefcl_accounts` (
    `id`,
    `number`,
    `accountName`,
    `isDefault`,
    `ownerIdentifier`,
    `role`,
    `balance`,
    `type`,
    `createdAt`,
    `updatedAt`,
    `deletedAt`
  )
VALUES
  (
    2,
    '920,4147-0614-3048',
    'Line Motorsports',
    0,
    'char1:5caae640338f53e1cc01192fe1de8a3a18335e93',
    'owner',
    250500,
    'shared',
    '2024-12-12 12:36:31',
    '2024-12-12 12:41:20',
    NULL
  );
INSERT INTO
  `pefcl_accounts` (
    `id`,
    `number`,
    `accountName`,
    `isDefault`,
    `ownerIdentifier`,
    `role`,
    `balance`,
    `type`,
    `createdAt`,
    `updatedAt`,
    `deletedAt`
  )
VALUES
  (
    3,
    '920,4650-2036-2088',
    'Sparkonto',
    0,
    'char1:5caae640338f53e1cc01192fe1de8a3a18335e93',
    'owner',
    500,
    'personal',
    '2024-12-12 12:40:40',
    '2024-12-12 15:29:42',
    NULL
  );
INSERT INTO
  `pefcl_accounts` (
    `id`,
    `number`,
    `accountName`,
    `isDefault`,
    `ownerIdentifier`,
    `role`,
    `balance`,
    `type`,
    `createdAt`,
    `updatedAt`,
    `deletedAt`
  )
VALUES
  (
    4,
    '920,4364-2237-3321',
    '1',
    0,
    'char1:5caae640338f53e1cc01192fe1de8a3a18335e93',
    'owner',
    500,
    'personal',
    '2024-12-12 14:27:23',
    '2024-12-12 14:27:38',
    '2024-12-12 14:27:38'
  );
INSERT INTO
  `pefcl_accounts` (
    `id`,
    `number`,
    `accountName`,
    `isDefault`,
    `ownerIdentifier`,
    `role`,
    `balance`,
    `type`,
    `createdAt`,
    `updatedAt`,
    `deletedAt`
  )
VALUES
  (
    5,
    '920,6008-2775-3663',
    '2',
    0,
    'char1:5caae640338f53e1cc01192fe1de8a3a18335e93',
    'owner',
    500,
    'personal',
    '2024-12-12 14:27:28',
    '2024-12-12 14:27:40',
    '2024-12-12 14:27:40'
  );
INSERT INTO
  `pefcl_accounts` (
    `id`,
    `number`,
    `accountName`,
    `isDefault`,
    `ownerIdentifier`,
    `role`,
    `balance`,
    `type`,
    `createdAt`,
    `updatedAt`,
    `deletedAt`
  )
VALUES
  (
    6,
    '920,7348-1565-1224',
    'Privates Konto',
    1,
    'char1:14a6b6d73875b7897c5eff90cb87bd9ace807041',
    'owner',
    90000,
    'personal',
    '2025-01-11 21:16:35',
    '2025-01-11 21:16:35',
    NULL
  );

# ------------------------------------------------------------
# DATA DUMP FOR TABLE: pefcl_cash
# ------------------------------------------------------------


# ------------------------------------------------------------
# DATA DUMP FOR TABLE: pefcl_external_accounts
# ------------------------------------------------------------


# ------------------------------------------------------------
# DATA DUMP FOR TABLE: pefcl_invoices
# ------------------------------------------------------------


# ------------------------------------------------------------
# DATA DUMP FOR TABLE: pefcl_shared_accounts
# ------------------------------------------------------------

INSERT INTO
  `pefcl_shared_accounts` (
    `id`,
    `userIdentifier`,
    `name`,
    `role`,
    `createdAt`,
    `updatedAt`,
    `deletedAt`,
    `accountId`
  )
VALUES
  (
    1,
    'char1:5caae640338f53e1cc01192fe1de8a3a18335e93',
    'Logan Line',
    'owner',
    '2024-12-12 12:36:31',
    '2024-12-12 12:36:31',
    NULL,
    2
  );

# ------------------------------------------------------------
# DATA DUMP FOR TABLE: pefcl_transactions
# ------------------------------------------------------------

INSERT INTO
  `pefcl_transactions` (
    `id`,
    `message`,
    `amount`,
    `type`,
    `createdAt`,
    `updatedAt`,
    `toAccountId`,
    `fromAccountId`
  )
VALUES
  (
    1,
    'Withdrew $10,000 from account. #1',
    10000,
    'Outgoing',
    '2024-12-12 12:35:37',
    '2024-12-12 12:35:38',
    NULL,
    1
  );
INSERT INTO
  `pefcl_transactions` (
    `id`,
    `message`,
    `amount`,
    `type`,
    `createdAt`,
    `updatedAt`,
    `toAccountId`,
    `fromAccountId`
  )
VALUES
  (
    2,
    'Opened a new account #2',
    1000,
    'Outgoing',
    '2024-12-12 12:36:31',
    '2024-12-12 12:36:31',
    NULL,
    1
  );
INSERT INTO
  `pefcl_transactions` (
    `id`,
    `message`,
    `amount`,
    `type`,
    `createdAt`,
    `updatedAt`,
    `toAccountId`,
    `fromAccountId`
  )
VALUES
  (
    3,
    'Welfare Check #3',
    20000,
    'Incoming',
    '2024-12-12 12:38:52',
    '2024-12-12 12:38:52',
    1,
    NULL
  );
INSERT INTO
  `pefcl_transactions` (
    `id`,
    `message`,
    `amount`,
    `type`,
    `createdAt`,
    `updatedAt`,
    `toAccountId`,
    `fromAccountId`
  )
VALUES
  (
    4,
    'Opened a new account #4',
    1000,
    'Outgoing',
    '2024-12-12 12:40:40',
    '2024-12-12 12:40:40',
    NULL,
    1
  );
INSERT INTO
  `pefcl_transactions` (
    `id`,
    `message`,
    `amount`,
    `type`,
    `createdAt`,
    `updatedAt`,
    `toAccountId`,
    `fromAccountId`
  )
VALUES
  (
    5,
    'Internal transfer #5',
    250000,
    'Transfer',
    '2024-12-12 12:41:20',
    '2024-12-12 12:41:20',
    2,
    1
  );
INSERT INTO
  `pefcl_transactions` (
    `id`,
    `message`,
    `amount`,
    `type`,
    `createdAt`,
    `updatedAt`,
    `toAccountId`,
    `fromAccountId`
  )
VALUES
  (
    6,
    'Neues Konto eröffnet #6',
    1000,
    'Outgoing',
    '2024-12-12 14:27:23',
    '2024-12-12 14:27:23',
    NULL,
    1
  );
INSERT INTO
  `pefcl_transactions` (
    `id`,
    `message`,
    `amount`,
    `type`,
    `createdAt`,
    `updatedAt`,
    `toAccountId`,
    `fromAccountId`
  )
VALUES
  (
    7,
    'Neues Konto eröffnet #7',
    1000,
    'Outgoing',
    '2024-12-12 14:27:29',
    '2024-12-12 14:27:29',
    NULL,
    1
  );
INSERT INTO
  `pefcl_transactions` (
    `id`,
    `message`,
    `amount`,
    `type`,
    `createdAt`,
    `updatedAt`,
    `toAccountId`,
    `fromAccountId`
  )
VALUES
  (
    8,
    'Verbleibendes Guthaben von „1“ #8',
    500,
    'Transfer',
    '2024-12-12 14:27:38',
    '2024-12-12 14:27:38',
    1,
    4
  );
INSERT INTO
  `pefcl_transactions` (
    `id`,
    `message`,
    `amount`,
    `type`,
    `createdAt`,
    `updatedAt`,
    `toAccountId`,
    `fromAccountId`
  )
VALUES
  (
    9,
    'Verbleibendes Guthaben von „2“ #9',
    500,
    'Transfer',
    '2024-12-12 14:27:40',
    '2024-12-12 14:27:40',
    1,
    5
  );
INSERT INTO
  `pefcl_transactions` (
    `id`,
    `message`,
    `amount`,
    `type`,
    `createdAt`,
    `updatedAt`,
    `toAccountId`,
    `fromAccountId`
  )
VALUES
  (
    10,
    'Welfare Check #10',
    20000,
    'Incoming',
    '2024-12-12 14:59:51',
    '2024-12-12 14:59:51',
    1,
    NULL
  );
INSERT INTO
  `pefcl_transactions` (
    `id`,
    `message`,
    `amount`,
    `type`,
    `createdAt`,
    `updatedAt`,
    `toAccountId`,
    `fromAccountId`
  )
VALUES
  (
    11,
    'Welfare Check #11',
    20000,
    'Incoming',
    '2024-12-12 15:06:51',
    '2024-12-12 15:06:51',
    1,
    NULL
  );
INSERT INTO
  `pefcl_transactions` (
    `id`,
    `message`,
    `amount`,
    `type`,
    `createdAt`,
    `updatedAt`,
    `toAccountId`,
    `fromAccountId`
  )
VALUES
  (
    12,
    'Welfare Check #12',
    20000,
    'Incoming',
    '2024-12-12 15:27:51',
    '2024-12-12 15:27:51',
    1,
    NULL
  );
INSERT INTO
  `pefcl_transactions` (
    `id`,
    `message`,
    `amount`,
    `type`,
    `createdAt`,
    `updatedAt`,
    `toAccountId`,
    `fromAccountId`
  )
VALUES
  (
    13,
    'Welfare Check #13',
    20000,
    'Incoming',
    '2024-12-14 18:10:01',
    '2024-12-14 18:10:01',
    1,
    NULL
  );
INSERT INTO
  `pefcl_transactions` (
    `id`,
    `message`,
    `amount`,
    `type`,
    `createdAt`,
    `updatedAt`,
    `toAccountId`,
    `fromAccountId`
  )
VALUES
  (
    14,
    'Welfare Check #14',
    20000,
    'Incoming',
    '2024-12-14 18:22:53',
    '2024-12-14 18:22:53',
    1,
    NULL
  );
INSERT INTO
  `pefcl_transactions` (
    `id`,
    `message`,
    `amount`,
    `type`,
    `createdAt`,
    `updatedAt`,
    `toAccountId`,
    `fromAccountId`
  )
VALUES
  (
    15,
    'Welfare Check #15',
    20000,
    'Incoming',
    '2024-12-14 18:29:53',
    '2024-12-14 18:29:53',
    1,
    NULL
  );
INSERT INTO
  `pefcl_transactions` (
    `id`,
    `message`,
    `amount`,
    `type`,
    `createdAt`,
    `updatedAt`,
    `toAccountId`,
    `fromAccountId`
  )
VALUES
  (
    16,
    'Welfare Check #16',
    20000,
    'Incoming',
    '2024-12-15 11:21:37',
    '2024-12-15 11:21:37',
    1,
    NULL
  );
INSERT INTO
  `pefcl_transactions` (
    `id`,
    `message`,
    `amount`,
    `type`,
    `createdAt`,
    `updatedAt`,
    `toAccountId`,
    `fromAccountId`
  )
VALUES
  (
    17,
    'Welfare Check #17',
    20000,
    'Incoming',
    '2024-12-20 00:13:49',
    '2024-12-20 00:13:49',
    1,
    NULL
  );
INSERT INTO
  `pefcl_transactions` (
    `id`,
    `message`,
    `amount`,
    `type`,
    `createdAt`,
    `updatedAt`,
    `toAccountId`,
    `fromAccountId`
  )
VALUES
  (
    18,
    'Welfare Check #18',
    20000,
    'Incoming',
    '2024-12-21 14:57:05',
    '2024-12-21 14:57:05',
    1,
    NULL
  );
INSERT INTO
  `pefcl_transactions` (
    `id`,
    `message`,
    `amount`,
    `type`,
    `createdAt`,
    `updatedAt`,
    `toAccountId`,
    `fromAccountId`
  )
VALUES
  (
    19,
    'Welfare Check #19',
    20000,
    'Incoming',
    '2024-12-21 15:04:05',
    '2024-12-21 15:04:05',
    1,
    NULL
  );
INSERT INTO
  `pefcl_transactions` (
    `id`,
    `message`,
    `amount`,
    `type`,
    `createdAt`,
    `updatedAt`,
    `toAccountId`,
    `fromAccountId`
  )
VALUES
  (
    20,
    'Welfare Check #20',
    20000,
    'Incoming',
    '2024-12-22 14:18:09',
    '2024-12-22 14:18:09',
    1,
    NULL
  );
INSERT INTO
  `pefcl_transactions` (
    `id`,
    `message`,
    `amount`,
    `type`,
    `createdAt`,
    `updatedAt`,
    `toAccountId`,
    `fromAccountId`
  )
VALUES
  (
    21,
    'Welfare Check #21',
    20000,
    'Incoming',
    '2024-12-22 14:25:09',
    '2024-12-22 14:25:09',
    1,
    NULL
  );
INSERT INTO
  `pefcl_transactions` (
    `id`,
    `message`,
    `amount`,
    `type`,
    `createdAt`,
    `updatedAt`,
    `toAccountId`,
    `fromAccountId`
  )
VALUES
  (
    22,
    'Welfare Check #22',
    20000,
    'Incoming',
    '2024-12-22 14:42:34',
    '2024-12-22 14:42:34',
    1,
    NULL
  );
INSERT INTO
  `pefcl_transactions` (
    `id`,
    `message`,
    `amount`,
    `type`,
    `createdAt`,
    `updatedAt`,
    `toAccountId`,
    `fromAccountId`
  )
VALUES
  (
    23,
    'unknown #23',
    30,
    'Outgoing',
    '2024-12-22 14:45:50',
    '2024-12-22 14:45:50',
    NULL,
    1
  );
INSERT INTO
  `pefcl_transactions` (
    `id`,
    `message`,
    `amount`,
    `type`,
    `createdAt`,
    `updatedAt`,
    `toAccountId`,
    `fromAccountId`
  )
VALUES
  (
    24,
    'Welfare Check #24',
    20000,
    'Incoming',
    '2024-12-22 14:49:34',
    '2024-12-22 14:49:34',
    1,
    NULL
  );
INSERT INTO
  `pefcl_transactions` (
    `id`,
    `message`,
    `amount`,
    `type`,
    `createdAt`,
    `updatedAt`,
    `toAccountId`,
    `fromAccountId`
  )
VALUES
  (
    25,
    'Welfare Check #25',
    20000,
    'Incoming',
    '2024-12-22 14:56:34',
    '2024-12-22 14:56:34',
    1,
    NULL
  );
INSERT INTO
  `pefcl_transactions` (
    `id`,
    `message`,
    `amount`,
    `type`,
    `createdAt`,
    `updatedAt`,
    `toAccountId`,
    `fromAccountId`
  )
VALUES
  (
    26,
    'unknown #26',
    10,
    'Outgoing',
    '2024-12-22 14:57:20',
    '2024-12-22 14:57:20',
    NULL,
    1
  );
INSERT INTO
  `pefcl_transactions` (
    `id`,
    `message`,
    `amount`,
    `type`,
    `createdAt`,
    `updatedAt`,
    `toAccountId`,
    `fromAccountId`
  )
VALUES
  (
    27,
    'unknown #27',
    10,
    'Outgoing',
    '2024-12-22 14:57:59',
    '2024-12-22 14:57:59',
    NULL,
    1
  );
INSERT INTO
  `pefcl_transactions` (
    `id`,
    `message`,
    `amount`,
    `type`,
    `createdAt`,
    `updatedAt`,
    `toAccountId`,
    `fromAccountId`
  )
VALUES
  (
    28,
    'unknown #28',
    1000,
    'Outgoing',
    '2024-12-25 02:27:52',
    '2024-12-25 02:27:52',
    NULL,
    1
  );
INSERT INTO
  `pefcl_transactions` (
    `id`,
    `message`,
    `amount`,
    `type`,
    `createdAt`,
    `updatedAt`,
    `toAccountId`,
    `fromAccountId`
  )
VALUES
  (
    29,
    'unknown #29',
    1000,
    'Outgoing',
    '2024-12-25 02:37:24',
    '2024-12-25 02:37:24',
    NULL,
    1
  );

# ------------------------------------------------------------
# DATA DUMP FOR TABLE: phone_accounts
# ------------------------------------------------------------

INSERT INTO
  `phone_accounts` (`id`, `email`, `name`, `password`, `avatar`)
VALUES
  (1, 'Line@ls.com', 'Logan Line', '187198', NULL);
INSERT INTO
  `phone_accounts` (`id`, `email`, `name`, `password`, `avatar`)
VALUES
  (2, 'abcd@ls.com', 'abcd', '1234', NULL);
INSERT INTO
  `phone_accounts` (`id`, `email`, `name`, `password`, `avatar`)
VALUES
  (
    3,
    'sdfsfdsfdsfdsfvcxsdvdsew@ls.com',
    'sfedfsdfdsf',
    '187187',
    NULL
  );

# ------------------------------------------------------------
# DATA DUMP FOR TABLE: phones
# ------------------------------------------------------------

INSERT INTO
  `phones` (
    `id`,
    `identifier`,
    `phone_number`,
    `contacts`,
    `messages`,
    `accounts`,
    `mail`,
    `notes`,
    `apps`,
    `gallery`,
    `call_history`
  )
VALUES
  (
    1,
    'char1:5caae640338f53e1cc01192fe1de8a3a18335e93',
    '555120112',
    '[{\"id\":\"46b7b0b1-ead4-47ac-8dce-eaa6412f6859\",\"name\":\"Tobi\",\"number\":\"555132772\"},{\"profile\":\"https://upload.darkroses-rp.de/348766314585915404/Logo_LoganZiro.png\",\"id\":\"0a72af03-03d3-43db-a2e4-3bbfe75c0417\",\"name\":\"Luke\",\"number\":\"555863120\"}]',
    '[]',
    '{\"main\":{\"name\":\"Logan Line\",\"email\":\"Line@ls.com\"}}',
    '[]',
    '[]',
    '[]',
    '[]',
    '[{\"hidden\":false,\"read\":true,\"id\":1,\"missed\":false,\"time\":1732061534,\"number\":\"555\"},{\"hidden\":false,\"read\":true,\"id\":2,\"missed\":false,\"time\":1732114809,\"number\":\"555132772\"},{\"hidden\":false,\"read\":true,\"id\":3,\"missed\":false,\"time\":1732136875,\"number\":\"555863120\"},{\"hidden\":false,\"read\":true,\"id\":4,\"missed\":false,\"time\":1732137016,\"number\":\"555863120\"},{\"hidden\":false,\"read\":true,\"id\":5,\"missed\":false,\"time\":1732754031,\"number\":\"5555\"},{\"hidden\":false,\"read\":true,\"id\":6,\"missed\":false,\"time\":1733602383,\"number\":\"555\"},{\"hidden\":false,\"read\":true,\"id\":7,\"missed\":false,\"time\":1734013720,\"number\":\"555\"},{\"hidden\":false,\"read\":true,\"id\":8,\"missed\":false,\"time\":1734015269,\"number\":\"555\"},{\"hidden\":false,\"read\":true,\"id\":9,\"missed\":false,\"time\":1734017409,\"number\":\"555\"}]'
  );
INSERT INTO
  `phones` (
    `id`,
    `identifier`,
    `phone_number`,
    `contacts`,
    `messages`,
    `accounts`,
    `mail`,
    `notes`,
    `apps`,
    `gallery`,
    `call_history`
  )
VALUES
  (
    2,
    'char1:bbaee84f308d26a46482327eeb758703166d76aa',
    '555132772',
    '[]',
    '[]',
    '{\"main\":{\"name\":\"abcd\",\"email\":\"abcd@ls.com\"}}',
    '[]',
    '[]',
    '[]',
    '[]',
    '[{\"id\":1,\"number\":\"555120112\",\"hidden\":false,\"time\":1732114809,\"missed\":false,\"read\":true}]'
  );
INSERT INTO
  `phones` (
    `id`,
    `identifier`,
    `phone_number`,
    `contacts`,
    `messages`,
    `accounts`,
    `mail`,
    `notes`,
    `apps`,
    `gallery`,
    `call_history`
  )
VALUES
  (
    3,
    'char1:14a6b6d73875b7897c5eff90cb87bd9ace807041',
    '555863120',
    '[]',
    '[]',
    '{\"main\":{\"name\":\"sfedfsdfdsf\",\"email\":\"sdfsfdsfdsfdsfvcxsdvdsew@ls.com\"}}',
    '[]',
    '[]',
    '[]',
    '[]',
    '[{\"id\":1,\"read\":true,\"number\":\"555120112\",\"time\":1732136875,\"hidden\":false,\"missed\":false},{\"id\":2,\"read\":true,\"number\":\"555120112\",\"time\":1732137016,\"hidden\":false,\"missed\":false}]'
  );
INSERT INTO
  `phones` (
    `id`,
    `identifier`,
    `phone_number`,
    `contacts`,
    `messages`,
    `accounts`,
    `mail`,
    `notes`,
    `apps`,
    `gallery`,
    `call_history`
  )
VALUES
  (
    4,
    'char1:56f75974ef5b53d24f8603c35bfec41419ceb065',
    '555422372',
    '[]',
    '[]',
    '[]',
    '[]',
    '[]',
    '[]',
    '[]',
    '[]'
  );
INSERT INTO
  `phones` (
    `id`,
    `identifier`,
    `phone_number`,
    `contacts`,
    `messages`,
    `accounts`,
    `mail`,
    `notes`,
    `apps`,
    `gallery`,
    `call_history`
  )
VALUES
  (
    5,
    'char1:0a3f7f5d1f18eb89819ddb594eade19d87a97b5d',
    '555134776',
    '[]',
    '[]',
    '[]',
    '[]',
    '[]',
    '[]',
    '[]',
    '[]'
  );

# ------------------------------------------------------------
# DATA DUMP FOR TABLE: society_moneywash
# ------------------------------------------------------------


# ------------------------------------------------------------
# DATA DUMP FOR TABLE: tor_accounts
# ------------------------------------------------------------


# ------------------------------------------------------------
# DATA DUMP FOR TABLE: twitter_accounts
# ------------------------------------------------------------


# ------------------------------------------------------------
# DATA DUMP FOR TABLE: twitter_likes
# ------------------------------------------------------------


# ------------------------------------------------------------
# DATA DUMP FOR TABLE: twitter_tweets
# ------------------------------------------------------------


# ------------------------------------------------------------
# DATA DUMP FOR TABLE: user_licenses
# ------------------------------------------------------------


# ------------------------------------------------------------
# DATA DUMP FOR TABLE: users
# ------------------------------------------------------------

INSERT INTO
  `users` (
    `id`,
    `deathcounter`,
    `identifier`,
    `accounts`,
    `group`,
    `inventory`,
    `job`,
    `job_grade`,
    `loadout`,
    `metadata`,
    `position`,
    `firstname`,
    `lastname`,
    `dateofbirth`,
    `sex`,
    `height`,
    `skin`,
    `status`,
    `is_dead`,
    `disabled`,
    `last_property`,
    `created_at`,
    `last_seen`,
    `phone_number`,
    `pedmode`,
    `pedallowed`,
    `pedcomponents`
  )
VALUES
  (
    1,
    0,
    'char1:5caae640338f53e1cc01192fe1de8a3a18335e93',
    '{\"bank\":1827000,\"black_money\":0,\"money\":9974}',
    'admin',
    '[{\"created\":1734879380,\"label\":\"Classic Phone\",\"weight\":150,\"count\":1,\"shouldClose\":true,\"type\":\"item\",\"slot\":1,\"rare\":\"common\",\"image\":\"phone.png\",\"useable\":true,\"unique\":true,\"name\":\"phone\",\"info\":{\"quality\":100},\"amount\":1,\"description\":\"They say that Quasar Smartphone is the same as an iPhone, what do you think?\"},{\"created\":1736813961,\"label\":\"Parkklammer\",\"weight\":100,\"count\":1,\"shouldClose\":false,\"type\":\"item\",\"slot\":2,\"rare\":\"common\",\"image\":\"wheel_clamp.png\",\"useable\":false,\"unique\":false,\"name\":\"wheel_clamp\",\"info\":{\"quality\":100},\"amount\":1,\"description\":\"RECYCLE! - Greta Thunberg 2019\"},{\"created\":1733650388,\"label\":\"Money\",\"weight\":0,\"count\":9974,\"shouldClose\":true,\"amount\":9974,\"slot\":3,\"image\":\"money.png\",\"useable\":true,\"unique\":false,\"name\":\"money\",\"info\":{\"quality\":100},\"type\":\"item\",\"description\":\"Cash\"},{\"created\":1734200437,\"label\":\"Helmet\",\"weight\":0,\"count\":1,\"shouldClose\":true,\"amount\":1,\"slot\":4,\"image\":\"helmet.png\",\"useable\":true,\"unique\":true,\"name\":\"helmet\",\"info\":{\"accessories\":16,\"quality\":100,\"accessories2\":7},\"type\":\"item\",\"description\":\"A nice piece of clothing\"},{\"created\":1736682604,\"label\":\"Snowball\",\"weight\":1000,\"count\":1,\"type\":\"weapon\",\"slot\":5,\"rare\":\"common\",\"image\":\"weapon_snowball.png\",\"useable\":false,\"unique\":true,\"name\":\"weapon_snowball\",\"info\":{\"serie\":\"5b0uN097BM\",\"quality\":100},\"amount\":1,\"description\":\"A ball of packed snow, especially one made for throwing at other people for fun\"},{\"created\":1736682363,\"label\":\"Snowball\",\"weight\":1000,\"count\":1,\"type\":\"weapon\",\"slot\":6,\"rare\":\"common\",\"image\":\"weapon_snowball.png\",\"useable\":false,\"unique\":true,\"name\":\"weapon_snowball\",\"info\":{\"serie\":\"53ffKY058U\",\"quality\":100},\"amount\":1,\"description\":\"A ball of packed snow, especially one made for throwing at other people for fun\"},{\"created\":1736682363,\"label\":\"Snowball\",\"weight\":1000,\"count\":1,\"type\":\"weapon\",\"slot\":7,\"rare\":\"common\",\"image\":\"weapon_snowball.png\",\"useable\":false,\"unique\":true,\"name\":\"weapon_snowball\",\"info\":{\"serie\":\"1xOLLvB9Ns\",\"quality\":100},\"amount\":1,\"description\":\"A ball of packed snow, especially one made for throwing at other people for fun\"},{\"created\":1736682371,\"label\":\"Snowball\",\"weight\":1000,\"count\":1,\"type\":\"weapon\",\"slot\":8,\"rare\":\"common\",\"image\":\"weapon_snowball.png\",\"useable\":false,\"unique\":true,\"name\":\"weapon_snowball\",\"info\":{\"serie\":\"XR4TdO43b8\",\"quality\":100},\"amount\":1,\"description\":\"A ball of packed snow, especially one made for throwing at other people for fun\"},{\"created\":1736682371,\"label\":\"Snowball\",\"weight\":1000,\"count\":1,\"type\":\"weapon\",\"slot\":9,\"rare\":\"common\",\"image\":\"weapon_snowball.png\",\"useable\":false,\"unique\":true,\"name\":\"weapon_snowball\",\"info\":{\"serie\":\"3c2SqKjm7v\",\"quality\":100},\"amount\":1,\"description\":\"A ball of packed snow, especially one made for throwing at other people for fun\"},{\"created\":1736682610,\"label\":\"Snowball\",\"weight\":1000,\"count\":1,\"type\":\"weapon\",\"slot\":10,\"rare\":\"common\",\"image\":\"weapon_snowball.png\",\"useable\":false,\"unique\":true,\"name\":\"weapon_snowball\",\"info\":{\"serie\":\"18ICd8X4Uu\",\"quality\":100},\"amount\":1,\"description\":\"A ball of packed snow, especially one made for throwing at other people for fun\"},{\"created\":1736682610,\"label\":\"Snowball\",\"weight\":1000,\"count\":1,\"type\":\"weapon\",\"slot\":11,\"rare\":\"common\",\"image\":\"weapon_snowball.png\",\"useable\":false,\"unique\":true,\"name\":\"weapon_snowball\",\"info\":{\"serie\":\"28yhuBgD9W\",\"quality\":100},\"amount\":1,\"description\":\"A ball of packed snow, especially one made for throwing at other people for fun\"},{\"created\":1736682640,\"label\":\"Snowball\",\"weight\":1000,\"count\":1,\"type\":\"weapon\",\"slot\":12,\"rare\":\"common\",\"image\":\"weapon_snowball.png\",\"useable\":false,\"unique\":true,\"name\":\"weapon_snowball\",\"info\":{\"serie\":\"FGR52039Av\",\"quality\":100},\"amount\":1,\"description\":\"A ball of packed snow, especially one made for throwing at other people for fun\"},{\"created\":1736682640,\"label\":\"Snowball\",\"weight\":1000,\"count\":1,\"type\":\"weapon\",\"slot\":13,\"rare\":\"common\",\"image\":\"weapon_snowball.png\",\"useable\":false,\"unique\":true,\"name\":\"weapon_snowball\",\"info\":{\"serie\":\"wjTaGG6TPg\",\"quality\":100},\"amount\":1,\"description\":\"A ball of packed snow, especially one made for throwing at other people for fun\"},{\"created\":1736815104,\"label\":\"Parkklammer Schluessel\",\"weight\":100,\"count\":1,\"shouldClose\":false,\"type\":\"item\",\"slot\":14,\"rare\":\"common\",\"image\":\"wheel_clamp.png\",\"useable\":false,\"unique\":false,\"name\":\"wheel_clamp_key\",\"info\":{\"quality\":100},\"amount\":1,\"description\":\"RECYCLE! - Greta Thunberg 2019\"}]',
    'unemployed',
    0,
    '[]',
    '{\"lastPlaytime\":71197,\"health\":153,\"jobDuty\":false,\"armor\":0,\"msk_banking_invest\":1733686844}',
    '{\"x\":-358.24615478515627,\"y\":-1562.13623046875,\"z\":25.185302734375,\"heading\":280.6299133300781}',
    'Logan',
    'Line',
    '09.02.1997',
    'm',
    196,
    '{\"beard_4\":7,\"nose_4\":0,\"decals_2\":0,\"eyebrows_6\":0,\"watches_2\":0,\"chain_1\":0,\"jaw_2\":0,\"chin_4\":0,\"makeup_1\":0,\"bracelets_2\":0,\"shoes_2\":0,\"mask_1\":0,\"sun_2\":0,\"arms\":1,\"shoes_1\":6,\"chest_3\":0,\"mask_2\":0,\"tshirt_1\":15,\"age_2\":0,\"watches_1\":-1,\"sex\":0,\"neck_thickness\":0,\"bproof_1\":0,\"beard_2\":10,\"complexion_1\":0,\"hair_1\":2,\"beard_3\":10,\"hair_2\":0,\"bags_2\":0,\"ears_2\":0,\"hair_color_1\":0,\"bodyb_3\":-1,\"bodyb_2\":0,\"lipstick_4\":0,\"blush_1\":0,\"eyebrows_3\":0,\"face_g_weight\":0,\"sun_1\":0,\"chin_3\":0,\"lipstick_2\":0,\"nose_5\":0,\"age_1\":0,\"dad\":0,\"tshirt_2\":0,\"bags_1\":0,\"pants_1\":33,\"cheeks_3\":0,\"chin_13\":0,\"glasses_1\":5,\"blemishes_2\":0,\"face_md_weight\":50,\"nose_2\":0,\"moles_1\":0,\"eyebrows_5\":0,\"blush_2\":0,\"jaw_1\":0,\"makeup_4\":0,\"chest_2\":0,\"helmet_1\":-1,\"chin_2\":0,\"nose_1\":0,\"hair_color_2\":0,\"moles_2\":0,\"skin_md_weight\":50,\"eyebrows_1\":0,\"eyebrows_2\":0,\"bproof_2\":0,\"complexion_2\":0,\"bodyb_4\":0,\"chest_1\":0,\"lipstick_1\":0,\"blemishes_1\":0,\"makeup_3\":0,\"nose_6\":0,\"arms_2\":0,\"nose_3\":0,\"beard_1\":12,\"cheeks_2\":0,\"lipstick_3\":0,\"eye_color\":0,\"pants_2\":0,\"chin_1\":0,\"mom\":23,\"eye_squint\":0,\"eyebrows_4\":0,\"makeup_2\":0,\"glasses_2\":0,\"bodyb_1\":-1,\"cheeks_1\":0,\"helmet_2\":0,\"torso_1\":14,\"grandparents\":0,\"ears_1\":-1,\"blush_3\":0,\"chain_2\":0,\"bracelets_1\":-1,\"decals_1\":0,\"lip_thickness\":0,\"torso_2\":9}',
    '[{\"val\":960600,\"name\":\"hunger\",\"percent\":96.06},{\"val\":970450,\"name\":\"thirst\",\"percent\":97.045}]',
    0,
    0,
    NULL,
    '2024-11-17 14:19:05',
    '2025-01-14 22:40:50',
    NULL,
    'none',
    0,
    NULL
  );
INSERT INTO
  `users` (
    `id`,
    `deathcounter`,
    `identifier`,
    `accounts`,
    `group`,
    `inventory`,
    `job`,
    `job_grade`,
    `loadout`,
    `metadata`,
    `position`,
    `firstname`,
    `lastname`,
    `dateofbirth`,
    `sex`,
    `height`,
    `skin`,
    `status`,
    `is_dead`,
    `disabled`,
    `last_property`,
    `created_at`,
    `last_seen`,
    `phone_number`,
    `pedmode`,
    `pedallowed`,
    `pedcomponents`
  )
VALUES
  (
    2,
    0,
    'char1:bbaee84f308d26a46482327eeb758703166d76aa',
    '{\"bank\":235000,\"black_money\":0,\"money\":0}',
    'admin',
    '{\"phone\":2}',
    'unemployed',
    0,
    '{\"WEAPON_CARBINERIFLE_MK2\":{\"ammo\":139},\"WEAPON_PISTOL_MK2\":{\"ammo\":150}}',
    '{\"armor\":0,\"lastPlaytime\":15162,\"jobDuty\":false,\"health\":200}',
    '{\"x\":235.3186798095703,\"heading\":158.7401580810547,\"z\":69.5845947265625,\"y\":-45.66593170166015}',
    'Tobi',
    'Almeida',
    '16.09.1994',
    'm',
    185,
    '{\"cheeks_3\":0,\"chain_2\":0,\"cheeks_2\":0,\"pants_1\":103,\"shoes_2\":1,\"helmet_2\":0,\"eyebrows_3\":0,\"bproof_1\":0,\"mask_1\":0,\"nose_1\":0,\"watches_2\":0,\"torso_1\":36,\"lipstick_4\":0,\"chin_13\":0,\"chest_3\":0,\"mask_2\":0,\"moles_2\":1,\"eyebrows_1\":0,\"makeup_1\":0,\"ears_1\":-1,\"chain_1\":0,\"shoes_1\":26,\"tshirt_1\":15,\"grandparents\":0,\"hair_1\":21,\"face_md_weight\":90,\"bodyb_4\":0,\"skin_md_weight\":50,\"bags_1\":0,\"beard_3\":3,\"chin_1\":0,\"eyebrows_4\":0,\"bodyb_1\":-1,\"blush_2\":0,\"nose_2\":0,\"eyebrows_5\":0,\"age_2\":0,\"lip_thickness\":0,\"beard_1\":4,\"helmet_1\":-1,\"jaw_1\":0,\"complexion_2\":0,\"beard_4\":0,\"torso_2\":0,\"decals_1\":0,\"moles_1\":0,\"makeup_2\":0,\"nose_4\":0,\"tshirt_2\":0,\"lipstick_1\":0,\"blemishes_2\":0,\"blush_1\":0,\"bodyb_3\":-1,\"chin_4\":0,\"makeup_4\":0,\"makeup_3\":0,\"chest_2\":0,\"sun_2\":0,\"pants_2\":0,\"mom\":21,\"eyebrows_6\":0,\"beard_2\":10,\"ears_2\":0,\"eye_color\":0,\"age_1\":0,\"glasses_1\":0,\"decals_2\":0,\"watches_1\":-1,\"neck_thickness\":0,\"lipstick_2\":0,\"chin_3\":0,\"face_g_weight\":0,\"jaw_2\":0,\"arms\":5,\"blemishes_1\":0,\"nose_6\":0,\"bodyb_2\":0,\"bproof_2\":0,\"eyebrows_2\":0,\"lipstick_3\":0,\"complexion_1\":0,\"chest_1\":0,\"chin_2\":0,\"bracelets_1\":-1,\"sex\":0,\"cheeks_1\":0,\"nose_3\":0,\"eye_squint\":0,\"blush_3\":0,\"nose_5\":0,\"bags_2\":0,\"arms_2\":0,\"bracelets_2\":0,\"glasses_2\":0,\"hair_2\":0,\"hair_color_2\":0,\"sun_1\":0,\"dad\":44,\"hair_color_1\":3}',
    '[{\"percent\":93.66,\"name\":\"hunger\",\"val\":936600},{\"percent\":95.245,\"name\":\"thirst\",\"val\":952450}]',
    0,
    0,
    NULL,
    '2024-11-17 15:46:37',
    '2024-11-20 16:04:46',
    NULL,
    'none',
    0,
    NULL
  );
INSERT INTO
  `users` (
    `id`,
    `deathcounter`,
    `identifier`,
    `accounts`,
    `group`,
    `inventory`,
    `job`,
    `job_grade`,
    `loadout`,
    `metadata`,
    `position`,
    `firstname`,
    `lastname`,
    `dateofbirth`,
    `sex`,
    `height`,
    `skin`,
    `status`,
    `is_dead`,
    `disabled`,
    `last_property`,
    `created_at`,
    `last_seen`,
    `phone_number`,
    `pedmode`,
    `pedallowed`,
    `pedcomponents`
  )
VALUES
  (
    3,
    0,
    'char1:d336b817ca2e9c03a00a030765f0e89c4d5cdd56',
    '{\"bank\":50600,\"black_money\":0,\"money\":0}',
    'user',
    '[]',
    'unemployed',
    0,
    '[]',
    '{\"lastPlaytime\":1385,\"armor\":0,\"health\":200,\"jobDuty\":false}',
    '{\"z\":30.4761962890625,\"y\":-880.997802734375,\"x\":238.1538543701172,\"heading\":189.9212646484375}',
    'Sofia',
    'Almeida',
    '26.09.2002',
    'f',
    170,
    '{\"cheeks_3\":0,\"chain_2\":0,\"cheeks_2\":0,\"pants_1\":0,\"shoes_2\":0,\"eyebrows_6\":0,\"eyebrows_3\":3,\"age_1\":0,\"mask_1\":0,\"eye_color\":11,\"watches_2\":0,\"torso_1\":67,\"lipstick_4\":0,\"chin_13\":0,\"chest_3\":0,\"neck_thickness\":0,\"moles_2\":0,\"eyebrows_1\":20,\"makeup_1\":35,\"sex\":1,\"blush_2\":0,\"shoes_1\":0,\"tshirt_1\":14,\"grandparents\":0,\"hair_1\":15,\"nose_3\":0,\"blush_1\":0,\"chest_1\":0,\"bags_1\":0,\"chain_1\":0,\"bodyb_2\":0,\"eyebrows_4\":3,\"bodyb_1\":-1,\"nose_1\":0,\"nose_2\":0,\"eyebrows_5\":0,\"nose_4\":0,\"beard_3\":8,\"watches_1\":-1,\"helmet_1\":-1,\"jaw_1\":0,\"complexion_2\":0,\"beard_4\":0,\"torso_2\":0,\"decals_1\":0,\"tshirt_2\":0,\"makeup_2\":10,\"bproof_1\":0,\"moles_1\":0,\"blemishes_1\":0,\"blemishes_2\":0,\"face_md_weight\":50,\"bodyb_3\":-1,\"bodyb_4\":0,\"makeup_4\":0,\"glasses_2\":0,\"pants_2\":0,\"glasses_1\":5,\"decals_2\":0,\"mom\":25,\"makeup_3\":0,\"nose_6\":0,\"chin_1\":0,\"bags_2\":0,\"lip_thickness\":0,\"ears_2\":0,\"arms_2\":0,\"sun_1\":0,\"complexion_1\":0,\"sun_2\":0,\"chin_3\":0,\"face_g_weight\":0,\"jaw_2\":0,\"arms\":2,\"chest_2\":0,\"beard_2\":10,\"age_2\":0,\"chin_4\":0,\"eyebrows_2\":0,\"lipstick_2\":0,\"hair_color_1\":29,\"ears_1\":-1,\"chin_2\":0,\"helmet_2\":0,\"beard_1\":23,\"cheeks_1\":0,\"skin_md_weight\":50,\"eye_squint\":0,\"blush_3\":2,\"nose_5\":0,\"lipstick_1\":0,\"lipstick_3\":23,\"bracelets_2\":0,\"hair_2\":0,\"bproof_2\":0,\"hair_color_2\":32,\"bracelets_1\":-1,\"dad\":10,\"mask_2\":0}',
    NULL,
    0,
    0,
    NULL,
    '2024-11-17 15:47:37',
    '2024-11-17 16:09:01',
    NULL,
    'none',
    0,
    NULL
  );
INSERT INTO
  `users` (
    `id`,
    `deathcounter`,
    `identifier`,
    `accounts`,
    `group`,
    `inventory`,
    `job`,
    `job_grade`,
    `loadout`,
    `metadata`,
    `position`,
    `firstname`,
    `lastname`,
    `dateofbirth`,
    `sex`,
    `height`,
    `skin`,
    `status`,
    `is_dead`,
    `disabled`,
    `last_property`,
    `created_at`,
    `last_seen`,
    `phone_number`,
    `pedmode`,
    `pedallowed`,
    `pedcomponents`
  )
VALUES
  (
    4,
    0,
    'char2:d336b817ca2e9c03a00a030765f0e89c4d5cdd56',
    '{\"money\":0,\"black_money\":0,\"bank\":52000}',
    'admin',
    '[]',
    'unemployed',
    0,
    '{\"WEAPON_MINIGUN\":{\"ammo\":0}}',
    '{\"lastPlaytime\":4351,\"health\":161,\"jobDuty\":false,\"armor\":0}',
    '{\"y\":3959.287841796875,\"x\":2412.0,\"heading\":328.81890869140627,\"z\":36.2894287109375}',
    'Snow',
    'White',
    '26.09.2002',
    'f',
    160,
    '{\"jaw_2\":-2,\"blemishes_2\":0,\"bproof_2\":0,\"bodyb_1\":-1,\"decals_1\":0,\"nose_2\":0,\"lipstick_1\":0,\"bags_1\":0,\"dad\":4,\"chain_1\":0,\"chin_3\":0,\"nose_4\":0,\"eyebrows_1\":0,\"nose_6\":0,\"shoes_2\":2,\"eyebrows_2\":0,\"jaw_1\":-10,\"chest_2\":0,\"watches_2\":0,\"chain_2\":0,\"sun_2\":0,\"mask_2\":0,\"chin_2\":0,\"beard_1\":0,\"eyebrows_4\":0,\"decals_2\":0,\"pants_1\":44,\"torso_1\":170,\"pants_2\":0,\"glasses_1\":5,\"ears_2\":0,\"blush_2\":0,\"hair_color_1\":29,\"ears_1\":15,\"hair_color_2\":33,\"tshirt_2\":1,\"beard_2\":10,\"bodyb_2\":0,\"blemishes_1\":0,\"moles_2\":0,\"glasses_2\":0,\"grandparents\":11,\"eyebrows_5\":0,\"hair_2\":0,\"face_md_weight\":0,\"age_2\":0,\"chest_3\":0,\"chest_1\":0,\"helmet_2\":0,\"mask_1\":0,\"moles_1\":0,\"blush_1\":0,\"nose_1\":0,\"bproof_1\":0,\"helmet_1\":-1,\"lip_thickness\":0,\"eye_squint\":0,\"eyebrows_3\":0,\"eyebrows_6\":0,\"watches_1\":-1,\"skin_md_weight\":47,\"arms\":63,\"chin_1\":0,\"shoes_1\":81,\"lipstick_4\":0,\"makeup_2\":10,\"lipstick_2\":0,\"lipstick_3\":0,\"nose_5\":0,\"torso_2\":2,\"bodyb_3\":-1,\"tshirt_1\":14,\"beard_4\":0,\"face_g_weight\":8,\"arms_2\":0,\"cheeks_2\":0,\"neck_thickness\":-10,\"sun_1\":0,\"bracelets_1\":-1,\"makeup_4\":0,\"complexion_2\":0,\"bracelets_2\":0,\"cheeks_1\":0,\"hair_1\":15,\"makeup_1\":10,\"blush_3\":0,\"nose_3\":0,\"makeup_3\":0,\"chin_4\":0,\"eye_color\":11,\"sex\":1,\"complexion_1\":0,\"mom\":25,\"bags_2\":0,\"age_1\":0,\"bodyb_4\":0,\"beard_3\":0,\"chin_13\":0,\"cheeks_3\":0}',
    NULL,
    0,
    0,
    NULL,
    '2024-11-17 16:12:46',
    '2024-11-17 17:24:00',
    NULL,
    'none',
    0,
    NULL
  );
INSERT INTO
  `users` (
    `id`,
    `deathcounter`,
    `identifier`,
    `accounts`,
    `group`,
    `inventory`,
    `job`,
    `job_grade`,
    `loadout`,
    `metadata`,
    `position`,
    `firstname`,
    `lastname`,
    `dateofbirth`,
    `sex`,
    `height`,
    `skin`,
    `status`,
    `is_dead`,
    `disabled`,
    `last_property`,
    `created_at`,
    `last_seen`,
    `phone_number`,
    `pedmode`,
    `pedallowed`,
    `pedcomponents`
  )
VALUES
  (
    5,
    0,
    'char1:2b924e81307d30047c11edb1d030e3520ab26081',
    '{\"bank\":330000,\"money\":0,\"black_money\":0}',
    'user',
    '[]',
    'unemployed',
    0,
    '[]',
    '{\"jobDuty\":false,\"armor\":0,\"lastPlaytime\":6496,\"health\":200}',
    '{\"x\":1221.99560546875,\"heading\":357.16534423828127,\"z\":513.914306640625,\"y\":5827.08154296875}',
    'Justin',
    'Bacon',
    '11.08.2002',
    'm',
    189,
    NULL,
    NULL,
    0,
    0,
    NULL,
    '2024-11-19 20:11:01',
    '2024-11-19 21:56:34',
    NULL,
    'none',
    0,
    NULL
  );
INSERT INTO
  `users` (
    `id`,
    `deathcounter`,
    `identifier`,
    `accounts`,
    `group`,
    `inventory`,
    `job`,
    `job_grade`,
    `loadout`,
    `metadata`,
    `position`,
    `firstname`,
    `lastname`,
    `dateofbirth`,
    `sex`,
    `height`,
    `skin`,
    `status`,
    `is_dead`,
    `disabled`,
    `last_property`,
    `created_at`,
    `last_seen`,
    `phone_number`,
    `pedmode`,
    `pedallowed`,
    `pedcomponents`
  )
VALUES
  (
    6,
    0,
    'char1:0a3f7f5d1f18eb89819ddb594eade19d87a97b5d',
    '{\"black_money\":0,\"bank\":290000,\"money\":0}',
    'user',
    '[]',
    'unemployed',
    0,
    '[]',
    '{\"jobDuty\":false,\"lastPlaytime\":4949,\"armor\":0,\"health\":138}',
    '{\"x\":961.2395629882813,\"y\":954.8307495117188,\"z\":221.7890625,\"heading\":263.6220703125}',
    'Kek',
    'Keko',
    '01.09.2000',
    'f',
    110,
    '{\"sex\":1,\"beard_2\":0,\"watches_2\":0,\"mom\":21,\"eye_color\":2,\"complexion_1\":0,\"lipstick_4\":0,\"tshirt_1\":13,\"hair_1\":41,\"face_g_weight\":0,\"lipstick_2\":10,\"makeup_4\":0,\"chin_13\":0,\"chest_2\":0,\"bracelets_2\":0,\"decals_2\":0,\"makeup_1\":0,\"blemishes_2\":0,\"decals_1\":0,\"eyebrows_4\":0,\"bproof_1\":0,\"mask_2\":0,\"sun_1\":0,\"chest_3\":0,\"pants_1\":112,\"hair_color_1\":3,\"bags_2\":0,\"nose_4\":10,\"lipstick_1\":7,\"eyebrows_3\":2,\"shoes_1\":1,\"watches_1\":-1,\"cheeks_3\":5,\"lipstick_3\":11,\"bodyb_4\":0,\"blemishes_1\":0,\"beard_4\":0,\"cheeks_1\":-10,\"torso_1\":1,\"chest_1\":0,\"arms_2\":0,\"ears_1\":12,\"glasses_2\":0,\"jaw_1\":-8,\"makeup_2\":10,\"eyebrows_6\":0,\"nose_5\":-3,\"bodyb_3\":-1,\"jaw_2\":5,\"skin_md_weight\":67,\"helmet_2\":0,\"complexion_2\":0,\"blush_3\":0,\"arms\":1,\"nose_2\":5,\"chin_4\":7,\"neck_thickness\":-10,\"chain_2\":0,\"helmet_1\":141,\"moles_1\":0,\"dad\":8,\"age_1\":0,\"nose_6\":0,\"chin_2\":0,\"eyebrows_1\":0,\"bodyb_2\":0,\"grandparents\":0,\"blush_2\":0,\"mask_1\":0,\"bproof_2\":0,\"tshirt_2\":8,\"age_2\":0,\"chin_1\":2,\"face_md_weight\":0,\"makeup_3\":0,\"nose_3\":6,\"cheeks_2\":10,\"eyebrows_2\":0,\"beard_3\":0,\"eyebrows_5\":-2,\"glasses_1\":5,\"ears_2\":0,\"blush_1\":5,\"torso_2\":4,\"chain_1\":141,\"hair_2\":0,\"bags_1\":0,\"shoes_2\":13,\"beard_1\":0,\"chin_3\":-7,\"hair_color_2\":29,\"sun_2\":0,\"nose_1\":-4,\"bodyb_1\":-1,\"bracelets_1\":-1,\"moles_2\":0,\"lip_thickness\":-10,\"eye_squint\":-7,\"pants_2\":2}',
    '[{\"val\":988200,\"percent\":98.82,\"name\":\"hunger\"},{\"val\":991150,\"percent\":99.115,\"name\":\"thirst\"}]',
    0,
    0,
    NULL,
    '2024-11-19 20:44:06',
    '2024-12-07 22:01:02',
    NULL,
    'none',
    0,
    NULL
  );
INSERT INTO
  `users` (
    `id`,
    `deathcounter`,
    `identifier`,
    `accounts`,
    `group`,
    `inventory`,
    `job`,
    `job_grade`,
    `loadout`,
    `metadata`,
    `position`,
    `firstname`,
    `lastname`,
    `dateofbirth`,
    `sex`,
    `height`,
    `skin`,
    `status`,
    `is_dead`,
    `disabled`,
    `last_property`,
    `created_at`,
    `last_seen`,
    `phone_number`,
    `pedmode`,
    `pedallowed`,
    `pedcomponents`
  )
VALUES
  (
    7,
    0,
    'char1:14a6b6d73875b7897c5eff90cb87bd9ace807041',
    '{\"bank\":90000,\"black_money\":0,\"money\":0}',
    'admin',
    '[{\"count\":1,\"weight\":150,\"unique\":true,\"amount\":1,\"slot\":1,\"created\":1736866943,\"useable\":true,\"type\":\"item\",\"name\":\"phone\",\"shouldClose\":true,\"description\":\"They say that Quasar Smartphone is the same as an iPhone, what do you think?\",\"rare\":\"common\",\"image\":\"phone.png\",\"info\":{\"quality\":100},\"label\":\"Classic Phone\"}]',
    'unemployed',
    0,
    '[]',
    '{\"health\":189,\"armor\":0,\"jobDuty\":false,\"lastPlaytime\":3677}',
    '{\"heading\":36.85039520263672,\"x\":-218.25494384765626,\"y\":-922.8790893554688,\"z\":29.2799072265625}',
    'jkldfujh',
    'gjsh#',
    '01.01.2000',
    'm',
    140,
    '{\"neck_thickness\":0,\"chin_3\":0,\"bodyb_4\":0,\"chin_1\":0,\"complexion_1\":0,\"eyebrows_1\":0,\"eyebrows_4\":0,\"nose_2\":0,\"face_md_weight\":50,\"bracelets_1\":-1,\"decals_2\":0,\"decals_1\":0,\"eyebrows_3\":0,\"sex\":0,\"blush_1\":0,\"lipstick_2\":0,\"age_1\":0,\"arms_2\":0,\"bodyb_2\":0,\"ears_2\":0,\"makeup_1\":0,\"sun_2\":0,\"nose_3\":0,\"hair_2\":0,\"chest_2\":0,\"mom\":21,\"eye_squint\":0,\"cheeks_2\":0,\"chest_3\":0,\"makeup_2\":0,\"makeup_3\":0,\"lipstick_4\":0,\"lipstick_3\":0,\"chain_2\":0,\"pants_2\":0,\"glasses_1\":0,\"pants_1\":0,\"mask_1\":0,\"eyebrows_6\":0,\"blemishes_1\":0,\"jaw_2\":0,\"helmet_2\":0,\"moles_1\":0,\"hair_1\":0,\"makeup_4\":0,\"moles_2\":0,\"eye_color\":0,\"nose_4\":0,\"hair_color_1\":0,\"nose_5\":0,\"nose_1\":0,\"chin_2\":0,\"bags_1\":0,\"beard_1\":0,\"watches_2\":0,\"bracelets_2\":0,\"blush_2\":0,\"bodyb_1\":-1,\"blush_3\":0,\"complexion_2\":0,\"eyebrows_2\":0,\"bproof_1\":0,\"grandparents\":0,\"torso_2\":0,\"beard_4\":0,\"bproof_2\":0,\"beard_3\":0,\"chain_1\":0,\"skin_md_weight\":50,\"tshirt_2\":0,\"cheeks_1\":0,\"ears_1\":-1,\"watches_1\":-1,\"lip_thickness\":0,\"nose_6\":0,\"shoes_2\":0,\"helmet_1\":-1,\"chest_1\":0,\"lipstick_1\":0,\"hair_color_2\":0,\"tshirt_1\":0,\"mask_2\":0,\"shoes_1\":0,\"age_2\":0,\"chin_13\":0,\"face_g_weight\":0,\"beard_2\":0,\"torso_1\":0,\"chin_4\":0,\"glasses_2\":0,\"arms\":0,\"bodyb_3\":-1,\"jaw_1\":0,\"dad\":0,\"cheeks_3\":0,\"bags_2\":0,\"blemishes_2\":0,\"eyebrows_5\":0,\"sun_1\":0}',
    '[{\"name\":\"hunger\",\"val\":999900,\"percent\":99.99},{\"name\":\"thirst\",\"val\":999925,\"percent\":99.99249999999999}]',
    0,
    0,
    NULL,
    '2024-11-20 22:00:32',
    '2025-01-14 16:05:21',
    NULL,
    'none',
    0,
    NULL
  );
INSERT INTO
  `users` (
    `id`,
    `deathcounter`,
    `identifier`,
    `accounts`,
    `group`,
    `inventory`,
    `job`,
    `job_grade`,
    `loadout`,
    `metadata`,
    `position`,
    `firstname`,
    `lastname`,
    `dateofbirth`,
    `sex`,
    `height`,
    `skin`,
    `status`,
    `is_dead`,
    `disabled`,
    `last_property`,
    `created_at`,
    `last_seen`,
    `phone_number`,
    `pedmode`,
    `pedallowed`,
    `pedcomponents`
  )
VALUES
  (
    8,
    0,
    'char1:56f75974ef5b53d24f8603c35bfec41419ceb065',
    '{\"bank\":110000,\"money\":0,\"black_money\":0}',
    'user',
    '[]',
    'unemployed',
    0,
    '[]',
    '{\"health\":200,\"armor\":0,\"lastPlaytime\":1593,\"jobDuty\":false}',
    '{\"x\":402.72528076171877,\"heading\":82.20472717285156,\"z\":29.4483642578125,\"y\":-945.6923217773438}',
    'Leo',
    'Pearson',
    '01.01.2000',
    'm',
    199,
    '{\"makeup_3\":0,\"chin_3\":0,\"bodyb_4\":0,\"chin_1\":0,\"complexion_1\":0,\"eyebrows_1\":0,\"lipstick_4\":0,\"nose_2\":0,\"face_md_weight\":50,\"bracelets_1\":-1,\"decals_2\":0,\"decals_1\":0,\"eyebrows_3\":0,\"sex\":0,\"hair_1\":0,\"lipstick_2\":0,\"age_1\":0,\"age_2\":0,\"bodyb_2\":0,\"ears_2\":0,\"chin_2\":0,\"sun_2\":0,\"nose_3\":0,\"hair_2\":0,\"chest_2\":0,\"mom\":21,\"chin_4\":0,\"cheeks_2\":0,\"chest_3\":0,\"makeup_2\":0,\"blush_1\":0,\"mask_2\":0,\"lipstick_3\":0,\"chain_2\":0,\"pants_2\":0,\"bags_2\":0,\"moles_1\":0,\"makeup_1\":0,\"eyebrows_6\":0,\"blemishes_1\":0,\"jaw_2\":0,\"helmet_2\":0,\"bracelets_2\":0,\"nose_4\":0,\"makeup_4\":0,\"pants_1\":0,\"eye_color\":0,\"dad\":0,\"eye_squint\":0,\"nose_5\":0,\"nose_1\":0,\"cheeks_1\":0,\"bags_1\":0,\"ears_1\":-1,\"watches_2\":0,\"complexion_2\":0,\"blush_2\":0,\"bodyb_1\":-1,\"blush_3\":0,\"bproof_2\":0,\"eyebrows_4\":0,\"bproof_1\":0,\"grandparents\":0,\"torso_2\":0,\"beard_4\":0,\"skin_md_weight\":50,\"eyebrows_2\":0,\"chain_1\":0,\"moles_2\":0,\"nose_6\":0,\"lipstick_1\":0,\"face_g_weight\":0,\"watches_1\":-1,\"lip_thickness\":0,\"beard_2\":0,\"shoes_2\":0,\"helmet_1\":-1,\"cheeks_3\":0,\"tshirt_2\":0,\"hair_color_2\":0,\"glasses_1\":0,\"beard_1\":0,\"shoes_1\":0,\"beard_3\":0,\"chin_13\":0,\"tshirt_1\":0,\"mask_1\":0,\"torso_1\":0,\"sun_1\":0,\"glasses_2\":0,\"arms\":0,\"bodyb_3\":-1,\"jaw_1\":0,\"arms_2\":0,\"chest_1\":0,\"hair_color_1\":0,\"blemishes_2\":0,\"eyebrows_5\":0,\"neck_thickness\":0}',
    '[{\"val\":986700,\"name\":\"hunger\",\"percent\":98.67},{\"val\":990025,\"name\":\"thirst\",\"percent\":99.0025}]',
    0,
    0,
    NULL,
    '2024-11-20 22:03:54',
    '2024-11-27 18:26:29',
    NULL,
    'none',
    0,
    NULL
  );

# ------------------------------------------------------------
# DATA DUMP FOR TABLE: vehicle_categories
# ------------------------------------------------------------

INSERT INTO
  `vehicle_categories` (`name`, `label`)
VALUES
  ('compacts', 'Compacts');
INSERT INTO
  `vehicle_categories` (`name`, `label`)
VALUES
  ('coupes', 'Coupés');
INSERT INTO
  `vehicle_categories` (`name`, `label`)
VALUES
  ('motorcycles', 'Motos');
INSERT INTO
  `vehicle_categories` (`name`, `label`)
VALUES
  ('muscle', 'Muscle');
INSERT INTO
  `vehicle_categories` (`name`, `label`)
VALUES
  ('offroad', 'Off Road');
INSERT INTO
  `vehicle_categories` (`name`, `label`)
VALUES
  ('sedans', 'Sedans');
INSERT INTO
  `vehicle_categories` (`name`, `label`)
VALUES
  ('sports', 'Sports');
INSERT INTO
  `vehicle_categories` (`name`, `label`)
VALUES
  ('sportsclassics', 'Sports Classics');
INSERT INTO
  `vehicle_categories` (`name`, `label`)
VALUES
  ('super', 'Super');
INSERT INTO
  `vehicle_categories` (`name`, `label`)
VALUES
  ('suvs', 'SUVs');
INSERT INTO
  `vehicle_categories` (`name`, `label`)
VALUES
  ('vans', 'Vans');

# ------------------------------------------------------------
# DATA DUMP FOR TABLE: vehicle_charges
# ------------------------------------------------------------


# ------------------------------------------------------------
# DATA DUMP FOR TABLE: vehicle_parking
# ------------------------------------------------------------

INSERT INTO
  `vehicle_parking` (
    `id`,
    `model`,
    `type`,
    `status`,
    `tuning`,
    `stateBags`,
    `posX`,
    `posY`,
    `posZ`,
    `rotX`,
    `rotY`,
    `rotZ`,
    `lastUpdate`
  )
VALUES
  (
    '1a091e6bed54eba2',
    1663218586,
    'automobile',
    '[\n    939,\n    939.0,\n    960.5,\n    981.5,\n    5.6,\n    23.5,\n    1,\n    [],\n    [\n        [\n            0,\n            false\n        ],\n        [\n            1,\n            false\n        ],\n        [\n            4,\n            false\n        ]\n    ],\n    [\n        1,\n        2,\n        3,\n        4,\n        5,\n        6,\n        7,\n        8,\n        9,\n        10,\n        11,\n        12,\n        13\n    ]\n]',
    '[\n    \"4904Z202\",\n    [],\n    7,\n    7,\n    3,\n    0,\n    null,\n    null,\n    0,\n    0,\n    [\n        255,\n        255,\n        255\n    ],\n    255,\n    [\n        255,\n        0,\n        255\n    ],\n    [\n        false,\n        false,\n        false,\n        false\n    ],\n    [],\n    7,\n    false,\n    false,\n    false,\n    false,\n    0,\n    -1,\n    -1,\n    -1\n]',
    '{\n    \"fuel\": 23.5\n}',
    385.23,
    315.13,
    102.71,
    1.06,
    -5.58,
    77.41,
    1736627939
  );
INSERT INTO
  `vehicle_parking` (
    `id`,
    `model`,
    `type`,
    `status`,
    `tuning`,
    `stateBags`,
    `posX`,
    `posY`,
    `posZ`,
    `rotX`,
    `rotY`,
    `rotZ`,
    `lastUpdate`
  )
VALUES
  (
    '52dc573410c8554f',
    1663218586,
    'automobile',
    '[\n    992,\n    992.9,\n    1000.0,\n    998.9,\n    0.9,\n    48.3,\n    1,\n    [],\n    [\n        [\n            0,\n            false\n        ],\n        [\n            1,\n            false\n        ],\n        [\n            4,\n            false\n        ]\n    ],\n    []\n]',
    '[\n    \"AZN 273 \",\n    [],\n    7,\n    7,\n    3,\n    0,\n    null,\n    null,\n    0,\n    0,\n    [\n        255,\n        255,\n        255\n    ],\n    255,\n    [\n        255,\n        255,\n        255\n    ],\n    [\n        false,\n        false,\n        false,\n        false\n    ],\n    [],\n    7,\n    false,\n    false,\n    false,\n    false,\n    0,\n    -1,\n    -1,\n    -1\n]',
    '{\n    \"fuel\": 48.3\n}',
    -301.31,
    -608.83,
    33.12,
    -0.15,
    0.34,
    -82.84,
    1736815281
  );
INSERT INTO
  `vehicle_parking` (
    `id`,
    `model`,
    `type`,
    `status`,
    `tuning`,
    `stateBags`,
    `posX`,
    `posY`,
    `posZ`,
    `rotX`,
    `rotY`,
    `rotZ`,
    `lastUpdate`
  )
VALUES
  (
    'b2a808c2e7518218',
    -1189015600,
    'automobile',
    '[\n    984,\n    984.7,\n    1000.0,\n    1000.0,\n    3.4,\n    31.0,\n    1,\n    [],\n    [\n        [\n            0,\n            false\n        ],\n        [\n            1,\n            false\n        ],\n        [\n            2,\n            false\n        ],\n        [\n            3,\n            false\n        ],\n        [\n            4,\n            false\n        ],\n        [\n            5,\n            false\n        ]\n    ],\n    []\n]',
    '[\n    \"30E70Z78\",\n    [],\n    3,\n    2,\n    18,\n    156,\n    null,\n    null,\n    0,\n    0,\n    [\n        255,\n        255,\n        255\n    ],\n    255,\n    [\n        255,\n        0,\n        255\n    ],\n    [\n        false,\n        false,\n        false,\n        false\n    ],\n    [\n        [\n            1,\n            0\n        ],\n        [\n            2,\n            0\n        ],\n        [\n            3,\n            1\n        ],\n        [\n            11,\n            1\n        ],\n        [\n            12,\n            0\n        ]\n    ],\n    3,\n    false,\n    false,\n    false,\n    false,\n    0,\n    -1,\n    -1,\n    -1\n]',
    '{\n    \"fuel\": 31\n}',
    -511.22,
    -669.14,
    33.12,
    -0.49,
    -3.19,
    -88.51,
    1736682528
  );

# ------------------------------------------------------------
# DATA DUMP FOR TABLE: vehicles
# ------------------------------------------------------------

INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('T20', 't20', 1, 'super');

/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;
/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
