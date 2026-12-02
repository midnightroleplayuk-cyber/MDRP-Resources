Storage = {}

local SCHEMA = {
    [[CREATE TABLE IF NOT EXISTS `rsvx_billboards` (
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
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4]],
    [[CREATE TABLE IF NOT EXISTS `rsvx_billboard_templates` (
        `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
        `name` VARCHAR(64) NOT NULL,
        `design` LONGTEXT NOT NULL,
        `created_by` VARCHAR(64) NULL,
        `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        PRIMARY KEY (`id`)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4]],
}

local function decode(v)
    if not v or v == '' then return nil end
    local ok, out = pcall(json.decode, v)
    return ok and out or nil
end

local function row(r)
    return {
        id = r.id,
        label = r.label,
        mode = r.mode,
        enabled = r.enabled == 1 or r.enabled == true,
        lit = r.lit == 1 or r.lit == true,
        distance = r.distance,
        placement = decode(r.placement),
        texture = decode(r.texture),
        design = decode(r.design),
    }
end

function Storage.init()
    for i = 1, #SCHEMA do MySQL.query.await(SCHEMA[i]) end
end

function Storage.all()
    local out = {}
    local rows = MySQL.query.await('SELECT * FROM `rsvx_billboards` ORDER BY `id`') or {}
    for i = 1, #rows do out[#out + 1] = row(rows[i]) end
    return out
end

function Storage.get(id)
    local r = MySQL.single.await('SELECT * FROM `rsvx_billboards` WHERE `id` = ?', { id })
    return r and row(r) or nil
end

function Storage.insert(b, by)
    return MySQL.insert.await(
        'INSERT INTO `rsvx_billboards` (`label`, `mode`, `enabled`, `lit`, `distance`, `placement`, `texture`, `design`, `updated_by`) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
        { b.label, b.mode, b.enabled and 1 or 0, b.lit and 1 or 0, b.distance, b.placement and json.encode(b.placement) or nil, b.texture and json.encode(b.texture) or nil, json.encode(b.design), by }
    )
end

function Storage.update(b, by)
    return MySQL.update.await(
        'UPDATE `rsvx_billboards` SET `label` = ?, `mode` = ?, `enabled` = ?, `lit` = ?, `distance` = ?, `placement` = ?, `texture` = ?, `design` = ?, `updated_by` = ? WHERE `id` = ?',
        { b.label, b.mode, b.enabled and 1 or 0, b.lit and 1 or 0, b.distance, b.placement and json.encode(b.placement) or nil, b.texture and json.encode(b.texture) or nil, json.encode(b.design), by, b.id }
    )
end

function Storage.delete(id)
    return MySQL.update.await('DELETE FROM `rsvx_billboards` WHERE `id` = ?', { id })
end

function Storage.templates()
    local out = {}
    local rows = MySQL.query.await('SELECT `id`, `name`, `design` FROM `rsvx_billboard_templates` ORDER BY `name`') or {}
    for i = 1, #rows do
        out[#out + 1] = { id = rows[i].id, name = rows[i].name, design = decode(rows[i].design) }
    end
    return out
end

function Storage.addTemplate(name, design, by)
    return MySQL.insert.await('INSERT INTO `rsvx_billboard_templates` (`name`, `design`, `created_by`) VALUES (?, ?, ?)', { name, json.encode(design), by })
end

function Storage.deleteTemplate(id)
    return MySQL.update.await('DELETE FROM `rsvx_billboard_templates` WHERE `id` = ?', { id })
end
