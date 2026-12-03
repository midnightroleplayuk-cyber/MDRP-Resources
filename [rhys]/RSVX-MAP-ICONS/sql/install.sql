-- Created automatically on first start. Run by hand only if your database user cannot create tables.
CREATE TABLE IF NOT EXISTS rsvx_map_icons (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    icon VARCHAR(24) NOT NULL,
    label VARCHAR(60) NOT NULL,
    x DOUBLE NOT NULL, y DOUBLE NOT NULL, z DOUBLE NOT NULL,
    created_by VARCHAR(64) NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    colour TINYINT UNSIGNED NULL
);

CREATE TABLE IF NOT EXISTS rsvx_map_icons_hidden (
    sprite SMALLINT UNSIGNED NOT NULL PRIMARY KEY
);

CREATE TABLE IF NOT EXISTS rsvx_map_icons_hidden_blips (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    sprite SMALLINT UNSIGNED NOT NULL,
    x DOUBLE NOT NULL, y DOUBLE NOT NULL
);
