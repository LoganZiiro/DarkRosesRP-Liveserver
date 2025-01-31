-- Only execute this script if you know what you are doing!

-- Create 'multicharacter_slots' table if it doesn't exist
CREATE TABLE IF NOT EXISTS `multicharacter_slots` (
    `identifier` VARCHAR(60) NOT NULL,
    `slots` INT(11) NOT NULL,
    `multicharlocation` VARCHAR(100) DEFAULT NULL,
    PRIMARY KEY (`identifier`) USING BTREE,
    INDEX `slots` (`slots`) USING BTREE
) ENGINE=InnoDB;

-- Check if 'users' table exists, and create it if it doesn't
CREATE TABLE IF NOT EXISTS `users` (
  `id` INT(11) AUTO_INCREMENT PRIMARY KEY,
  `identifier` VARCHAR(60) NOT NULL,
  `accounts` LONGTEXT DEFAULT NULL,
  `group` VARCHAR(50) DEFAULT 'user',
  `inventory` LONGTEXT DEFAULT NULL,
  `job` VARCHAR(20) DEFAULT 'unemployed',
  `job_grade` INT(11) DEFAULT 0,
  `loadout` LONGTEXT DEFAULT NULL,
  `metadata` LONGTEXT NULL DEFAULT NULL,
  `position` LONGTEXT NULL DEFAULT NULL,
  `firstname` VARCHAR(16) DEFAULT NULL,
  `lastname` VARCHAR(16) DEFAULT NULL,
  `dateofbirth` VARCHAR(10) DEFAULT NULL,
  `sex` VARCHAR(1) DEFAULT NULL,
  `height` INT(11) DEFAULT NULL,
  `skin` LONGTEXT DEFAULT NULL,
  `status` LONGTEXT DEFAULT NULL,
  `is_dead` TINYINT(1) DEFAULT 0,
  `disabled` TINYINT(1) NULL DEFAULT '0',
  `last_property` VARCHAR(255) DEFAULT NULL,
  `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  `last_seen` TIMESTAMP NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  `phone_number` VARCHAR(20) DEFAULT NULL
) ENGINE=InnoDB;


-- Add new columns to 'users' table if they don't exist
ALTER TABLE `users`
ADD COLUMN IF NOT EXISTS `pedmode` VARCHAR(60) DEFAULT 'none',
ADD COLUMN IF NOT EXISTS `last_seen` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
ADD COLUMN IF NOT EXISTS `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
ADD COLUMN IF NOT EXISTS `pedallowed` BOOLEAN DEFAULT FALSE,
ADD COLUMN IF NOT EXISTS `disabled` TINYINT(1) DEFAULT 0,
ADD COLUMN IF NOT EXISTS `pedcomponents` VARCHAR(99) DEFAULT NULL;
ADD COLUMN IF NOT EXISTS `deathcounter` INT DEFAULT 0;
