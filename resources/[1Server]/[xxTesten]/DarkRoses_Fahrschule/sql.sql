CREATE TABLE IF NOT EXISTS `dmv_theory_results` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `identifier` varchar(50) NOT NULL,
    `license_type` varchar(20) NOT NULL,
    `passed` tinyint(1) NOT NULL DEFAULT 0,
    `score` int(11) NOT NULL DEFAULT 0,
    `date` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `identifier` (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;