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
# SCHEMA DUMP FOR TABLE: owned_vehicles
# ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `owned_vehicles` (
  `owner` varchar(60) DEFAULT NULL,
  `plate` varchar(12) NOT NULL,
  `vehicle` longtext DEFAULT NULL,
  `type` varchar(20) NOT NULL DEFAULT 'car',
  `job` varchar(20) DEFAULT NULL,
  `stored` tinyint(4) NOT NULL DEFAULT 0,
  `parking` varchar(60) DEFAULT NULL,
  `pound` varchar(60) DEFAULT NULL,
  `milage` double NOT NULL DEFAULT 0
) ENGINE = InnoDB DEFAULT CHARSET = armscii8 COLLATE = armscii8_bin;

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
) ENGINE = InnoDB AUTO_INCREMENT = 5 DEFAULT CHARSET = latin1 COLLATE = latin1_swedish_ci;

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
    20000,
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
# DATA DUMP FOR TABLE: multicharacter_slots
# ------------------------------------------------------------


# ------------------------------------------------------------
# DATA DUMP FOR TABLE: owned_vehicles
# ------------------------------------------------------------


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
    '[{\"id\":\"46b7b0b1-ead4-47ac-8dce-eaa6412f6859\",\"name\":\"Tobi\",\"number\":\"555132772\"},{\"id\":\"0a72af03-03d3-43db-a2e4-3bbfe75c0417\",\"name\":\"Luke\",\"number\":\"555863120\"}]',
    '[]',
    '{\"main\":{\"email\":\"Line@ls.com\",\"name\":\"Logan Line\"}}',
    '[]',
    '[]',
    '[]',
    '[]',
    '[{\"time\":1732061534,\"missed\":false,\"id\":1,\"read\":true,\"number\":\"555\",\"hidden\":false},{\"time\":1732114809,\"missed\":false,\"id\":2,\"read\":true,\"number\":\"555132772\",\"hidden\":false},{\"time\":1732136875,\"missed\":false,\"id\":3,\"read\":true,\"hidden\":false,\"number\":\"555863120\"},{\"time\":1732137016,\"missed\":false,\"id\":4,\"read\":true,\"hidden\":false,\"number\":\"555863120\"}]'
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
    '{\"main\":{\"email\":\"sdfsfdsfdsfdsfvcxsdvdsew@ls.com\",\"name\":\"sfedfsdfdsf\"}}',
    '[]',
    '[]',
    '[]',
    '[]',
    '[{\"time\":1732136875,\"missed\":false,\"id\":1,\"read\":true,\"hidden\":false,\"number\":\"555120112\"},{\"time\":1732137016,\"missed\":false,\"id\":2,\"read\":true,\"hidden\":false,\"number\":\"555120112\"}]'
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
    '{\"bank\":572200,\"money\":1000,\"black_money\":0}',
    'admin',
    '{\"phone\":1}',
    'unemployed',
    0,
    '{\"WEAPON_PISTOL\":{\"ammo\":214},\"WEAPON_MINIGUN\":{\"ammo\":14}}',
    '{\"lastPlaytime\":22047,\"health\":184,\"jobDuty\":false,\"armor\":0}',
    '{\"y\":-2648.10986328125,\"z\":13.96337890625,\"heading\":133.22833251953126,\"x\":-977.3274536132813}',
    'Logan',
    'Line',
    '09.02.1997',
    'm',
    196,
    '{\"beard_4\":7,\"nose_4\":0,\"decals_2\":0,\"eyebrows_6\":0,\"watches_2\":0,\"chain_1\":0,\"jaw_2\":0,\"chin_4\":0,\"makeup_1\":0,\"bracelets_2\":0,\"shoes_2\":0,\"mask_1\":0,\"sun_2\":0,\"arms\":1,\"shoes_1\":6,\"chest_3\":0,\"mask_2\":0,\"tshirt_1\":15,\"age_2\":0,\"watches_1\":-1,\"sex\":0,\"neck_thickness\":0,\"bproof_1\":0,\"beard_2\":10,\"complexion_1\":0,\"hair_1\":2,\"beard_3\":10,\"hair_2\":0,\"bags_2\":0,\"ears_2\":0,\"hair_color_1\":0,\"bodyb_3\":-1,\"bodyb_2\":0,\"lipstick_4\":0,\"blush_1\":0,\"eyebrows_3\":0,\"face_g_weight\":0,\"sun_1\":0,\"chin_3\":0,\"lipstick_2\":0,\"nose_5\":0,\"age_1\":0,\"dad\":0,\"tshirt_2\":0,\"bags_1\":0,\"pants_1\":33,\"cheeks_3\":0,\"chin_13\":0,\"glasses_1\":5,\"blemishes_2\":0,\"face_md_weight\":50,\"nose_2\":0,\"moles_1\":0,\"eyebrows_5\":0,\"blush_2\":0,\"jaw_1\":0,\"makeup_4\":0,\"chest_2\":0,\"helmet_1\":-1,\"chin_2\":0,\"nose_1\":0,\"hair_color_2\":0,\"moles_2\":0,\"skin_md_weight\":50,\"eyebrows_1\":0,\"eyebrows_2\":0,\"bproof_2\":0,\"complexion_2\":0,\"bodyb_4\":0,\"chest_1\":0,\"lipstick_1\":0,\"blemishes_1\":0,\"makeup_3\":0,\"nose_6\":0,\"arms_2\":0,\"nose_3\":0,\"beard_1\":12,\"cheeks_2\":0,\"lipstick_3\":0,\"eye_color\":0,\"pants_2\":0,\"chin_1\":0,\"mom\":23,\"eye_squint\":0,\"eyebrows_4\":0,\"makeup_2\":0,\"glasses_2\":0,\"bodyb_1\":-1,\"cheeks_1\":0,\"helmet_2\":0,\"torso_1\":14,\"grandparents\":0,\"ears_1\":-1,\"blush_3\":0,\"chain_2\":0,\"bracelets_1\":-1,\"decals_1\":0,\"lip_thickness\":0,\"torso_2\":9}',
    '[{\"val\":992400,\"name\":\"hunger\",\"percent\":99.24},{\"val\":994300,\"name\":\"thirst\",\"percent\":99.42999999999999}]',
    0,
    0,
    NULL,
    '2024-11-17 14:19:05',
    '2024-11-20 22:10:59',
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
    '{\"bank\":250000,\"money\":0,\"black_money\":0}',
    'user',
    '[]',
    'unemployed',
    0,
    '[]',
    '{\"lastPlaytime\":4275,\"armor\":0,\"jobDuty\":false,\"health\":200}',
    '{\"x\":1538.953857421875,\"heading\":127.55905151367188,\"z\":2.3707275390625,\"y\":6633.3759765625}',
    'Kek',
    'Keko',
    '01.09.2000',
    'f',
    110,
    '{\"sex\":1,\"beard_2\":0,\"watches_2\":0,\"mom\":21,\"eye_color\":2,\"complexion_1\":0,\"lipstick_4\":0,\"tshirt_1\":13,\"hair_1\":41,\"face_g_weight\":0,\"lipstick_2\":10,\"makeup_4\":0,\"chin_13\":0,\"chest_2\":0,\"bracelets_2\":0,\"decals_2\":0,\"makeup_1\":0,\"blemishes_2\":0,\"decals_1\":0,\"eyebrows_4\":0,\"bproof_1\":0,\"mask_2\":0,\"sun_1\":0,\"chest_3\":0,\"pants_1\":112,\"hair_color_1\":3,\"bags_2\":0,\"nose_4\":10,\"lipstick_1\":7,\"eyebrows_3\":2,\"shoes_1\":1,\"watches_1\":-1,\"cheeks_3\":5,\"lipstick_3\":11,\"bodyb_4\":0,\"blemishes_1\":0,\"beard_4\":0,\"cheeks_1\":-10,\"torso_1\":1,\"chest_1\":0,\"arms_2\":0,\"ears_1\":12,\"glasses_2\":0,\"jaw_1\":-8,\"makeup_2\":10,\"eyebrows_6\":0,\"nose_5\":-3,\"bodyb_3\":-1,\"jaw_2\":5,\"skin_md_weight\":67,\"helmet_2\":0,\"complexion_2\":0,\"blush_3\":0,\"arms\":1,\"nose_2\":5,\"chin_4\":7,\"neck_thickness\":-10,\"chain_2\":0,\"helmet_1\":141,\"moles_1\":0,\"dad\":8,\"age_1\":0,\"nose_6\":0,\"chin_2\":0,\"eyebrows_1\":0,\"bodyb_2\":0,\"grandparents\":0,\"blush_2\":0,\"mask_1\":0,\"bproof_2\":0,\"tshirt_2\":8,\"age_2\":0,\"chin_1\":2,\"face_md_weight\":0,\"makeup_3\":0,\"nose_3\":6,\"cheeks_2\":10,\"eyebrows_2\":0,\"beard_3\":0,\"eyebrows_5\":-2,\"glasses_1\":5,\"ears_2\":0,\"blush_1\":5,\"torso_2\":4,\"chain_1\":141,\"hair_2\":0,\"bags_1\":0,\"shoes_2\":13,\"beard_1\":0,\"chin_3\":-7,\"hair_color_2\":29,\"sun_2\":0,\"nose_1\":-4,\"bodyb_1\":-1,\"bracelets_1\":-1,\"moles_2\":0,\"lip_thickness\":-10,\"eye_squint\":-7,\"pants_2\":2}',
    NULL,
    0,
    0,
    NULL,
    '2024-11-19 20:44:06',
    '2024-11-19 21:53:20',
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
    '{\"bank\":90000,\"money\":0,\"black_money\":0}',
    'admin',
    '{\"phone\":1}',
    'unemployed',
    0,
    '[]',
    '{\"health\":180,\"lastPlaytime\":702,\"jobDuty\":false,\"armor\":0}',
    '{\"y\":-2661.9296875,\"z\":20.2652587890625,\"heading\":334.4881896972656,\"x\":-995.947265625}',
    'jkldfujh',
    'gjsh#',
    '01.01.2000',
    'm',
    140,
    '{\"neck_thickness\":0,\"chin_3\":0,\"bodyb_4\":0,\"chin_1\":0,\"complexion_1\":0,\"eyebrows_1\":0,\"eyebrows_4\":0,\"nose_2\":0,\"face_md_weight\":50,\"bracelets_1\":-1,\"decals_2\":0,\"decals_1\":0,\"eyebrows_3\":0,\"sex\":0,\"blush_1\":0,\"lipstick_2\":0,\"age_1\":0,\"arms_2\":0,\"bodyb_2\":0,\"ears_2\":0,\"makeup_1\":0,\"sun_2\":0,\"nose_3\":0,\"hair_2\":0,\"chest_2\":0,\"mom\":21,\"eye_squint\":0,\"cheeks_2\":0,\"chest_3\":0,\"makeup_2\":0,\"makeup_3\":0,\"lipstick_4\":0,\"lipstick_3\":0,\"chain_2\":0,\"pants_2\":0,\"glasses_1\":0,\"pants_1\":0,\"mask_1\":0,\"eyebrows_6\":0,\"blemishes_1\":0,\"jaw_2\":0,\"helmet_2\":0,\"moles_1\":0,\"hair_1\":0,\"makeup_4\":0,\"moles_2\":0,\"eye_color\":0,\"nose_4\":0,\"hair_color_1\":0,\"nose_5\":0,\"nose_1\":0,\"chin_2\":0,\"bags_1\":0,\"beard_1\":0,\"watches_2\":0,\"bracelets_2\":0,\"blush_2\":0,\"bodyb_1\":-1,\"blush_3\":0,\"complexion_2\":0,\"eyebrows_2\":0,\"bproof_1\":0,\"grandparents\":0,\"torso_2\":0,\"beard_4\":0,\"bproof_2\":0,\"beard_3\":0,\"chain_1\":0,\"skin_md_weight\":50,\"tshirt_2\":0,\"cheeks_1\":0,\"ears_1\":-1,\"watches_1\":-1,\"lip_thickness\":0,\"nose_6\":0,\"shoes_2\":0,\"helmet_1\":-1,\"chest_1\":0,\"lipstick_1\":0,\"hair_color_2\":0,\"tshirt_1\":0,\"mask_2\":0,\"shoes_1\":0,\"age_2\":0,\"chin_13\":0,\"face_g_weight\":0,\"beard_2\":0,\"torso_1\":0,\"chin_4\":0,\"glasses_2\":0,\"arms\":0,\"bodyb_3\":-1,\"jaw_1\":0,\"dad\":0,\"cheeks_3\":0,\"bags_2\":0,\"blemishes_2\":0,\"eyebrows_5\":0,\"sun_1\":0}',
    '[{\"percent\":99.07000000000001,\"name\":\"hunger\",\"val\":990700},{\"percent\":99.30250000000001,\"name\":\"thirst\",\"val\":993025}]',
    0,
    0,
    NULL,
    '2024-11-20 22:00:32',
    '2024-11-20 22:11:37',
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
    '{\"bank\":70000,\"money\":0,\"black_money\":0}',
    'user',
    '[]',
    'unemployed',
    0,
    '[]',
    '{\"health\":172,\"lastPlaytime\":515,\"jobDuty\":false,\"armor\":0}',
    '{\"y\":-2664.3955078125,\"z\":20.13037109375,\"heading\":260.78741455078127,\"x\":-995.5384521484375}',
    'Leo',
    'Pearson',
    '01.01.2000',
    'm',
    199,
    '{\"makeup_3\":0,\"chin_3\":0,\"bodyb_4\":0,\"chin_1\":0,\"complexion_1\":0,\"eyebrows_1\":0,\"lipstick_4\":0,\"nose_2\":0,\"face_md_weight\":50,\"bracelets_1\":-1,\"decals_2\":0,\"decals_1\":0,\"eyebrows_3\":0,\"sex\":0,\"hair_1\":0,\"lipstick_2\":0,\"age_1\":0,\"age_2\":0,\"bodyb_2\":0,\"ears_2\":0,\"chin_2\":0,\"sun_2\":0,\"nose_3\":0,\"hair_2\":0,\"chest_2\":0,\"mom\":21,\"chin_4\":0,\"cheeks_2\":0,\"chest_3\":0,\"makeup_2\":0,\"blush_1\":0,\"mask_2\":0,\"lipstick_3\":0,\"chain_2\":0,\"pants_2\":0,\"bags_2\":0,\"moles_1\":0,\"makeup_1\":0,\"eyebrows_6\":0,\"blemishes_1\":0,\"jaw_2\":0,\"helmet_2\":0,\"bracelets_2\":0,\"nose_4\":0,\"makeup_4\":0,\"pants_1\":0,\"eye_color\":0,\"dad\":0,\"eye_squint\":0,\"nose_5\":0,\"nose_1\":0,\"cheeks_1\":0,\"bags_1\":0,\"ears_1\":-1,\"watches_2\":0,\"complexion_2\":0,\"blush_2\":0,\"bodyb_1\":-1,\"blush_3\":0,\"bproof_2\":0,\"eyebrows_4\":0,\"bproof_1\":0,\"grandparents\":0,\"torso_2\":0,\"beard_4\":0,\"skin_md_weight\":50,\"eyebrows_2\":0,\"chain_1\":0,\"moles_2\":0,\"nose_6\":0,\"lipstick_1\":0,\"face_g_weight\":0,\"watches_1\":-1,\"lip_thickness\":0,\"beard_2\":0,\"shoes_2\":0,\"helmet_1\":-1,\"cheeks_3\":0,\"tshirt_2\":0,\"hair_color_2\":0,\"glasses_1\":0,\"beard_1\":0,\"shoes_1\":0,\"beard_3\":0,\"chin_13\":0,\"tshirt_1\":0,\"mask_1\":0,\"torso_1\":0,\"sun_1\":0,\"glasses_2\":0,\"arms\":0,\"bodyb_3\":-1,\"jaw_1\":0,\"arms_2\":0,\"chest_1\":0,\"hair_color_1\":0,\"blemishes_2\":0,\"eyebrows_5\":0,\"neck_thickness\":0}',
    '[{\"percent\":99.11999999999999,\"name\":\"hunger\",\"val\":991200},{\"percent\":99.33999999999999,\"name\":\"thirst\",\"val\":993400}]',
    0,
    0,
    NULL,
    '2024-11-20 22:03:54',
    '2024-11-20 22:11:21',
    NULL,
    'none',
    0,
    NULL
  );

