CREATE TABLE IF NOT EXISTS `kp_complaints` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `department` VARCHAR(32) NOT NULL,
    `department_reference` BIGINT UNSIGNED NOT NULL,
    `submitter_identifier` VARCHAR(80) NOT NULL,
    `submitter_name` VARCHAR(100) NOT NULL,
    `form_data` LONGTEXT NOT NULL,
    `status` VARCHAR(24) NOT NULL DEFAULT 'received',
    `assigned_identifier` VARCHAR(80) NULL,
    `assigned_name` VARCHAR(100) NULL,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_department_created` (`department`, `created_at`),
    UNIQUE KEY `uq_department_reference` (`department`, `department_reference`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `kp_complaints_department_sequences` (
    `department` VARCHAR(32) NOT NULL,
    `last_reference` BIGINT UNSIGNED NOT NULL,
    PRIMARY KEY (`department`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `kp_complaints_notes` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `complaint_id` BIGINT UNSIGNED NOT NULL,
    `department` VARCHAR(32) NOT NULL,
    `author_identifier` VARCHAR(80) NOT NULL,
    `author_name` VARCHAR(100) NOT NULL,
    `note` TEXT NOT NULL,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_department_complaint` (`department`, `complaint_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

