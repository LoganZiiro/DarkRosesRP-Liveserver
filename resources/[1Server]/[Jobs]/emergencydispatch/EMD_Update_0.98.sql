ALTER TABLE `emd_vehicles` ADD `funkkanal` TEXT NOT NULL DEFAULT 'Standard';

ALTER TABLE `emd_user_settings` ADD `sepura` TEXT NOT NULL DEFAULT 'Standard';
ALTER TABLE `emd_user_settings` ADD `zoom` INT NOT NULL DEFAULT 100;

ALTER TABLE `emd_jobs` ADD `vpcid` INT NULL;

INSERT INTO emd_settings(value,setting) VALUES ("VPC", "");
INSERT INTO emd_settings(value,setting) VALUES ("VPCPlayerIdentifier", "license");