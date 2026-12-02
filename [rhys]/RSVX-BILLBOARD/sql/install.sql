-- The resource creates these on start. Run this by hand only if your database user can't create tables.

CREATE TABLE IF NOT EXISTS `rsvx_billboards` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `label` VARCHAR(64) NOT NULL,
    `mode` VARCHAR(16) NOT NULL DEFAULT 'overlay',
    `enabled` TINYINT(1) NOT NULL DEFAULT 1,
    `lit` TINYINT(1) NOT NULL DEFAULT 1,
    `distance` FLOAT NOT NULL DEFAULT 250,
    `placement` LONGTEXT NULL,
    `texture` LONGTEXT NULL,
    `design` LONGTEXT NOT NULL,
    `updated_by` VARCHAR(64) NULL,
    `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `rsvx_billboard_templates` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `name` VARCHAR(64) NOT NULL,
    `design` LONGTEXT NOT NULL,
    `created_by` VARCHAR(64) NULL,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
