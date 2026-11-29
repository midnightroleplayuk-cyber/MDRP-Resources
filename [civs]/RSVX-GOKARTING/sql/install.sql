-- Both tables are created automatically on first start. Only needed if your database user cannot CREATE TABLE.
CREATE TABLE IF NOT EXISTS rsvx_karting_records (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    layout VARCHAR(32) NOT NULL,
    citizenid VARCHAR(64) NOT NULL,
    name VARCHAR(64) NOT NULL,
    lap_ms INT UNSIGNED NOT NULL,
    s1_ms INT UNSIGNED DEFAULT NULL,
    s2_ms INT UNSIGNED DEFAULT NULL,
    s3_ms INT UNSIGNED DEFAULT NULL,
    mode VARCHAR(16) DEFAULT NULL,
    set_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uq_layout_driver (layout, citizenid),
    KEY idx_layout_lap (layout, lap_ms)
);

-- Tracks, track edits, the sign-on point and other settings (JSON values by key).
CREATE TABLE IF NOT EXISTS rsvx_karting_store (
    k VARCHAR(80) NOT NULL,
    v LONGTEXT NOT NULL,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (k)
);
