-- RSVX_Garage_Civ
-- Run once, or leave Config.Database.autoInstall on and the resource creates these on start.
-- Vehicle ownership, model and modifications stay in your framework's own table
-- (player_vehicles on QBCore/Qbox, owned_vehicles on ESX). Nothing here copies them.

-- Garages created or edited in game. Rows here win over config/garages.lua for the same id.
CREATE TABLE IF NOT EXISTS `rsvx_civ_garages` (
    `id` VARCHAR(64) NOT NULL,
    `data` LONGTEXT NOT NULL,
    `enabled` TINYINT(1) NOT NULL DEFAULT 1,
    `updated_by` VARCHAR(80) DEFAULT NULL,
    `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Who can use a personal (property) garage.
CREATE TABLE IF NOT EXISTS `rsvx_civ_garage_access` (
    `garage_id` VARCHAR(64) NOT NULL,
    `identifier` VARCHAR(80) NOT NULL,
    `role` VARCHAR(16) NOT NULL DEFAULT 'resident',
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`garage_id`, `identifier`),
    KEY `idx_identifier` (`identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Where each vehicle is, what state it is in, and its condition.
CREATE TABLE IF NOT EXISTS `rsvx_civ_garage_vehicles` (
    `plate` VARCHAR(16) NOT NULL,
    `garage_id` VARCHAR(64) DEFAULT NULL,
    `state` VARCHAR(12) NOT NULL DEFAULT 'stored',
    `vtype` VARCHAR(16) DEFAULT NULL,
    `fuel` FLOAT NOT NULL DEFAULT 100,
    `engine` FLOAT NOT NULL DEFAULT 1000,
    `body` FLOAT NOT NULL DEFAULT 1000,
    `dirt` FLOAT NOT NULL DEFAULT 0,
    `mileage` DOUBLE NOT NULL DEFAULT 0,
    `nickname` VARCHAR(32) DEFAULT NULL,
    `favourite` TINYINT(1) NOT NULL DEFAULT 0,
    `cond` TEXT DEFAULT NULL,
    `last_transfer` INT UNSIGNED NOT NULL DEFAULT 0,
    `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`plate`),
    KEY `idx_garage_state` (`garage_id`, `state`),
    KEY `idx_state` (`state`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `rsvx_civ_garage_impounds` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `plate` VARCHAR(16) NOT NULL,
    `owner` VARCHAR(80) DEFAULT NULL,
    `lot_id` VARCHAR(64) NOT NULL,
    `officer_id` VARCHAR(80) DEFAULT NULL,
    `officer_name` VARCHAR(80) DEFAULT NULL,
    `reason` VARCHAR(255) NOT NULL DEFAULT '',
    `fee` INT UNSIGNED NOT NULL DEFAULT 0,
    `hold` TINYINT(1) NOT NULL DEFAULT 0,
    `impounded_at` INT UNSIGNED NOT NULL,
    `release_at` INT UNSIGNED NOT NULL DEFAULT 0,
    `released_at` INT UNSIGNED DEFAULT NULL,
    `released_by` VARCHAR(80) DEFAULT NULL,
    PRIMARY KEY (`id`),
    KEY `idx_plate` (`plate`, `released_at`),
    KEY `idx_lot_active` (`lot_id`, `released_at`),
    KEY `idx_owner` (`owner`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `rsvx_civ_garage_transfers` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `plate` VARCHAR(16) NOT NULL,
    `owner` VARCHAR(80) NOT NULL,
    `from_garage` VARCHAR(64) DEFAULT NULL,
    `to_garage` VARCHAR(64) NOT NULL,
    `fee` INT UNSIGNED NOT NULL DEFAULT 0,
    `created_at` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`id`),
    KEY `idx_plate` (`plate`),
    KEY `idx_owner` (`owner`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `rsvx_civ_garage_logs` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `action` VARCHAR(32) NOT NULL,
    `actor` VARCHAR(80) DEFAULT NULL,
    `actor_name` VARCHAR(80) DEFAULT NULL,
    `plate` VARCHAR(16) DEFAULT NULL,
    `garage_id` VARCHAR(64) DEFAULT NULL,
    `details` TEXT DEFAULT NULL,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_action` (`action`, `created_at`),
    KEY `idx_plate` (`plate`),
    KEY `idx_created` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
