-- The resource creates and migrates these tables automatically on start.
-- This file is provided for manual installs or for review.

CREATE TABLE IF NOT EXISTS `rsvx_robbery_settings` (
  `k` VARCHAR(64) NOT NULL,
  `v` LONGTEXT NULL,
  PRIMARY KEY (`k`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `rsvx_robbery_locations` (
  `id` VARCHAR(48) NOT NULL,
  `label` VARCHAR(100) NOT NULL,
  `enabled` TINYINT(1) NOT NULL DEFAULT 1,
  `loc_type` VARCHAR(32) NOT NULL DEFAULT 'convenience',
  `blip` LONGTEXT NULL,
  `ped` LONGTEXT NOT NULL,
  `zone` LONGTEXT NOT NULL,
  `settings` LONGTEXT NOT NULL,
  `cctv` LONGTEXT NULL,
  `created_at` INT NOT NULL,
  `updated_at` INT NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `rsvx_robbery_registers` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `location_id` VARCHAR(48) NOT NULL,
  `sort` INT NOT NULL DEFAULT 0,
  `coords` LONGTEXT NOT NULL,
  `model` VARCHAR(64) NULL,
  `spawn` TINYINT(1) NOT NULL DEFAULT 0,
  `loot_table` VARCHAR(48) NOT NULL DEFAULT 'register_default',
  `duration` INT NOT NULL DEFAULT 12000,
  PRIMARY KEY (`id`),
  KEY `location_id` (`location_id`),
  CONSTRAINT `fk_rsvx_reg_loc` FOREIGN KEY (`location_id`) REFERENCES `rsvx_robbery_locations` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `rsvx_robbery_safes` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `location_id` VARCHAR(48) NOT NULL,
  `sort` INT NOT NULL DEFAULT 0,
  `coords` LONGTEXT NOT NULL,
  `model` VARCHAR(64) NULL,
  `spawn` TINYINT(1) NOT NULL DEFAULT 0,
  `combo_length` TINYINT NOT NULL DEFAULT 4,
  `loot_table` VARCHAR(48) NOT NULL DEFAULT 'safe_default',
  PRIMARY KEY (`id`),
  KEY `location_id` (`location_id`),
  CONSTRAINT `fk_rsvx_safe_loc` FOREIGN KEY (`location_id`) REFERENCES `rsvx_robbery_locations` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `rsvx_robbery_rewards` (
  `name` VARCHAR(48) NOT NULL,
  `label` VARCHAR(100) NOT NULL,
  `data` LONGTEXT NOT NULL,
  PRIMARY KEY (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `rsvx_robbery_cooldowns` (
  `location_id` VARCHAR(48) NOT NULL,
  `ends_at` INT NOT NULL,
  PRIMARY KEY (`location_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `rsvx_robbery_history` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `location_id` VARCHAR(48) NOT NULL,
  `started_at` INT NOT NULL,
  `ended_at` INT NULL,
  `outcome` VARCHAR(32) NULL,
  `participants` LONGTEXT NULL,
  `payout` LONGTEXT NULL,
  PRIMARY KEY (`id`),
  KEY `location_id` (`location_id`),
  KEY `started_at` (`started_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `rsvx_robbery_admin_logs` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `admin_id` VARCHAR(64) NOT NULL,
  `admin_name` VARCHAR(100) NOT NULL,
  `action` VARCHAR(48) NOT NULL,
  `target` VARCHAR(48) NULL,
  `details` LONGTEXT NULL,
  `created_at` INT NOT NULL,
  PRIMARY KEY (`id`),
  KEY `created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT IGNORE INTO `rsvx_robbery_settings` (`k`, `v`) VALUES ('schema_version', '1'), ('emergency_disable', '0');
