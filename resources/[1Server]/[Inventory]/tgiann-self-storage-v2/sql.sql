CREATE TABLE IF NOT EXISTS `tgiann_self_storages_v2` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `level` int(11) NOT NULL DEFAULT 1,
  `name` varchar(255) DEFAULT NULL,
  `password` longtext DEFAULT NULL,
  `buydate` varchar(50) DEFAULT NULL,
  `citizenid` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
