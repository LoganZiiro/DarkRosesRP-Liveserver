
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





  INSERT INTO `addon_account` (name, label, shared) VALUES
	('society_offjustiz', 'Ausserdienst DOJ', 1),
	('society_justiz', 'DOJ', 1)
;

INSERT INTO `addon_inventory` (name, label, shared) VALUES
	('society_offjustiz', 'Ausserdienst DOJ', 1),
	('society_justiz', 'DOJ', 1)
;

INSERT INTO `datastore` (name, label, shared) VALUES
	('society_offjustiz', 'Ausserdienst DOJ', 1),
	('society_justiz', 'DOJ', 1)
;

INSERT INTO `job_grades` (job_name, grade, name, label, salary) VALUES
	('offjustiz', 0,'rang_0','Ausserdienst Rang 0', 0),
	('offjustiz', 1,'rang_1','Ausserdienst Rang 1', 0),
	('offjustiz', 2,'rang_2','Ausserdienst Rang 2', 0),
	('offjustiz', 3,'rang_3','Ausserdienst Rang 3', 0),
	('offjustiz', 4,'rang_4','Ausserdienst Rang 4', 0),
	('offjustiz', 5,'rang_5','Ausserdienst Rang 5', 0),
	('offjustiz', 6,'rang_6','Ausserdienst Rang 6', 0),
	('offjustiz', 7,'rang_7','Ausserdienst Rang 7', 0),
	('offjustiz', 8,'rang_8','Ausserdienst Rang 8', 0),
	('offjustiz', 9,'rang_9','Ausserdienst Rang 9', 0),
	('offjustiz', 10,'rang_10','Ausserdienst Rang 10', 0),
	('offjustiz', 11,'rang_11','Ausserdienst Rang 11', 0),
	('justiz', 0,'rang_0','Rang 0', 0),
	('justiz', 1,'rang_1','Rang 1', 0),
	('justiz', 2,'rang_2','Rang 2', 0),
	('justiz', 3,'rang_3','Rang 3', 0),
	('justiz', 4,'rang_4','Rang 4', 0),
	('justiz', 5,'rang_5','Rang 5', 0),
	('justiz', 6,'rang_6','Rang 6', 0),
	('justiz', 7,'rang_7','Rang 7', 0),
	('justiz', 8,'rang_8','Rang 8', 0),
	('justiz', 9,'rang_9','Rang 9', 0),
	('justiz', 10,'rang_10','Rang 10', 0),
	('justiz', 11,'rang_11','Rang 11', 0)
;

INSERT INTO `jobs` (name, label) VALUES
	('offjustiz','Ausserdienst DOJ'),
	('justiz','DOJ')
;
