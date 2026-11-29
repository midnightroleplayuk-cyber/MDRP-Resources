Records = {}

MySQL.ready(function()
    MySQL.query([[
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
        )
    ]])
end)

--- Keeps one row per driver per layout and only ever replaces it with a quicker lap.
--- lap_ms is assigned last because MySQL evaluates these left to right.
function Records.save(layout, cid, name, lapMs, sectors, mode)
    MySQL.prepare([[
        INSERT INTO rsvx_karting_records (layout, citizenid, name, lap_ms, s1_ms, s2_ms, s3_ms, mode)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?)
        ON DUPLICATE KEY UPDATE
            name   = VALUES(name),
            s1_ms  = IF(VALUES(lap_ms) < lap_ms, VALUES(s1_ms), s1_ms),
            s2_ms  = IF(VALUES(lap_ms) < lap_ms, VALUES(s2_ms), s2_ms),
            s3_ms  = IF(VALUES(lap_ms) < lap_ms, VALUES(s3_ms), s3_ms),
            mode   = IF(VALUES(lap_ms) < lap_ms, VALUES(mode), mode),
            set_at = IF(VALUES(lap_ms) < lap_ms, CURRENT_TIMESTAMP, set_at),
            lap_ms = LEAST(lap_ms, VALUES(lap_ms))
    ]], { layout, cid, name, lapMs, sectors[1], sectors[2], sectors[3], mode })
end

function Records.top(layout, limit)
    return MySQL.query.await([[
        SELECT name, lap_ms, s1_ms, s2_ms, s3_ms, DATE_FORMAT(set_at, '%d/%m/%Y') AS set_on
        FROM rsvx_karting_records WHERE layout = ? ORDER BY lap_ms ASC LIMIT ?
    ]], { layout, limit or 15 }) or {}
end
