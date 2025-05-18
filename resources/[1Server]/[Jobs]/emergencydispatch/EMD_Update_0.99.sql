ALTER TABLE `emd_departments` ADD `coords` TEXT NULL;
ALTER TABLE `emd_departments` ADD `radius` INT NOT NULL DEFAULT 30;

ALTER TABLE `emd_vehicles` ADD `valuelong` TEXT NULL;
INSERT INTO emd_settings(value,setting) VALUES ("TTSLanguage", "de-DE");
INSERT INTO emd_settings(value,setting) VALUES ("TTSVoice", "Microsoft Stefan - German (Germany)");

ALTER TABLE `emd_alarmcodes` ADD `speech` TEXT NULL;
ALTER TABLE `emd_departments` ADD `announcements` TEXT NULL;