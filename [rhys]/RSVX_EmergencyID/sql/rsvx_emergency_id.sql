CREATE TABLE IF NOT EXISTS `rsvx_emergency_id` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `citizenid` VARCHAR(50) NOT NULL,
    `department` VARCHAR(10) NOT NULL,
    `card_number` VARCHAR(32) NOT NULL,
    `issued_at` DATE NOT NULL,
    `expires_at` DATE NULL,
    `status` ENUM('active','revoked') NOT NULL DEFAULT 'active',
    `station` VARCHAR(64) NULL,
    `specialisation` VARCHAR(64) NULL,
    `photo_url` VARCHAR(255) NULL,
    `photo_data` MEDIUMTEXT NULL,
    `collar_number` VARCHAR(10) NULL,
    `issued_by` VARCHAR(64) NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uniq_citizen_dept` (`citizenid`, `department`),
    UNIQUE KEY `uniq_card_number` (`card_number`)
);
