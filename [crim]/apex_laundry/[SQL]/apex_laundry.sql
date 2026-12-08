-- ============================================================
-- Apex Laundry — database schema
-- ------------------------------------------------------------
-- The resource auto-creates this table on first boot (see
-- build/server/database.lua), so importing this file is optional.
-- It is provided for DBAs who prefer to provision tables manually.
-- ============================================================

CREATE TABLE IF NOT EXISTS `apex_laundry_machines` (
    `id`            VARCHAR(64) NOT NULL PRIMARY KEY,
    `cleaners`      INT         NOT NULL DEFAULT 0,
    `up_efficiency` TINYINT     NOT NULL DEFAULT 0,
    `up_potency`    TINYINT     NOT NULL DEFAULT 0,
    `progress`      TEXT        DEFAULT NULL,
    `updated_at`    TIMESTAMP   DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Daily laundering allowance (Config.dailyLimit), one row per gang
-- (`gang:<name>`) or lone player (`player:<identifier>`). `day` is the
-- allowance day the `used` total belongs to; an older day reads as 0.
CREATE TABLE IF NOT EXISTS `apex_laundry_daily` (
    `scope_key`      VARCHAR(96) NOT NULL PRIMARY KEY,
    `label`          VARCHAR(80) DEFAULT NULL,
    `day`            INT         NOT NULL DEFAULT 0,
    `used`           BIGINT      NOT NULL DEFAULT 0,
    `limit_override` BIGINT      DEFAULT NULL,
    `updated_at`     TIMESTAMP   DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Machines created live with /laundrycreator (admin placement tool).
CREATE TABLE IF NOT EXISTS `apex_laundry_placed` (
    `id`         INT AUTO_INCREMENT PRIMARY KEY,
    `label`      VARCHAR(80)  NOT NULL DEFAULT 'Laundromat',
    `model`      VARCHAR(64)  NOT NULL,
    `x`          FLOAT NOT NULL,
    `y`          FLOAT NOT NULL,
    `z`          FLOAT NOT NULL,
    `heading`    FLOAT NOT NULL DEFAULT 0,
    `invisible`  TINYINT(1)   NOT NULL DEFAULT 0,
    `permission` TEXT         DEFAULT NULL,   -- JSON access rule (jobGrades / gangs / owners / public)
    `created_at` TIMESTAMP    DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Upgrading from 1.0.x: the resource adds the column itself on boot.
-- Run this only if you provision tables by hand:
-- ALTER TABLE `apex_laundry_placed` ADD COLUMN `permission` TEXT DEFAULT NULL;
