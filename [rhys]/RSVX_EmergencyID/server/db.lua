DB = {}

local SCHEMA = [[
CREATE TABLE IF NOT EXISTS `rsvx_emergency_id` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `citizenid` VARCHAR(50) NOT NULL,
    `department` VARCHAR(10) NOT NULL,
    `card_number` VARCHAR(32) NOT NULL,
    `issued_at` DATE NOT NULL,
    `expires_at` DATE NULL,
    `status` ENUM('active','revoked') NOT NULL DEFAULT 'active',
    `station` VARCHAR(64) NULL,
    `specialisation` VARCHAR(64) NULL,
    `photo_url` VARCHAR(255) NULL,
    `photo_data` MEDIUMTEXT NULL,
    `collar_number` VARCHAR(10) NULL,
    `issued_by` VARCHAR(64) NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uniq_citizen_dept` (`citizenid`, `department`),
    UNIQUE KEY `uniq_card_number` (`card_number`)
)
]]

local MIGRATIONS = {
    photo_data = 'ALTER TABLE rsvx_emergency_id ADD COLUMN `photo_data` MEDIUMTEXT NULL',
    collar_number = 'ALTER TABLE rsvx_emergency_id ADD COLUMN `collar_number` VARCHAR(10) NULL',
}

MySQL.ready(function()
    MySQL.query.await(SCHEMA)
    for column, sql in pairs(MIGRATIONS) do
        if not MySQL.scalar.await("SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'rsvx_emergency_id' AND COLUMN_NAME = ?", { column }) then
            MySQL.query.await(sql)
        end
    end
end)

function DB.get(citizenid, dept)
    return MySQL.single.await(
        'SELECT *, DATE_FORMAT(issued_at, "%d/%m/%Y") AS issued_fmt, DATE_FORMAT(expires_at, "%d/%m/%Y") AS expires_fmt, (expires_at IS NOT NULL AND expires_at < CURDATE()) AS expired FROM rsvx_emergency_id WHERE citizenid = ? AND department = ?',
        { citizenid, dept })
end

local function newCardNumber(dept)
    local fmt = Config.Departments[dept].cardNumberFormat
    for _ = 1, 25 do
        local num = fmt:format(math.random(100000, 999999))
        if not MySQL.scalar.await('SELECT 1 FROM rsvx_emergency_id WHERE card_number = ?', { num }) then
            return num
        end
    end
    error('could not generate a unique card number for ' .. dept)
end

-- Revoked or missing records get a fresh card number and dates; active ones are kept.
function DB.issue(citizenid, dept, issuedBy)
    local existing = DB.get(citizenid, dept)
    if existing and existing.status == 'active' then return existing end

    local days = Config.Departments[dept].validityDays
    local expires = days and ('DATE_ADD(CURDATE(), INTERVAL %d DAY)'):format(math.floor(days)) or 'NULL'
    MySQL.query.await(([[
        INSERT INTO rsvx_emergency_id (citizenid, department, card_number, issued_at, expires_at, status, issued_by)
        VALUES (?, ?, ?, CURDATE(), %s, 'active', ?)
        ON DUPLICATE KEY UPDATE card_number = VALUES(card_number), issued_at = CURDATE(), expires_at = VALUES(expires_at), status = 'active', issued_by = VALUES(issued_by)
    ]]):format(expires), { citizenid, dept, newCardNumber(dept), issuedBy })
    return DB.get(citizenid, dept)
end

function DB.renew(citizenid, dept)
    local days = Config.Departments[dept].validityDays
    if not days then return end
    MySQL.update.await('UPDATE rsvx_emergency_id SET expires_at = DATE_ADD(CURDATE(), INTERVAL ? DAY) WHERE citizenid = ? AND department = ?',
        { math.floor(days), citizenid, dept })
end

function DB.revoke(citizenid, dept)
    return MySQL.update.await("UPDATE rsvx_emergency_id SET status = 'revoked' WHERE citizenid = ? AND department = ?", { citizenid, dept }) > 0
end

local EDITABLE = { station = 'station', specialisation = 'specialisation', photo = 'photo_url', collar = 'collar_number' }

function DB.collarTaken(dept, collar, citizenid)
    return MySQL.scalar.await("SELECT 1 FROM rsvx_emergency_id WHERE department = ? AND collar_number = ? AND status = 'active' AND citizenid <> ?",
        { dept, collar, citizenid }) ~= nil
end

function DB.setPhotoData(citizenid, dept, data)
    MySQL.update.await('UPDATE rsvx_emergency_id SET photo_data = ? WHERE citizenid = ? AND department = ?', { data, citizenid, dept })
end

function DB.setField(citizenid, dept, field, value)
    local column = EDITABLE[field]
    if not column then return false end
    return MySQL.update.await(('UPDATE rsvx_emergency_id SET `%s` = ? WHERE citizenid = ? AND department = ?'):format(column),
        { value ~= '' and value or nil, citizenid, dept }) > 0
end
