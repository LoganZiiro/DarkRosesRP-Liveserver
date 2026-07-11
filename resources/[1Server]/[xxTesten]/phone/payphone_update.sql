-- Telefonzellen (Payphones)
-- Jede benutzte Telefonzelle bekommt automatisch eine eigene Rufnummer,
-- die hier gespeichert wird (Zuordnung ueber die Prop-Koordinaten).
-- `credit` = eingeworfenes Restguthaben, das in der Zelle steckt.

CREATE TABLE IF NOT EXISTS `homelands_payphones` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `phone_number` VARCHAR(15) NOT NULL,
  `x` DOUBLE NOT NULL,
  `y` DOUBLE NOT NULL,
  `z` DOUBLE NOT NULL,
  `credit` INT NOT NULL DEFAULT 0,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `phone_number` (`phone_number`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Fuer bestehende Installationen, bei denen die Tabelle schon ohne `credit` angelegt wurde:
ALTER TABLE `homelands_payphones` ADD COLUMN IF NOT EXISTS `credit` INT NOT NULL DEFAULT 0 AFTER `z`;