# ------------------------------------------------------------
# DATA DUMP FOR TABLE: vehicles
# ------------------------------------------------------------

INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Adder', 'adder', 900000, 'super');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Akuma', 'AKUMA', 7500, 'motorcycles');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Alpha', 'alpha', 60000, 'sports');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Ardent', 'ardent', 1150000, 'sportsclassics');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Asea', 'asea', 5500, 'sedans');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Autarch', 'autarch', 1955000, 'super');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Avarus', 'avarus', 18000, 'motorcycles');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Bagger', 'bagger', 13500, 'motorcycles');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Baller', 'baller2', 40000, 'suvs');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Baller Sport', 'baller3', 60000, 'suvs');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Banshee', 'banshee', 70000, 'sports');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Banshee 900R', 'banshee2', 255000, 'super');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Bati 801', 'bati', 12000, 'motorcycles');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Bati 801RR', 'bati2', 19000, 'motorcycles');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Bestia GTS', 'bestiagts', 55000, 'sports');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('BF400', 'bf400', 6500, 'motorcycles');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Bf Injection', 'bfinjection', 16000, 'offroad');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Bifta', 'bifta', 12000, 'offroad');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Bison', 'bison', 45000, 'vans');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Blade', 'blade', 15000, 'muscle');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Blazer', 'blazer', 6500, 'offroad');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Blazer Sport', 'blazer4', 8500, 'offroad');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('blazer5', 'blazer5', 1755600, 'offroad');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Blista', 'blista', 8000, 'compacts');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('BMX (velo)', 'bmx', 160, 'motorcycles');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Bobcat XL', 'bobcatxl', 32000, 'vans');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Brawler', 'brawler', 45000, 'offroad');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Brioso R/A', 'brioso', 18000, 'compacts');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Btype', 'btype', 62000, 'sportsclassics');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Btype Hotroad', 'btype2', 155000, 'sportsclassics');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Btype Luxe', 'btype3', 85000, 'sportsclassics');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Buccaneer', 'buccaneer', 18000, 'muscle');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Buccaneer Rider', 'buccaneer2', 24000, 'muscle');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Buffalo', 'buffalo', 12000, 'sports');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Buffalo S', 'buffalo2', 20000, 'sports');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Bullet', 'bullet', 90000, 'super');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Burrito', 'burrito3', 19000, 'vans');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Camper', 'camper', 42000, 'vans');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Carbonizzare', 'carbonizzare', 75000, 'sports');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Carbon RS', 'carbonrs', 18000, 'motorcycles');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Casco', 'casco', 30000, 'sportsclassics');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Cavalcade', 'cavalcade2', 55000, 'suvs');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Cheetah', 'cheetah', 375000, 'super');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Chimera', 'chimera', 38000, 'motorcycles');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Chino', 'chino', 15000, 'muscle');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Chino Luxe', 'chino2', 19000, 'muscle');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Cliffhanger', 'cliffhanger', 9500, 'motorcycles');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Cognoscenti Cabrio', 'cogcabrio', 55000, 'coupes');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Cognoscenti', 'cognoscenti', 55000, 'sedans');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Comet', 'comet2', 65000, 'sports');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Comet 5', 'comet5', 1145000, 'sports');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Contender', 'contender', 70000, 'suvs');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Coquette', 'coquette', 65000, 'sports');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  (
    'Coquette Classic',
    'coquette2',
    40000,
    'sportsclassics'
  );
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Coquette BlackFin', 'coquette3', 55000, 'muscle');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Cruiser (velo)', 'cruiser', 510, 'motorcycles');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Cyclone', 'cyclone', 1890000, 'super');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Daemon', 'daemon', 11500, 'motorcycles');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Daemon High', 'daemon2', 13500, 'motorcycles');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Defiler', 'defiler', 9800, 'motorcycles');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Deluxo', 'deluxo', 4721500, 'sportsclassics');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Dominator', 'dominator', 35000, 'muscle');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Double T', 'double', 28000, 'motorcycles');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Dubsta', 'dubsta', 45000, 'suvs');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Dubsta Luxuary', 'dubsta2', 60000, 'suvs');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Bubsta 6x6', 'dubsta3', 120000, 'offroad');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Dukes', 'dukes', 28000, 'muscle');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Dune Buggy', 'dune', 8000, 'offroad');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Elegy', 'elegy2', 38500, 'sports');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Emperor', 'emperor', 8500, 'sedans');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Enduro', 'enduro', 5500, 'motorcycles');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Entity XF', 'entityxf', 425000, 'super');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Esskey', 'esskey', 4200, 'motorcycles');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Exemplar', 'exemplar', 32000, 'coupes');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('F620', 'f620', 40000, 'coupes');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Faction', 'faction', 20000, 'muscle');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Faction Rider', 'faction2', 30000, 'muscle');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Faction XL', 'faction3', 40000, 'muscle');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Faggio', 'faggio', 1900, 'motorcycles');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Vespa', 'faggio2', 2800, 'motorcycles');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Felon', 'felon', 42000, 'coupes');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Felon GT', 'felon2', 55000, 'coupes');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Feltzer', 'feltzer2', 55000, 'sports');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Stirling GT', 'feltzer3', 65000, 'sportsclassics');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Fixter (velo)', 'fixter', 225, 'motorcycles');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('FMJ', 'fmj', 185000, 'super');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Fhantom', 'fq2', 17000, 'suvs');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Fugitive', 'fugitive', 12000, 'sedans');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Furore GT', 'furoregt', 45000, 'sports');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Fusilade', 'fusilade', 40000, 'sports');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Gargoyle', 'gargoyle', 16500, 'motorcycles');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Gauntlet', 'gauntlet', 30000, 'muscle');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Gang Burrito', 'gburrito', 45000, 'vans');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Burrito', 'gburrito2', 29000, 'vans');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Glendale', 'glendale', 6500, 'sedans');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Grabger', 'granger', 50000, 'suvs');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Gresley', 'gresley', 47500, 'suvs');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('GT 500', 'gt500', 785000, 'sportsclassics');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Guardian', 'guardian', 45000, 'offroad');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Hakuchou', 'hakuchou', 31000, 'motorcycles');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Hakuchou Sport', 'hakuchou2', 55000, 'motorcycles');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Hermes', 'hermes', 535000, 'muscle');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Hexer', 'hexer', 12000, 'motorcycles');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Hotknife', 'hotknife', 125000, 'muscle');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Huntley S', 'huntley', 40000, 'suvs');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Hustler', 'hustler', 625000, 'muscle');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Infernus', 'infernus', 180000, 'super');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Innovation', 'innovation', 23500, 'motorcycles');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Intruder', 'intruder', 7500, 'sedans');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Issi', 'issi2', 10000, 'compacts');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Jackal', 'jackal', 38000, 'coupes');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Jester', 'jester', 65000, 'sports');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Jester(Racecar)', 'jester2', 135000, 'sports');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Journey', 'journey', 6500, 'vans');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Kamacho', 'kamacho', 345000, 'offroad');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Khamelion', 'khamelion', 38000, 'sports');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Kuruma', 'kuruma', 30000, 'sports');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Landstalker', 'landstalker', 35000, 'suvs');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('RE-7B', 'le7b', 325000, 'super');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Lynx', 'lynx', 40000, 'sports');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Mamba', 'mamba', 70000, 'sports');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Manana', 'manana', 12800, 'sportsclassics');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Manchez', 'manchez', 5300, 'motorcycles');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Massacro', 'massacro', 65000, 'sports');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Massacro(Racecar)', 'massacro2', 130000, 'sports');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Mesa', 'mesa', 16000, 'suvs');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Mesa Trail', 'mesa3', 40000, 'suvs');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Minivan', 'minivan', 13000, 'vans');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Monroe', 'monroe', 55000, 'sportsclassics');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('The Liberator', 'monster', 210000, 'offroad');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Moonbeam', 'moonbeam', 18000, 'vans');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Moonbeam Rider', 'moonbeam2', 35000, 'vans');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Nemesis', 'nemesis', 5800, 'motorcycles');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Neon', 'neon', 1500000, 'sports');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Nightblade', 'nightblade', 35000, 'motorcycles');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Nightshade', 'nightshade', 65000, 'muscle');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('9F', 'ninef', 65000, 'sports');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('9F Cabrio', 'ninef2', 80000, 'sports');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Omnis', 'omnis', 35000, 'sports');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Oppressor', 'oppressor', 3524500, 'super');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Oracle XS', 'oracle2', 35000, 'coupes');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Osiris', 'osiris', 160000, 'super');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Panto', 'panto', 10000, 'compacts');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Paradise', 'paradise', 19000, 'vans');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Pariah', 'pariah', 1420000, 'sports');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Patriot', 'patriot', 55000, 'suvs');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('PCJ-600', 'pcj', 6200, 'motorcycles');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Penumbra', 'penumbra', 28000, 'sports');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Pfister', 'pfister811', 85000, 'super');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Phoenix', 'phoenix', 12500, 'muscle');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Picador', 'picador', 18000, 'muscle');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Pigalle', 'pigalle', 20000, 'sportsclassics');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Prairie', 'prairie', 12000, 'compacts');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Premier', 'premier', 8000, 'sedans');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Primo Custom', 'primo2', 14000, 'sedans');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('X80 Proto', 'prototipo', 2500000, 'super');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Radius', 'radi', 29000, 'suvs');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('raiden', 'raiden', 1375000, 'sports');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Rapid GT', 'rapidgt', 35000, 'sports');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Rapid GT Convertible', 'rapidgt2', 45000, 'sports');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Rapid GT3', 'rapidgt3', 885000, 'sportsclassics');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Reaper', 'reaper', 150000, 'super');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Rebel', 'rebel2', 35000, 'offroad');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Regina', 'regina', 5000, 'sedans');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Retinue', 'retinue', 615000, 'sportsclassics');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Revolter', 'revolter', 1610000, 'sports');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('riata', 'riata', 380000, 'offroad');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Rocoto', 'rocoto', 45000, 'suvs');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Ruffian', 'ruffian', 6800, 'motorcycles');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Ruiner 2', 'ruiner2', 5745600, 'muscle');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Rumpo', 'rumpo', 15000, 'vans');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Rumpo Trail', 'rumpo3', 19500, 'vans');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Sabre Turbo', 'sabregt', 20000, 'muscle');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Sabre GT', 'sabregt2', 25000, 'muscle');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Sanchez', 'sanchez', 5300, 'motorcycles');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Sanchez Sport', 'sanchez2', 5300, 'motorcycles');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Sanctus', 'sanctus', 25000, 'motorcycles');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Sandking', 'sandking', 55000, 'offroad');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Savestra', 'savestra', 990000, 'sportsclassics');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('SC 1', 'sc1', 1603000, 'super');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Schafter', 'schafter2', 25000, 'sedans');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Schafter V12', 'schafter3', 50000, 'sports');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Scorcher (velo)', 'scorcher', 280, 'motorcycles');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Seminole', 'seminole', 25000, 'suvs');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Sentinel', 'sentinel', 32000, 'coupes');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Sentinel XS', 'sentinel2', 40000, 'coupes');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Sentinel3', 'sentinel3', 650000, 'sports');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Seven 70', 'seven70', 39500, 'sports');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('ETR1', 'sheava', 220000, 'super');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Shotaro Concept', 'shotaro', 320000, 'motorcycles');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Slam Van', 'slamvan3', 11500, 'muscle');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Sovereign', 'sovereign', 22000, 'motorcycles');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Stinger', 'stinger', 80000, 'sportsclassics');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Stinger GT', 'stingergt', 75000, 'sportsclassics');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Streiter', 'streiter', 500000, 'sports');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Stretch', 'stretch', 90000, 'sedans');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Stromberg', 'stromberg', 3185350, 'sports');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Sultan', 'sultan', 15000, 'sports');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Sultan RS', 'sultanrs', 65000, 'super');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Super Diamond', 'superd', 130000, 'sedans');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Surano', 'surano', 50000, 'sports');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Surfer', 'surfer', 12000, 'vans');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('T20', 't20', 300000, 'super');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Tailgater', 'tailgater', 30000, 'sedans');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Tampa', 'tampa', 16000, 'muscle');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Drift Tampa', 'tampa2', 80000, 'sports');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Thrust', 'thrust', 24000, 'motorcycles');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Tri bike (velo)', 'tribike3', 520, 'motorcycles');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Trophy Truck', 'trophytruck', 60000, 'offroad');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  (
    'Trophy Truck Limited',
    'trophytruck2',
    80000,
    'offroad'
  );
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Tropos', 'tropos', 40000, 'sports');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Turismo R', 'turismor', 350000, 'super');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Tyrus', 'tyrus', 600000, 'super');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Vacca', 'vacca', 120000, 'super');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Vader', 'vader', 7200, 'motorcycles');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Verlierer', 'verlierer2', 70000, 'sports');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Vigero', 'vigero', 12500, 'muscle');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Virgo', 'virgo', 14000, 'muscle');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Viseris', 'viseris', 875000, 'sportsclassics');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Visione', 'visione', 2250000, 'super');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Voltic', 'voltic', 90000, 'super');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Voltic 2', 'voltic2', 3830400, 'super');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Voodoo', 'voodoo', 7200, 'muscle');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Vortex', 'vortex', 9800, 'motorcycles');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Warrener', 'warrener', 4000, 'sedans');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Washington', 'washington', 9000, 'sedans');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Windsor', 'windsor', 95000, 'coupes');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Windsor Drop', 'windsor2', 125000, 'coupes');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Woflsbane', 'wolfsbane', 9000, 'motorcycles');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('XLS', 'xls', 32000, 'suvs');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Yosemite', 'yosemite', 485000, 'muscle');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Youga', 'youga', 10800, 'vans');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Youga Luxuary', 'youga2', 14500, 'vans');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Z190', 'z190', 900000, 'sportsclassics');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Zentorno', 'zentorno', 1500000, 'super');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Zion', 'zion', 36000, 'coupes');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Zion Cabrio', 'zion2', 45000, 'coupes');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Zombie', 'zombiea', 9500, 'motorcycles');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Zombie Luxuary', 'zombieb', 12000, 'motorcycles');
INSERT INTO
  `vehicles` (`name`, `model`, `price`, `category`)
VALUES
  ('Z-Type', 'ztype', 220000, 'sportsclassics');

/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;
/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
