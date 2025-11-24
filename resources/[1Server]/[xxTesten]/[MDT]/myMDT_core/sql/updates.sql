
ALTER TABLE `myemergency_reg_vehicle` 
ADD COLUMN `mechanic_vehicle_state` int NOT NULL DEFAULT 0;


CREATE TABLE `mymdt_doc_head` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `fromsystem` VARCHAR(50) NOT NULL DEFAULT '',
  `allow_decline` tinyint(1) NOT NULL default 1,
  `vehicle_id` INT NOT NULL DEFAULT -1,
  `doc_number` VARCHAR(90) NOT NULL default '',
  `declined` tinyint(1) NOT NULL default 0,
  `invoiced` tinyint(1) NOT NULL default 0,
  `done` tinyint(1) NOT NULL default 0,
  `totalprice_no_discount` int NOT NULL default 0,
  `totalprice_discount` int NOT NULL default 0,
  `createdby` VARCHAR(90) NOT NULL DEFAULT '',
  `createddate` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP(),
  `changedby` VARCHAR(90) NOT NULL DEFAULT '',
  `changeddate` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP() ON UPDATE CURRENT_TIMESTAMP(),
  UNIQUE INDEX `id_UNIQUE` (`id` ASC),
  PRIMARY KEY (`fromsystem`, `doc_number`));

  CREATE TABLE `mymdt_doc_positions` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `fromsystem` VARCHAR(50) NOT NULL,
  `head_doc_number` VARCHAR(90) NOT NULL,
  `positionNo` int NOT NULL,
  `pricelist_id` INT NOT NULL,
  `tuning_option_id` INT NOT NULL,
  `default_price` INT NOT NULL,
  `amount` INT NOT NULL,
  `total_price_no_discount` INT NOT NULL,
  `discount` INT NOT NULL,
  `total_price` INT NOT NULL,
  `createdby` VARCHAR(90) NOT NULL DEFAULT '',
  `createddate` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP(),
  `changedby` VARCHAR(90) NOT NULL DEFAULT '',
  `changeddate` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP() ON UPDATE CURRENT_TIMESTAMP(),
  UNIQUE INDEX `id_UNIQUE` (`id` ASC),
PRIMARY KEY (`fromsystem`, `head_doc_number`, `positionNo`));

  CREATE TABLE `mymdt_notes` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `fromsystem` VARCHAR(50) NOT NULL,
  `is_important_note` TINYINT(1) NOT NULL DEFAULT 0,
  `note_headline` VARCHAR(512) NOT NULL DEFAULT '',
  `note` TEXT NOT NULL,
  `createdby` VARCHAR(90) NOT NULL DEFAULT '',
  `createddate` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP(),
  `changedby` VARCHAR(90) NOT NULL DEFAULT '',
  `changeddate` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP() ON UPDATE CURRENT_TIMESTAMP(),
  PRIMARY KEY (`id`));