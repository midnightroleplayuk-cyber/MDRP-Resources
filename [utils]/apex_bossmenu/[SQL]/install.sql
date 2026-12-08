-- ─────────────────────────────────────────────────────────────
-- apex_bossmenu: Database bootstrap
-- The same statements are also auto-run on first resource start
-- (see build/server/database.lua), so importing this file is
-- only required if you want to seed the tables ahead of time
-- (e.g. when shipping to a fresh server).
-- ─────────────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS `apex_bossmenu_employees` (
    `identifier`  VARCHAR(64)  NOT NULL,
    `job`         VARCHAR(64)  NOT NULL,
    `grade`       INT          NOT NULL DEFAULT 0,
    `wage`        INT          NOT NULL DEFAULT 0,
    `hired_at`    BIGINT       NOT NULL,
    `hired_by`    VARCHAR(64)  NULL,
    `last_paid`   BIGINT       NOT NULL DEFAULT 0,
    `total_paid`  BIGINT       NOT NULL DEFAULT 0,
    `name`        VARCHAR(120) NULL,
    PRIMARY KEY (`identifier`, `job`),
    KEY `idx_job` (`job`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `apex_bossmenu_ranks` (
    `job`          VARCHAR(64) NOT NULL,
    `grade`        INT         NOT NULL,
    `label`        VARCHAR(64) NULL,
    `wage`         INT         NOT NULL DEFAULT 0,
    `pay_interval` INT         NOT NULL DEFAULT 60,
    `is_boss`      TINYINT     NOT NULL DEFAULT 0,
    PRIMARY KEY (`job`, `grade`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `apex_bossmenu_payroll_state` (
    `job`        VARCHAR(64) NOT NULL,
    `grade`      INT         NOT NULL,
    `next_payday` BIGINT     NOT NULL DEFAULT 0,
    `last_payday` BIGINT     NOT NULL DEFAULT 0,
    PRIMARY KEY (`job`, `grade`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `apex_bossmenu_treasury` (
    `job`     VARCHAR(64) NOT NULL,
    `balance` BIGINT      NOT NULL DEFAULT 0,
    PRIMARY KEY (`job`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `apex_bossmenu_logs` (
    `id`        INT          NOT NULL AUTO_INCREMENT,
    `job`       VARCHAR(64)  NOT NULL,
    `category`  VARCHAR(32)  NOT NULL,
    `action`    VARCHAR(64)  NOT NULL,
    `actor`     VARCHAR(120) NULL,
    `target`    VARCHAR(120) NULL,
    `amount`    BIGINT       NULL,
    `details`   TEXT         NULL,
    `created_at` BIGINT      NOT NULL,
    PRIMARY KEY (`id`),
    KEY `idx_job_created` (`job`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `apex_bossmenu_notes` (
    `id`        INT          NOT NULL AUTO_INCREMENT,
    `job`       VARCHAR(64)  NOT NULL,
    `author_id` VARCHAR(64)  NULL,
    `author`    VARCHAR(120) NULL,
    `body`      TEXT         NOT NULL,
    `created_at` BIGINT      NOT NULL,
    PRIMARY KEY (`id`),
    KEY `idx_job_created` (`job`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `apex_bossmenu_vehicles` (
    `id`        INT          NOT NULL AUTO_INCREMENT,
    `job`       VARCHAR(64)  NOT NULL,
    `plate`     VARCHAR(16)  NOT NULL,
    `model`     VARCHAR(64)  NOT NULL,
    `label`     VARCHAR(64)  NULL,
    `out`       TINYINT      NOT NULL DEFAULT 0,
    `added_at`  BIGINT       NOT NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_plate` (`plate`),
    KEY `idx_job` (`job`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `apex_bossmenu_bonuses` (
    `id`        INT          NOT NULL AUTO_INCREMENT,
    `job`       VARCHAR(64)  NOT NULL,
    `from_id`   VARCHAR(64)  NULL,
    `to_id`     VARCHAR(64)  NOT NULL,
    `amount`    INT          NOT NULL,
    `reason`    VARCHAR(120) NULL,
    `paid`      TINYINT      NOT NULL DEFAULT 0,
    `created_at` BIGINT      NOT NULL,
    PRIMARY KEY (`id`),
    KEY `idx_job` (`job`),
    KEY `idx_to_unpaid` (`to_id`, `paid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `apex_bossmenu_theme` (
    `scope`  VARCHAR(64) NOT NULL,
    `brand`  VARCHAR(7)  NULL,
    `size`   VARCHAR(8)  NULL,
    `updated_at` BIGINT  NOT NULL,
    PRIMARY KEY (`scope`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `apex_bossmenu_job_history` (
    `identifier` VARCHAR(64)  NOT NULL,
    `job`        VARCHAR(64)  NOT NULL,
    `grade`      INT          NOT NULL DEFAULT 0,
    `label`      VARCHAR(120) NULL,
    `last_used`  BIGINT       NOT NULL,
    PRIMARY KEY (`identifier`, `job`),
    KEY `idx_identifier_used` (`identifier`, `last_used`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ── Operating hours (v2.1.0) ───────────────────────────────────
-- Per-employee active seconds, one row per (job, identifier, week).
CREATE TABLE IF NOT EXISTS `apex_bossmenu_hours` (
    `job`        VARCHAR(64)  NOT NULL,
    `identifier` VARCHAR(64)  NOT NULL,
    `week_key`   VARCHAR(10)  NOT NULL,
    `name`       VARCHAR(120) NULL,
    `seconds`    BIGINT       NOT NULL DEFAULT 0,
    `updated_at` BIGINT       NOT NULL DEFAULT 0,
    PRIMARY KEY (`job`, `identifier`, `week_key`),
    KEY `idx_job_week` (`job`, `week_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Per-business COVERAGE seconds (time ≥1 employee was on duty),
-- one row per (job, week). This is the weekly-quota metric.
CREATE TABLE IF NOT EXISTS `apex_bossmenu_business_hours` (
    `job`        VARCHAR(64) NOT NULL,
    `week_key`   VARCHAR(10) NOT NULL,
    `seconds`    BIGINT      NOT NULL DEFAULT 0,
    `updated_at` BIGINT      NOT NULL DEFAULT 0,
    PRIMARY KEY (`job`, `week_key`),
    KEY `idx_week` (`week_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ── Treasury withdrawals (v2.6.0) ──────────────────────────────
-- Only written when Config.treasury.maxWithdrawPerDay is above 0: one row
-- per withdrawal of a capped boss, so the daily cap survives restarts.
CREATE TABLE IF NOT EXISTS `apex_bossmenu_withdrawals` (
    `id`         INT          NOT NULL AUTO_INCREMENT,
    `job`        VARCHAR(64)  NOT NULL,
    `identifier` VARCHAR(64)  NOT NULL,
    `amount`     BIGINT       NOT NULL DEFAULT 0,
    `created_at` BIGINT       NOT NULL,
    PRIMARY KEY (`id`),
    KEY `idx_ident_job_created` (`identifier`, `job`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `apex_bossmenu_zones` (
    `id`        VARCHAR(64)  NOT NULL,
    `job`       VARCHAR(64)  NOT NULL,
    `label`     VARCHAR(120) NULL,
    `icon`      VARCHAR(32)  NULL,
    `x`         DOUBLE       NOT NULL,
    `y`         DOUBLE       NOT NULL,
    `z`         DOUBLE       NOT NULL,
    `heading`   DOUBLE       NOT NULL DEFAULT 0,
    `radius`    DOUBLE       NOT NULL DEFAULT 2.0,
    `blip`      TINYINT      NOT NULL DEFAULT 1,
    `created_by` VARCHAR(64) NULL,
    `created_at` BIGINT      NOT NULL,
    PRIMARY KEY (`id`),
    KEY `idx_job` (`job`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
