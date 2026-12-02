CREATE TABLE IF NOT EXISTS `rsvx_darts_boards` (
        `id` INT NOT NULL AUTO_INCREMENT,
        `label` VARCHAR(64) NOT NULL DEFAULT 'Dartboard',
        `x` DOUBLE NOT NULL,
        `y` DOUBLE NOT NULL,
        `z` DOUBLE NOT NULL,
        `heading` DOUBLE NOT NULL,
        `spawn_prop` TINYINT(1) NOT NULL DEFAULT 1,
        `created_by` VARCHAR(64) NULL,
        `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        PRIMARY KEY (`id`)
    );

CREATE TABLE IF NOT EXISTS `rsvx_darts_stats` (
        `identifier` VARCHAR(64) NOT NULL,
        `name` VARCHAR(64) NOT NULL,
        `played` INT NOT NULL DEFAULT 0,
        `won` INT NOT NULL DEFAULT 0,
        `darts` INT NOT NULL DEFAULT 0,
        `x01_darts` INT NOT NULL DEFAULT 0,
        `x01_scored` INT NOT NULL DEFAULT 0,
        `ton80` INT NOT NULL DEFAULT 0,
        `bulls` INT NOT NULL DEFAULT 0,
        `high_checkout` INT NOT NULL DEFAULT 0,
        `best_leg` INT NOT NULL DEFAULT 0,
        `earnings` INT NOT NULL DEFAULT 0,
        `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        PRIMARY KEY (`identifier`)
    );

CREATE TABLE IF NOT EXISTS `rsvx_darts_matches` (
        `id` INT NOT NULL AUTO_INCREMENT,
        `board_id` INT NOT NULL,
        `mode` VARCHAR(16) NOT NULL,
        `legs` TINYINT NOT NULL,
        `wager` INT NOT NULL DEFAULT 0,
        `winner` VARCHAR(64) NULL,
        `players` TEXT NOT NULL,
        `played_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        PRIMARY KEY (`id`)
    );
